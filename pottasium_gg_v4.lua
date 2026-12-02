--[[
POTASSIUM HUB
Roblox Studio LocalScript
Place in: StarterPlayer > StarterPlayerScripts

A mobile-friendly black/purple hub UI combining:
- Matcha-inspired flick settings (configuration only)
- Axis-inspired combat settings (configuration only)
- Sleepy-inspired MP3 player
- Visual, movement, and settings panels

This is a UI/configuration starter for your own Roblox experience.
It does not inject into other games or automate combat.
For audio, enter an audio asset ID that your experience is permitted to use.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("PotassiumHub")
if oldGui then
    oldGui:Destroy()
end

local COLORS = {
    Background = Color3.fromRGB(12, 12, 14),
    Panel = Color3.fromRGB(25, 25, 28),
    Panel2 = Color3.fromRGB(38, 38, 42),
    Purple = Color3.fromRGB(220, 220, 225),
    PurpleDark = Color3.fromRGB(55, 55, 60),
    Text = Color3.fromRGB(248, 248, 250),
    Muted = Color3.fromRGB(165, 165, 172),
    Green = Color3.fromRGB(102, 220, 160),
    Red = Color3.fromRGB(240, 105, 125),
}

local gui = Instance.new("ScreenGui")
gui.Name = "pottasium.gg"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 50
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(560, 410)
main.Position = UDim2.new(0.5, -280, 0.5, -205)
main.BackgroundColor3 = COLORS.Background
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = COLORS.PurpleDark
mainStroke.Thickness = 1.5
mainStroke.Parent = main

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = main

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    if viewport.X < 620 then
        scale.Scale = math.clamp((viewport.X - 24) / 560, 0.55, 0.95)
    else
        scale.Scale = 1
    end
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 58)
top.BackgroundColor3 = COLORS.Panel
top.BorderSizePixel = 0
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(18, 7)
title.Size = UDim2.new(1, -90, 0, 27)
title.Font = Enum.Font.GothamBold
title.Text = "pottasium.gg"
title.TextColor3 = COLORS.Text
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(19, 33)
subtitle.Size = UDim2.new(1, -100, 0, 16)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "MATCHA  •  AXIS  •  SLEEPY  |  V4"
subtitle.TextColor3 = COLORS.Muted
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = top

local launcher -- forward declaration used by the close button callback

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(34, 32)
close.Position = UDim2.new(1, -47, 0, 13)
close.BackgroundColor3 = Color3.fromRGB(62, 34, 72)
close.Text = "×"
close.TextColor3 = COLORS.Text
close.TextSize = 23
close.Font = Enum.Font.GothamBold
close.BorderSizePixel = 0
close.Parent = top
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 9)
close.MouseButton1Click:Connect(function()
    main.Visible = false
    launcher.Visible = true
end)

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(12, 70)
sidebar.Size = UDim2.fromOffset(142, 326)
sidebar.BackgroundColor3 = COLORS.Panel
sidebar.BorderSizePixel = 0
sidebar.Parent = main
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 11)

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 7)
sideLayout.SortOrder = Enum.SortOrder.LayoutOrder
sideLayout.Parent = sidebar

local sidePadding = Instance.new("UIPadding")
sidePadding.PaddingTop = UDim.new(0, 10)
sidePadding.PaddingLeft = UDim.new(0, 9)
sidePadding.PaddingRight = UDim.new(0, 9)
sidePadding.Parent = sidebar

local content = Instance.new("ScrollingFrame")
content.Position = UDim2.fromOffset(166, 70)
content.Size = UDim2.new(1, -178, 1, -84)
content.BackgroundColor3 = COLORS.Panel
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.ScrollBarImageColor3 = COLORS.Purple
content.CanvasSize = UDim2.new()
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = main
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 11)

local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingTop = UDim.new(0, 13)
contentPadding.PaddingLeft = UDim.new(0, 13)
contentPadding.PaddingRight = UDim.new(0, 13)
contentPadding.PaddingBottom = UDim.new(0, 13)
contentPadding.Parent = content

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 9)
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Parent = content

local pages = {}
local currentPage

local function makePage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.BackgroundTransparency = 1
    page.Size = UDim2.new(1, 0, 0, 0)
    page.AutomaticSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = content
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 9)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    pages[name] = page
    return page
end

local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = (pageName == name)
    end
    currentPage = name
    for _, child in ipairs(sidebar:GetChildren()) do
        if child:IsA("TextButton") then
            child.BackgroundColor3 = child.Name == name and COLORS.PurpleDark or COLORS.Panel2
        end
    end
end

local function section(parent, text)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, 24)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = COLORS.Purple
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function row(parent, height)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, height or 38)
    frame.BackgroundColor3 = COLORS.Panel2
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    return frame
end

