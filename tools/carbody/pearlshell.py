"""Builds a car's Pearl shell: its painted body pieces as ONE mesh of our own.

The Pearl finish colours the body point by point, by each point's angle to
the eye and the sun (client PearlShell). That needs an EditableMesh, and
Studio will not make one from a store mesh ("no permission to load asset"),
so the painted pieces are read out of Studio's cache (rbxcache.py), put
together in the space of one of them (the anchor, the first piece listed),
welded, simplified in Blender and written as a generated mesh module
(src/shared/CarMeshes/<Car>Pearl) that each client decodes.

    python3 tools/carbody/pearlshell.py kamri07 Kamri07Pearl [triangles]

assets/cars/<car>/pearl_pieces.json lists the pieces as Studio has them on a
spawned car: name, MeshSize (ms), Size (s) and CFrame components relative to
the anchor (cf). A piece marked "own": true (the bumper the garage's switch
takes off) is simplified by itself, to OWN_TRIANGLES, and written after all the
others, so its triangles are one run at the end: the tool prints it for
PearlShells. Render the car in Studio first so its meshes are cached.
Version 7.00 meshes need DracoPy (see rbxcache.py). PEARLSHELL_INDEX=<file>
keeps the decoded cache's sizes between runs.
One mesh keeps the shell to one of a client's 8 EditableMesh slots, and an
EditableMesh holds at most 20,000 triangles.
"""
import json
import os
import subprocess
import sys
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import meshkit  # noqa: E402
import rbxcache  # noqa: E402

BLENDER = "/opt/homebrew/bin/blender"
OWN_TRIANGLES = 1500  # for the pieces marked "own", on top of the target
SMOOTH_DEG = 40  # normals are smoothed across edges flatter than this

BLENDER_SCRIPT = r'''
import bpy, sys, math
src, dst, target, smooth = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.obj_import(filepath=src, forward_axis='NEGATIVE_Z', up_axis='Y')
ob = bpy.context.selected_objects[0]
bpy.context.view_layer.objects.active = ob
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.remove_doubles(threshold=2e-3); bpy.ops.object.mode_set(mode='OBJECT')
before = len(ob.data.polygons)
ratio = min(1.0, float(target) / max(1, before))
if ratio < 1:
    mod = ob.modifiers.new("dec", "DECIMATE"); mod.ratio = ratio; mod.use_collapse_triangulate = True
    bpy.ops.object.modifier_apply(modifier="dec")
bpy.ops.object.shade_auto_smooth(angle=math.radians(float(smooth)))
print("PEARLSHELL", before, len(ob.data.polygons))
bpy.ops.wm.obj_export(filepath=dst, export_selected_objects=True, forward_axis='NEGATIVE_Z', up_axis='Y', export_materials=False, export_triangulated_mesh=True, export_normals=True, export_uv=False)
'''


def facing(P, F):
    """The mesh's area-weighted face normal, as a unit vector: the way an
    open body panel faces (its winding agrees with the stored normals)."""
    a, b, c = P[F[:, 0]], P[F[:, 1]], P[F[:, 2]]
    n = np.cross(b - a, c - a).sum(0)
    size = np.linalg.norm(n)
    return n / size if size > 0 else n


def index():
    """(path, extents) for every cached mesh. Decoding the whole cache takes
    minutes; PEARLSHELL_INDEX names a pickle to keep it in between cars."""
    import pickle
    keep = os.environ.get("PEARLSHELL_INDEX")
    if keep and os.path.exists(keep):
        return pickle.load(open(keep, "rb"))
    out = []
    for path in rbxcache.entries():
        try:
            r = rbxcache.decode(path)
        except Exception:
            continue
        if r is None:
            continue
        ext = rbxcache.extents(r[0])
        if ext is not None:
            out.append((path, tuple(float(x) for x in ext)))
    if keep:
        pickle.dump(out, open(keep, "wb"))
    return out


def cached(pieces):
    """Each piece's cached store mesh, matched by its MeshSize. A left and a
    right panel are mirror images of the same size (2026-12-19: both Kruzer
    80 rear quarter panels took the left one, and the right side showed the
    door's inside); where sizes tie exactly, the mesh facing the piece's side
    wins. Only exactly: a window frame faces into its opening, and with a
    0.002 margin the Kruzer 80's door frames took their mirror images, 0.1%
    off, and their slanted pillars crossed the windows as bars."""
    found = index()
    exts = np.array([e for _, e in found])
    out = {}
    for p in pieces:
        ms = np.array(p["ms"], dtype=float)
        err = np.abs(exts - ms).max(1) / ms.max()
        j = int(err.argmin())
        if err[j] >= 0.01:
            raise SystemExit(f"{p['n']}: not in Studio's cache (best match off by {err[j]:.3f}); render the car first")
        ties = [int(k) for k in np.flatnonzero(err <= err[j] + 1e-4)]
        side = float(p["cf"][0])
        best, pick = -2.0, None
        for k in ties:
            r = rbxcache.decode(found[k][0])
            if r is None:
                continue
            score = facing(*r)[0] * np.sign(side) if len(ties) > 1 and abs(side) > 0.3 else -err[k]
            if score > best:
                best, pick = score, r
        out[p["n"]] = pick
    return out


