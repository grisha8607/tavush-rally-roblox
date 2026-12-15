import ctypes as C
from pathlib import Path
lua=C.CDLL('liblua5.4.so.0')
lua.luaL_newstate.restype=C.c_void_p
lua.luaL_openlibs.argtypes=[C.c_void_p]
lua.luaL_loadstring.argtypes=[C.c_void_p,C.c_char_p]
lua.lua_pcallk.argtypes=[C.c_void_p,C.c_int,C.c_int,C.c_int,C.c_long,C.c_void_p]
lua.lua_tolstring.argtypes=[C.c_void_p,C.c_int,C.c_void_p]
lua.lua_tolstring.restype=C.c_char_p
lua.lua_close.argtypes=[C.c_void_p]
vm=lua.luaL_newstate()
lua.luaL_openlibs(vm)
def run(s, label, execute=True):
    e=lua.luaL_loadstring(vm,s.encode())
    if not e and execute: e=lua.lua_pcallk(vm,0,0,0,0,None)
    assert e==0,(label,lua.lua_tolstring(vm,-1,None).decode(errors='replace'))
    print('PASS',label)
for f in Path('.').glob('*.luau'): run(f.read_text(), f.name+' syntax',False)
r=Path('Race.luau').read_text()
run('local Race=(function()\n'+r+'\nend)()\n'+r'''
local st=Race.new(1500,32,5,{275,825})
local function frame(input) Race.step(st,1/60,input) end
frame({throttle=true});assert(st.s==-10 and st.elapsed==0 and st.speed==0)
local wentUp=false;local wasAir=false;local lap2=false
for i=1,13000 do
  frame({throttle=true,curve=0})
  if st.height>1 then wentUp=true end
  if wentUp and st.height==0 then wasAir=true end
  if st.lap==2 then lap2=true;assert(st.bestLap and st.bestLap>0) end
  if st.finished then break end
end
assert(lap2 and st.lap==4 and st.finished and st.s==4500 and st.bestLap and st.elapsed>30)
assert(wentUp and wasAir)
assert(Race.position(st)>=1 and Race.position(st)<=6)
local elapsed=st.elapsed;frame({throttle=true});assert(st.elapsed==elapsed)
st=Race.new(1500,32,0,{})
for i=1,500 do frame({throttle=true}) end
local v=st.speed;for i=1,45 do frame({brake=true}) end
assert(st.speed<v-20)
for i=1,231 do frame({throttle=true,steer=1}) end
assert(st.lane>st.width*.46 and st.speed<st.vMax*.82)
st=Race.new(1500,32,0,{})
assert(st.lap==1 and st.elapsed==0 and st.s==-10 and Race.position(st)==1)
''','countdown, three laps, checkpoints, five rivals/rank, takeoff/landing, brake, off-road, restart')
run('local Race=(function()\n'+r+'\nend)()\n'+r"""
local function state(grip)
 local x=Race.new(1500,34,0,{})
 x.countdown=0;x.speed=75;x.s=10;x.vMax=110;x.grip=grip or .88
 return x
end
local function runframes(x,f,n)
 for i=1,n do Race.step(x,1/60,f) end
end
local l,rr=state(),state()
runframes(l,{throttle=true,steer=-.5},18)
runframes(rr,{throttle=true,steer=.5},18)
assert(l.heading<-.13 and rr.heading>.13)
assert(math.abs(rr.heading+l.heading)<.00001)
assert(rr.lane>0 and l.lane<0)
local coast,assist=state(),state()
runframes(coast,{curve=.009,throttle=true},30)
runframes(assist,{curve=.009,throttle=true,steer=.38},30)
assert(coast.lane < -1.5 and math.abs(assist.lane) < math.abs(coast.lane))
local norm,slide=state(.76),state(.76)
runframes(norm,{steer=.61,throttle=true},22)
runframes(slide,{steer=.61,throttle=true,handbrake=true},22)
assert(slide.slip>norm.slip*1.35 and slide.speed<norm.speed)
local grit,road=state(.71),state(1)
runframes(grit,{throttle=true,steer=.6},22)
runframes(road,{throttle=true,steer=.6},22)
assert(grit.slip>road.slip)
Race.step(slide,1/60,{recover=true})
assert(slide.recovering and math.abs(slide.lane)>.10)
runframes(slide,{},120)
assert(not slide.recovering and math.abs(slide.lane)<.1)
""",'directional response, active bend steering, handbrake slip, terrain grip, recovery')
