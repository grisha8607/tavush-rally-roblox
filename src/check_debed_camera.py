from pathlib import Path
from check import run
mock=Path('check-live-track.py').read_text().split("mock=r'''")[1].split("'''")[0]
src=Path('DebedCamera.luau').read_text()
run(mock+'\nlocal Debed=(function()\n'+src+'\nend)()\n'+r'''
local car,eye=v(0,22,0),v(0,28,17)
local function ground(x,z)
 return z>10 and 31 or (z>6 and 25 or 21)
end
local seen,q=Debed.clear(nil,eye,car,ground,1/60)
assert(seen.Z<eye.Z and seen.Y>ground(0,seen.Z))
for _,t in ipairs({.2,.36,.53,.7,.85,1.0}) do
 local p=(car+v(0,1.82,0)):Lerp(seen,t)
 assert(p.Y>ground(p.X,p.Z)+1.2)
end
local function flat(x,z)return 19 end
local flatEye,w=Debed.clear(nil,eye,car,flat,1/60)
assert(flatEye.Y==eye.Y and flatEye.Z==eye.Z)
local step,last=q,seen
for _=1,90 do
 local p
 p,step=Debed.clear(step,eye,car,flat,1/60)
 assert((p-last).Magnitude<3)
 last=p
end
assert((last-eye).Magnitude<.001)
''','Debed camera clears a cliff and eases back to its normal view')
