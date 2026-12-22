#!/usr/bin/env python3
"""Generate UI concept images on Runware, from the same jobs files as
replicate_concepts.py and runcomfy_concepts.py.

The owner moved image generation from RunComfy to Runware on 2026-12-16
("ok now change from runcomfy to runware ai") after the RunComfy balance ran
out mid-round. The jobs files did not change: a job's "model" is still written
the way Replicate names it ("google/nano-banana-2.1") and MODELS below turns
that into Runware's model id.

Runware's API (https://runware.ai/docs/models/google-nano-banana-2-1, read
2026-12-16): one POST of a task list to https://api.runware.ai/v1 with a Bearer
key. An imageInference task answers in the same request with an imageURL.
- With references: "resolution" ("1K") and inputs.referenceImages (data URIs
  are accepted); the output takes image 1's aspect ratio.
- Without references: an exact width and height from the model's list (1K
  sizes in SIZES_1K below); "resolution" is not allowed then.
- Nano Banana 2.1 is $0.0336 an image at 1K plus $0.00168 per input image;
  includeCost returns the real charge, which is logged.

Key: RUNWARE_API_KEY in the environment, or the file ~/.config/runware/key
(one line, outside the repo; never commit or print it).

    python3 tools/concepts/runware_concepts.py tools/concepts/hud_jobs.json --dry-run
    python3 tools/concepts/runware_concepts.py tools/concepts/hud_jobs.json
    python3 tools/concepts/runware_concepts.py tools/concepts/hud_jobs.json --only phone_A

Outputs land at each job's "out" path; a row per run is appended to
assets/generated/LOG.md with what the request cost. Cut-out jobs ("cutout")
still go through replicate_concepts.py.

Standard library only (urllib, sips on macOS for converting).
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
import uuid
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from replicate_concepts import LOG, ROOT, data_url, resolve, shrink  # noqa: E402

API = "https://api.runware.ai/v1"
USER_AGENT = "concept-tool/1.0"
# A jobs file's model name -> Runware's model id; a name with a ":" is taken
# as a Runware id already.
MODELS = {
    "google/nano-banana-2.1": "google:nano-banana@2.1",
    "google/nano-banana-3": "google:gemini-nano-banana@3",
}
# Text-only 1K sizes per aspect ratio, from Nano Banana 2.1's docs.
SIZES_1K = {
    "1:1": (1024, 1024), "3:2": (1264, 848), "2:3": (848, 1264), "4:3": (1200, 896),
    "3:4": (896, 1200), "4:5": (928, 1152), "5:4": (1152, 928), "9:16": (768, 1376),
    "16:9": (1376, 768), "21:9": (1584, 672),
}
# US dollars, for the dry run's estimate (Runware list price, 2026-12-16).
PRICE = {"1K": 0.0336, "2K": 0.0504, "4K": 0.0756}
PRICE_PER_REF = 0.00168
MAGIC = {b"\x89PNG": "png", b"\xff\xd8\xff": "jpeg", b"RIFF": "webp"}


def key() -> str:
    k = os.environ.get("RUNWARE_API_KEY", "").strip()
    if not k:
        f = Path.home() / ".config" / "runware" / "key"
        if f.exists():
            k = f.read_text().strip()
    if not k:
        sys.exit("No Runware key: set RUNWARE_API_KEY or write it to ~/.config/runware/key")
    return k


def model_id(name: str) -> str:
    if name in MODELS:
        return MODELS[name]
    if ":" in name:
        return name
    raise RuntimeError(f"no Runware model known for '{name}': add it to MODELS in runware_concepts.py")


def post(tasks: list[dict], k: str) -> dict:
    headers = {"Authorization": f"Bearer {k}", "Content-Type": "application/json", "User-Agent": USER_AGENT}
    data = json.dumps(tasks).encode()
    for attempt in range(6):
        req = urllib.request.Request(API, method="POST", headers=headers, data=data)
        try:
            with urllib.request.urlopen(req, timeout=300) as r:
                return json.loads(r.read())
        except urllib.error.HTTPError as e:
            body = e.read().decode(errors="replace")[:500]
            if e.code in (429, 502, 503) and attempt < 5:
                time.sleep(12 * (attempt + 1))  # busy or rate limited: wait and send again
                continue
            raise RuntimeError(f"POST {API}: {e.code} {body}") from None
    raise RuntimeError(f"POST {API}: still busy")


def save(url: str, out: Path) -> None:
    """Downloads `url` to `out`, converted to out's own type if it differs."""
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


