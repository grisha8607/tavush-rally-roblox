-- Hill-side camera obstruction solver, isolated to Debed Pass.
local Debed={}
local SAFETY=1.28
local samples={.20,.36,.53,.70,.85,1.0}
local placements={1,.84,.68,.52,.40}
local function maxLift(goal,eye,height)
 local demand=0
 for _,a in ipairs(samples) do
  local q=goal:Lerp(eye,a)
  local ground=height(q.X,q.Z)
  if type(ground)=="number" and ground==ground then
   -- Keep the camera and its line to the car above the terrain.
   demand=math.max(demand,(ground+SAFETY-q.Y)/a)
  end
 end
 return demand
end
function Debed.clear(previous,eye,car,height,dt)
 if not height then return eye,nil end
 local aim=car+Vector3.new(0,1.82,0)
 local function candidate(k)
  local p=aim:Lerp(eye,k)
  return p,maxLift(aim,p,height)
 end
 local goalLift,best
 for _,k in ipairs(placements) do
  local p,h=candidate(k)
  -- Prefer lifting a little on gentle cambers; move closer on cliff walls.
  if not goalLift or h+(1-k)*7.5<goalLift then
   goalLift=h+(1-k)*7.5;best=k
  end
  if k==1 and h<1.6 then break end
 end
 local alpha=1-math.exp(-11*math.min(.065,math.max(0,dt or 0)))
 local targetLength=best or 1
 local length=previous and previous.length+(targetLength-previous.length)*alpha or targetLength
 local p,demand=candidate(length)
 if demand>4.5 and targetLength<length then
  length=targetLength;p,demand=candidate(length)
 end
 local lift=previous and math.max(demand,previous.lift+(demand-previous.lift)*alpha) or demand
 return p+Vector3.new(0,lift,0),{length=length,lift=lift}
end
return Debed
