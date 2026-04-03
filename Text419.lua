local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local GUI_NAME = "PLAYER_DISTANCE_ESP"

if getgenv().PLAYER_DISTANCE_VISIBLE == nil then
    getgenv().PLAYER_DISTANCE_VISIBLE = false
end

local function getRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function applyDistanceESP(player)
    if player == LocalPlayer then
        return
    end

    local char = player.Character
    if not char then
        return
    end

    local root = getRoot(char)
    if not root then
        return
    end

    local gui = root:FindFirstChild(GUI_NAME)

    if not gui then
        gui = Instance.new("BillboardGui")
        gui.Name = GUI_NAME
        gui.Size = UDim2.new(0, 100, 0, 24)
        gui.StudsOffset = Vector3.new(0, -3, 0) -- abajo, piernas
        gui.AlwaysOnTop = true
        gui.Parent = root

        local label = Instance.new("TextLabel")
        label.Name = "DistanceLabel"
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextSize = 16
        label.TextScaled = false
        label.TextColor3 = Color3.fromRGB(255, 0, 0)
        label.TextStrokeTransparency = 0
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Font = Enum.Font.SourceSansBold
        label.Parent = gui
    end

    gui.Enabled = getgenv().PLAYER_DISTANCE_VISIBLE
end

local function updateAll()
    for _, player in pairs(Players:GetPlayers()) do
        applyDistanceESP(player)
    end
end

-- toggle
getgenv().PLAYER_DISTANCE_VISIBLE = not getgenv().PLAYER_DISTANCE_VISIBLE

updateAll()

if not getgenv().PLAYER_DISTANCE_CONNECTIONS then
    getgenv().PLAYER_DISTANCE_CONNECTIONS = true

    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            applyDistanceESP(player)
        end)
    end)

    for _, player in pairs(Players:GetPlayers()) do
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            applyDistanceESP(player)
        end)
    end

    RunService.RenderStepped:Connect(function()
        local myChar = LocalPlayer.Character
        local myRoot = getRoot(myChar)
        if not myRoot then
            return
        end

        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local root = getRoot(player.Character)
                if root then
                    local gui = root:FindFirstChild(GUI_NAME)
                    if gui then
                        local label = gui:FindFirstChild("DistanceLabel")
                        if label then
                            local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                            label.Text = dist .. "M"
                        end

                        gui.Enabled = getgenv().PLAYER_DISTANCE_VISIBLE
                    end
                end
            end
        end
    end)
end
