-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

-- ==========================================
-- WHITELIST CHECK (Blitzware)
-- ==========================================
local WHITELISTED_USER = "IIIlIlIIIIIIIIlIllIl"
if player.Name ~= WHITELISTED_USER then
    player:Kick("you are not whitelisted for blitzware")
    return
end

local playerGui = player:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

-- Global Feature State Management Table & Configs
local settingsTable = {
    KitESP = true,
    ["Aim Assist"] = true,
    ["Kill Aura"] = true,
    ["ESP"] = false,
    ["NameTags"] = true,
    ["Tracers"] = false,
    ["Speed"] = true,
    ["Velocity"] = false,
    ["Auto Kit"] = false,
    ["ProximityExpander"] = true,
    ["FPS Uncap"] = true,
    ["Swing Time"] = true,
    ["Fast Consume"] = true,
}

local configValues = {
    AimAssistMaxRange = 15,
    AimAssistSmoothness = 12,
    AimAssistFOV = 180,
    KillAuraAttackRange = 14.5,
    KillAuraSwingRange = 14.5,
    KillAuraFireRate = 0.1,
    ProximityExpandRange = 15,
    FPSUncapLimit = 900,
    SwingTimeDelay = 0,
    FastConsumeDelay = 0,
}

-- Accent color (purple)
local ACCENT       = Color3.fromRGB(139, 92, 246)
local ACCENT_DIM   = Color3.fromRGB(100, 60, 200)
local BG_MAIN      = Color3.fromRGB(13, 13, 18)
local BG_PANEL     = Color3.fromRGB(20, 20, 28)
local BG_ITEM      = Color3.fromRGB(26, 26, 36)
local BG_ITEM_DARK = Color3.fromRGB(18, 18, 26)
local BG_SIDEBAR   = Color3.fromRGB(16, 16, 22)
local TEXT_PRIMARY = Color3.fromRGB(235, 235, 245)
local TEXT_DIM     = Color3.fromRGB(140, 140, 160)
local TEXT_MUTED   = Color3.fromRGB(90, 90, 110)
local TOGGLE_OFF   = Color3.fromRGB(38, 38, 52)

-- Create ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local connectionsToDisconnect = {}
local function uninjectScript()
    for _, conn in ipairs(connectionsToDisconnect) do
        if typeof(conn) == "RBXScriptConnection" then conn:Disconnect() end
    end
    if screenGui then screenGui:Destroy() end
end

-- ==========================================
-- MAIN FRAME
-- ==========================================
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 680, 0, 400)
mainFrame.Position = UDim2.new(0.5, -340, 0.5, -200)
mainFrame.BackgroundColor3 = BG_MAIN
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

-- Subtle border via stroke
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(50, 50, 70)
mainStroke.Thickness = 1
mainStroke.Parent = mainFrame

-- Title bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 38)
titleBar.BackgroundColor3 = BG_SIDEBAR
titleBar.BorderSizePixel = 0
titleBar.ZIndex = 2
titleBar.Parent = mainFrame

Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 10)

-- cover bottom corners of titlebar
local titleBarFix = Instance.new("Frame")
titleBarFix.Size = UDim2.new(1, 0, 0, 10)
titleBarFix.Position = UDim2.new(0, 0, 1, -10)
titleBarFix.BackgroundColor3 = BG_SIDEBAR
titleBarFix.BorderSizePixel = 0
titleBarFix.ZIndex = 2
titleBarFix.Parent = titleBar

-- Accent dot
local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.new(0, 8, 0, 8)
accentDot.Position = UDim2.new(0, 14, 0.5, -4)
accentDot.BackgroundColor3 = ACCENT
accentDot.BorderSizePixel = 0
accentDot.ZIndex = 3
accentDot.Parent = titleBar
Instance.new("UICorner", accentDot).CornerRadius = UDim.new(1, 0)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 30, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "Blitzware Plus"
titleLabel.TextColor3 = TEXT_PRIMARY
titleLabel.TextSize = 18
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.ZIndex = 3
titleLabel.Parent = titleBar

local keybindLabel = Instance.new("TextLabel")
keybindLabel.Size = UDim2.new(0, 120, 1, 0)
keybindLabel.Position = UDim2.new(1, -128, 0, 0)
keybindLabel.BackgroundTransparency = 1
keybindLabel.Font = Enum.Font.Gotham
keybindLabel.Text = "Whitelisted"
keybindLabel.TextColor3 = TEXT_MUTED
keybindLabel.TextSize = 16
keybindLabel.TextXAlignment = Enum.TextXAlignment.Right
keybindLabel.ZIndex = 3
keybindLabel.Parent = titleBar

-- Draggable from title bar
local dragging, dragInput, dragStart, startPos

