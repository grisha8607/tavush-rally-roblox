-- Local wheel optics only; Race.luau owns velocity and race progress.
local Rig={}
local ApexMotion=script and require(script.Parent:WaitForChild("ApexMotion")) or nil
local PI,TAU=math.pi,2*math.pi
local sin,cos,abs=math.sin,math.cos,math.abs
local function clamp(n,a,b) return math.max(a,math.min(b,n)) end
local function smooth(v,w,k,dt) return v+(w-v)*(1-math.exp(-k*dt)) end
local cache=setmetatable({},{__mode="k"})
Rig.tuning={
 compression=.56, droop=.47, response=28, airborneDroop=.30,
 asphaltRoughness=.012, gravelRoughness=.115, sandRoughness=.078,
 rearHandbrakeLock=.84, maximumRack=.68
}

-- Positive input steers right. Right is +X; the vehicle points toward -Z.
function Rig.steerAngle(angle,x,wheelbase,halfTrack)
 angle=clamp(angle,-Rig.tuning.maximumRack,Rig.tuning.maximumRack)
 if abs(angle)<1e-5 then return 0 end
 local sign=angle<0 and -1 or 1
 local radius=wheelbase/math.tan(abs(angle))
 local wheelRadius=math.max(wheelbase*.50,radius-x*sign*halfTrack)
 return sign*math.atan(wheelbase/wheelRadius)
end

-- Angular displacement around CHASSIS +X. Forward (-Z) is negative
-- rotation: at the bottom of the tire it yields +Z, cancelling translation.
-- Flip the left hub around Y only AFTER applying this signed axle spin.
function Rig.advance(theta,speed,dt,radius,traction)
 if radius<=0 then return theta end
 return (theta-speed*dt*traction/radius)%TAU
end
function Rig.reset(model)
 cache[model]=nil
end

function Rig.animate(model,body,spec,scale,steer,speed,dt,air,squat,opt)
 opt=opt or {}
 local c=Rig.tuning
 local data=cache[model]
 if not data then
  data={w={}}
  for _,w in ipairs(model:GetChildren()) do
   local side,axle=w:GetAttribute("Side"),w:GetAttribute("Axle")
   if (side==1 or side==-1) and (axle==1 or axle==-1) then
    local x,z=side*spec.side*scale,axle*spec.ax*scale
    data.w[#data.w+1]={m=w,side=side,axle=axle,x=x,z=z,
     stand=w:GetAttribute("WheelStand") or spec.r*scale, phase=0, push=0}
   end
  end
  cache[model]=data
 end
 steer,speed=steer or 0,speed or 0
 dt,air,squat=clamp(dt or 0,0,.05),clamp(air or 0,0,1),math.max(0,squat or 0)
 local ground=opt.ground
 local land=1-air
 local load=clamp((spec.profile or {}).suspension or 1,.75,1.3)
 local rough=({asphalt=c.asphaltRoughness,gravel=c.gravelRoughness,sand=c.sandRoughness})[opt.track] or 0
 for _,p in ipairs(data.w) do
  local turn=p.axle==-1 and Rig.steerAngle(steer,p.side,2*spec.ax*scale,spec.side*scale) or 0
  local angle=((opt.heading or 0)+turn-(opt.travel or opt.heading or 0))
  local yaw=clamp(opt.yawRate or 0,-3,3)
  -- A right turn has the inner right wheels traveling a little slower.
  local linear=speed*math.max(.18,cos(angle))-yaw*p.x
  if speed<.5 then linear=0 end
  local lock=p.axle==1 and clamp(opt.handbrake or 0,0,1)*c.rearHandbrakeLock or 0
  local brake=clamp(opt.brake or 0,0,1)*(p.axle==-1 and .18 or .11)
  local rolling=(1-lock)*(1-brake*land)
  p.phase=Rig.advance(p.phase,linear,dt,p.stand,rolling)

  local push=squat*.62
  if ground then
   local rest=Vector3.new(p.x,p.stand,p.z)
   local target=ground:PointToWorldSpace(rest)
   local current=body:PointToWorldSpace(rest)
   -- Solve along the strut axis rather than rotating the target's X/Z
   -- back into a Y value while fixing wheelbase and track width.
   push=(target-current):Dot(ground.UpVector)/math.max(.65,body.UpVector:Dot(ground.UpVector))
  end
  if opt.terrainOffset then push=push+clamp(opt.terrainOffset(p.x,p.z) or 0,-.8,.8) end
  if opt.distance and rough>0 then
   local d=opt.distance-p.z
   push=push+rough*(sin(d*.47+p.side*1.35)*.68+sin(d*1.70+p.side*2.7)*.32)*clamp(speed/43,0,1)
  end
  local extension=air*c.airborneDroop
  if ApexMotion and opt.airTravel~=nil then
   extension=ApexMotion.wheelTravel(air,opt.airTravel,opt.airPitch,p.axle)
   -- When the tyre touches measured ground, uncouple the residual visible
   -- droop from tyre position quickly; the chassis then takes the impact.
   extension=extension*clamp(air*3.1,0,1)
  end
  local target=push*land-extension*load
  target=clamp(target,-c.droop*load,c.compression*load)
  p.push=dt>0 and smooth(p.push,target,c.response,dt) or target
  local mount=body*CFrame.new(p.x,p.stand+p.push,p.z)
  local facing=CFrame.Angles(0,-turn,0)
  local rotation=CFrame.Angles(p.phase,0,0)
  local outward=CFrame.Angles(0,p.side<0 and PI or 0,0)
  local wheelPose=mount*facing*rotation*outward
  if opt.move then opt.move(p.m,wheelPose) else p.m:PivotTo(wheelPose) end
 end
end
return Rig
