-- Swept arcade collision in the route-local plane. s is unwrapped race
-- distance, x is right of the route, y is clearance above its base surface.
local Contact={}
local abs,sin,cos=math.abs,math.sin,math.cos
local function max(a,b) return math.max(a,b) end
local function min(a,b) return math.min(a,b) end
local function wrap(s,n) return (s+n*.5)%n-n*.5 end
Contact.wrap=wrap
local function basis(b)
 local h=b.h or 0
 return {sin(h),cos(h),cos(h),-sin(h)}
end
local function radius(b,e,x,z)
 return b.hl*abs(e[1]*x+e[2]*z)+b.hw*abs(e[3]*x+e[4]*z)
end
local function narrow(a,b,length)
 local ea,eb=basis(a),basis(b)
 local x=b.x0-a.x0
 local z=wrap(b.s0-a.s0,length)
 local dx=(b.x-b.x0)-(a.x-a.x0)
 local dz=(b.s-b.s0)-(a.s-a.s0)
 local y=b.y0-a.y0
 local dy=(b.y-b.y0)-(a.y-a.y0)
 -- Quick broad phase keeps distant traffic cheap.
 if abs(z)>a.hl+a.hw+b.hl+b.hw+abs(dz) or abs(x)>a.hl+a.hw+b.hl+b.hw+abs(dx) then return end
 local axes={ea[1],ea[2],ea[3],ea[4],eb[1],eb[2],eb[3],eb[4]}
 local start,finish=-math.huge,math.huge
 local nx,nz,d0=0,0,0
 local bestPen,bx,bz,bp=math.huge,0,0,0
 for i=1,7,2 do
  local ax,az=axes[i],axes[i+1]
  local p=x*ax+z*az
  local v=dx*ax+dz*az
  local r=radius(a,ea,ax,az)+radius(b,eb,ax,az)
  local penetration=r-abs(p)
  if penetration<bestPen then bestPen=penetration;bx=ax;bz=az;bp=p end
  if abs(v)<1e-8 then
   if penetration<0 then return end
  else
   local t1,t2=(-r-p)/v,(r-p)/v
   local enters,leaves=min(t1,t2),max(t1,t2)
   if enters>start then start=enters;nx=ax;nz=az;d0=p end
   finish=min(finish,leaves)
   if start>finish then return end
  end
 end
 local roof=max(a.roof or 3.15,b.roof or 3.15)
 if abs(dy)<1e-8 then
  if abs(y)>=roof then return end
 else
  local t1,t2=(-roof-y)/dy,(roof-y)/dy
  start=max(start,min(t1,t2))
  finish=min(finish,max(t1,t2))
 end
 if start>finish or finish<0 or start>1 then return end
 local t=max(start,0)
 if bestPen>=0 and t>0 then
  -- Vertical descent is what brought an already-overlapping pair into
  -- contact. Resolve gently along the shallowest horizontal projection.
  nx,nz,d0=bx,bz,bp
 elseif t==0 then
  nx,nz,d0=bx,bz,bp
 end
 if nx==0 and nz==0 then return end
 local at=x*nx+z*nz+t*(dx*nx+dz*nz)
 local sign=(abs(at)<1e-7 and d0 or at)<0 and -1 or 1
 return t,nx*sign,nz*sign,max(0,bestPen)
end

function Contact.solve(bodies,length,dt)
 -- Jacobi-like multiple passes also handle tight packs; earliest contact
 -- with each pair is recomputed from the adjusted destinations.
 for _=1,3 do
  for i=1,#bodies-1 do
   local a=bodies[i]
   for j=i+1,#bodies do
    local b=bodies[j]
    local t,nx,nz,over=narrow(a,b,length)
    if t then
     local close=((a.x-a.x0)-(b.x-b.x0))*nx+((a.s-a.s0)-(b.s-b.s0))*nz
     -- Remove only approaching displacement since time of impact. Starting
     -- penetration (e.g. a landing) is released at a bounded sliding rate.
     local fix=max(0,close*(1-t))
     if t<=1e-7 and over>1e-4 then fix=max(0,close+min(over,15*dt)) end
     if fix>1e-6 then
      local aw,bw=a.invMass or 1,b.invMass or 1
      local split=aw/(aw+bw)
      local ax,az=nx*fix*split,nz*fix*split
      local bx,bz=nx*fix*(1-split),nz*fix*(1-split)
      a.x=a.x-ax;a.s=a.s-az;b.x=b.x+bx;b.s=b.s+bz
      a.hit=max(a.hit or 0,fix/dt);b.hit=max(b.hit or 0,fix/dt)
     end
    end
   end
  end
 end
end