local function addLabel(parent, text, x, width)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(x or 10, 0)
    label.Size = UDim2.new(1, -(x or 10) - (width or 80), 1, 0)
    label.Font = Enum.Font.Gotham
    label.Text = text
    label.TextColor3 = COLORS.Text
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function addToggle(parent, text, defaultValue)
    local holder = row(parent)
    addLabel(holder, text, 10, 58)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(48, 24)
    button.Position = UDim2.new(1, -58, 0.5, -12)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    button.Parent = holder
    Instance.new("UICorner", button).CornerRadius = UDim.new(1, 0)
    local enabled = defaultValue == true
    local function refresh()
        button.Text = enabled and "ON" or "OFF"
        button.BackgroundColor3 = enabled and COLORS.Purple or Color3.fromRGB(65, 59, 76)
        button.TextColor3 = COLORS.Text
    end
    refresh()
    button.MouseButton1Click:Connect(function()
        enabled = not enabled
        refresh()
    end)
    return function() return enabled end
end

local function addValue(parent, text, defaultText, callback)
    local holder = row(parent)
    addLabel(holder, text, 10, 120)
    local box = Instance.new("TextBox")
    box.Size = UDim2.fromOffset(112, 25)
    box.Position = UDim2.new(1, -122, 0.5, -12)
    box.BackgroundColor3 = COLORS.Background
    box.BorderSizePixel = 0
    box.Font = Enum.Font.Gotham
    box.Text = defaultText or ""
    box.PlaceholderText = "Enter value"
    box.TextColor3 = COLORS.Text
    box.PlaceholderColor3 = COLORS.Muted
    box.TextSize = 11
    box.ClearTextOnFocus = false
    box.Parent = holder
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    if callback then
        box.FocusLost:Connect(function(enterPressed)
            callback(box.Text, enterPressed)
        end)
    end
    return box
end

local function addAction(parent, text, callback)
    local holder = row(parent, 40)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -12, 1, -8)
    button.Position = UDim2.fromOffset(6, 4)
    button.BackgroundColor3 = COLORS.PurpleDark
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.TextColor3 = COLORS.Text
    button.TextSize = 12
    button.Parent = holder
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    button.MouseButton1Click:Connect(callback)
    return button
end

local function addNote(parent, text)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, 38)
    label.Font = Enum.Font.Gotham
    label.Text = text
    label.TextWrapped = true
    label.TextColor3 = COLORS.Muted
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
end

local combat = makePage("Combat")
section(combat, "AXIS HUB  /  COMBAT CONFIG")
addNote(combat, "Settings panel only. These values do not aim, lock onto players, or automate attacks.")
addToggle(combat, "Combat panel enabled", false)
addValue(combat, "FOV display size", "120")
addValue(combat, "Smoothing", "5")
addValue(combat, "Target priority", "Closest")
addValue(combat, "Target selection", "Crosshair")
section(combat, "MATCHA HUB  /  FLICK SETTINGS")
addToggle(combat, "Flick settings panel", false)
addValue(combat, "Flick sensitivity", "1.0")
addValue(combat, "Flick delay (ms)", "100")
addValue(combat, "Flick priority", "Closest")
addNote(combat, "Flickbot execution is intentionally not included. Use these as saved UI preferences for a legitimate feature in your own game.")

local visuals = makePage("Visuals")
section(visuals, "VISUAL OPTIONS")
addToggle(visuals, "ESP display setting", false)
addToggle(visuals, "Tracer display setting", false)
addToggle(visuals, "Health display setting", false)
addToggle(visuals, "Distance display setting", false)
addToggle(visuals, "Show player names", true)
addNote(visuals, "These are interface preferences. Connect them only to visual systems in an experience you own or are authorized to edit.")

local movement = makePage("Movement")
section(movement, "MOVEMENT OPTIONS")
addToggle(movement, "Movement panel enabled", false)
addValue(movement, "Walk speed preference", "16")
addValue(movement, "Jump power preference", "50")
addToggle(movement, "Performance mode preference", false)
addNote(movement, "The values are preferences only; this starter does not modify movement in someone else's game.")

local music = makePage("Music")
section(music, "SLEEPY HUB  /  MP3 PLAYER")
addNote(music, "Enter an audio asset ID that you own or have permission to use in your Roblox experience.")
local sound = Instance.new("Sound")
sound.Name = "PotassiumHubMusic"
sound.Volume = 0.5
sound.Looped = false
sound.Parent = gui

local assetBox = addValue(music, "Audio asset ID", "")
local volumeBox = addValue(music, "Volume (0-1)", "0.5")
volumeBox.FocusLost:Connect(function()
    local value = tonumber(volumeBox.Text)
    if value then
        sound.Volume = math.clamp(value, 0, 1)
        volumeBox.Text = tostring(sound.Volume)
    end
end)

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Size = UDim2.new(1, 0, 0, 22)
status.Font = Enum.Font.Gotham
status.Text = "Player ready"
status.TextColor3 = COLORS.Muted
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = music

