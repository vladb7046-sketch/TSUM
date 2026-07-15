-- TSUM [BETA] DUPE SCRIPT v2.0
-- Используйте на свой страх и риск.

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Настройки дупликации
local settings = {
    dupesCount = 3,          -- количество копий за один цикл
    delayBetween = 0.15,     -- задержка между дублями (сек)
    autoDupe = false,        -- автоматический дуп при обнаружении предмета
    dupeRadius = 30,         -- радиус поиска предметов для автодупа
}

-- Поиск RemoteEvent, отвечающего за получение предмета (обычно содержит "Collect", "Pickup", "Claim")
local function findCollectRemote()
    local storage = game:GetService("ReplicatedStorage")
    for _, child in ipairs(storage:GetDescendants()) do
        if child:IsA("RemoteEvent") and (
            child.Name:lower():find("collect") or
            child.Name:lower():find("pickup") or
            child.Name:lower():find("claim") or
            child.Name:lower():find("getitem")
        ) then
            return child
        end
    end
    return nil
end

local collectRemote = findCollectRemote()
if not collectRemote then
    warn("Не найден RemoteEvent для сбора. Попробуйте указать вручную.")
    -- Можно вручную задать путь, например:
    -- collectRemote = game.ReplicatedStorage:FindFirstChild("CollectEvent")
end

-- Функция дупликации через RemoteEvent (передаём аргументы, которые обычно ожидаются)
local function dupeViaRemote(itemId, otherArgs)
    if not collectRemote then return end
    for i = 1, settings.dupesCount do
        -- Отправляем событие с теми же параметрами, что и при обычном сборе
        -- Обычно это { itemId } или { "Item", itemId }
        collectRemote:FireServer(itemId) -- или :InvokeServer()
        wait(settings.delayBetween)
    end
    print("Дублировано " .. settings.dupesCount .. " раз(а)")
end

-- ---- Автоматический дуп при подборе (перехват ClickDetector) ----
local function setupAutoDupe()
    -- Перехватываем нажатие на любой ClickDetector
    local function onDetectorClick(detector)
        local parent = detector.Parent
        if parent and parent:IsA("BasePart") then
            -- Пытаемся извлечь ID предмета из атрибутов или имени
            local itemId = parent:GetAttribute("ItemId") or parent.Name
            -- Если есть аргументы, можно их передать
            if collectRemote then
                dupeViaRemote(itemId)
            else
                -- Альтернативный способ: многократное нажатие на детектор
                for i = 1, settings.dupesCount do
                    fireclickdetector(detector)
                    wait(settings.delayBetween)
                end
            end
        end
    end

    -- Подписываемся на все существующие и новые ClickDetector'ы
    local function attachToDetector(detector)
        if detector:IsA("ClickDetector") and not detector:GetAttribute("DupeHooked") then
            detector:SetAttribute("DupeHooked", true)
            detector.MouseClick:Connect(function()
                onDetectorClick(detector)
            end)
        end
    end

    -- Обработка уже существующих
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ClickDetector") then
            attachToDetector(obj)
        end
    end

    -- Обработка новых объектов
    workspace.DescendantAdded:Connect(function(child)
        if child:IsA("ClickDetector") then
            attachToDetector(child)
        end
    end)
end

-- ---- Автоматический поиск и дуп предметов в радиусе ----
local function autoDupeLoop()
    while settings.autoDupe do
        local items = {}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj:FindFirstChild("ClickDetector") then
                local dist = (rootPart.Position - obj.Position).Magnitude
                if dist < settings.dupeRadius then
                    table.insert(items, obj)
                end
            end
        end
        for _, item in ipairs(items) do
            local detector = item:FindFirstChild("ClickDetector")
            if detector then
                -- Если есть RemoteEvent, используем его, иначе fireclickdetector
                if collectRemote then
                    local itemId = item:GetAttribute("ItemId") or item.Name
                    dupeViaRemote(itemId)
                else
                    for i = 1, settings.dupesCount do
                        fireclickdetector(detector)
                        wait(settings.delayBetween)
                    end
                end
                wait(0.2)
            end
        end
        wait(1)
    end
end

