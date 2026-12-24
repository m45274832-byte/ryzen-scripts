-- MTY TAS - Safe GUI rebuild
-- Place this file as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Uses PlayerGui only; no executor APIs, CoreGui access, or remote-event scanning.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("MTY_GUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MTY_GUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local purple = Color3.fromRGB(145, 85, 255)
local panel = Color3.fromRGB(20, 20, 27)
local panel2 = Color3.fromRGB(30, 30, 40)
local textColor = Color3.fromRGB(240, 240, 247)
local muted = Color3.fromRGB(155, 155, 170)
local green = Color3.fromRGB(75, 190, 125)
local red = Color3.fromRGB(205, 85, 95)

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = object
end

local function stroke(object, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or purple
    s.Thickness = thickness or 1
    s.Parent = object
end

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = gui

local root = Instance.new("Frame")
root.Name = "Main"
root.Size = UDim2.fromOffset(680, 460)
root.Position = UDim2.new(0.5, -340, 0.5, -230)
root.BackgroundColor3 = panel
root.BorderSizePixel = 0
root.Parent = gui
corner(root, 12)
stroke(root, purple, 1.5)

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    scale.Scale = math.clamp(math.min(viewport.X / 760, viewport.Y / 540), 0.62, 1)
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 48)
top.BackgroundColor3 = Color3.fromRGB(27, 24, 38)
top.BorderSizePixel = 0
top.Parent = root
corner(top, 12)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(16, 0)
title.Size = UDim2.new(1, -110, 1, 0)
title.Font = Enum.Font.GothamBold
title.Text = "MTY  •  TAS CONTROL"
title.TextColor3 = textColor
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(34, 30)
minimize.Position = UDim2.new(1, -78, 0, 9)
minimize.BackgroundColor3 = panel2
minimize.Text = "—"
minimize.TextColor3 = textColor
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 18
minimize.Parent = top
corner(minimize, 7)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -38, 0, 9)
close.BackgroundColor3 = Color3.fromRGB(75, 35, 45)
close.Text = "×"
close.TextColor3 = textColor
close.Font = Enum.Font.GothamBold
close.TextSize = 20
close.Parent = top
corner(close, 7)

local nav = Instance.new("Frame")
nav.Position = UDim2.fromOffset(12, 60)
nav.Size = UDim2.new(0, 142, 1, -72)
nav.BackgroundTransparency = 1
nav.Parent = root

local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 7)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = nav

local content = Instance.new("ScrollingFrame")
content.Name = "Content"
content.Position = UDim2.fromOffset(166, 60)
content.Size = UDim2.new(1, -178, 1, -72)
content.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
content.BorderSizePixel = 0
content.ScrollBarThickness = 5
content.ScrollBarImageColor3 = purple
content.CanvasSize = UDim2.new()
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = root
corner(content, 9)

local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingTop = UDim.new(0, 12)
contentPadding.PaddingBottom = UDim.new(0, 12)
contentPadding.PaddingLeft = UDim.new(0, 12)
contentPadding.PaddingRight = UDim.new(0, 12)
contentPadding.Parent = content

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 9)
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Parent = content

local pages = {}
local selectedTab

local function makePage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 0, 0)
    page.AutomaticSize = Enum.AutomaticSize.Y
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = content
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 9)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    pages[name] = page
    return page
end

local function showTab(name)
    selectedTab = name
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    for _, child in ipairs(nav:GetChildren()) do
        if child:IsA("TextButton") then
            child.BackgroundColor3 = child.Name == name and purple or panel2
        end
    end
end

local function addTab(name)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, 0, 0, 38)
    button.BackgroundColor3 = panel2
    button.Text = name
    button.TextColor3 = textColor
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 13
    button.Parent = nav
    corner(button, 8)
    button.Activated:Connect(function() showTab(name) end)
    return makePage(name)
end

local function section(page, label)
    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, -4, 0, 26)
    heading.BackgroundTransparency = 1
    heading.Text = label
    heading.TextColor3 = purple
    heading.Font = Enum.Font.GothamBold
    heading.TextSize = 13
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.Parent = page
end

local function addInfo(page, message)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -4, 0, 44)
    label.BackgroundColor3 = panel2
    label.Text = message
    label.TextColor3 = muted
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextWrapped = true
    label.Parent = page
    corner(label, 7)
end

local function addButton(page, label, callback, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -4, 0, 38)
    button.BackgroundColor3 = color or panel2
    button.Text = label
    button.TextColor3 = textColor
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 13
    button.Parent = page
    corner(button, 7)
    button.Activated:Connect(callback)
    return button
end

local function addDisabled(page, label)
    local button = addButton(page, label .. "  •  DISABLED", function()
        -- Deliberately inert: this rebuild does not implement player-targeting actions.
    end, Color3.fromRGB(55, 43, 49))
    button.TextColor3 = Color3.fromRGB(190, 155, 160)
end

