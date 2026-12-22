local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("STORM_Panel")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "STORM_Panel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = PlayerGui

local RED = Color3.fromRGB(235, 55, 65)
local WHITE = Color3.fromRGB(245, 247, 250)
local DARK = Color3.fromRGB(18, 19, 23)
local PANEL = Color3.fromRGB(27, 29, 35)
local ROW = Color3.fromRGB(38, 41, 48)
local MUTED = Color3.fromRGB(155, 161, 172)

local function make(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local panel = make("Frame", {
    Name = "Painel", Size = UDim2.fromOffset(285, 330),
    Position = UDim2.new(0.5, -142, 0.5, -165),
    BackgroundColor3 = PANEL, BorderSizePixel = 0
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, panel)
make("UIStroke", {Color = RED, Thickness = 1.2, Transparency = 0.25}, panel)

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = DARK, BorderSizePixel = 0
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, header)
make("Frame", {
    Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12),
    BackgroundColor3 = DARK, BorderSizePixel = 0
}, header)

make("TextLabel", {
    Size = UDim2.new(1, -95, 1, 0), Position = UDim2.fromOffset(15, 0),
    BackgroundTransparency = 1, Text = "S T O R M",
    TextColor3 = RED, Font = Enum.Font.GothamBlack, TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local minimize = make("TextButton", {
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -75, 0, 9),
    BackgroundColor3 = ROW, Text = "—", TextColor3 = WHITE,
    Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = true
}, header)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, minimize)

local close = make("TextButton", {
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -39, 0, 9),
    BackgroundColor3 = ROW, Text = "×", TextColor3 = WHITE,
    Font = Enum.Font.GothamBold, TextSize = 22, AutoButtonColor = true
}, header)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, close)

-- Arrastar o painel pela barra superior
do
    local dragging, dragStart, startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = panel.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local content = make("Frame", {
    Size = UDim2.new(1, -24, 1, -62), Position = UDim2.fromOffset(12, 55),
    BackgroundTransparency = 1
}, panel)

local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    content.Visible = not minimized
    panel.Size = minimized and UDim2.fromOffset(285, 48) or UDim2.fromOffset(285, 330)
    minimize.Text = minimized and "+" or "—"
end)

local function addSection(text, y)
    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(2, y),
        BackgroundTransparency = 1, Text = text, TextColor3 = RED,
        Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, content)
end

local function addToggle(label, description, y, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 43), Position = UDim2.fromOffset(0, y),
        BackgroundColor3 = ROW, BorderSizePixel = 0
    }, content)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    make("TextLabel", {
        Size = UDim2.new(1, -65, 0, 19), Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1, Text = label, TextColor3 = WHITE,
        Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)
    make("TextLabel", {
        Size = UDim2.new(1, -65, 0, 15), Position = UDim2.fromOffset(10, 23),
        BackgroundTransparency = 1, Text = description, TextColor3 = MUTED,
        Font = Enum.Font.Gotham, TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)
    local switch = make("TextButton", {
        Size = UDim2.fromOffset(39, 21), Position = UDim2.new(1, -49, 0.5, -10),
        BackgroundColor3 = Color3.fromRGB(65, 68, 76), Text = "",
        AutoButtonColor = false
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, switch)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(15, 15), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = WHITE, BorderSizePixel = 0
    }, switch)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    local enabled = false
    local function set(value)
        enabled = value
        TweenService:Create(switch, TweenInfo.new(0.16), {
            BackgroundColor3 = enabled and RED or Color3.fromRGB(65, 68, 76)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.16), {
            Position = enabled and UDim2.new(1, -18, 0, 3) or UDim2.fromOffset(3, 3)
        }):Play()
        callback(enabled)
    end
    switch.MouseButton1Click:Connect(function() set(not enabled) end)
    return set
end

local function addSlider(label, y, minValue, maxValue, defaultValue, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 48), Position = UDim2.fromOffset(0, y),
        BackgroundColor3 = ROW, BorderSizePixel = 0
    }, content)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    local valueLabel = make("TextLabel", {
        Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1, Text = label .. ": " .. defaultValue,
        TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)
    local bar = make("TextButton", {
        Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 30),
        BackgroundColor3 = Color3.fromRGB(67, 70, 78), Text = "",
        AutoButtonColor = false
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
    local fill = make("Frame", {
        Size = UDim2.new((defaultValue-minValue)/(maxValue-minValue), 0, 1, 0),
        BackgroundColor3 = RED, BorderSizePixel = 0
    }, bar)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local dragging = false
    local function update(x)
        local alpha = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local value = math.floor(minValue + (maxValue-minValue)*alpha)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        valueLabel.Text = label .. ": " .. value
        callback(value)
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ESP Players
local espEnabled = false
local highlights = {}
local function removeHighlight(player)
    local oldHighlight = highlights[player]
    if oldHighlight then
        oldHighlight:Destroy()
        highlights[player] = nil
    end
end

local function applyHighlight(player)
    if not espEnabled or player == LocalPlayer then return end
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    removeHighlight(player)
    local highlight = Instance.new("Highlight")
    highlight.Name = "STORM_PlayerESP"
    highlight.Adornee = character
    highlight.FillColor = RED
    highlight.FillTransparency = 0.72
    highlight.OutlineColor = RED
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = character
    highlights[player] = highlight
end

local function setESP(value)
    espEnabled = value
    if value then
        for _, player in ipairs(Players:GetPlayers()) do applyHighlight(player) end
    else
        for player in pairs(highlights) do removeHighlight(player) end
    end
end

local connections = {}
table.insert(connections, Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        applyHighlight(player)
    end)
end))
table.insert(connections, Players.PlayerRemoving:Connect(removeHighlight))
for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            applyHighlight(player)
        end)
    end
end

addSection("VISUAL", 0)
addToggle("ESP Players", "Destaca os outros jogadores", 22, setESP)

addSection("MOVIMENTO", 75)
local speedValue = 16
local jumpValue = 50
addSlider("Velocidade", 97, 16, 150, 16, function(value) speedValue = value end)
addSlider("Pulo", 151, 50, 150, 50, function(value) jumpValue = value end)

local originalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    GlobalShadows = Lighting.GlobalShadows,
    FogEnd = Lighting.FogEnd
}
local fullbrightEnabled = false
local function setFullbright(value)
    fullbrightEnabled = value
    if value then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
    else
        for property, original in pairs(originalLighting) do
            Lighting[property] = original
        end
    end
end

addSection("ILUMINAÇÃO", 205)
addToggle("Fullbright", "Deixa o mapa mais iluminado", 227, setFullbright)

local movementConnection = RunService.Heartbeat:Connect(function()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = speedValue
        humanoid.UseJumpPower = true
        humanoid.JumpPower = jumpValue
    end
end)
table.insert(connections, movementConnection)

local function cleanup()
    setESP(false)
    if fullbrightEnabled then setFullbright(false) end
    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    gui:Destroy()
end
close.MouseButton1Click:Connect(cleanup)
