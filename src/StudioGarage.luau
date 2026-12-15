-- Motorsport press bay. All vehicles are the same in-race mesh, not renders.
local Studio={}
local C=Color3.fromRGB
local V=Vector3.new
local CF=CFrame.new
local ORIGIN=V(0,3200,0)
local UP=V(0,1,0)
local function panel(parent,name,size,cf,tint,material)
 local p=Instance.new("Part")
 p.Name=name;p.Size=size;p.CFrame=cf;p.Color=tint;p.Material=material
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
 p.Parent=parent
 return p
end
local function light(parent,name,pos,aim,w,h,tint,brightness)
 local holder=panel(parent,name,V(w,h,.10),CFrame.lookAt(ORIGIN+pos,ORIGIN+aim),C(249,249,245),Enum.Material.SmoothPlastic)
 holder.Transparency=1
 local l=Instance.new("SurfaceLight")
 l.Face=Enum.NormalId.Front;l.Angle=119;l.Range=45;l.Brightness=brightness;l.Color=tint;l.Shadows=false;l.Parent=holder
end
local function lettering(board,text,tint,face,alpha)
 local g=Instance.new("SurfaceGui")
 g.Face=face;g.LightInfluence=0;g.Parent=board
 local l=Instance.new("TextLabel")
 l.Text=text;l.Font=Enum.Font.GothamBlack;l.TextScaled=true;l.Size=UDim2.fromScale(1,1)
 l.BackgroundTransparency=1;l.TextColor3=tint;l.TextTransparency=alpha;l.Parent=g
end
function Studio.create(parent,garage)
 local room=Instance.new("Folder");room.Name="Apex Rally / Motorsport Press Bay";room.Parent=parent
 local mat,metal,concrete=Enum.Material.SmoothPlastic,Enum.Material.Metal,Enum.Material.Concrete
 local function shell(n,size,v,tint,m)
  return panel(room,n,size,CF(ORIGIN+v),tint,m or mat)
 end
 local floor=shell("Press bay / polished concrete",V(116,.45,79),V(0,-.335,-13),C(61,64,69),concrete)
 floor.Reflectance=.043
 for x=-4,4 do
  shell("Floor control joint",V(.038,.006,63),V(x*6,-.105,-10),C(35,40,47))
 end
 for z=-5,4 do
  shell("Floor cross joint",V(70,.006,.040),V(0,-.104,6*z),C(35,39,45))
 end
 local turn=shell("Satin vehicle turntable",V(.17,13.4,13.4),V(0,-.069,0),C(71,73,77),metal)
 turn.Shape=Enum.PartType.Cylinder;turn.CFrame=turn.CFrame*CFrame.Angles(0,0,math.pi*.5);turn.Reflectance=.035
 local base=shell("Turntable / chamfer edge",V(.11,13.62,13.62),V(0,-.122,0),C(39,44,48),metal)
 base.Shape=Enum.PartType.Cylinder;base.CFrame=base.CFrame*CFrame.Angles(0,0,math.pi*.5)
 for i=0,23 do
  local a=i*math.pi/12
  panel(room,"Turntable index",V(i%6==0 and .17 or .055,.006,.23),CF(ORIGIN+V(6.39*math.sin(a),.019,6.39*math.cos(a)))*CFrame.Angles(0,a,0),i%6==0 and C(220,179,93) or C(141,145,145),mat)
 end
 shell("Rear cyclorama",V(90,20,.43),V(0,9.9,17),C(79,83,91),concrete)
 shell("Wall plinth",V(85,.88,.13),V(0,.37,16.76),C(34,40,44))
 for k=-8,8 do
  local x=k*4.8
  local shade=k%2==0 and C(82,88,96) or C(75,81,91)
  shell("Acoustic wall module",V(4.79,11.8,.14),V(x,6.83,16.73),shade)
  if k%2==0 then shell("Under-slat reveal",V(.085,11.7,.042),V(x+2.35,6.8,16.62),C(59,64,73)) end
 end
 local wordmark=shell("Tavush racing / wall graphic",V(20,2.0,.045),V(-7.3,4.0,16.59),C(75,81,91))
 wordmark.Transparency=1
 lettering(wordmark,"TAVUSH  /  RALLY",C(200,201,195),Enum.NormalId.Front,.12)
 local caption=shell("Bay identifier",V(15,.62,.045),V(-9.45,2.62,16.58),C(75,81,91))
 caption.Transparency=1
 lettering(caption,"A P E X    •    P R E S S    B A Y",C(221,173,92),Enum.NormalId.Front,.06)
 for _,x in ipairs({-25,-18,8,15,22}) do
  shell("Recessed practical / casing",V(.13,5.1,.14),V(x,5.6,16.56),C(39,40,42),metal)
  shell("Recessed practical / diffuser",V(.043,4.4,.034),V(x,5.6,16.47),C(228,216,185),Enum.Material.Neon)
 end
 for _,x in ipairs({-11.4,11.4}) do
  shell("Painted pit line",V(.095,.006,27),V(x,-.097,-4),C(183,153,95))
 end
 light(room,"Warm high-side key",V(-6.9,8.5,-4),V(0,1,0),8.0,2.5,C(255,244,229),4.3)
 light(room,"Cool longitudinal fill",V(7,7,-4),V(0,1.3,0),6.5,2,C(217,233,251),2.4)
 light(room,"Roof ribbon",V(1,8.9,6.1),V(0,1.6,0),9,2.2,C(243,245,251),3.7)
 light(room,"Background bounce",V(1,6.3,9),V(-1,4.3,15),8,2,C(241,234,222),1.0)
 local kicker=shell("Low front bounce",V(.16,.16,.16),V(0,2.4,-5.7),C(255,229,199))
 kicker.Transparency=1
 local fill=Instance.new("PointLight");fill.Color=C(255,237,221);fill.Range=19;fill.Brightness=.9;fill.Parent=kicker
 return {room=room,garage=garage,angle=-.8}
end
function Studio.select(studio,id)
 local nextModel=studio.garage.build(id,studio.room,true)
 nextModel:PivotTo(CF(ORIGIN+V(0,.049,0)))
 if studio.model then studio.model:Destroy() end
 studio.model=nextModel
end
function Studio.camera(studio,dt,viewport,cam)
 studio.angle=studio.angle+dt*.49
 local portrait=viewport.X<740
 local az=-.82+math.sin(studio.angle*.60)*.23
 local focus=ORIGIN+V(0,1.39,0)
 local distance=portrait and 17.6 or 19.2
 local elevation=portrait and 3.5 or 3.25
 local eye=focus+V(math.sin(az)*distance,elevation,-math.cos(az)*distance)
 local frame=CFrame.lookAt(eye,focus,UP)
 local fov=portrait and 42 or 40
 local aspect=viewport.X/math.max(1,viewport.Y)
 -- Frame the entire car with space for the UI, including a cramped Studio viewport.
 local pane=math.min(405,math.max(330,viewport.X*.36))
 local aimX=portrait and .5 or .5-(pane+28)/(viewport.X*2)
 local aimY=portrait and .30 or .49
 local photometric=math.tan(math.rad(fov)*.5)*distance
 local shiftRight=(.5-aimX)*2*aspect*photometric
 local shiftUp=(aimY-.5)*2*photometric
 cam.CFrame=frame+frame.RightVector*shiftRight+frame.UpVector*shiftUp
 cam.Focus=CFrame.new(focus)
 cam.FieldOfView=fov
end
return Studio
