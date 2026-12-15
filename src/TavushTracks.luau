-- Tavush Rally 84 | three closed circuits. Heights are road top in studs.
local Tracks = {}
local World=require(script.Parent:WaitForChild("CinematicWorld"))
local function circuit(name, surface, width, scenery, speed, grip, rgb, material, coords)
    local points = {}
    local low = math.huge
    for i, v in ipairs(coords) do
        points[i] = Vector3.new(v[1], v[2], v[3])
        low = math.min(low, v[2])
    end
    return {name=name, surface=surface, width=width, scenery=scenery, speed=speed, grip=grip,
        color=Color3.fromRGB(rgb[1],rgb[2],rgb[3]), material=material, points=points, groundY=low-1}
end

Tracks[1] = circuit("Amber Highway","asphalt",34,"highway",112,1.0,{43,47,51},Enum.Material.Asphalt,{
    {-150,5,-193},{-60,5,-193},{35,5,-193},{124,6,-192},{203,7,-177},{256,8,-144},
    {278,9,-90},{274,11,-38},{252,13,8},{212,13,50},{183,12,100},{163,10,151},
    {120,8,194},{64,7,213},{-12,7,221},{-82,6,217},{-148,5,199},{-205,4,162},
    {-246,4,113},{-262,4,53},{-255,4,-13},{-226,5,-66},{-222,5,-125},{-197,5,-176},
})

Tracks[2] = circuit("Debed Pass","gravel",26,"mountain",86,0.82,{125,105,82},Enum.Material.Ground,{
    {-163,15,-174},{-99,18,-188},{-39,24,-194},{25,32,-184},{79,40,-166},{115,50,-143},
    {134,57,-111},{130,64,-84},{107,67,-69},{71,67,-69},{41,65,-51},{32,64,-24},
    {45,63,2},{82,64,12},{124,67,13},{156,71,26},{171,75,53},{167,76,80},
    {141,75,112},{95,70,147},{54,64,172},{9,57,195},{-48,50,203},{-101,41,194},
    {-145,35,168},{-190,31,136},{-222,26,91},{-232,20,36},{-210,17,-15},
    {-185,16,-53},{-170,15,-92},{-184,15,-135},
})

Tracks[3] = circuit("Saffron Dunes","sand",39,"dunes",95,0.69,{202,150,84},Enum.Material.Sand,{
    {-165,6,-212},{-91,7,-211},{-32,9,-204},{4,13,-196},{36,23,-185},{63,33,-176},
    {91,34,-163},{124,13,-151},{154,7,-130},{200,9,-97},{235,13,-51},{254,17,-3},
    {251,20,53},{220,27,105},{153,33,150},{112,42,170},{76,45,185},{38,22,201},
    {3,12,210},{-63,8,207},{-125,10,187},{-184,15,160},{-230,18,119},{-262,16,69},
    {-273,13,14},{-259,8,-39},{-245,8,-88},{-235,11,-145},{-208,8,-189},
})
Tracks[3].jumpIndices = {7, 17}
Tracks[3].groundY = 1

