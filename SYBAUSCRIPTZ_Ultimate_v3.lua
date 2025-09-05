
--// SYBAUSCRIPTZ Ultimate Edition v3
-- by Joseph M
-- Xeno + Solara Compatible, Fully Optimized

local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield", true))()
end)

if not success or not Rayfield then
    warn("SYBAUSCRIPTZ: Failed to load Rayfield!")
    return
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local Window = Rayfield:CreateWindow({
    Name = "SYBAUSCRIPTZ",
    LoadingTitle = "SYBAUSCRIPTZ",
    LoadingSubtitle = "Ultimate Edition v3",
    Theme = "Default",
    ToggleUIKeybind = "K",
    ConfigurationSaving = { Enabled = true, FolderName = "SYBAUSCRIPTZ", FileName = "Config" }
})

local PlayerTab = Window:CreateTab("Player", 4483362458)
local FootballTab = Window:CreateTab("Football", 4483362458)

local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local hum = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")

local Settings = {
    WalkSpeed = 16,
    JumpPower = 50,
    JumpBoost = 0,
    AutoJump = false,
    MagnetRange = 15,
    MagnetStrength = 0.2,
    AutoCatch = false,
    QBHelper = false,
    PullVector = false,
    PullVectorOffset = Vector3.new(0,0,0),
    BallPrediction = false,
    BallPathColor = Color3.fromRGB(255,0,0),
    KickerAccuracy = 1,
    Angle = 0,
    CFrameSpeed = 1
}

local function getHumanoid()
    character = LocalPlayer.Character
    hum = character and character:FindFirstChildOfClass("Humanoid")
    hrp = character and character:FindFirstChild("HumanoidRootPart")
    return hum, hrp
end

local function findBall()
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("BasePart") and inst.Name:lower():find("ball") then
            return inst
        end
    end
end

-- Player Controls
PlayerTab:CreateSlider({Name="WalkSpeed", Range={16,200}, Increment=1, Suffix=" speed", CurrentValue=Settings.WalkSpeed,
    Callback=function(v) Settings.WalkSpeed=v end})
PlayerTab:CreateSlider({Name="JumpPower", Range={50,300}, Increment=1, Suffix=" power", CurrentValue=Settings.JumpPower,
    Callback=function(v) Settings.JumpPower=v end})
PlayerTab:CreateSlider({Name="Jump Boost", Range={0,200}, Increment=1, Suffix="", CurrentValue=Settings.JumpBoost,
    Callback=function(v) Settings.JumpBoost=v end})
PlayerTab:CreateToggle({Name="Auto Jump", CurrentValue=Settings.AutoJump, Callback=function(v) Settings.AutoJump=v end})

-- Football Controls
FootballTab:CreateSlider({Name="Magnet Range", Range={5,100}, Increment=1, Suffix=" studs", CurrentValue=Settings.MagnetRange,
    Callback=function(v) Settings.MagnetRange=v end})
FootballTab:CreateSlider({Name="Magnet Strength", Range={0.1,1}, Increment=0.05, Suffix="", CurrentValue=Settings.MagnetStrength,
    Callback=function(v) Settings.MagnetStrength=v end})
FootballTab:CreateToggle({Name="Auto Catch", CurrentValue=Settings.AutoCatch, Callback=function(v) Settings.AutoCatch=v end})
FootballTab:CreateToggle({Name="QB Helper", CurrentValue=Settings.QBHelper, Callback=function(v) Settings.QBHelper=v end})
FootballTab:CreateToggle({Name="Pull Vector", CurrentValue=Settings.PullVector, Callback=function(v) Settings.PullVector=v end})
FootballTab:CreateSlider({Name="Pull X", Range={-50,50}, Increment=1, Suffix="", CurrentValue=0,
    Callback=function(v) Settings.PullVectorOffset=Vector3.new(v,Settings.PullVectorOffset.Y,Settings.PullVectorOffset.Z) end})
FootballTab:CreateSlider({Name="Pull Y", Range={-50,50}, Increment=1, Suffix="", CurrentValue=0,
    Callback=function(v) Settings.PullVectorOffset=Vector3.new(Settings.PullVectorOffset.X,v,Settings.PullVectorOffset.Z) end})
FootballTab:CreateSlider({Name="Pull Z", Range={-50,50}, Increment=1, Suffix="", CurrentValue=0,
    Callback=function(v) Settings.PullVectorOffset=Vector3.new(Settings.PullVectorOffset.X,Settings.PullVectorOffset.Y,v) end})
