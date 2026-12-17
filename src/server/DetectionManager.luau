local C=require(game.ReplicatedStorage.BlindspotShared.Config)
local G=require(script.Parent.GadgetManager)
local M={}
function M.visible(cam, intruder, gadgets)
 local char=intruder and intruder.Character; if not cam or not char or G.jammed(cam) then return false end
 local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={cam}
 for _,name in ipairs({"Head","HumanoidRootPart","UpperTorso","Torso"}) do
  local p=char:FindFirstChild(name)
  if p then
   local delta=p.Position-cam.Position; local localPos=cam.CFrame:VectorToObjectSpace(delta); local depth=-localPos.Z
   -- Conservative circular cone fits the vertical FOV on landscape screens.
   if delta.Magnitude<=C.Range and depth>0 and cam.CFrame.LookVector:Dot(delta.Unit)>=math.cos(math.rad(C.FOV/2)) then
    local hit=workspace:Raycast(cam.Position,delta,params)
    if hit and hit.Instance:IsDescendantOf(char) and not G.smokeBlocks(gadgets.folder,cam.Position,p.Position) then return true end
   end
  end
 end
 return false
end
return M
