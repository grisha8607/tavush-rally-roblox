local Race={}
local Contact=script and require(script.Parent:WaitForChild("TrafficContact")) or nil
local function clamp(x,a,b) return math.max(a,math.min(b,x)) end
local function smooth(v,w,k,dt) return v+(w-v)*(1-math.exp(-k*dt)) end
function Race.new(length,width,rivals,jumps)
 local dist,drivers={},{}
 for i=1,rivals do
  local s,lane
  if Contact then s,lane=Contact.grid(i,width)
  else s,lane=-6*i-13,(i%2==1 and 1 or -1)*width*.218 end
  dist[i]=s
  drivers[i]={s=s,lane=lane,baseLane=lane,speed=0,heading=0,height=0}
 end
 return {length=length,width=width,rivalDistance=dist,rivals=drivers,jumps=jumps or {},s=-10,speed=0,lane=0,heading=0,roll=0,height=0,vertical=0,lap=1,gate=1,elapsed=0,countdown=3,lapStart=0, bestLap=nil,finished=false,progressStarted=false,vMax=107,brake=60,grip=.9}
end
function Race.position(st)
 local p=1
 for _,d in ipairs(st.rivalDistance) do if d>st.s then p=p+1 end end
 return p
end
-- A path-relative arcade model: body heading and momentum are independent.
-- Profiles are optional multipliers (steering, stability, acceleration, brake,
-- suspension, grip); track grip, brake, vMax and the public API are unchanged.
local function unit(x) return clamp(x,0,1) end
local function mix(a,b,x) return a+(b-a)*x end
local function easing(x) return x*x*(3-2*x) end
local function mult(p,k,lo,hi) return clamp(tonumber(p[k]) or 1,lo,hi) end
local atan2=math.atan2 or math.atan
local function startRecovery(st)
 local distance=math.abs(st.lane)
 -- Normal recovery takes ~1.4 seconds. A very distant car needs longer,
 -- so Q cannot become a cross-country teleport or an infinite speed boost.
 local duration=math.max(1.38,distance/22)
 local priorLaneVelocity=math.sin(st.travel or 0)*st.speed+(st.hillsideDrift or 0)
 st.recovery={lane=st.lane, heading=st.heading, travel=st.travel or 0,
  initialLateral=priorLaneVelocity, duration=duration, age=0}
 st.recovering=true
 st.recoverProgress=0
end
local function recoverPose(st,r,dt,advance,turn,oldHeading)
 r.age=math.min(r.duration,r.age+dt)
 local t=r.age/r.duration
 local t2,t3=t*t,t*t*t
 local arrive=t3*(10+t*(-15+6*t))
 local carry=t+t3*(-6+t*(8-3*t))
 local arriveD=30*t2*(1-t)*(1-t)
 local carryD=1+t2*(-18+t*(32-15*t))
 st.lane=r.lane*(1-arrive)+r.initialLateral*r.duration*carry
 local v=-r.lane*arriveD/r.duration+r.initialLateral*carryD
 local enter=easing(unit(t/.32))
 local exit=easing(unit((1-t)/.23))
 local tangent=clamp(atan2(v,math.max(18,advance)),-1.05,1.05)
 st.heading=mix(r.heading,tangent,enter)*exit
 st.travel=mix(r.travel,tangent,enter)*exit
 st.yawRate=smooth(st.yawRate,clamp((st.heading-oldHeading+turn)/dt,-1.6,1.6),9,dt)
 st.frontSteer=smooth(st.frontSteer,clamp(st.yawRate*.27,-.32,.32),12,dt)
 st.hillsideDrift=smooth(st.hillsideDrift,0,9,dt)
 st.recoverProgress=t
 if t>=1 then
  st.recovery=nil
  st.recovering=false
 end
