"""Which pieces of each car need not cast a shadow (src/shared/CarShadows.luau).

A car's shadow is drawn four times a frame, a draw for each piece that
casts. This holds every car's outline against the light from 42 sides and
lists the pieces that can go without the outline moving: a piece goes only if
what it covers is covered by others, with the car's removable panels on and
with them all off. Painted panels, see-through pieces and wheels always cast.

Run it again when a car is added or its pieces change:

 1. In Studio, with every car's model seen once (so its meshes are in the
    cache), run `shadows_dump.luau` with execute_luau in Edit and save its two
    texts as WORK/pieces.txt and WORK/flags.txt.
 2. With Blender's own Python (it has numpy, and its Draco library reads the
    cache's newest mesh format, so nothing is downloaded):
      PY=/Applications/Blender.app/Contents/Resources/*/python/bin/python3*
      for k in 0 1 2 3; do $PY tools/carbody/shadows.py index WORK $k 4 & done; wait
      $PY tools/carbody/shadows.py solve WORK
 3. The solve writes src/shared/CarShadows.luau. Run the specs.

A piece whose mesh is not in the cache keeps casting.
"""
import ctypes
import fnmatch
import glob
import os
import pickle
import struct
import sys
from multiprocessing import Pool

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rbxcache

LIB = glob.glob("/Applications/Blender.app/Contents/Resources/*/scripts/addons_core/io_scene_gltf2/libbf_intern_draco_bridge.dylib")[0]
L=ctypes.CDLL(LIB)
v=ctypes.c_void_p;s=ctypes.c_size_t;u=ctypes.c_uint32;b=ctypes.c_bool
L.decoderCreate.restype=v
L.decoderRelease.argtypes=[v]
L.decoderDecode.restype=b;L.decoderDecode.argtypes=[v,v,s]
for n in("decoderGetVertexCount","decoderGetIndexCount"):
    getattr(L,n).restype=u;getattr(L,n).argtypes=[v]