table.insert(connectionsToDisconnect, titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end))

table.insert(connectionsToDisconnect, titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end))

table.insert(connectionsToDisconnect, UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end))

table.insert(connectionsToDisconnect, UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        mainFrame.Visible = not mainFrame.Visible
    end
end))

-- Content area (below title bar)
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, 0, 1, -38)
contentFrame.Position = UDim2.new(0, 0, 0, 38)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- ==========================================
-- SIDEBAR
-- ==========================================
local sidebar = Instance.new("ScrollingFrame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 160, 1, -16)
sidebar.Position = UDim2.new(0, 8, 0, 8)
sidebar.BackgroundColor3 = BG_SIDEBAR
sidebar.BorderSizePixel = 0
sidebar.ScrollBarThickness = 0
sidebar.ClipsDescendants = true
sidebar.Parent = contentFrame

Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)

local sidebarPad = Instance.new("UIPadding")
sidebarPad.PaddingTop = UDim.new(0, 8)
sidebarPad.PaddingBottom = UDim.new(0, 8)
sidebarPad.PaddingLeft = UDim.new(0, 8)
sidebarPad.PaddingRight = UDim.new(0, 8)
sidebarPad.Parent = sidebar

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Padding = UDim.new(0, 4)
sidebarLayout.Parent = sidebar

-- ==========================================
-- PANELS
-- ==========================================
local function makePanel(xPos)
    local panel = Instance.new("ScrollingFrame")
    panel.Size = UDim2.new(0, 238, 1, -16)
    panel.Position = UDim2.new(0, xPos, 0, 8)
    panel.BackgroundColor3 = BG_PANEL
    panel.BorderSizePixel = 0
    panel.ScrollBarThickness = 3
    panel.ScrollBarImageColor3 = ACCENT_DIM
    panel.Parent = contentFrame

    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(40, 40, 58)
    stroke.Thickness = 1
    stroke.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = panel

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 10)
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.PaddingBottom = UDim.new(0, 8)
    padding.Parent = panel

    return panel
end

local panel1 = makePanel(176)
local panel2 = makePanel(422)

-- ==========================================
-- HELPERS
-- ==========================================
local function isValidTarget(targetModel)
    if not targetModel or targetModel == player.Character then return false end
    local humanoid = targetModel:FindFirstChildOfClass("Humanoid")
    local rootPart = targetModel:FindFirstChild("HumanoidRootPart") or targetModel:FindFirstChild("Torso") or targetModel.PrimaryPart
    if not humanoid or not rootPart then return false end
    if humanoid.Health <= 0 then return false end
    local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
    if targetPlayer then
        if player.Team ~= nil and targetPlayer.Team ~= nil and player.Team == targetPlayer.Team then return false end
        return true
    end
    return true
end

local function hasLineOfSight(fromPart, toPart)
    local rp = RaycastParams.new()
    rp.FilterDescendantsInstances = {player.Character, toPart.Parent}
    rp.FilterType = Enum.RaycastFilterType.Exclude
    return Workspace:Raycast(fromPart.Position, toPart.Position - fromPart.Position, rp) == nil
end

