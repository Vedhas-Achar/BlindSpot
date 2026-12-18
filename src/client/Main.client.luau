local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local prompts=game:GetService("ProximityPromptService")
prompts.Enabled=false
local C=require(RS:WaitForChild("BlindspotShared"):WaitForChild("Config"))
local remote=RS:WaitForChild("BlindspotEvent")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui"); gui.Name="BlindspotHUD"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local function label(name,pos,size)
 local l=Instance.new("TextLabel"); l.Name=name; l.Position=pos; l.Size=size; l.BackgroundColor3=Color3.fromRGB(15,22,32); l.BackgroundTransparency=.15; l.TextColor3=Color3.new(1,1,1); l.TextSize=18; l.TextWrapped=true; l.Font=Enum.Font.GothamMedium; l.Parent=gui; return l
end
local header=label("Header",UDim2.new(.2,0,0,12),UDim2.new(.6,0,0,54))
local info=label("Info",UDim2.new(.15,0,1,-125),UDim2.new(.7,0,0,54))
local cross=label("Crosshair",UDim2.new(.5,-12,.5,-12),UDim2.fromOffset(24,24)); cross.Text="+"; cross.BackgroundTransparency=1
local s={phase="Waiting",role="Spectator",feeds={},selected=1,progress=0,time=0}; local yaw=0; local watching=false
local preview=Instance.new("Part"); preview.Name="LocalMountPreview"; preview.Size=Vector3.new(.8,.8,.8); preview.Anchored=true; preview.CanCollide=false; preview.CanQuery=false; preview.CanTouch=false; preview.Transparency=1; preview.Color=Color3.fromRGB(80,220,255); preview.Material=Enum.Material.Neon; preview.Parent=workspace
local function preparing() return s.phase=="Preparation" and s.role=="Watcher" end
local function surveilling() return s.phase=="Infiltration" and s.role=="Watcher" end
local function aim()
 local cam=workspace.CurrentCamera; return cam.CFrame.Position,cam.CFrame.LookVector
end
local function place() if preparing() then local o,d=aim(); remote:FireServer("place",o,d,yaw) end end
local function ready() if preparing() and #s.feeds>0 then remote:FireServer("ready") end end
local function rotate() if preparing() then yaw=yaw+15; if yaw>60 then yaw=-60 end end end
local function selectFeed(step) if surveilling() and #s.feeds>0 then remote:FireServer("select",(s.selected-1+step)%#s.feeds+1) end end
local function mark() if surveilling() then remote:FireServer("mark") end end
local blackout=label("SignalLost",UDim2.fromScale(0,0),UDim2.fromScale(1,1)); blackout.BackgroundTransparency=0; blackout.BackgroundColor3=Color3.fromRGB(5,8,12); blackout.Text="SIGNAL LOST"; blackout.ZIndex=2; blackout.Visible=false
local sprintHeld=false; local crouched=false
local function infiltrating() return s.phase=="Infiltration" and s.role=="Intruder" end
local function gadget(kind) if infiltrating() then remote:FireServer("gadget",kind) end end
local function sendMovement() if infiltrating() then remote:FireServer("move",crouched and "crouch" or (sprintHeld and "sprint" or "walk")) end end
local function button(text,x,fn)
 local b=Instance.new("TextButton"); b.Text=text; b.Size=UDim2.new(.18,0,0,48); b.Position=UDim2.new(x,0,1,-62); b.BackgroundColor3=Color3.fromRGB(30,62,85); b.TextColor3=Color3.new(1,1,1); b.Font=Enum.Font.GothamBold; b.TextSize=16; b.Parent=gui; b.Activated:Connect(fn); return b
end
local placeB=button("Place [LMB]",.3,place); local rotateB=button("Angle [RMB]",.52,rotate)
local readyB=button("Start infiltration [R]",.35,ready)
readyB.Position=UDim2.new(.35,0,1,-185); readyB.Size=UDim2.new(.3,0,0,48); readyB.Visible=false
local prevB=button("Prev [Q]",.2,function() selectFeed(-1) end); local markB=button("Mark [F]",.41,mark); local nextB=button("Next [E]",.62,function() selectFeed(1) end)
local sprintB=button("Sprint",.3,function() sprintHeld=not sprintHeld; crouched=false; sendMovement() end)
local crouchB=button("Sneak [C]",.52,function() crouched=not crouched; sprintHeld=false; sendMovement() end)
local gadgetButtons={}
for i,kind in ipairs({"jammer","smoke","decoy"}) do
 local b=button(kind,.16+(i-1)*.23,function() gadget(kind) end); b.Position=UDim2.new(.16+(i-1)*.23,0,1,-185); gadgetButtons[kind]=b
