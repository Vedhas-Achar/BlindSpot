local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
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
local function rotate() if preparing() then yaw=yaw+15; if yaw>60 then yaw=-60 end end end
local function selectFeed(step) if surveilling() and #s.feeds>0 then remote:FireServer("select",(s.selected-1+step)%#s.feeds+1) end end
local function mark() if surveilling() then remote:FireServer("mark") end end
local function button(text,x,fn)
 local b=Instance.new("TextButton"); b.Text=text; b.Size=UDim2.new(.18,0,0,48); b.Position=UDim2.new(x,0,1,-62); b.BackgroundColor3=Color3.fromRGB(30,62,85); b.TextColor3=Color3.new(1,1,1); b.Font=Enum.Font.GothamBold; b.TextSize=16; b.Parent=gui; b.Activated:Connect(fn); return b
end
local placeB=button("Place [E]",.3,place); local rotateB=button("Angle [R]",.52,rotate)
local prevB=button("Prev [Q]",.2,function() selectFeed(-1) end); local markB=button("Mark [F]",.41,mark); local nextB=button("Next [E]",.62,function() selectFeed(1) end)
UIS.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.E then if preparing() then place() else selectFeed(1) end
 elseif input.KeyCode==Enum.KeyCode.Q then selectFeed(-1)
 elseif input.KeyCode==Enum.KeyCode.R then rotate()
 elseif input.KeyCode==Enum.KeyCode.F then mark() end
end)
remote.OnClientEvent:Connect(function(data) s=data end)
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
 cross.Visible=prep; placeB.Visible=prep; rotateB.Visible=prep; prevB.Visible=watch; markB.Visible=watch; nextB.Visible=watch
 header.Text=string.format("BLINDSPOT  |  %s  |  %s  |  %ds",s.role,s.phase,s.time)
 if s.phase=="Results" then info.Text=s.result
 elseif prep then info.Text=string.format("Aim at a wall • Cameras %d/%d • Angle %d°",#s.feeds,C.MaxCameras,yaw)
 elseif watch then info.Text=#s.feeds==0 and "No cameras placed. Wait for the round to end." or string.format("Feed %d/%d • Detection %d%% • Mark when visible",s.selected,#s.feeds,math.floor(s.progress*100))
 elseif s.phase=="Infiltration" and s.role=="Intruder" then info.Text="Reach either green extraction pad. Use walls and crates for cover."
 elseif s.phase=="Preparation" and s.role=="Intruder" then info.Text="Wait for setup. Exits are at the far right corners of the warehouse."
 else info.Text="Waiting for two players..." end
end)
