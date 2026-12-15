-- Visual dampers for the existing racer; never writes to the race state.
local Motion={}
local exp,sin,cos,sqrt,abs=math.exp,math.sin,math.cos,math.sqrt,math.abs
local TAU=2*math.pi
local function clamp(x,a,b) return math.max(a,math.min(b,x)) end
local function mix(a,b,x) return a+(b-a)*x end
local function sat(x) return clamp(x,0,1) end
local function smooth(v,w,k,dt) return mix(v,w,1-exp(-k*dt)) end
-- Exact damped spring for a steady target during one frame. It keeps both
-- position and velocity continuous when braking, steering, or touching down.
function Motion.spring(value,velocity,target,hz,zeta,dt)
 local d=value-target
 local decay=zeta*hz
 local wd=hz*sqrt(1-zeta*zeta)
 local b=(velocity+decay*d)/wd
 local s,c=sin(wd*dt),cos(wd*dt)
 local w=exp(-decay*dt)
 local x=d*c+b*s
 return target+x*w,(-d*wd*s+b*wd*c-decay*x)*w
end
function Motion.new()
 return {pitch=0,pitchVelocity=0,roll=0,rollVelocity=0,heave0=0,heaveVelocity=0,
  phase=0,airTravel=0,airPitch=0,airborne=false,peak=0,cameraSlow=0,cameraLift=0}
end
function Motion.step(m,st,dt)
 m=m or Motion.new()
 dt=clamp(dt or 0,0,.065)
 local speed=math.max(0,st.speed or 0)
 local yaw=st.yawRate or 0
 local air=math.max(0,st.height or 0)
 local rolling=sat(speed/18)
 local brake=sat(st.brakeIn or 0)
 local accel=clamp((st.longAccel or 0)/49,-1,1)
 local bump=sat((st.suspension or 0)/.42)
 local lateral=clamp(yaw*speed/105,-1,1)
 local extend=sat((air-.09)/.72)
 m.airTravel=smooth(m.airTravel,extend,extend>m.airTravel and 12 or 29,dt)
 if air>.43 then m.airborne=true;m.peak=math.max(m.peak,air) end
 if m.airborne and air<.145 then
  local impact=math.max(bump,sat((m.peak-.32)/3.2))
  m.heaveVelocity=m.heaveVelocity-3.1*impact
  m.pitchVelocity=m.pitchVelocity-.31*impact
  m.airborne=false;m.peak=0
 end
 local pitchTarget=(accel*.065-brake*.043*rolling)*(1-m.airTravel)+(st.pitch or 0)*.62*m.airTravel
 local rollTarget=lateral*.123*(1-m.airTravel*.88)
 local heaveTarget=-(.081*brake*rolling+.061*math.max(accel,0)+.061*abs(lateral))*(1-m.airTravel)
 heaveTarget=heaveTarget-.069*bump
 m.pitch,m.pitchVelocity=Motion.spring(m.pitch,m.pitchVelocity,pitchTarget,13.4,.74,dt)
 m.roll,m.rollVelocity=Motion.spring(m.roll,m.rollVelocity,rollTarget,13,.77,dt)
 m.heave0,m.heaveVelocity=Motion.spring(m.heave0,m.heaveVelocity,heaveTarget,17.2,.64,dt)
 m.airPitch=smooth(m.airPitch,clamp((m.pitch+(st.pitch or 0)*.37)*8,-1,1),9,dt)
 local rpm=6.5+sat(speed/110)*6.7+.9*math.max(0,accel)
 m.phase=(m.phase+TAU*rpm*dt)%TAU
 -- At low frame rates fade this high-frequency component to avoid aliasing.
 local tremor=mix(.0075,.014,sat(speed/92))*(1-sat((dt-.023)/.034))*(1-m.airTravel*.80)
 m.heave=clamp(m.heave0,-.23,.06)+sin(m.phase)*tremor
 m.visualPitch=clamp(m.pitch,-.16,.14)+sin(m.phase*.5)*tremor*.135
 m.visualRoll=clamp(m.roll,-.155,.155)+cos(m.phase)*tremor*.10
 m.cameraSlow=smooth(m.cameraSlow,brake*rolling,7.2,dt)
 m.cameraLift=smooth(m.cameraLift,clamp(-m.heave0*.42,0,.075),9.2,dt)
 return m
end
function Motion.wheelTravel(air,airTravel,airPitch,axle)
 local bias=clamp(airPitch or 0,-1,1)
 local amount=sat(airTravel==nil and air or airTravel)
 -- A nose-up flight extends the visible front struts a little more;
 -- touchdown blends back to measured contact, rather than snapping wheels.
 return math.min(.49,amount*(.42+.061*(axle<0 and bias or -bias)))
end
function Motion.camera(m,eye,target,fov,forward,up)
 if not m then return eye,target,fov end
 -- Brake pulls the viewpoint back a fraction; remove the high frequency
 -- body motion from the chase view. Do not disturb the navigation arrow.
 return eye-forward*(m.cameraSlow*.31)+up*m.cameraLift,
  target+up*(m.cameraSlow*.09+m.cameraLift*.32),fov-m.cameraSlow*1.35
end
return Motion
