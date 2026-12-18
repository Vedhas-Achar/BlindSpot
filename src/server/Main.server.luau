local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local C=require(RS.BlindspotShared.Config)
local map=require(script.Parent.Map).build()
local base=workspace:FindFirstChild("Baseplate"); if base and base:IsA("BasePart") then base.CanCollide=false; base.CanQuery=false; base.Transparency=1 end
local CM=require(script.Parent.CameraManager)
local DM=require(script.Parent.DetectionManager)
local G=require(script.Parent.GadgetManager)
local gadgets=G.reset(map)
local remote=Instance.new("RemoteEvent"); remote.Name="BlindspotEvent"; remote.Parent=RS
Players.CharacterAutoLoads=false
local phase="Waiting"; local watcher,intruder; local cameras={}; local selected=1; local markStart=nil; local cooldown=0; local deadline=0; local result=""; local last={}; local previousWatcher=nil
local movement="walk"; local stamina=100; local exhausted=false; local tickTime=os.clock()
local environment=require(script.Parent.EnvironmentManager).new(map,function() return phase,intruder,movement,watcher end)
local function spawn(p,cf,freeze)
 if not p or p.Parent~=Players then return end
 p:LoadCharacter(); local ch=p.Character; if not ch then return end
 ch:PivotTo(cf); local root=ch:WaitForChild("HumanoidRootPart"); root.Anchored=freeze
 local h=ch:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed=16; h.JumpPower=0; h.JumpHeight=0 end
end
local function state()
 local feeds={}; local jammed={}; for i,p in ipairs(cameras) do feeds[i]=p.CFrame; jammed[i]=G.jammed(p)==true end
 for _,p in ipairs(Players:GetPlayers()) do
  local role=p==watcher and "Watcher" or p==intruder and "Intruder" or "Spectator"
  remote:FireClient(p,{phase=phase,role=role,time=math.max(0,math.ceil(deadline-os.clock())),feeds=role=="Watcher" and feeds or {},selected=selected,jammed=role=="Watcher" and jammed or {},charges=role=="Intruder" and gadgets.charges or {},progress=markStart and math.clamp((os.clock()-markStart)/C.Hold,0,1) or 0,result=result,stamina=stamina,movement=movement,exhausted=exhausted,cooldown=math.max(0,cooldown-os.clock())})
 end
end
local function finish(text)
 if phase~="Preparation" and phase~="Infiltration" then return end
 environment:reset(); phase="Results"; result=text; deadline=os.clock()+C.Results; markStart=nil; state()
end
remote.OnServerEvent:Connect(function(p,action,a,b,c)
 if type(action)~="string" then return end
 if p==intruder and phase=="Infiltration" and action=="move" then
  if a=="walk" or a=="sprint" or a=="crouch" then movement=a end
  return
 end
 if p==intruder and phase=="Infiltration" and action=="gadget" and not environment.hidden then G.use(gadgets,a,p,cameras); state(); return end
 if p~=watcher then return end
 local now=os.clock(); if now-(last[p] or 0)<0.12 then return end; last[p]=now
 if phase=="Preparation" and action=="ready" and #cameras>0 then
  deadline=now; state()
 elseif phase=="Preparation" and action=="place" and now<deadline then CM.place(map,cameras,p,a,b,c); state()
 elseif phase=="Infiltration" then
  if action=="select" and type(a)=="number" and a==math.floor(a) and cameras[a] then selected=a; markStart=nil; state()
  elseif action=="mark" and now>=cooldown and not markStart then
   if DM.visible(cameras[selected],intruder,gadgets) then markStart=now else cooldown=now+C.MarkCooldown end; state()
  end
 end
end)
Players.PlayerRemoving:Connect(function(p) last[p]=nil; if p==watcher or p==intruder then finish("Opponent disconnected") end end)
local function alive(p) local h=p and p.Character and p.Character:FindFirstChildOfClass("Humanoid"); return h and h.Health>0 end
while true do
 local now=os.clock(); local dt=math.min(now-tickTime,0.5); tickTime=now
 if phase=="Waiting" then
  local ps=Players:GetPlayers()
  if #ps>=2 then
   watcher=ps[1]; intruder=ps[2]; if previousWatcher==watcher or (not previousWatcher and math.random(2)==2) then watcher,intruder=intruder,watcher end
   environment:reset(); gadgets=G.reset(map); movement="walk"; stamina=100; exhausted=false; previousWatcher=watcher; result=""; selected=1; cooldown=0; markStart=nil
   spawn(watcher,map.Watcher,false); spawn(intruder,map.Briefing,true)
   phase="Preparation"; deadline=os.clock()+C.Preparation
  end
 elseif phase=="Preparation" then
  if not alive(watcher) or not alive(intruder) then finish("Round interrupted")
  elseif os.clock()>=deadline then
   spawn(watcher,map.Briefing,true); spawn(intruder,map.Intruder,false); phase="Infiltration"; deadline=os.clock()+C.Infiltration
  end
 elseif phase=="Infiltration" then
  if not alive(intruder) then finish("Watcher wins: Intruder lost")
  elseif not alive(watcher) then finish("Intruder wins: Watcher lost")
  elseif os.clock()>=deadline then finish("Watcher wins: time expired")
  else
   local h=intruder.Character:FindFirstChildOfClass("Humanoid")
   if h then
    local sprint=movement=="sprint" and not exhausted and (intruder.Character.PrimaryPart and intruder.Character.PrimaryPart.AssemblyLinearVelocity.Magnitude>1)
    if sprint then stamina=math.max(0,stamina-C.StaminaDrain*dt); if stamina==0 then exhausted=true end else stamina=math.min(100,stamina+C.StaminaRegen*dt); if stamina>=30 then exhausted=false end end
    h.WalkSpeed=movement=="crouch" and C.CrouchSpeed or (sprint and C.SprintSpeed or C.WalkSpeed)
   end
   local root=intruder.Character:FindFirstChild("HumanoidRootPart")
   if root then for _,exit in ipairs(map.Exits) do local d=exit.CFrame:PointToObjectSpace(root.Position); if math.abs(d.X)<=4 and math.abs(d.Z)<=4 and math.abs(d.Y)<7 then finish("Intruder wins: escaped"); break end end end
   if phase=="Infiltration" and markStart then
    if not DM.visible(cameras[selected],intruder,gadgets) then markStart=nil; cooldown=os.clock()+C.MarkCooldown
    elseif os.clock()-markStart>=C.Hold then finish("Watcher wins: detected") end
   end
  end
 elseif phase=="Results" and os.clock()>=deadline then
  for _,p in ipairs(cameras) do p:Destroy() end; table.clear(cameras); gadgets=G.reset(map); watcher=nil; intruder=nil; phase="Waiting"; result=""
 end
 environment:update(); state(); task.wait(0.15)
end
