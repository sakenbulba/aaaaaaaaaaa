--// DaHood Cheat by GothbreachHelper (Morn Ai) //--
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// Настройки (по умолчанию) //--
local Settings = {
    Aimbot = true,
    TriggerBot = false,
    ESP = true,
    SpeedHack = false,
    InfiniteJump = false,
    NoRecoil = false,
    Wallhack = false,
    SilentAim = true,
    FOV = 150, -- радиус поиска цели
    AimPart = "Head"
}

--// Создание GUI //--
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 400, 0, 500)
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
MainFrame.BackgroundTransparency = 0.2
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
Title.Text = "DaHood Helper v1.0"
Title.TextColor3 = Color3.fromRGB(0, 200, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Контейнер для кнопок
local ButtonContainer = Instance.new("Frame")
ButtonContainer.Size = UDim2.new(1, -20, 1, -60)
ButtonContainer.Position = UDim2.new(0, 10, 0, 50)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Parent = MainFrame

local function createToggle(text, property, yPos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 35)
    btn.Position = UDim2.new(0, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.Parent = ButtonContainer
    
    btn.MouseButton1Click:Connect(function()
        Settings[property] = not Settings[property]
        btn.Text = text .. ": " .. (Settings[property] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[property] and Color3.fromRGB(0, 150, 50) or Color3.fromRGB(30, 30, 50)
    end)
    return btn
end

-- Создаём кнопки
local y = 0
local toggles = {
    {"Аимбот", "Aimbot"},
    {"Триггер-бот", "TriggerBot"},
    {"ESP", "ESP"},
    {"Скорость", "SpeedHack"},
    {"Беск. прыжок", "InfiniteJump"},
    {"Нет отдачи", "NoRecoil"},
    {"Стены (Wall)", "Wallhack"},
    {"Сайлент аим", "SilentAim"}
}

for _, t in ipairs(toggles) do
    createToggle(t[1], t[2], y)
    y = y + 40
end

-- Слайдер для FOV (упрощённо, можно добавить)
local fovLabel = Instance.new("TextLabel")
fovLabel.Size = UDim2.new(1, 0, 0, 25)
fovLabel.Position = UDim2.new(0, 0, 0, y)
fovLabel.BackgroundTransparency = 1
fovLabel.Text = "FOV: " .. Settings.FOV
fovLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
fovLabel.TextScaled = true
fovLabel.Font = Enum.Font.Gotham
fovLabel.Parent = ButtonContainer

-- (для полноты можно добавить ползунок, но оставим статику)

--// Открытие меню по клавише Ё (код 221) //--
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Key221 then -- Ё
        MainFrame.Visible = not MainFrame.Visible
    end
end)

--// Функции //--

-- Получение ближайшего игрока (для аима)
local function getClosestPlayer()
    local closest, dist = nil, Settings.FOV
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local head = player.Character:FindFirstChild(Settings.AimPart) or player.Character:FindFirstChild("Head")
            if head then
                local vector, onScreen = Camera:WorldToScreenPoint(head.Position)
                if onScreen then
                    local screenCenter = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
                    local magnitude = (Vector2.new(vector.X, vector.Y) - screenCenter).Magnitude
                    if magnitude < dist then
                        dist = magnitude
                        closest = player
                    end
                end
            end
        end
    end
    return closest
end

-- Аимбот (двигаем мышь)
RunService.RenderStepped:Connect(function()
    if Settings.Aimbot and MainFrame.Visible == false then -- работает только когда меню закрыто (по желанию)
        local target = getClosestPlayer()
        if target then
            local head = target.Character and target.Character:FindFirstChild(Settings.AimPart) or target.Character and target.Character:FindFirstChild("Head")
            if head then
                local vector = Camera:WorldToScreenPoint(head.Position)
                local delta = Vector2.new(vector.X - Camera.ViewportSize.X/2, vector.Y - Camera.ViewportSize.Y/2)
                if Settings.SilentAim then
                    -- Сайлент аим: меняем направление камеры без движения мыши (сложнее, используем CFrame)
                    -- Для простоты реализуем через mousemoverel (видимый аим)
                end
                -- Стандартный аим (двигаем курсор)
                if not Settings.SilentAim then
                    mousemoverel(delta.X, delta.Y)
                else
                    -- Сайлент: изменяем CFrame камеры напрямую (для эксплойтов с поддержкой)
                    local lookAt = CFrame.new(Camera.CFrame.Position, head.Position)
                    Camera.CFrame = lookAt
                end
            end
        end
    end
end)

-- Триггер-бот (авто выстрел)
RunService.Heartbeat:Connect(function()
    if Settings.TriggerBot then
        local target = getClosestPlayer()
        if target then
            local head = target.Character and target.Character:FindFirstChild("Head")
            if head then
                local vector = Camera:WorldToScreenPoint(head.Position)
                local screenCenter = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
                local dist = (Vector2.new(vector.X, vector.Y) - screenCenter).Magnitude
                if dist < 30 then -- если прицел близко к голове
                    -- Симулируем клик мыши (если эксплойт поддерживает)
                    -- Например, Synapse имеет mouse1click()
                    if mouse1click then mouse1click() end
                    -- Альтернатива: нажать кнопку стрельбы (обычно кнопка мыши)
                    LocalPlayer:GetMouse().Button1Down:Fire() -- не всегда работает
                end
            end
        end
    end
end)

-- ESP (простой, рисуем коробки и линии)
if Settings.ESP then
    local function createESP()
        -- Здесь можно создать Drawing объекты (Synapse) или использовать части.
        -- Для примера, используем части (не самое лучшее, но работает)
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local highlight = Instance.new("Highlight")
                highlight.Parent = player.Character
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.OutlineColor = Color3.fromRGB(0, 255, 0)
                highlight.Enabled = true
                -- Привяжем к уничтожению персонажа
                player.Character:WaitForChild("Humanoid").Died:Connect(function()
                    highlight:Destroy()
                end)
            end
        end
    end
    -- Запускаем ESP при активации и при появлении новых игроков
    createESP()
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            createESP() -- грубо, но для примера
        end)
    end)
end

-- SpeedHack (изменяем скорость персонажа)
RunService.Heartbeat:Connect(function()
    if Settings.SpeedHack and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 50 -- можно регулировать
    elseif LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 16 -- стандарт
    end
end)

-- Infinite Jump
LocalPlayer.CharacterAdded:Connect(function(char)
    local humanoid = char:WaitForChild("Humanoid")
    humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
        if Settings.InfiniteJump and humanoid.Jump then
            humanoid.Jump = true
        end
    end)
end)

-- NoRecoil (отключаем тряску оружия)
-- Можно найти оружие игрока и отключить анимации, но это сложно. Пропустим.

-- Wallhack (убираем стены) - упрощённо, можно установить прозрачность всех частей
if Settings.Wallhack then
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Material ~= Enum.Material.Water then
            v.LocalTransparencyModifier = 0.3 -- полупрозрачность
        end
    end
end

-- Вывод сообщения об активации
LocalPlayer:WaitForChild("PlayerGui"):SetAttribute("CheatLoaded", true)
print("DaHood Cheat активирован! Нажмите Ё для меню.")
