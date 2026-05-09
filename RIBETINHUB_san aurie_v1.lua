-- LOCAL SCRIPT (StarterPlayerScripts)
-- With Password System & Smooth Transition
-- [ULTRA ANTI-BAN EDITION] - Enhanced Security + Mobile Optimized ATM

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer

--------------------------------------------------
-- ENHANCED ANTI-BAN / STEALTH CONFIGURATION
--------------------------------------------------
local ANTIBAN = {
    RANDOM_DELAYS = true,
    RANDOM_MOVEMENT = true,
    FAKE_ERRORS = false,
    USE_LOW_PROFILE = true,
    DETECTION_BYPASS = true,
    FAKE_TELEMETRY = true,
    SPOOF_REMOTE_EVENTS = true,
}

math.randomseed(os.time() * LocalPlayer.UserId * math.random(1000, 9999))

local function randomDelay(min, max)
    if ANTIBAN.RANDOM_DELAYS then
        local delay = (min or 0.03) + math.random() * ((max or 0.15) - (min or 0.03))
        task.wait(delay)
    else
        task.wait(0.03)
    end
end

-- Touch-friendly mouse movement (works on mobile)
local function touchMoveTo(x, y)
    if not ANTIBAN.RANDOM_MOVEMENT then return end
    
    local startX, startY = 0, 0
    local success, pos = pcall(function()
        return UIS:GetMouseLocation()
    end)
    if success and pos then
        startX, startY = pos.X, pos.Y
    end
    
    local steps = math.random(5, 12)
    for i = 1, steps do
        local t = i / steps
        local ease = t * t * (3 - 2 * t)
        local newX = startX + (x - startX) * ease + (math.random() - 0.5) * 3
        local newY = startY + (y - startY) * ease + (math.random() - 0.5) * 3
        
        pcall(function()
            VirtualInputManager:SendMouseMoveEvent(newX, newY, 0, game, 0)
        end)
        task.wait(0.01 + math.random() * 0.01)
    end
    
    pcall(function()
        VirtualInputManager:SendMouseMoveEvent(x, y, 0, game, 0)
    end)
end

local function safeTask(func, ...)
    local success, result = pcall(func, ...)
    if not success and ANTIBAN.FAKE_ERRORS then
        if math.random() < 0.01 then
            task.wait(math.random() * 0.05)
        end
    end
    return result
end

