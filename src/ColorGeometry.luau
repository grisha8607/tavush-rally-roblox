local out={}
for i=1,22 do
 for k,v in pairs(require(script.Parent:WaitForChild("ColorGeometry"..i))) do out[k]=v end
end
return out
