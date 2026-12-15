local Mesh=require(script.Parent:WaitForChild("CinematicMesh"))
local Live={}
local V,C=Vector3.new,Color3.fromRGB
local up=Vector3.yAxis
local ABS,SIN,cos=math.abs,math.sin,math.cos
local function flat(d)
 local r=V(d.X,0,d.Z)
 return r.Magnitude>.01 and r.Unit or V(0,0,-1)
end
local function part(parent,name,sz,cf,color,mat,shape)
 local o=Instance.new("Part")
 o.Name=name;o.Size=sz;o.CFrame=cf;o.Color=color;o.Material=mat or Enum.Material.SmoothPlastic
 o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false
 o.TopSurface=Enum.SurfaceType.Smooth;o.BottomSurface=Enum.SurfaceType.Smooth
 if shape then o.Shape=shape end
 o.Parent=parent;return o
end
local function stripes(spans,path,sample,colour,m,root,name,y)
 local vv,nn,f={}, {}, {}
 for _,span in ipairs(spans) do
  local t0,t1,center,width=table.unpack(span)
  local steps=math.max(1,math.ceil((t1-t0)/5.5))
  for j=0,steps do
   local dist=t0+(t1-t0)*j/steps
   local q,d=sample(path,dist)
   local r=flat(d):Cross(up)
   for _,side in ipairs({-1,1}) do
    vv[#vv+1]=q+r*(center+width*.5*side)+up*y
    nn[#nn+1]=r:Cross(d).Unit
   end
   if j>0 then
    local i=#vv-3
    f[#f+1]=i;f[#f+1]=i+1;f[#f+1]=i+2
    f[#f+1]=i+1;f[#f+1]=i+3;f[#f+1]=i+2
   end
  end
 end
 local mesh=Mesh.build(name,vv,nn,f,root,colour,m)
 if mesh then mesh.CastShadow=false end
 return mesh
end
function Live.markings(track,path,sample,root)
 local L,w=path.length,track.width
 if track.surface=="sand" then return false end -- The desert is a height field; flags are the only route markings.
 if track.surface=="asphalt" then
  local sheen,tinted={},{}
  local rng=Random.new(744)
  local spacing=L/math.max(1,math.floor(L/58))
  for d=4,L-spacing+4,spacing do
   local c=rng:NextNumber(-w*.26,w*.26)
   local len=rng:NextNumber(5,16)
   local width=rng:NextNumber(.31,2.1)
   sheen[#sheen+1]={d,d+len,c,width}
   if rng:NextNumber()>.51 then tinted[#tinted+1]={d+1.5,d+len*.85,c+.33,width*.29} end
  end
  local film=stripes(sheen,path,sample,C(108,124,145),Enum.Material.SmoothPlastic,root,"Broken rain sheen",.026)
  if film then film.Transparency=.67;film.Reflectance=.19 end
  local warm=stripes(tinted,path,sample,C(147,131,112),Enum.Material.SmoothPlastic,root,"Warm traces in rain sheen",.031)
  if warm then warm.Transparency=.78;warm.Reflectance=.13 end
  local dashed={}
  local spacing=L/math.max(1,math.floor(L/19))
  for x=8,L-spacing+8,spacing do dashed[#dashed+1]={x,x+spacing*.48,0,.37} end
  local white=stripes({{0,L,-w*.5+.71,.53},{0,L,w*.5-.71,.53}},path,sample,C(252,252,245),Enum.Material.SmoothPlastic,root,"Continuous edge paint",.064)
  local amber=stripes(dashed,path,sample,C(250,201,97),Enum.Material.SmoothPlastic,root,"Dashed amber center paint",.064)
  if white and amber then return true end
  if white then white:Destroy() end
  if amber then amber:Destroy() end
  return false
 end
 local ruts={}
 local spacing=L/math.max(1,math.floor(L/41))
 for x=0,L-spacing,spacing do
  for _,side in ipairs({-1,1}) do
   if math.floor(x/spacing)%4~=1 then
    ruts[#ruts+1]={x,x+spacing*.63,side*2.35,.67}
   end
  end
 end
 stripes(ruts,path,sample,C(85,77,65),Enum.Material.Ground,root,"Wheel ruts",.035)
 return false
end
local function arrow(parent,cf,right)
 local pole=part(parent,"Chevron post",V(.16,3.8,.17),cf*CFrame.new(0,1.9,0),C(159,168,174),Enum.Material.Metal)
 local board=part(parent,"Curve warning",V(3.0,1.5,.12),cf*CFrame.new(0,3.57,0),C(33,38,44))
 local gui=Instance.new("SurfaceGui")
 gui.Face=Enum.NormalId.Back;gui.CanvasSize=Vector2.new(180,92);gui.LightInfluence=.5;gui.Parent=board
 local l=Instance.new("TextLabel")
 l.BackgroundTransparency=1;l.Size=UDim2.fromScale(1,1)
 l.Font=Enum.Font.GothamBlack;l.TextColor3=C(255,215,100);l.TextScaled=true;l.Text=right and "››" or "‹‹";l.Parent=gui
end
local function flutter(parent,cf,color,phase,flags,sand)
 local h=sand and 8.3 or 7
 part(parent,"Marshal flag pole",V(.12,h,.13),cf*CFrame.new(0,h*.5,0),C(65,70,69),Enum.Material.Metal)
 if sand then
  part(parent,"Turquoise gate finial",V(.17,.18,.17),cf*CFrame.new(0,h-.06,0),C(95,246,225),Enum.Material.Neon)
  part(parent,"Flag anchor",V(.46,.22,.46),cf*CFrame.new(0,.1,0),C(138,96,60),Enum.Material.Ground)
 end
 local anchor=cf*CFrame.new(0,h-.9,0)
 local cloth=sand and 1.84 or 1.34
 local a=part(parent,"Wind flag | near cloth",V(1.05,cloth,.056),anchor*CFrame.new(.5,0,0),color,Enum.Material.Fabric)
 local b=part(parent,"Wind flag | tip cloth",V(.95,cloth,.056),anchor*CFrame.new(1.47,0,0),color:Lerp(sand and C(192,255,249) or C(245,233,200),.23),Enum.Material.Fabric)
 a.CastShadow=false;b.CastShadow=false
 flags[#flags+1]={anchor=anchor,a=a,b=b,phase=phase}
end
local basalt
local function rock(parent,name,sz,cf,color)
 if basalt==nil then
  local v={V(-.12,.52,.06),V(.11,-.37,.04)}
  local f={}
  for i=0,6 do
   local a=i*math.pi*2/7
   local r=.40+.06*SIN(i*3+.4)
   v[#v+1]=V(cos(a)*r,.13+.10*SIN(i*2.7),SIN(a)*r)
   v[#v+1]=V(cos(a+.24)*r*.9,-.15+.09*SIN(i*2.1),SIN(a+.24)*r*.9)
  end
  for i=0,6 do
   local a=3+i*2
   local b=3+((i+1)%7)*2
   for _,n in ipairs({1,b,a,a,b,a+1,b,b+1,a+1,2,a+1,b+1}) do f[#f+1]=n end
  end
  basalt=Mesh.build("Basalt template",v,nil,f,nil,C(137,113,88),Enum.Material.Slate) or false
  if basalt then basalt.DoubleSided=true end
 end
 if not basalt then return part(parent,name,sz,cf,color,Enum.Material.Slate,Enum.PartType.Ball) end
 local r=basalt:Clone();r.Name=name;r.Size=sz;r.CFrame=cf;r.Color=color;r.Parent=parent
 return r
end
-- Batched cutout-free grass tufts, placed on the existing terrain surface only.
-- One mesh per roughly 175 studs; no individual blade Parts, collisions or moving scripts.
local function livingVerge(scene,track,path,sample,ground)
 if track.surface=="sand" or not ground then return end
 local alpine=track.surface=="gravel"
 local random=Random.new(alpine and 5441 or 9121)
 local L=path.length
 local count=math.ceil(L/180)
 local hw=track.width*.5
 local palette=alpine and {C(52,79,51),C(89,112,68),C(136,150,89)} or
  {C(61,91,61),C(108,124,71),C(152,151,87)}
 for k=0,count-1 do
  local verts,face,ink={},{},{}
  for clump=1,16 do
   local d=(k+random:NextNumber(.035,.965))*L/count
   local p,t=sample(path,d)
   local f=flat(t);local r=f:Cross(up)
   local sign=random:NextNumber()<.5 and -1 or 1
   local offset=hw+random:NextNumber(2.6,alpine and 14 or 10)
   local q=p+r*(offset*sign)
   if not (alpine and q.X>161 and q.Z>41 and q.Z<94) then
   for tuft=1,9 do
    local xz=q+f*random:NextNumber(-2.2,2.2)+r*random:NextNumber(-1.3,1.3)
    local height=ground(xz.X,xz.Z)
    if height<=p.Y+2 or offset>=hw+4.5 then
    local center=V(xz.X,height-.018,xz.Z)
    local a=random:NextNumber(0,6.28)
    local axis=V(cos(a),0,SIN(a))
    local normal=axis:Cross(up)
    local h=random:NextNumber(.28,alpine and 1.14 or .82)
    local width=h*random:NextNumber(.07,.14)
    local lean=normal*h*random:NextNumber(.19,.42)
    local i=#verts+1
    verts[i]=center-axis*width;verts[i+1]=center+axis*width
    verts[i+2]=center+up*(h*.56)+lean*.28-axis*(width*.52)
    verts[i+3]=center+up*(h*.56)+lean*.28+axis*(width*.52)
    verts[i+4]=center+up*h+lean
    for _,v in ipairs({i,i+1,i+2,i+1,i+3,i+2,i+2,i+3,i+4}) do face[#face+1]=v end
    ink[i]={1,palette[1]};ink[i+1]=ink[i]
    ink[i+2]={2,palette[2]};ink[i+3]=ink[i+2]
    ink[i+4]={3,palette[3]}
    end
   end
   end
  end
  if #face>0 then
   local grass=Mesh.build("Verge | native grasses",verts,nil,face,scene,C(255,255,255),Enum.Material.Grass,ink)
   if grass then grass.DoubleSided=true;grass.CastShadow=false end
  end
 end
end
-- Stage landmarks and road furniture: scenery never participates in car contacts.
local function stageLandmarks(scene,track,path,sample,ground)
 local hw,L=track.width*.5,path.length
 local s=track.surface
 local function frame(d)
  local p,t=sample(path,(d+L)%L)
  return p,flat(t),flat(t):Cross(up)
 end
 local function at(p) return ground and ground(p.X,p.Z) or track.groundY end
 local function beam(name,a,b,w,h,color,material)
  return part(scene,name,V(w,h,(a-b).Magnitude),CFrame.lookAt((a+b)*.5,b),color,material)
 end
 local function textPanel(cf,w,h,title,small)
  local sign=part(scene,"Stage wayfinding",V(w,h,.24),cf,C(34,53,61),Enum.Material.Metal)
  local g=Instance.new("SurfaceGui")
  g.Face=Enum.NormalId.Back;g.CanvasSize=Vector2.new(640,150);g.LightInfluence=.19;g.Parent=sign
  local function line(t,y,sy,c)
   local label=Instance.new("TextLabel")
   label.BackgroundTransparency=1;label.Position=UDim2.fromScale(.025,y);label.Size=UDim2.fromScale(.95,sy)
   label.Font=Enum.Font.GothamBold;label.TextScaled=true;label.Text=t;label.TextColor3=c;label.Parent=g
  end
  line(title,.085,.48,C(235,240,229));line(small,.63,.24,C(157,212,201))
  return sign
 end
 if s=="asphalt" then
  local steel,concrete=C(86,102,107),C(141,150,144)
  local p,t,r=frame(L*.165)
  local high=p+up*11.4
  -- Expressway gantry: lower triangular truss, maintenance rail and run identifiers.
  for _,side in ipairs({-1,1}) do
   local q=p+r*(hw+5.25)*side
   local base=V(q.X,at(q),q.Z)
   beam("Gantry foundation",base-up*.25,base+up*.9,2.4,2.4,concrete,Enum.Material.Concrete)
   beam("Gantry column",base,high+r*(hw+5.25)*side,.65,.65,steel,Enum.Material.Metal)
  end
  for _,dz in ipairs({-.48,.48}) do
   local u=high+t*dz
   for _,dy in ipairs({-.65,.65}) do
    beam("Gantry steel chord",u-r*(hw+5.25)+up*dy,u+r*(hw+5.25)+up*dy,.20,.27,steel,Enum.Material.Metal)
   end
   for j=0,11 do
    local x=-(hw+5.25)+j*(hw+5.25)/6
    local k=(j%2==0 and 1 or -1)
    beam("Gantry web brace",u+r*x+up*.65*k,u+r*(x+(hw+5.25)/6)-up*.65*k,.15,.19,steel,Enum.Material.Metal)
   end
  end
  textPanel(CFrame.lookAt(high-r*6-t*.62,high-r*6+t*.38),11.1,2.55,"AMBER EXPRESSWAY","TAVUSH  •  E-01")
  textPanel(CFrame.lookAt(high+r*6-t*.62,high+r*6+t*.38),9.2,2.55,"RALLY 01","CONTROLLED STAGE")
  -- Corrugated roadside barrier concentrated on exposed bends, not every metre.
  for _,span in ipairs({{.135,.225,-1},{.29,.40,-1},{.76,.86,-1}}) do
   for d=L*span[1],L*span[2],6.1 do
    local a,_,ar=frame(d);local b,_,br=frame(d+6.04)
    local x=a+ar*span[3]*(hw+2.72);local y=b+br*span[3]*(hw+2.72)
    local base=V(x.X,math.min(x.Y-.1,at(x)),x.Z)
    beam("W-beam post",base,x+up*1.15,.18,.18,steel,Enum.Material.Metal)
    for _,h in ipairs({.78,1.10}) do beam("Galvanized rail",x+up*h,y+up*h,.19,.19,steel,Enum.Material.Metal) end
    beam("Rail fold",x+up*.94,y+up*.94,.08,.28,C(106,117,118),Enum.Material.Metal)
   end
  end
  return
 end
 if s=="gravel" then
  local stone,iron=C(105,119,124),C(43,60,61)
  local f,best=0,math.huge
  for d=0,L-1,4 do
   local p=sample(path,d)
   local err=(p.X-165)^2+(p.Z-67)^2
   if err<best then f,best=d,err end
  end
  local p,t,r=frame(f)
  local side=r.X>0 and r or -r
  local outer=p+side*(hw+11)
  local platform=outer+up*.37
  local cf=CFrame.lookAt(platform,platform+t)
  part(scene,"Debed cantilever deck",V(14.5,.67,21.0),cf,stone,Enum.Material.Concrete)
  part(scene,"Debed weathered deck insert",V(12.7,.12,18.3),cf*CFrame.new(0,.37,0),C(115,102,84),Enum.Material.WoodPlanks)
  local x=side:Dot(r)>0 and 1 or -1
  for i=-2,2 do
   local q=cf:PointToWorldSpace(V(x*7.0,0,i*4.85))
   local base=V(q.X,at(q)-.7,q.Z)
   beam("Debed overlook support",q+up*.38,base,.62,.56,iron,Enum.Material.Metal)
   beam("Debed railing post",q+up*.38,q+up*1.68,.105,.105,iron,Enum.Material.Metal)
   if i<2 then
    for _,y in ipairs({.78,1.16,1.63}) do
     beam("Debed cable rail",q+up*y,q-t*4.85+up*y,.055,.072,iron,Enum.Material.Metal)
    end
   end
  end
  -- Broad, layered shale scar beyond the drop, not fake rock on the road.
  for i=0,9 do
   local q=p+side*(hw+25+i*2.7)+t*(.75*(i-4.1)^2-13)
   local a=at(q)
   for layer=1,3 do
    local h=layer*1.5
    rock(scene,"Debed folded shale",V(12.1+layer*2,3.8,11.0+layer*1.7),CFrame.new(q.X+layer*1.1,a+h-2,q.Z)*CFrame.Angles(.1,.38+i*.12,.16),stone:Lerp(C(164,163,148),layer*.14))
   end
  end
  return
 end
 -- Off-route sandstone window. Nothing here paints a route or replaces a flag.
 local function arch(x,z,turn,scale)
  local center=V(x,at(V(x,0,z)),z)
  local cf=CFrame.new(center)*CFrame.Angles(0,turn,0)
  local shades={C(169,107,69),C(193,129,79),C(214,157,99),C(231,174,118)}
  for stack=1,6 do
   local h=(stack-1)*3.9
   for _,sign in ipairs({-1,1}) do
    local q=cf:PointToWorldSpace(V(sign*(11.2-stack*.80)*scale,h*scale,(stack%3-.8)*.70*scale))
    if stack==1 then q=V(q.X,at(q)+1.2*scale,q.Z) end
    local w=10.4-stack*.36
    rock(scene,"Saffron sandstone window | stratum",V(w,5.9,8.6)*scale,CFrame.new(q)*CFrame.Angles(.16,turn+stack*.16,sign*.15),shades[(stack-1)%4+1])
   end
  end
  local q=cf:PointToWorldSpace(V(0,23.2*scale,0))
  rock(scene,"Saffron sandstone window | crown",V(18.9,7.3,9.3)*scale,CFrame.new(q)*CFrame.Angles(.09,turn,.13),shades[3])
 end
 arch(-22,-123,.28,1.28)
 -- A distant knife-edge stack opposite the window gives the circuit two distinct bearings.
 for i=0,7 do
  local q=V(344+i*4.8,0,85+i*8.6)
  local h=13+SIN(i*math.pi/7)*28
  local y=at(q)
  rock(scene,"Saffron escarpment | buttress",V(19,h,29),CFrame.new(q.X,y+h*.34,q.Z)*CFrame.Angles(.13,-.39,i*.072-.24),C(181,113+i*4,74+i*2))
  rock(scene,"Saffron escarpment | caprock",V(15,6,24),CFrame.new(q.X+1.6,y+h*.69,q.Z)*CFrame.Angles(.13,-.39,.14),C(209,143,93))
 end
end
function Live.dress(track,path,sample,ground,parent,contact)
 local scene=Instance.new("Folder");scene.Name="Trackside scenery";scene.Parent=parent
 local flags={}
 local s=track.surface
 local sand=s=="sand"
 local hw=track.width*.5
 local rng=Random.new(sand and 73 or (s=="asphalt" and 126 or 197))
 local previous=-150
 for dist=30,path.length-25,24 do
  local p,t=sample(path,dist)
  local _,prev=sample(path,dist-18)
  local _,nextP=sample(path,dist+15)
  local direction=flat(t)
  local side=direction:Cross(up)
  local curvature=flat(prev):Cross(flat(nextP)).Y
  if not sand then
   for _,sgn in ipairs({-1,1}) do
    local point=p+side*(hw+1.9)*sgn
    local cf=CFrame.lookAt(point,point+direction)
    part(scene,"White reflector post",V(.26,1.62,.31),cf*CFrame.new(0,.82,0),C(225,229,226),Enum.Material.SmoothPlastic)
    part(scene,"Reflector inset",V(.20,.36,.33),cf*CFrame.new(0,1.37,0),C(20,25,29))
    part(scene,"Retroreflector",V(.15,.16,.35),cf*CFrame.new(0,1.40,0),sgn>0 and C(236,245,225) or C(253,69,46),Enum.Material.Neon)
   end
   if ABS(curvature)>.35 and dist-previous>59 then
    local p2=p+side*(hw+2.9)*(curvature>0 and 1 or -1)
    arrow(scene,CFrame.lookAt(p2,p2+direction),curvature<0)
    previous=dist
   end
  end
  if sand or s=="gravel" then
   -- Asymmetric, sparse dune scrub avoids drawing a false roadside.
   local scatter=sand and (rng:NextNumber()<.29 and 1 or 0) or 2
   for j=1,scatter do
    local sgn=sand and (rng:NextNumber()<.5 and -1 or 1) or (j==1 and -1 or 1)
    local q=p+side*(hw+(sand and rng:NextNumber(12,45) or rng:NextNumber(5,20)))*sgn+direction*rng:NextNumber(-8,8)
    local level=ground and ground(q.X,q.Z) or track.groundY
    local sz=rng:NextNumber(.55,sand and 4 or 2.85)
    local grit=sand and C(154,115,72) or C(96,101,93)
    rock(scene,"Eroded basalt",V(sz*1.35,sz*.69,sz),CFrame.new(q.X,level+sz*.18,q.Z)*CFrame.Angles(.32,rng:NextNumber(0,6.28),.38),grit:Lerp(C(111,82,63),rng:NextNumber(0,.5)))
    if sand and rng:NextNumber()<.64 then
     for blade=1,4 do
      local ang=blade*1.58+rng:NextNumber(-.4,.4)
      part(scene,"Dry brush",V(.13,rng:NextNumber(.32,.68),.14),CFrame.new(q.X+cos(ang)*.47,level+.20,q.Z+SIN(ang)*.47)*CFrame.Angles(SIN(ang)*.46,0,.32),C(132,110,66),Enum.Material.Grass)
     end
    end
   end
  end
 end
 if s=="gravel" and ground then
  for d=20,path.length-29,29 do
   local p,t=sample(path,d)
   local side=flat(t):Cross(up)
   for _,sgn in ipairs({-1,1}) do
    local off=hw+rng:NextNumber(19.5,31)
    local q=p+side*(sgn*off)
    local h=ground(q.X,q.Z)
    local ahead=ground(q.X+6*side.X,q.Z+6*side.Z)
    if math.abs(ahead-h)>.9 or rng:NextNumber()<.29 then
     for i=1,3 do
      local a=q+flat(t)*(i*3.1-6.2)+side*sgn*rng:NextNumber(.6,4)
      local y=ground(a.X,a.Z)
      local sz=rng:NextNumber(4,11.8)
      local mat=C(127,124,111):Lerp(C(179,162,136),rng:NextNumber(.10,.65))
      rock(scene,"Fractured slope outcrop",V(sz*.86,sz*rng:NextNumber(.42,1.08),sz*1.41),CFrame.new(a.X,y+sz*.20,a.Z)*CFrame.Angles(.18,rng:NextNumber(0,6.28),sgn*.28),mat)
     end
    end
   end
  end
 end
 if s=="gravel" and ground then
  -- The open east bend is the stage's landmark. Build a low stone retaining wall
  -- below the eyes rather than filling the vista with more roadside props.
  local pivot,best=0,math.huge
  for d=0,path.length-1,4 do
   local p=sample(path,d)
   local gap=(p.X-165)^2+(p.Z-67)^2
   if gap<best then best=gap;pivot=d end
  end
  for d=pivot-33,pivot+33,3.4 do
   local p,t=sample(path,d)
   local forward=flat(t)
   local side=forward:Cross(up)
   local sgn=side.X>0 and 1 or -1
   local q=p+side*sgn*(hw+2.55)
   local cf=CFrame.lookAt(q,q+forward)
   part(scene,"Overlook | slate base",V(.73,.65,3.65),cf*CFrame.new(0,.1,0),C(91,99,110),Enum.Material.Slate)
   part(scene,"Overlook | coping",V(.88,.16,3.49),cf*CFrame.new(0,.49,0),C(148,151,154),Enum.Material.Slate)
  end
  local p,t=sample(path,pivot-38)
  local forward=flat(t)
  local side=forward:Cross(up)
  local q=p+side*(side.X>0 and 1 or -1)*(hw+4.0)
  local cf=CFrame.lookAt(q,q+forward)
  part(scene,"Debed overlook post",V(.18,4.0,.18),cf*CFrame.new(0,2,0),C(132,143,151),Enum.Material.Metal)
  local board=part(scene,"Debed overlook board",V(4.5,1.35,.15),cf*CFrame.new(0,3.4,0),C(35,51,60),Enum.Material.SmoothPlastic)
  local g=Instance.new("SurfaceGui")
  g.Face=Enum.NormalId.Back;g.CanvasSize=Vector2.new(300,88);g.LightInfluence=.55;g.Parent=board
  local label=Instance.new("TextLabel")
  label.BackgroundTransparency=1;label.Size=UDim2.fromScale(1,1);label.Font=Enum.Font.GothamBold
  label.TextColor3=C(225,237,237);label.TextScaled=true;label.Text="DEBED  /  OVERLOOK";label.Parent=g
 end
 stageLandmarks(scene,track,path,sample,ground)
 livingVerge(scene,track,path,sample,ground)
 local gates=sand and 24 or 6
 local flagStations={}
 for i=0,gates-1 do
  local dist=(12+i*path.length/gates)%path.length
  flagStations[#flagStations+1]=dist
  local q,t=sample(path,dist)
  local forward=flat(t)
  local edge=forward:Cross(up)
  for _,sgn in ipairs({-1,1}) do
   local p=q+edge*(hw+3.3)*sgn
   if contact then p=contact(dist,(hw+3.3)*sgn) end
   local color=sand and (sgn==1 and C(0,231,214) or C(35,247,226)) or (sgn==1 and C(197,235,111) or C(44,95,142))
   flutter(scene,CFrame.lookAt(p,p+forward)*CFrame.Angles(0,sgn==1 and math.pi or 0,0),color,i*.9+sgn,flags,sand)
  end
 end
 table.sort(flagStations)
 return flags,flagStations
end
function Live.wind(flags,t,cameraPosition)
 if not flags then return end
 for _,f in ipairs(flags) do
  if (f.anchor.Position-cameraPosition).Magnitude<225 then
   local wave=(t*4.25+f.phase)
   local arm=f.anchor*CFrame.Angles(SIN(wave*.8)*.047,SIN(wave)*.26,.033*SIN(wave*.74))
   f.a.CFrame=arm*CFrame.new(.525,0,0)
   f.b.CFrame=arm*CFrame.new(1.05,0,0)*CFrame.Angles(0,SIN(wave-1.6)*.43,.040*SIN(wave-1.5))*CFrame.new(.475,0,0)
  end
 end
end
function Live.makeDust(track,car,side,axle,radius)
 local list={}
 for _,x in ipairs({-1,1}) do
  local p=part(car,"Wheel wake",V(.13,.13,.13),CFrame.new(side*x,radius*.37,axle+.8),C(111,93,76))
  p.Transparency=1;p.CastShadow=false
  local sm=Instance.new("Smoke")
  sm.Name="Surface dust";sm.Size=2.3;sm.RiseVelocity=.62;sm.Opacity=.20
  sm.Color=track.surface=="sand" and C(183,139,92) or (track.surface=="gravel" and C(139,122,107) or C(172,177,183))
  sm.Enabled=false;sm.Parent=p
  list[#list+1]=sm
 end
 return list
end
function Live.updateDust(dust,track,v,slip,air)
 if not dust then return end
 local t=math.clamp((v-12)/80,0,1)
 for _,p in ipairs(dust) do
  p.Enabled=v>20 and air<.45 and (track.surface~="asphalt" or slip>.23)
  if p.Enabled then
   p.Size=1.1+t*2.4+math.clamp(slip,0,.5)*2.1
   p.Opacity=(track.surface=="sand" and .18 or .12)+t*.13
  end
 end
end
return Live