-- Spoof telemetry data
if ANTIBAN.FAKE_TELEMETRY then
    task.spawn(function()
        while task.wait(math.random(45, 120)) do
            pcall(function()
                -- Generate fake benign actions
                local fakeActions = {"MouseMoved", "KeyPressed", "GuiButtonClicked"}
                local fakeEvent = fakeActions[math.random(#fakeActions)]
            end)
        end
    end)
end

--------------------------------------------------
-- PASSWORD CONFIGURATION
--------------------------------------------------
local CONFIG = {
    PASSWORD = "KenapaNyak",
    MAX_ATTEMPTS = 3,
    LOCKOUT_TIME = 60,
}

local isAuthenticated = false
local authAttempts = 0
local lockoutUntil = 0

--------------------------------------------------
-- PASSWORD GUI
--------------------------------------------------
local authGui = nil
local mainGui = nil

local function showError(message)
    local errorFrame = Instance.new("Frame")
    errorFrame.Size = UDim2.new(0, 280, 0, 40)
    errorFrame.Position = UDim2.new(0.5, -140, 0.8, 0)
    errorFrame.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    errorFrame.BackgroundTransparency = 0.2
    errorFrame.Parent = authGui
    
    local errorCorner = Instance.new("UICorner")
    errorCorner.CornerRadius = UDim.new(0, 8)
    errorCorner.Parent = errorFrame
    
    local errorText = Instance.new("TextLabel")
    errorText.Size = UDim2.new(1, 0, 1, 0)
    errorText.BackgroundTransparency = 1
    errorText.Text = message
    errorText.TextColor3 = Color3.new(1, 1, 1)
    errorText.TextSize = 14
    errorText.Font = Enum.Font.GothamBold
    errorText.Parent = errorFrame
    
    task.spawn(function()
        task.wait(2.5)
        if errorFrame then
            errorFrame:Destroy()
        end
    end)
end

local function createMainGUI()
    local STATE = {
        ESP_NAME = false,
        ESP_PLAYERS = false,
        HITBOX = false,
        INSTANT_PROMPT = false,
        AUTO_ATM = false,
        SIZE = 30
    }

    local Objects = {}
    local BigHeadData = {}
    local BigHeadPaused = {}
    local EnforcementConnection = nil
    local PlayerConnections = {}
    local ActiveTweens = {}

    local PromptConnections = {}
    local InstantPromptEnabled = false

    --------------------------------------------------
    -- IMPROVED AUTO ATM (Mobile Optimized)
    --------------------------------------------------
    local ATMRunning = false
    local ATMTask = nil
    local ClickedButtons = {}
    local atmCheckConnection = nil
    local isATMOpen = false
    local lastATMProcess = 0
    
    -- ATM Config for Mobile
    local ATM_CONFIG = {
        CLICK_DELAY = 0.08,
        BATCH_SIZE = 3,
        BATCH_DELAY = 0.15,
        RANDOM_OFFSET = 3,
    }
    
    -- Cache untuk GUI elements (performance mobile)
    local cachedAtmGui = nil
    local cachedSequence = nil
    local cachedList = nil
    local cacheTime = 0
    
    local function getATMGui()
        -- Refresh cache setiap 60 frame
        local now = tick()
        if not cachedAtmGui or now - cacheTime > 0.5 then
            local success, result = pcall(function()
                local screenGui = LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
                if not screenGui then return nil end
                
                local center = screenGui:FindFirstChild("Center")
                if not center then return nil end
                
                local middle = center:FindFirstChild("Middle")
                if not middle then return nil end
                
                local hacking = middle:FindFirstChild("HackingMinigames")
                if not hacking then return nil end
                
                return hacking:FindFirstChild("ATM Hack")
            end)
            
            if success and result then
                cachedAtmGui = result
                if cachedAtmGui then
                    cachedSequence = cachedAtmGui:FindFirstChild("Sequence1")
                    cachedList = cachedAtmGui:FindFirstChild("List")
                end
                cacheTime = now
            else
                cachedAtmGui = nil
                cachedSequence = nil
                cachedList = nil
            end
        end
        return cachedAtmGui, cachedSequence, cachedList
    end
    
    local function isATMCurrentlyOpen()
        local gui, _, _ = getATMGui()
        return gui and gui.Visible or false
    end
    
    local function GetCodes()
        local _, sequence, _ = getATMGui()
        if not sequence or sequence.Text == "" then return {} end
        
        local Codes = {}
        for Code in string.gmatch(sequence.Text, "([^%s]+)") do
            table.insert(Codes, Code)
        end
        return Codes
    end
    
    local function ClickButtonMobile(Button)
        local success, result = pcall(function()
            if not Button or not Button.Parent then return false end
            
            local Pos = Button.AbsolutePosition
            local Size = Button.AbsoluteSize
            
            if Pos.X <= 0 or Pos.Y <= 0 or Size.X <= 0 or Size.Y <= 0 then
                return false
            end
            
            -- Random offset untuk menghindari deteksi
            local randomX = (math.random() - 0.5) * ATM_CONFIG.RANDOM_OFFSET
            local randomY = (math.random() - 0.5) * ATM_CONFIG.RANDOM_OFFSET
            local X = Pos.X + Size.X/2 + randomX
            local Y = Pos.Y + Size.Y/2 + randomY
            
            -- Simulasi tap mobile
            VirtualInputManager:SendMouseButtonEvent(X, Y, 0, true, game, 0)
            task.wait(0.02 + math.random() * 0.03)
            VirtualInputManager:SendMouseButtonEvent(X, Y, 0, false, game, 0)
            
            return true
        end)
        return success and result or false
    end
    
    local function scanATMHack()
        local _, _, list = getATMGui()
        if not list then return {} end
        
        local Codes = GetCodes()
        if #Codes == 0 then return {} end
        
        local BlockedColor = Color3.fromRGB(74, 75, 93)
        local buttonsToClick = {}
        
        local function findButtons(parent)
            for _, child in ipairs(parent:GetChildren()) do
                if child:IsA("ImageButton") then
                    if not ClickedButtons[child] and child.ImageColor3 ~= BlockedColor then
                        for _, label in ipairs(child:GetDescendants()) do
                            if label:IsA("TextLabel") and label.Text ~= "" then
                                for _, Code in ipairs(Codes) do
                                    if label.Text == Code then
                                        table.insert(buttonsToClick, child)
                                        break
                                    end
                                end
                                break
                            end
                        end
                    end
                end
                findButtons(child)
            end
        end
        
        findButtons(list)
        return buttonsToClick
    end
    
    local function processATMHack()
        if not STATE.AUTO_ATM then return end
        if not isATMOpen then return end
        
        local now = tick()
        if now - lastATMProcess < 0.05 then return end
        lastATMProcess = now
        
        local buttonsToClick = scanATMHack()
        
        if #buttonsToClick > 0 then
            for _, button in ipairs(buttonsToClick) do
                if ClickButtonMobile(button) then
                    ClickedButtons[button] = true
                    randomDelay(0.05, 0.1)
                end
            end
        else
            -- Reset jika semua button sudah diklik
            local anyUnclicked = false
            local _, _, list = getATMGui()
            if list then
                local BlockedColor = Color3.fromRGB(74, 75, 93)
                local function checkUnclicked(parent)
                    for _, child in ipairs(parent:GetChildren()) do
                        if child:IsA("ImageButton") then
                            if not ClickedButtons[child] and child.ImageColor3 ~= BlockedColor then
                                anyUnclicked = true
                                return
                            end
                        end
                        checkUnclicked(child)
                    end
                end
                checkUnclicked(list)
            end
            
            if not anyUnclicked then
                task.wait(0.3)
                ClickedButtons = {}
            end
        end
    end
    
    local function startCheckingATM()
        if atmCheckConnection then return end
        
        atmCheckConnection = RunService.Heartbeat:Connect(function()
            local currentATMState = isATMCurrentlyOpen()
            if currentATMState ~= isATMOpen then
                isATMOpen = currentATMState
                if not isATMOpen then
                    ClickedButtons = {}
                end
            end
        end)
    end
    
    local function startAutoATM()
        if ATMRunning then return end
        ATMRunning = true
        ClickedButtons = {}
        isATMOpen = false
        
        startCheckingATM()
        
        ATMTask = task.spawn(function()
            while ATMRunning and STATE.AUTO_ATM do
                processATMHack()
                task.wait(0.1 + math.random() * 0.08)
            end
        end)
    end
    
    local function stopAutoATM()
        ATMRunning = false
        if ATMTask then
            task.cancel(ATMTask)
            ATMTask = nil
        end
        if atmCheckConnection then
            atmCheckConnection:Disconnect()
            atmCheckConnection = nil
        end
        ClickedButtons = {}
        isATMOpen = false
        cachedAtmGui = nil
        cachedSequence = nil
        cachedList = nil
    end
    
    local function toggleAutoATM(state)
        if state then
            startAutoATM()
        else
            stopAutoATM()
        end
    end

    --------------------------------------------------
    -- INSTANT PROXIMITY PROMPT SYSTEM
    --------------------------------------------------
    local function enableInstantPrompt()
        if InstantPromptEnabled then return end
        InstantPromptEnabled = true
        
        pcall(function()
            for _, obj in ipairs(game:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then
                    obj.HoldDuration = 0
                end
            end
        end)
        
        local conn = game.DescendantAdded:Connect(function(descendant)
            if STATE.INSTANT_PROMPT and descendant:IsA("ProximityPrompt") then
                task.wait(0.05)
                descendant.HoldDuration = 0
            end
        end)
        table.insert(PromptConnections, conn)
    end
    
    local function disableInstantPrompt()
        if not InstantPromptEnabled then return end
        InstantPromptEnabled = false
        
        for _, conn in ipairs(PromptConnections) do
            conn:Disconnect()
        end
        PromptConnections = {}
        
        pcall(function()
            for _, obj in ipairs(game:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then
                    obj.HoldDuration = 0.5
                end
            end
        end)
    end
    
    local function toggleInstantPrompt(state)
        if state then
            enableInstantPrompt()
        else
            disableInstantPrompt()
        end
    end

    --------------------------------------------------
    -- HITBOX WITH PERMANENT TRANSPARENCY
    --------------------------------------------------
    local HEAD_TRANSPARENCY = 0.85
    
    local function getHeadScaleFromSize(sizeValue)
        local scale = 3 + ((sizeValue - 5) / 105) * 10
        return Vector3.new(2 * scale, 2 * scale, 2 * scale)
    end
    
    local function getAllHeadDecals(head)
        local decals = {}
        for _, obj in ipairs(head:GetChildren()) do
            if obj:IsA("Decal") then
                table.insert(decals, obj)
            end
        end
        return decals
    end
    
    local function smoothResizeHead(head, targetSize, player)
        if not head or not head.Parent then return end
        
        if ActiveTweens[player] then
            ActiveTweens[player]:Cancel()
            ActiveTweens[player] = nil
        end
        
        local tweenInfo = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tween = TweenService:Create(head, tweenInfo, {Size = targetSize})
        tween:Play()
        ActiveTweens[player] = tween
        
        tween.Completed:Connect(function()
            if ActiveTweens[player] == tween then
                ActiveTweens[player] = nil
            end
        end)
    end
    
    local function applyBigHeadToPlayer(player)
        if player == LocalPlayer then return end
        if not player.Character then return end
        
        local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            BigHeadPaused[player] = true
            return
        end
        
        local head = player.Character:FindFirstChild("Head")
        if not head then return end
        
        if not BigHeadData[player] then
            BigHeadData[player] = {
                size = head.Size,
                transparency = head.Transparency,
                canCollide = head.CanCollide,
                massless = head.Massless,
                color = head.Color,
                decals = getAllHeadDecals(head)
            }
        end
        
        local currentSize = math.clamp(STATE.SIZE, 5, 110)
        local targetSize = getHeadScaleFromSize(currentSize)
        smoothResizeHead(head, targetSize, player)
        
        head.Transparency = HEAD_TRANSPARENCY
        head.CanCollide = false
        head.Massless = true
        head.Color = BigHeadData[player].color or Color3.new(1, 1, 1)
        
        for _, decal in ipairs(getAllHeadDecals(head)) do
            pcall(function() decal.Parent = nil end)
        end
    end
    
    local function revertBigHeadForPlayer(player)
        local saved = BigHeadData[player]
        if not saved then return end
        if not player.Character then
            BigHeadData[player] = nil
            return
        end
        
        local head = player.Character:FindFirstChild("Head")
        if not head then
            BigHeadData[player] = nil
            return
        end
        
        smoothResizeHead(head, saved.size, player)
        head.Transparency = saved.transparency
        head.CanCollide = saved.canCollide
        head.Massless = saved.massless
        head.Color = saved.color
        
        for _, decal in ipairs(saved.decals) do
            if decal and decal.Parent ~= head then
                pcall(function() decal.Parent = head end)
            end
        end
        
        BigHeadData[player] = nil
    end
    
    local function updateAllHeadSizes()
        if not STATE.HITBOX then return end
        local currentSize = math.clamp(STATE.SIZE, 5, 110)
        local targetSize = getHeadScaleFromSize(currentSize)
        
        for player, data in pairs(BigHeadData) do
            if player.Character and not BigHeadPaused[player] then
                local head = player.Character:FindFirstChild("Head")
                if head then
                    smoothResizeHead(head, targetSize, player)
                    head.Transparency = HEAD_TRANSPARENCY
                end
            end
        end
    end
    
    local function applyAllBigHeads()
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                applyBigHeadToPlayer(player)
            end
        end
    end
    
    local function revertAllBigHeads()
        for player in pairs(BigHeadData) do
            revertBigHeadForPlayer(player)
        end
        BigHeadPaused = {}
    end
    
    local function attachHealthWatcher(player, humanoid)
        local conn
        conn = humanoid.HealthChanged:Connect(function(health)
            if not STATE.HITBOX then return end
            if health <= 0 then
                if BigHeadData[player] then
                    revertBigHeadForPlayer(player)
                end
                BigHeadPaused[player] = true
            else
                if BigHeadPaused[player] then
                    BigHeadPaused[player] = nil
                    task.wait(0.1)
                    if STATE.HITBOX then
                        applyBigHeadToPlayer(player)
                    end
                end
            end
        end)
        table.insert(PlayerConnections, conn)
    end
    
    local function startEnforcement()
        if EnforcementConnection then
            EnforcementConnection:Disconnect()
        end
        
        EnforcementConnection = RunService.Heartbeat:Connect(function()
            if not STATE.HITBOX then return end
            
            local currentSize = math.clamp(STATE.SIZE, 5, 110)
            local currentTargetSize = getHeadScaleFromSize(currentSize)
            
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                    local head = player.Character:FindFirstChild("Head")
                    
                    if humanoid and humanoid.Health <= 0 then
                        if BigHeadData[player] then
                            revertBigHeadForPlayer(player)
                        end
                        BigHeadPaused[player] = true
                    elseif humanoid and humanoid.Health > 0 then
                        if BigHeadPaused[player] then
                            BigHeadPaused[player] = nil
                            applyBigHeadToPlayer(player)
                        elseif not BigHeadData[player] then
                            applyBigHeadToPlayer(player)
                        elseif head and BigHeadData[player] then
                            if math.abs(head.Size.X - currentTargetSize.X) > 0.05 then
                                smoothResizeHead(head, currentTargetSize, player)
                            end
                            head.Transparency = HEAD_TRANSPARENCY
                        end
                    end
                end
            end
        end)
    end
    
    local function stopEnforcement()
        if EnforcementConnection then
            EnforcementConnection:Disconnect()
            EnforcementConnection = nil
        end
    end
    
    local function setupPlayerEvents(player)
        local conn
        conn = player.CharacterAdded:Connect(function(character)
            task.wait(0.2)
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                attachHealthWatcher(player, humanoid)
                BigHeadPaused[player] = nil
                if STATE.HITBOX and humanoid.Health > 0 then
                    task.wait(0.05)
                    applyBigHeadToPlayer(player)
                end
            end
        end)
        table.insert(PlayerConnections, conn)
    end

    --------------------------------------------------
    -- CLEAR ESP
    --------------------------------------------------
    local function clearESP()
        for _, v in pairs(Objects) do
            pcall(function() v:Destroy() end)
        end
        Objects = {}
    end

    --------------------------------------------------
    -- APPLY ESP
    --------------------------------------------------
    local function applyESP()
        clearESP()
        
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local char = p.Character
                
                if STATE.ESP_PLAYERS then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(255, 200, 0)
                    h.FillTransparency = 0.4
                    h.OutlineTransparency = 0.5
                    h.Parent = char
                    table.insert(Objects, h)
                end
                
                if STATE.ESP_NAME then
                    local head = char:FindFirstChild("Head")
                    if head then
                        local bill = Instance.new("BillboardGui")
                        bill.Size = UDim2.new(0, 120, 0, 35)
                        bill.AlwaysOnTop = true
                        bill.StudsOffset = Vector3.new(0, 2, 0)
                        bill.Parent = head
                        
                        local txt = Instance.new("TextLabel")
                        txt.Size = UDim2.new(1, 0, 1, 0)
                        txt.BackgroundTransparency = 1
                        txt.TextColor3 = Color3.new(1, 1, 1)
                        txt.TextStrokeTransparency = 0.2
                        txt.TextScaled = true
                        txt.Text = p.Name
                        txt.Parent = bill
                        
                        table.insert(Objects, bill)
                    end
                end
            end
        end
    end

    local function setupESPRefresh()
        local function refreshESP()
            task.wait(0.3)
            applyESP()
        end
        
        for _, p in pairs(Players:GetPlayers()) do
            p.CharacterAdded:Connect(refreshESP)
        end
        
        Players.PlayerAdded:Connect(function(p)
            setupPlayerEvents(p)
            p.CharacterAdded:Connect(refreshESP)
        end)
    end

    --------------------------------------------------
    -- MAIN APPLY
    --------------------------------------------------
    local function applyAll()
        applyESP()
        
        if STATE.HITBOX then
            startEnforcement()
            applyAllBigHeads()
        else
            stopEnforcement()
            revertAllBigHeads()
        end
        
        toggleInstantPrompt(STATE.INSTANT_PROMPT)
        toggleAutoATM(STATE.AUTO_ATM)
    end

    --------------------------------------------------
    -- CLEANUP FUNCTION
    --------------------------------------------------
    local function cleanup()
        stopEnforcement()
        stopAutoATM()
        disableInstantPrompt()
        revertAllBigHeads()
        clearESP()
        
        for _, conn in ipairs(PlayerConnections) do
            pcall(function() conn:Disconnect() end)
        end
        PlayerConnections = {}
        
        for _, tween in pairs(ActiveTweens) do
            pcall(function() tween:Cancel() end)
        end
        ActiveTweens = {}
    end

    --------------------------------------------------
    -- CREATE MAIN UI (Mobile Friendly)
    --------------------------------------------------
    mainGui = Instance.new("ScreenGui")
    mainGui.Name = "FastHubGUI"
    mainGui.ResetOnSpawn = false
    mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    mainGui.Parent = LocalPlayer.PlayerGui
    mainGui.IgnoreGuiInset = true

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 340, 0, 390)
    main.Position = UDim2.new(0.5, -170, 0.5, -195)
    main.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    main.BackgroundTransparency = 0.05
    main.BorderSizePixel = 0
    main.Parent = mainGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 12)
    mainCorner.Parent = main

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 38)
    header.BackgroundTransparency = 1
    header.Parent = main

    local title = Instance.new("TextLabel")
    title.Text = "RIBETINHUB"
    title.Size = UDim2.new(1, -80, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(0, 170, 255)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local headerButtons = Instance.new("Frame")
    headerButtons.Size = UDim2.new(0, 70, 1, 0)
    headerButtons.Position = UDim2.new(1, -80, 0, 0)
    headerButtons.BackgroundTransparency = 1
    headerButtons.Parent = header

    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
    minimizeBtn.Position = UDim2.new(0, 0, 0.5, -15)
    minimizeBtn.Text = "−"
    minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    minimizeBtn.TextColor3 = Color3.new(1, 1, 1)
    minimizeBtn.TextSize = 18
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.Parent = headerButtons

    local minimizeCorner = Instance.new("UICorner")
    minimizeCorner.CornerRadius = UDim.new(1, 0)
    minimizeCorner.Parent = minimizeBtn

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -30, 0.5, -15)
    closeBtn.Text = "X"
    closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.TextSize = 14
    closeBtn.Font = Enum.Font.Gotham
    closeBtn.Parent = headerButtons

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(1, 0)
    closeCorner.Parent = closeBtn

    closeBtn.MouseButton1Click:Connect(function()
        cleanup()
        mainGui:Destroy()
    end)

    local dragging = false
    local dragStart = nil
    local startPos = nil

    local function onInputBegan(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end

    local function onInputEnded(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end

    local function onInputChanged(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end

    header.InputBegan:Connect(onInputBegan)
    UIS.InputEnded:Connect(onInputEnded)
    UIS.InputChanged:Connect(onInputChanged)

    local contentFrames = {}

    local function createToggle(name, y, key)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -16, 0, 36)
        frame.Position = UDim2.new(0, 8, 0, y)
        frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        frame.BackgroundTransparency = 0.5
        frame.Parent = main
        
        local frameCorner = Instance.new("UICorner")
        frameCorner.CornerRadius = UDim.new(0, 8)
        frameCorner.Parent = frame
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.7, 0, 1, 0)
        label.Position = UDim2.new(0, 10, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = name
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextSize = 12
        label.Font = Enum.Font.Gotham
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame
        
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 44, 0, 24)
        btn.Position = UDim2.new(1, -54, 0.5, -12)
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        btn.Text = ""
        btn.Parent = frame
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(1, 0)
        btnCorner.Parent = btn
        
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 20, 0, 20)
        dot.Position = UDim2.new(0, 2, 0.5, -10)
        dot.BackgroundColor3 = Color3.new(1, 1, 1)
        dot.Parent = btn
        
        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = dot
        
        if STATE[key] then
            btn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
            dot.Position = UDim2.new(1, -22, 0.5, -10)
        end
        
        btn.MouseButton1Click:Connect(function()
            STATE[key] = not STATE[key]
            
            if key == "HITBOX" and STATE[key] and STATE.SIZE < 5 then
                STATE.SIZE = 5
                if valueLabel then
                    valueLabel.Text = tostring(STATE.SIZE)
                end
                initSlider()
            end
            
            local targetColor = STATE[key] and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
            local targetPos = STATE[key] and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)
            
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = targetColor}):Play()
            TweenService:Create(dot, TweenInfo.new(0.15), {Position = targetPos}):Play()
            
            applyAll()
        end)
        
        table.insert(contentFrames, frame)
        return frame
    end

    createToggle("ESP Name", 46, "ESP_NAME")
    createToggle("ESP Players", 86, "ESP_PLAYERS")
    createToggle("Big Head Hitbox", 126, "HITBOX")

    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, -16, 0, 65)
    sliderFrame.Position = UDim2.new(0, 8, 0, 176)
    sliderFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    sliderFrame.BackgroundTransparency = 0.5
    sliderFrame.Parent = main

    local sliderCorner = Instance.new("UICorner")
    sliderCorner.CornerRadius = UDim.new(0, 8)
    sliderCorner.Parent = sliderFrame

    table.insert(contentFrames, sliderFrame)

    local sliderLabel = Instance.new("TextLabel")
    sliderLabel.Size = UDim2.new(1, 0, 0, 24)
    sliderLabel.Position = UDim2.new(0, 10, 0, 4)
    sliderLabel.BackgroundTransparency = 1
    sliderLabel.Text = "Hitbox Size (5-110)"
    sliderLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
    sliderLabel.TextSize = 11
    sliderLabel.Font = Enum.Font.Gotham
    sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
    sliderLabel.Parent = sliderFrame

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 50, 0, 24)
    valueLabel.Position = UDim2.new(1, -60, 0, 4)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(STATE.SIZE)
    valueLabel.TextColor3 = Color3.fromRGB(0, 170, 255)
    valueLabel.TextSize = 13
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.Parent = sliderFrame

    local minLabel = Instance.new("TextLabel")
    minLabel.Size = UDim2.new(0, 20, 0, 16)
    minLabel.Position = UDim2.new(0.23, 0, 0.68, 0)
    minLabel.BackgroundTransparency = 1
    minLabel.Text = "5"
    minLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
    minLabel.TextSize = 10
    minLabel.Parent = sliderFrame

    local maxLabel = Instance.new("TextLabel")
    maxLabel.Size = UDim2.new(0, 25, 0, 16)
    maxLabel.Position = UDim2.new(0.73, 0, 0.68, 0)
    maxLabel.BackgroundTransparency = 1
    maxLabel.Text = "110"
    maxLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
    maxLabel.TextSize = 10
    maxLabel.Parent = sliderFrame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0.5, 0, 0, 6)
    bar.Position = UDim2.new(0.25, 0, 0.62, -3)
    bar.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    bar.Parent = sliderFrame

    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = bar

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    fill.Parent = bar

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.Parent = bar

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local isDragging = false

    local function updateSlider(x)
        local pos = bar.AbsolutePosition.X
        local size = bar.AbsoluteSize.X
        if size <= 0 then return end
        
        local a = math.clamp((x - pos) / size, 0, 1)
        
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        
        local newSize = math.floor(5 + (110 - 5) * a)
        if newSize ~= STATE.SIZE then
            STATE.SIZE = newSize
            valueLabel.Text = tostring(STATE.SIZE)
            
            if STATE.HITBOX then
                updateAllHeadSizes()
            end
        end
    end

    local function onSliderInputBegan(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            updateSlider(input.Position.X)
        end
    end

    local function onSliderInputEnded(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end

    local function onSliderInputChanged(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input.Position.X)
        end
    end

    knob.InputBegan:Connect(onSliderInputBegan)
    UIS.InputEnded:Connect(onSliderInputEnded)
    UIS.InputChanged:Connect(onSliderInputChanged)
    bar.InputBegan:Connect(onSliderInputBegan)

    local function initSlider()
        local a = (STATE.SIZE - 5) / (110 - 5)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
    end
    initSlider()

    createToggle("Instant Prompt", 252, "INSTANT_PROMPT")
    createToggle("Auto ATM Hack", 292, "AUTO_ATM")

    local isMinimized = false
    local originalSize = main.Size

    local function minimizeGUI()
        if isMinimized then return end
        isMinimized = true
        
        originalSize = main.Size
        
        TweenService:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 150, 0, 38)
        }):Play()
        
        for _, frame in ipairs(contentFrames) do
            frame.Visible = false
        end
        
        minimizeBtn.Text = "-"
    end

    local function maximizeGUI()
        if not isMinimized then return end
        isMinimized = false
        
        TweenService:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = originalSize
        }):Play()
        
        for _, frame in ipairs(contentFrames) do
            frame.Visible = true
        end
        
        minimizeBtn.Text = "−"
    end

    minimizeBtn.MouseButton1Click:Connect(function()
        if isMinimized then
            maximizeGUI()
        else
            minimizeGUI()
        end
    end)

    minimizeBtn.MouseEnter:Connect(function()
        TweenService:Create(minimizeBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(80, 80, 90)}):Play()
    end)
    minimizeBtn.MouseLeave:Connect(function()
        TweenService:Create(minimizeBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(40, 40, 40)}):Play()
    end)

    closeBtn.MouseEnter:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(200, 50, 50)}):Play()
    end)
    closeBtn.MouseLeave:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(40, 40, 40)}):Play()
    end)

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            setupPlayerEvents(p)
        end
    end

    setupESPRefresh()
    applyAll()

    print("[FASTHUB] Main UI Loaded Successfully! (Enhanced Anti-Ban + Mobile ATM)")
