#!/usr/bin/env python3
"""Push changed sources into Studio through the MCP's execute_luau, as line patches.

For when the Rojo plugin has lost its connection (it needs a click on
Connect, after `rojo serve` restarts; nothing can click it from an agent)
and the owner is away: the session's edits are written straight into the
Edit datamodel's Source, so Play can be restarted on them. Studio must
hold the baseline's sources exactly (each patch checks the byte length
before and after and writes nothing on a mismatch). When the owner
reconnects Rojo it finds the place already matching.

  studio_patch.py init     baseline = git HEAD for every src file
  studio_patch.py plan     writes chunk_N.luau for what changed since the baseline
  studio_patch.py commit   baseline = working copy (once every chunk reported ok)

Run each chunk_N.luau with execute_luau in the Edit datamodel (Play
stopped), in order; each returns a line per file: ok, new, same, or
MISSING / BASE MISMATCH / LENGTH. The work folder is STUDIO_PATCH_DIR, or
hajwala-studio-patch in the system's temp folder.
"""
import difflib, os, subprocess, sys, json, tempfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HERE = os.environ.get("STUDIO_PATCH_DIR") or os.path.join(tempfile.gettempdir(), "hajwala-studio-patch")
os.makedirs(HERE, exist_ok=True)
BASE = os.path.join(HERE, "base")
LIMIT = 16000  # characters of Luau per chunk
SKIP = {"src/server/RigBuilder.luau", "src/shared/CarCatalog.luau", "src/shared/VehicleRig.luau", "src/shared/Tests/VehicleRig.spec.luau"}
ROOTS = {
    "src/client": ("StarterPlayer", ["StarterPlayerScripts", "Client"]),
    "src/shared": ("ReplicatedStorage", ["Shared"]),
    "src/server": ("ServerScriptService", ["Server"]),
}

def files():
    out = subprocess.check_output(["git", "-C", REPO, "ls-files", "-co", "--exclude-standard", "src"], text=True)
    return sorted(f for f in out.splitlines() if f.endswith(".luau") and f not in SKIP)

def target(path):
    for root, (service, base) in ROOTS.items():
        if path.startswith(root + "/"):
            rel = path[len(root) + 1:]
            parts = rel.split("/")
            name = parts[-1]
            cls = "ModuleScript"
            for suffix, c in ((".client.luau", "LocalScript"), (".server.luau", "Script"), (".luau", "ModuleScript")):
                if name.endswith(suffix):
                    name, cls = name[: -len(suffix)], c
                    break
            segs = base + parts[:-1] + ([] if name == "init" else [name])
            return service, segs, cls
    raise SystemExit("no target for " + path)

def lua_str(s):
    level = 0
    while ("]" + "=" * level + "]") in s or s.endswith("]" + "=" * level):
        level += 1
    eq = "=" * level
    return "[" + eq + "[\n" + s + "]" + eq + "]"

def read(p):
    with open(p, encoding="utf-8") as f:
        return f.read()

def base_path(f):
    return os.path.join(BASE, f)

def cmd_init():
    for f in files():
        try:
            data = subprocess.check_output(["git", "-C", REPO, "show", "HEAD:" + f], stderr=subprocess.DEVNULL)
        except subprocess.CalledProcessError:
            continue
        os.makedirs(os.path.dirname(base_path(f)), exist_ok=True)
        with open(base_path(f), "wb") as o:
            o.write(data)
    print("baseline written")

HEADER = '''local function at(service: string, segs: {string}): Instance?
	local o: Instance? = game:GetService(service)
	for _, s in segs do
		o = o and o:FindFirstChild(s)
	end
	return o
end
local report = {}
local function patch(service: string, segs: {string}, was: number, now: number, ops: {{any}})
	local m = at(service, segs) :: any
	local name = table.concat(segs, "/")
	if not m then table.insert(report, "MISSING " .. name) return end
	local src: string = m.Source
	if #src == now then table.insert(report, "same " .. name) return end
	if #src ~= was then table.insert(report, "BASE MISMATCH " .. name .. " studio=" .. #src .. " base=" .. was) return end
	local lines = string.split(src, "\\n")
	for i = #ops, 1, -1 do
		local op = ops[i]
		local from, count, text = op[1], op[2], op[3]
		for _ = 1, count do table.remove(lines, from) end
		if text ~= nil then
			local add = string.split(text, "\\n")
			for k = #add, 1, -1 do table.insert(lines, from, add[k]) end
		end
	end
	local out = table.concat(lines, "\\n")
	if #out ~= now then table.insert(report, "LENGTH " .. #out .. "~=" .. now .. " " .. name) return end
	m.Source = out
	table.insert(report, "ok " .. name)
end
local function create(service: string, segs: {string}, cls: string, text: string)
	local parent: Instance = game:GetService(service)
	for i = 1, #segs - 1 do
		local nxt = parent:FindFirstChild(segs[i])
		if not nxt then
			nxt = Instance.new("Folder"); nxt.Name = segs[i]; nxt.Parent = parent
		end
		parent = nxt :: Instance
	end
	local name = segs[#segs]
	local m = parent:FindFirstChild(name) :: any
	if not m then
		m = Instance.new(cls); m.Name = name; m.Parent = parent
	end
	m.Source = text
	table.insert(report, "new " .. table.concat(segs, "/") .. " " .. #text)
end
'''

def cmd_plan():
    for old in os.listdir(HERE):
        if old.startswith("chunk_") and old.endswith(".luau"):
            os.remove(os.path.join(HERE, old))
    calls = []
    for f in files():
        new = read(os.path.join(REPO, f))
        service, segs, cls = target(f)
        segl = "{" + ", ".join(json.dumps(s) for s in segs) + "}"
        if not os.path.exists(base_path(f)):
            calls.append((f, f"create({json.dumps(service)}, {segl}, {json.dumps(cls)}, {lua_str(new)})\n"))
            continue
        old = read(base_path(f))
        if old == new:
            continue
        a, b = old.split("\n"), new.split("\n")
        ops = []
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
            if tag == "equal":
                continue
            text = "nil" if j1 == j2 else lua_str("\n".join(b[j1:j2]))
            ops.append(f"{{{i1 + 1}, {i2 - i1}, {text}}}")
        calls.append((f, f"patch({json.dumps(service)}, {segl}, {len(old.encode())}, {len(new.encode())}, {{\n" + ",\n".join(ops) + "\n})\n"))
    chunks, cur = [], ""
    for f, c in calls:
        if cur and len(cur) + len(c) > LIMIT:
            chunks.append(cur)
            cur = ""
        cur += c
    if cur:
        chunks.append(cur)
    for i, c in enumerate(chunks):
        with open(os.path.join(HERE, f"chunk_{i + 1}.luau"), "w", encoding="utf-8") as o:
            o.write(HEADER + c + 'return table.concat(report, "\\n")\n')
    print(f"{len(calls)} files in {len(chunks)} chunks:", [len(c) for c in chunks])
    for f, c in calls:
        print(" ", f, len(c))

def cmd_commit():
    import shutil
    for f in files():
        os.makedirs(os.path.dirname(base_path(f)), exist_ok=True)
        shutil.copyfile(os.path.join(REPO, f), base_path(f))
    print("baseline = working copy")

{"init": cmd_init, "plan": cmd_plan, "commit": cmd_commit}[sys.argv[1]]()
