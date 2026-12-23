-- STORM PANEL | ESP, MOVEMENT, FULLBRIGHT, AUTO HEALTH, DESTINATIONS, PREMIUM UI
-- Mantem a interface simples vermelha. Teste em uma experiencia privada.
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
    Name = "Painel", Size = UDim2.fromOffset(310, 520),
    Position = UDim2.new(0.5, -155, 0.5, -260),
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
    Font = Enum.Font.GothamBold, TextSize = 18
}, header)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, minimize)

local close = make("TextButton", {
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -39, 0, 9),
    BackgroundColor3 = ROW, Text = "×", TextColor3 = WHITE,
    Font = Enum.Font.GothamBold, TextSize = 22
}, header)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, close)

do
    local dragging, dragStart, startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, panel.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

local content = make("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -58), Position = UDim2.fromOffset(10, 53),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = RED,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, panel)
local layout = make("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, content)
make("UIPadding", {PaddingBottom = UDim.new(0, 8)}, content)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
end)

local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    content.Visible = not minimized
    panel.Size = minimized and UDim2.fromOffset(310, 48) or UDim2.fromOffset(310, 520)
    minimize.Text = minimized and "+" or "—"
end)

local function section(text)
    return make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 20), BackgroundTransparency = 1,
        Text = text, TextColor3 = RED, Font = Enum.Font.GothamBold,
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left
    }, content)
end

