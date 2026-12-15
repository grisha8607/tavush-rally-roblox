local Mesh=require(script.Parent:WaitForChild("CinematicMesh"))
local Geo=require(script.Parent:WaitForChild("DakarGeometry"))
for k,v in pairs(require(script.Parent:WaitForChild("ColorGeometry"))) do Geo[k]=v end
for k in pairs(Geo) do if k:match("^4%-") then Geo[k]=nil end end
for k,v in pairs(require(script.Parent:WaitForChild("TireGeometry"))) do Geo[k]=v end
local Garage={}
local V,C=Vector3.new,Color3.fromRGB
local CF=CFrame.new
local SIZE=1.76
Garage.scale=SIZE
Garage.names={"Northline T1","Arax Dune","Obsidian X","Karmir XR","Amber RS","Debed GT"}
Garage.specs={
 {length=2.42,ax=1.52,side=1.23,r=.58,roof=2.09,number=206,body=C(36,80,164),accent=C(244,99,30),profile={steering=.93,stability=1.13,acceleration=.96,brake=.97,grip=1.03,suspension=1.05}},
 {length=2.26,ax=1.45,side=1.28,r=.61,roof=1.91,number=305,body=C(218,222,210),accent=C(238,65,41),profile={steering=1.10,stability=.95,acceleration=1.03,brake=1.04,grip=1.05,suspension=1.08}},
 {length=2.35,ax=1.41,side=1.25,r=.57,roof=1.88,number=119,body=C(40,54,76),accent=C(63,215,173),profile={steering=1.03,stability=1.03,acceleration=1.07,brake=1.02,grip=.99,suspension=.95}},
 {length=2.62,ax=1.58,side=1.23,r=.59,roof=2.18,number=214,body=C(194,35,53),accent=C(239,217,180),rim=C(227,215,196),profile={steering=.91,stability=1.15,acceleration=1.00,brake=.98,grip=1.04,suspension=1.12}},
 {length=2.13,ax=1.34,side=1.32,r=.62,roof=2.01,number=431,body=C(250,198,33),accent=C(37,52,79),rim=C(104,113,125),profile={steering=1.15,stability=.91,acceleration=1.06,brake=1.05,grip=1.07,suspension=1.12}},
 {length=2.42,ax=1.50,side=1.27,r=.585,roof=1.79,number=378,body=C(44,150,76),accent=C(181,226,28),rim=C(173,218,58),profile={steering=1.05,stability=1.02,acceleration=1.09,brake=1.08,grip=1.02,suspension=.98}},
}
-- Palette design only; geometry, road contact dimensions and profile remain unchanged.
local finishes={
 {rim=C(194,152,83), steel=C(159,157,150), paintLift=.082, lamp=C(209,231,247)},
 {rim=C(208,213,218), steel=C(164,171,178), paintLift=.047, lamp=C(224,238,251)},
 {rim=C(155,164,179), steel=C(150,160,169), paintLift=.086, lamp=C(184,216,247)},
 {rim=C(227,215,196), steel=C(155,150,144), paintLift=.061, lamp=C(231,237,240)},
 {rim=C(111,123,136), steel=C(150,157,164), paintLift=.033, lamp=C(216,236,255)},
 {rim=C(173,218,58), steel=C(152,165,161), paintLift=.065, lamp=C(220,237,247)},
}
local decor={
 Trim={C(33,40,47),Enum.Material.SmoothPlastic,0},
 White={C(231,233,226),Enum.Material.SmoothPlastic},
 Ink={C(24,28,34),Enum.Material.SmoothPlastic},
 Glass={C(46,68,85),Enum.Material.Glass,.095},
 Metal={C(143,155,172),Enum.Material.Metal,.11},
 Rubber={C(23,24,24),Enum.Material.Rubber,0},
 Sidewall={C(29,30,29),Enum.Material.Rubber,0},
 Tread={C(39,38,35),Enum.Material.Rubber,0},
 DustRubber={C(47,44,37),Enum.Material.Rubber,0},
 Stencil={C(112,111,102),Enum.Material.SmoothPlastic,0},
 Lamp={C(196,226,250),Enum.Material.Neon},
 Tail={C(245,51,43),Enum.Material.Neon},
}
local function setup(p,name,parent)
 p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=parent
 return p
end
local function part(p,name,size,cf,color,mat)
 local o=setup(Instance.new("Part"),name,p)
 o.Size=size;o.CFrame=cf;o.Material=mat or Enum.Material.SmoothPlastic;o.Color=color
 o.TopSurface=Enum.SurfaceType.Smooth;o.BottomSurface=Enum.SurfaceType.Smooth
 return o
end
local function model(name)
 local m=Instance.new("Model");m.Name=name
 local pivot=part(m,"Local pivot",V(.1,.1,.1),CF(),C(0,0,0))
 pivot.Transparency=1;pivot.CastShadow=false;m.PrimaryPart=pivot
 return m
