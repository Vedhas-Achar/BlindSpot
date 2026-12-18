local C = require(game.ReplicatedStorage.BlindspotShared.Config)
local M = {}

function M.new(map, context)
 local self = {doors = {}, prompts = {}, hidden = nil, last = 0}
 local function part(name, position, size)
  local p = Instance.new("Part")
  p.Name = name; p.Anchored = true; p.Position = position; p.Size = size
  p.Color = Color3.fromRGB(55, 105, 115); p.Material = Enum.Material.Metal
  p.Parent = map.Folder
  return p
 end
 local function clearExit(player, cf)
  local params = OverlapParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  params.FilterDescendantsInstances = {player.Character}
  for _, p in ipairs(workspace:GetPartBoundsInBox(cf, Vector3.new(4, 5, 4), params)) do
   if p.CanCollide then return false end
  end
  return true
 end
 local function prompt(target, action, callback, preparationDoor)
  local p = Instance.new("ProximityPrompt")
  p.ActionText = action; p.ObjectText = target.Name
  p.KeyboardKeyCode = Enum.KeyCode.E; p.MaxActivationDistance = C.InteractionRange
  p.RequiresLineOfSight = false; p.HoldDuration = 0; p.Enabled = false; p.Parent = target
  p:SetAttribute("PreparationDoor", preparationDoor == true)
  table.insert(self.prompts, p)
  p.Triggered:Connect(function(player)
   local phase, intruder, movement, watcher = context()
   local ch = player.Character
   local root = ch and ch:FindFirstChild("HumanoidRootPart")
   local h = ch and ch:FindFirstChildOfClass("Humanoid")
   local allowed = (phase == "Infiltration" and player == intruder)
    or (phase == "Preparation" and player == watcher and preparationDoor == true)
   if not allowed or not root or not h or h.Health <= 0 then return end
   if (root.Position-target.Position).Magnitude > C.InteractionRange or os.clock()-self.last < C.InteractionCooldown then return end
   if self.hidden and self.hidden.target ~= target then return end
   self.last = os.clock()
   callback(player, root, movement, p)
  end)
 end
 -- Slide upward instead of swinging into players. These fill existing wall gaps.
 for _, location in ipairs({Vector3.new(-30, 6, 0), Vector3.new(0, 6, 19)}) do
  local door = part("Security door", location, Vector3.new(2, 12, 14))
  local control = part("Door control", location + Vector3.new(0, -3, -8), Vector3.new(2.2, 2, 1))
  local entry = {part = door, closed = door.CFrame, open = false}
  table.insert(self.doors, entry)
  prompt(control, "Open door", function(_, _, _, p)
   if entry.open then
    local params = OverlapParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {door}
    for _, hit in ipairs(workspace:GetPartBoundsInBox(entry.closed, door.Size + Vector3.new(2, 1, 1), params)) do
     if hit.Parent:FindFirstChildOfClass("Humanoid") then return end
    end
   end
   entry.open = not entry.open
   door.CFrame = entry.closed + Vector3.new(0, entry.open and 16 or 0, 0)
   p.ActionText = entry.open and "Close door" or "Open door"
  end, true)
 end
 -- Paired access grilles represent short ducts through existing partitions.
 for _, v in ipairs({Vector3.new(-30, 0, -12), Vector3.new(30, 0, 18)}) do
  for _, side in ipairs({-1, 1}) do
   local grille = part("Vent (sneak to use)", v + Vector3.new(side*1.2, 2, 0), Vector3.new(.3, 3, 4))
   prompt(grille, "Traverse vent", function(player, root, movement)
    if movement ~= "crouch" then return end
    if (root.Position.X-v.X)*side <= 0 then return end
    local destination = CFrame.new(v + Vector3.new(-side*5, 3.5, 0))
    if clearExit(player, destination) then
     root.AssemblyLinearVelocity = Vector3.zero; root.CFrame = destination
    end
   end)
  end
 end
 for _, position in ipairs({Vector3.new(-42, 0, 12), Vector3.new(18, 0, 34)}) do
  part("Locker back", position+Vector3.new(0, 4, 2.75), Vector3.new(6, 8, .5))
  part("Locker left", position+Vector3.new(-2.75, 4, 0), Vector3.new(.5, 8, 6))
  part("Locker right", position+Vector3.new(2.75, 4, 0), Vector3.new(.5, 8, 6))
  part("Locker roof", position+Vector3.new(0, 8, 0), Vector3.new(6, .5, 6))
  local front = part("Locker", position+Vector3.new(0, 4, -2.75), Vector3.new(6, 8, .5))
  prompt(front, "Hide / Exit", function(player, root)
   local exit = CFrame.new(position+Vector3.new(0, 3.5, -6))
   if self.hidden then
    if not clearExit(player, exit) then return end
    root.CFrame = exit; root.Anchored = false; self.hidden = nil
   else
    if root.Position.Z >= position.Z-3 then return end
    root.AssemblyLinearVelocity = Vector3.zero; root.CFrame = CFrame.new(position+Vector3.new(0, 3.5, 0)); root.Anchored = true
    self.hidden = {player = player, root = root, target = front, exit = exit}
   end
  end)
 end
 function self:reset()
  if self.hidden then
   local h = self.hidden
   if h.root.Parent then h.root.CFrame = h.exit; h.root.Anchored = false end
   self.hidden = nil
  end
  for _, d in ipairs(self.doors) do d.open = false; d.part.CFrame = d.closed end
  for _, p in ipairs(self.prompts) do
   p.Enabled = false
   if p.Parent.Name == "Door control" then p.ActionText = "Open door" end
  end
  self.last = 0
 end
 function self:update()
  local phase = context()
  for _, p in ipairs(self.prompts) do
   p.Enabled = phase == "Infiltration" or (phase == "Preparation" and p:GetAttribute("PreparationDoor") == true)
  end
 end
 return self
end
return M
