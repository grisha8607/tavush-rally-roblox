local Players=game:GetService("Players")
local RS=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Lighting=game:GetService("Lighting")
local player=Players.LocalPlayer
local guiParent=player:WaitForChild("PlayerGui")
local Tracks=require(script:WaitForChild("Tracks"))
local Race=require(script:WaitForChild("Race"))
local Contact=require(script:WaitForChild("TrafficContact"))
local Cinematic=require(script:WaitForChild("CinematicWorld"))
local Mesh=require(script:WaitForChild("CinematicMesh"))
local Garage=require(script:WaitForChild("RaidGarage"))
local Live=require(script:WaitForChild("LiveTrack"))
local Dunes=require(script:WaitForChild("Dunes"))
local Guide=require(script:WaitForChild("DuneGuide"))
local Shot=require(script:WaitForChild("SignatureShot"))
local Studio=require(script:WaitForChild("StudioGarage"))
local View=require(script:WaitForChild("SmoothView"))
local Debed=require(script:WaitForChild("DebedContact"))
local Verge=require(script:WaitForChild("VergeFX"))
local DebedCamera=require(script:WaitForChild("DebedCamera"))
local ApexMotion=require(script:WaitForChild("ApexMotion"))
local PI=math.pi
local UP=Vector3.new(0,1,0)
local C=Color3.fromRGB
local theme={dark=C(12,19,25),panel=C(32,38,47),white=C(246,244,232),muted=C(173,179,184),accent=C(241,189,102)}
local function unit(v) return v.Magnitude>1e-5 and v.Unit or Vector3.new(0,0,-1) end
local function flat(v) return unit(Vector3.new(v.X,0,v.Z)) end
local function make(class,p,props)
 local o=Instance.new(class)
 for k,v in pairs(props) do o[k]=v end
 o.Parent=p
 return o
end
local function part(p,name,size,cf,color,material)
 return make("Part",p,{Name=name,Size=size,CFrame=cf,Color=color,Material=material or Enum.Material.SmoothPlastic,Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,TopSurface=Enum.SurfaceType.Smooth,BottomSurface=Enum.SurfaceType.Smooth})
end
local function roadStrip(parent,a,b,ox,width,y,height,color,mat,name,overlap)
 local dir=unit(b-a)
 local right=flat(dir):Cross(UP)
 local pa,pb=a+right*ox+UP*y,b+right*ox+UP*y
 return part(parent,name,Vector3.new(width,height,(pb-pa).Magnitude+(overlap or 0)),CFrame.lookAt((pa+pb)*0.5,(pa+pb)*0.5+dir),color,mat)
end
local function spline(a,b,c,d,t)
 return (b*2+(c-a)*t+(a*2-b*5+c*4-d)*t*t+(-a+b*3-c*3+d)*t*t*t)*0.5
end
local function buildPath(track)
 local pts, jumps, distances={}, {}, {0}
 local controls=track.points
 local n=#controls
 local function at(i) return controls[(i-1)%n+1] end
 for i=1,n do
  for j=0,6 do
   local p=spline(at(i-1),at(i),at(i+1),at(i+2),j/7)
   table.insert(pts,p)
  end
 end
 local len=0
 for i=1,#pts do len=len+(pts[i%#pts+1]-pts[i]).Magnitude;distances[i+1]=len end
 for _,i in ipairs(track.jumpIndices or {}) do table.insert(jumps,distances[(i-1)*7+1]) end
 return {points=pts,distances=distances,length=len,jumps=jumps}
