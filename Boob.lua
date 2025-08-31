-- LocalScript trong StarterPlayerScripts
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local boobScale = 1.0

-- Lấy texture/mesh của áo nếu có
local function getChestMesh(char)
    for _, acc in pairs(char:GetChildren()) do
        if acc:IsA("Accessory") and acc.Name:lower():find("shirt") or acc.Name:lower():find("top") then
            local handle = acc:FindFirstChild("Handle")
            if handle and handle:FindFirstChildOfClass("SpecialMesh") then
                return handle:FindFirstChildOfClass("SpecialMesh")
            end
        end
    end
    return nil
end

local function createBoobs(char)
    -- Xoá vú cũ
    if char:FindFirstChild("BoobL") then char.BoobL:Destroy() end
    if char:FindFirstChild("BoobR") then char.BoobR:Destroy() end

    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end

    local chestMesh = getChestMesh(char)

    local function makeBoob(name, offset)
        local boob = Instance.new("Part")
        boob.Name = name
        boob.Size = Vector3.new(1,1,1) * boobScale
        boob.Anchored = false
        boob.CanCollide = false
        boob.Massless = true
        boob.Parent = char

        -- Gắn mesh giống áo nếu có
        if chestMesh then
            local mesh = chestMesh:Clone()
            mesh.Parent = boob
        else
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.Sphere
            mesh.Parent = boob
        end

        -- Attachment + AlignPosition
        local attach0 = Instance.new("Attachment", torso)
        attach0.Position = offset

        local attach1 = Instance.new("Attachment", boob)
        attach1.Position = Vector3.new(0,0,0)

        local weld = Instance.new("AlignPosition")
        weld.Attachment0 = attach1
        weld.Attachment1 = attach0
        weld.RigidityEnabled = true
        weld.ReactionForceEnabled = false
        weld.MaxForce = 1e5
        weld.MaxVelocity = math.huge
        weld.Responsiveness = 50
        weld.Parent = boob
    end

    makeBoob("BoobL", Vector3.new(-0.5,0.5,-0.6))
    makeBoob("BoobR", Vector3.new(0.5,0.5,-0.6))
end

local function updateBoobSize(char)
    for _, name in pairs({"BoobL","BoobR"}) do
        local boob = char:FindFirstChild(name)
        if boob then
            boob.Size = Vector3.new(1,1,1) * boobScale
            -- Nếu mesh là sphere, giữ màu da đầu
            if boob:FindFirstChildOfClass("SpecialMesh") and boob:FindFirstChildOfClass("SpecialMesh").MeshType == Enum.MeshType.Sphere then
                boob.Color = char.Head.Color
            end
        end
    end
end

-- GUI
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


local function onCharacterAdded(char)
    char:WaitForChild("Humanoid")
    createBoobs(char)

    char:WaitForChild("Humanoid").CharacterAppearanceLoaded:Connect(function()
        createBoobs(char)
        updateBoobSize(char)
    end)
end

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then onCharacterAdded(player.Character) end
createGUI()
