from pathlib import Path
import sys
from check import run
live=Path('check-live-track.py').read_text()
mock=live.split("mock=r'''",1)[1].split("'''",1)[0].split('local meshCalls',1)[0]
src=Path('Rally.client.luau').read_text()
pathFns=src[src.index('local function spline('):src.index('local palette=')]
track=Path('TavushTracks.luau').read_text().split('-- track.points')[0].replace('local World=require(script.Parent:WaitForChild("CinematicWorld"))','')
world=Path(sys.argv[1] if len(sys.argv)>1 else 'CinematicWorld.luau').read_text().split('local World={}',1)[1]
run(mock+pathFns+r'''
math.noise=function(x,y,z) return math.sin(x)*math.cos(y)*.44 + math.cos(x*.53+y*.35+z)*.20 end
task={wait=function() end}
local Mesh={build=function(name,verts,n,indices) assert(#indices/3<=20000);return {} end}
'''+
'local Tracks=(function()\n'+track+'\nreturn Tracks\nend)()\n'+
'local World=(function()\nlocal World={}\n'+world+'\nend)()\n'+r'''
local tr=Tracks[2]
local path=buildPath(tr)
local terrain=World.landscape(tr,{},path.points)
local worstDrop,worstCover=0,-math.huge
local minOuter,maxOuter=math.huge,-math.huge
local n=0
for dist=0,path.length,1.8 do
 local p,t=sample(path,dist)
 local r=flat(t):Cross(Vector3.yAxis)
 for _,offset in ipairs({-26,-24,-21,-19,-16,-13,-10,-6,0,6,10,13,16,19,21,24,26}) do
  local q=p+r*offset
  local y=terrain(q.X,q.Z)
  if math.abs(offset)<=tr.width*.5-.25 then worstCover=math.max(worstCover,y-p.Y) end
  if math.abs(offset)>tr.width*.5 then
   worstDrop=math.max(worstDrop,p.Y-y)
   minOuter=math.min(minOuter,y-p.Y);maxOuter=math.max(maxOuter,y-p.Y)
  end
  n=n+1
 end
end
print(string.format("Debed stress corridor: %d samples, track peak terrain %+0.2f studs, outer verge range %+0.2f ~ %+0.2f studs",n,worstCover,minOuter,maxOuter))
assert(worstCover<.02,"nearby terrain covers the lane")
assert(worstDrop<7.0,"outer verge falls beneath roadway too suddenly")
assert(maxOuter<1.6,"outer verge unexpectedly climbs into the body")
''','Debed high-resolution terrain bench preserves whole-lap clearance and limits outer verge elevation for the car')
