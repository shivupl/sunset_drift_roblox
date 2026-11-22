#!/usr/bin/env python3
"""Generate UI concept images on RunComfy, from the same jobs files as
replicate_concepts.py.

The owner moved image generation from Replicate to RunComfy on 2026-11-22
("i want to change my image generation from replicate to runcomfy"). The jobs
files did not change: a job's "model" is still written the way Replicate names
it ("google/nano-banana-2.1") and MODELS below turns that into RunComfy's two
ids, one for a job with reference images and one for a job without.

Token: RUNCOMFY_API_TOKEN in the environment, or the file
~/.config/runcomfy/token (one line, outside the repo; never commit it). It is
the API token on the account's profile page (https://www.runcomfy.com/profile).

    python3 tools/concepts/runcomfy_concepts.py tools/concepts/hud_jobs.json --dry-run
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/hud_jobs.json
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/hud_jobs.json --only phone_A

Outputs land at each job's "out" path; a row per run is appended to
assets/generated/LOG.md with what the request cost.

What it does not do:
- A job with "cutout": RunComfy's catalogue had no still-image background
  remover on 2026-11-22 (only video ones), so those jobs stay with
  replicate_concepts.py.
- References are sent as base64 data URLs, as they are to Replicate. RunComfy's
  Model API docs ask for public HTTPS URLs; its price quote took a data URL
  without complaint, but no paid request had been sent with one when this was
  written. If the API refuses them, the error it gives is printed.

Standard library only (urllib, sips on macOS for shrinking and converting).
"""
from __future__ import annotations

import argparse
import concurrent.futures as futures
import datetime
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from replicate_concepts import LOG, ROOT, data_url, resolve, shrink  # noqa: E402

API = "https://model-api.runcomfy.net/v1"
POLL_SECONDS = 3
TIMEOUT_SECONDS = 300
USER_AGENT = "concept-tool/1.0"
# A jobs file's model name -> RunComfy's (without references, with references).
# Read from RunComfy's catalogue 2026-11-22; a name with three or more parts is
# taken as a RunComfy id already.
MODELS = {
    "google/nano-banana-2.1": ("google/nano-banana-2.1/text-to-image", "google/nano-banana-2.1/edit"),
    "google/nano-banana-2": ("google/nano-banana-2/text-to-image", "google/nano-banana-2/edit"),
    "google/nano-banana-pro": ("google/nano-banana/pro/text-to-image", "google/nano-banana/pro/edit"),
}
# US dollars an image, for the dry run's estimate (the catalogue, 2026-11-22;
# the real charge is read back from each request and logged).
PRICE = {"1K": 0.039, "2K": 0.059, "4K": 0.125}
PRICE_PER_REF = 0.0008
MAGIC = {b"\x89PNG": "png", b"\xff\xd8\xff": "jpeg", b"RIFF": "webp"}


def token() -> str:
    t = os.environ.get("RUNCOMFY_API_TOKEN", "").strip()
    if not t:
        f = Path.home() / ".config" / "runcomfy" / "token"
        if f.exists():
            t = f.read_text().strip()
    if not t:
        sys.exit("No RunComfy token: set RUNCOMFY_API_TOKEN or write it to ~/.config/runcomfy/token")
    return t


def model_id(name: str, with_refs: bool) -> str:
    if name in MODELS:
        return MODELS[name][1 if with_refs else 0]
    if name.count("/") >= 2:
        return name
    raise RuntimeError(f"no RunComfy model known for '{name}': add it to MODELS in runcomfy_concepts.py")


def request(method: str, url: str, tok: str, body: dict | None = None) -> dict:
    headers = {"Authorization": f"Bearer {tok}", "Content-Type": "application/json", "User-Agent": USER_AGENT}
    data = json.dumps(body).encode() if body is not None else None
    for attempt in range(6):
        req = urllib.request.Request(url, method=method, headers=headers, data=data)
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                return json.loads(r.read())
        except urllib.error.HTTPError as e:
            if e.code == 429 and attempt < 5:
                time.sleep(12 * (attempt + 1))  # rate limited: wait and send again
                continue
            raise RuntimeError(f"{method} {url}: {e.code} {e.read().decode(errors='replace')[:400]}") from None
    raise RuntimeError(f"{method} {url}: still rate limited")


def urls_in(value: object) -> list[str]:
    """Every https URL inside a result's output, in the order written (a
    model's output is a string, a list or an object, by its own schema)."""
    if isinstance(value, str):
        return [value] if value.startswith("https://") else []
    if isinstance(value, list):
        return [u for v in value for u in urls_in(v)]
    if isinstance(value, dict):
        return [u for v in value.values() for u in urls_in(v)]
    return []


