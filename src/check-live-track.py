from check import run
from pathlib import Path
src=Path('Rally.client.luau').read_text()
pathFns=src[src.index('local function spline('):src.index('local palette=')]
track=Path('TavushTracks.luau').read_text()
track=track[:track.index('-- track.points')].replace('local World=require(script.Parent:WaitForChild("CinematicWorld"))','')
live=Path('LiveTrack.luau').read_text().split('\n',1)[1]
mock=r'''
local K={}
local function v(x,y,z)return setmetatable({X=x,Y=y,Z=z},K) end
K.__index=function(o,k)
 if k=="Magnitude" then return (o.X^2+o.Y^2+o.Z^2)^.5
 elseif k=="Unit" then return o*(1/o.Magnitude)
 else return K[k] end
end
K.__add=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
K.__sub=function(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
K.__unm=function(a)return v(-a.X,-a.Y,-a.Z) end
K.__mul=function(a,b)return v(a.X*b,a.Y*b,a.Z*b) end
function K:Lerp(t,a)return self+(t-self)*a end
function K:Cross(b) return v(self.Y*b.Z-self.Z*b.Y,self.Z*b.X-self.X*b.Z,self.X*b.Y-self.Y*b.X) end
function K:Dot(b)return self.X*b.X+self.Y*b.Y+self.Z*b.Z end
Vector3={new=v,yAxis=v(0,1,0)}
Vector2={new=function(...) return {...} end}
UDim2={fromScale=function(...) return {...} end}
Color3={fromRGB=v}
math.clamp=function(x,a,b)return math.max(a,math.min(x,b))end
Enum={Material=setmetatable({},{__index=function(_,k)return k end}),SurfaceType={Smooth=1},NormalId={Back=1},Font={GothamBlack=1}}
local objects={}
Instance={new=function(name) local o={ClassName=name,Destroy=function(self) self.destroyed=true end}; objects[#objects+1]=o;return o end}
Random={new=function(seed)
 return {NextNumber=function(self,a,b)
  seed=(seed*48271)%2147483647;local f=seed/2147483647
  if not a then return f end
  return a+(b-a)*f
 end}
end}
local Frame={}
Frame.__mul=function(a,b)return setmetatable({Position=a.Position+b.Position},Frame) end
local function cf(p)return setmetatable({Position=p},Frame) end
Frame.__index=Frame
function Frame:PointToWorldSpace(p) return self.Position+p end
CFrame={new=function(x,y,z)return cf(type(x)=="table" and x or v(x,y,z)) end,lookAt=function(p)return cf(p) end,Angles=function()return cf(v(0,0,0)) end}
local function unit(x) return x.Magnitude>1e-5 and x.Unit or v(0,0,-1) end
local function flat(x) return unit(v(x.X,0,x.Z)) end
local meshCalls=0
local meshNames={}
local scenicNames={}
local Mesh={build=function(name,verts,n,indices)
 if n then assert(#verts==#n) end
 assert(#indices>0 and #indices%3==0)
 for i=1,#indices,3 do
  local a,b,c=verts[indices[i]],verts[indices[i+1]],verts[indices[i+2]]
  assert(a and b and c)
  local normal=(b-a):Cross(c-a)
  if n then assert(normal.Y>.0001, name.." has a folded marking");assert(n[indices[i]].Y>.80)
  else assert(normal.Magnitude>.0001) end
 end
 meshCalls=meshCalls+1
 meshNames[name]=true
 local m=Instance.new("MockMesh");m.Clone=function(self) return Instance.new("MockMesh") end;return m
end}
'''
run(mock+pathFns+'\nlocal Tracks=(function()\n'+track+'\nreturn Tracks\nend)()\nlocal Live=(function()\n'+live+'\nend)()\n'+r'''
for i,track in ipairs(Tracks) do
 local route=buildPath(track)
 local old=meshCalls
 local markings=Live.markings(track,route,sample,{})
 assert(markings==(i==1))
 assert(meshCalls-old==(i==1 and 4 or (i==2 and 1 or 0)))
 local blank=#objects
 local flags,stations=Live.dress(track,route,sample,function() return 0 end,{})
 local poles, finials = 0,0
 for j=blank+1,#objects do
   local o=objects[j]
   if o.Name then scenicNames[o.Name]=(scenicNames[o.Name] or 0)+1 end
   if o.Name=="Marshal flag pole" then poles=poles+1 end
   if o.Name=="Turquoise gate finial" then finials=finials+1 end
 end
 assert(#flags==(i==3 and 48 or 12) and poles==#flags)
 assert(finials==(i==3 and 48 or 0))
 if i==3 then
  assert(#stations==24)
  for k,station in ipairs(stations) do assert(math.abs(station-((12+(k-1)*route.length/24)%route.length))<.0001) end
  assert(meshCalls==old,"sand stage should have no verge or road meshes")
  for _,f in ipairs(flags) do
    assert(f.a.Color.X<50 and f.a.Color.Y>220 and f.a.Color.Z>200,"flag must be turquoise")
    assert(f.a.Size.Y>1.8,"turquoise flag cloth must be large enough to spot")
  end
 end
 local before=flags[1].a.CFrame
 Live.wind(flags,2,flags[1].anchor.Position)
 assert(flags[1].a.CFrame~=before)
 local dust=Live.makeDust(track,{},2.4,3.2,1.42)
 assert(#dust==2)
 Live.updateDust(dust,track,65,0,0)
 assert(dust[1].Enabled==(i~=1))
 Live.updateDust(dust,track,65,.4,0)
 assert(dust[1].Enabled)
 Live.updateDust(dust,track,65,.4,3)
 assert(not dust[1].Enabled)
 end
assert(meshCalls>6 and meshCalls<70,"unexpected scenic mesh count: "..meshCalls)
assert(meshNames["Verge | native grasses"])
assert(scenicNames["Stage wayfinding"]==2 and scenicNames["Gantry steel chord"]==4)
assert(scenicNames["Debed cantilever deck"]==1 and scenicNames["Debed folded shale"]==30)
assert(scenicNames["Saffron sandstone window | stratum"]==12 and scenicNames["Saffron sandstone window | crown"]==1)
for _,o in ipairs(objects) do if o.ClassName=="Part" then assert(not o.CanCollide and not o.CanTouch and not o.CanQuery) end end
assert(meshNames["Broken rain sheen"] and meshNames["Warm traces in rain sheen"])
assert(scenicNames["Debed overlook board"]==1 and scenicNames["Overlook | slate base"]>12)
''','wet sheen and readable highway paint, layered overlook, unmarked sand with 24 turquoise gates, wind and surface effects')