local function setStatus(message)
    status.Text = message
end

addAction(music, "PLAY", function()
    local id = assetBox.Text:match("%d+")
    if not id then
        setStatus("Enter a valid numeric audio asset ID.")
        return
    end
    sound:Stop()
    sound.SoundId = "rbxassetid://" .. id
    setStatus("Loading audio...")
    sound:Play()
    task.spawn(function()
        local ok = pcall(function()
            sound.Loaded:Wait()
        end)
        if ok and sound.IsPlaying then
            setStatus("Playing")
        elseif not sound.IsPlaying then
            setStatus("Could not play. Check permissions and asset ID.")
        end
    end)
end)

addAction(music, "PAUSE", function()
    if sound.IsPlaying then
        sound:Pause()
        setStatus("Paused")
    else
        setStatus("Nothing is playing.")
    end
end)

addAction(music, "RESUME", function()
    if sound.SoundId ~= "" then
        sound:Resume()
        setStatus("Resumed")
    else
        setStatus("Choose an audio asset first.")
    end
end)

addAction(music, "STOP", function()
    sound:Stop()
    setStatus("Stopped")
end)

local settings = makePage("Settings")
section(settings, "HUB SETTINGS")
addToggle(settings, "Compact UI preference", false)
addToggle(settings, "Low effects preference", false)
addAction(settings, "RESET UI SIZE", function()
    scale.Scale = 1
    updateScale()
end)
addAction(settings, "CLOSE HUB", function()
    gui:Destroy()
end)
addNote(settings, "Preferences in this starter are session-only. Add DataStore saving in your own game if you want persistence.")

local tabs = {
    {"Combat", "COMBAT"},
    {"Visuals", "VISUALS"},
    {"Movement", "MOVEMENT"},
    {"Music", "MP3 PLAYER"},
    {"Settings", "SETTINGS"},
}

for index, tabInfo in ipairs(tabs) do
    local pageName, labelText = tabInfo[1], tabInfo[2]
    local button = Instance.new("TextButton")
    button.Name = pageName
    button.LayoutOrder = index
    button.Size = UDim2.new(1, 0, 0, 42)
    button.BackgroundColor3 = COLORS.Panel2
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.Text = labelText
    button.TextColor3 = COLORS.Text
    button.TextSize = 11
    button.Parent = sidebar
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    button.MouseButton1Click:Connect(function()
        showPage(pageName)
    end)
end

showPage("Combat")

-- Side toggle button. Keep this visible when the main window is closed.
-- Upload pottasium_gg_logo.png to Roblox as an image/decal, then paste
-- its numeric asset ID below. Until then, the launcher displays the "P" mark.
local LOGO_IMAGE = "rbxassetid://0" -- Replace 0 with your uploaded Roblox image asset ID.

launcher = Instance.new("ImageButton")
launcher.Name = "PottasiumGGToggle"
launcher.Size = UDim2.fromOffset(58, 58)
launcher.Position = UDim2.new(0, 14, 0.5, -29)
launcher.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
launcher.BorderSizePixel = 0
launcher.AutoButtonColor = true
launcher.Image = ""
launcher.Parent = gui
Instance.new("UICorner", launcher).CornerRadius = UDim.new(0, 14)

local launcherStroke = Instance.new("UIStroke")
launcherStroke.Color = Color3.fromRGB(25, 25, 25)
launcherStroke.Thickness = 2
launcherStroke.Parent = launcher

local launcherLogo = Instance.new("ImageLabel")
launcherLogo.Name = "Logo"
launcherLogo.BackgroundTransparency = 1
launcherLogo.Size = UDim2.new(1, -8, 1, -8)
launcherLogo.Position = UDim2.fromOffset(4, 4)
launcherLogo.ScaleType = Enum.ScaleType.Fit
launcherLogo.Image = LOGO_IMAGE
launcherLogo.Parent = launcher

local launcherFallback = Instance.new("TextLabel")
launcherFallback.Name = "FallbackMark"
launcherFallback.BackgroundTransparency = 1
launcherFallback.Size = UDim2.fromScale(1, 1)
launcherFallback.Font = Enum.Font.GothamBlack
launcherFallback.Text = "</>"
launcherFallback.TextColor3 = Color3.fromRGB(22, 22, 22)
launcherFallback.TextSize = 20
launcherFallback.Parent = launcher
if LOGO_IMAGE ~= "rbxassetid://0" then
    launcherFallback.Visible = false
end

launcher.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- Keep the side launcher available at all times; the X button hides the window.
print("pottasium.gg V4 UI loaded successfully.")