end
-- Original race-car front ends and an open layered greenhouse. Vehicles retain the
-- exact Route Guide chassis, wheel mounts, suspension, steering and collision envelope.
local glazing={
 {front=-.77,top=-.22,tail=.69,back=.99,w=.84,rake=.11,skew=.04,lampW=.39,lampX=.62},
 {front=-.94,top=-.38,tail=.55,back=.76,w=.82,rake=.08,skew=.02,lampW=.36,lampX=.56},
 {front=-.73,top=-.16,tail=.72,back=1.41,w=.84,rake=.13,skew=.04,lampW=.42,lampX=.62},
 {front=-.84,top=-.27,tail=.98,back=1.34,w=.84,rake=.17,skew=.065,lampW=.47,lampX=.63},
 {front=-.99,top=-.32,tail=.43,back=.66,w=.83,rake=.09,skew=.034,lampW=.39,lampX=.56},
 {front=-.61,top=-.06,tail=.69,back=1.60,w=.82,rake=.132,skew=.05,lampW=.42,lampX=.62},
}
local function dayV(x,y,z) return V(x*SIZE,y*SIZE,z*SIZE) end
local function dayPart(m,n,x,y,z,w,h,d,c,mat,roll)
 return part(m,n,V(w,h,d)*SIZE,CF(x*SIZE,y*SIZE,z*SIZE)*(roll or CF()),c,mat)
end
local function dayBar(m,n,a,b,x,y,c,mat)
 local d=(a-b).Magnitude
 if d<.003 then return end
 return part(m,n,V(x*SIZE,y*SIZE,d),CFrame.lookAt((a+b)*.5,b),c,mat)
end
local function nativeTriangle(m,name,a,b,c,color,mat,opacity)
 local ab,ac,bc=b-a,c-a,c-b
 local ab2,ac2,bc2=ab:Dot(ab),ac:Dot(ac),bc:Dot(bc)
 if ab2>=ac2 and ab2>=bc2 then c,a=a,c
 elseif ac2>=bc2 and ac2>=ab2 then a,b=b,a end
 ab,ac,bc=b-a,c-a,c-b
 if ac:Cross(ab).Magnitude<.00005 then return end
 local right=ac:Cross(ab).Unit
 local up=bc:Cross(right).Unit
 local back=bc.Unit
 local h=math.abs(ab:Dot(up))
 if h<.01 then return end
 local function create(center,d,side)
  if d<.01 then return end
  local p=setup(Instance.new("WedgePart"),name,m)
  p.Size=V(.019,h,d);p.CFrame=CFrame.fromMatrix(center,right*side,up,back*side)
  p.Material=mat;p.Color=color;p.Transparency=opacity or 0
  p.CastShadow=false
 end
 create((a+b)*.5,math.abs(ab:Dot(back)),1)
 create((a+c)*.5,math.abs(ac:Dot(back)),-1)
end
local function newSurface() return {v={},n={},f={}} end
local function pushTri(s,a,b,c,dir)
 local x=(b-a):Cross(c-a)
 if x.Magnitude<.000045 then return end
 if x:Dot(dir)<0 then b,c=c,b;x=x*-1 end
 local n=x.Unit
 local i=#s.v
 s.v[i+1]=a;s.v[i+2]=b;s.v[i+3]=c
 s.n[i+1]=n;s.n[i+2]=n;s.n[i+3]=n
 s.f[i+1]=i+1;s.f[i+2]=i+2;s.f[i+3]=i+3
end
local function addQuad(s,a,b,c,d,dir)
 pushTri(s,a,b,c,dir);pushTri(s,a,c,d,dir)
end
local function quilt(s,func,dir,uCount,vCount)
 for i=0,uCount-1 do
  for j=0,vCount-1 do
   local u0,u1,v0,v1=i/uCount,(i+1)/uCount,j/vCount,(j+1)/vCount
   addQuad(s,func(u0,v0),func(u1,v0),func(u1,v1),func(u0,v1),dir)
  end
 end
end
local function dayMesh(m,name,s,color,mat,mesh,opacity,reflectance)
 if #s.v==0 then return end
 if mesh then
  local n=Mesh.build(name,s.v,s.n,s.f,m,color,mat)
  if n then
   n.Transparency=opacity or 0;n.Reflectance=reflectance or 0
   n.DoubleSided=true;n.CastShadow=false
   return n
  end
 end
 for i=1,#s.f,3 do
  nativeTriangle(m,name,s.v[s.f[i]],s.v[s.f[i+1]],s.v[s.f[i+2]],color,mat,opacity)
 end
end
local function tube(m,name,a,b,r,c,mat)
 local len=(a-b).Magnitude
 local p=part(m,name,V(len,r*2,r*2),CFrame.lookAt((a+b)*.5,b)*CFrame.Angles(0,math.pi/2,0),c,mat)
 p.Shape=Enum.PartType.Cylinder
 return p
