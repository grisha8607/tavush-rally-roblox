local View={}
local sin,cos,atan2,exp=math.sin,math.cos,math.atan2,math.exp
function View.spring(value,velocity,target,hz,dt)
 local x=value-target
 local t=(velocity+x*hz)*dt
 local w=exp(-hz*dt)
 return target+(x+t)*w,(velocity-t*hz)*w
end
function View.yawStep(prev,target,dt)
 return prev+atan2(sin(target-prev),cos(target-prev))*(1-exp(-20*dt))
end
function View.support(fl,fr,rl,rr,halfTrack,axle)
 local y=(fl+fr+rl+rr)*.25
 local pitch=atan2((fl+fr-rl-rr)*.5,2*axle)
 local roll=atan2((fr+rr-fl-rl)*.5,2*halfTrack)
 return y,math.clamp(pitch,-.55,.55),math.clamp(roll,-.46,.46)
end
return View
