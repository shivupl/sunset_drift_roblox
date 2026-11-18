#!/usr/bin/env python3
"""Generate UI concept images on Replicate with reference images attached.

The owner's method (2026-11-11): "create a detailed concept through a generated
image and then replicate that image exactly into roblox", with images from
materials/ sent alongside the prompt as references.

The Replicate connector in Claude Code has no file upload, and an image passed
inline through it costs its whole base64 size in context, so this script sends
the references itself: each one shrunk to a JPEG under REF_MAX_BYTES and
attached as a data URL, straight from this machine to Replicate.

Token: REPLICATE_API_TOKEN in the environment, or the file
~/.config/replicate/token (one line, outside the repo; never commit it).

    python3 tools/concepts/replicate_concepts.py tools/concepts/hud_jobs.json --dry-run
    python3 tools/concepts/replicate_concepts.py tools/concepts/hud_jobs.json
    python3 tools/concepts/replicate_concepts.py tools/concepts/hud_jobs.json --only phone_A

Outputs land at each job's "out" path (under assets/generated/); a row per run is
appended to assets/generated/LOG.md. Standard library only (urllib, sips on macOS
for shrinking).
"""
from __future__ import annotations

import argparse
import base64
import concurrent.futures as futures
import datetime
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LOG = ROOT / "assets" / "generated" / "LOG.md"
API = "https://api.replicate.com/v1"
# Data URLs are meant for files up to 256 KB (Replicate's docs); keep under it.
REF_MAX_BYTES = 240_000
# Longest side of a reference: enough to read a gauge's shape, small enough to send.
REF_MAX_SIDE = 1024
POLL_SECONDS = 3
TIMEOUT_SECONDS = 300
# Replicate answers 403 to urllib's default User-Agent (seen 2026-11-12); name ours.
USER_AGENT = "concept-tool/1.0"
# Cuts an asset out of its background (a job with "cutout": true). Official,
# takes a URL; picked 2026-11-12 from a search of Replicate's removers.
CUTOUT_MODEL = "bria/remove-background"


def token() -> str:
    t = os.environ.get("REPLICATE_API_TOKEN", "").strip()
    if not t:
        f = Path.home() / ".config" / "replicate" / "token"
        if f.exists():
            t = f.read_text().strip()
    if not t:
        sys.exit("No Replicate token: set REPLICATE_API_TOKEN or write it to ~/.config/replicate/token")
    return t


def _plain(name: str) -> str:
    return name.replace(" ", " ").replace(" ", " ")


def resolve(rel: str) -> Path:
    """`rel` under the repo. macOS screenshot names put a narrow no-break space
    (U+202F) before AM/PM; the jobs file writes a plain space, so match on that."""
    p = ROOT / rel
    if p.exists() or not p.parent.is_dir():
        return p
    for c in p.parent.iterdir():
        if _plain(c.name) == _plain(p.name):
            return c
    return p


def shrink(path: Path) -> bytes:
    """A JPEG of `path` under REF_MAX_BYTES (macOS sips)."""
    with tempfile.TemporaryDirectory() as d:
        out = Path(d) / "ref.jpg"
        side, quality = REF_MAX_SIDE, 75
        while True:
            subprocess.run(
                ["sips", "-Z", str(side), "-s", "format", "jpeg", "-s", "formatOptions", str(quality),
                 str(path), "--out", str(out)],
                check=True, capture_output=True,
            )
            data = out.read_bytes()
            if len(data) <= REF_MAX_BYTES or side <= 384:
                return data
            side, quality = int(side * 0.8), max(45, quality - 10)


def data_url(path: Path) -> str:
    return "data:image/jpeg;base64," + base64.b64encode(shrink(path)).decode()


def request(method: str, url: str, tok: str, body: dict | None = None, wait: bool = False) -> dict:
    headers = {"Authorization": f"Bearer {tok}", "Content-Type": "application/json", "User-Agent": USER_AGENT}
    if wait:
        headers["Prefer"] = "wait=60"
    req = urllib.request.Request(url, method=method, headers=headers,
                                 data=json.dumps(body).encode() if body is not None else None)
    for attempt in range(6):
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                return json.loads(r.read())
        except urllib.error.HTTPError as e:
            if e.code == 429 and attempt < 5:
                time.sleep(12 * (attempt + 1))  # rate limited: wait and send again
                req = urllib.request.Request(url, method=method, headers=headers,
                                             data=json.dumps(body).encode() if body is not None else None)
                continue
            raise RuntimeError(f"{method} {url}: {e.code} {e.read().decode(errors='replace')[:400]}") from None
    raise RuntimeError(f"{method} {url}: still rate limited")


