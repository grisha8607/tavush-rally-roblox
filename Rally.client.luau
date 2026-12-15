-- Tavush Rally 84 · original, offline, single-player prototype.
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local route = {
 {0,0},{0,-85},{30,-142},{99,-183},{162,-177},
 {211,-216},{217,-273},{184,-326},{138,-367},{131,-438},
}
local gateIndices = {3,5,7,9,10}
local teal = Color3.fromRGB(28,154,149)
local amber = Color3.fromRGB(255,172,78)
local ivory = Color3.fromRGB(242,240,217)
local asphalt = Color3.fromRGB(52,59,61)
local rock = Color3.fromRGB(82,102,105)
local forest = Color3.fromRGB(31,83,74)
local dusk = Color3.fromRGB(145,186,198)
local scenery = Instance.new("Folder")
scenery.Name, scenery.Parent = "Tavush · Generated", workspace
local function part(parent,name,size,cf,color,material)
 local p=Instance.new("Part")
 p.Name,p.Size,p.CFrame,p.Color,p.Material=name,size,cf,color,material or Enum.Material.SmoothPlastic
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Parent=parent
 return p
end
local function point(i)
 return Vector3.new(route[i][1],0,route[i][2])
end
local function projection(p,a,b)
 local ab=b-a
 local t=math.clamp((p-a):Dot(ab)/ab:Dot(ab),0,1)
 return a+ab*t
end
local function roadDistance(p)
 local best=math.huge
 for i=1,#route-1 do
  best=math.min(best,(p-projection(p,point(i),point(i+1))).Magnitude)
 end
 return best
end
local function surface(adorn,face,text,col,bg)
 local gui=Instance.new("SurfaceGui")
 gui.Face,gui.CanvasSize,gui.SizingMode=face,Vector2.new(480,180),Enum.SurfaceGuiSizingMode.FixedSize
 gui.Parent=adorn
 local title=Instance.new("TextLabel")
 title.Size=UDim2.fromScale(1,1); title.Text=text; title.Font=Enum.Font.GothamBlack
 title.TextScaled=true; title.TextColor3=col; title.BackgroundColor3=bg
 title.BorderSizePixel=0; title.Parent=gui
end
part(scenery,"Forest ground",Vector3.new(1250,1,1120),CFrame.new(80,-1,-190),Color3.fromRGB(92,126,96))
for i=1,#route-1 do
 local a,b=point(i),point(i+1)
 local length=(b-a).Magnitude
 local road=CFrame.lookAt((a+b)*.5,b)
 part(scenery,"Road shoulder",Vector3.new(37,.22,length+22),road*CFrame.new(0,-.17,0),rock)
 part(scenery,"Road segment",Vector3.new(30,.15,length+20),road*CFrame.new(0,-.05,0),asphalt)
 for _,x in ipairs({-14,14}) do
  part(scenery,"Edge stripe",Vector3.new(.23,.05,length),road*CFrame.new(x,.055,0),ivory)
 end
 for k=8,length-8,11 do
  part(scenery,"Center dash",Vector3.new(.25,.05,4),road*CFrame.new(0,.055,length*.5-k),amber)
 end
end
local rng=Random.new(84)
for i=1,178 do
 local x,z=rng:NextNumber(-150,365),rng:NextNumber(-502,54)
 if roadDistance(Vector3.new(x,0,z))>24 then
  local h=rng:NextNumber(5,15)
  part(scenery,"Pine trunk",Vector3.new(.9,h*.65,.9),CFrame.new(x,h*.30,z),Color3.fromRGB(77,65,57))
  for j=0,2 do
   local r=h*(.38-j*.082)
   local p=part(scenery,"Pine crown",Vector3.new(r,r,r),CFrame.new(x,h*(.50+j*.19),z),forest:Lerp(teal,j*.12))
   p.Shape=Enum.PartType.Ball
  end
 end
end
for i=1,22 do
 local t=i/22*math.pi*2
 local p=part(scenery,"Mountain silhouette",Vector3.new(rng:NextNumber(145,240),rng:NextNumber(93,201),rng:NextNumber(130,223)),CFrame.new(70+math.cos(t)*448,7,-206+math.sin(t)*399),rock:Lerp(dusk,.36))
 p.Shape=Enum.PartType.Ball