local function button(text, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1, -4, 0, 34), BackgroundColor3 = ROW,
        BorderSizePixel = 0, Text = text, TextColor3 = WHITE,
        Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = true
    }, content)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function toggle(text, description, callback)
    local row = make("Frame", {Size = UDim2.new(1, -4, 0, 44), BackgroundColor3 = ROW, BorderSizePixel = 0}, content)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    make("TextLabel", {
        Size = UDim2.new(1, -65, 0, 19), Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1, Text = text, TextColor3 = WHITE,
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left
    }, row)
    make("TextLabel", {
        Size = UDim2.new(1, -65, 0, 15), Position = UDim2.fromOffset(10, 23),
        BackgroundTransparency = 1, Text = description, TextColor3 = MUTED,
        Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left
    }, row)
    local switch = make("TextButton", {
        Size = UDim2.fromOffset(39, 21), Position = UDim2.new(1, -49, 0.5, -10),
        BackgroundColor3 = Color3.fromRGB(65, 68, 76), Text = "", AutoButtonColor = false
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, switch)
    local knob = make("Frame", {Size = UDim2.fromOffset(15, 15), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = WHITE, BorderSizePixel = 0}, switch)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    local enabled = false
    local function set(value)
        enabled = value
        TweenService:Create(switch, TweenInfo.new(0.16), {BackgroundColor3 = enabled and RED or Color3.fromRGB(65, 68, 76)}):Play()
        TweenService:Create(knob, TweenInfo.new(0.16), {Position = enabled and UDim2.new(1, -18, 0, 3) or UDim2.fromOffset(3, 3)}):Play()
        callback(enabled)
    end
    switch.MouseButton1Click:Connect(function() set(not enabled) end)
    return set
end

local function slider(text, minValue, maxValue, defaultValue, callback)
    local row = make("Frame", {Size = UDim2.new(1, -4, 0, 48), BackgroundColor3 = ROW, BorderSizePixel = 0}, content)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    local valueLabel = make("TextLabel", {
        Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1, Text = text .. ": " .. defaultValue,
        TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)
    local bar = make("TextButton", {
        Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 30),
        BackgroundColor3 = Color3.fromRGB(67, 70, 78), Text = "", AutoButtonColor = false
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
    local fill = make("Frame", {Size = UDim2.new((defaultValue-minValue)/(maxValue-minValue), 0, 1, 0), BackgroundColor3 = RED, BorderSizePixel = 0}, bar)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local dragging = false
    local function update(x)
        local alpha = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local value = math.floor(minValue + (maxValue-minValue)*alpha)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        valueLabel.Text = text .. ": " .. value
        callback(value)
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; update(input.Position.X) end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

-- ESP
local espEnabled, highlights = false, {}
local function removeHighlight(player)
    if highlights[player] then highlights[player]:Destroy(); highlights[player] = nil end
end
local function applyHighlight(player)
    if not espEnabled or player == LocalPlayer then return end
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    removeHighlight(player)
    local h = Instance.new("Highlight")
    h.Name, h.Adornee = "STORM_PlayerESP", character
    h.FillColor, h.FillTransparency = RED, 0.72
    h.OutlineColor, h.OutlineTransparency = RED, 0
    h.DepthMode, h.Parent = Enum.HighlightDepthMode.AlwaysOnTop, character
    highlights[player] = h
end
local function setESP(value)
    espEnabled = value
    if value then
        for _, p in ipairs(Players:GetPlayers()) do applyHighlight(p) end
    else
        for p in pairs(highlights) do removeHighlight(p) end
    end
end
local connections = {}
table.insert(connections, Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function() task.wait(0.5); applyHighlight(p) end)
end))
table.insert(connections, Players.PlayerRemoving:Connect(removeHighlight))
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then p.CharacterAdded:Connect(function() task.wait(0.5); applyHighlight(p) end) end
end

section("VISUAL")
toggle("ESP Players", "Destaca os outros jogadores", setESP)

-- Player Names: opcao independente para exibir nomes acima da cabeca.
local namesEnabled = false
local nameTags = {}
local function removeNameTag(player)
    local tag = nameTags[player]
    if tag then
        tag:Destroy()
        nameTags[player] = nil
    end
end
local function applyNameTag(player)
    if not namesEnabled or player == LocalPlayer then return end
    local character = player.Character
    if not character then return end
    local adornee = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
    if not adornee then return end
    removeNameTag(player)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "STORM_PlayerName"
    billboard.Adornee = adornee
    billboard.Size = UDim2.fromOffset(180, 28)
    billboard.StudsOffset = Vector3.new(0, 2.6, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 1500
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = player.DisplayName ~= player.Name and (player.DisplayName .. "  (@" .. player.Name .. ")") or player.Name
    label.TextColor3 = RED
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextStrokeTransparency = 0.25
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.Parent = billboard
    billboard.Parent = character
    nameTags[player] = billboard
end
local function setPlayerNames(value)
    namesEnabled = value
    if value then
        for _, player in ipairs(Players:GetPlayers()) do applyNameTag(player) end
    else
        for player in pairs(nameTags) do removeNameTag(player) end
    end
end
toggle("Player Names", "Mostra o nome acima da cabeca", setPlayerNames)

local function watchPlayerNames(player)
    if player == LocalPlayer then return end
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        applyNameTag(player)
    end)
    if player.Character then task.defer(applyNameTag, player) end
end
for _, player in ipairs(Players:GetPlayers()) do watchPlayerNames(player) end
table.insert(connections, Players.PlayerAdded:Connect(watchPlayerNames))
table.insert(connections, Players.PlayerRemoving:Connect(removeNameTag))

section("MOVIMENTO")
local speedValue, jumpValue = 16, 50
slider("Velocidade", 16, 150, 16, function(v) speedValue = v end)
slider("Pulo", 50, 150, 50, function(v) jumpValue = v end)

-- FOV da camera: reaplica depois do controle padrao da camera do Roblox,
-- evitando que o CameraModule sobrescreva o valor do slider a cada frame.
section("CAMERA")
local camera = workspace.CurrentCamera
local originalFOV = camera and camera.FieldOfView or 70
local selectedFOV = math.floor(originalFOV)
local fovBindingName = "STORM_KeepFOV"
slider("FOV", 50, 120, selectedFOV, function(v)
    selectedFOV = v
    local currentCamera = workspace.CurrentCamera
    if currentCamera then currentCamera.FieldOfView = selectedFOV end
end)
RunService:BindToRenderStep(fovBindingName, Enum.RenderPriority.Camera.Value + 1, function()
    local currentCamera = workspace.CurrentCamera
    if currentCamera and math.abs(currentCamera.FieldOfView - selectedFOV) > 0.05 then
        currentCamera.FieldOfView = selectedFOV
    end
end)

-- TPWalk ajustado: somente atravessar partes (Noclip).
-- Nao altera WalkSpeed, nao move o personagem e nao aplica impulso.
local tpwalkEnabled = false
local originalCollision = {}
local noclipConnection

local function setCharacterNoclip(enabled)
    local character = LocalPlayer.Character
    if not character then return end

    if enabled then
        for _, descendant in ipairs(character:GetDescendants()) do
            if descendant:IsA("BasePart") then
                if originalCollision[descendant] == nil then
                    originalCollision[descendant] = descendant.CanCollide
                end
                descendant.CanCollide = false
            end
        end
    else
        for part, wasCollidable in pairs(originalCollision) do
            if part and part.Parent then
                part.CanCollide = wasCollidable
            end
            originalCollision[part] = nil
        end
    end
end

local function setTPWalk(value)
    tpwalkEnabled = value
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end

    if value then
        setCharacterNoclip(true)
        noclipConnection = RunService.Stepped:Connect(function()
            if tpwalkEnabled then setCharacterNoclip(true) end
        end)
    else
        setCharacterNoclip(false)
    end
end

toggle("TPWalk / Noclip", "Atravessa paredes sem aumentar a velocidade", setTPWalk)
table.insert(connections, LocalPlayer.CharacterAdded:Connect(function(character)
    table.clear(originalCollision)
    if tpwalkEnabled then
        task.wait(0.25)
        setCharacterNoclip(true)
    end
end))

local originalLighting = {
    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
    GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd
}
local fullbrightEnabled = false
local function setFullbright(value)
    fullbrightEnabled = value
    if value then
        Lighting.Brightness = 2; Lighting.ClockTime = 14
        Lighting.Ambient = Color3.new(1,1,1); Lighting.OutdoorAmbient = Color3.new(1,1,1)
        Lighting.GlobalShadows = false; Lighting.FogEnd = 100000
    else
        for prop, original in pairs(originalLighting) do Lighting[prop] = original end
    end
end
section("ILUMINAÇÃO")
toggle("Fullbright", "Deixa o mapa mais iluminado", setFullbright)

-- SAFEZONE: plataforma visual local + teleporte manual e Auto Health.
local SAFEZONE_TELEPORT_POS = Vector3.new(949, 373, 463)
local SAFEZONE_PLATFORM_POS = Vector3.new(949, 371, 463)
local safezonePlatform
local function createSafezonePlatform()
    local existing = workspace:FindFirstChild("STORM_Safezone_Platform")
    if existing then existing:Destroy() end

    local platform = Instance.new("Part")
    platform.Name = "STORM_Safezone_Platform"
    platform.Size = Vector3.new(100, 2, 100)
    platform.Position = SAFEZONE_PLATFORM_POS
    platform.Anchored = true
    platform.CanCollide = true
    platform.BrickColor = BrickColor.new("Lavender")
    platform.Material = Enum.Material.SmoothPlastic
    platform.Transparency = 0.3
    platform.Parent = workspace

    local outline = Instance.new("SelectionBox")
    outline.Adornee = platform
    outline.Color3 = RED
    outline.Transparency = 0.35
    outline.LineThickness = 0.08
    outline.Parent = platform

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "PlatformLabel"
    billboard.Size = UDim2.fromOffset(200, 44)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = platform

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "STORM SAFEZONE"
    label.TextColor3 = RED
    label.TextSize = 18
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard
    safezonePlatform = platform
end
createSafezonePlatform()

section("SAFEZONE / AUTO HEALTH")
local safezoneStatus = make("TextLabel", {Size = UDim2.new(1, -4, 0, 20), BackgroundTransparency = 1, Text = "Safezone pronta", TextColor3 = MUTED, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, content)
local healthThreshold = 20
local healthLabel = make("TextLabel", {Size = UDim2.new(1, -4, 0, 20), BackgroundTransparency = 1, Text = "Limite de vida: 20 HP", TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, content)
slider("Limite HP", 5, 100, 20, function(v)
    healthThreshold = v
    healthLabel.Text = "Auto Health: ativa em " .. v .. " HP"
end)
local healthEnabled, lastHealthTeleport = false, 0
local function teleportSafezone()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local ok = pcall(function()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.new(SAFEZONE_TELEPORT_POS)
    end)
    return ok
end
button("TELEPORTE MANUAL • SAFEZONE", teleportSafezone)

-- Move os modelos de armario e bancada para a area da Safezone.
-- A movimentacao e local ao cliente; o servidor pode reposicionar os objetos.
local function moveModelTo(model, position)
    if not model then return false end
    local ok = pcall(function()
        if model:IsA("Model") then
            model:PivotTo(CFrame.new(position))
        elseif model:IsA("BasePart") then
            model.CFrame = CFrame.new(position)
        else
            error("Objeto nao e Model/BasePart")
        end
    end)
    return ok
end

local function moveGunLockerToSafezone()
    local lockers = workspace:FindFirstChild("Lockers")
    local gunLocker = lockers and lockers:FindFirstChild("Gun Locker")
    if not gunLocker then
        safezoneStatus.Text = "Gun Locker nao encontrado em workspace.Lockers"
        return false
    end
    local ok = moveModelTo(gunLocker, Vector3.new(978, 375, 447))
    safezoneStatus.Text = ok and "Gun Locker movido para a Safezone" or "Falha ao mover Gun Locker"
    return ok
end

local function moveWorkbenchToSafezone()
    local furniture = workspace:FindFirstChild("ServerFurniture")
    if not furniture then
        safezoneStatus.Text = "ServerFurniture nao encontrado"
        return false
    end
    local workbench
    for _, child in ipairs(furniture:GetChildren()) do
        if child:IsA("Model") then
            for _, descendant in ipairs(child:GetDescendants()) do
                if descendant:IsA("ProximityPrompt") and descendant.ObjectText == "Workbench" then
                    workbench = child
                    break
                end
            end
        end
        if workbench then break end
    end
    if not workbench then
        safezoneStatus.Text = "Workbench nao encontrado em ServerFurniture"
        return false
    end
    local ok = moveModelTo(workbench, Vector3.new(929, 376, 452))
    safezoneStatus.Text = ok and "Workbench movida para a Safezone" or "Falha ao mover Workbench"
    return ok
end

-- Move os dois objetos automaticamente ao iniciar; tenta novamente caso o mapa
-- ainda esteja carregando/streaming. A alteracao no cliente pode ser revertida pelo servidor.
task.spawn(function()
    local lockerDone, workbenchDone = false, false
    for attempt = 1, 30 do
        if not lockerDone then lockerDone = moveGunLockerToSafezone() end
        if not workbenchDone then workbenchDone = moveWorkbenchToSafezone() end
        if lockerDone and workbenchDone then
            safezoneStatus.Text = "Safezone pronta: armario e bancada posicionados"
            break
        end
        task.wait(1)
    end
    if not lockerDone or not workbenchDone then
        safezoneStatus.Text = "Safezone pronta; um ou mais objetos nao foram encontrados"
    end
end)

toggle("Auto Health", "Vai para Safezone quando HP ficar baixo", function(v)
    healthEnabled = v
    lastHealthTeleport = 0
end)

-- Invisibilidade visual local: oculta o proprio avatar somente neste cliente.
-- Nao altera a visibilidade replicada para outros jogadores.
section("INVISIBILIDADE")
local invisibilityEnabled = false
local savedLocalTransparency = {}
local function applyLocalInvisibility(character, enabled)
    if not character then return end
    if enabled then
        for _, obj in ipairs(character:GetDescendants()) do
            if obj:IsA("BasePart") then
                if savedLocalTransparency[obj] == nil then
                    savedLocalTransparency[obj] = obj.LocalTransparencyModifier
                end
                obj.LocalTransparencyModifier = 1
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                if savedLocalTransparency[obj] == nil then
                    savedLocalTransparency[obj] = obj.Transparency
                end
                obj.Transparency = 1
            end
        end
    else
        for obj, original in pairs(savedLocalTransparency) do
            if obj and obj.Parent then
                pcall(function()
                    if obj:IsA("BasePart") then
                        obj.LocalTransparencyModifier = original
                    elseif obj:IsA("Decal") or obj:IsA("Texture") then
                        obj.Transparency = original
                    end
                end)
            end
        end
        table.clear(savedLocalTransparency)
    end
end

toggle("Invisibilidade (local)", "Oculta seu avatar apenas na sua tela", function(value)
    invisibilityEnabled = value
    applyLocalInvisibility(LocalPlayer.Character, value)
end)

local characterAddedConnection = LocalPlayer.CharacterAdded:Connect(function(character)
    table.clear(savedLocalTransparency)
    if invisibilityEnabled then
        task.wait(0.25)
        applyLocalInvisibility(character, true)
    end
end)
table.insert(connections, characterAddedConnection)

-- SELECT DESTINATION: procura os objetos no mapa e teleporta diretamente ao clicar.
section("SELECT DESTINATION")
local status = make("TextLabel", {Size = UDim2.new(1, -4, 0, 22), BackgroundTransparency = 1, Text = "Selecione um destino", TextColor3 = MUTED, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, content)
local function findObject(name)
    local target = name:lower()
    local function valid(obj)
        return obj and (obj:IsA("BasePart") or obj:IsA("Model"))
    end

    -- Prioriza os nos de landmark do mapa; evita selecionar decoracao/loja
    -- com "jewelry" no nome que nao seja o ponto de teleporte.
    local landmarks = workspace:FindFirstChild("LandmarkNodes", true)
    local nodes = landmarks and landmarks:FindFirstChild("Nodes")
    if nodes then
        for _, candidateName in ipairs({name, name .. "-"}) do
            local candidate = nodes:FindFirstChild(candidateName)
            if valid(candidate) then return candidate end
        end
        for _, obj in ipairs(nodes:GetDescendants()) do
            local n = obj.Name:lower()
            if valid(obj) and (n == target or n == target .. "-") then
                return obj
            end
        end
    end

    -- Fallback exato global; deliberadamente nao usa busca por substring.
    for _, obj in ipairs(workspace:GetDescendants()) do
        if valid(obj) and (obj.Name:lower() == target or obj.Name:lower() == target .. "-") then
            return obj
        end
    end
    return nil
end
-- Procura o balcão especifico dentro da pasta BlackMarket, sem confundir
-- a pasta/estrutura inteira com o ponto de destino.
local function findBlackMarketDesk()
    local folder = workspace:FindFirstChild("BlackMarket")
    if not folder then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Folder") and obj.Name:lower() == "blackmarket" then
                folder = obj
                break
            end
        end
    end
    if not folder then return nil end

    local exactDesk = folder:FindFirstChild("Desk")
    if exactDesk and (exactDesk:IsA("BasePart") or exactDesk:IsA("Model")) then
        return exactDesk
    end

    -- Prioriza Models com nome Desk antes de procurar Parts.
    for _, obj in ipairs(folder:GetDescendants()) do
        if obj:IsA("Model") and obj.Name:lower() == "desk" then return obj end
    end
    for _, obj in ipairs(folder:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower() == "desk" then return obj end
    end
    -- Alguns mapas nomeiam o objeto como BlackMarketDesk.
    for _, obj in ipairs(folder:GetDescendants()) do
        local n = obj.Name:lower():gsub("[^%w]", "")
        if (obj:IsA("Model") or obj:IsA("BasePart")) and n == "blackmarketdesk" then
            return obj
        end
    end
    return nil
end

local function teleportToObject(label, names)
    local target
    if label == "BLACK MARKET" then
        target = findBlackMarketDesk()
    else
        for _, name in ipairs(names) do target = findObject(name); if target then break end end
    end
    if not target then status.Text = label .. ": destino nao encontrado"; return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then status.Text = "Personagem nao encontrado"; return end

    local targetCFrame
    if target:IsA("BasePart") then
        targetCFrame = target.CFrame
    elseif target:IsA("Model") then
        targetCFrame = target:GetPivot()
    end
    if not targetCFrame then status.Text = label .. ": ponto de destino invalido"; return end
    root.CFrame = targetCFrame + Vector3.new(0, 5, 0)
    status.Text = "Destino: " .. label
end
local destinations = {
    {"ARMORY", {"armory1", "armory"}},
    {"JEWELRY", {"jewelry", "jewelrystore"}},
    {"MILITARY", {"militarybase", "military"}},
    {"BLACK MARKET", {}},
    {"BANK NODE", {"banknode", "bank"}},
    {"POLICE STATION", {"policestation", "police"}}
}
for _, item in ipairs(destinations) do
    local label, names = item[1], item[2]
    button(label, function() teleportToObject(label, names) end)
end

-- Premium UI Free: mantém o carregamento sob ação explícita do usuário.
-- PROXIMITY PROMPT: reduz o HoldDuration local para zero, inclusive em prompts novos.
-- O servidor ainda pode validar a interacao e manter requisitos proprios.
section("INTERAÇÃO")
local instantPromptsEnabled = false
local originalPromptDurations = {}
local function applyInstantPrompt(prompt)
    if not prompt:IsA("ProximityPrompt") then return end
    if originalPromptDurations[prompt] == nil then
        originalPromptDurations[prompt] = prompt.HoldDuration
    end
    pcall(function() prompt.HoldDuration = 0 end)
end
local function setInstantPrompts(value)
    instantPromptsEnabled = value
    if value then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then applyInstantPrompt(obj) end
        end
    else
        for prompt, originalDuration in pairs(originalPromptDurations) do
            if prompt and prompt.Parent then
                pcall(function() prompt.HoldDuration = originalDuration end)
            end
        end
        table.clear(originalPromptDurations)
    end
end
table.insert(connections, workspace.DescendantAdded:Connect(function(obj)
    if instantPromptsEnabled and obj:IsA("ProximityPrompt") then
        applyInstantPrompt(obj)
    end
end))
toggle("Instant ProximityPrompt", "Remove a espera de segurar (HoldDuration local)", setInstantPrompts)

section("PREMIUM")
button("PREMIUM UI (FREE)", function()
    local ok, err = pcall(function()
        local source = game:HttpGet("https://gist.githubusercontent.com/iltmita/45481282af67a27734ca6d53c72b4bac/raw")
        local fn = loadstring(source)
        assert(type(fn) == "function", "Resposta remota invalida")
        fn()
    end)
    status.Text = ok and "Premium UI iniciada" or ("Falha Premium UI: " .. tostring(err))
end)

local movementConnection = RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = speedValue
        humanoid.UseJumpPower = true
        humanoid.JumpPower = jumpValue


        if healthEnabled and humanoid.Health > 0 and humanoid.Health <= healthThreshold and tick() - lastHealthTeleport > 5 then
            lastHealthTeleport = tick()
            teleportSafezone()
        elseif humanoid.Health > healthThreshold + 5 then
            lastHealthTeleport = 0
        end
    end
end)
table.insert(connections, movementConnection)

local function cleanup()
    setESP(false)
    setPlayerNames(false)
    if fullbrightEnabled then setFullbright(false) end
    healthEnabled = false
    setTPWalk(false)
    setInstantPrompts(false)
    if invisibilityEnabled then applyLocalInvisibility(LocalPlayer.Character, false) end
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    RunService:UnbindFromRenderStep(fovBindingName)
    local currentCamera = workspace.CurrentCamera
    if currentCamera then currentCamera.FieldOfView = originalFOV end
    if safezonePlatform and safezonePlatform.Parent then safezonePlatform:Destroy() end
    gui:Destroy()
end
close.MouseButton1Click:Connect(cleanup)