end
local function step(st,dt,input)
 if st.finished then return end
 if st.countdown>0 then st.countdown=math.max(0,st.countdown-dt);return end
 st.elapsed=st.elapsed+dt
 local previousLane,previousHeight=st.lane,st.height
 local side=clamp(input.steer or 0,-1,1)
 if math.abs(side)<.018 then side=0 end
 local p=st.profile or {}
 local air=st.height>.55 or st.vertical>2
 if input.recover and not st.recoverHeld and not st.recovery then st.recoverQueued=true end
 st.recoverHeld=input.recover and true or false
 if not air and st.recoverQueued then
  st.recoverQueued=false
  if math.abs(st.lane)>.8 or math.abs(st.heading)>.11 or math.abs(st.travel or 0)>.11 then startRecovery(st) end
 end
 local r=st.recovery
 if r then side=0 end
 local oldHeading=st.heading
 -- Distance alone gives usable off-course driving even when no height sampler
 -- is available. Additional terrain readings are optional, local, and bounded.
 local distance=math.abs(st.lane)
 local half=st.width*.5
 local offTrack=easing(unit((distance-(half-1.6))/7.0))
 local far=easing(unit((distance-(half+5.0))/31.0))
 -- In open sand a navigation ribbon is not a material boundary.
 local shoulder=input.openSurface and 0 or offTrack
 local field=input.openSurface and 0 or far
 local rough=unit(tonumber(input.roughness) or 0)
 local grade=clamp(tonumber(input.slope) or 0,-.8,.8)
 local crossGrade=clamp(tonumber(input.crossSlope) or 0,-.75,.75)
 local texture=clamp(tonumber(input.terrainGrip) or 1,.42,1.15)
 local contact=air and 0 or unit(tonumber(input.obstacle) or 0)
 local grip=clamp(st.grip*mult(p,'grip',.82,1.20),.46,1.14)*
  mix(1,.83,shoulder)*mix(1,.72,field)*mix(1,.75,rough)*texture
 st.surfaceGrip=grip
 st.offTrack=offTrack
 st.terrainGrade=grade
 st.terrainRoughness=rough
 local vmax=math.max(1,st.vMax)
 local ratio=clamp(st.speed/vmax,0,1.25)
 local hand=input.handbrake and st.speed>9 and not air and not r
 st.brakeIn=smooth(st.brakeIn or 0,input.brake and 1 or 0,input.brake and 18 or 25,dt)
 st.handIn=smooth(st.handIn or 0,hand and 1 or 0,hand and 16 or 9.5,dt)
 local h=st.handIn
 st.throttleIn=smooth(st.throttleIn or 0,input.throttle and 1 or 0,input.throttle and 20 or 31,dt)
 local launch=45*math.max(.14,1-.79*ratio)*mult(p,'acceleration',.78,1.25)
 launch=launch*mix(1,.80,field)*mix(1,.65,rough)*mix(.83,1,unit(texture))
 local pedal=mix(-11,launch,st.throttleIn)
 if input.brake or st.brakeIn>.002 then
  local bite=mix(.72,1,unit(grip/.85))
  pedal=mix(pedal,-st.brake*mult(p,'brake',.80,1.24)*bite,st.brakeIn)
 end
 if air then
  pedal=-1.05
 else
  local moving=1-math.exp(-st.speed/23)
  local resistance=(shoulder*8.5+field*9.5+rough*12.0)*moving
  local sidehill=grade*math.cos(st.travel or 0)+crossGrade*math.sin(st.travel or 0)
  local gravity=clamp(-25*sidehill,-19,18)
  pedal=pedal-h*(input.throttle and 21 or 27)-resistance+gravity
  -- Soft equilibrium speed, not a velocity clamp; loose ground slows the
  -- car with rolling drag and still allows it to pull away from a stop.
  local target=vmax*mix(1,.79,shoulder)*mix(1,.63,field)*mix(1,.73,rough)
  if st.speed>target then pedal=pedal- (st.speed-target)*mix(.9,1.7,shoulder) end
  if contact>0 then
   -- The controller may report actual scenery overlap. No rubber-wall kick.
   pedal=pedal-contact*(34+st.speed*2.35)
   if st.speed<4 then
    if math.abs(side)>.18 and st.throttleIn>.25 then
     pedal=math.max(pedal,math.abs(side)*4)
    else pedal=math.min(pedal,0) end
   end
  end
 end
 if r and not air then
  local t=r.age/r.duration
  local moderation=math.sin(math.pi*t)
  -- Brake only if the existing speed demands it. A stopped car is not
  -- given forward race distance for pressing Q.
  local safe=math.min(vmax*.47,52)
  local over=math.max(0,st.speed-safe)
  pedal=pedal*(1-.59*moderation)-math.min(26,over*1.1)*moderation
 end
 local previousSpeed=st.speed
 st.speed=clamp(st.speed+pedal*dt,0,vmax*1.03)
 st.longAccel=smooth(st.longAccel or 0,(st.speed-previousSpeed)/dt,12,dt)
 ratio=clamp(st.speed/vmax,0,1.25)
 -- Keyboard is digital; the virtual steering rack is not. Release and
 -- reversal keep continuous wheel movement and conserve lateral momentum.
 local hi=unit(ratio)
 local rack=st.steer or 0
 local reversing=rack*side<-.022
 local rackRate=side==0 and mix(9.4,8.0,hi) or (reversing and mix(14,11,hi) or mix(15.8,10.5,hi))
 st.steer=smooth(rack,side,rackRate*mult(p,'response',.80,1.24),dt)
 local shaped=st.steer*(.88+.12*math.abs(st.steer))
 st.frontSteer=shaped*mix(.57,.30,easing(hi))
 local rawCurve=clamp(input.curve or 0,-.15,.15)
 st.filteredCurve=smooth(st.filteredCurve or rawCurve,rawCurve,10,dt)
 local curve=st.filteredCurve
 local steel=math.tan(st.frontSteer)
 local fastLimit=mix(2.12,1.19,easing(unit((ratio-.48)/.54)))
 local requested=clamp(steel*st.speed/(7.1+st.speed*.054),-fastLimit,fastLimit)
 requested=requested*mult(p,'steering',.76,1.24)*mix(.86,1.03,unit(grip))
 requested=requested*(1-.14*st.brakeIn*hi*(1-h))
 -- This multiplier fades as the driver's steering pushes further outward
 -- at extreme side angles, not as the car crosses the painted road edge.
 if st.heading*requested>0 then
  requested=requested*mix(1,.32,easing(unit((math.abs(st.heading)-1.37)/.38)))
 end
 local assist=clamp(curve*st.speed*.31,-.34,.34)*(1-h)*mix(.96,.58,math.abs(st.steer))*(1-offTrack*.91)
 local yawGoal=(requested*(1+.33*h)+assist)*(air and .09 or 1)
 st.yawRate=smooth(st.yawRate or 0,yawGoal,air and 18 or mix(14,8.7,hi),dt)
 local velocityAngle=st.travel or 0
 local prevSlip=st.heading-velocityAngle
 local unwind=(not hand and not air) and easing(unit((-side*prevSlip-.015)/.125)) or 0
 st.counterBlend=smooth(st.counterBlend or 0,unwind,13,dt)
 st.heading=clamp(st.heading+st.yawRate*dt,-1.74,1.74)
 if not air then
  local center=(1-math.abs(side)*.92)*(1-math.abs(st.steer))^2
  st.heading=smooth(st.heading,0,mix(1.02,1.65,hi)*mix(1,.31,offTrack)*(1-h)*center,dt)
  st.heading=smooth(st.heading,velocityAngle,3.8*(1-h)*st.counterBlend,dt)
 end
 local response=mix(4.0,8.65,unit(grip))*mult(p,'stability',.77,1.28)
 response=air and .36 or mix(response+st.counterBlend*3.8,1.78,h)
 st.travel=smooth(velocityAngle,st.heading,response,dt)
 local gravityDrift=0
 if not air then
  -- Small cambers should not pull a parked car. A steep loose slope can
  -- bias lateral momentum downhill and a steering correction still wins.
  local passive=math.max(0,math.abs(crossGrade)-.12)
  local hillSign=crossGrade>=0 and -1 or 1
  gravityDrift=hillSign*passive*mix(5.4,13.4,unit(1-grip))
 end
 st.hillsideDrift=smooth(st.hillsideDrift or 0,gravityDrift,air and 2.2 or 3.8,dt)
 local lateral=math.sin(st.travel)*st.speed+st.hillsideDrift
 local previous=st.s
 -- This still uses a road-relative coordinate system. Blend the local
 -- parallel curve correction out far away instead of steering or clamping
 -- the car toward the road, and bound it near a Frenet singularity.
 local parallel=clamp(1-curve*st.lane,.62,1.65)
 local advance=math.max(0,math.cos(st.travel)*st.speed/mix(parallel,1,far))
 st.s=st.s+advance*dt
 -- Controller can provide exact geometric transport; use raw curvature
 -- only as fallback. Filtered curvature should not rotate the world frame.
 local turn=rawCurve*advance*dt
 if input.turnBy and advance>0 then
  turn=clamp(tonumber(input.turnBy(previous,st.s)) or turn,-.65,.65)
 end
 st.heading=clamp(st.heading-turn,-1.74,1.74)
 st.travel=clamp(st.travel-turn,-1.77,1.77)
 if r then recoverPose(st,r,dt,advance,turn,oldHeading)
 else st.lane=st.lane+lateral*dt end
 st.slip=math.abs(st.heading-st.travel)
 local spring=mult(p,'suspension',.73,1.30)
 local rollTarget=clamp(-st.yawRate*.145*ratio*spring,-.215,.215)
 st.roll=smooth(st.roll,air and rollTarget*.27 or rollTarget,air and 3.6 or 7.8,dt)
 -- optional height-sampler request: an upward speed in studs/sec.
 -- Trigger once at a crest, rather than relaunching every render frame.
 local thrust=clamp(tonumber(input.naturalLaunch) or 0,0,31)
 st.crestCooldown=math.max(0,(st.crestCooldown or 0)-dt)
 if not r and thrust>4 and not st.crestHeld and st.speed>42 and st.crestCooldown==0
    and st.height<.12 and st.vertical<=0 and contact<.1 then
  st.height=.06;st.vertical=thrust;st.crestCooldown=.67
 end
 st.crestHeld=thrust>3
 if not r and input.allowJump~=false and st.vertical<=0 then
  for _,j in ipairs(st.jumps) do
   local last=math.floor((previous-j)/st.length)
   local current=math.floor((st.s-j)/st.length)
   if previous>=0 and current>last and st.speed>46 and st.height<.3
      and math.abs(st.lane)<half+2 and contact<.1 then
    st.vertical=13+st.speed*.10;st.height=.06
   end
  end
 end
 st.suspension=smooth(st.suspension or 0,0,10,dt)
 if st.height>0 or st.vertical>0 then
  st.height=st.height+st.vertical*dt
  st.vertical=st.vertical-31*dt
  if st.height<=0 then
   st.suspension=clamp(-st.vertical*.021*spring,0,.49)
   st.height=0;st.vertical=0
  end
 end
 st.pitch=smooth(st.pitch or 0,st.height>0 and clamp(-st.vertical*.008,-.15,.14) or clamp((st.longAccel or 0)*.0019+.09*st.suspension,-.16,.16),7.2,dt)
 if Contact and #st.rivals>0 then
  if not st._trafficStarted then
   st._trafficStarted=true
   for i,q in ipairs(st.rivals) do q.s=st.rivalDistance[i] end
  end
  Contact.traffic(st,dt,previous,previousLane,previousHeight,curve)
 else
  for i,d in ipairs(st.rivalDistance) do
   local handicap=.69+.034*i
   local pace=1+.09*math.sin(d/st.length*15+i*.70)
   local launch=clamp(.17+st.elapsed*.35,0,1)
   st.rivalDistance[i]=d+dt*st.vMax*handicap*pace*launch
  end
 end
 if not st.progressStarted and st.s>=0 then st.progressStarted=true;st.lapStart=st.elapsed end
 if st.progressStarted then
  local lap=math.floor(st.s/st.length)+1
  st.gate=math.floor((st.s%st.length)/st.length*6)+1
  if lap>st.lap then
   local crossing=clamp(((lap-1)*st.length-previous)/math.max(.0001,st.s-previous),0,1)
   local crossingTime=st.elapsed-dt*(1-crossing)
   local lapTime=crossingTime-st.lapStart
   if not st.bestLap or lapTime<st.bestLap then st.bestLap=lapTime end
   st.lapStart=crossingTime;st.lap=lap
   if lap>3 then st.finished=true;st.elapsed=crossingTime;st.s=3*st.length;st.gate=6 end
  end
 end
end
function Race.step(st,dt,input)
 dt=clamp(dt,0,.05)
 if dt<=0 then return end
 local subdivisions=math.max(1,math.ceil(dt*120-1e-8))
 for _=1,subdivisions do step(st,dt/subdivisions,input) end
end
return Race
