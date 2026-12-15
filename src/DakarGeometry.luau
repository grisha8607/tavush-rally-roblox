local out={}
for i=1,20 do
 for k,v in pairs(require(script.Parent:WaitForChild("DakarGeometry"..i))) do out[k]=v end
end
return out
