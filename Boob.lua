-- LocalScript trong StarterPlayerScripts

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Biến lưu size vú
local boobScale = 1.0

-- Tạo vú
local function createBoobs(char)
    -- Xoá vú cũ nếu có
    if char:FindFirstChild("BoobL") then char.BoobL:Destroy() end
    if char:FindFirstChild("BoobR") then char.BoobR:Destroy() end

    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end

    local function makeBoob(name, offset)
        local boob = Instance.new("Part")
        boob.Name = name
        boob.Shape = Enum.PartType.Ball
        boob.Size = Vector3.new(1,1,1) * boobScale
        boob.Material = Enum.Material.SmoothPlastic
        boob.Color = Color3.fromRGB(255,200,200)
        boob.Anchored = false
        boob.CanCollide = false
        boob.Massless = true
        boob.Parent = char

        local weld = Instance.new("WeldConstraint")
        weld.Part0 = torso
        weld.Part1 = boob
        weld.Parent = boob

        boob.CFrame = torso.CFrame * CFrame.new(offset)
    end

    makeBoob("BoobL", Vector3.new(-0.5,0.5,-0.6))
    makeBoob("BoobR", Vector3.new(0.5,0.5,-0.6))
end

-- Cập nhật size vú
local function updateBoobSize(char)
    if char:FindFirstChild("BoobL") then
        char.BoobL.Size = Vector3.new(1,1,1) * boobScale
    end
    if char:FindFirstChild("BoobR") then
        char.BoobR.Size = Vector3.new(1,1,1) * boobScale
    end
end

-- GUI để chỉnh size
local function createGUI()
    local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
    gui.Name = "BoobGUI"

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0,200,0,100)
    frame.Position = UDim2.new(0.5,-100,0.8,0)
    frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.new(0,80,0,40)
    plus.Position = UDim2.new(0,10,0,30)
    plus.Text = "+"

    local minus = Instance.new("TextButton")
    minus.Size = UDim2.new(0,80,0,40)
    minus.Position = UDim2.new(0,110,0,30)
    minus.Text = "-"

    plus.Parent = frame
    minus.Parent = frame

    plus.MouseButton1Click:Connect(function()
        boobScale = boobScale + 0.1
        if player.Character then updateBoobSize(player.Character) end
    end)

    minus.MouseButton1Click:Connect(function()
        boobScale = math.max(0.2, boobScale - 0.1)
        if player.Character then updateBoobSize(player.Character) end
    end)
end

-- Khi nhân vật spawn
local function onCharacterAdded(char)
    char:WaitForChild("Humanoid")
    createBoobs(char)

    -- Khi mặc skin mới
    char:WaitForChild("Humanoid").CharacterAppearanceLoaded:Connect(function()
        createBoobs(char)
        updateBoobSize(char)
    end)
end

player.CharacterAdded:Connect(onCharacterAdded)

if player.Character then
    onCharacterAdded(player.Character)
end

-- Tạo GUI menu
createGUI()
