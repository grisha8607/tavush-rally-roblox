"""Offline checks for the serialized place and real checkpoint function.
Uses Python 3 and the system Lua 5.4 shared library (Linux).
"""
import ctypes
from pathlib import Path
from xml.etree import ElementTree as E

root=Path(__file__).parent
src=(root/'Rally.client.luau').read_text()
assert E.parse(root/'Tavush-Rally-84.rbxlx').find('./Item[@class="StarterPlayer"]/Item[@class="StarterPlayerScripts"]/Item[@class="LocalScript"]/Properties/ProtectedString').text==src
lo=src.index('local function cross(')
hi=src.index('\nlocal position,',lo)
checks=r'''
local meta={}
meta.__index=meta
local function vec(x,z) return setmetatable({x=x,z=z},meta) end
function meta.__sub(a,b) return vec(a.x-b.x,a.z-b.z) end
function meta:Dot(b) return self.x*b.x+self.z*b.z end
function meta:Lerp(b,t) return vec(self.x+(b.x-self.x)*t,self.z+(b.z-self.z)*t) end
local function gate(x,z,dx,dz)
 local f={}
 function f:PointToObjectSpace(v) return {X=(v.x-x)*-dz+(v.z-z)*dx} end
 return {center=vec(x,z),direction=vec(dx,dz),frame=f}
end
''' + src[lo:hi] + r'''
local g=gate(0,0,0,-1)
assert(cross(vec(0,2),vec(0,-2),g),'in lane')
assert(not cross(vec(17,2),vec(17,-2),g),'outside lane')
assert(not cross(vec(0,-2),vec(0,2),g),'wrong direction')
assert(not cross(vec(0,2),vec(0,1),g),'no crossing')
assert(cross(vec(16,3),vec(8,-1),g),'interpolated crossing')
g=gate(100,-30,1,0)
assert(cross(vec(95,-29),vec(104,-29),g),'east-facing gate')
assert(not cross(vec(95,-48),vec(104,-48),g),'east gate off lane')
'''
lib=ctypes.CDLL('liblua5.4.so.0')
lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p]
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_long,ctypes.c_void_p]
lib.lua_close.argtypes=[ctypes.c_void_p]
vm=lib.luaL_newstate()
try:
 lib.luaL_openlibs(vm)
 assert lib.luaL_loadstring(vm,src.encode())==0,'source syntax'
 assert lib.luaL_loadstring(vm,checks.encode())==0,'checkpoint harness compile'
 assert lib.lua_pcallk(vm,0,0,0,0,None)==0,'checkpoint harness execution'
finally:
 lib.lua_close(vm)
print('Passed: XML source round-trip, syntax, seven directional/lateral gate crossing checks.')
