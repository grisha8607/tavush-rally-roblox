-- Only Debed Pass uses this exact road deck + visible height-field sampler.
local Debed={}
local abs,min,max=math.abs,math.min,math.max
local function unit(x) return min(1,max(0,x)) end
local function ease(x) x=unit(x);return x*x*(3-2*x) end
local function finite(x) return type(x)=="number" and x==x and abs(x)<1e6 end
local TILE=10
local function triangle(a,b,c)
 local dx,dz=b.x-a.x,b.z-a.z
 local ex,ez=c.x-a.x,c.z-a.z
 local det=dx*ez-ex*dz
 if abs(det)<.00001 then return end
 return {x=a.x,z=a.z,y=a.y,dx=dx,dz=dz,ex=ex,ez=ez,rec=1/det,
  bh=b.y-a.y,ch=c.y-a.y,minx=min(a.x,b.x,c.x),maxx=max(a.x,b.x,c.x),minz=min(a.z,b.z,c.z),maxz=max(a.z,b.z,c.z)}
end
function Debed.new(points,width,ground,shoulder)
 local tile={}
 local function add(a,b,c)
  local t=triangle(a,b,c)
  if not t then return end
  for x=math.floor(t.minx/TILE),math.floor(t.maxx/TILE) do
   if not tile[x] then tile[x]={} end
   for z=math.floor(t.minz/TILE),math.floor(t.maxz/TILE) do
    if not tile[x][z] then tile[x][z]={} end
    local q=tile[x][z];q[#q+1]=t
   end
  end
 end
 local rings={}
 local over=(shoulder or 1.38)/width
 -- Same lateral stations, diagonal and next/previous tangent used by pavement().
 -- The two outer strips match the shallow shoulders rendered beside the deck.
 local rows={-.5-over,-.5,-.455,-.33,-.19,-.065,.065,.19,.33,.455,.5,.5+over}
 for i,p in ipairs(points) do
  local a,b=points[(i-2)%#points+1],points[i%#points+1]
  local dx,dz=b.X-a.X,b.Z-a.Z
  local length=max(.001,math.sqrt(dx*dx+dz*dz))
  local out={}
  for j,off in ipairs(rows) do
   local y=p.Y
   if j==1 or j==#rows then y=y-.085 end
   out[j]={x=p.X-dz/length*off*width,y=y,z=p.Z+dx/length*off*width}
  end
  rings[i]=out
 end
 for i,a in ipairs(rings) do
  local b=rings[i%#rings+1]
  for j=1,#a-1 do
   add(a[j],a[j+1],b[j]);add(a[j+1],b[j+1],b[j])
  end
 end
 local function deck(x,z)
  local row=tile[math.floor(x/TILE)]
  local group=row and row[math.floor(z/TILE)]
  if not group then return nil end
  local y
  for _,q in ipairs(group) do
   if x>=q.minx-.002 and x<=q.maxx+.002 and z>=q.minz-.002 and z<=q.maxz+.002 then
    local rx,rz=x-q.x,z-q.z
    local u=(rx*q.ez-rz*q.ex)*q.rec
    local v=(q.dx*rz-q.dz*rx)*q.rec
    if u>=-.0005 and v>=-.0005 and u+v<=1.0005 then
     local point=q.y+q.bh*u+q.ch*v
     -- Tight curves can overlap a neighboring rendered deck segment;
     -- the upper visible deck is the support, never the segment underneath.
     if not y or point>y then y=point end
    end
   end
  end
  return y
 end
 local function height(x,z,fallback)
  local road=deck(x,z)
  local solid=ground and ground(x,z)
  if not finite(solid) then solid=nil end
  return road and (solid and max(road,solid) or road) or solid or fallback
 end
 return {deck=deck,height=height}
end
-- Steep rock slows the car only if the terrain itself reports a prohibitive
-- gradient outside the deck. A shallow shoulder can still be driven across.
function Debed.rockLoad(onDeck,fore,cross,heading)
 if onDeck then return 0 end
 local worst=math.sqrt(fore*fore+cross*cross)
 local along=abs(fore*math.cos(heading)+cross*math.sin(heading))
 return ease((worst-.63)/.54)*ease((along-.32)/.60)
end
return Debed