end
local function sample(path,s)
 local m=s%path.length
 local a,b=1,#path.points
 while a<b do
  local h=math.floor((a+b+1)*0.5)
  if path.distances[h]<=m then a=h else b=h-1 end
 end
 local v,w=path.points[a],path.points[a%#path.points+1]
 local t=(m-path.distances[a])/math.max(0.01,path.distances[a+1]-path.distances[a])
 local tangent=unit(w-v)
 local nextTang=unit(path.points[(a+1)%#path.points+1]-w)
 local previous=unit(v-path.points[(a-2)%#path.points+1])
 local smooth=unit(unit(previous+tangent):Lerp(unit(tangent+nextTang),t))
 return v:Lerp(w,t),smooth
end
local palette={
 asphalt={C(64,74,89),C(94,103,112),C(74,91,78),C(252,252,239),Enum.Material.Asphalt},
 gravel={C(139,108,78),C(103,91,71),C(75,102,73),C(244,225,182),Enum.Material.Ground},
 sand={C(212,159,93),C(189,131,72),C(197,143,84),C(255,230,167),Enum.Material.Sand}
}
-- Three deliberately different grades. Keep ambient exposure high enough that
-- the road, reflectors and flags are readable before headlamps reach them.
local lightingStyles={
 {ClockTime=17.18,Brightness=2.90,Ambient=C(153,163,187),OutdoorAmbient=C(171,183,203),color=C(194,211,230),decay=C(127,147,177),density=.155,haze=.83,glare=.06,tint=C(245,250,255),sat=-.082,contrast=.018,bloom=.108,diffuse=.86,specular=.79,exposure=.32},
 {ClockTime=14.85,Brightness=3.0,Ambient=C(146,157,166),OutdoorAmbient=C(174,184,193),color=C(217,230,238),decay=C(123,143,156),density=.159,haze=.76,glare=.075,tint=C(243,250,255),sat=-.04,contrast=.016,bloom=.052,diffuse=.90,specular=.43,exposure=.27},
 {ClockTime=17.72,Brightness=2.8,Ambient=C(137,116,112),OutdoorAmbient=C(177,149,129),color=C(242,211,182),decay=C(154,116,112),density=.225,haze=1.65,glare=.22,tint=C(255,244,227),sat=.015,contrast=.073,bloom=.09,diffuse=.71,specular=.43},
}
local showroomLight={ClockTime=18.40,Brightness=2.16,Ambient=C(100,117,148),OutdoorAmbient=C(123,143,173),color=C(181,200,223),decay=C(111,129,157),density=.235,haze=1.48,glare=.08,tint=C(231,241,255),sat=-.13,contrast=.085,bloom=.145,diffuse=.70,specular=.88}
local atmosphere,grade,bloom,stageClouds
local function applyLight(i,showroomMode)
 local cfg=showroomMode and showroomLight or lightingStyles[i]
 Lighting.ExposureCompensation=cfg.exposure or 0
 for _,k in ipairs({"ClockTime","Brightness","Ambient","OutdoorAmbient"}) do Lighting[k]=cfg[k] end
 if not atmosphere then atmosphere=make("Atmosphere",Lighting,{Name="TavushHaze"}) end
 atmosphere.Color=cfg.color;atmosphere.Decay=cfg.decay;atmosphere.Density=cfg.density
 atmosphere.Glare=cfg.glare;atmosphere.Haze=cfg.haze
 if not grade then
  grade=make("ColorCorrectionEffect",Lighting,{Name="TavushColorGrade"})
  bloom=make("BloomEffect",Lighting,{Name="TavushHighlight",Size=27,Threshold=1.22})
 end
 grade.TintColor=cfg.tint;grade.Saturation=cfg.sat;grade.Contrast=cfg.contrast
 bloom.Intensity=cfg.bloom
 Lighting.EnvironmentDiffuseScale=cfg.diffuse;Lighting.EnvironmentSpecularScale=cfg.specular
 pcall(function() Lighting.LightingStyle=Enum.LightingStyle.Realistic;Lighting.PrioritizeLightingQuality=true end)
 pcall(function()
  -- Use sparse real sky clouds for depth without darkening the playable road.
  if showroomMode then
   if stageClouds then stageClouds.Parent=nil end
  else
   if not stageClouds then stageClouds=Instance.new("Clouds");stageClouds.Name="Apex Weather" end
   stageClouds.Cover=i==2 and .38 or (i==1 and .57 or .24)
   stageClouds.Density=i==2 and .23 or (i==1 and .28 or .16)
   stageClouds.Color=i==2 and C(220,225,230) or (i==1 and C(196,207,225) or C(255,230,191))
   stageClouds.Parent=workspace.Terrain
  end
 end)
end
local function guiText(p,name,value,size,color)
 return make("TextLabel",p,{Name=name,Text=value,Font=Enum.Font.GothamBold,TextSize=size,TextColor3=color or theme.white,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,BorderSizePixel=0})
end
local function position(o,x,y,w,h) o.Position=UDim2.fromOffset(x,y);o.Size=UDim2.fromOffset(w,h);return o end
local function corner(o,r) make("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
local function button(p,label,x,y,w,h)
 local o=make("TextButton",p,{Text=label,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=theme.white,BackgroundColor3=theme.panel,BorderSizePixel=0,AutoButtonColor=true,TextWrapped=true})
 corner(o,7)
 return position(o,x,y,w,h)
end
pcall(function()
 game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
end)
local gui=make("ScreenGui",guiParent,{Name="TavushApex",IgnoreGuiInset=true,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local card=make("Frame",gui,{Name="RallyMenu",Size=UDim2.fromOffset(418,425),Position=UDim2.new(1,-32,.5,0),AnchorPoint=Vector2.new(1,.5),BackgroundColor3=theme.dark,BackgroundTransparency=.055,BorderSizePixel=0})
corner(card,13)
make("UIStroke",card,{Color=theme.muted,Transparency=.73,Thickness=1})
local scale=make("UIScale",card,{Scale=1})
position(guiText(card,"Brand","TAVUSH RALLY  /  APEX",12,theme.accent),22,14,374,24)
local heroName=position(guiText(card,"Title","KARMIR XR",28),22,38,374,34)
heroName.Font=Enum.Font.GothamBlack
local heroDetail=position(guiText(card,"Class","",12,theme.muted),22,72,374,22)
position(guiText(card,"Cars","01  /  GARAGE",12,theme.accent),22,108,374,20)
position(guiText(card,"Circuits","02  /  STAGE",12,theme.accent),22,211,374,20)
position(guiText(card,"Mode","03  /  MODE  •  3 LAPS",12,theme.accent),22,280,374,20)
position(guiText(card,"Controls","WASD / arrows · Space drift · C camera · Q recover",11,theme.muted),22,396,374,18)
local trackButtons,carButtons,modeButtons={},{},{}
for i,id in ipairs({"WET HIGHWAY","DEBED PASS","SAFFRON DUNES"}) do trackButtons[i]=button(card,id,22+(i-1)*126,232,120,35) end
for i,name in ipairs(Garage.names) do carButtons[i]=button(card,name,22+((i-1)%3)*126,128+math.floor((i-1)/3)*38,120,32) end
modeButtons[1]=button(card,"TIME TRIAL",22,302,181,31)
modeButtons[2]=button(card,"RACE  /  5 RIVALS",212,302,182,31)
local startButton=button(card,"START  /  ENTER",22,349,240,39)
local demoButton=button(card,"DEMO  /  G",270,349,124,39)
startButton.BackgroundColor3=theme.accent;startButton.TextColor3=theme.dark
local hud=make("Frame",gui,{Name="Hud",Size=UDim2.fromOffset(262,81),Position=UDim2.fromOffset(20,19),BackgroundColor3=theme.dark,BackgroundTransparency=.19,BorderSizePixel=0,Visible=false})
corner(hud,10)
local stage=position(guiText(hud,"Stage","STAGE",11,theme.accent),13,4,236,20)
local lapText=position(guiText(hud,"Lap","LAP 1 / 3",14),13,27,236,18)
local timeText=position(guiText(hud,"Time","0:00.000",25),13,49,236,26)
local stats=make("Frame",gui,{Name="Telemetry",Size=UDim2.fromOffset(126,68),Position=UDim2.new(1,-20,1,-20),AnchorPoint=Vector2.new(1,1),BackgroundColor3=theme.dark,BackgroundTransparency=.19,BorderSizePixel=0,Visible=false})
corner(stats,10)
local speedText=position(guiText(stats,"Speed","0",25),12,4,104,34)
local statusText=position(guiText(stats,"Surface","KM/H",10,theme.accent),12,39,106,19)
local guideTint=C(101,235,210)
local waypoint=make("Frame",gui,{Name="NextRouteGate",Size=UDim2.fromOffset(112,91),Position=UDim2.new(.5,0,0,15),AnchorPoint=Vector2.new(.5,0),BackgroundColor3=theme.dark,BackgroundTransparency=.15,BorderSizePixel=0,Visible=false})
corner(waypoint,11)
make("UIStroke",waypoint,{Color=guideTint,Transparency=.52,Thickness=1})
local arrow=make("Frame",waypoint,{Name="SteeringArrow",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,0,37),Size=UDim2.fromOffset(54,54),BackgroundTransparency=1})
local arrowInk={}
local function arrowSegment(name,x,y,width,height,angle)
 local stroke=position(make("Frame",arrow,{Name=name,AnchorPoint=Vector2.new(.5,.5),Rotation=angle,BorderSizePixel=0,BackgroundColor3=guideTint}),x,y,width,height)
 corner(stroke,3);arrowInk[#arrowInk+1]=stroke
end
arrowSegment("Shaft",27,32,8,35,0)
arrowSegment("Left",19,19,8,25,43)
arrowSegment("Right",35,19,8,25,-43)
local waypointText=position(guiText(waypoint,"GuideLabel","NEXT FLAGS",12,theme.white),0,65,112,19)
waypointText.TextXAlignment=Enum.TextXAlignment.Center
local notice=guiText(gui,"Notice","",42,theme.accent)
notice.Size=UDim2.fromScale(.85,.18);notice.Position=UDim2.fromScale(.5,.28);notice.AnchorPoint=Vector2.new(.5,.5)
notice.TextXAlignment=Enum.TextXAlignment.Center;notice.TextStrokeTransparency=.48;notice.TextScaled=true
make("UITextSizeConstraint",notice,{MaxTextSize=49,MinTextSize=17})
local result=guiText(gui,"Result","",17)
result.Size=UDim2.fromScale(.95,.11);result.Position=UDim2.fromScale(.5,.41);result.AnchorPoint=Vector2.new(.5,.5)
result.TextXAlignment=Enum.TextXAlignment.Center;result.TextStrokeTransparency=.48;result.TextWrapped=true
local function timestamp(t)
 if not t then return "--" end
 local ms=math.floor(math.max(0,t)*1000+.5)
 return string.format("%d:%02d.%03d",math.floor(ms/60000),math.floor(ms/1000)%60,ms%1000)
end
local selection={track=3,car=4,mode=1}
local carNotes={"T1  /  LONG-TRAVEL PICKUP","BUGGY  /  OPEN WHEEL","X  /  LOW-PROFILE PROTOTYPE","XR  /  DESERT PICKUP","RS  /  CLASSIC RALLY","GT  /  WIDEBODY SPRINT"}
local studio
local function showroom()
 if not studio then studio=Studio.create(workspace,Garage);Studio.select(studio,selection.car) end
 applyLight(1,true)
 Lighting.ClockTime=15.9;Lighting.Brightness=2.2
 Lighting.Ambient=C(141,146,153);Lighting.OutdoorAmbient=C(153,161,171)
 Lighting.ExposureCompensation=.10;Lighting.EnvironmentSpecularScale=.73;Lighting.EnvironmentDiffuseScale=.83
 atmosphere.Density=.05;atmosphere.Haze=.2;atmosphere.Glare=0
 grade.TintColor=C(250,249,245);grade.Contrast=.020;grade.Saturation=-.025
 bloom.Intensity=.045
end
local world,roadPath,track,car,rivals
local scatterFlags,dust,groundHeight,brakeLamps,windTime=nil,nil,nil,nil,0
local flagStations,guideAngle={},nil
local closeBlades
local bodyLook,followView
local mountainDrive
local mode="menu"
local state
local camera=workspace.CurrentCamera
local records={}
local surfaceSetup={asphalt={v=126,grip=.99,brake=70},gravel={v=105,grip=.84,brake=57},sand={v=96,grip=.70,brake=47}}
local function blend(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
local function surfacePoint(s,lateral)
 local p,t=sample(roadPath,s)
 local face=flat(t)
 local right=face:Cross(UP)
 local q=p+right*lateral
 local y=p.Y
 if mountainDrive then
  y=mountainDrive.height(q.X,q.Z,p.Y)
 elseif track.surface=="sand" then
  y=groundHeight and groundHeight(q.X,q.Z) or track.groundY
 else
  local blendTrack=blend((math.abs(lateral)-track.width*.5+.35)/(track.surface=="asphalt" and 7 or 13))
  local yGround=groundHeight and groundHeight(q.X,q.Z) or track.groundY
  y=y+(yGround-y)*blendTrack
 end
 return Vector3.new(q.X,y,q.Z),face
end
local function roadPose(s,lateral,yaw)
 local p,fwd=surfacePoint(s,lateral)
 local before=surfacePoint(s-3.1,lateral)
 local after=surfacePoint(s+3.1,lateral)
 local left=surfacePoint(s,lateral-2.9)
 local right=surfacePoint(s,lateral+2.9)
 local slope=math.clamp((after.Y-before.Y)/6.2,-.68,.68)
 local tilted=unit(fwd+UP*slope)
 local bank=math.atan(math.clamp((right.Y-left.Y)/5.8,-.52,.52))
 local point=p+UP*.07
 return CFrame.lookAt(point,point+tilted)*CFrame.Angles(0,0,bank)*CFrame.Angles(0,yaw or 0,0)
end
local function place(model,s,lateral,height,yaw,roll,pitch,skipMove)
 local road=roadPose(s,lateral,yaw)
 local cf=(road+UP*(height or 0))*CFrame.Angles(pitch or 0,0,roll or 0)
 if not skipMove then model:PivotTo(cf) end
 return cf,road
end
-- Sample the actual patch under each wheel after steering has rotated the axle.
local function localSurface(s,point)
 if mountainDrive then return mountainDrive.height(point.X,point.Z,point.Y) end
 if track.surface=="sand" and groundHeight then return groundHeight(point.X,point.Z) end
 local c,f=sample(roadPath,s)
 local along=math.clamp((point-c):Dot(flat(f)),-14,14)
 local station=s+along
 local mid,t=sample(roadPath,station)
 local x=(point-mid):Dot(flat(t):Cross(UP))
 return surfacePoint(station,x).Y
end
local function playCar(st,dt)
 local at,d=surfacePoint(st.s,st.lane)
 local targetYaw=math.atan2(-d.X,-d.Z)-st.heading
 if not bodyLook then bodyLook={yaw=targetYaw,vy=0} end
 local pose=bodyLook
 pose.yaw=View.yawStep(pose.yaw,targetYaw,dt)
 local frame=CFrame.new(at.X,0,at.Z)*CFrame.Angles(0,pose.yaw,0)
 local spec=Garage.specs[selection.car]
 local x,z=spec.side*Garage.scale,spec.ax*Garage.scale
 local function probe(a,b)
  return localSurface(st.s,frame:PointToWorldSpace(Vector3.new(a,0,b)))
 end
 local y,p,r=View.support(probe(-x,-z),probe(x,-z),probe(-x,z),probe(x,z),x,z)
 if mountainDrive then y=math.max(y,at.Y-.08) end
 local neutral=(frame+UP*(y+.027))*CFrame.Angles(p,0,r)
 if not pose.y then pose.y=y;pose.p=p;pose.r=r end
 pose.y,pose.vy=View.spring(pose.y,pose.vy,y,32,dt)
 if mountainDrive and pose.y<at.Y-.19 then
  -- Keep the belly out of sharp rises while leaving small suspension travel.
  pose.y=at.Y-.19
  pose.vy=math.max(0,pose.vy)
 end
 local a=1-math.exp(-22*dt)
 pose.p=pose.p+(p-pose.p)*a;pose.r=pose.r+(r-pose.r)*a
 pose.motion=ApexMotion.step(pose.motion,st,dt)
 local m=pose.motion
 local body=(frame+UP*(pose.y+.027+st.height+m.heave))*
  CFrame.Angles(pose.p+m.visualPitch,0,pose.r+m.visualRoll)
 return body,neutral,m
end
local loading=false
local stagedKey
local function stageKey() return selection.track..":"..selection.car..":"..selection.mode end

local terrainMemo={}
local clearStageTerrain=nil
local function buildStage()
 loading=true
 if studio then studio.room:Destroy();studio=nil end
 startButton.Text="LOADING 3D ASSETS…"
 car=nil;bodyLook=nil;followView=nil
 if world then world:Destroy() end
 if clearStageTerrain then pcall(clearStageTerrain);clearStageTerrain=nil end
 groundHeight=nil;mountainDrive=nil
 track=Tracks[selection.track]
 roadPath=buildPath(track)
 world=make("Folder",workspace,{Name="TavushRallyStage"})
 applyLight(selection.track)
 local road=make("Folder",world,{Name="Circuit"})
 local colors=palette[track.surface]
 local sand=track.surface=="sand"
 part(world,"Terrain Base",Vector3.new(3000,6,3000),CFrame.new(0,(track.groundY or 0)-3,0),colors[3],track.surface=="sand" and Enum.Material.Sand or Enum.Material.Grass)
 local spec=Garage.specs[selection.car]
 local hero=Garage.build(selection.car,world,true)
 local pts=roadPath.points
 local first=terrainMemo[selection.track]
 local terrain
 if first then
  terrain=first.height
  first.model:Clone().Parent=world
 elseif first==nil and Mesh.available() then
  local land=Instance.new("Folder");land.Name="Terrain"
  terrain=Cinematic.landscape(track,land,pts)
  if terrain then
   terrainMemo[selection.track]={height=terrain,model=land}
   land:Clone().Parent=world
  else land:Destroy();terrainMemo[selection.track]=false end
 end
 if not terrain then
  local generate=sand and Dunes.voxels or Cinematic.voxels
  local clear=sand and Dunes.clearVoxels or Cinematic.clearVoxels
  local ok,fn=pcall(generate,track,pts)
  if ok then terrain=fn;clearStageTerrain=clear
  else pcall(clear);warn("Tavush Rally could not create stage terrain:",fn) end
 end
 groundHeight=terrain
 local continuous=not sand and Cinematic.pavement(pts,track.width,road,colors[1],colors[5])
 if track.surface=="gravel" and terrain then mountainDrive=Debed.new(pts,track.width,terrain) end
 local painted=continuous and Live.markings(track,roadPath,sample,road) or false
 if continuous and track.surface=="asphalt" then continuous.Reflectance=.115 end
 if not sand then
 for i,a in ipairs(pts) do
  local b=pts[i%#pts+1]
  local distance=(b-a).Magnitude
  local c=colors[1]:Lerp(colors[2],.04+.045*(.5+.5*math.sin(i*1.72)))
  local floor=track.groundY or 0
  local h=(a.Y+b.Y)/2-floor
  if h>2 and not terrain and track.surface~="asphalt" then
   local groundMat=track.surface=="sand" and Enum.Material.Sand or Enum.Material.Rock
   local sideTint=colors[2]:Lerp(colors[3],.49+.10*math.sin(i*.18))
   -- Wide tiers anchor the road to the landscape; top tier stays below the asphalt.
   roadStrip(road,a,b,0,track.width+math.min(19,h*.30),-h*.21-.45,h*.44,sideTint,groundMat,"Upper embankment",3.3)
   roadStrip(road,a,b,0,track.width+math.min(36,h*.67),-h*.51-.45,h*.31,sideTint:Lerp(colors[3],.16),groundMat,"Mid embankment",4.4)
   roadStrip(road,a,b,0,track.width+math.min(59,h*1.15),-h*.825-.45,h*.37,sideTint:Lerp(colors[3],.39),groundMat,"Slope base",5.5)
  end
  local pavement=not continuous and roadStrip(road,a,b,0,track.width,-.23,.46,c,colors[5],"Running surface",2.0) or nil
  if track.surface=="asphalt" then
   if pavement then pavement.Reflectance=.095 end
   if i%9==0 then
    local q=(a+b)*.5
    local dir=flat(b-a)
    local side=dir:Cross(UP)*(i%18==0 and 1 or -1)
    local pole=q+side*(track.width*.5+3)
    local fixture=pole-side*4.0+UP*14.2
    local lamp=part(road,"Warm highway lamp",Vector3.new(1.05,.20,1.42),CFrame.lookAt(fixture,fixture+dir),C(255,230,177),Enum.Material.Neon)
    make("SpotLight",lamp,{Face=Enum.NormalId.Bottom,Color=C(255,212,145),Brightness=3.10,Range=42,Angle=104,Shadows=false})
    part(road,"Highway lamp pole",Vector3.new(.28,14.4,.28),CFrame.new(pole+UP*7.2),C(101,110,127),Enum.Material.Metal)
    local arm=pole-side*2.0+UP*14.2
    part(road,"Highway lamp arm",Vector3.new(4.05,.17,.19),CFrame.lookAt(arm,arm+dir),C(113,121,135),Enum.Material.Metal)
   end
  end
  for _,side in ipairs({-1,1}) do
   roadStrip(road,a,b,side*(track.width*.5+.7),1.85,-.22,.55,colors[2],colors[5],"Shoulder",2.5)
   if track.surface=="asphalt" and not painted then
    roadStrip(road,a,b,side*(track.width*.5-.71),.53,.034,.033,colors[4],Enum.Material.SmoothPlastic,"Edge stripe",1.3)
   elseif i%4==0 and track.surface=="gravel" then
    local mid=a+flat(b-a):Cross(UP)*side*(track.width*.5+1.6)
    part(road,"Reflector",Vector3.new(.23,1.3,.23),CFrame.new(mid+UP*.65),side==1 and C(230,239,210) or C(199,55,43))
   end
  end
  if track.surface=="asphalt" and i%3==0 then
   local l=(math.sin(i*.283)*.25+.32)*track.width
   for _,offset in ipairs({l-2,l+2,-l-2,-l+2}) do
    roadStrip(road,a:Lerp(b,.1),a:Lerp(b,.84),offset,.24,.017,.023,C(44,48,50),Enum.Material.Asphalt,"Rubber on asphalt")
   end
  end
  if not painted and i%2==0 and track.surface=="asphalt" and distance>2 then
   roadStrip(road,a:Lerp(b,.25),a:Lerp(b,.70),0,.34,.036,.027,C(244,203,105),Enum.Material.SmoothPlastic,"Center stripe")
  end
 end
 for n=0,5 do
  local dist=roadPath.length*n/6
  local point,dir=sample(roadPath,dist)
  local base=CFrame.lookAt(point,point+flat(dir))
  local tint=n==0 and theme.accent or C(244,145,63)
  for _,side in ipairs({-1,1}) do
   part(road,"Marker column",Vector3.new(.55,n==0 and 8 or 4,.55),base*CFrame.new(side*(track.width*.5-.9),n==0 and 4 or 2,0),tint)
  end
  if n==0 then
   local board=part(road,"Start gantry",Vector3.new(track.width,1.6,.6),base*CFrame.new(0,7.8,0),theme.dark)
   local bill=make("SurfaceGui",board,{Face=Enum.NormalId.Back,SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud,PixelsPerStud=45})
   local tx=guiText(bill,"Mark","TAVUSH  /  START • FINISH",30,theme.accent);tx.Size=UDim2.fromScale(1,1);tx.TextScaled=true;tx.TextXAlignment=Enum.TextXAlignment.Center
   for a=-4,3 do for b=0,1 do
    part(road,"Grid stripe",Vector3.new(track.width/8,.04,.62),base*CFrame.new((a+.5)*track.width/8,.034,(b-.5)*.62),((a+b)%2==0) and theme.dark or theme.white)
   end end
  end
 end
 end
 if not sand and Tracks.buildScenery then Tracks.buildScenery(track,world,pts,terrain) end
 scatterFlags,flagStations=Live.dress(track,roadPath,sample,terrain,world,surfacePoint)
 closeBlades=Verge.build(track,roadPath,sample,groundHeight,world)
 car=hero
 dust=Shot.effects(car,spec.side*Garage.scale,spec.ax*Garage.scale,spec.r*Garage.scale)
 brakeLamps={}
 for _,x in ipairs({-.654*Garage.scale,.654*Garage.scale}) do
  local brakeStrip=part(car,"Brake LED overlay",Vector3.new(.45,.029,.035),CFrame.new(x,1.137*Garage.scale,(spec.length+.037)*Garage.scale),C(255,66,50),Enum.Material.Neon)
  brakeStrip.Transparency=.65;brakeStrip.CastShadow=false
  brakeLamps[#brakeLamps+1]=brakeStrip
  local lens=part(car,"Projector headlight",Vector3.new(.15,.16,.12),CFrame.new(x,1.106*Garage.scale,-spec.length*Garage.scale-.14),C(220,242,255),Enum.Material.Neon)
  lens.Transparency=1
  make("SpotLight",lens,{Face=Enum.NormalId.Front,Angle=selection.track==3 and 67 or 75,Range=selection.track==1 and 84 or (selection.track==2 and 64 or 52),Brightness=selection.track==1 and 5.2 or (selection.track==2 and 2.45 or 1.25),Color=selection.track==3 and C(196,225,255) or C(226,240,255),Shadows=false})
 end
 rivals={}
 if selection.mode==2 then
  for i=1,5 do
   local id=(selection.car+i-1)%#Garage.names+1
   local model=Garage.build(id,world,i<=2,i>2)
   local aiDust
   if i<=2 and track.surface~="asphalt" then
    local as=Garage.specs[id];aiDust=Live.makeDust(track,model,as.side*Garage.scale,as.ax*Garage.scale,as.r*Garage.scale)
   end
   local sGrid,laneGrid=Contact.grid(i,track.width)
   table.insert(rivals,{car=model,id=id,dust=aiDust,s=sGrid,lane=laneGrid})
  end
 end
 stagedKey=stageKey()
 loading=false
 startButton.Text="START  /  ENTER"
end
local function startRace()
 if loading then return end
 if stagedKey~=stageKey() or studio or not car then buildStage() end
 if not car then return end
 card.Visible=false;hud.Visible=true;stats.Visible=true
 if dust then dust.airborne=false end
 local cfg=surfaceSetup[track.surface]
 state=Race.new(roadPath.length,track.width,#rivals,roadPath.jumps)
 state.vMax=track.speed or cfg.v
 state.grip=track.grip or cfg.grip
 state.brake=cfg.brake
 state.profile=Garage.specs[selection.car].profile
 local spec=Garage.specs[selection.car]
 state.vehicleHalfLength=(spec.length+.14)*Garage.scale
 state.vehicleHalfWidth=(spec.side+.24)*Garage.scale
 Garage.resetAnimation(car)
 bodyLook=nil;followView=nil
 for i,r in ipairs(rivals) do
  local q=state.rivals[i]
  local d=Garage.specs[r.id]
  q.halfLength=(d.length+.14)*Garage.scale
  q.halfWidth=(d.side+.24)*Garage.scale
  Garage.resetAnimation(r.car)
 end
 guideAngle=nil
 notice.Text="3";result.Text=""
 mode="race"
end
local function refreshButtons()
 local spec=Garage.specs[selection.car]
 heroName.Text=string.upper(Garage.names[selection.car])
 heroDetail.Text=string.format("#%03d     /     %s",spec.number,carNotes[selection.car])
 for _,group in ipairs({{trackButtons,selection.track},{carButtons,selection.car},{modeButtons,selection.mode}}) do
  for i,b in ipairs(group[1]) do
   b.BackgroundColor3=i==group[2] and theme.accent or theme.panel
   b.TextColor3=i==group[2] and theme.dark or theme.white
  end
 end
end
local function select(k,i)
 if loading or mode~="menu" or selection[k]==i then return end
 selection[k]=i
 if studio and k=="car" then
  loading=true
  startButton.Text="LOADING CAR…"
  Studio.select(studio,i)
  startButton.Text="START  /  ENTER"
  loading=false
 end
 refreshButtons()
end
for i,b in ipairs(trackButtons) do b.Activated:Connect(function() select("track",i) end) end
for i,b in ipairs(carButtons) do b.Activated:Connect(function() select("car",i) end) end
for i,b in ipairs(modeButtons) do b.Activated:Connect(function() select("mode",i) end) end
startButton.Activated:Connect(startRace)
local demo=0
local demoTrack, demoCar, demoFormat = 3, 4, 1
local function menu()
 demo=0
 if track then
  Shot.step(dust,track.surface,0,0,0)
  for _,r in ipairs(rivals or {}) do Live.updateDust(r.dust,track,0,0,0) end
 end
 if world then world:Destroy();world=nil end
 if clearStageTerrain then pcall(clearStageTerrain);clearStageTerrain=nil end
 car=nil;stagedKey=nil
 mode="menu";card.Visible=true;hud.Visible=false;stats.Visible=false;waypoint.Visible=false;notice.Text="";result.Text=""
 showroom();refreshButtons()
end
local shownFinish=false
local cockpit=false
local chase
local function runDemo(n)
 demo=n
 if n>3 then menu();return end
 mode="menu";selection.track=(demoTrack+n-2)%#Tracks+1;selection.car=demoCar;selection.mode=n==1 and demoFormat or (selection.track==1 and 1 or 2)
 buildStage();refreshButtons()
 cockpit=false;chase=nil;shownFinish=false
 startRace()
end
local function startDemo()
 if loading or mode~="menu" then return end
 demoTrack,demoCar,demoFormat=selection.track,selection.car,selection.mode
 runDemo(1)
end
demoButton.Activated:Connect(startDemo)
Input.InputBegan:Connect(function(input,used)
 if used or loading or Input:GetFocusedTextBox() then return end
 if input.KeyCode==Enum.KeyCode.G and mode=="menu" then
  startDemo()
 elseif input.KeyCode==Enum.KeyCode.C and mode~="menu" then
  cockpit=not cockpit;chase=nil
 elseif input.KeyCode==Enum.KeyCode.M then
  menu()
 elseif input.KeyCode==Enum.KeyCode.R and mode~="menu" then
  shownFinish=false;chase=nil;startRace()
 elseif input.KeyCode==Enum.KeyCode.Return and (mode=="menu" or shownFinish) then
  shownFinish=false;chase=nil;startRace()
 end
end)
local function held(a,b) return Input:IsKeyDown(a) or Input:IsKeyDown(b) end
local function parkCharacter(character)
 local root=character:WaitForChild("HumanoidRootPart",8)
 if root then
  root.Anchored=true
  root.CFrame=CFrame.new(0,-100,0)
 end
end
if player.Character then task.spawn(parkCharacter,player.Character) end
player.CharacterAdded:Connect(parkCharacter)
showroom();refreshButtons()
local prevCar
RS:BindToRenderStep("TavushApex",Enum.RenderPriority.Camera.Value+1,function(rawDt)
 if loading then return end
 local dt=math.min(.05,rawDt)
 camera=workspace.CurrentCamera
 if not camera then return end
 camera.CameraType=Enum.CameraType.Scriptable
 local viewport=camera.ViewportSize
 if mode=="menu" then
  local portrait=viewport.X<740
  card.AnchorPoint=portrait and Vector2.new(.5,1) or Vector2.new(1,.5)
  card.Position=portrait and UDim2.new(.5,0,1,-12) or UDim2.new(1,-24,.5,0)
  local pane=portrait and viewport.X-24 or math.min(405,math.max(330,viewport.X*.36))
  scale.Scale=math.clamp(math.min(pane/418,(viewport.Y-20)/(portrait and 702 or 470)),.38,1.0)
  if studio then Studio.camera(studio,dt,viewport,camera) end
  prevCar=car;chase=nil;followView=nil
  return
 end
 if not world or not car or not state then return end
 windTime=windTime+dt
 if windTime>=.05 then
  windTime=0;Live.wind(scatterFlags,time(),camera.CFrame.Position)
  Verge.wind(closeBlades,time(),camera.CFrame.Position)
 end
 local pose
 local st=state
 local _,fwd=sample(roadPath,st.s)
 local _,nextFwd=sample(roadPath,st.s+15)
 local signed=-math.atan2(flat(fwd):Cross(flat(nextFwd)).Y,flat(fwd):Dot(flat(nextFwd)))/15
 local function turnBy(from,to)
  local _,a=sample(roadPath,from);local _,b=sample(roadPath,to)
  a,b=flat(a),flat(b)
  return -math.atan2(a:Cross(b).Y,a:Dot(b))
 end
 local steer=(held(Enum.KeyCode.D,Enum.KeyCode.Right) and 1 or 0)-(held(Enum.KeyCode.A,Enum.KeyCode.Left) and 1 or 0)
 local throttle=held(Enum.KeyCode.W,Enum.KeyCode.Up)
 local brake=held(Enum.KeyCode.S,Enum.KeyCode.Down)
 local drift=Input:IsKeyDown(Enum.KeyCode.Space)
 local recover=Input:IsKeyDown(Enum.KeyCode.Q)
 if demo>0 then
  local target=math.clamp(91-math.abs(signed)*1650,56,89)
  local aim=math.sin(st.s*.013)*track.width*.07
  steer=math.clamp(signed*40+(aim-st.lane)*.067-(st.heading or 0)*.5,-.87,.87)
  throttle=st.speed<target
  brake=st.speed>target+10
  drift=track.surface=="sand" and math.abs(signed)>.009 and st.speed>57 and math.abs(st.lane)<track.width*.16
  recover=math.abs(st.lane)>track.width*1.35 and st.speed<28
 end
 local ahead=surfacePoint(st.s+4.0,st.lane)
 local behind=surfacePoint(st.s-4.0,st.lane)
 local left=surfacePoint(st.s,st.lane-3)
 local right=surfacePoint(st.s,st.lane+3)
 local y0=surfacePoint(st.s,st.lane)
 local rough=math.clamp(math.abs(ahead.Y-2*y0.Y+behind.Y)/3.3,0,.83)
 local slope=(ahead.Y-behind.Y)/8
 local xSlope=(right.Y-left.Y)/6
 local rock=0
 if mountainDrive then
  local onDeck=mountainDrive.deck(y0.X,y0.Z)
  rock=Debed.rockLoad(onDeck~=nil,slope,xSlope,st.travel or 0)
 end
 local sand=track.surface=="sand"
 local rise=(y0.Y-behind.Y)/4
 local descent=(ahead.Y-y0.Y)/4
 local launch=0
 if sand and rise>.075 and rise-descent>.11 and descent<.015 then
  launch=math.clamp(6+(rise-descent)*45,0,17)
 end
 Race.step(st,dt,{throttle=throttle,brake=brake,handbrake=drift,recover=recover,steer=steer,curve=signed,
  slope=slope,crossSlope=xSlope,roughness=rough,terrainGrip=sand and .98 or nil,openSurface=sand,obstacle=rock,
  allowJump=not sand,naturalLaunch=launch,turnBy=turnBy})
 if demo>0 and st.lap>1 then
  local nextDemo=demo+1
  loading=true
  task.defer(function() runDemo(nextDemo);loading=false end)
  return
 end
 for i,r in ipairs(rivals) do
  local q=st.rivals[i]
  if q then
   local rPos,contact=place(r.car,q.s,q.lane,q.height or 0,-q.heading,0,0,true)
   Garage.animate(r.car,rPos,r.id,q.heading*.54,q.speed,dt,math.min(1,q.height or 0),0,
    {ground=contact,track=track.surface,distance=q.s,heading=q.heading})
   Live.updateDust(r.dust,track,q.speed,math.abs(q.heading)*.56,q.height or 0)
   Garage.stepDust(r.car,track.surface,q.speed,dt,q.height or 0)
  end
 end
 local neutral,motion
 pose,neutral,motion=playCar(st,dt)
 local function contactDelta(localX,localZ)
  local ground=neutral:PointToWorldSpace(Vector3.new(localX,0,localZ))
  return math.clamp(localSurface(st.s,ground)+.027-ground.Y,-.84,.84)
 end
 Garage.animate(car,pose,selection.car,st.frontSteer,st.speed,dt,math.min(1,st.height),st.suspension,
  {ground=neutral,track=track.surface,distance=st.s,heading=st.heading,travel=st.travel,yawRate=st.yawRate,
   brake=st.brakeIn,handbrake=st.handIn,terrainOffset=contactDelta,
   airTravel=motion.airTravel,airPitch=motion.airPitch})
 for _,led in ipairs(brakeLamps) do led.Transparency=.72-.71*math.max(st.brakeIn or 0,st.handIn or 0) end
 Shot.step(dust,track.surface,st.speed,st.slip or 0,st.height)
 Garage.stepDust(car,track.surface,st.speed,dt,st.height)
 local p,dir=surfacePoint(st.s,st.lane)
 local dirCar=flat(pose.LookVector)
 local cameraPos,target,fov=Shot.frame(surfacePoint,pose,st,dir,dirCar)
 cameraPos,target,fov=ApexMotion.camera(motion,cameraPos,target,fov,dirCar,UP)
 local zero=Vector3.zero
 if not followView or prevCar~=car then
  followView={position=cameraPos,target=target,velocity=zero,targetV=zero,fov=fov}
 end
 local view=followView
 view.position,view.velocity=View.spring(view.position,view.velocity,cameraPos,13,dt)
 view.target,view.targetV=View.spring(view.target,view.targetV,target,15,dt)
 prevCar=car
 if cockpit then
  local hood=pose.Position+pose.UpVector*2.59+pose.LookVector*2.89
  camera.CFrame=CFrame.lookAt(hood,hood+unit(dir*.30+dirCar*.70)*30+UP*.75)
 else
  local eye=view.position
  if track.surface=="gravel" then
   eye,view.debed=DebedCamera.clear(view.debed,eye,pose.Position,groundHeight,dt)
  end
  local chaseFrame=CFrame.lookAt(eye,view.target)
  local pressWeight=blend((st.countdown-.18)/.78)
  if pressWeight>0 then
   -- Show the actual car during pre-existing countdown; no forced cut after GO.
   local sweep=math.clamp(1-st.countdown/3,0,1)
   local side=dirCar:Cross(UP)
   local eye=pose.Position+dirCar*(4.3-sweep*3.1)+side*(10.3+sweep*1.6)+UP*(3.25+sweep*.95)
   if groundHeight then
    eye=Vector3.new(eye.X,math.max(eye.Y,groundHeight(eye.X,eye.Z)+1.4),eye.Z)
   end
   if track.surface=="gravel" then eye=DebedCamera.clear(nil,eye,pose.Position,groundHeight,dt) end
   local hero=CFrame.lookAt(eye,pose.Position+UP*1.38)
   chaseFrame=chaseFrame:Lerp(hero,pressWeight*.93)
  end
  camera.CFrame=chaseFrame
 end
 view.fov=view.fov+(fov-view.fov)*(1-math.exp(-5*dt))
 camera.FieldOfView=cockpit and 66 or view.fov
 camera.Focus=CFrame.new(view.target)
 waypoint.Visible=track.surface=="sand" and not st.finished and flagStations~=nil and #flagStations>0
 if waypoint.Visible then
  local station=Guide.station(flagStations,roadPath.length,st.s,st.lane,track.width)
  if station then
   local goal=surfacePoint(station,0)
   local delta=goal-pose.Position
   local wanted=Guide.angle(dirCar.X,dirCar.Z,delta.X,delta.Z)
   guideAngle=Guide.smooth(guideAngle,wanted,dt)
   arrow.Rotation=math.deg(guideAngle)
   local color=math.abs(wanted)>math.rad(75) and C(255,199,111) or guideTint
   for _,mark in ipairs(arrowInk) do mark.BackgroundColor3=color end
  end
 end
 stage.Text= demo>0 and ("DEMO  "..demo.." / 3  •  "..string.upper(track.name)) or (string.upper(track.name).."   /   "..(selection.mode==2 and "RACE" or "TIME TRIAL"))
 lapText.Text=("LAP %d / 3  •  %s"):format(math.min(st.lap,3),selection.mode==2 and ("P"..Race.position(st).." / 6") or ("GATE "..math.min(6,st.gate).." / 6"))
 timeText.Text=timestamp(st.elapsed)
 speedText.Text=tostring(math.floor(st.speed*1.90+.5))
 statusText.Text=st.recovering and "RETURNING" or st.height>1.3 and "AIRBORNE" or (st.slip and st.slip>.16 and st.speed>25 and "DRIFT" or ((st.contactAmount or 0)>.27 and "CONTACT" or "KM/H  •  "..string.upper(track.surface)))
 if st.countdown>0 then
  shownFinish=false
  notice.Text=tostring(math.ceil(st.countdown))
 elseif st.elapsed<1.15 then notice.Text="GO" elseif not st.finished then notice.Text="" end
 if st.finished and not shownFinish then
  shownFinish=true
  if st.bestLap and (not records[selection.track] or st.bestLap<records[selection.track]) then records[selection.track]=st.bestLap end
  notice.Text=selection.mode==2 and ("FINISH  /  P"..Race.position(st).." OF 6") or "TIME TRIAL COMPLETE"
  result.Text=timestamp(st.elapsed).."   •   BEST LAP "..timestamp(st.bestLap).."\nR / Enter: restart    M: menu"
 end
end)

