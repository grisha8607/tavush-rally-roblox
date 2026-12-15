local Mesh=require(script.Parent:WaitForChild("CinematicMesh"))
local Dunes=require(script.Parent:WaitForChild("Dunes"))
local World={}
local V,C=Vector3.new,Color3.fromRGB
local yAxis=Vector3.yAxis
local function zip(f,a,b,c) f[#f+1]=a;f[#f+1]=b;f[#f+1]=c end
local function flat(x)
 local q=V(x.X,0,x.Z)
 return q.Magnitude>.01 and q.Unit or V(0,0,-1)
end
function World.pavement(points,width,p,color,mat)
 -- Flat driving height retained. Lateral vertex bands imitate road crown wear,
 -- narrower patched shoulders and the darker, unpolished strip between wheel lines.
 local v,n,f,tint={},{},{},{}
 local blacktop=mat==Enum.Material.Asphalt
 local across={-.5,-.455,-.33,-.19,-.065,.065,.19,.33,.455,.5}
 local bands=blacktop and {-.04,.075,.028,-.072,-.018,.012,-.056,.038,.085,-.055}
  or {.14,.065,-.14,-.07,.08,.105,-.145,-.058,.09,.19}
 local cols=#across
 local white,black=C(255,255,255),C(0,0,0)
 local theme=blacktop and C(91,100,107) or C(166,143,110)
 local inks={}
 for i,a in ipairs(points) do
  local prev=points[(i-2)%#points+1]
  local nextPt=points[i%#points+1]
  local tangent=flat(nextPt-prev)
  local r=tangent:Cross(yAxis)
  for j,offset in ipairs(across) do
   local q=a+r*offset*width
   v[#v+1]=q
   n[#n+1]=r:Cross((nextPt-prev).Unit).Unit
   local grime=.15*math.noise(q.X/34,q.Z/28,2.1)+.09*math.noise(q.X/8,q.Z/13,6.9)
   local t=math.clamp(bands[j]+grime,-.29,.29)
   local index=math.floor(t*40+.5)
   if not inks[index] then
    local strength=index/40
    inks[index]={index+24,theme:Lerp(strength>=0 and white or black,math.abs(strength))}
   end
   tint[#tint+1]=inks[index]
   if j>1 then
    local a1=(i-1)*cols+j-1
    local b1=(i%#points)*cols+j-1
    zip(f,a1,a1+1,b1);zip(f,a1+1,b1+1,b1)
   end
  end
 end
 local road=Mesh.build("Continuous road surface",v,n,f,p,white,mat,tint)
 return road or Mesh.build("Continuous road surface",v,n,f,p,color,mat)
end
local function smooth(x) x=math.clamp(x,0,1);return x*x*(3-2*x) end
local function landscapeField(track,points)
 local base=track.groundY
 local dunes=track.surface=="sand"
 local mountain=track.surface=="gravel"
 local cols={}
 for i,a in ipairs(points) do
  local b=points[i%#points+1]
  cols[i]={a.X,a.Y,a.Z,b.X-a.X,b.Y-a.Y,b.Z-a.Z,1/math.max(1,(b.X-a.X)^2+(b.Z-a.Z)^2)}
 end
 local function height(x,z)
  if dunes then return Dunes.height(x,z) end
  local best=math.huge
  local ry=base
  for _,q in ipairs(cols) do
   local x0,y0,z0,dx,dy,dz,rec=table.unpack(q)
   local k=math.clamp(((x-x0)*dx+(z-z0)*dz)*rec,0,1)
   local d=(x-x0-k*dx)^2+(z-z0-k*dz)^2
   if d<best then best=d;ry=y0+k*dy end
  end
  local d=math.sqrt(best)
  local r=(x*x+z*z)^.5
  local n1=math.noise(x/139,z/139,2.4)
  local n2=math.noise(x/53,z/43,7.2)
  local n3=math.noise(x/17,z/13,4.7)
  local grain=math.noise(x/7,z/6,19.5)
  local outer=smooth((r-258)/158)*(1-smooth((r-548)/225))
  local y
  if mountain then
   -- Fold the ridgeline noise above the Debed valley to produce narrow
   -- broken spurs, with broader gullies between them.
   local fault=1-math.abs(math.noise(x/113+z/266,z/67,10.4))*1.68
   local crest=math.max(0,fault)^3.1
   local strata=(1-math.abs(math.noise(x/37,z/34,3.98)))^4
   y=base+12+46*n1+23*n2+13*n3+4.0*grain+outer*(40+198*crest+29*strata)
   local cut=math.abs((x+44)*.37-(z-16)*.76+35*math.sin(z/115))
   y=y-22.0*(1-smooth(cut/42))
   -- Open the eastern shoulder at the Debed overlook, keeping the road grade intact.
   local vista=smooth((x-158)/105)*(1-smooth(math.abs(z-68)/192))
   y=y-vista*(28+24*smooth((x-270)/135))
   -- A fractured, multi-layer rim beyond the valley, fading into the distant ridge.
   local far=smooth((x-335)/130)*(1-smooth((x-570)/95))
   y=y+far*(24+36*math.max(0,math.noise(z/66,x/138,15.2)))
  else
   local shoulderField=math.noise(x/87,z/137,11.8)
   y=base+2+17*n1+11*n2+3.8*n3+1.6*grain+outer*(42+105*math.max(0,.61+n1)^2+55*shoulderField)
  end
  local shoulder=track.width*.5
  if mountain then
   -- Grade-matched gravel bench. Keep both tyre patches supported through
   -- the full 13-stud drive-to-terrain transition on either side of the road.
   -- The Debed valley and shale scar only open after the recovery shoulder.
   local offset=d-shoulder
   local shelf=ry-1.78-math.clamp(offset,0,10)*.095
   local run=math.max(0,offset-10)
   local descent=shelf-run*.34
   local rise=shelf+run*.48
   local bench=shelf+(math.clamp(y,descent,rise)-shelf)*smooth(run/33)
   local farther=smooth((offset-44)/56)
   return bench+(y-bench)*farther,d,ry
  end
  local edge=ry-1.6+(d-shoulder)*.029
  local t=smooth((d-shoulder-1.5)/25)
  return edge*(1-t)+y*t,d,ry

 end
 return height
end
-- Portable native relief when a client cannot create enough dynamic mesh assets.
-- This rectangle belongs to the stage (the project ships with empty native terrain).
local voxelMin,voxelMax=V(-400,-12,-400),V(400,216,400)
function World.clearVoxels()
 workspace.Terrain:FillBlock(CFrame.new((voxelMin+voxelMax)*.5),voxelMax-voxelMin,Enum.Material.Air)
end
function World.voxels(track,points)
 local field=landscapeField(track,points)
 local terrain=workspace.Terrain
 local resolution,strip=4,24
 local mountain=track.surface=="gravel"
 local function relief(x,z)
  local h,d,road=field(x,z)
  local shoulder=track.width*.5
  -- Margins allow terrain's 4-stud marching cubes to round shoulders without
  -- putting triangles above the running surface on switchbacks.
  if d<shoulder+5 then h=math.min(h,road-2.7) end
  return math.clamp(h,voxelMin.Y+1,voxelMax.Y-4),d
 end
 for x=voxelMin.X,voxelMax.X-1,strip do
  for z=voxelMin.Z,voxelMax.Z-1,80 do
   local hiX=math.min(x+strip,voxelMax.X)
   local hiZ=math.min(z+80,voxelMax.Z)
   local width,depth=(hiX-x)/resolution,(hiZ-z)/resolution
   local material,occupancy,height,surface={},{},{},{}
   local hiY=voxelMin.Y+resolution
   for i=1,width do
    height[i],surface[i]={},{}
    for k=1,depth do
     local px,pz=x+(i-.5)*resolution,z+(k-.5)*resolution
     local h,d=relief(px,pz)
     height[i][k]=h
     hiY=math.max(hiY,math.ceil(h/resolution)*resolution)
     local slope=math.max(math.abs(relief(px+4,pz)-h),math.abs(relief(px,pz+4)-h))
     local grass=math.noise(px/46,pz/47,8.2)
     if d<track.width*.5+3 then
      surface[i][k]=mountain and Enum.Material.Ground or Enum.Material.Rock
     elseif slope>(mountain and 3.8 or 4.9) then
      surface[i][k]=(mountain and grass>.12) and Enum.Material.Slate or Enum.Material.Rock
     elseif grass<-.26 then
      surface[i][k]=Enum.Material.Ground
     else surface[i][k]=Enum.Material.LeafyGrass end
    end
   end
   local depthY=(hiY-voxelMin.Y)/resolution
   for i=1,width do
    material[i],occupancy[i]={},{}
    for j=1,depthY do
     local row,fill={},{}
     local y=voxelMin.Y+(j-1)*resolution
     for k=1,depth do
      local a=math.clamp((height[i][k]-y)/resolution,0,1)
      fill[k]=a
      row[k]=a<=0 and Enum.Material.Air or
       (height[i][k]-y>11 and Enum.Material.Rock or surface[i][k])
     end
     material[i][j],occupancy[i][j]=row,fill
    end
   end
   terrain:WriteVoxels(Region3.new(V(x,voxelMin.Y,z),V(hiX,hiY,hiZ)),resolution,material,occupancy)
  end
  if (x-voxelMin.X)%(strip*2)==0 then task.wait() end
 end
 return function(x,z) return (relief(x,z)) end
end
function World.landscape(track,p,points)
 local height=landscapeField(track,points)
 local dunes=track.surface=="sand"
 local mountain=track.surface=="gravel"
 local group=Instance.new("Folder");group.Name="Sculpted terrain";group.Parent=p
 local extent,segments=660,dunes and 148 or (mountain and 176 or 120)
 local step=extent*2/segments
 local heights={}
 for i=-1,segments+1 do
  heights[i]={}
  for j=-1,segments+1 do heights[i][j]=height(i*step-extent,j*step-extent) end
  if i%16==0 then task.wait() end
 end
 for ix=0,1 do for iz=0,1 do
  local v,n,f,col={},{},{},{}
  local m=segments/2
  local pale,shade=C(231,184,121),C(177,130,86)
  local scree,stone=C(94,103,112),C(162,167,166)
  local grassA,grassB
  if mountain then grassA,grassB=C(54,73,64),C(103,117,99)
  else grassA,grassB=C(68,86,78),C(117,121,102) end
  local palette={}
  local function art(px,pz,h,ny)
   local dots=math.clamp(.50+.63*math.noise(px/45,pz/39,9.1)+.33*math.noise(px/16,pz/18,17.4),0,1)
   local grit=math.clamp((1-ny)*(mountain and 3.9 or 2.8),0,1)
   local first=math.floor(dots*8+.5)
   local second=math.floor(grit*6+.5)
   local bands=mountain and math.floor((h*.21+math.sin(px/43)*.67+pz*.012)%4) or 0
   local sweep=(px*.83+pz*.558)/26+math.sin((-px*.558+pz*.83)/46)*.51
   local ripples=.16*math.sin((px*.83+pz*.558)/8.6+math.sin(pz/25)*.64)
   local drift=dunes and math.floor(math.clamp(.50+.49*math.sin(sweep)+ripples,0,1)*4+.5) or 0
   local tone=(first*32+second*4+bands)*5+drift
   if not palette[tone] then
    local v
    if dunes then
     local lee=math.clamp(second/9,0,.59)
     v=shade:Lerp(pale,.46+.35*(first/8)+.035*drift):Lerp(C(155,113,91),lee)
    else
     local growing=grassA:Lerp(grassB,first/8)
     local mineral=(mountain and scree:Lerp(stone,.08+bands*.23) or C(99,105,100):Lerp(C(129,124,112),first/8))
     v=growing:Lerp(mineral,second/6)
    end
    palette[tone]={tone,v}
   end
   return palette[tone]
  end
  for i=ix*m,(ix+1)*m do for j=iz*m,(iz+1)*m do
   local x,y,z=i*step-extent,heights[i][j],j*step-extent
   v[#v+1]=V(x,y,z)
   n[#n+1]=V(heights[i-1][j]-heights[i+1][j],step*2,heights[i][j-1]-heights[i][j+1]).Unit
   col[#col+1]=art(x,z,y,n[#n].Y)
  end end
  for i=0,m-1 do for j=0,m-1 do
   local a=i*(m+1)+j+1
   zip(f,a,a+1,a+m+1);zip(f,a+1,a+m+2,a+m+1)
  end end
  local material=dunes and Enum.Material.Sand or (mountain and Enum.Material.Ground or Enum.Material.Grass)
  local tile=Mesh.build("Landscape tile",v,n,f,group,C(244,239,229),material,col)
  if not tile then
   tile=Mesh.build("Landscape tile",v,n,f,group,dunes and C(211,162,112) or (mountain and C(95,105,104) or C(83,103,88)),material)
  end
  if not tile then group:Destroy();return nil end
 end end
 local function groundNear(x,z)
  local dx,dz=(x+extent)/step,(z+extent)/step
  local i,j=math.floor(dx),math.floor(dz)
  if i<0 or j<0 or i>=segments or j>=segments then return (height(x,z)) end
  local fx,fz=dx-i,dz-j
  if fx+fz<=1 then return heights[i][j]+fx*(heights[i+1][j]-heights[i][j])+fz*(heights[i][j+1]-heights[i][j]) end
  return heights[i+1][j+1]+(1-fx)*(heights[i][j+1]-heights[i+1][j+1])+(1-fz)*(heights[i+1][j]-heights[i+1][j+1])
 end
 return groundNear
end
local crown
local function pineTemplate()
 if crown~=nil then return crown end
 local v,n,f,tint={},{},{},{}
 local layers=19
 local sides=19
 local needle={C(104,120,112),C(157,171,150),C(207,215,193)}
 for i=0,layers do
  local height=.16+i*.045
  local whorl=i%3
  local rad=math.max(.018,1-height)^.79*(whorl==0 and .36 or (whorl==1 and .29 or .21))
  for j=0,sides-1 do
   local a=j*math.pi*2/sides+i*.21
   local r=rad*(1+.18*math.cos(j*2.7+i)+.1*math.sin(5*a))
   local lean=height*height*.056
   v[#v+1]=V(lean+math.cos(a)*r,height+.023*math.sin(j*4.3+i),math.sin(a)*r)
   n[#n+1]=V(math.cos(a),whorl==1 and .25 or .79,math.sin(a)).Unit
   local k=(j%6==0 and 1 or whorl==0 and 3 or 2)
   tint[#tint+1]={k,needle[k]}
   if i>0 then
    local x=#v
    local w=j==sides-1 and x-(sides-1) or x+1
    zip(f,x,w,x-sides);zip(f,w,w-sides,x-sides)
   end
  end
 end
 crown=Mesh.build("Fir needles",v,n,f,nil,C(44,68,45),Enum.Material.Grass,tint) or Mesh.build("Fir needles",v,n,f,nil,C(44,68,45),Enum.Material.Grass) or false
 if crown then crown.DoubleSided=true end
 return crown
end
function World.pine(parent,cf,h,color)
 local p=pineTemplate()
 if not p then return false end
 local crownPart=p:Clone()
 crownPart.Size=p.Size*h
 crownPart.CFrame=cf*CFrame.new(0,p.Position.Y*h,0)
 crownPart.Color=color
 crownPart.Parent=parent
 return true
end
return World
