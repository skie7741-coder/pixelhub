--[[
PIXEL HUB V1 - Anime Pixel Legends
For Delta / Roblox mobile

IMPORTANT:
- This is a UI helper, not a verified game-specific automation.
- It only looks for visible GUI buttons whose labels match the configured text.
- If the game changes its UI or uses non-GUI controls, the automation will not work.
- No game RemoteEvents, server calls, or anti-cheat bypasses are included.
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

if not player then
    warn("[PIXEL HUB] LocalPlayer not found.")
    return
end

-- Remove an older copy of this hub.
for _, parent in ipairs({CoreGui, player:FindFirstChildOfClass("PlayerGui")}) do
    if parent then
        local old = parent:FindFirstChild("PixelHubV1")
        if old then old:Destroy() end
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "PixelHubV1"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local ok = pcall(function()
    gui.Parent = CoreGui
end)
if not ok or not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(265, 285)
main.Position = UDim2.new(0.5, -132, 0.32, 0)
main.BackgroundColor3 = Color3.fromRGB(29, 22, 53)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 194, 70)
stroke.Thickness = 2
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -48, 0, 42)
title.Position = UDim2.fromOffset(12, 3)
title.BackgroundTransparency = 1
title.Text = "PIXEL HUB  |  V1"
title.TextColor3 = Color3.fromRGB(255, 220, 115)
title.TextSize = 19
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(32, 30)
minimize.Position = UDim2.new(1, -40, 0, 8)
minimize.BackgroundColor3 = Color3.fromRGB(75, 48, 120)
minimize.Text = "—"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 20
minimize.Font = Enum.Font.GothamBold
minimize.Parent = main
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 7)

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -24, 0, 25)
subtitle.Position = UDim2.fromOffset(12, 43)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Anime Pixel Legends • UI helper"
subtitle.TextColor3 = Color3.fromRGB(190, 185, 210)
subtitle.TextSize = 11
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 30)
status.Position = UDim2.fromOffset(12, 76)
status.BackgroundColor3 = Color3.fromRGB(19, 15, 37)
status.Text = "Status: Ready"
status.TextColor3 = Color3.fromRGB(120, 230, 150)
status.TextSize = 12
status.Font = Enum.Font.GothamSemibold
status.Parent = main
Instance.new("UICorner", status).CornerRadius = UDim.new(0, 7)

local function findButtons(needle)
    local results = {}
    local pg = player:FindFirstChildOfClass("PlayerGui")
    if not pg then return results end

    needle = string.upper(needle)
    for _, obj in ipairs(pg:GetDescendants()) do
        if obj:IsA("TextButton") and obj.Visible then
            local text = string.upper(obj.Text or "")
            if string.find(text, needle, 1, true) then
                table.insert(results, obj)
            end
        end
    end
    return results
end

local function activateMatching(needle)
    local buttons = findButtons(needle)
    local count = 0
    for _, button in ipairs(buttons) do
        if button.Parent and button.Visible and button.Active then
            pcall(function()
                button:Activate()
            end)
            count += 1
        end
    end
    return count
end

local function makeButton(labelText, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -24, 0, 36)
    b.Position = UDim2.fromOffset(12, y)
    b.BackgroundColor3 = Color3.fromRGB(79, 52, 139)
    b.Text = labelText
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.Parent = main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(callback)
    return b
end

local autoUlt = false
local autoUltButton
autoUltButton = makeButton("AUTO ULTIMATE: OFF", 115, function()
    autoUlt = not autoUlt
    autoUltButton.Text = autoUlt and "AUTO ULTIMATE: ON" or "AUTO ULTIMATE: OFF"
    status.Text = autoUlt and "Status: Looking for TAP: ULT!" or "Status: Auto Ultimate stopped"
end)

local autoMode = false
local autoModeButton
autoModeButton = makeButton("AUTO MODE CLICK: OFF", 158, function()
    autoMode = not autoMode
    autoModeButton.Text = autoMode and "AUTO MODE CLICK: ON" or "AUTO MODE CLICK: OFF"
    status.Text = autoMode and "Status: Looking for AUTO button" or "Status: Auto mode click stopped"
end)

local interval = 1
local speedButton
speedButton = makeButton("INTERVAL: 1.0 SEC", 201, function()
    interval = interval == 1 and 2 or (interval == 2 and 0.5 or 1)
    speedButton.Text = "INTERVAL: " .. tostring(interval) .. " SEC"
end)

local closeButton = makeButton("STOP + CLOSE", 244, function()
    autoUlt = false
    autoMode = false
    gui:Destroy()
end)
closeButton.BackgroundColor3 = Color3.fromRGB(150, 54, 65)

task.spawn(function()
    while gui.Parent do
        if autoUlt then
            local count = activateMatching("TAP: ULT")
            if count > 0 then
                status.Text = "Status: Activated " .. tostring(count) .. " Ultimate button(s)"
            else
                status.Text = "Status: No visible TAP: ULT button found"
            end
        end

        if autoMode then
            local count = activateMatching("AUTO")
            if count > 0 then
                status.Text = "Status: Activated matching AUTO button(s)"
            else
                status.Text = "Status: No visible AUTO button found"
            end
        end

        task.wait(interval)
    end
end)

local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, child in ipairs(main:GetChildren()) do
        if child ~= minimize and child ~= title and child ~= stroke then
            if child:IsA("GuiObject") then
                child.Visible = not minimized
            end
        end
    end
    main.Size = minimized and UDim2.fromOffset(265, 45) or UDim2.fromOffset(265, 285)
    minimize.Text = minimized and "+" or "—"
end)

print("[PIXEL HUB] Loaded. Game-specific behavior is not verified.")
