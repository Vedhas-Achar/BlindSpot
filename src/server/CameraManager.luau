local C=require(game.ReplicatedStorage.BlindspotShared.Config)
local M={}
function M.place(map, cameras, player, origin, direction, yaw)
 if typeof(origin)~="Vector3" or typeof(direction)~="Vector3" or typeof(yaw)~="number" or yaw~=yaw or math.abs(yaw)>360 then return end
 if #cameras>=C.MaxCameras or not player.Character then return end
 local head=player.Character:FindFirstChild("Head"); if not head then return end
 if not (direction.Magnitude>0.9 and direction.Magnitude<1.1 and (origin-head.Position).Magnitude<12) then return end
 local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={player.Character}
 local hit=workspace:Raycast(origin,direction.Unit*C.PlacementRange,params)
 if not hit or not hit.Instance:IsDescendantOf(map.Folder) or not hit.Instance:GetAttribute("Mount") or (hit.Position-head.Position).Magnitude>C.PlacementRange then return end
 if math.abs(hit.Normal.Y)>0.2 then return end
 local pos=hit.Position+hit.Normal*0.8
 for _,cam in ipairs(cameras) do if (cam.Position-pos).Magnitude<3 then return end end
 local cf=CFrame.lookAt(pos,pos+hit.Normal)*CFrame.Angles(0,math.rad(math.clamp(yaw,-65,65)),0)
 local p=Instance.new("Part"); p.Name="CCTV_"..(#cameras+1); p.Size=Vector3.new(0.8,0.8,0.8); p.CFrame=cf; p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.Color=Color3.fromRGB(30,170,255); p.Material=Enum.Material.Neon; p.Parent=map.Folder
 table.insert(cameras,p)
end
return M
