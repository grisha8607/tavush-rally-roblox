local out={}
for i=1,8 do
 for k,v in pairs(require(script.Parent:WaitForChild("TireGeometry"..i))) do out[k]=v end
end
return out
