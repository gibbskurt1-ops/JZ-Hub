-- JZ HUB • 桜 — Safe UI Edition
-- Put this LocalScript in StarterPlayer > StarterPlayerScripts
-- Toggle UI: T, H, or LeftControl
-- This edition preserves the JZ Hub look and sections but does not alter
-- movement, gravity, hitboxes, tackle reach, or other players.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("JZHubUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "JZHubUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local C = {
    bg = Color3.fromRGB(18, 18, 22),
    header = Color3.fromRGB(28, 22, 28),
    row = Color3.fromRGB(26, 26, 32),
    input = Color3.fromRGB(36, 36, 44),
    on = Color3.fromRGB(219, 68, 103),
    off = Color3.fromRGB(55, 50, 60),
    accent = Color3.fromRGB(240, 128, 158),
    text = Color3.fromRGB(235, 235, 240),
    dim = Color3.fromRGB(150, 140, 155),
}

local function corner(obj, radius)
    local x = Instance.new("UICorner")
    x.CornerRadius = UDim.new(0, radius or 8)
    x.Parent = obj
end

local function outline(obj, color, thickness)
    local x = Instance.new("UIStroke")
    x.Color = color or Color3.fromRGB(120, 40, 65)
    x.Thickness = thickness or 1
    x.Parent = obj
end

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(310, 520)
panel.Position = UDim2.new(0.5, -155, 0.5, -260)
panel.BackgroundColor3 = C.bg
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Parent = gui
corner(panel, 12)
outline(panel, Color3.fromRGB(180, 50, 90), 1.5)

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 54)
titleBar.BackgroundColor3 = C.header
titleBar.BorderSizePixel = 0
titleBar.ZIndex = 5
titleBar.Parent = panel
corner(titleBar, 12)
outline(titleBar, Color3.fromRGB(60, 30, 45), 1)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -100, 0, 26)
title.Position = UDim2.fromOffset(16, 6)
title.BackgroundTransparency = 1
title.Text = "🌸 JZ HUB • 桜"
title.TextColor3 = C.accent
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 6
title.Parent = titleBar

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -100, 0, 16)
subtitle.Position = UDim2.fromOffset(16, 30)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Field & Movement Dashboard"
subtitle.TextColor3 = C.dim
subtitle.TextSize = 11
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.ZIndex = 6
subtitle.Parent = titleBar

local keyBadge = Instance.new("TextLabel")
keyBadge.Size = UDim2.fromOffset(110, 22)
keyBadge.Position = UDim2.new(1, -118, 0.5, -11)
keyBadge.BackgroundColor3 = Color3.fromRGB(45, 30, 40)
keyBadge.Text = "T / H: HIDE"
keyBadge.TextColor3 = C.accent
keyBadge.TextSize = 10
keyBadge.Font = Enum.Font.GothamBold
keyBadge.ZIndex = 6
keyBadge.Parent = titleBar
corner(keyBadge, 6)
outline(keyBadge, Color3.fromRGB(120, 40, 65), 1)

for _, pos in ipairs({
    UDim2.fromOffset(4, 4),
    UDim2.new(1, -22, 0, 4),
}) do
    local flower = Instance.new("TextLabel")
    flower.Size = UDim2.fromOffset(18, 18)
    flower.Position = pos
    flower.BackgroundTransparency = 1
    flower.Text = "🌸"
    flower.TextSize = 12
    flower.ZIndex = 10
    flower.Parent = panel
end

-- Dragging
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, 0, 1, -58)
list.Position = UDim2.fromOffset(0, 58)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = Color3.fromRGB(180, 50, 90)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Parent = list

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = list

local order = 0
local function nextOrder()
    order += 1
    return order
end

local function section(text)
    local frame = Instance.new("Frame")
    frame.LayoutOrder = nextOrder()
    frame.Size = UDim2.new(1, 0, 0, 22)
    frame.BackgroundTransparency = 1
    frame.Parent = list

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "─── " .. text .. " ───"
    label.TextColor3 = C.accent
    label.TextSize = 11
    label.Font = Enum.Font.GothamBold
    label.Parent = frame
end