def simplified(pieces, meshes, target):
    """The pieces welded into one mesh of about `target` triangles, in the
    anchor's space: points, normals, triangles, and the counts on the way."""
    P_all, F_all, base = [], [], 0
    for p in pieces:
        P, F = meshes[p["n"]]
        lo, hi = P.min(0), P.max(0)
        local = (P - (lo + hi) / 2) * (np.array(p["s"], dtype=float) / (hi - lo))
        cf = np.array(p["cf"], dtype=float)
        world = local @ cf[3:].reshape(3, 3).T + cf[:3]
        P_all.append(world)
        F_all.append(np.asarray(F) + base)
        base += len(P)
    P_all, F_all = np.concatenate(P_all), np.concatenate(F_all)
    tmp = tempfile.mkdtemp(prefix="pearlshell_")
    src, dst, script = (os.path.join(tmp, n) for n in ("in.obj", "out.obj", "run.py"))
    with open(src, "w") as fh:
        fh.write("o shell\n")
        fh.writelines(f"v {x:.5f} {y:.5f} {z:.5f}\n" for x, y, z in P_all)
        fh.writelines(f"f {a + 1} {b + 1} {c + 1}\n" for a, b, c in F_all)
    open(script, "w").write(BLENDER_SCRIPT)
    run = subprocess.run([BLENDER, "-b", "--factory-startup", "--python", script, "--", src, dst, str(target), str(SMOOTH_DEG)], capture_output=True, text=True)
    stats = [line for line in run.stdout.splitlines() if line.startswith("PEARLSHELL")]
    if not stats or not os.path.exists(dst):
        raise SystemExit(run.stdout[-2000:] + run.stderr[-2000:])

    V, N, tris = [], [], []
    for line in open(dst):
        t = line.split()
        if not t:
            continue
        if t[0] == "v":
            V.append([float(x) for x in t[1:4]])
        elif t[0] == "vn":
            N.append([float(x) for x in t[1:4]])
        elif t[0] == "f":
            corner = []
            for c in t[1:4]:
                a = c.split("/")
                corner.append((int(a[0]) - 1, int(a[-1]) - 1, 0))
            tris.append(corner)
    _, before, after = stats[0].split()
    return np.array(V), np.array(N), np.array(tris, dtype=np.int64), len(F_all), int(before), int(after)


def main():
    car, name = sys.argv[1], sys.argv[2]
    target = int(sys.argv[3]) if len(sys.argv) > 3 else 12000
    pieces = json.load(open(os.path.join(ROOT, "assets", "cars", car, "pearl_pieces.json")))
    meshes = cached(pieces)
    own = [p for p in pieces if p.get("own")]
    V, N, tris, store, before, after = simplified([p for p in pieces if not p.get("own")], meshes, target)
    if own:
        v, n, t, st, be, af = simplified(own, meshes, OWN_TRIANGLES)
        print(f"{car}: own pieces {' '.join(p['n'] for p in own)}: first = {after}, count = {af}")
        tris = np.concatenate([tris, t + np.array([len(V), len(N), 0])])
        V, N = np.concatenate([V, v]), np.concatenate([N, n])
        store, before, after = store + st, before + be, after + af
    lo, hi = V.min(0), V.max(0)
    piece = meshkit.Piece("Shell", V - (lo + hi) / 2, N, np.zeros((1, 2)), tris, hi - lo, (lo + hi) / 2)
    folder = os.path.join(ROOT, "src", "shared", "CarMeshes", name)
    meshkit.write_luau(folder, "pearlshell", [
        f"The Pearl shell of {car}: its {len(pieces)} painted pieces as one mesh (python3 tools/carbody/pearlshell.py {car} {name} {target}).",
        f"{store} store triangles, {before} welded, {after} after simplifying; {len(V)} points.",
        f"Its space is the anchor piece's ({pieces[0]['n']}), in studs: sizeM and offsetM here are studs, not metres.",
        "Pieces: " + " ".join(p["n"] for p in pieces),
    ], [piece])
    print(f"{car}: {store} tris -> {after}; {len(V)} points, {len(N)} normals; size {np.round(hi - lo, 3)} offset {np.round((lo + hi) / 2, 3)}")


if __name__ == "__main__":
    main()
