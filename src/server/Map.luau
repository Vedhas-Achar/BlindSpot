local Map = {}
function Map.build()
 local old=workspace:FindFirstChild("BlindspotMap")
 if old then old:Destroy() end
 local folder=Instance.new("Folder",workspace); folder.Name="BlindspotMap"
 local function part(name,pos,size,color,placeable)
  local p=Instance.new("Part"); p.Name=name; p.Anchored=true; p.Position=pos; p.Size=size; p.Color=color; p.Material=Enum.Material.Concrete; p:SetAttribute("Mount",placeable==true); p.Parent=folder; return p
 end
 local gray=Color3.fromRGB(83,94,108)
 local function wall(x,z,w,d) return part("Wall",Vector3.new(x,8,z),Vector3.new(w,16,d),gray,true) end
 part("Floor",Vector3.new(0,-1,0),Vector3.new(120,2,90),Color3.fromRGB(45,49,55))
 wall(-60,0,2,90); wall(60,0,2,90); wall(0,-45,120,2); wall(0,45,120,2)
 wall(-30,-26,2,38); wall(-30,26,2,38); wall(0,-10,2,42); wall(0,36,2,18); wall(30,-30,2,30); wall(30,15,2,32)
 for _,v in ipairs({{-45,-20},{-15,22},{15,-25},{45,0},{12,20},{-45,28},{45,30}}) do
  part("Crate",Vector3.new(v[1],4,v[2]),Vector3.new(9,8,9),Color3.fromRGB(128,96,65),true)
 end
 local exits={}
 for _,z in ipairs({-35,35}) do local p=part("Extraction",Vector3.new(53,0.2,z),Vector3.new(8,0.4,8),Color3.fromRGB(45,220,110)); p.Material=Enum.Material.Neon; p.CanCollide=false; table.insert(exits,p) end
 part("Briefing",Vector3.new(0,99,0),Vector3.new(24,2,24),gray)
 return {Folder=folder, Watcher=CFrame.new(-45,4,0), Intruder=CFrame.new(-53,4,0), Briefing=CFrame.new(0,104,0), Exits=exits}
end
return Map