end
for _,obj in ipairs(gui:GetChildren()) do if obj~=blackout and obj:IsA("GuiObject") then obj.ZIndex=3 end end
UIS.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.LeftShift and infiltrating() then sprintHeld=true; crouched=false; sendMovement()
 elseif input.KeyCode==Enum.KeyCode.C and infiltrating() then crouched=not crouched; sendMovement()
 elseif input.KeyCode==Enum.KeyCode.One then gadget("jammer")
 elseif input.KeyCode==Enum.KeyCode.Two then gadget("smoke")
 elseif input.KeyCode==Enum.KeyCode.Three then gadget("decoy")
 elseif input.KeyCode==Enum.KeyCode.E then selectFeed(1)
 elseif input.KeyCode==Enum.KeyCode.Q then selectFeed(-1)
 elseif input.KeyCode==Enum.KeyCode.R then ready()

 elseif input.KeyCode==Enum.KeyCode.F then mark() end
end)
UIS.InputEnded:Connect(function(input) if input.KeyCode==Enum.KeyCode.LeftShift then sprintHeld=false; sendMovement() end end)
UIS.WindowFocusReleased:Connect(function() sprintHeld=false; sendMovement() end)
local function placementInput(_, inputState, input)
 if not preparing() then return Enum.ContextActionResult.Pass end
 if inputState==Enum.UserInputState.Begin then
  if input.UserInputType==Enum.UserInputType.MouseButton1 then place() else rotate() end
 end
 return Enum.ContextActionResult.Sink
end
remote.OnClientEvent:Connect(function(data)
 local wasPreparing=preparing()
 if data.phase~=s.phase or data.role~=s.role then sprintHeld=false; crouched=false; yaw=0 end
 s=data
 prompts.Enabled=infiltrating() or preparing()
 if preparing() and not wasPreparing then
  CAS:BindActionAtPriority("BlindspotPlacement",placementInput,false,Enum.ContextActionPriority.High.Value,Enum.UserInputType.MouseButton1,Enum.UserInputType.MouseButton2)
 elseif wasPreparing and not preparing() then CAS:UnbindAction("BlindspotPlacement") end
end)
Run:BindToRenderStep("BlindspotView",Enum.RenderPriority.Camera.Value+1,function()
 local cam=workspace.CurrentCamera; if not cam then return end
 local prep=preparing(); local watch=surveilling(); local cf=s.feeds[s.selected]
 if watch and cf then cam.CameraType=Enum.CameraType.Scriptable; cam.CFrame=cf; cam.FieldOfView=C.FOV; watching=true
 elseif watching then cam.CameraType=Enum.CameraType.Custom; cam.FieldOfView=70; local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then cam.CameraSubject=h end; watching=false end
 player.CameraMode=prep and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
 preview.Transparency=1
 if prep then
  local o,d=aim(); local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances=player.Character and {player.Character,preview} or {preview}
  local hit=workspace:Raycast(o,d*C.PlacementRange,params)
  if hit and hit.Instance:GetAttribute("Mount") and math.abs(hit.Normal.Y)<.2 and #s.feeds<C.MaxCameras then local p=hit.Position+hit.Normal*.8; preview.CFrame=CFrame.lookAt(p,p+hit.Normal)*CFrame.Angles(0,math.rad(yaw),0); preview.Transparency=.45 end
 end
 readyB.Visible=prep and #s.feeds>0
 sprintB.Visible=infiltrating(); crouchB.Visible=infiltrating(); sprintB.Text=sprintHeld and "Stop sprint" or "Sprint [Shift]"; crouchB.Text=crouched and "Walk [C]" or "Sneak [C]"
 blackout.Visible=watch and s.jammed and s.jammed[s.selected]==true or false
 for i,kind in ipairs({"jammer","smoke","decoy"}) do local b=gadgetButtons[kind]; local n=s.charges and s.charges[kind] or 0; b.Visible=infiltrating(); b.Text=string.format("%s [%d] (%d)",kind,i,n); b.Active=n>0; b.AutoButtonColor=n>0 end
 cross.Visible=prep; placeB.Visible=prep and UIS.TouchEnabled; rotateB.Visible=prep and UIS.TouchEnabled; prevB.Visible=watch; markB.Visible=watch; nextB.Visible=watch
 header.Text=string.format("BLINDSPOT  |  %s  |  %s  |  %ds",s.role,s.phase,s.time)
 if s.phase=="Results" then info.Text=s.result
 elseif prep then info.Text=string.format("LMB place / RMB rotate • E doors • R start • Cameras %d/%d • Angle %d°",#s.feeds,C.MaxCameras,yaw)
 elseif watch then info.Text=#s.feeds==0 and "No cameras placed. Wait for the round to end." or string.format("Feed %d/%d • Detection %d%%",s.selected,#s.feeds,math.floor(s.progress*100))
 elseif s.phase=="Infiltration" and s.role=="Intruder" then info.Text=string.format("E: door / locker / vent (sneak) | Stamina %d%% | %s",math.floor(s.stamina or 100),s.exhausted and "Recovering" or (s.movement or "walk"))
 elseif s.phase=="Preparation" and s.role=="Intruder" then info.Text="Wait for setup. Exits are at the far right corners of the warehouse."
 else info.Text="Waiting for two players..." end
end)