-- track.points are route controls; pass interpolated route samples as points when available.
function Tracks.buildScenery(track, parent, points, terrain)
    points = points or track.points
    local f = Instance.new("Folder")
    f.Name = "Landscape"
    f.Parent = parent
    local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
    local function v(x,y,z) return Vector3.new(x,y,z) end
    local function part(name, cf, size, color, mat, shape)
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true,false,false,false
        p.CFrame,p.Size,p.Color,p.Material = cf,size,color,mat
        if shape then p.Shape = shape end
        p.Parent = f
        return p
    end
    local ground = track.groundY or 0
    local mountain = track.scenery == "mountain"
    local dunes = track.scenery == "dunes"
    local rng = Random.new(mountain and 151 or (dunes and 194 or 42))
    local function nearest(x,z)
        local best,y = math.huge,ground
        for i,a in ipairs(points) do
            local b = points[i%#points+1]
            local dx,dz = b.X-a.X,b.Z-a.Z
            local t = math.clamp(((x-a.X)*dx+(z-a.Z)*dz)/math.max(1,dx*dx+dz*dz),0,1)
            local ux,uz = x-a.X-t*dx,z-a.Z-t*dz
            local d2 = ux*ux+uz*uz
            if d2 < best then best,y = d2,a.Y+(b.Y-a.Y)*t end
        end
        return math.sqrt(best),y
    end
    local greens
    if mountain then greens={rgb(29,50,45),rgb(42,65,58),rgb(48,76,65),rgb(33,50,49),rgb(52,79,63)}
    else greens={rgb(36,59,53),rgb(44,69,60),rgb(57,78,65),rgb(35,54,51),rgb(66,86,67)} end
    local function pine(x,y,z,h)
        local lean = rng:NextNumber(-0.15,0.15)
        local cf = CFrame.new(x,y,z)*CFrame.Angles(0,rng:NextNumber(0,6.28),lean)
        part("Bark",cf*CFrame.new(0,h*.27,0)*CFrame.Angles(0,0,math.pi/2),v(h*.56,h*.06,h*.06),rgb(69,54,43),Enum.Material.Wood,Enum.PartType.Cylinder)
        local color = greens[rng:NextInteger(1,#greens)]
        if terrain and World.pine(f,cf,h,color) then return end
        -- Mesh-free conifer: four tapered silhouettes per whorl. Retain the
        -- exposed trunk and vary whorl width, pitch and rotation up the tree.
        for k=0,3 do
            local width=h*(.38-k*.083)
            local length=h*(.30-k*.040)
            local height=h*(.35-k*.033)
            local ring=cf*CFrame.new(0,h*(.45+k*.145),0)*CFrame.Angles(0,k*.46,0)
            for i=0,3 do
                local branch=Instance.new("WedgePart")
                branch.Name="Conifer | native bough";branch.Anchored=true;branch.CanCollide=false;branch.CanTouch=false;branch.CanQuery=false
                branch.Size=v(width,height,length)
                branch.CFrame=ring*CFrame.Angles(0,i*math.pi*.5,0)*CFrame.new(0,0,-length*.22)
                branch.Color=color:Lerp(greens[(i+k)%#greens+1],.21)
                branch.Material=Enum.Material.Grass
                branch.Parent=f
            end
        end
    end
    local function shrub(x,y,z,w)
        part("Shrub",CFrame.new(x,y+w*0.3,z),v(w,w*0.9,w),greens[rng:NextInteger(1,#greens)],Enum.Material.Grass,Enum.PartType.Ball)
    end
    if dunes then
        local colors = {rgb(220,167,96),rgb(207,146,78),rgb(232,181,110),rgb(192,127,66)}
        for i=1,terrain and 0 or 130 do
            local x,z = rng:NextNumber(-540,540),rng:NextNumber(-470,470)
            local w,d,h=rng:NextNumber(48,148),rng:NextNumber(26,79),rng:NextNumber(11,54)
            local gap = nearest(x,z)
            if gap > math.max(w,d)*0.55+track.width*0.55 then
                part("Wind-cut dune",CFrame.new(x,ground-h*0.20,z)*CFrame.Angles(0,0.45+rng:NextNumber(-0.36,0.36),0),v(w,h,d),colors[rng:NextInteger(1,#colors)],Enum.Material.Sand,Enum.PartType.Ball)
            end
        end
        -- Lightweight colored course markers are visible even when the horizon and sand match.
        for i=1,#points,8 do
            local a,b=points[i],points[i%#points+1]
            local d=v(b.X-a.X,0,b.Z-a.Z)
            if d.Magnitude>0.1 then
                local side=v(-d.Z,0,d.X).Unit*(track.width*0.5+3)
                for _,s in ipairs({-1,1}) do
                    local q=a+side*s
                    part("Course marker",CFrame.new(q+v(0,2,0)),v(0.45,4,0.45),rgb(255,136,35),Enum.Material.SmoothPlastic)
                    part("Marker flag",CFrame.new(q+v(0.9,3.54,0)),v(1.7,0.85,0.13),rgb(250,198,75),Enum.Material.SmoothPlastic)
                end
            end
        end
    else
        local crowns = terrain and (mountain and 495 or 270) or (mountain and 155 or 100)
        for i=1,crowns do
            local x,z=rng:NextNumber(-430,430),rng:NextNumber(-380,380)
            local gap,y=nearest(x,z)
            local overlook=mountain and x>158 and z>-10 and z<154 and gap<125
            local stand=math.noise(x/54,z/59,8.2)>-.21 or i%11==0
            if gap>track.width*0.5+9 and gap<230 and stand and not overlook then
                local h = rng:NextNumber(9,mountain and 30 or 22)
                local base = terrain and terrain(x,z)-.35 or ground
                if not terrain and mountain and y-ground>9 and gap<90 then
                    local raise=math.max(0,(y-ground-5)*(1-gap/110))
                    local radius=math.min(19,(gap-track.width*0.5)*0.85)
                    if raise>2 then
                        part("Hillside",CFrame.new(x,ground,z),v(radius*2,raise*2,radius*1.72),greens[rng:NextInteger(1,#greens)],Enum.Material.Grass,Enum.PartType.Ball)
                        base = ground+raise-0.7
                    end
                end
                if i%4==0 then shrub(x,base,z,h*0.4) else pine(x,base,z,h) end
            end
        end
        -- Dark foreground ridge with a paler, higher skyline behind it.
        for k=0,terrain and -1 or 1 do
            for i=0,26 do
                local angle=i/27*math.pi*2+k*0.17
                local radius=(k==0 and 520 or 710)+rng:NextNumber(-22,38)
                local x,z=math.cos(angle)*radius,math.sin(angle)*radius
                local h=mountain and rng:NextNumber(125,245) or rng:NextNumber(62,134)
                local w=rng:NextNumber(112,180)
                local tone=k==0 and (mountain and rgb(76,92,91) or rgb(93,111,90)) or rgb(111,128,134)
                part("Distant ridge",CFrame.new(x,ground-12,z)*CFrame.Angles(0,-angle,0),v(w,h,w*1.2),tone,Enum.Material.Slate,Enum.PartType.Ball)
                if mountain and h>186 then
                    part("Pale summit",CFrame.new(x,ground-12+h*0.42,z),v(w*0.57,h*0.25,w*0.63),rgb(183,194,191),Enum.Material.Slate,Enum.PartType.Ball)
                end
            end
        end
    end
    return f
end

return Tracks
