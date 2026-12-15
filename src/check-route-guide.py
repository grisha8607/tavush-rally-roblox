from pathlib import Path
from check import run
code=Path('DuneGuide.luau').read_text()
live=Path('LiveTrack.luau').read_text().split('\n',1)[1]
mock=Path('check-live-track.py').read_text().split("mock=r'''")[1].split("'''")[0]
src=Path('Rally.client.luau').read_text()
lighting=src[src.index('local lightingStyles={'):src.index('local function guiText')]
assert 'guideAngle=Guide.smooth' in src and 'arrow.Rotation=math.deg' in src
assert 'WorldToViewportPoint' not in src and 'waypointText.Text=' not in src
run(mock+'''
math.atan2=math.atan
local Guide=(function()
'''+code+'''
end)()
local Live=(function()
'''+live+'''
end)()
local track={surface="sand",width=39,groundY=1}
local path={length=1440}
local function sample(_,s)return v(s%1440,0,0),v(1,0,0)end
local _,stations=Live.dress(track,path,sample,nil,{})
assert(#stations==24 and stations[1]==12 and stations[24]==1392)
local function at(s,lane)return Guide.station(stations,path.length,s,lane,track.width)end
assert(at(-10,0)==12 and at(8,0)==12)
assert(at(10,0)==72 and at(10,29)==12)
assert(at(31,35)==72)
assert(at(1394,0)==1452 and at(1439.8,29)==1452 and at(1458,0)==1512)
local f=function(x,z)return Guide.angle(0,-1,x,z)end
assert(f(0,-5)==0 and math.abs(f(5,0)-math.pi/2)<.00001)
assert(math.abs(f(-5,0)+math.pi/2)<.00001 and math.abs(f(0,5))==math.pi)
assert(Guide.angle(1,0,0,40)>0 and Guide.angle(-1,0,0,40)<0 and f(.05,.01)==0)
assert(math.abs(Guide.smooth(math.rad(179),math.rad(-179),1/60))>math.rad(177))
local x=0
for i=1,60 do x=Guide.smooth(x,math.pi/2,1/60) end
assert(math.abs(x-math.pi/2)<.0001)
''','real 24 flag stations, precise passage, seam, sideways and car-relative arrows')
run(mock+'''
local Lighting={}
local function make(name,parent,properties)return properties or {} end
local C=v
'''+lighting+'''
applyLight(1)
assert(Lighting.ClockTime<17.5 and Lighting.ExposureCompensation>=.3 and Lighting.OutdoorAmbient.X>160)
assert(Lighting.Brightness>2.7 and atmosphere.Density<.18)
applyLight(2)
assert(Lighting.ClockTime<15.2 and Lighting.ExposureCompensation>=.25 and Lighting.EnvironmentDiffuseScale>=.85)
applyLight(3)
assert(Lighting.ClockTime==17.72 and Lighting.ExposureCompensation==0)
applyLight(1,true)
assert(Lighting.ClockTime==18.40 and Lighting.ExposureCompensation==0)
''','highway bright early evening, mountain afternoon, dune and showroom unchanged')
