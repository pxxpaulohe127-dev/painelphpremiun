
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