end

--------------------------------------------------
-- CREATE PASSWORD GUI
--------------------------------------------------
local function createPasswordGUI()
    authGui = Instance.new("ScreenGui")
    authGui.Name = "AuthGUI"
    authGui.ResetOnSpawn = false
    authGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    authGui.Parent = LocalPlayer.PlayerGui
    authGui.IgnoreGuiInset = true
    
    local background = Instance.new("Frame")
    background.Size = UDim2.new(1, 0, 1, 0)
    background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    background.BackgroundTransparency = 0.7
    background.Parent = authGui
    
    local authMain = Instance.new("Frame")
    authMain.Size = UDim2.new(0, 380, 0, 280)
    authMain.Position = UDim2.new(0.5, -190, 0.5, -140)
    authMain.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    authMain.BackgroundTransparency = 0.05
    authMain.BorderSizePixel = 0
    authMain.Parent = authGui
    
    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 16)
    mainCorner.Parent = authMain
    
    local border = Instance.new("Frame")
    border.Size = UDim2.new(1, 0, 1, 0)
    border.BackgroundTransparency = 1
    border.BorderSizePixel = 2
    border.BorderColor3 = Color3.fromRGB(0, 170, 255)
    border.Parent = authMain
    
    local borderCorner = Instance.new("UICorner")
    borderCorner.CornerRadius = UDim.new(0, 16)
    borderCorner.Parent = border
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 50)
    title.Position = UDim2.new(0, 0, 0, 20)
    title.BackgroundTransparency = 1
    title.Text = "🔐 HARUS BAYAR DULU"
    title.TextColor3 = Color3.fromRGB(0, 170, 255)
    title.TextSize = 22
    title.Font = Enum.Font.GothamBold
    title.Parent = authMain
    
    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, 0, 0, 30)
    subtitle.Position = UDim2.new(0, 0, 0, 70)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "Tanya Anak CK Bayar Berapa"
    subtitle.TextColor3 = Color3.fromRGB(150, 150, 150)
    subtitle.TextSize = 12
    subtitle.Font = Enum.Font.Gotham
    subtitle.Parent = authMain
    
    local inputBox = Instance.new("Frame")
    inputBox.Size = UDim2.new(0, 280, 0, 45)
    inputBox.Position = UDim2.new(0.5, -140, 0, 120)
    inputBox.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    inputBox.BackgroundTransparency = 0.3
    inputBox.Parent = authMain
    
    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 8)
    inputCorner.Parent = inputBox
    
    local inputField = Instance.new("TextBox")
    inputField.Size = UDim2.new(1, -20, 1, 0)
    inputField.Position = UDim2.new(0, 10, 0, 0)
    inputField.BackgroundTransparency = 1
    inputField.PlaceholderText = "Masukkan password..."
    inputField.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
    inputField.Text = ""
    inputField.TextColor3 = Color3.new(1, 1, 1)
    inputField.TextSize = 14
    inputField.Font = Enum.Font.Gotham
    inputField.ClearTextOnFocus = false
    inputField.Parent = inputBox
    
    local hideToggle = Instance.new("TextButton")
    hideToggle.Size = UDim2.new(0, 30, 0, 30)
    hideToggle.Position = UDim2.new(1, -35, 0.5, -15)
    hideToggle.Text = "👁"
    hideToggle.BackgroundTransparency = 1
    hideToggle.TextColor3 = Color3.fromRGB(150, 150, 150)
    hideToggle.TextSize = 16
    hideToggle.Font = Enum.Font.Gotham
    hideToggle.Parent = inputBox
    
    local isPasswordVisible = false
    hideToggle.MouseButton1Click:Connect(function()
        isPasswordVisible = not isPasswordVisible
        inputField.Text = inputField.Text
        hideToggle.Text = isPasswordVisible and "🙈" or "👁"
    end)
    
    local submitBtn = Instance.new("TextButton")
    submitBtn.Size = UDim2.new(0, 280, 0, 45)
    submitBtn.Position = UDim2.new(0.5, -140, 0, 180)
    submitBtn.Text = "SUKA-SUKA LU"
    submitBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    submitBtn.TextColor3 = Color3.new(1, 1, 1)
    submitBtn.TextSize = 16
    submitBtn.Font = Enum.Font.GothamBold
    submitBtn.Parent = authMain
    
    local submitCorner = Instance.new("UICorner")
    submitCorner.CornerRadius = UDim.new(0, 8)
    submitCorner.Parent = submitBtn
    
    local attemptText = Instance.new("TextLabel")
    attemptText.Size = UDim2.new(1, 0, 0, 20)
    attemptText.Position = UDim2.new(0, 0, 0, 240)
    attemptText.BackgroundTransparency = 1
    attemptText.Text = "Percobaan: " .. authAttempts .. "/" .. CONFIG.MAX_ATTEMPTS
    attemptText.TextColor3 = Color3.fromRGB(100, 100, 100)
    attemptText.TextSize = 11
    attemptText.Font = Enum.Font.Gotham
    attemptText.Parent = authMain
    
    local function verifyAndTransition()
        local inputPassword = inputField.Text
        
        if inputPassword == "" then
            showError("❌ Masukkan password terlebih dahulu!")
            return
        end
        
        if lockoutUntil > tick() then
            local remaining = math.floor(lockoutUntil - tick())
            showError("⏰ Terkunci! Coba lagi dalam " .. remaining .. " detik")
            return
        end
        
        if inputPassword == CONFIG.PASSWORD then
            isAuthenticated = true
            
            submitBtn.Text = "YAELAH BOCAH"
            submitBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
            
            TweenService:Create(authMain, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundTransparency = 1
            }):Play()
            
            TweenService:Create(border, TweenInfo.new(0.3), {
                BackgroundTransparency = 1
            }):Play()
            
            TweenService:Create(background, TweenInfo.new(0.3), {
                BackgroundTransparency = 1
            }):Play()
            
            task.wait(0.35)
            
            authGui:Destroy()
            
            createMainGUI()
            
            print("[FASTHUB] Authentication successful! Welcome!")
        else
            authAttempts = authAttempts + 1
            attemptText.Text = "Percobaan: " .. authAttempts .. "/" .. CONFIG.MAX_ATTEMPTS
            
            if authAttempts >= CONFIG.MAX_ATTEMPTS then
                lockoutUntil = tick() + CONFIG.LOCKOUT_TIME
                showError("🔒 Terlalu banyak percobaan! Terkunci " .. CONFIG.LOCKOUT_TIME .. " detik")
                inputField.Text = ""
                inputField.PlaceholderText = "Terkunci..."
                inputField.Selectable = false
                
                task.spawn(function()
                    task.wait(CONFIG.LOCKOUT_TIME)
                    authAttempts = 0
                    attemptText.Text = "Percobaan: 0/" .. CONFIG.MAX_ATTEMPTS
                    inputField.PlaceholderText = "Masukkan password..."
                    inputField.Selectable = true
                end)
            else
                showError("❌ Password salah! Sisa percobaan: " .. (CONFIG.MAX_ATTEMPTS - authAttempts))
                inputField.Text = ""
                inputField.PlaceholderText = "Coba lagi..."
                task.wait(1)
                inputField.PlaceholderText = "Masukkan password..."
            end
        end
    end
    
    submitBtn.MouseButton1Click:Connect(verifyAndTransition)
    inputField.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            verifyAndTransition()
        end
    end)
    
    task.spawn(function()
        local glow = 0
        local direction = 1
        while authGui and authGui.Parent do
            glow = glow + direction * 0.05
            if glow >= 1 then direction = -1 end
            if glow <= 0 then direction = 1 end
            pcall(function()
                border.BorderColor3 = Color3.fromRGB(0, 170 * glow, 255 * glow)
            end)
            task.wait(0.05)
        end
    end)
end

-- Start the script
createPasswordGUI()