end
local gates={}
for j,i in ipairs(gateIndices) do
 local center=point(i)
 local direction=(center-point(i-1)).Unit
 local f=CFrame.lookAt(center,center+direction)
 for _,x in ipairs({-14.4,14.4}) do
  part(scenery,"Checkpoint post",Vector3.new(1.1,10.5,1.1),f*CFrame.new(x,5.25,0),teal)
  part(scenery,"Checkpoint beacon",Vector3.new(1.7,.35,1.7),f*CFrame.new(x,10.75,0),amber,Enum.Material.Neon)
 end
 local top=part(scenery,"Checkpoint sign",Vector3.new(30,2.1,1),f*CFrame.new(0,9.7,0),teal)
 local msg=j==#gateIndices and "FINISH   /   84" or string.format("TAVUSH   /   %02d",j)
 surface(top,Enum.NormalId.Back,msg,ivory,teal)
 gates[j]={center=center,direction=direction,frame=f,bar=top}
end
Lighting.ClockTime=17; Lighting.Brightness=2; Lighting.Ambient=Color3.fromRGB(105,120,125)
Lighting.FogColor=dusk; Lighting.FogStart=190; Lighting.FogEnd=690
local car=Instance.new("Model")
car.Name,car.Parent="Tavush Rally 84",scenery
local panels={}
local function add(n,size,offset,col,mat,rot)
 local cf=CFrame.new(offset)* (rot or CFrame.new())
 local p=part(car,n,size,cf,col,mat)
 panels[#panels+1]={p,cf}
 return p
end
local glass=Color3.fromRGB(25,44,55)
local rubber=Color3.fromRGB(22,25,28)
add("Main body",Vector3.new(6.7,1.55,10.7),Vector3.new(0,1.57,0),teal)
add("Hood",Vector3.new(6.2,.35,3.8),Vector3.new(0,2.50,-3.04),teal)
add("Skid plate",Vector3.new(6.5,.4,10.5),Vector3.new(0,.79,0),rubber)
add("Cabin",Vector3.new(5.35,1.08,4.7),Vector3.new(0,2.83,.24),glass)
add("Roof",Vector3.new(5.53,.25,4.78),Vector3.new(0,3.49,.20),ivory)
add("Roof center stripe",Vector3.new(1.1,.035,4.57),Vector3.new(0,3.63,.19),amber)
add("Spoiler",Vector3.new(6.8,.26,1.10),Vector3.new(0,3.32,4.50),rubber)
for _,s in ipairs({-1,1}) do
 add("Spoiler mount",Vector3.new(.25,.85,.58),Vector3.new(2.4*s,2.85,4.57),rubber)
 add("Mud flap",Vector3.new(.35,1.25,1.11),Vector3.new(3.21*s,1.06,4.40),amber)
 add("Internal bumper",Vector3.new(.54,.66,9.95),Vector3.new(s*3.13,.99,0),rubber)
 local board=add("Race number plate",Vector3.new(.14,1.40,2.70),Vector3.new(s*3.39,1.63,.38),ivory)
 surface(board,s<0 and Enum.NormalId.Left or Enum.NormalId.Right,"84",rubber,ivory)
 add("Headlamp",Vector3.new(1.65,.42,.18),Vector3.new(s*2.15,1.74,-5.43),ivory,Enum.Material.Neon)
 add("Tail lamp",Vector3.new(1.52,.40,.16),Vector3.new(s*2.20,1.78,5.43),Color3.fromRGB(234,66,50),Enum.Material.Neon)
 for _,z in ipairs({-3.54,3.6}) do
  local w=add("Gravel tire",Vector3.new(1.22,2.52,2.52),Vector3.new(3.15*s,1.26,z),rubber)
  w.Shape=Enum.PartType.Cylinder
  local hub=add("Wheel hub",Vector3.new(.14,1.31,1.31),Vector3.new(3.81*s,1.26,z),ivory)
  hub.Shape=Enum.PartType.Cylinder
 end
end
local hud=Instance.new("ScreenGui")
hud.Name,hud.ResetOnSpawn,hud.IgnoreGuiInset="RallyHUD",false,true
hud.Parent=player:WaitForChild("PlayerGui")
local function label(y,size,color,stringInit)
 local l=Instance.new("TextLabel")
 l.AnchorPoint=Vector2.new(0,0); l.Position=UDim2.fromOffset(25,y); l.Size=UDim2.fromOffset(410,size+12)
 l.TextSize=size; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextColor3=color
 l.Font=Enum.Font.GothamBold; l.TextStrokeTransparency=.63; l.BackgroundTransparency=1
 l.Text=stringInit; l.Parent=hud; return l
end
label(27,30,ivory,"TAVUSH RALLY  /  84")
local status=label(73,24,amber,"")
local tip=label(111,16,ivory,"WASD / arrows • Space brake • R restart")
local function hideCharacter(c)
 local hum=c:WaitForChild("Humanoid",5)
 if hum then hum.WalkSpeed=0; hum.JumpPower=0; hum.JumpHeight=0 end
 local root=c:WaitForChild("HumanoidRootPart",5)
 if root then root.Anchored=true; root.CFrame=CFrame.new(500,-30,0) end
 for _,o in ipairs(c:GetDescendants()) do
  if o:IsA("BasePart") then o.LocalTransparencyModifier=1 end
 end
end
if player.Character then task.spawn(hideCharacter,player.Character) end
player.CharacterAdded:Connect(hideCharacter)
local function down(a,b) return not Input:GetFocusedTextBox() and (Input:IsKeyDown(a) or Input:IsKeyDown(b)) end
local function cross(old,new,g)
 local a=(old-g.center):Dot(g.direction)
 local b=(new-g.center):Dot(g.direction)
 if a>=0 or b<0 then return false end
 local at=old:Lerp(new,-a/(b-a))
 return math.abs(g.frame:PointToObjectSpace(at).X)<15.2
end
local position, heading, speed, nextGate, started, best, finish, camPos
local function reset()
 position=Vector3.new(0,0,9); heading=0; speed=0; nextGate=1; started=nil; finish=nil; camPos=nil
 for _,g in ipairs(gates) do g.bar.Color=teal end
end
reset()
Input.InputBegan:Connect(function(key,used)
 if not used and key.KeyCode==Enum.KeyCode.R then reset() end
end)
Run:BindToRenderStep("TavushRally84",Enum.RenderPriority.Camera.Value+1,function(delta)
 local dt=math.min(delta,.04)
 local up=down(Enum.KeyCode.W,Enum.KeyCode.Up)
 local dn=down(Enum.KeyCode.S,Enum.KeyCode.Down)
 local left=down(Enum.KeyCode.A,Enum.KeyCode.Left)
 local right=down(Enum.KeyCode.D,Enum.KeyCode.Right)
 local off=roadDistance(position)>15.8
 local accelerate=(up and 1 or 0)-(dn and 1 or 0)
 local turn=(right and 1 or 0)-(left and 1 or 0)
 local drag=(off and 3.2 or .63)+(Input:IsKeyDown(Enum.KeyCode.Space) and 7 or 0)
 if finish then accelerate=0; drag=6 end
 speed=math.clamp((speed+accelerate*51*dt)*math.exp(-drag*dt),-19,74)
 heading=heading-turn*1.83*math.clamp(speed/24,-.65,1)*dt
 local forward=Vector3.new(-math.sin(heading),0,-math.cos(heading))
 local old=position
 position=position+forward*speed*dt
 local clock=os.clock()
 if not started and old.Z>0 and position.Z<=0 and math.abs(position.X)<16 then started=clock end
 local g=gates[nextGate]
 if g and started and cross(old,position,g) then
  g.bar.Color=amber; nextGate=nextGate+1
  if nextGate>#gates then finish=clock-started; best=math.min(best or finish,finish) end
 end
 if roadDistance(position)>140 then reset(); return end
 local cf=CFrame.new(position)*CFrame.Angles(0,heading,0)
 for _,item in ipairs(panels) do item[1].CFrame=cf*item[2] end
 local cam=workspace.CurrentCamera
 if cam then
  cam.CameraType=Enum.CameraType.Scriptable
  local dest=position-forward*19+Vector3.new(0,9.3,0)
  camPos=(camPos or dest):Lerp(dest,1-math.exp(-dt*7))
  local target=position+forward*5+Vector3.new(0,2.3,0)
  cam.CFrame=CFrame.lookAt(camPos,target); cam.Focus=CFrame.new(target)
  cam.FieldOfView=64+math.abs(speed)*.13
 end
 if finish then
  status.Text=string.format("FINISH   %.2f s   /   BEST %.2f s",finish,best)
  tip.Text="R to run again"
 elseif started then
  status.Text=string.format("%05.2f s    /    GATE %d of %d",clock-started,nextGate,#gates)
  tip.Text=(off and "GRAVEL • " or "").."WASD / arrows • Space brake • R restart"
 else
  status.Text="READY   /   DRIVE FORWARD TO START"
  tip.Text="WASD / arrows • Space brake • R restart"
 end
end)
