-- ESP скрипт для Delta Executor с GUI (вкл/выкл)
-- Сохрани как .lua и запусти в исполнителе

-- Создание GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ESP_GUI"
ScreenGui.Parent = game.CoreGui -- или game.Players.LocalPlayer.PlayerGui, если не работает

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 200, 0, 150)
Frame.Position = UDim2.new(0, 20, 0, 100)
Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.Text = "Ryzen ESP"
Title.TextSize = 18
Title.Parent = Frame

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(1, -20, 0, 40)
ToggleButton.Position = UDim2.new(0, 10, 0, 40)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextSize = 16
ToggleButton.Text = "ESP: OFF"
ToggleButton.Parent = Frame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -20, 0, 30)
StatusLabel.Position = UDim2.new(0, 10, 0, 90)
StatusLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255, 0)
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLabel.Font = Enum.Font.SourceSans
StatusLabel.TextSize = 14
StatusLabel.Text = "Скрипт активен"
StatusLabel.Parent = Frame

-- Переменные ESP
local espEnabled = false
local connections = {}
local drawings = {}

-- Функция очистки ESP
local function clearESP()
    for _, v in pairs(drawings) do
        if v.Remove then v:Remove() end
    end
    table.clear(drawings)
    for _, conn in pairs(connections) do
        conn:Disconnect()
    end
    table.clear(connections)
end

-- Функция создания ESP на игроках
local function createESP(player)
    if player == game.Players.LocalPlayer then return end

    local character = player.Character
    if not character then return end

    -- Box (квадрат)
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = Color3.fromRGB(255, 0, 0)
    box.Thickness = 2
    box.Filled = false
    drawings[player.UserId .. "_box"] = box

    -- Tracer (линия к игроку)
    local tracer = Drawing.new("Line")
    tracer.Visible = false
    tracer.Color = Color3.fromRGB(255, 255, 255)
    tracer.Thickness = 1
    drawings[player.UserId .. "_tracer"] = tracer

    -- Функция обновления позиций
    local function update()
        if not character or not character:FindFirstChild("HumanoidRootPart") then
            box.Visible = false
            tracer.Visible = false
            return
        end
        local rootPart = character.HumanoidRootPart
        local head = character:FindFirstChild("Head")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not rootPart or not humanoid or not head then
            box.Visible = false
            tracer.Visible = false
            return
        end

        local camera = workspace.CurrentCamera
        local rootPos, onScreen = camera:WorldToViewportPoint(rootPart.Position)
        local headPos = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local bottomPos = camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))

        if onScreen then
            -- Box
            local scale = 1000 / (camera.CFrame.Position - rootPart.Position).Magnitude
            local width = math.clamp(30 * scale, 30, 100)
            local height = math.clamp(60 * scale, 60, 200)
            box.Size = Vector2.new(width, height)
            box.Position = Vector2.new(rootPos.X - width/2, rootPos.Y - height/2)
            box.Visible = espEnabled

            -- Tracer от низа экрана до игрока
            local screenSize = camera.ViewportSize
            tracer.From = Vector2.new(screenSize.X / 2, screenSize.Y)
            tracer.To = Vector2.new(rootPos.X, rootPos.Y)
            tracer.Visible = espEnabled
        else
            box.Visible = false
            tracer.Visible = false
        end
    end

    local conn = game:GetService("RunService").RenderStepped:Connect(update)
    table.insert(connections, conn)
end

-- Обработчик добавления игроков
local function onPlayerAdded(player)
    createESP(player)
    player.CharacterAdded:Connect(function(char)
        -- Пересоздаем ESP при респавне
        if drawings[player.UserId .. "_box"] then
            drawings[player.UserId .. "_box"]:Remove()
            drawings[player.UserId .. "_box"] = nil
        end
        if drawings[player.UserId .. "_tracer"] then
            drawings[player.UserId .. "_tracer"]:Remove()
            drawings[player.UserId .. "_tracer"] = nil
        end
        createESP(player)
    end)
end

-- Инициализация для уже существующих игроков
for _, player in pairs(game.Players:GetPlayers()) do
    if player ~= game.Players.LocalPlayer then
        createESP(player)
        player.CharacterAdded:Connect(function(char)
            if drawings[player.UserId .. "_box"] then
                drawings[player.UserId .. "_box"]:Remove()
                drawings[player.UserId .. "_box"] = nil
            end
            if drawings[player.UserId .. "_tracer"] then
                drawings[player.UserId .. "_tracer"]:Remove()
                drawings[player.UserId .. "_tracer"] = nil
            end
            createESP(player)
        end)
    end
end

game.Players.PlayerAdded:Connect(onPlayerAdded)

-- Обработчик кнопки вкл/выкл
ToggleButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    if espEnabled then
        ToggleButton.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
        ToggleButton.Text = "ESP: ON"
    else
        ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        ToggleButton.Text = "ESP: OFF"
    end
    -- Применить видимость ко всем рисункам
    for _, drawing in pairs(drawings) do
        if espEnabled then
            -- Видимость будет обновляться в RenderStepped, просто разрешаем показ
            -- Если нужно мгновенно скрыть, то управляем Visible внутри update
        else
            drawing.Visible = false
        end
    end
end)

-- Очистка при удалении GUI
ScreenGui.Destroying:Connect(function()
    clearESP()
end)

-- Сообщение о загрузке
print("Ryzen ESP загружен. Кнопка управления в левом верхнем углу.")