end
local function ends(m,d,g,hi,background)
 local outer=C(16,20,25)
 local black=C(20,25,31)
 local steel=C(99,114,124)
 local front=V(0,0,-1)
 local glassTint=C(135,148,153)
 local lampIn=12
 local smooth=Enum.Material.SmoothPlastic
 local bright=C(195,216,224)
 local y0=hi and 1.14 or 1.25
 if not hi then
  for _,side in ipairs({-1,1}) do
   local x=side*g.lampX
   local z=-d.length-.018
   local yaw=CFrame.Angles(0,side*.13,0)
   dayPart(m,"Swept headlamp outer bezels",x,y0,z,.47,.16,.11,outer,smooth,yaw)
   dayPart(m,"Inset lamp cavity",x,y0,z-.061,.391,.114,.03,black,smooth,yaw)
   dayPart(m,"Narrow running-light signatures",x,y0+.051,z-.086,.337,.013,.011,bright,Enum.Material.Neon,yaw)
   if not background then
    for j=-1,1,2 do
     tube(m,"Machined projector rings",dayV(x+j*.087,y0-.012,z-.052),dayV(x+j*.087,y0-.012,z-.093),.048,steel,Enum.Material.Metal)
     local opt=tube(m,"Smoked optical projectors",dayV(x+j*.087,y0-.012,z-.093),dayV(x+j*.087,y0-.012,z-.105),.037,glassTint,Enum.Material.Glass)
     opt.Transparency=.08
    end
   end
  end
  return
 end
 local bezel,newCut,lens,led,metalRim=newSurface(),newSurface(),newSurface(),newSurface(),newSurface()
 for _,s in ipairs({-1,1}) do
  local x0=g.lampX-g.lampW*.52
  local x1=g.lampX+g.lampW*.60
  -- Returns a swept face. The outboard side wraps back toward the fender.
  local function at(u,y,depth)
   return dayV(s*(x0+(x1-x0)*u),y,-d.length-.018+g.skew*u*u+depth)
  end
  local bottom=y0-.103
  local top=y0+.092
  local polygon={at(0,bottom+.047,.0),at(.20,bottom+.009,-.008),at(.77,bottom-.002,.004),at(1,bottom+.041,.020),
   at(.991,top-.041,.020),at(.77,top+.011,-.001),at(.21,top-.011,-.010),at(0,top-.047,0)}
  local center=at(.49,y0,-.021)
  for i=1,#polygon do pushTri(bezel,polygon[i],polygon[i%#polygon+1],center,front) end
  addQuad(newCut,at(.11,bottom+.047,-.030),at(.87,bottom+.047,-.027),at(.86,top-.030,-.027),at(.11,top-.033,-.030),front)
  -- Dark graphite lens faces with machined surrounds; DRLs are the only emissive whites.
  for _,u in ipairs({.37,.65}) do
   local cx=x0+(x1-x0)*u
   local cy=y0-.018
   local cz=-d.length-.056+g.skew*u*u
   local rx,ry=.046,.034
   local count=hi and 12 or 8
   for j=0,count-1 do
    local j0,j1=j/count*math.pi*2,(j+1)/count*math.pi*2
    local function oval(t,r,z)
     return dayV(s*(cx+rx*math.cos(t)*r),cy+ry*math.sin(t)*r,z)
    end
    addQuad(metalRim,oval(j0,1,cz),oval(j1,1,cz),oval(j1,.75,cz-.007),oval(j0,.75,cz-.007),front)
    pushTri(lens,oval(j0,.75,cz-.007),oval(j1,.75,cz-.007),dayV(s*cx,cy,cz-.016),front)
   end
  end
  local drl=hi and {at(.11,top-.050,-.045),at(.35,top-.036,-.052),at(.67,top-.029,-.050),at(.84,top-.042,-.052),at(.92,top-.072,-.043)}
   or {at(.15,top-.054,-.044),at(.54,top-.035,-.054),at(.86,top-.055,-.044)}
  for i=1,#drl-1 do
   local a,b=drl[i],drl[i+1]
   local lift=dayV(0,.012,0)
   addQuad(led,a,b,b+lift,a+lift,front)
  end
 end
 dayMesh(m,"Swept headlamp outer bezels",bezel,outer,smooth,hi,0,.03)
 dayMesh(m,"Inset lamp cavity",newCut,black,smooth,hi)
 dayMesh(m,"Machined projector rings",metalRim,steel,Enum.Material.Metal,hi,0,.12)
 dayMesh(m,"Smoked optical projectors",lens,glassTint,Enum.Material.Glass,hi,.08,.08)
 dayMesh(m,"Narrow running-light signatures",led,bright,Enum.Material.Neon,hi)
end

