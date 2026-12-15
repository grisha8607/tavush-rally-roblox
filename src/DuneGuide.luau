local Guide={}
local TAU=2*math.pi

-- Stations come from the flag renderer, so the HUD follows real flags.
-- Preview the next pair a little before the current one only when well aligned.
function Guide.station(stations,length,s,lane,width)
 if #stations==0 or length<=0 then return nil end
 local advance=math.abs(lane)<width*.33 and 2.4 or .45
 local probe=s+advance
 local lap=math.floor(probe/length)
 local at=probe-lap*length
 for _,station in ipairs(stations) do
  if station>at then return lap*length+station end
 end
 return (lap+1)*length+stations[1]
end

-- Both inputs are horizontal. Positive means turn right, even from hood view.
function Guide.angle(forwardX,forwardZ,dx,dz)
 if dx*dx+dz*dz<.04 then return 0 end
 local side=-forwardZ*dx+forwardX*dz
 local ahead=forwardX*dx+forwardZ*dz
 return math.atan2(side,ahead)
end

function Guide.smooth(previous,desired,dt)
 if previous==nil then return desired end
 local delta=(desired-previous+math.pi)%TAU-math.pi
 return (previous+delta*(1-math.exp(-14*math.min(.1,math.max(0,dt))))+math.pi)%TAU-math.pi
end

return Guide
