-- Step 1 of shadows.py: every car's pieces as the game builds them, and which
-- are painted or can be taken off by a mod. Run in Edit with execute_luau; the
-- two texts come back as attributes on ReplicatedStorage.ShadowDump (P1, P2...
-- are pieces.txt in parts, Flags is flags.txt). Delete the folder after.
local Sh=game.ReplicatedStorage.Shared
local CL=require(Sh.ConfigLoader) local VR=require(Sh.VehicleRig) local CC=require(Sh.CarCatalog) local CM=require(Sh.CarMods)
local A=game:GetService("AssetService")
local cars=CC.cars
local list={}
for id,e in cars do if type(e)=="table" and e.body then table.insert(list,id) end end table.sort(list)
local need={}
for _,id in list do local e=CL.entry(id) for _,l in {e.body.pieces,e.body.wheelPieces} do for _,p in l do if p.meshId then need[p.meshId]=true end end end end
local q={} for k in need do table.insert(q,k) end
local ms={} local live=0 local fail=0
for _,k in q do while live>=24 do task.wait() end live+=1 task.spawn(function() local ok,m=pcall(function() return A:CreateMeshPartAsync(Content.fromAssetId(k),{CollisionFidelity=Enum.CollisionFidelity.Box}) end) if ok then ms[k]=m.MeshSize m:Destroy() else fail+=1 end live-=1 end) end
while live>0 do task.wait() end
local function r(x) return (string.format("%.3f",x):gsub("%.?0+$","")) end
local lines={}
for _,id in list do local e=CL.entry(id) local cfg=CL.forCar(id) local k=VR.scaleOf(e) local mps=cfg.units.metersPerStud
 table.insert(lines,"#"..id)
 local function add(p,cf,name) local s=p.meshId and ms[p.meshId] local c={cf:GetComponents()} for i,v in c do c[i]=r(v) end
  table.insert(lines,table.concat({name,s and (r(s.X)..","..r(s.Y)..","..r(s.Z)) or "-",r(p.sizeM[1]*k/mps)..","..r(p.sizeM[2]*k/mps)..","..r(p.sizeM[3]*k/mps),r(p.transparency or 0),(p.castShadow~=false and p.lamp==nil) and "1" or "0",table.concat(c,",")},"|")) end
 for _,p in e.body.pieces do add(p,VR.pieceCFrame(p,mps,false,k),p.name) end
 for _,w in VR.WHEELS do local at=VR.wheelCentreCarM(cfg,w)*(1/mps) for _,p in e.body.wheelPieces do add(p,CFrame.new(at)*VR.pieceCFrame(p,mps,w.x>0,k),p.name.."_"..w.name) end end end
local flags={}
for _,id in list do local e=cars[id]
 local p={} for _,l in {e.body.pieces,e.body.wheelPieces} do for _,x in l do if x.paint then table.insert(p,x.name) end end end
 local h={} local ok,k=pcall(CM.kitOf,id)
 if ok and k then for _,opts in k.hides do for _,l in opts do for _,n in l do h[n]=true end end end for _,m in k.misc do for _,n in m.hides do h[n]=true end end for whole in (k.splits or {}) do h[whole]=true end end
 local hl={} for n in h do table.insert(hl,n) end
 table.insert(flags,id.."|"..table.concat(p,",").."|"..table.concat(hl,",").."|") end
local s=table.concat(lines,"\n")
local v=game.ReplicatedStorage:FindFirstChild("ShadowDump") or Instance.new("Folder") v.Name="ShadowDump" v.Parent=game.ReplicatedStorage
for i=1,math.ceil(#s/90000) do v:SetAttribute("P"..i,s:sub((i-1)*90000+1,i*90000)) end
v:SetAttribute("Flags",table.concat(flags,"\n"))
return "meshes not loaded "..fail..", pieces "..#s.." characters"