local function cabin(m,d,g,hi,index,background)
 local topY=d.roof-.066
 local baseY=1.425
 local half=g.w-.11
 local topHalf=.620
 local front=V(0,0,-1)
 local rear=V(0,0,1)
 local shell,roof=newSurface(),newSurface()
 local rubber=C(24,28,32)
 local slim=C(33,39,45)
 local trim=C(54,58,66)
 local function point(sign,t,f)
  local z=f and (g.front+(g.top-g.front)*t) or (g.back+(g.tail-g.back)*t)
  return dayV(sign*(half+(topHalf-half)*t),baseY+(topY-baseY)*t,z)
 end
 local function pane(t,v,f)
  local a,b=point(-1,v,f),point(1,v,f)
  local amount=math.sin(t*math.pi)*math.sin(v*math.pi*.92)*g.rake
  local bow=dayV(0,.029*amount,amount*(f and -1 or .42))
  return a:Lerp(b,t)+bow
 end
 quilt(shell,function(u,v)return pane(u,v,true)end,front,hi and 10 or (background and 1 or 3),hi and 5 or (background and 1 or 2))
 quilt(shell,function(u,v)return pane(u,v,false)end,rear,hi and 8 or (background and 1 or 2),hi and 4 or (background and 1 or 2))
 for _,s in ipairs({-1,1}) do
  local dir=V(s,0,0)
  local function side(u,t)
   return point(s,t,true):Lerp(point(s,t,false),u)+dayV(s*.036*math.sin(u*math.pi)*math.sin(t*math.pi),0,0)
  end
  quilt(shell,side,dir,hi and 10 or (background and 1 or 3),hi and 5 or (background and 1 or 2))
  -- Real depth: b-pillar and seals separated from glass, hard-top shelter,
  -- dashboard, two seatbacks and a visible steering hoop behind windshield.
  dayBar(m,"Glazing A-pillar",point(s,0,true),point(s,1,true),.067,.064,d.body)
  dayBar(m,"Glazing C-pillar",point(s,0,false),point(s,1,false),.075,.066,d.body)
  dayBar(m,"Window outer seal",point(s,0,true),point(s,0,false),.039,.042,rubber)
  dayBar(m,"Satin B-pillar",side(.57,.02),side(.57,.99),.040,.049,slim)
  dayBar(m,"Roof edge seal",point(s,1,true),point(s,1,false),.037,.046,rubber)
  dayPart(m,"Rally seatback",s*.31,baseY+.153,.59,.30,.42,.12,slim,nil,CFrame.Angles(.22,0,0))
  if not background then
   dayPart(m,"Bucket seat",s*.31,baseY-.065,.38,.35,.17,.48,slim,nil,CFrame.Angles(-.09,0,0))
   dayPart(m,"Pinned head restraint",s*.31,baseY+.329,.63,.24,.14,.12,trim,nil,CFrame.Angles(.19,0,0))
   dayBar(m,"Interior cage diagonal",dayV(s*.55,baseY,.59),dayV(s*.50,topY-.09,g.tail-.04),.035,.035,trim,Enum.Material.Metal)
  end
 end
 dayBar(m,"Window header seal",point(-1,1,true),point(1,1,true),.045,.047,rubber)
 dayBar(m,"Windscreen base seal",point(-1,0,true),point(1,0,true),.037,.058,rubber)
 dayPart(m,"Recessed soft-touch dash",0,baseY-.019,g.front+.21,1.31,.115,.39,slim,nil,CFrame.Angles(.08,0,0))
 dayPart(m,"Dash telemetry cowl",-.308,baseY+.048,g.front+.37,.29,.085,.20,trim)
 if hi then
  local cx,cy,cz=-.317,baseY+.09,g.front+.48
  for j=0,11 do
   local a,b=j/12*math.pi*2,(j+1)/12*math.pi*2
   tube(m,"Steering hoop",dayV(cx+math.cos(a)*.12,cy+math.sin(a)*.11,cz),
    dayV(cx+math.cos(b)*.12,cy+math.sin(b)*.11,cz),.013,rubber,Enum.Material.Rubber)
  end
 end
 if not hi then
  local function roofPt(u,t)
   local z=g.top+(g.tail-g.top)*t
   local bump=.052*math.sin(t*math.pi)*math.sin(u*math.pi)
   return dayV((2*u-1)*.674,d.roof+.018+bump,z)
  end
  quilt(roof,roofPt,V(0,1,0),background and 2 or 4,background and 1 or 2)
  dayMesh(m,"Curved competition roof",roof,d.body,Enum.Material.SmoothPlastic,hi,0,.025)
 end
 -- Neutral smoke rather than opaque blue; cockpit is visible in both render paths.
 local highTint=index==4 and C(91,106,108) or C(84,101,108)
 dayMesh(m,"Laminated windshield and side glazing",shell,highTint,Enum.Material.Glass,hi,hi and .46 or .38,.048)
end

local function alloys(m)
 local pos=V(1,0,0)
 local finish=newSurface()
 local cut=newSurface()
 local barrel=newSurface()
 local function polar(a,r,x)
  return dayV(x,math.cos(a)*r,math.sin(a)*r)
 end
 local function profile(s,left,right)
  for i=0,39 do
   local a,b=i/40*math.pi*2,(i+1)/40*math.pi*2
   addQuad(s,polar(a,left[1],left[2]),polar(b,left[1],left[2]),
    polar(b,right[1],right[2]),polar(a,right[1],right[2]),pos)
  end
 end
 profile(cut,{.409,.235},{.391,.272})
 profile(cut,{.391,.272},{.370,.275})
 profile(finish,{.370,.275},{.348,.252})
 profile(barrel,{.348,.252},{.327,.234})
 profile(barrel,{.327,.234},{.093,.239})
 profile(cut,{.106,.266},{.091,.284})
 for i=0,6 do
  local a=i/7*math.pi*2
  local tip=a+.09
  -- Paired machined spokes: crisp front facet, dark recessed web.
  for _,side in ipairs({-1,1}) do
   local v1=polar(a+side*.11,.126,.277)
   local v2=polar(a+side*.31,.330,.256)
   local v3=polar(tip+side*.38,.359,.256)
   local v4=polar(a+side*.29,.170,.276)
   addQuad(finish,v1,v2,v3,v4,pos)
   addQuad(cut,v1,v2,polar(a+side*.31,.329,.244),polar(a+side*.11,.126,.254),pos)
  end
  local a0=a-.058
  local a1=a+.058
  addQuad(cut,polar(a0,.077,.288),polar(a0,.098,.288),polar(a1,.098,.288),polar(a1,.077,.288),pos)
 end
 profile(finish,{.091,.284},{.010,.283})
 local cavity=dayMesh(m,"Deep graphite wheel barrel",barrel,C(29,35,41),Enum.Material.Metal,true,0,.03)
 local paint=dayMesh(m,"9-Rim:Forged paired spokes",finish,C(189,197,205),Enum.Material.Metal,true,0,.14)
 local edge=dayMesh(m,"9-Metal:Diamond-cut rim edge",cut,C(174,184,196),Enum.Material.Metal,true,0,.18)
 return cavity and paint and edge
end