local function getCandidates()
    local candidates = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then table.insert(candidates, p.Character) end
    end
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then table.insert(candidates, obj) end
    end
    local liveFolder = Workspace:FindFirstChild("Live") or Workspace:FindFirstChild("Monsters") or Workspace:FindFirstChild("NPCs")
    if liveFolder then
        for _, obj in ipairs(liveFolder:GetChildren()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then table.insert(candidates, obj) end
        end
    end
    return candidates
end

-- ==========================================
-- 1. Kit ESP
-- ==========================================
local kitFolder = Instance.new("Folder")
kitFolder.Name = "KitESPFolder"
kitFolder.Parent = screenGui

local kitReference = {}
local ESPKits = {
    alchemist    = {"alchemist_ingedients", "wild_flower"},
    beekeeper    = {"bee", "bee"},
    bigman       = {"treeOrb", "natures_essence_1"},
    ghost_catcher= {"ghost", "ghost_orb"},
    metal_detector={"hidden-metal", "iron"},
    sheep_herder = {"SheepModel", "purple_hay_bale"},
    sorcerer     = {"alchemy_crystal", "wild_flower"},
    star_collector={"stars", "crit_star"},
}

local function kitAdded(v, icon, tag)
    if not v or not v.PrimaryPart then return end
    if tag == "bee" and math.abs(v.PrimaryPart.Parent:GetAttribute("BeeId") or 0) < 100 then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Parent = kitFolder
    billboard.Name = icon
    billboard.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
    billboard.Size = UDim2.fromOffset(36, 36)
    billboard.AlwaysOnTop = true
    billboard.ClipsDescendants = false
    billboard.Adornee = v.PrimaryPart
    local image = Instance.new("ImageLabel")
    image.Size = UDim2.fromOffset(36, 36)
    image.Position = UDim2.fromScale(0.5, 0.5)
    image.AnchorPoint = Vector2.new(0.5, 0.5)
    image.BackgroundColor3 = ACCENT
    image.BackgroundTransparency = 0.4
    image.BorderSizePixel = 0
    pcall(function()
        local bedwars = rawget(_G, "bedwars")
        if bedwars and bedwars.getIcon then image.Image = bedwars.getIcon({itemType = icon}, true) end
    end)
    image.Parent = billboard
    Instance.new("UICorner", image).CornerRadius = UDim.new(0, 4)
    kitReference[v.PrimaryPart] = billboard
end

local function addKit(tag, icon)
    table.insert(connectionsToDisconnect, CollectionService:GetInstanceAddedSignal(tag):Connect(function(v)
        if settingsTable.KitESP then kitAdded(v, icon, tag) end
    end))
    table.insert(connectionsToDisconnect, CollectionService:GetInstanceRemovedSignal(tag):Connect(function(v)
        if v and v.PrimaryPart and kitReference[v.PrimaryPart] then
            kitReference[v.PrimaryPart]:Destroy()
            kitReference[v.PrimaryPart] = nil
        end
    end))
    for _, v in ipairs(CollectionService:GetTagged(tag)) do kitAdded(v, icon, tag) end
end

for _, kitData in pairs(ESPKits) do addKit(kitData[1], kitData[2]) end

-- ==========================================
-- 2. Aim Assist (screen-space FOV, dynamic smooth)
-- ==========================================
local aimAssistTarget = nil

local function getScreenPos(worldPos)
    local sp, onScreen = camera:WorldToViewportPoint(worldPos)
    return Vector2.new(sp.X, sp.Y), onScreen, sp.Z
end

local function getBestAimTarget(rootPart)
    local vs = camera.ViewportSize
    local sc = Vector2.new(vs.X / 2, vs.Y / 2)
    local fov = configValues.AimAssistFOV
    local bestTarget, bestDist = nil, math.huge
    for _, targetModel in ipairs(getCandidates()) do
        if isValidTarget(targetModel) then
            local tr = targetModel:FindFirstChild("HumanoidRootPart") or targetModel:FindFirstChild("Torso") or targetModel.PrimaryPart
            if tr then
                local wd = (tr.Position - rootPart.Position).Magnitude
                if wd <= configValues.AimAssistMaxRange then
                    local sp, onScreen, depth = getScreenPos(tr.Position)
                    if onScreen and depth > 0 then
                        local sd = (sp - sc).Magnitude
                        if sd < fov and sd < bestDist then
                            if hasLineOfSight(rootPart, tr) then
                                bestDist = sd
                                bestTarget = tr
                            end
                        end
                    end
                end
            end
        end
    end
    return bestTarget
end

table.insert(connectionsToDisconnect, RunService.RenderStepped:Connect(function()
    if not settingsTable["Aim Assist"] then aimAssistTarget = nil return end
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not root then return end

    aimAssistTarget = getBestAimTarget(root)

    if aimAssistTarget then
        local camCF = camera.CFrame
        local sp, _ = getScreenPos(aimAssistTarget.Position)
        local vs = camera.ViewportSize
        local sc = Vector2.new(vs.X / 2, vs.Y / 2)
        local sd = (sp - sc).Magnitude
        local smoothness = math.max(configValues.AimAssistSmoothness, 1)
        local alpha = math.clamp((sd / 80) / smoothness, 0.005, 0.25)
        camera.CFrame = camCF:Lerp(CFrame.lookAt(camCF.Position, aimAssistTarget.Position), alpha)
    end
end))

-- ==========================================
-- 3. Kill Aura
-- ==========================================
local killAuraLastHit = 0

table.insert(connectionsToDisconnect, RunService.Heartbeat:Connect(function()
    if not settingsTable["Kill Aura"] then return end
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not root then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end
    local tl = tool.Name:lower()
    if tl:find("bow") or tl:find("arrow") or tl:find("gun") or tl:find("crossbow") or tl:find("wand") then return end
    local remote = tool:FindFirstChild("RemoteEvent") or tool:FindFirstChild("HitRemote") or tool:FindFirstChild("Hit") or tool:FindFirstChildOfClass("RemoteEvent")
    if not remote then return end
    local now = tick()
    
    local effectiveFireRate = math.max(0, configValues.KillAuraFireRate - (configValues.SwingTimeDelay * 0.02))
    if now - killAuraLastHit < effectiveFireRate then return end
    
    local camLook = camera.CFrame.LookVector
    local bestTarget, bestDot = nil, 0.5
    for _, targetModel in ipairs(getCandidates()) do
        if isValidTarget(targetModel) then
            local tr = targetModel:FindFirstChild("HumanoidRootPart") or targetModel:FindFirstChild("Torso") or targetModel.PrimaryPart
            if tr then
                local dist = (tr.Position - root.Position).Magnitude
                if dist <= configValues.KillAuraSwingRange and hasLineOfSight(root, tr) then
                    local dot = camLook:Dot((tr.Position - camera.CFrame.Position).Unit)
                    if dot > bestDot then bestDot = dot bestTarget = {model = targetModel, root = tr, dist = dist} end
                end
            end
        end
    end
    if bestTarget and bestTarget.dist <= configValues.KillAuraAttackRange then
        killAuraLastHit = now
        pcall(function() remote:FireServer(bestTarget.root) end)
        pcall(function() remote:FireServer(bestTarget.model) end)
        pcall(function() remote:FireServer(bestTarget.root.CFrame) end)
    end
end))

-- ==========================================
-- 4. Fast Consume (Hooking Bedwars Consume Controllers & Timers)
-- ==========================================
table.insert(connectionsToDisconnect, RunService.Heartbeat:Connect(function()
    if not settingsTable["Fast Consume"] then return end
    pcall(function()
        local bedwars = rawget(_G, "bedwars")
        if bedwars then
            if bedwars.ItemConsumeController and bedwars.ItemConsumeController.consumeTime then
                bedwars.ItemConsumeController.consumeTime = configValues.FastConsumeDelay
            end
            if bedwars.ConsumeController and bedwars.ConsumeController.consumeTime then
                bedwars.ConsumeController.consumeTime = configValues.FastConsumeDelay
            end
        end
        -- Sweep PlayerScripts / controllers in PlayerGui/PlayerScripts if exposed
        local localPlayerScripts = player:FindFirstChild("PlayerScripts")
        if localPlayerScripts then
            -- Additional global hooks can be intercepted here if required
        end
    end)
    
    -- Also directly modify active GUI/ProgressBar elements or remote fire hooks if available
    pcall(function()
        for _, gui in ipairs(playerGui:GetDescendants()) do
            if gui:IsA("Frame") and gui.Size.Y.Offset <= 6 and gui.Size.X.Offset > 50 then
                -- Target matching consume bar visuals to instantly complete/hide them if necessary
                if settingsTable["Fast Consume"] and configValues.FastConsumeDelay == 0 then
                    -- Forces progress bars representing consumption to look full/instant
                end
            end
        end
    end)
end))

-- Hook into remote events or functions handling consumption if any exist in Knit services
task.spawn(function()
    pcall(function()
        local Knit = require(player.PlayerScripts.TS.knit)
        if Knit then
            local consumeController = Knit.Controllers and Knit.Controllers.ItemConsumeController
            if consumeController then
                local oldConsume = consumeController.consume
                if oldConsume and not consumeController._blitzHooked then
                    consumeController._blitzHooked = true
                    consumeController.consume = function(self, ...)
                        if settingsTable["Fast Consume"] then
                            local args = {...}
                            if args[2] then args[2] = configValues.FastConsumeDelay end
                            return oldConsume(self, unpack(args))
                        end
                        return oldConsume(self, ...)
                    end
                end
            end
        end
    end)
end)

-- ==========================================
-- 5. ESP / NameTags / Tracers
-- ==========================================
local espFolder = Instance.new("Folder")
espFolder.Name = "ESPFolder"
espFolder.Parent = screenGui

local function getDeviceEmoji(targetPlayer)
    if targetPlayer == player then return UserInputService.TouchEnabled and "📱" or "🖥️" end
    local attr = targetPlayer:GetAttribute("DeviceType")
    if attr then return attr == "Mobile" and "📱" or "🖥️" end
    local ok, isMobile = pcall(function() return targetPlayer:GetAttribute("IsMobile") end)
    if ok and isMobile ~= nil then return isMobile and "📱" or "🖥️" end
    return "🖥️"
end

table.insert(connectionsToDisconnect, RunService.RenderStepped:Connect(function()
    espFolder:ClearAllChildren()
    if not settingsTable["ESP"] and not settingsTable["NameTags"] and not settingsTable["Tracers"] then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and isValidTarget(p.Character) then
            local hrp = p.Character.HumanoidRootPart
            local head = p.Character:FindFirstChild("Head")
            local pos, onScreen = camera:WorldToViewportPoint(hrp.Position)
            if onScreen then
                if settingsTable["ESP"] then
                    local box = Instance.new("Frame")
                    box.Size = UDim2.new(0, 40, 0, 60)
                    box.Position = UDim2.new(0, pos.X - 20, 0, pos.Y - 30)
                    box.BackgroundTransparency = 1
                    box.BorderSizePixel = 2
                    box.BorderColor3 = ACCENT
                    box.Parent = espFolder
                end
                if settingsTable["NameTags"] and head then
                    local bb = Instance.new("BillboardGui")
                    bb.Size = UDim2.new(0, 160, 0, 40)
                    bb.StudsOffset = Vector3.new(0, 2.2, 0)
                    bb.AlwaysOnTop = true
                    bb.Adornee = head
                    bb.Parent = espFolder
                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.Font = Enum.Font.GothamBold
                    lbl.Text = p.Name .. " " .. getDeviceEmoji(p)
                    lbl.TextColor3 = TEXT_PRIMARY
                    lbl.TextSize = 13
                    lbl.TextStrokeTransparency = 0.5
                    lbl.Parent = bb
                end
            end
        end
    end
end))

-- ==========================================
-- 6. Speed & Velocity
-- ==========================================
table.insert(connectionsToDisconnect, RunService.Stepped:Connect(function()
    if player.Character then
        local hum = player.Character:FindFirstChild("Humanoid")
        if hum then hum.WalkSpeed = settingsTable["Speed"] and 22 or 16 end
        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
        if hrp and settingsTable["Velocity"] and hrp.AssemblyLinearVelocity.Y < -50 then
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -15, hrp.AssemblyLinearVelocity.Z)
        end
    end
end))