L.decoderReadAttribute.restype=b;L.decoderReadAttribute.argtypes=[v,u,s,ctypes.c_char_p]
L.decoderGetAttributeByteLength.restype=s;L.decoderGetAttributeByteLength.argtypes=[v,u]
L.decoderCopyAttribute.argtypes=[v,u,v]
L.decoderReadIndices.restype=b;L.decoderReadIndices.argtypes=[v,s]
L.decoderGetIndicesByteLength.restype=s;L.decoderGetIndicesByteLength.argtypes=[v]
L.decoderCopyIndices.argtypes=[v,v]
def draco(data):
    d=L.decoderCreate()
    try:
        if not L.decoderDecode(d,ctypes.cast(ctypes.c_char_p(data),v),len(data)): return None
        pts=None
        for a in range(6):
            if L.decoderReadAttribute(d,a,5126,b"VEC3"):
                n=L.decoderGetAttributeByteLength(d,a)
                x=np.empty(n//4,dtype="<f4");L.decoderCopyAttribute(d,a,x.ctypes.data_as(v))
                pts=x.reshape(-1,3).astype(float);break
        if pts is None or not L.decoderReadIndices(d,5125): return None
        n=L.decoderGetIndicesByteLength(d)
        f=np.empty(n//4,dtype="<u4");L.decoderCopyIndices(d,f.ctypes.data_as(v))
        return pts,f.reshape(-1,3).astype(np.int64)
    finally: L.decoderRelease(d)

def v7(b):
    ch=rbxcache.chunks(b)
    if "COREMESH" not in ch: return None
    d=ch["COREMESH"][1]; r=draco(d[d.find(b"DRACO"):])
    if r is None: return None
    p,f=r
    if "LODS" in ch:
        l=ch["LODS"][1]; _,_,n=struct.unpack_from("<HBI",l,0); o=struct.unpack_from(f"<{n}I",l,7)
        if n>=2 and 0<o[1]<=len(f): f=f[o[0]:o[1]]
    return p,f,None

def index(work, k, n):
    """One part in `n` of the cache, decoded, to WORK/idx<k>.pkl."""
    rbxcache.decode_v7 = v7
    out = []
    for i, p in enumerate(rbxcache.entries()):
        if i % n != k:
            continue
        try:
            r = rbxcache.decode(p)
        except Exception:
            continue
        e = rbxcache.extents(r[0]) if r else None
        if e is not None:
            out.append((p, tuple(map(float, e)), r[0].astype("f4"), r[1].astype("i4")))
    pickle.dump(out, open(os.path.join(work, f"idx{k}.pkl"), "wb"))
    print("indexed", k, len(out))


PX=0.107 # studs: 3 cm
THR=4 # pixels of outline a piece may take with it, in any one view
WH=("_FL","_FR","_RL","_RR")
def views():
    out=[]
    for el in (4,15,35,60):
        for az in range(0,180 if el<5 else 360,30):
            e,a=np.radians(el),np.radians(az)
            d=np.array([np.cos(e)*np.sin(a),np.sin(e),np.cos(e)*np.cos(a)])
            r=np.cross([0,1,0],d);r/=np.linalg.norm(r);u=np.cross(d,r);out.append((r,u))
    return out
V=views()
def facing(P,F):
    a,b,c=P[F[:,0]],P[F[:,1]],P[F[:,2]];n=np.cross(b-a,c-a).sum(0);s=np.linalg.norm(n);return n/s if s>0 else n
def run(a):
    car,ps,meshes,paint,hides=a
    rng=np.random.default_rng(1)
    it=[]
    for q,p in enumerate(ps):
        m=meshes.get(q)
        if m is None or not p["c"] or p["t"]>=1: continue
        P,F=m;P=P.astype(float);lo,hi=P.min(0),P.max(0)
        W=((P-(lo+hi)/2)*(p["s"]/(hi-lo)))@p["cf"][3:].reshape(3,3).T+p["cf"][:3]
        A,B,C=W[F[:,0]],W[F[:,1]],W[F[:,2]]
        ar=np.linalg.norm(np.cross(B-A,C-A),axis=1)/2
        n=np.ceil(ar/(PX*PX)*5).astype(int);ix=np.repeat(np.arange(len(F)),n)
        r1=np.sqrt(rng.random(len(ix)))[:,None];r2=rng.random(len(ix))[:,None]
        pts=np.concatenate([W,(A+B)/2,(B+C)/2,(C+A)/2,(1-r1)*A[ix]+r1*(1-r2)*B[ix]+r1*r2*C[ix]])
        it.append(dict(n=p["n"],tri=len(F),t=p["t"],pts=pts,wheel=p["n"].endswith(WH),paint=p["n"] in paint,off=any(fnmatch.fnmatch(p["n"],h) for h in hides)))
    N=560;H=N//2
    pix=[] # per item per view: raw idx, dilated idx
    for i in it:
        raw=[];dil=[]
        for r,u in V:
            x=np.clip((i["pts"]@r/PX).astype(int)+H,2,N-3);y=np.clip((i["pts"]@u/PX).astype(int)+H,2,N-3)
            k=np.unique(x*N+y);raw.append(k)
            g=np.zeros(N*N,bool)
            for d in(0,1,-1,N,-N): g[k+d]=True
            dil.append(np.flatnonzero(g))
        pix.append((raw,dil))
    cnt=np.zeros((2,len(V),N*N),np.int16)
    for i,(raw,dil) in zip(it,pix):
        if i["wheel"] or i["t"]>0: continue
        for s in (0,1):
            if s and i["off"]: continue
            for v in range(len(V)): cnt[s,v][dil[v]]+=1
    gone=[];worst=0
    for q in sorted(range(len(it)),key=lambda q:-it[q]["tri"]):
        i=it[q]
        if i["wheel"] or i["paint"] or i["t"]>0: continue
        raw,dil=pix[q];ok=True;w=0
        for s in (0,1):
            own=0 if (s and i["off"]) else 1
            for v in range(len(V)):
                # (a removable panel is only judged with the others on)
                if s and i["off"]: continue
                lost=int((cnt[s,v][raw[v]]<=own).sum());w=max(w,lost)
                if lost>THR: ok=False;break
            if not ok: break
        if ok:
            gone.append((i["n"],i["tri"]));worst=max(worst,w)
            for s in (0,1):
                if s and i["off"]: continue
                for v in range(len(V)): cnt[s,v][dil[v]]-=1
    # total loss against everything casting
    return car,len(it),sum(i["tri"] for i in it),gone,[ (i["n"],i["tri"]) for i in it if not i["wheel"] and i["n"] not in {g[0] for g in gone}]

def pieces(work):
    cars, cur = {}, None
    for l in open(os.path.join(work, "pieces.txt")):
        l = l.strip()
        if not l:
            continue
        if l[0] == "#":
            cur = cars.setdefault(l[1:], [])
            continue
        n, ms, s, t, c, cf = l.split("|")
        nums = lambda x: np.array([float(v) for v in x.split(",")])
        cur.append(dict(n=n, ms=None if ms == "-" else nums(ms), s=nums(s), t=float(t), c=c == "1", cf=nums(cf)))
    return cars


def solve(work):
    idx = []
    for f in sorted(glob.glob(os.path.join(work, "idx*.pkl"))):
        idx += pickle.load(open(f, "rb"))
    cars = pieces(work)
    E=np.array([e for _,e,_,_ in idx])
    fl={l.split("|")[0]:l.split("|") for l in open(os.path.join(work, "flags.txt"))}
    jobs=[]
    for car,ps in cars.items():
        ms={}
        for q,p in enumerate(ps):
            if p["ms"] is None: continue
            err=np.abs(E-p["ms"]).max(1)/p["ms"].max();j=int(err.argmin())
            if err[j]>.01: continue
            ties=[int(k) for k in np.flatnonzero(err<=err[j]+1e-4)];side=p["cf"][0]
            if len(ties)>1 and abs(side)>.3: j=max(ties,key=lambda k:facing(idx[k][2].astype(float),idx[k][3])[0]*np.sign(side)*p["cf"][3])
            ms[q]=(idx[j][2],idx[j][3])
        f=fl[car];jobs.append((car,ps,ms,set(f[1].split(",")),[h for h in f[2].split(",") if h]))
    res={}
    with Pool(5) as po:
        for car,n,tri,gone,kept in po.imap_unordered(run,jobs,chunksize=1):
            g=sum(x[1] for x in gone);res[car]=gone
            print(f"{car:14s} casting {n:3d}->{n-len(gone):3d}  tris {tri:6d}->{tri-g:6d}",flush=True)
    write(res)


def write(res):
    """Puts the lists into CarShadows.luau, between its two marks."""
    out = []
    for car in sorted(res):
        if not res[car]:
            continue
        out.append(f"\t{car} = {{")
        line = "\t\t"
        for name in sorted(x[0] for x in res[car]):
            word = f'"{name}", '
            if len(line) + len(word) > 118:
                out.append(line.rstrip())
                line = "\t\t"
            line += word
        out.append(line.rstrip())
        out.append("\t},")
    path = os.path.join(HERE, "..", "..", "src", "shared", "CarShadows.luau")
    s = open(path).read()
    a = s.index("CarShadows.idle = {\n") + len("CarShadows.idle = {\n")
    b = s.index("} :: { [string]: { string } }")
    open(path, "w").write(s[:a] + "\n".join(out) + "\n" + s[b:])


if __name__ == "__main__":
    if sys.argv[1] == "index":
        index(sys.argv[2], int(sys.argv[3]), int(sys.argv[4]))
    else:
        solve(sys.argv[2])