local function rockerDetails(m,d,g,hi,index)
 local painted=d.body
 local black=C(21,27,34)
 local front=-d.length
 local hood,grain1,grain2=newSurface(),newSurface(),newSurface()
 local up=V(0,1,0)
 local function onLip(x,z)
  local curve=.072*(math.abs(x)/.744)^3
  return dayV(x,.918+curve*.21-z*.011,front-.05+z+curve)
 end
 for j=0,7 do
  local a=(j/8-.5)*1.48
  local b=((j+1)/8-.5)*1.48
  addQuad(hood,onLip(a,0),onLip(b,0),onLip(b,.24),onLip(a,.24),up)
 end
 dayMesh(m,"Radiused composite front splitter",hood,black,Enum.Material.SmoothPlastic,hi,0,.07)
 -- Very small exposed woven-fibre strip. Both patterns follow the exact
 -- curved substrate; no external texture IDs and no separate collision/decal.
 if hi then
  for x=0,25 do
   for z=0,4 do
    local xx=-.675+x*.053
    local zz=.023+z*.035
    local f=(x+z)%2==0 and grain1 or grain2
    local function on(a,b) return onLip(a,b)+dayV(0,.002,0) end
    addQuad(f,on(xx,zz),on(xx+.025,zz),on(xx+.042,zz+.018),on(xx+.017,zz+.018),up)
   end
  end
  dayMesh(m,"Composite weave warp",grain1,C(31,40,47),Enum.Material.SmoothPlastic,hi,0,.05)
  dayMesh(m,"Composite weave weft",grain2,C(41,49,54),Enum.Material.SmoothPlastic,hi,0,.08)
 end
 for _,s in ipairs({-1,1}) do
  local z=math.min(g.back,.94)
  if index~=2 and index~=5 then
   -- Sandwiched accent strip and recessed fine side tunnel.
   local t0=dayV(s*.939,.767,z-.64)
   local t1=dayV(s*.950,.799,z+.39)
   dayBar(m,"Recessed rocker blade",t0,t1,.039,.096,black)
   dayBar(m,"Rocker painted fine edge",t0+dayV(0,.044,0),t1+dayV(0,.044,0),.026,.018,painted)
  end
 end
 if index==4 then
  -- Karmir has a fine break on the forward quarter, with a metal tunnel behind
  -- it instead of the old plain area around the headlight.
  local p=dayPart(m,"Karmir central grille recess",0,1.098,front+.007,.73,.147,.038,black)
  p.Reflectance=.015
  for j=0,2 do
   dayPart(m,"Karmir intake blade",0,1.049+.039*j,front-.016,.64,.013,.024,C(78,84,86),Enum.Material.Metal)
  end
 end
end
local function fitApex(m,d,index,hi,background)
 local g=glazing[index]
 cabin(m,d,g,hi,index,background)
 ends(m,d,g,hi,background)
 if not background then rockerDetails(m,d,g,hi,index) end
end

local function plate(m,name,txt,x,y,z,w,h,body,ink,s)
 local p=part(m,name,V(.033,h,w)*SIZE,CF(x*SIZE,y*SIZE,z*SIZE),body)
 local gui=Instance.new("SurfaceGui")
 gui.Face=s==1 and Enum.NormalId.Right or Enum.NormalId.Left
 gui.LightInfluence=.55;gui.CanvasSize=Vector2.new(420,128);gui.Parent=p
 local t=Instance.new("TextLabel")
 t.BackgroundTransparency=1;t.Size=UDim2.fromScale(1,1);t.Text=txt;t.TextColor3=ink
 t.Font=Enum.Font.GothamBlack;t.TextScaled=true;t.Parent=gui
end
local function fallbackBody(d,i)
 local m=model(Garage.names[i]);local w,z=d.side,d.length
 local typeIndex=(i-1)%3+1
 local function b(n,x,y,l,a,h,k,c,mat,roll)
  return part(m,n,V(a,h,k)*SIZE,CF(x*SIZE,y*SIZE,l*SIZE)*(roll or CF()),c,mat)
 end
 b("Skid hull",0,.76,0,1.51,.44,z*1.89,decor.Trim[1])
 b("Rounded body",0,1.15,0,1.87,.42,z*1.94,d.body)
 b("Side sill",0,.66,0,1.91,.12,1.48,d.accent,Enum.Material.Metal)
 b("Safety tub",0,1.281,.16,1.49,.18,1.71,decor.Trim[1])
 b("Hood livery",.19,1.367,-1.47,.40,.025,1.26,d.accent,nil,CFrame.Angles(-.04,0,0))
 b("Front guard",0,.89,-z-.01,1.78,.14,.17,decor.Trim[1],Enum.Material.Metal)
 local rad=d.r+.13
 for _,s in ipairs({-1,1}) do
  for _,ax in ipairs({-d.ax,d.ax}) do
   for j=0,6 do
    local a=math.pi*j/6
    b("Flared independent fender",s*(w-.045),d.r+math.sin(a)*rad,ax+math.cos(a)*rad,.37,.11,.41,d.body,
      nil,CFrame.Angles(-a+math.pi/2,0,0))
   end
  end
  b("Front light unit",s*.64,1.22,-z+.02,.47,.12,.17,decor.Ink[1])
  b("Rear LED",s*.67,1.24,z+.03,.34,.05,.06,decor.Tail[1],Enum.Material.Neon)
  plate(m,"Race number",tostring(d.number),s*.976,1.20,-.26,.39,.24,decor.White[1],decor.Ink[1],s)
  plate(m,"Team livery",({"TAVUSH","ARAX","TAVUSH","KARMIR","AMBER","DEBED"})[i],s*.976,1.06,.31,.52,.11,d.accent,decor.Ink[1],s)
 end
 if typeIndex==1 then
  b("Open recovery tray",0,1.32,1.47,1.55,.09,1.46,decor.Trim[1],Enum.Material.Metal)
  for _,s in ipairs({-1,1}) do
   b("External roll cage",s*.64,1.62,1.34,.073,.079,.88,decor.Ink[1],nil,CFrame.Angles(-.55,0,0))
  end
 elseif typeIndex==2 then
  b("Roof LED pod",0,1.99,-.48,1.27,.13,.23,decor.Trim[1])
  b("Roof LED",0,1.99,-.604,1.15,.048,.025,decor.Lamp[1],Enum.Material.Neon)
 else
  b("Raised roof intake",0,1.96,.28,.67,.23,.47,d.accent)
  b("Wing",0,1.51,2.04,1.64,.072,.44,d.body,nil,CFrame.Angles(.13,0,0))
 end
 -- The low-end renderer still gets a deliberately two-tone sill and tire/metal contrast.
 local function dirtSide(s,k)
  local p=b("Sill dust hint",s*.96,.67+(k-1)*.034,0,.022,.032,1.43,C(139,104,75))
  p.Transparency=1;p.CastShadow=false;p:SetAttribute("DustLayer",k)
 end
 for _,s in ipairs({-1,1}) do for k=1,2 do dirtSide(s,k) end end
 return m