def save(url: str, out: Path) -> None:
    """Downloads `url` to `out`, converted to out's own type when the model
    answered in another (these models have no output format input)."""
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": USER_AGENT}), timeout=120) as r:
        data = r.read()
    got = next((kind for magic, kind in MAGIC.items() if data.startswith(magic)), None)
    want = {"jpg": "jpeg"}.get(out.suffix.lstrip(".").lower(), out.suffix.lstrip(".").lower())
    out.parent.mkdir(parents=True, exist_ok=True)
    if got is None or got == want:
        out.write_bytes(data)
        return
    with tempfile.TemporaryDirectory() as d:
        src = Path(d) / f"image.{got}"
        src.write_bytes(data)
        subprocess.run(["sips", "-s", "format", want, str(src), "--out", str(out)], check=True, capture_output=True)


def run_job(job: dict, defaults: dict, tok: str) -> tuple[dict, str, str, str]:
    if job.get("cutout"):
        raise RuntimeError(f"{job['name']}: a cut-out job; RunComfy has no still-image background remover, "
                           "run it with replicate_concepts.py")
    refs = [resolve(r) for r in job.get("refs", [])]
    missing = [str(r) for r in refs if not r.exists()]
    if missing:
        raise RuntimeError(f"missing refs: {missing}")
    model = model_id(job.get("model", defaults["model"]), bool(refs))
    if "input" in job:
        # Another model's own inputs, as written.
        body = dict(job["input"])
    else:
        # A job may carry its own style (a round whose jobs differ in one clause of it).
        prompt = job.get("style", defaults.get("style", "")) + "\n\n" + job["prompt"]
        if refs:
            prompt = defaults.get("refs_note", "") + "\n\n" + prompt
        body = {
            "prompt": prompt,
            "aspect_ratio": job.get("aspect_ratio", defaults.get("aspect_ratio", "16:9")),
            "resolution": defaults.get("resolution", "1K"),
        }
        if refs:
            body["image_urls"] = [data_url(r) for r in refs]
    sent = request("POST", f"{API}/models/{model}", tok, body)
    rid = sent["request_id"]
    start = time.time()
    while True:
        status = request("GET", f"{API}/requests/{rid}/status", tok).get("status")
        if status == "completed":
            break
        if status not in ("in_queue", "in_progress"):
            raise RuntimeError(f"{job['name']}: {status} ({rid})")
        if time.time() - start > TIMEOUT_SECONDS:
            raise RuntimeError(f"{job['name']}: timed out ({rid})")
        time.sleep(POLL_SECONDS)
    result = request("GET", f"{API}/requests/{rid}/result?include_cost=true", tok)
    found = urls_in(result.get("output", result.get("outputs")))
    if not found:
        raise RuntimeError(f"{job['name']}: no image in the result ({rid}): {json.dumps(result)[:300]}")
    out = ROOT / job["out"]
    save(found[0], out)
    if job.get("keep"):
        save(found[0], ROOT / job["keep"])
    cost = result.get("cost")
    return job, rid, "runcomfy " + model, "" if cost is None else f"${cost}"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("jobs")
    ap.add_argument("--only", nargs="*", help="job names to run")
    ap.add_argument("--dry-run", action="store_true", help="check refs and sizes and estimate the cost, send nothing")
    ap.add_argument("--workers", type=int, default=2, help="jobs at once")
    ap.add_argument("--gap", type=float, default=0, help="seconds between job starts")
    a = ap.parse_args()
    spec = json.loads(Path(a.jobs).read_text())
    defaults, jobs = spec["defaults"], spec["jobs"]
    if a.only:
        jobs = [j for j in jobs if j["name"] in a.only]
    if a.dry_run:
        total = 0.0
        for j in jobs:
            refs = j.get("refs", [])
            sizes = [f"{Path(r).name[:28]}={len(shrink(resolve(r))) // 1000}KB" for r in refs]
            try:
                where = "cut-out: not on RunComfy" if j.get("cutout") else model_id(j.get("model", defaults["model"]), bool(refs))
            except RuntimeError as e:
                where = str(e)
            total += PRICE.get(defaults.get("resolution", "1K"), 0) + PRICE_PER_REF * len(refs)
            print(f"{j['name']:12} -> {j['out']}  {where}  refs: {', '.join(sizes) or 'none'}")
        print(f"{len(jobs)} jobs, about ${total:.2f} at Nano Banana 2.1's rate, nothing sent")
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
                job, rid, model, cost = f.result()
            except Exception as e:  # report and carry on with the rest
                failed.append(str(e))
                print("FAILED", e)
                continue
            print("ok", job["name"], "->", job["out"], cost)
            refs = ", ".join(Path(r).name for r in job.get("refs", [])) or "none"
            rows.append(f"| {datetime.date.today()} | {model}, {job.get('aspect_ratio', defaults.get('aspect_ratio'))} "
                        f"| {rid} {cost} | {job['out'].removeprefix('assets/generated/')} | {job['what']} (refs: {refs}) |")
    if rows:
        with LOG.open("a") as fh:
            fh.write("\n".join(sorted(rows)) + "\n")
    print(f"{len(rows)} done, {len(failed)} failed")


if __name__ == "__main__":
    main()