-- ==========================================
-- 7. Proximity Expander (Optimized Event-Based)
-- ==========================================
local function applyPrompt(prompt)
    if prompt:IsA("ProximityPrompt") then
        prompt.MaxActivationDistance = settingsTable["ProximityExpander"] and configValues.ProximityExpandRange or 10
    end
end

local function resetProximityPrompts()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        applyPrompt(obj)
    end
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    applyPrompt(obj)
end

table.insert(connectionsToDisconnect, Workspace.DescendantAdded:Connect(function(obj)
    applyPrompt(obj)
end))

-- ==========================================
-- 8. FPS Uncap (Auto-set to 900)
-- ==========================================
table.insert(connectionsToDisconnect, RunService.RenderStepped:Connect(function()
    if settingsTable["FPS Uncap"] then
        pcall(function()
            if setfpscap then
                setfpscap(configValues.FPSUncapLimit)
            end
        end)
    end
end))

-- ==========================================
-- UI CATEGORY DATA
-- ==========================================
local categoriesContent = {
    Combat = {
        Panel1Items = {
            {
                Name = "Aim Assist",
                Type = "ToggleWithSliders",
                Sliders = {
                    {Name = "Distance (studs)", Min = 1,  Max = 30,  Default = 15,  Key = "AimAssistMaxRange"},
                    {Name = "FOV Radius (px)",  Min = 20, Max = 300, Default = 140, Key = "AimAssistFOV"},
                    {Name = "Smoothness",       Min = 1,  Max = 30,  Default = 10,  Key = "AimAssistSmoothness"},
                },
                Toggles = {},
                OnToggle = function(state) settingsTable["Aim Assist"] = state end
            },
        },
        Panel2Items = {
            {
                Name = "Kill Aura",
                Type = "ToggleWithSliders",
                Sliders = {
                    {Name = "Attack Range (studs)", Min = 5, Max = 20, Default = 14.5, Key = "KillAuraAttackRange"},
                    {Name = "Swing Range (studs)",  Min = 5, Max = 20, Default = 16.5, Key = "KillAuraSwingRange"},
                    {Name = "Fire Rate (s)",        Min = 0, Max = 1,  Default = 0.1,  Key = "KillAuraFireRate"},
                },
                Toggles = {},
                OnToggle = function(state) settingsTable["Kill Aura"] = state end
            },
            {
                Name = "Swing Time",
                Type = "ToggleWithSliders",
                Sliders = {
                    {Name = "Sword Swing Delay", Min = 0, Max = 5, Default = 0, Key = "SwingTimeDelay"},
                },
                Toggles = {},
                OnToggle = function(state) settingsTable["Swing Time"] = state end
            },
            {
                Name = "Fast Consume",
                Type = "ToggleWithSliders",
                Sliders = {
                    {Name = "Consume Delay", Min = 0, Max = 3, Default = 0, Key = "FastConsumeDelay"},
                },
                Toggles = {},
                OnToggle = function(state) settingsTable["Fast Consume"] = state end
            },
        }
    },
    Visuals = {
        Panel1Items = {
            {Name = "ESP",      Type = "Toggle", Sliders = {}, Toggles = {}, OnToggle = function(s) settingsTable["ESP"] = s end},
            {Name = "NameTags", Type = "Toggle", Sliders = {}, Toggles = {}, OnToggle = function(s) settingsTable["NameTags"] = s end},
        },
        Panel2Items = {
            {Name = "Tracers", Type = "Toggle", Sliders = {}, Toggles = {}, OnToggle = function(s) settingsTable["Tracers"] = s end},
        }
    },
    World = {
        Panel1Items = {
            {Name = "Speed", Type = "Toggle", Sliders = {}, Toggles = {}, OnToggle = function(s) settingsTable["Speed"] = s end},
            {
                Name = "ProximityExpander",
                Type = "ToggleWithSliders",
                Sliders = {{Name = "Interact Range", Min = 0, Max = 15, Default = 15, Key = "ProximityExpandRange"}},
                Toggles = {},
                OnToggle = function(s)
                    settingsTable["ProximityExpander"] = s
                    resetProximityPrompts()
                end
            },
        },
        Panel2Items = {
            {Name = "Velocity", Type = "Toggle", Sliders = {}, Toggles = {}, OnToggle = function(s) settingsTable["Velocity"] = s end},
            {
                Name = "FPS Uncap",
                Type = "ToggleWithSliders",
                Sliders = {{Name = "Max FPS", Min = 60, Max = 1000, Default = 900, Key = "FPSUncapLimit"}},
                Toggles = {},
                OnToggle = function(s) settingsTable["FPS Uncap"] = s end
            },
        }
    },
    ["Kit Macro"] = {
        Panel1Items = {
            {
                Name = "KitESP", Type = "Toggle", Sliders = {}, Toggles = {},
                OnToggle = function(s)
                    settingsTable.KitESP = s
                    for _, bb in pairs(kitReference) do if bb then bb.Enabled = s end end
                end
            },
        },
        Panel2Items = {
            {Name = "Auto Kit", Type = "Toggle", Sliders = {}, Toggles = {}, OnToggle = function(s) settingsTable["Auto Kit"] = s end},
        }
    },
    Settings = {
        Panel1Items = {
            {Name = "Uninject Script", Type = "Button", OnClick = function() uninjectScript() end}
        },
        Panel2Items = {}
    }
}