end
local code="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local lut={}
for i=1,#code do lut[code:byte(i)]=i-1 end
local function decode(s)
 local blocks={}
 for a=1,#s,4096 do
  local t={}
  for i=a,math.min(a+4095,#s),4 do
   local n1,n2,n3,n4=s:byte(i,i+3)
   local x,y,z,w=lut[n1],lut[n2],lut[n3],lut[n4]
   t[#t+1]=string.char(x*4+math.floor(y/16))
   if z then t[#t+1]=string.char((y%16)*16+math.floor(z/4)) end
   if w then t[#t+1]=string.char((z%4)*64+w) end
  end
  blocks[#blocks+1]=table.concat(t)
 end
 return buffer.fromstring(table.concat(blocks))
end
-- Shade only coachwork and livery. Existing model normals, positions and face indices stay intact.
local function sheen(points,normals,base,finish,d,kind)
 local t={}
 local value={}
 for i,v in ipairs(points) do
  local h=math.clamp((v.Y/SIZE-.60)/math.max(.6,d.roof-.60),0,1)
  local n=normals[i]
  local band=math.clamp(math.floor(7*(.28*h+.47*math.max(0,n.Y)+.25*math.abs(n.X))+.5),0,7)
  if not value[band] then
   local lift=finish.paintLift*(kind=="Accent" and .60 or 1)
   value[band]=band>=3 and base:Lerp(C(232,240,246),lift*(band-3)/4)
    or base:Lerp(C(23,25,29),lift*(3-band)/3)
  end
  t[i]={band,value[band]}
 end
 return t
end

-- Clip dust to thin low-side bands on the real surface. Offset by 0.008 studs to
-- avoid z-fighting without changing the solid silhouette or suspension pose.
local dustBands={{.42,.78,.28},{.78,.93,.16},{.93,1.06,.075}}
local function clipY(poly,plane,keepAbove)
 local result={}
 local function inside(p) return (keepAbove and p[1].Y>=plane) or (not keepAbove and p[1].Y<=plane) end
 local a=poly[#poly]
 for _,b in ipairs(poly) do
  local ai,bi=inside(a),inside(b)
  if ai~=bi then
   local t=(plane-a[1].Y)/(b[1].Y-a[1].Y)
   local normal=a[2]:Lerp(b[2],t)
   result[#result+1]={a[1]:Lerp(b[1],t),normal.Magnitude>.01 and normal.Unit or a[2]}
  end
  if bi then result[#result+1]=b end
  a=b
 end
 return result
end
local function gatherDust(out,points,normals,faces,d,kind)
 for i=1,#faces,3 do
  local a,b,c=faces[i],faces[i+1],faces[i+2]
  local pa,pb,pc=points[a],points[b],points[c]
  local na,nb,nc=normals[a],normals[b],normals[c]
  local floor=math.min(pa.Y,pb.Y,pc.Y)
  local top=math.max(pa.Y,pb.Y,pc.Y)
  local x=(pa.X+pb.X+pc.X)/(3*SIZE)
  local z=(pa.Z+pb.Z+pc.Z)/(3*SIZE)
  local n=na+nb+nc
  local side=(math.abs(x)>d.side*.60 and n.X*x>.14)
  local endPanel=math.abs(z)>d.length*.83 and n.Z*z>.24
  if floor<1.06*SIZE and top>.42*SIZE and (side or endPanel) and math.abs(n.Y)<1.9 then
   for layer,band in ipairs(dustBands) do
    if floor<band[2]*SIZE and top>band[1]*SIZE then
     local poly=clipY({{pa,na},{pb,nb},{pc,nc}},band[1]*SIZE,true)
     if #poly>=3 then poly=clipY(poly,band[2]*SIZE,false) end
     if #poly>=3 then
      local q=out[layer]
      for j=2,#poly-1 do
       local p0,p1,p2=poly[1],poly[j],poly[j+1]
       if (p1[1]-p0[1]):Cross(p2[1]-p0[1]).Magnitude>.000065 then
        for _,p3 in ipairs({p0,p1,p2}) do
         q.v[#q.v+1]=p3[1]+p3[2]*.008
         q.n[#q.n+1]=p3[2]
         q.f[#q.f+1]=#q.v
        end
       end
      end
     end
    end
   end
  end
 end
end
local function createGeo(prefix,m,d,finish)
 local count=0
 local dust=(prefix~=9) and {{v={},n={},f={}},{v={},n={},f={}},{v={},n={},f={}}} or nil
 for key,p in pairs(Geo) do
  local group,kind=key:match("^(%d+)%-([%w]+):%d+$")
  if tonumber(group)==prefix and (kind~="Glass" or prefix==9)
    and (prefix~=9 or (kind~="Rim" and kind~="Metal" and kind~="Ink")) then
   local v,f=decode(p[1]),decode(p[2])
   local xyz,nor,faces={},{},{}
   for i=0,buffer.len(v)-1,9 do
    xyz[#xyz+1]=V(buffer.readi16(v,i),buffer.readi16(v,i+2),buffer.readi16(v,i+4))*(SIZE/2048)
    local n=V(buffer.readi8(v,i+6),buffer.readi8(v,i+7),buffer.readi8(v,i+8))
    nor[#nor+1]=n.Magnitude>.01 and n.Unit or Vector3.yAxis
   end
   for i=0,buffer.len(f)-1,2 do faces[#faces+1]=buffer.readu16(f,i)+1 end
   -- Retain the independently modelled roof auxiliary lights, discard superseded
   -- front emitter geometry to avoid the old bright discs bleeding through the new lens.
   if kind=="Lamp" and prefix~=9 then
    local kept={}
    for i=1,#faces,3 do
     local a,b,c=faces[i],faces[i+1],faces[i+2]
     if (xyz[a].Y+xyz[b].Y+xyz[c].Y)/(3*SIZE)>1.47 then
      kept[#kept+1]=a;kept[#kept+1]=b;kept[#kept+1]=c
     end
    end
    faces=kept
   end
   if #faces>0 then
   count=count+1
   local mat=decor[kind]
   if kind=="Body" then mat={d.body,Enum.Material.SmoothPlastic,prefix==5 and .077 or .055}
   elseif kind=="Accent" then mat={d.accent,Enum.Material.SmoothPlastic,.018}
   elseif kind=="Rim" then mat={C(177,185,197),Enum.Material.Metal,.12}
   elseif kind=="Metal" then mat={finish.steel,Enum.Material.Metal,.105}
   elseif kind=="Lamp" then mat={finish.lamp,Enum.Material.Neon,0}
   elseif not mat then mat={d.accent,Enum.Material.SmoothPlastic,.018} end
   local tint=(kind=="Body" or kind=="Accent") and sheen(xyz,nor,mat[1],finish,d,kind) or nil
   local o,err=Mesh.build(key,xyz,nor,faces,m,tint and C(255,255,255) or mat[1],mat[2],tint)
   if not o and tint then o,err=Mesh.build(key,xyz,nor,faces,m,mat[1],mat[2]) end
   if not o then return nil,err end
   o.Reflectance=mat[3] or 0
   o.DoubleSided=kind=="Body" or kind=="Accent" or kind=="White" or kind=="Ink" or kind=="Tread" or kind=="DustRubber" or kind=="Stencil"
   if kind=="DustRubber" and prefix==9 then o:SetAttribute("DustTire",true) end
   if dust and (kind=="Body" or kind=="Accent" or kind=="Trim") then gatherDust(dust,xyz,nor,faces,d,kind) end
   end
  end
 end
 if dust then
  for layer,q in ipairs(dust) do
   if #q.f>0 then
    local o=Mesh.build("Surface patina "..layer,q.v,q.n,q.f,m,C(142,111,83),Enum.Material.SmoothPlastic)
    if o then
     o.Transparency=1;o.CastShadow=false;o:SetAttribute("DustLayer",layer)
    end
   end
  end
 end
 return count>0
end
local cache, fallbackCache, backgroundCache={},{},{}
local wheelTemplate
local function backupWheel(d,finish,background)
 local m=model("Tire")
 local function disc(name,x,w,rad,color,material)
  local p=part(m,name,V(w,rad*2,rad*2),CF(x,0,0),color,material);p.Shape=Enum.PartType.Cylinder
 end
 disc("All terrain tire",0,.42*SIZE,d.r*SIZE,decor.Rubber[1],Enum.Material.Rubber)
 disc("Matt sidewall",.205*SIZE,.044*SIZE,d.r*SIZE*.93,decor.Sidewall[1],Enum.Material.Rubber)
 disc("Machined outer lip",.230*SIZE,.027*SIZE,d.r*SIZE*.69,finish.steel,Enum.Material.Metal)
 disc("Recessed wheel well",.245*SIZE,.028*SIZE,d.r*SIZE*.62,C(29,32,37),Enum.Material.SmoothPlastic)
 disc("Wheel hub",.272*SIZE,.047*SIZE,d.r*SIZE*.23,finish.steel,Enum.Material.Metal)
 local spokes=background and 5 or 7
 for i=0,spokes-1 do
  local a=i*math.pi*2/spokes
  part(m,"Wheel spoke",V(.039,.24,.044)*SIZE,CF(.269*SIZE,math.cos(a)*d.r*.40*SIZE,math.sin(a)*d.r*.40*SIZE)*CFrame.Angles(a,0,0),finish.rim,Enum.Material.Metal)
 end
 return m
end
local function attachWheels(m,d,high,finish,background)
 for _,x in ipairs({-1,1}) do
  for _,z in ipairs({-1,1}) do
   local w=high and wheelTemplate and wheelTemplate:Clone() or backupWheel(d,finish,background)
   if high and wheelTemplate then
    w:ScaleTo(d.r/.602)
    for _,p in ipairs(w:GetChildren()) do
     if p.Name:match("^9%-Rim:") then p.Color=finish.rim
     elseif p.Name:match("^9%-Metal:") then p.Color=finish.steel end
    end
   end
   w.Name=(z<0 and "Front" or "Rear")..(x==-1 and "Left" or "Right")
   w:SetAttribute("Side",x);w:SetAttribute("Axle",z)
   w:SetAttribute("WheelStand",d.r*SIZE)
   w.Parent=m
   w:PivotTo(CF(x*d.side*SIZE,d.r*SIZE,z*d.ax*SIZE)*CFrame.Angles(0,x<0 and math.pi or 0,0))
  end
 end
end
function Garage.build(id,parent,useMesh,background)
 local d,finish=Garage.specs[id],finishes[id]
 if useMesh and cache[id]==nil then
  local m=model(Garage.names[id])
  local ok,err=createGeo(id>3 and id+1 or id,m,d,finish)
  if ok and wheelTemplate==nil then
   local wheel=model("Wheel")
   local good=createGeo(9,wheel,d,finish)
   if good and alloys(wheel) then wheelTemplate=wheel else wheel:Destroy();wheelTemplate=false end
  end
  if ok then
   fitApex(m,d,id,true);attachWheels(m,d,true,finish);cache[id]=m
  else
   m:Destroy();cache[id]=false
   warn("Tavush Raid: using original simplified car: "..tostring(err))
  end
 end
 local template=useMesh and cache[id]
 if not template then
  local tier=background and backgroundCache or fallbackCache
  if not tier[id] then
   local m=fallbackBody(d,id);fitApex(m,d,id,false,background);attachWheels(m,d,false,finish,background);tier[id]=m
  end
  template=tier[id]
 end
 local m=template:Clone();m.Parent=parent;return m
end
local DriveRig=require(script.Parent:WaitForChild("DriveRig"))
local byModel=setmetatable({},{__mode="k"})
local bulkOK=true
local function layout(m)
 local root=m:GetPivot()
 local rig={body={},wheel={},items={},frames={}}
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") then
   local ancestor=p.Parent
   while ancestor and ancestor~=m and not ancestor:GetAttribute("Axle") do ancestor=ancestor.Parent end
   local index=#rig.items+1
   rig.items[index]=p
   if ancestor and ancestor~=m then
    local entry=rig.wheel[ancestor]
    if not entry then entry={};rig.wheel[ancestor]=entry end
    entry[#entry+1]={index=index,pose=ancestor:GetPivot():ToObjectSpace(p.CFrame)}
   else
    rig.body[#rig.body+1]={index=index,pose=root:ToObjectSpace(p.CFrame)}
   end
  end
 end
 rig.move=function(wheel,cf)
  for _,j in ipairs(rig.wheel[wheel] or {}) do rig.frames[j.index]=cf*j.pose end
 end
 return rig
end
function Garage.animate(m,cf,id,steer,speed,dt,air,squat,opts)
 local spec=Garage.specs[id]
 opts=opts or {}
 local nextDt=dt
 if bulkOK then
  local info=byModel[m]
  if not info then info=layout(m);byModel[m]=info end
  for _,j in ipairs(info.body) do info.frames[j.index]=cf*j.pose end
  opts.move=info.move
  DriveRig.animate(m,cf,spec,SIZE,steer,speed,dt,air,squat,opts)
  opts.move=nil
  local ok=pcall(function()
   workspace:BulkMoveTo(info.items,info.frames,Enum.BulkMoveMode.FireCFrameChanged)
  end)
  if ok then return end
  bulkOK=false;nextDt=0
 end
 m:PivotTo(cf)
 DriveRig.animate(m,cf,spec,SIZE,steer,speed,nextDt,air,squat,opts)
end
-- Called by the client when it has race exposure. This never changes physics.
local dustState=setmetatable({},{__mode="k"})
local finishDust={
 asphalt={gain=.005,limit=.16,color=C(102,96,88)},
 gravel={gain=.040,limit=.77,color=C(142,111,83)},
 sand={gain=.065,limit=1,color=C(177,141,94)},
}
local function dustFor(m)
 local q=dustState[m]
 if q then return q end
 q={body={},tire={},amount=0,tick=0,last=-1,surface=""}
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") then
   local layer=p:GetAttribute("DustLayer")
   if layer and dustBands[layer] then q.body[#q.body+1]={p,dustBands[layer][3]} end
   if p:GetAttribute("DustTire") then q.tire[#q.tire+1]=p end
  end
 end
 dustState[m]=q
 return q
end
local function recolorDust(q,style,amount)
 for _,s in ipairs(q.body) do
  s[1].Color=style.color;s[1].Transparency=1-s[2]*amount
 end
 local tireColor=decor.DustRubber[1]:Lerp(style.color,amount*.20)
 for _,p in ipairs(q.tire) do p.Color=tireColor end
end
function Garage.stepDust(m,surface,speed,dt,air)
 if not m then return end
 local q=dustFor(m)
 local style=finishDust[surface] or finishDust.asphalt
 dt=math.clamp(dt or 0,0,.10)
 local exposure=math.clamp((math.abs(speed or 0)-12)/65,0,1)
 if (air or 0)<.24 then
  q.amount=math.min(style.limit,q.amount+style.gain*exposure*dt)
 end
 q.tick=q.tick+dt
 -- Recolor at most four times a second, and only when a change is visible.
 if q.tick<.25 then return end
 q.tick=0
 if math.abs(q.amount-q.last)<.023 and q.surface==surface then return end
 q.last=q.amount;q.surface=surface
 recolorDust(q,style,q.amount)
end
function Garage.resetAnimation(m)
 DriveRig.reset(m)
 if m then
  local q=dustFor(m)
  q.amount=0;q.last=0;q.tick=0;q.surface=""
  recolorDust(q,finishDust.asphalt,0)
 end
end
return Garage
