local AssetService=game:GetService("AssetService")
local Mesh={}
function Mesh.available()
 local ok,e=pcall(function() return AssetService:CreateEditableMesh() end)
 if not ok or not e then return false end
 e:Destroy()
 return true
end
function Mesh.build(name,verts,normals,faces,parent,color,material,tint)
 local e
 local success,p=pcall(function()
  e=AssetService:CreateEditableMesh()
  if not e then return nil end
  local lo,hi=verts[1],verts[1]
  for _,v in ipairs(verts) do
   lo=Vector3.new(math.min(lo.X,v.X),math.min(lo.Y,v.Y),math.min(lo.Z,v.Z))
   hi=Vector3.new(math.max(hi.X,v.X),math.max(hi.Y,v.Y),math.max(hi.Z,v.Z))
  end
  local center=(lo+hi)*.5
  local id,ns,cs,ink={},{},{},{}
  for i,v in ipairs(verts) do
   id[i]=e:AddVertex(v-center)
   if normals then ns[i]=e:AddNormal(normals[i]) end
   if tint then
    local entry=tint[i]
    if entry then
     local key=entry[1]
     if not ink[key] then ink[key]=e:AddColor(entry[2],1) end
     cs[i]=ink[key]
    end
   end
  end
  for i=1,#faces,3 do
   local a,b,c=faces[i],faces[i+1],faces[i+2]
   local f=e:AddTriangle(id[a],id[b],id[c])
   if normals then e:SetFaceNormals(f,{ns[a],ns[b],ns[c]}) end
   if tint and cs[a] and cs[b] and cs[c] then e:SetFaceColors(f,{cs[a],cs[b],cs[c]}) end
  end
  local content=Content.fromObject(e)
  local baked,status,opaque=pcall(function() return AssetService:CreateDataModelContentAsync(content) end)
  local options={CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise}
  local m,retain
  if baked and status==Enum.CreateContentResult.Success and typeof(opaque)=="Content" then
   local ok,p=pcall(function() return AssetService:CreateMeshPartAsync(opaque,options) end)
   if ok and p then m=p end
  end
  if not m then m=AssetService:CreateMeshPartAsync(content,options);retain=true end
  m.Name=name;m.CFrame=CFrame.new(center)
  m.Anchored=true;m.CanCollide=false;m.CanTouch=false;m.CanQuery=false
  m.Material=material;m.Color=color;m.Parent=parent
  if not retain then e:Destroy();e=nil end
  return m
 end)
 if not success or not p then
  if e then e:Destroy() end
  return nil, tostring(p)
 end
 return p
end
return Mesh
