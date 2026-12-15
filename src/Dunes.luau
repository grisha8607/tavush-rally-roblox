-- One continuous height field for the whole sand stage. No prepared road strip.
local Dunes={}
local sin,cos,exp=math.sin,math.cos,math.exp
-- Saltation pushes sand up a broad windward ramp. A shorter lee face falls
-- behind the crest; phase warping makes uneven dune ridges, not round piles.
local function ridge(phase,lee)
 local x=phase%1
 if x<1-lee then
  local t=x/(1-lee)
  return t*t*(3-2*t)
 end
 local t=(x-(1-lee))/lee
 return 1-t*t*(3-2*t)
end
function Dunes.height(x,z)
 local downwind=x*.83+z*.558
 local along=-x*.558+z*.83
 local warp=15*sin(along/81)+9*sin(along/31+.22)+13*math.noise(x/133,z/133,4.7)
 local a=ridge((downwind+warp)/128,.28)
 local secondary=ridge((downwind*.95-warp*.44+along*.18+46)/209,.33)
 local wind=math.noise(along/133,downwind/227,9.3)
 local dune=5.1+(17+7*wind)*a+(10+4*wind)*secondary
 local abrasion=.62*math.noise(x/16,z/16,21.2)+1.2*math.noise(x/43,z/43,6.7)
 -- Two secondary ridges, oblique to the flag route. Gaussian envelopes
 -- shape their length, but the surfaces are all part of one sand field.
 local function spur(cx,cz,turn,short,long,amp)
  local dx,dz=x-cx,z-cz
  local a,b=dx*cos(turn)+dz*sin(turn),dz*cos(turn)-dx*sin(turn)
  local lee=a>0 and short*.63 or short
  return exp(-((a/lee)^2+(b/long)^2))*amp
 end
 dune=dune+spur(86,-164,.27,44,114,15)+spur(80,181,-.42,49,108,19)
 local distant=math.max(0,math.min(1,(math.sqrt(x*x+z*z)-275)/286))
 dune=dune+distant*(distant*(8+9*sin(along/140))+.7*secondary)
 return math.max(1.05,dune+abrasion)
end

-- Portable fallback if this client can't render an EditableMesh. The scene owns this
-- bounded, initially empty terrain region, and clears it on a circuit change.
local regionFrom=Vector3.new(-352,-12,-316)
local regionTo=Vector3.new(352,68,316)
function Dunes.clearVoxels()
 workspace.Terrain:FillBlock(CFrame.new((regionFrom+regionTo)/2),regionTo-regionFrom,Enum.Material.Air)
end
function Dunes.voxels()
 local terrain=workspace.Terrain
 for x=regionFrom.X,regionTo.X-1,36 do
  local stop=math.min(x+36,regionTo.X)
  local low=Vector3.new(x,regionFrom.Y,regionFrom.Z)
  local high=Vector3.new(stop,regionTo.Y,regionTo.Z)
  local materials,occupancy={},{}
  local width,h,d=(high.X-low.X)/4,(high.Y-low.Y)/4,(high.Z-low.Z)/4
  for i=1,width do
   materials[i],occupancy[i]={},{}
   local alt={}
   for k=1,d do alt[k]=Dunes.height(low.X+(i-.5)*4,low.Z+(k-.5)*4) end
   for j=1,h do
    local m,o={},{}
    local level=low.Y+(j-1)*4
    for k=1,d do
     local f=math.clamp((alt[k]-level)/4,0,1)
     m[k]=f>0 and Enum.Material.Sand or Enum.Material.Air
     o[k]=f
    end
    materials[i][j],occupancy[i][j]=m,o
   end
  end
  terrain:WriteVoxels(Region3.new(low,high),4,materials,occupancy)
  task.wait()
 end
 return Dunes.height
end
return Dunes