function Contact.grid(i,width)
 return -22-math.floor((i-1)/2)*11.5,(i%2==1 and 1 or -1)*max(3.2,width*.218)
end

local function smooth(v,w,k,dt) return v+(w-v)*(1-math.exp(-k*dt)) end
local function clamp(v,a,b) return min(max(v,a),b) end

function Contact.traffic(st,dt,playerStartS,playerStartX,playerStartY,curve)
 local rivals=st.rivals
 if #rivals==0 then return end
 local bodies={}
 local context={{s=playerStartS,x=playerStartX,v=st.speed,y=playerStartY}}
 for i,q in ipairs(rivals) do
  context[i+1]={s=q.s,x=q.lane,v=q.speed,y=q.height or 0}
 end
 bodies[1]={s0=playerStartS,x0=playerStartX,y0=playerStartY,s=st.s,x=st.lane,y=st.height,h=st.heading,
  hl=st.vehicleHalfLength or 4.35,hw=st.vehicleHalfWidth or 2.58,roof=st.vehicleClearance or 3.15,invMass=.92}
 local length=st.length
 local roadW=st.width
 for i,q in ipairs(rivals) do
  local pace=.735+.031*i+.035*sin(q.s/91+i*1.79)+.017*sin(q.s/37+i*2.7)
  local bend=1-clamp(abs(curve)*6.0,0,.20)
  local speed=st.vMax*pace*bend
  local goal=q.baseLane+sin(q.s/49+i*1.73)*roadW*.058
  local nearest,peer=math.huge,nil
  for j,o in ipairs(context) do
   if j~=i+1 and abs((q.height or 0)-o.y)<3.15 then
    local gap=wrap(o.s-q.s,length)
    if gap>0 and gap<nearest and abs(o.x-q.lane)<5.35 then nearest=gap;peer=o end
   end
  end
  if peer and nearest<24 and q.speed>peer.v-3 then
   local gapA,gapB=math.huge,math.huge
   local left,right=-roadW*.264,roadW*.264
   for j,o in ipairs(context) do
    if j~=i+1 then
     local gap=wrap(o.s-q.s,length)
     local d=abs(gap)*.8+abs(o.x-left)*1.8
     if d<gapA then gapA=d end
     d=abs(gap)*.8+abs(o.x-right)*1.8
     if d<gapB then gapB=d end
    end
   end
   local passSide=(gapA+(i%2==0 and .7 or 0)>gapB) and -1 or 1
   goal=passSide*roadW*.264
   -- Slow only while the intended lane is still blocked.
   if abs(peer.x-q.lane)<4.9 then speed=min(speed,max(4,peer.v+(nearest-11)*2.1)) end
  end
  q.goal=smooth(q.goal or q.lane,goal,2.4,dt)
  local lateral=clamp((q.goal-q.lane)*4.1,-13.5,13.5)
  lateral=smooth(q.lateral or 0,lateral,9,dt)
  local forward=math.max(0,q.speed+clamp(speed-q.speed,-56*dt,38*dt))
  local nextHeading=smooth(q.heading or 0,(math.atan2 or math.atan)(lateral,max(forward,8)),12,dt)
  local clear=q.height or 0
  bodies[i+1]={s0=q.s,x0=q.lane,y0=clear,s=q.s+forward*dt,x=q.lane+lateral*dt,y=clear,h=nextHeading,
    hl=q.halfLength or 4.35,hw=q.halfWidth or 2.58,roof=q.clearance or 3.15,invMass=q.inverseMass or 1}
 end

 local p=bodies[1]
 local plannedS,plannedLane=p.s,p.x
 Contact.solve(bodies,length,dt)
 st.contactAmount=smooth(st.contactAmount or 0,min(1,(p.hit or 0)*.055),p.hit and 24 or 8,dt)
 st.s,st.lane=p.s,p.x
 if p.hit then
  local longitudinal=max(0,(plannedS-p.s)/dt)
  st.speed=max(0,st.speed-longitudinal*.88)
  local delta=clamp((p.x-plannedLane)/max(dt*max(st.speed,18),.01),-.25,.25)
  st.travel=clamp((st.travel or 0)+delta*.33,-1.77,1.77)
  if st.recovery and p.hit>4 then st.recovery=nil;st.recovering=false end
  st.slip=abs(st.heading-(st.travel or 0))
 end
 for i,q in ipairs(rivals) do
  local b=bodies[i+1]
  q.speed=clamp((b.s-q.s)/dt,0,st.vMax*1.10)
  q.lateral=clamp((b.x-q.lane)/dt,-21,21)
  q.heading=b.h
  q.s,q.lane=b.s,b.x
  q.contact=b.hit or 0
  st.rivalDistance[i]=q.s
 end
end
return Contact