FootballTab:CreateToggle({Name="Ball Prediction", CurrentValue=Settings.BallPrediction, Callback=function(v) Settings.BallPrediction=v end})
FootballTab:CreateColorPicker({Name="Ball Path Color", CurrentColor=Settings.BallPathColor, Callback=function(c) Settings.BallPathColor=c end})
FootballTab:CreateSlider({Name="Kicker Accuracy", Range={0,1}, Increment=0.05, Suffix="", CurrentValue=Settings.KickerAccuracy, Callback=function(v) Settings.KickerAccuracy=v end})
FootballTab:CreateSlider({Name="Angle", Range={0,360}, Increment=1, Suffix="", CurrentValue=Settings.Angle, Callback=function(v) Settings.Angle=v end})
FootballTab:CreateSlider({Name="CFrame Speed", Range={0,10}, Increment=0.1, Suffix="", CurrentValue=Settings.CFrameSpeed, Callback=function(v) Settings.CFrameSpeed=v end})

-- Visuals
local BallMarker = Instance.new("Part")
BallMarker.Anchored=true BallMarker.CanCollide=false BallMarker.Size=Vector3.new(10,0.5,10) BallMarker.Material=Enum.Material.Neon BallMarker.Parent=Workspace

local PullLine = Instance.new("Part")
PullLine.Anchored=true PullLine.CanCollide=false PullLine.Size=Vector3.new(0.2,0.2,0.2) PullLine.Transparency=0.5 PullLine.Material=Enum.Material.Neon PullLine.Color=Color3.fromRGB(0,255,255) PullLine.Parent=Workspace

local MagnetVisual = Instance.new("Part")
MagnetVisual.Anchored=true MagnetVisual.CanCollide=false MagnetVisual.Shape=Enum.PartType.Ball MagnetVisual.Material=Enum.Material.Neon
MagnetVisual.Transparency=0.5 MagnetVisual.Color=Color3.fromRGB(0,255,255) MagnetVisual.Parent=Workspace

local highlightInstance = Instance.new("Highlight")
highlightInstance.FillColor=Color3.fromRGB(255,0,0) highlightInstance.FillTransparency=0.5 highlightInstance.OutlineTransparency=0 highlightInstance.Parent=LocalPlayer:WaitForChild("PlayerGui")

-- Main Loops
RunService.Stepped:Connect(function()
    local hum, hrp = getHumanoid()
    if hum then
        hum.WalkSpeed=Settings.WalkSpeed
        hum.JumpPower=Settings.JumpPower + Settings.JumpBoost
        if Settings.AutoJump and hum.FloorMaterial ~= Enum.Material.Air then hum.Jump=true end
    end

    local ball = findBall()
    if ball then
        local dist=(ball.Position-hrp.Position).Magnitude
        if dist<=Settings.MagnetRange then
            ball.CFrame=ball.CFrame:Lerp(CFrame.new(hrp.Position),Settings.MagnetStrength)
        end
        if Settings.AutoCatch and dist<=10 then
            ball.CFrame=CFrame.new(hrp.Position+Vector3.new(0,3,0))
        end

        -- Magnet Visual
        MagnetVisual.Position=ball.Position
        MagnetVisual.Size=Vector3.new(Settings.MagnetRange*2,Settings.MagnetRange*2,Settings.MagnetRange*2)
        MagnetVisual.Transparency=0.5
    else
        MagnetVisual.Transparency=1
    end

    -- Ball Prediction
    if ball and Settings.BallPrediction then
        local vel=ball.AssemblyLinearVelocity or Vector3.zero
        local time=(2*ball.Position.Y)/Workspace.Gravity
        local landing=ball.Position + vel*time
        BallMarker.CFrame=CFrame.new(Vector3.new(landing.X,0,landing.Z))*CFrame.Angles(math.rad(90),0,0)
        BallMarker.Color=Settings.BallPathColor
        BallMarker.Transparency=0
    else BallMarker.Transparency=1 end

    -- Pull Vector
    if Settings.PullVector and ball then
        local targetPos=hrp.Position+Settings.PullVectorOffset
        local direction=(targetPos-ball.Position)
        PullLine.Size=Vector3.new(0.2,0.2,direction.Magnitude)
        PullLine.CFrame=CFrame.new(ball.Position+direction/2,targetPos)
        PullLine.Transparency=0
    else PullLine.Transparency=1 end

    -- QB Helper Highlight
    if Settings.QBHelper and Mouse.Target then
        local model=Mouse.Target:FindFirstAncestorOfClass("Model")
        if model and Players:GetPlayerFromCharacter(model) then
            highlightInstance.Adornee=model.PrimaryPart
        else
            highlightInstance.Adornee=nil
        end
    else
        highlightInstance.Adornee=nil
    end
end)