local function addToggle(page, label, initial, callback)
    local enabled = initial == true
    local button
    local function refresh()
        button.Text = label .. (enabled and "   [ON]" or "   [OFF]")
        button.BackgroundColor3 = enabled and Color3.fromRGB(40, 75, 62) or panel2
    end
    button = addButton(page, "", function()
        enabled = not enabled
        refresh()
        callback(enabled)
    end)
    refresh()
    return function(value)
        enabled = value == true
        refresh()
        callback(enabled)
    end
end

local movementPage = addTab("Movement")
local tasPage = addTab("TAS Tools")
local combatPage = addTab("Combat")
local settingsPage = addTab("Settings")

section(movementPage, "LOCAL CHARACTER CONTROLS")
addInfo(movementPage, "These controls change your own character locally. Server authority and game rules may override them.")
local speedEnabled = false
local jumpEnabled = false
local speedValue = 24
local jumpValue = 70

local function getHumanoid()
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function applyMovement()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = speedEnabled and speedValue or 16
        humanoid.UseJumpPower = true
        humanoid.JumpPower = jumpEnabled and jumpValue or 50
    end
end

local setSpeedToggle = addToggle(movementPage, "Speed", false, function(value)
    speedEnabled = value
    applyMovement()
end)
local setJumpToggle = addToggle(movementPage, "Jump Power", false, function(value)
    jumpEnabled = value
    applyMovement()
end)
addButton(movementPage, "Reset movement values", function()
    setSpeedToggle(false)
    setJumpToggle(false)
    applyMovement()
end, Color3.fromRGB(65, 55, 85))

section(tasPage, "RUN TIMER")
addInfo(tasPage, "Simple local stopwatch for practice splits. It does not submit data to a server.")
local timerRunning = false
local timerStart = 0
local elapsed = 0
local timerLabel = Instance.new("TextLabel")
timerLabel.Size = UDim2.new(1, -4, 0, 54)
timerLabel.BackgroundColor3 = panel2
timerLabel.Text = "00:00.000"
timerLabel.TextColor3 = textColor
timerLabel.Font = Enum.Font.Code
timerLabel.TextSize = 24
timerLabel.Parent = tasPage
corner(timerLabel, 8)

local timerButton
 timerButton = addButton(tasPage, "Start", function()
    if timerRunning then
        elapsed = elapsed + (os.clock() - timerStart)
        timerRunning = false
        timerButton.Text = "Resume"
    else
        timerStart = os.clock()
        timerRunning = true
        timerButton.Text = "Pause"
    end
end, green)
addButton(tasPage, "Reset timer", function()
    timerRunning = false
    elapsed = 0
    timerButton.Text = "Start"
    timerLabel.Text = "00:00.000"
end)

RunService.RenderStepped:Connect(function()
    if timerRunning then
        local t = elapsed + (os.clock() - timerStart)
        local minutes = math.floor(t / 60)
        local seconds = math.floor(t % 60)
        local millis = math.floor((t % 1) * 1000)
        timerLabel.Text = string.format("%02d:%02d.%03d", minutes, seconds, millis)
    end
end)

section(combatPage, "PLAYER-TARGETING OPTIONS")
addInfo(combatPage, "These entries are retained as visible placeholders. Their actions are intentionally not implemented in this safe GUI rebuild.")
addDisabled(combatPage, "AimBot")
addDisabled(combatPage, "KillAura")
addDisabled(combatPage, "Fling")
addDisabled(combatPage, "WalkFling")

section(settingsPage, "INTERFACE")
addInfo(settingsPage, "The menu is parented to PlayerGui, survives respawns, and scales down for smaller screens.")
addButton(settingsPage, "Restore default movement", function()
    speedEnabled, jumpEnabled = false, false
    applyMovement()
end)
addButton(settingsPage, "Reopen menu", function()
    root.Visible = true
end)

player.CharacterAdded:Connect(function()
    task.wait(0.25)
    applyMovement()
end)

-- Drag window by its title bar; works with mouse and touch.
local dragging = false
local dragInput
local dragStart
local startPosition

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = root.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        root.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local minimized = false
minimize.Activated:Connect(function()
    minimized = not minimized
    nav.Visible = not minimized
    content.Visible = not minimized
    root.Size = minimized and UDim2.fromOffset(680, 48) or UDim2.fromOffset(680, 460)
    minimize.Text = minimized and "+" or "—"
end)

close.Activated:Connect(function()
    root.Visible = false
end)

-- Small floating button restores the menu after closing/minimizing it.
local reopen = Instance.new("TextButton")
reopen.Name = "MTY_Reopen"
reopen.Size = UDim2.fromOffset(52, 42)
reopen.Position = UDim2.new(0, 16, 0.5, -21)
reopen.BackgroundColor3 = purple
reopen.Text = "MTY"
reopen.TextColor3 = Color3.new(1, 1, 1)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 14
reopen.Visible = false
reopen.Parent = gui
corner(reopen, 9)
reopen.Activated:Connect(function()
    root.Visible = true
    minimized = false
    nav.Visible = true
    content.Visible = true
    root.Size = UDim2.fromOffset(680, 460)
    minimize.Text = "—"
    reopen.Visible = false
end)

close.Activated:Connect(function()
    reopen.Visible = true
end)

showTab("Movement")