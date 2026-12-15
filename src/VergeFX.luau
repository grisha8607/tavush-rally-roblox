-- Wind-lean near grass. Reusable mesh clumps, inactive outside the camera radius.
local Mesh=require(script.Parent:WaitForChild("CinematicMesh"))
local Verge={}
local V,C=Vector3.new,Color3.fromRGB
local CF=CFrame.new
local UP=V(0,1,0)
local tau=6.28318530718
local templates={}
local palettes={
 asphalt={C(57,69,46),C(93,112,68),C(143,149,91),C(171,152,94)},
 gravel={C(44,63,45),C(65,97,62),C(114,137,75),C(153,154,90)},
}
local function tuft(surface,i)
 local key=surface..i
 local cached=templates[key]
 if cached~=nil then return cached end
 local rng=Random.new(i*93+(surface=="asphalt" and 200 or 400))
 local p,n,f,colors={},{},{},{}
 local inks=palettes[surface]
 for blade=1,16+i*4 do
  local h=rng:NextNumber(.36,1.22)
  local heading=rng:NextNumber(0,tau)
  local dir=V(math.cos(heading),0,math.sin(heading))
  local bladeNormal=-dir
  local across=dir:Cross(UP)
  local origin=V(rng:NextNumber(-.75,.75),rng:NextNumber(-.10,.10),rng:NextNumber(-.55,.55))
  local w=rng:NextNumber(.018,.064)
  local curl=rng:NextNumber(.15,.55)
  local first=#p+1
  for k=0,3 do
   local t=k/3
   local mid=origin+UP*(h*t)+dir*(curl*t*t)
   local taper=math.max(.072,(1-t)^.57)
   local tint=math.min(4,math.floor(t*2)+(blade%5==0 and 2 or 1))
   local normal=(bladeNormal+UP*(.08+t*.36)).Unit
   for _,side in ipairs({-1,1}) do
    p[#p+1]=mid+across*w*taper*side
    n[#n+1]=normal
    colors[#colors+1]={i*8+tint,inks[tint]}
   end
  end
  for k=0,2 do
   local a=first+k*2
   for _,ix in ipairs({a,a+2,a+1,a+1,a+2,a+3}) do f[#f+1]=ix end
  end
 end
 local template=Mesh.build("Verge blades",p,n,f,nil,C(255,255,255),Enum.Material.Grass,colors)
 if not template then template=Mesh.build("Verge blades",p,n,f,nil,inks[2],Enum.Material.Grass) end
 if template then template.DoubleSided=true;template.CastShadow=false end
 templates[key]=template or false
 return templates[key]
end
function Verge.build(track,path,sample,ground,folder)
 if track.surface=="sand" or not ground or not Mesh.available() then return nil end
 local cluster=Instance.new("Folder");cluster.Name="Wind / close verge";cluster.Parent=folder
 local rng=Random.new(track.surface=="gravel" and 16931 or 29182)
 local result={}
 local count=math.min(96,math.floor(path.length/19))
 for i=1,count do
  local s=(i-1+rng:NextNumber(-.38,.38))*path.length/count
  local at,t=sample(path,s)
  local v=V(t.X,0,t.Z).Unit
  local right=v:Cross(UP)
  local side=i%2==0 and -1 or 1
  local bunch=1+(i%4==0 and 1 or 0)
  for j=1,bunch do
   local gap=track.surface=="asphalt" and 4.7 or 2.9
   local offset=track.width*.5+gap+rng:NextNumber(.6,9.3)+j*.34
   local cell=at+right*(offset*side)+v*rng:NextNumber(-2.2,2.2)
   local height=ground(cell.X,cell.Z)
   local style=(i+j)%3+1
   local source=tuft(track.surface,style)
   if source then
    local piece=source:Clone()
    local grow=rng:NextNumber(.72,1.45)*(track.surface=="gravel" and 1.12 or 1)
    piece.Size=piece.Size*grow
    local root=V(cell.X,height-.08,cell.Z)
    local frame=CF(root)*CFrame.Angles(0,rng:NextNumber(0,tau),0)
    local lift=CF(source.Position*grow)
    piece.CFrame=frame*lift
    piece.Parent=cluster
    result[#result+1]={piece=piece,root=root,frame=frame,offset=lift,phase=rng:NextNumber(0,tau)}
   end
  end
 end
 return result
end
function Verge.wind(blades,t,eye)
 for _,b in ipairs(blades or {}) do
  local d=(b.root-eye).Magnitude
  if d<125 then
   local w=math.sin(t*1.78+b.phase+b.root.X*.018)+.34*math.sin(t*4.52+b.phase)
   b.piece.CFrame=b.frame*CFrame.Angles(.059*w,0,.076*w)*b.offset
  end
 end
end
return Verge