-- ---- GUI для управления дупом ----
local function createGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DupeGUI"
    screenGui.Parent = player.PlayerGui
    screenGui.ResetOnSpawn = false

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 250, 0, 200)
    mainFrame.Position = UDim2.new(0.5, -125, 0.5, -100)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    mainFrame.BackgroundTransparency = 0.2
    mainFrame.BorderColor3 = Color3.fromRGB(100, 100, 200)
    mainFrame.BorderSizePixel = 2
    mainFrame.Parent = screenGui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 1
    title.Text = "TSUM DUPE"
    title.TextColor3 = Color3.fromRGB(200, 200, 255)
    title.Font = Enum.Font.GothamBold
    title.TextScaled = true
    title.Parent = mainFrame

    -- Количество дублей
    local countLabel = Instance.new("TextLabel")
    countLabel.Size = UDim2.new(0, 100, 0, 25)
    countLabel.Position = UDim2.new(0, 10, 0, 40)
    countLabel.BackgroundTransparency = 1
    countLabel.Text = "Дублей: " .. settings.dupesCount
    countLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    countLabel.Font = Enum.Font.Gotham
    countLabel.TextScaled = true
    countLabel.Parent = mainFrame

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.new(0, 30, 0, 25)
    plus.Position = UDim2.new(0, 120, 0, 40)
    plus.Text = "+"
    plus.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    plus.Font = Enum.Font.GothamBold
    plus.TextScaled = true
    plus.Parent = mainFrame
    plus.MouseButton1Click:Connect(function()
        settings.dupesCount = math.min(10, settings.dupesCount + 1)
        countLabel.Text = "Дублей: " .. settings.dupesCount
    end)

    local minus = Instance.new("TextButton")
    minus.Size = UDim2.new(0, 30, 0, 25)
    minus.Position = UDim2.new(0, 160, 0, 40)
    minus.Text = "-"
    minus.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    minus.Font = Enum.Font.GothamBold
    minus.TextScaled = true
    minus.Parent = mainFrame
    minus.MouseButton1Click:Connect(function()
        settings.dupesCount = math.max(1, settings.dupesCount - 1)
        countLabel.Text = "Дублей: " .. settings.dupesCount
    end)

    -- Задержка
    local delayLabel = Instance.new("TextLabel")
    delayLabel.Size = UDim2.new(0, 100, 0, 25)
    delayLabel.Position = UDim2.new(0, 10, 0, 75)
    delayLabel.BackgroundTransparency = 1
    delayLabel.Text = "Задержка: " .. string.format("%.2f", settings.delayBetween) .. "с"
    delayLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    delayLabel.Font = Enum.Font.Gotham
    delayLabel.TextScaled = true
    delayLabel.Parent = mainFrame

    local plusDelay = Instance.new("TextButton")
    plusDelay.Size = UDim2.new(0, 30, 0, 25)
    plusDelay.Position = UDim2.new(0, 120, 0, 75)
    plusDelay.Text = "+"
    plusDelay.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    plusDelay.Font = Enum.Font.GothamBold
    plusDelay.TextScaled = true
    plusDelay.Parent = mainFrame
    plusDelay.MouseButton1Click:Connect(function()
        settings.delayBetween = math.min(0.5, settings.delayBetween + 0.05)
        delayLabel.Text = "Задержка: " .. string.format("%.2f", settings.delayBetween) .. "с"
    end)

    local minusDelay = Instance.new("TextButton")
    minusDelay.Size = UDim2.new(0, 30, 0, 25)
    minusDelay.Position = UDim2.new(0, 160, 0, 75)
    minusDelay.Text = "-"
    minusDelay.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    minusDelay.Font = Enum.Font.GothamBold
    minusDelay.TextScaled = true
    minusDelay.Parent = mainFrame
    minusDelay.MouseButton1Click:Connect(function()
        settings.delayBetween = math.max(0.05, settings.delayBetween - 0.05)
        delayLabel.Text = "Задержка: " .. string.format("%.2f", settings.delayBetween) .. "с"
    end)

    -- Кнопка включения автодупа
    local autoBtn = Instance.new("TextButton")
    autoBtn.Size = UDim2.new(0, 180, 0, 30)
    autoBtn.Position = UDim2.new(0, 35, 0, 115)
    autoBtn.BackgroundColor3 = settings.autoDupe and Color3.fromRGB(60,200,60) or Color3.fromRGB(200,60,60)
    autoBtn.Text = settings.autoDupe and "Автодуп: Вкл" or "Автодуп: Выкл"
    autoBtn.Font = Enum.Font.GothamBold
    autoBtn.TextScaled = true
    autoBtn.Parent = mainFrame
    autoBtn.MouseButton1Click:Connect(function()
        settings.autoDupe = not settings.autoDupe
        autoBtn.Text = settings.autoDupe and "Автодуп: Вкл" or "Автодуп: Выкл"
        autoBtn.BackgroundColor3 = settings.autoDupe and Color3.fromRGB(60,200,60) or Color3.fromRGB(200,60,60)
        if settings.autoDupe then
            spawn(autoDupeLoop)
        end
    end)

    -- Кнопка "Дупнуть всё рядом" (ручной запуск)
    local manualBtn = Instance.new("TextButton")
    manualBtn.Size = UDim2.new(0, 180, 0, 30)
    manualBtn.Position = UDim2.new(0, 35, 0, 155)
    manualBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 180)
    manualBtn.Text = "Дупнуть всё рядом"
    manualBtn.Font = Enum.Font.GothamBold
    manualBtn.TextScaled = true
    manualBtn.Parent = mainFrame
    manualBtn.MouseButton1Click:Connect(function()
        -- Собрать все предметы в радиусе и продублировать
        local items = {}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj:FindFirstChild("ClickDetector") then
                local dist = (rootPart.Position - obj.Position).Magnitude
                if dist < settings.dupeRadius then
                    table.insert(items, obj)
                end
            end
        end
        for _, item in ipairs(items) do
            local detector = item:FindFirstChild("ClickDetector")
            if detector then
                if collectRemote then
                    local itemId = item:GetAttribute("ItemId") or item.Name
                    dupeViaRemote(itemId)
                else
                    for i = 1, settings.dupesCount do
                        fireclickdetector(detector)
                        wait(settings.delayBetween)
                    end
                end
                wait(0.2)
            end
        end
        print("Дуп завершён для " .. #items .. " предметов")
    end)
end

-- ---- Запуск ----
-- Настраиваем перехват кликов (автодуп при ручном подборе)
setupAutoDupe()

-- Если автодуп включён по умолчанию, запускаем
if settings.autoDupe then
    spawn(autoDupeLoop)
end

-- Создаём GUI
createGUI()

print("Dupe скрипт загружен. Используйте GUI для настройки.")