def wait_for(pred: dict, name: str, tok: str) -> str:
    """Polls `pred` to its end and returns its first output's URL."""
    start = time.time()
    while pred["status"] in ("starting", "processing"):
        if time.time() - start > TIMEOUT_SECONDS:
            raise RuntimeError(f"{name}: timed out ({pred['id']})")
        time.sleep(POLL_SECONDS)
        pred = request("GET", f"{API}/predictions/{pred['id']}", tok)
    if pred["status"] != "succeeded":
        raise RuntimeError(f"{name}: {pred['status']} {pred.get('error')} ({pred['id']})")
    return pred["output"] if isinstance(pred["output"], str) else pred["output"][0]


def run_job(job: dict, defaults: dict, tok: str) -> tuple[dict, str, str]:
    model = job.get("model", defaults["model"])
    refs = [resolve(r) for r in job.get("refs", [])]
    missing = [str(r) for r in refs if not r.exists()]
    if missing:
        raise RuntimeError(f"missing refs: {missing}")
    if "input" in job:
        # Another model's own inputs, as written (a Recraft icon: prompt, size).
        body = {"input": dict(job["input"])}
    else:
        # A job may carry its own style (a round whose jobs differ in one clause of it).
        prompt = job.get("style", defaults.get("style", "")) + "\n\n" + job["prompt"]
        if refs:
            prompt = defaults.get("refs_note", "") + "\n\n" + prompt
        body = {"input": {
            "prompt": prompt,
            "aspect_ratio": job.get("aspect_ratio", defaults.get("aspect_ratio", "16:9")),
            "resolution": defaults.get("resolution", "1K"),
            "output_format": "png",
            "image_input": [data_url(r) for r in refs],
        }}
    owner, name = model.split("/")
    pred = request("POST", f"{API}/models/{owner}/{name}/predictions", tok, body, wait=True)
    url = wait_for(pred, job["name"], tok)
    ids = pred["id"]
    if job.get("keep"):
        # The picture as painted, kept beside its cut-out (a car's shadow is
        # read off the floor it was painted on: tools/concepts/ground_shadow.swift).
        keep = ROOT / job["keep"]
        keep.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": USER_AGENT}), timeout=120) as r:
            keep.write_bytes(r.read())
    if job.get("cutout"):
        # Background removal after (the brief): the first output's URL goes
        # straight to the remover, so nothing is uploaded from here.
        cut_owner, cut_name = CUTOUT_MODEL.split("/")
        cut = request("POST", f"{API}/models/{cut_owner}/{cut_name}/predictions", tok,
                      {"input": {"image_url": url}}, wait=True)
        url = wait_for(cut, job["name"] + " cutout", tok)
        ids += " + " + cut["id"]
        model += " + " + CUTOUT_MODEL
    out = ROOT / job["out"]
    out.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": USER_AGENT}), timeout=120) as r:
        out.write_bytes(r.read())
    return job, ids, model


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("jobs")
    ap.add_argument("--only", nargs="*", help="job names to run")
    ap.add_argument("--dry-run", action="store_true", help="check refs and sizes, send nothing")
    # The account rate-limits to about 6 requests a minute, burst 1 (seen 2026-11-12):
    # a big round runs with --workers 1 --gap 12.
    ap.add_argument("--workers", type=int, default=4, help="jobs at once")
    ap.add_argument("--gap", type=float, default=0, help="seconds between job starts")
    a = ap.parse_args()
    spec = json.loads(Path(a.jobs).read_text())
    defaults, jobs = spec["defaults"], spec["jobs"]
    if a.only:
        jobs = [j for j in jobs if j["name"] in a.only]
    if a.dry_run:
        for j in jobs:
            sizes = [f"{Path(r).name[:28]}={len(shrink(resolve(r))) // 1000}KB" for r in j.get("refs", [])]
            print(f"{j['name']:12} -> {j['out']}  refs: {', '.join(sizes) or 'none'}")
        print(f"{len(jobs)} jobs, nothing sent")
        return
    tok = token()
    rows, failed = [], []
    with futures.ThreadPoolExecutor(max_workers=a.workers) as pool:
        running = []
        for i, j in enumerate(jobs):
            if i and a.gap:
                time.sleep(a.gap)
            running.append(pool.submit(run_job, j, defaults, tok))
        for f in futures.as_completed(running):
            try:
                job, pid, model = f.result()
            except Exception as e:  # report and carry on with the rest
                failed.append(str(e))
                print("FAILED", e)
                continue
            print("ok", job["name"], "->", job["out"])
            refs = ", ".join(Path(r).name for r in job.get("refs", [])) or "none"
            rows.append(f"| {datetime.date.today()} | {model}, {job.get('aspect_ratio', defaults.get('aspect_ratio'))} "
                        f"| {pid} | {job['out'].removeprefix('assets/generated/')} | {job['what']} (refs: {refs}) |")
    if rows:
        with LOG.open("a") as fh:
            fh.write("\n".join(sorted(rows)) + "\n")
    print(f"{len(rows)} done, {len(failed)} failed")


if __name__ == "__main__":
    main()