local function infoRow(labelText, valueText)
    local row = Instance.new("Frame")
    row.LayoutOrder = nextOrder()
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = C.row
    row.BorderSizePixel = 0
    row.Parent = list
    corner(row, 8)
    outline(row, Color3.fromRGB(45, 40, 50), 1)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.62, -8, 1, 0)
    label.Position = UDim2.fromOffset(12, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.text
    label.TextSize = 12
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local value = Instance.new("TextLabel")
    value.Size = UDim2.new(0.38, -12, 1, 0)
    value.Position = UDim2.new(0.62, 0, 0, 0)
    value.BackgroundTransparency = 1
    value.Text = valueText or "UI ONLY"
    value.TextColor3 = C.dim
    value.TextSize = 10
    value.Font = Enum.Font.GothamBold
    value.TextXAlignment = Enum.TextXAlignment.Right
    value.Parent = row
    return value
end

local function disabledToggle(labelText)
    local row = Instance.new("Frame")
    row.LayoutOrder = nextOrder()
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = C.row
    row.BorderSizePixel = 0
    row.Parent = list
    corner(row, 8)
    outline(row, Color3.fromRGB(45, 40, 50), 1)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.62, -8, 1, 0)
    label.Position = UDim2.fromOffset(12, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.text
    label.TextSize = 12
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local state = Instance.new("TextLabel")
    state.Size = UDim2.fromOffset(76, 24)
    state.Position = UDim2.new(1, -84, 0.5, -12)
    state.BackgroundColor3 = C.off
    state.Text = "DISABLED"
    state.TextColor3 = C.dim
    state.TextSize = 9
    state.Font = Enum.Font.GothamBold
    state.Parent = row
    corner(state, 6)
end

-- Live local-only status card
section("🌸 LIVE FIELD STATUS")
local status = Instance.new("Frame")
status.LayoutOrder = nextOrder()
status.Size = UDim2.new(1, 0, 0, 68)
status.BackgroundColor3 = C.row
status.BorderSizePixel = 0
status.Parent = list
corner(status, 8)
outline(status, Color3.fromRGB(45, 40, 50), 1)

local stateLabel = Instance.new("TextLabel")
stateLabel.Size = UDim2.new(0.5, -10, 0, 32)
stateLabel.Position = UDim2.fromOffset(10, 4)
stateLabel.BackgroundTransparency = 1
stateLabel.Text = "STATE\nChecking..."
stateLabel.TextColor3 = C.text
stateLabel.TextSize = 10
stateLabel.Font = Enum.Font.GothamMedium
stateLabel.TextXAlignment = Enum.TextXAlignment.Left
stateLabel.Parent = status

local characterLabel = Instance.new("TextLabel")
characterLabel.Size = UDim2.new(0.5, -10, 0, 32)
characterLabel.Position = UDim2.new(0.5, 0, 0, 4)
characterLabel.BackgroundTransparency = 1
characterLabel.Text = "CHARACTER\nWaiting..."
characterLabel.TextColor3 = C.text
characterLabel.TextSize = 10
characterLabel.Font = Enum.Font.GothamMedium
characterLabel.TextXAlignment = Enum.TextXAlignment.Right
characterLabel.Parent = status

local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, -20, 0, 24)
note.Position = UDim2.fromOffset(10, 40)
note.BackgroundTransparency = 1
note.Text = "SAFE UI BUILD • NO GAMEPLAY MODIFICATIONS"
note.TextColor3 = C.accent
note.TextSize = 9
note.Font = Enum.Font.GothamBold
note.TextXAlignment = Enum.TextXAlignment.Center
note.Parent = status

section("🌸 STICKY HEAD & BOOST [RB]")
disabledToggle("Sticky Toggle")
infoRow("Pull Strength", "UI ONLY")
infoRow("Stickiness", "UI ONLY")
infoRow("Boost Power", "UI ONLY")

section("🌸 SPEED CONTROLS [LB]")
disabledToggle("Speed Toggle")
infoRow("WalkSpeed", "DEFAULT")

section("🌸 JUMP SPEED CONTROLS")
disabledToggle("Jump Speed Toggle")
infoRow("Jump Multiplier", "DEFAULT")

section("🌸 PROX GRAVITY & JUMP")
disabledToggle("Prox Gravity")
infoRow("Trigger Radius", "UI ONLY")
infoRow("Low Gravity", "DEFAULT")
infoRow("Super Fall Grav", "DEFAULT")

section("🌸 TACKLE REACH")
disabledToggle("Tackle Reach")
infoRow("TR Size", "UI ONLY")
infoRow("TR Trans", "UI ONLY")

section("🌸 HITBOX EXPANSION")
disabledToggle("Hitbox")
infoRow("Hitbox Size", "UI ONLY")

section("🌸 HUB SETTINGS")
infoRow("Toggle UI", "T / H / CTRL")
infoRow("Build", "SAFE UI EDITION")

local function updateStatus()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        stateLabel.Text = "STATE\nWaiting..."
        characterLabel.Text = "CHARACTER\nNot spawned"
        return
    end

    local airborne = humanoid.FloorMaterial == Enum.Material.Air
    stateLabel.Text = airborne and "STATE\nAirborne ✈️" or "STATE\nGrounded"
    stateLabel.TextColor3 = airborne and C.accent or C.text
    characterLabel.Text = "CHARACTER\nReady"
end

player.CharacterAdded:Connect(function()
    task.wait(0.25)
    updateStatus()
end)
updateStatus()

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    local key = input.KeyCode
    if key == Enum.KeyCode.T or key == Enum.KeyCode.H or key == Enum.KeyCode.LeftControl then
        panel.Visible = not panel.Visible
    end
end)