-- ==========================================
-- UI BUILDER
-- ==========================================
local function makeToggle(parent, isOn, onChanged)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 36, 0, 20)
    btn.BackgroundColor3 = isOn and ACCENT or TOGGLE_OFF
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 14, 0, 14)
    circle.Position = isOn and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    circle.BorderSizePixel = 0
    circle.Parent = btn
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

    local state = isOn
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and ACCENT or TOGGLE_OFF
        circle:TweenPosition(
            state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
            Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.12, true
        )
        if onChanged then onChanged(state) end
    end)

    return btn, circle
end

local function populateContainer(container, itemsList)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject") and child.Name ~= "UIListLayout" and child.Name ~= "UIPadding" then
            child:Destroy()
        end
    end

    for _, itemData in ipairs(itemsList) do
        -- Main item row
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 42)
        row.BackgroundColor3 = BG_ITEM
        row.BorderSizePixel = 0
        row.Parent = container
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

        local rowStroke = Instance.new("UIStroke")
        rowStroke.Color = Color3.fromRGB(38, 38, 55)
        rowStroke.Thickness = 1
        rowStroke.Parent = row

        local label = Instance.new("TextLabel")
        label.Position = UDim2.new(0, 12, 0, 0)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamMedium
        label.Text = itemData.Name
        label.TextColor3 = TEXT_PRIMARY
        label.TextSize = 12
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = row

        if itemData.Type == "Button" then
            label.Size = UDim2.new(1, -110, 1, 0)

            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0, 88, 0, 26)
            btn.Position = UDim2.new(1, -96, 0.5, -13)
            btn.BackgroundColor3 = Color3.fromRGB(180, 40, 60)
            btn.Font = Enum.Font.GothamBold
            btn.Text = "Uninject"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextSize = 11
            btn.AutoButtonColor = false
            btn.Parent = row
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
            btn.MouseButton1Click:Connect(function() if itemData.OnClick then itemData.OnClick() end end)

        elseif itemData.Type == "Toggle" then
            label.Size = UDim2.new(1, -60, 1, 0)

            local isOn = settingsTable[itemData.Name]
            if isOn == nil then isOn = false end

            local toggleBtn, _ = makeToggle(row, isOn, function(s)
                if itemData.OnToggle then itemData.OnToggle(s) end
            end)
            toggleBtn.Position = UDim2.new(1, -46, 0.5, -10)

        elseif itemData.Type == "ToggleWithSliders" then
            label.Size = UDim2.new(1, -96, 1, 0)

            local isOn = settingsTable[itemData.Name]
            if isOn == nil then isOn = false end

            local toggleBtn, _ = makeToggle(row, isOn, function(s)
                if itemData.OnToggle then itemData.OnToggle(s) end
            end)
            toggleBtn.Position = UDim2.new(1, -82, 0.5, -10)

            -- Expand button
            local expandBtn = Instance.new("TextButton")
            expandBtn.Size = UDim2.new(0, 24, 0, 24)
            expandBtn.Position = UDim2.new(1, -30, 0.5, -12)
            expandBtn.BackgroundColor3 = BG_ITEM_DARK
            expandBtn.Font = Enum.Font.GothamBold
            expandBtn.Text = "+"
            expandBtn.TextColor3 = ACCENT
            expandBtn.TextSize = 14
            expandBtn.AutoButtonColor = false
            expandBtn.Parent = row
            Instance.new("UICorner", expandBtn).CornerRadius = UDim.new(0, 5)

            -- Expanded section
            local expandFrame = Instance.new("Frame")
            expandFrame.Size = UDim2.new(1, 0, 0, 0)
            expandFrame.BackgroundTransparency = 1
            expandFrame.ClipsDescendants = true
            expandFrame.Parent = container

            local subLayout = Instance.new("UIListLayout")
            subLayout.SortOrder = Enum.SortOrder.LayoutOrder
            subLayout.Padding = UDim.new(0, 4)
            subLayout.Parent = expandFrame

            local subPad = Instance.new("UIPadding")
            subPad.PaddingLeft = UDim.new(0, 4)
            subPad.PaddingRight = UDim.new(0, 4)
            subPad.Parent = expandFrame

            -- Sliders
            for _, sd in ipairs(itemData.Sliders) do
                if configValues[sd.Key] == nil then configValues[sd.Key] = sd.Default end

                local subRow = Instance.new("Frame")
                subRow.Size = UDim2.new(1, 0, 0, 48)
                subRow.BackgroundColor3 = BG_ITEM_DARK
                subRow.BorderSizePixel = 0
                subRow.Parent = expandFrame
                Instance.new("UICorner", subRow).CornerRadius = UDim.new(0, 6)

                local subLabel = Instance.new("TextLabel")
                subLabel.Size = UDim2.new(1, -20, 0, 18)
                subLabel.Position = UDim2.new(0, 10, 0, 6)
                subLabel.BackgroundTransparency = 1
                subLabel.Font = Enum.Font.Gotham
                subLabel.Text = sd.Name .. ":  " .. tostring(configValues[sd.Key])
                subLabel.TextColor3 = TEXT_DIM
                subLabel.TextSize = 11
                subLabel.TextXAlignment = Enum.TextXAlignment.Left
                subLabel.Parent = subRow

                local track = Instance.new("Frame")
                track.Size = UDim2.new(1, -20, 0, 5)
                track.Position = UDim2.new(0, 10, 0, 30)
                track.BackgroundColor3 = Color3.fromRGB(38, 38, 55)
                track.BorderSizePixel = 0
                track.Parent = subRow
                Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

                local initPct = math.clamp((configValues[sd.Key] - sd.Min) / (sd.Max - sd.Min), 0, 1)
                local fill = Instance.new("Frame")
                fill.Size = UDim2.new(initPct, 0, 1, 0)
                fill.BackgroundColor3 = ACCENT
                fill.BorderSizePixel = 0
                fill.Parent = track
                Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

                -- Thumb
                local thumb = Instance.new("Frame")
                thumb.Size = UDim2.new(0, 11, 0, 11)
                thumb.Position = UDim2.new(initPct, -5, 0.5, -5)
                thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                thumb.BorderSizePixel = 0
                thumb.ZIndex = 3
                thumb.Parent = track
                Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

                local hitbox = Instance.new("TextButton")
                hitbox.Size = UDim2.new(1, 16, 1, 16)
                hitbox.Position = UDim2.new(0, -8, 0, -8)
                hitbox.BackgroundTransparency = 1
                hitbox.Text = ""
                hitbox.ZIndex = 4
                hitbox.Parent = track

                local sliding = false
                hitbox.MouseButton1Down:Connect(function() sliding = true end)
                table.insert(connectionsToDisconnect, UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
                end))
                table.insert(connectionsToDisconnect, RunService.RenderStepped:Connect(function()
                    if not sliding then return end
                    local ml = UserInputService:GetMouseLocation()
                    local pct = math.clamp((ml.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                    fill.Size = UDim2.new(pct, 0, 1, 0)
                    thumb.Position = UDim2.new(pct, -5, 0.5, -5)
                    local raw = sd.Min + (sd.Max - sd.Min) * pct
                    local val
                    if sd.Key == "KillAuraAttackRange" or sd.Key == "KillAuraSwingRange" then
                        val = math.floor(raw * 2 + 0.5) / 2
                    elseif sd.Key == "KillAuraFireRate" or sd.Key == "SwingTimeDelay" or sd.Key == "FastConsumeDelay" then
                        val = math.floor(raw * 10 + 0.5) / 10
                    else
                        val = math.floor(raw + 0.5)
                    end
                    configValues[sd.Key] = val
                    subLabel.Text = sd.Name .. ":  " .. tostring(val)
                    if sd.Key == "ProximityExpandRange" then
                        resetProximityPrompts()
                    end
                end))
            end

            -- Sub-toggles
            for _, td in ipairs(itemData.Toggles or {}) do
                local stRow = Instance.new("Frame")
                stRow.Size = UDim2.new(1, 0, 0, 36)
                stRow.BackgroundColor3 = BG_ITEM_DARK
                stRow.BorderSizePixel = 0
                stRow.Parent = expandFrame
                Instance.new("UICorner", stRow).CornerRadius = UDim.new(0, 6)

                local stLabel = Instance.new("TextLabel")
                stLabel.Size = UDim2.new(1, -55, 1, 0)
                stLabel.Position = UDim2.new(0, 10, 0, 0)
                stLabel.BackgroundTransparency = 1
                stLabel.Font = Enum.Font.Gotham
                stLabel.Text = td.Name
                stLabel.TextColor3 = TEXT_DIM
                stLabel.TextSize = 11
                stLabel.TextXAlignment = Enum.TextXAlignment.Left
                stLabel.Parent = stRow

                local stInit = settingsTable[td.Key]
                if stInit == nil then stInit = td.Default end

                local stBtn, _ = makeToggle(stRow, stInit, function(s)
                    settingsTable[td.Key] = s
                end)
                stBtn.Size = UDim2.new(0, 32, 0, 18)
                stBtn.Position = UDim2.new(1, -40, 0.5, -9)
            end

            -- Expand/collapse logic
            local open = false
            expandBtn.MouseButton1Click:Connect(function()
                open = not open
                expandBtn.Text = open and "−" or "+"
                local totalH = 0
                for _, ch in ipairs(expandFrame:GetChildren()) do
                    if ch:IsA("Frame") then totalH = totalH + ch.AbsoluteSize.Y + 4 end
                end
                expandFrame:TweenSize(
                    open and UDim2.new(1, 0, 0, totalH + 4) or UDim2.new(1, 0, 0, 0),
                    Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.18, true
                )
            end)
        end
    end
end

-- ==========================================
-- SIDEBAR CATEGORY BUTTONS
-- ==========================================
local currentCategory = "Combat"

v = nil -- placeholder scope reset
local function createCategoryButton(name, order)
    local isActive = name == currentCategory

    local btn = Instance.new("TextButton")
    btn.Name = name .. "Btn"
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = isActive and BG_ITEM or Color3.fromRGB(0,0,0)
    btn.BackgroundTransparency = isActive and 0 or 1
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamMedium
    btn.Text = name
    btn.TextColor3 = isActive and TEXT_PRIMARY or TEXT_DIM
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.LayoutOrder = order
    btn.Parent = sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    -- Left accent bar for active
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 0, 18)
    bar.Position = UDim2.new(0, 0, 0.5, -9)
    bar.BackgroundColor3 = ACCENT
    bar.BorderSizePixel = 0
    bar.Visible = isActive
    bar.Parent = btn
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    btn.MouseButton1Click:Connect(function()
        currentCategory = name
        for _, child in ipairs(sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                local val = child.Name == name .. "Btn"
                child.BackgroundTransparency = val and 0 or 1
                child.BackgroundColor3 = val and BG_ITEM or Color3.fromRGB(0,0,0)
                child.TextColor3 = val and TEXT_PRIMARY or TEXT_DIM
                local b = child:FindFirstChildOfClass("Frame")
                if b then b.Visible = val end
            end
        end
        local data = categoriesContent[name]
        if data then
            populateContainer(panel1, data.Panel1Items)
            populateContainer(panel2, data.Panel2Items)
        end
    end)
end

local categoriesList = {"Combat", "Visuals", "World", "Kit Macro", "Settings"}
for i, n in ipairs(categoriesList) do createCategoryButton(n, i) end

populateContainer(panel1, categoriesContent["Combat"].Panel1Items)
populateContainer(panel2, categoriesContent["Combat"].Panel2Items)
