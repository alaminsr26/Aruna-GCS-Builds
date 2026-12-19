"""Per-file update (as Titan Planner): the list of every file in dist (path, size, SHA-256) and, gzipped, the files
that are new or changed since the newest earlier rust-v*-test release. An unchanged file keeps the release it was
first uploaded with ("tag"), so an Aruna GCS several versions behind still finds every file.
Out: out/ArunaGCS-Rust-<V>-files.json and out/f-<sha16>-<name>.gz."""
import gzip, hashlib, json, os, shutil, subprocess, sys

V = os.environ["V"]
REPO = os.environ["GITHUB_REPOSITORY"]
TAG = f"rust-v{V}-test"
dist, out = "dist", "out"
os.makedirs(out, exist_ok=True)


def prev_manifest():
    try:
        rels = json.loads(subprocess.check_output(["gh", "api", f"repos/{REPO}/releases?per_page=100"]))
    except Exception as e:
        print("no release list:", e)
        return {}
    for r in sorted(rels, key=lambda r: r["created_at"], reverse=True):
        if r["tag_name"] == TAG or not r["tag_name"].startswith("rust-v"):
            continue
        for a in r["assets"]:
            if a["name"].endswith("-files.json"):
                try:
                    raw = subprocess.check_output(["gh", "release", "download", r["tag_name"], "-R", REPO, "-p", a["name"], "-O", "-"])
                    m = json.loads(raw)
                    print("earlier list:", r["tag_name"])
                    tags = {x["tag"] for x in m.get("files", [])}
                    # only releases that are still there (a deleted one: its files are uploaded again)
                    live = {x["tag_name"] for x in rels}
                    return {x["sha256"]: x for x in m.get("files", []) if x["tag"] in live and x["tag"] in tags}
                except Exception as e:
                    print("earlier list unreadable:", e)
                    return {}
    return {}


prev = prev_manifest()
files, new_bytes = [], 0
for root, _, names in os.walk(dist):
    for n in sorted(names):
        p = os.path.join(root, n)
        rel = os.path.relpath(p, dist).replace(os.sep, "/")
        h = hashlib.sha256()
        with open(p, "rb") as f:
            for b in iter(lambda: f.read(1 << 20), b""):
                h.update(b)
        sha = h.hexdigest()
        asset = f"f-{sha[:16]}-{n}.gz".replace(" ", "_")
        old = prev.get(sha)
        if old:
            e = {"path": rel, "size": os.path.getsize(p), "sha256": sha, "tag": old["tag"], "asset": old["asset"], "gz": old["gz"]}
        else:
            dst = os.path.join(out, asset)
            with open(p, "rb") as fi, gzip.open(dst, "wb", 9) as fo:
                shutil.copyfileobj(fi, fo)
            gz = os.path.getsize(dst)
            new_bytes += gz
            e = {"path": rel, "size": os.path.getsize(p), "sha256": sha, "tag": TAG, "asset": asset, "gz": gz}
        files.append(e)
        print(f"{'NEW ' if e['tag'] == TAG else 'same'} {rel} {e['size'] / 1e6:.1f} MB")
with open(os.path.join(out, f"ArunaGCS-Rust-{V}-files.json"), "w") as f:
    json.dump({"version": V, "files": files}, f, indent=1)
print(f"{len(files)} files, new / changed {new_bytes / 1e6:.1f} MB gz")
