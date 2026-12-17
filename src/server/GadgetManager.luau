local Debris=game:GetService("Debris")
local C=require(game.ReplicatedStorage.BlindspotShared.Config)
local M={}
function M.reset(map)
 local old=map.Folder:FindFirstChild("Gadgets"); if old then old:Destroy() end
 local folder=Instance.new("Folder"); folder.Name="Gadgets"; folder.Parent=map.Folder
 return {folder=folder,charges={jammer=1,smoke=1,decoy=1},nextUse=0}
end
function M.use(g,kind,player,cameras)
 if type(kind)~="string" or not g.charges[kind] or g.charges[kind]<=0 or os.clock()<g.nextUse then return end
 local char=player.Character; local root=char and char:FindFirstChild("HumanoidRootPart"); local h=char and char:FindFirstChildOfClass("Humanoid")
 if not root or not h or h.Health<=0 then return end
 local pos=root.Position
 if kind=="jammer" then
  local targets={}
  for _,cam in ipairs(cameras) do if (cam.Position-pos).Magnitude<=C.JamRadius then table.insert(targets,cam) end end
  if #targets==0 then return end
  for _,cam in ipairs(targets) do cam:SetAttribute("JammedUntil",os.clock()+C.JamDuration) end
 elseif kind=="smoke" then
  local p=Instance.new("Part"); p.Name="SmokeCloud"; p.Shape=Enum.PartType.Ball; p.Size=Vector3.one*C.SmokeRadius*2; p.Position=pos; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Color=Color3.fromRGB(105,110,120); p.Transparency=.12; p:SetAttribute("Smoke",true); p.Parent=g.folder; Debris:AddItem(p,C.SmokeDuration)
 elseif kind=="decoy" then
  local old=char.Archivable; char.Archivable=true; local clone=char:Clone(); char.Archivable=old; if not clone then return end
  clone.Name="Decoy"
  for _,obj in ipairs(clone:GetDescendants()) do
   if obj:IsA("LuaSourceContainer") or obj:IsA("Humanoid") or obj:IsA("Tool") then obj:Destroy()
   elseif obj:IsA("BasePart") then obj.Anchored=true; obj.CanCollide=false; obj.CanTouch=false; obj.CanQuery=false end
  end
  clone:PivotTo(root.CFrame); clone.Parent=g.folder; Debris:AddItem(clone,C.DecoyDuration)
 end
 g.charges[kind]-=1; g.nextUse=os.clock()+1
end
function M.jammed(cam) return cam and (cam:GetAttribute("JammedUntil") or 0)>os.clock() end
function M.smokeBlocks(folder,origin,target)
 local delta=target-origin; local len2=delta:Dot(delta)
 if len2==0 then return false end
 for _,p in ipairs(folder:GetChildren()) do
  if p:GetAttribute("Smoke") then
   local t=math.clamp((p.Position-origin):Dot(delta)/len2,0,1)
   if (origin+delta*t-p.Position).Magnitude<=p.Size.X/2 then return true end
  end
 end
 return false
end
return M