def sharp_url(path: Path, side: int) -> str:
    """A reference at `side` pixels, for a job whose details must survive
    (defaults "ref_side"); data_url shrinks one to about 50 KB."""
    with tempfile.TemporaryDirectory() as d:
        out = Path(d) / "ref.jpg"
        subprocess.run(["sips", "-Z", str(side), "-s", "format", "jpeg", "-s", "formatOptions", "90", str(path), "--out", str(out)], check=True, capture_output=True)
        return "data:image/jpeg;base64," + base64.b64encode(out.read_bytes()).decode()


def run_job(job: dict, defaults: dict, k: str) -> tuple[dict, str, str, str]:
    if job.get("cutout"):
        raise RuntimeError(f"{job['name']}: a cut-out job; run it with replicate_concepts.py")
    refs = [resolve(r) for r in job.get("refs", [])]
    missing = [str(r) for r in refs if not r.exists()]
    if missing:
        raise RuntimeError(f"missing refs: {missing}")
    model = model_id(job.get("model", defaults["model"]))
    prompt = job.get("style", defaults.get("style", "")) + "\n\n" + job["prompt"]
    if refs:
        prompt = defaults.get("refs_note", "") + "\n\n" + prompt
    out = ROOT / job["out"]
    fmt = "PNG" if out.suffix.lower() == ".png" else "JPG"
    task_id = str(uuid.uuid4())
    task: dict = {
        "taskType": "imageInference",
        "taskUUID": task_id,
        "model": model,
        "positivePrompt": prompt.strip(),
        "outputType": "URL",
        "outputFormat": fmt,
        "includeCost": True,
        "numberResults": 1,
    }
    if refs:
        task["resolution"] = defaults.get("resolution", "1K")
        task["inputs"] = {"referenceImages": [sharp_url(r, defaults["ref_side"]) if "ref_side" in defaults else data_url(r) for r in refs]}
    else:
        aspect = job.get("aspect_ratio", defaults.get("aspect_ratio", "16:9"))
        if aspect not in SIZES_1K:
            raise RuntimeError(f"{job['name']}: no 1K size known for aspect {aspect}")
        task["width"], task["height"] = SIZES_1K[aspect]
    answer = post([task], k)
    if answer.get("errors"):
        raise RuntimeError(f"{job['name']}: {json.dumps(answer['errors'])[:400]}")
    found = [d for d in answer.get("data", []) if d.get("imageURL")]
    if not found:
        raise RuntimeError(f"{job['name']}: no image in the answer: {json.dumps(answer)[:300]}")
    save(found[0]["imageURL"], out)
    if job.get("keep"):
        save(found[0]["imageURL"], ROOT / job["keep"])
    cost = found[0].get("cost")
    return job, task_id, "runware " + model, "" if cost is None else f"${cost}"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("jobs")
    ap.add_argument("--only", nargs="*", help="job names to run")
    ap.add_argument("--dry-run", action="store_true", help="check refs and estimate the cost, send nothing")
    ap.add_argument("--workers", type=int, default=3, help="jobs at once")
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
                where = "cut-out: not on Runware" if j.get("cutout") else model_id(j.get("model", defaults["model"]))
            except RuntimeError as e:
                where = str(e)
            total += PRICE.get(defaults.get("resolution", "1K"), 0) + PRICE_PER_REF * len(refs)
            print(f"{j['name']:12} -> {j['out']}  {where}  refs: {', '.join(sizes) or 'none'}")
        print(f"{len(jobs)} jobs, about ${total:.2f} at Runware's list price, nothing sent")
        return
    k = key()
    rows, failed = [], []
    with futures.ThreadPoolExecutor(max_workers=a.workers) as pool:
        running = []
        for i, j in enumerate(jobs):
            if i and a.gap:
                time.sleep(a.gap)
            running.append(pool.submit(run_job, j, defaults, k))
        for f in futures.as_completed(running):
            try:
                job, tid, model, cost = f.result()
            except Exception as e:  # report and carry on with the rest
                failed.append(str(e))
                print("FAILED", e)
                continue
            print("ok", job["name"], "->", job["out"], cost)
            refs = ", ".join(Path(r).name for r in job.get("refs", [])) or "none"
            rows.append(f"| {datetime.date.today()} | {model}, {job.get('aspect_ratio', defaults.get('aspect_ratio'))} "
                        f"| {tid} {cost} | {job['out'].removeprefix('assets/generated/')} | {job['what']} (refs: {refs}) |")
    if rows:
        with LOG.open("a") as fh:
            fh.write("\n".join(sorted(rows)) + "\n")
    print(f"{len(rows)} done, {len(failed)} failed")


if __name__ == "__main__":
    main()
