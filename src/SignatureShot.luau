local Shot={}
local UP=Vector3.new(0,1,0)
local C=Color3.fromRGB
function Shot.frame(getGround,body,st,dir,moveDir)
 local speed=math.clamp(st.speed/110,0,1)
 local eased=speed*speed*(3-2*speed)
 local aim=(dir*.66+moveDir*.34).Unit
 local pull=12.8+6.6*eased
 local at=body.Position
 local height=4.9+1.5*eased
 local nextPoint=getGround(st.s+18+speed*10,st.lane*.40)
 local target=(at+aim*(11+7*eased)+UP*1.72):Lerp(nextPoint+UP*(2.1+math.min(1.3,st.height*.21)),.26)
 local eye=at-aim*pull+UP*height
 local behind=getGround(st.s-pull,st.lane)
 if eye.Y<behind.Y+1.30 then eye=Vector3.new(eye.X,behind.Y+1.30,eye.Z) end
 return eye,target,62+11*eased
end
local profiles={
 sand={color=C(203,160,103),rate=11,puffs=7,up=1.6},
 gravel={color=C(150,133,114),rate=6,puffs=5,up=1.15},
 asphalt={color=C(183,196,211),rate=4,puffs=2,up=.26},
}
function Shot.effects(model,side,axle,r)
 local e={emitters={},air=0}
 for _,i in ipairs({-1,1}) do
  local q=Instance.new("Part")
  q.Name="Signature wheel wake";q.Size=Vector3.new(.1,.1,.1)
  q.Transparency=1;q.Anchored=true;q.CanCollide=false;q.CanTouch=false;q.CanQuery=false;q.CastShadow=false
  q.CFrame=CFrame.new(side*i,r*.18,axle+.28);q.Parent=model
  local p=Instance.new("ParticleEmitter")
  p.Name="Fine surface spray";p.Texture="rbxasset://textures/particles/smoke_main.dds"
  p.Rate=0;p.Lifetime=NumberRange.new(.21,.60);p.Speed=NumberRange.new(3,8)
  p.SpreadAngle=Vector2.new(23,18);p.EmissionDirection=Enum.NormalId.Back
  p.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.39),NumberSequenceKeypoint.new(1,2.1)})
  p.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.37),NumberSequenceKeypoint.new(.35,.52),NumberSequenceKeypoint.new(1,1)})
  p.Drag=4;p.LightInfluence=.70;p.VelocityInheritance=0;p.LockedToPart=false
  p.Parent=q;e.emitters[#e.emitters+1]=p
 end
 return e
end
function Shot.step(e,surface,speed,slip,air)
 if not e then return end
 local p=profiles[surface]
 local rate=air>.35 and 0 or math.clamp((speed-16)/65,0,1)*p.rate*(.55+math.clamp(slip*2,0,1))
 local land=e.airborne and air<=.32 and speed>18
 if air>.45 then e.airborne=true elseif air<=.32 then e.airborne=false end
 for _,o in ipairs(e.emitters) do
  if e.surface~=surface then
   o.Color=ColorSequence.new(p.color)
   o.Acceleration=Vector3.new(0,p.up,0)
  end
  o.Rate=rate
  if land then o:Emit(p.puffs) end
 end
 e.surface=surface;e.air=air
end
return Shot
