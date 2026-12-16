
--==================================================
-- N1K HUB PREMIUM | PARTE 1/3
-- CORE + INTERFACE
-- Roblox Studio | LocalScript
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local N1K = {}
_G.N1K_HUB = N1K

N1K.Connections = {}
N1K.Objects = {}
N1K.State = {
    Open = true,
    Running = true,
    Minimized = false,
    AimAssist = false,
    ESP = false,
    Names = false,
    TriggerAssist = false,
    FOV = 120
}

N1K.Theme = {
    Background = Color3.fromRGB(9, 11, 20),
    Panel = Color3.fromRGB(17, 20, 34),
    Secondary = Color3.fromRGB(27, 31, 50),
    Blue = Color3.fromRGB(40, 145, 255),
    Purple = Color3.fromRGB(145, 75, 255),
    White = Color3.fromRGB(240, 243, 255),
    Muted = Color3.fromRGB(140, 150, 175),
    Green = Color3.fromRGB(45, 220, 145),
    Red = Color3.fromRGB(240, 75, 95)
}

local Theme = N1K.Theme

function N1K.Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(N1K.Connections, connection)
    return connection
end

function N1K.Create(class, properties, parent)
    local object = Instance.new(class)

    for key, value in pairs(properties or {}) do
        object[key] = value
    end

    object.Parent = parent
    table.insert(N1K.Objects, object)

    return object
end

function N1K.Tween(object, properties, duration)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.2,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        ),
        properties
    )
    tween:Play()
    return tween
end

function N1K.Round(object, radius)
    N1K.Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, object)
end

function N1K.Stroke(object, color)
    N1K.Create("UIStroke", {
        Color = color or Theme.Blue,
        Thickness = 1,
        Transparency = 0.35
    }, object)
end

-- SCREEN

local Screen = N1K.Create("ScreenGui", {
    Name = "N1K_Premium",
    ResetOnSpawn = false,
    IgnoreGuiInset = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

N1K.Screen = Screen

-- MAIN WINDOW

local Main = N1K.Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(570, 390),
    Position = UDim2.new(0.5, -285, 0.5, -195),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, Screen)

N1K.Round(Main, 14)
N1K.Stroke(Main, Theme.Purple)

N1K.Main = Main

-- HEADER

local Header = N1K.Create("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

N1K.Round(Header, 12)

N1K.Create("TextLabel", {
    Position = UDim2.fromOffset(17, 5),
    Size = UDim2.fromOffset(220, 30),
    BackgroundTransparency = 1,
    Text = "N1K HUB",
    TextColor3 = Theme.White,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

N1K.Create("TextLabel", {
    Position = UDim2.fromOffset(19, 34),
    Size = UDim2.fromOffset(250, 14),
    BackgroundTransparency = 1,
    Text = "PREMIUM DEVELOPMENT SYSTEM",
    TextColor3 = Theme.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Minimize = N1K.Create("TextButton", {
    Position = UDim2.new(1, -76, 0, 14),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = Theme.Secondary,
    Text = "−",
    TextColor3 = Theme.White,
    TextSize = 19,
    Font = Enum.Font.GothamBold
}, Header)

N1K.Round(Minimize, 7)

local Close = N1K.Create("TextButton", {
    Position = UDim2.new(1, -40, 0, 14),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = Color3.fromRGB(80, 30, 48),
    Text = "×",
    TextColor3 = Theme.White,
    TextSize = 18,
    Font = Enum.Font.GothamBold
}, Header)

N1K.Round(Close, 7)

-- SIDEBAR

local Sidebar = N1K.Create("Frame", {
    Position = UDim2.fromOffset(12, 70),
    Size = UDim2.new(0, 145, 1, -82),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

N1K.Round(Sidebar, 10)

N1K.Create("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

N1K.Create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, Sidebar)

-- CONTENT

local Content = N1K.Create("Frame", {
    Position = UDim2.fromOffset(168, 70),
    Size = UDim2.new(1, -180, 1, -82),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

N1K.Round(Content, 10)

function N1K.CreateTab(name)
    local page = N1K.Create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Blue,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new()
    }, Content)

    N1K.Create("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12)
    }, page)

    N1K.Create("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    local button = N1K.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Theme.Secondary,
        Text = name,
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, Sidebar)

    N1K.Round(button, 8)

    N1K.Connect(button.MouseButton1Click, function()
        for _, child in ipairs(Content:GetChildren()) do
            if child:IsA("ScrollingFrame") then
                child.Visible = false
            end
        end

        page.Visible = true

        for _, child in ipairs(Sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                N1K.Tween(child, {
                    BackgroundColor3 = child == button
                        and Theme.Blue or Theme.Secondary
                })
            end
        end
    end)

    return page
end

N1K.CombatPage = N1K.CreateTab("COMBATE")
N1K.UtilityPage = N1K.CreateTab("UTILIDADES")

N1K.CombatPage.Visible = true
N1K.UtilityPage.Visible = false

-- FLOATING BUTTON

local Floating = N1K.Create("TextButton", {
    Name = "N1K_Floating",
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 18, 0.5, -27),
    BackgroundColor3 = Theme.Panel,
    Text = "N1K",
    TextColor3 = Theme.White,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Screen)

N1K.Round(Floating, 18)
N1K.Stroke(Floating, Theme.Blue)

-- DRAG MAIN WINDOW

local function MakeDraggable(handle, target)
    local dragging = false
    local startInput
    local startPosition

    N1K.Connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPosition = target.Position
        end
    end)

    N1K.Connect(UIS.InputChanged, function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - startInput

            target.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    N1K.Connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

MakeDraggable(Header, Main)
MakeDraggable(Floating, Floating)

-- MENU CONTROLLER

function N1K.SetMenuVisible(visible)
    if not N1K.State.Running then return end

    N1K.State.Open = visible

    if visible then
        Main.Visible = true
        Main.Size = UDim2.fromOffset(0, 0)

        N1K.Tween(Main, {
            Size = UDim2.fromOffset(570, 390)
        }, 0.25)
    else
        N1K.Tween(Main, {
            Size = UDim2.fromOffset(0, 0)
        }, 0.2)

        task.delay(0.21, function()
            if N1K.State.Running and not N1K.State.Open then
                Main.Visible = false
            end
        end)
    end
end

N1K.Connect(Floating.MouseButton1Click, function()
    N1K.SetMenuVisible(not N1K.State.Open)
end)

N1K.Connect(Minimize.MouseButton1Click, function()
    N1K.SetMenuVisible(false)
end)

N1K.Connect(Close.MouseButton1Click, function()
    if N1K.Shutdown then
        N1K.Shutdown()
    else
        N1K.State.Running = false
        Screen:Destroy()
    end
end)

N1K.Connect(UIS.InputBegan, function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        N1K.SetMenuVisible(not N1K.State.Open)
    end
end)

print("[N1K] Parte 1 carregada.")
--==================================================
-- N1K HUB PREMIUM | PARTE 2/3
-- COMBAT + TRAINING SYSTEMS
--==================================================

local N1K = _G.N1K_HUB
assert(N1K and N1K.State.Running, "Execute a Parte 1 primeiro.")

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Theme = N1K.Theme
local State = N1K.State

local ESPObjects = {}
local CurrentTarget = nil
local CombatConnection = nil

-- UI SECTION

local function Section(parent, text)
    N1K.Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 27),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Blue,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent)
end

-- TOGGLE COMPONENT

local function Toggle(parent, title, key, callback)
    local frame = N1K.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 43),
        BackgroundColor3 = Theme.Secondary,
        BorderSizePixel = 0
    }, parent)

    N1K.Round(frame, 8)

    N1K.Create("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -95, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)

    local button = N1K.Create("TextButton", {
        Position = UDim2.new(1, -72, 0.5, -12),
        Size = UDim2.fromOffset(60, 24),
        BackgroundColor3 = Theme.Red,
        Text = "OFF",
        TextColor3 = Theme.White,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, frame)

    N1K.Round(button, 7)

    local function Refresh()
        local enabled = State[key] == true

        button.Text = enabled and "ON" or "OFF"

        N1K.Tween(button, {
            BackgroundColor3 = enabled and Theme.Green or Theme.Red
        }, 0.15)

        if callback then callback(enabled) end
    end

    N1K.Connect(button.MouseButton1Click, function()
        State[key] = not State[key]
        Refresh()
    end)

    Refresh()
end

-- SLIDER COMPONENT

local function Slider(parent, title, key, minimum, maximum)
    local frame = N1K.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 65),
        BackgroundColor3 = Theme.Secondary,
        BorderSizePixel = 0
    }, parent)

    N1K.Round(frame, 8)

    local label = N1K.Create("TextLabel", {
        Position = UDim2.fromOffset(12, 5),
        Size = UDim2.new(1, -24, 0, 22),
        BackgroundTransparency = 1,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)

    local bar = N1K.Create("Frame", {
        Position = UDim2.fromOffset(12, 39),
        Size = UDim2.new(1, -24, 0, 7),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0
    }, frame)

    N1K.Round(bar, 5)

    local fill = N1K.Create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = Theme.Blue,
        BorderSizePixel = 0
    }, bar)

    N1K.Round(fill, 5)

    local knob = N1K.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0
    }, bar)

    N1K.Round(knob, 10)

    local dragging = false

    local function SetValue(value)
        value = math.clamp(value, minimum, maximum)
        value = math.floor(value)

        State[key] = value

        local alpha = (value - minimum) / (maximum - minimum)

        fill.Size = UDim2.fromScale(alpha, 1)
        knob.Position = UDim2.fromScale(alpha, 0.5)
        label.Text = title .. ": " .. value
    end

    local function Update(input)
        local alpha = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X)
            / bar.AbsoluteSize.X,
            0, 1
        )

        SetValue(minimum + alpha * (maximum - minimum))
    end

    N1K.Connect(bar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            Update(input)
        end
    end)

    N1K.Connect(UIS.InputChanged, function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            Update(input)
        end
    end)

    N1K.Connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    SetValue(State[key] or minimum)
end

-- COMBAT CONTROLS

Section(N1K.CombatPage, "SISTEMAS DE TREINAMENTO")

Toggle(N1K.CombatPage, "Assistência de mira NPC", "AimAssist")
Toggle(N1K.CombatPage, "ESP Box", "ESP")
Toggle(N1K.CombatPage, "Nomes dos alvos", "Names")
Toggle(N1K.CombatPage, "Indicador de alvo", "TriggerAssist")

Slider(N1K.CombatPage, "Raio FOV", "FOV", 30, 300)

-- FOV CIRCLE

local Circle = N1K.Create("Frame", {
    Name = "N1K_FOV",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(State.FOV * 2, State.FOV * 2),
    BackgroundTransparency = 1,
    Visible = true
}, N1K.Screen)

N1K.Round(Circle, 500)

local CircleStroke = N1K.Create("UIStroke", {
    Color = Theme.Blue,
    Thickness = 1.5,
    Transparency = 0.2
}, Circle)

-- VISUAL TARGET INDICATOR

local Indicator = N1K.Create("TextLabel", {
    Name = "N1K_TargetIndicator",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 20),
    Size = UDim2.fromOffset(220, 30),
    BackgroundColor3 = Theme.Panel,
    BackgroundTransparency = 0.1,
    Text = "NENHUM ALVO",
    TextColor3 = Theme.Muted,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    Visible = false
}, N1K.Screen)

N1K.Round(Indicator, 8)
N1K.Stroke(Indicator, Theme.Blue)

-- NPC VALIDATION

local function GetNPCs()
    local result = {}

    for _, npc in ipairs(CollectionService:GetTagged("N1K_Target")) do
        if npc:IsA("Model") and npc ~= Player.Character then
            local humanoid = npc:FindFirstChildOfClass("Humanoid")
            local root = npc:FindFirstChild("HumanoidRootPart")
            local head = npc:FindFirstChild("Head")

            if humanoid and root and head and humanoid.Health > 0 then
                table.insert(result, npc)
            end
        end
    end

    return result
end

-- TARGET SELECTION

local function GetBestTarget()
    local bestTarget = nil
    local bestDistance = State.FOV

    local viewport = Camera.ViewportSize
    local center = Vector2.new(viewport.X / 2, viewport.Y / 2)

    for _, npc in ipairs(GetNPCs()) do
        local head = npc:FindFirstChild("Head")

        if head then
            local screenPosition, visible =
                Camera:WorldToViewportPoint(head.Position)

            if visible and screenPosition.Z > 0 then
                local distance = (
                    Vector2.new(screenPosition.X, screenPosition.Y)
                    - center
                ).Magnitude

                if distance < bestDistance then
                    bestDistance = distance
                    bestTarget = npc
                end
            end
        end
    end

    return bestTarget
end

-- ESP MANAGEMENT

local function RemoveESP(npc)
    local data = ESPObjects[npc]

    if data then
        if data.Highlight then
            data.Highlight:Destroy()
        end

        if data.Billboard then
            data.Billboard:Destroy()
        end

        ESPObjects[npc] = nil
    end
end

local function CreateESP(npc)
    if ESPObjects[npc] then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "N1K_TrainingHighlight"
    highlight.Adornee = npc
    highlight.FillColor = Theme.Blue
    highlight.OutlineColor = Theme.Purple
    highlight.FillTransparency = 0.85
    highlight.OutlineTransparency = 0
    highlight.Enabled = true
    highlight.Parent = N1K.Screen

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "N1K_TargetName"
    billboard.Adornee = npc:FindFirstChild("Head")
    billboard.Size = UDim2.fromOffset(150, 28)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = State.Names
    billboard.Parent = N1K.Screen

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = npc.Name
    text.TextColor3 = Theme.White
    text.TextStrokeTransparency = 0.2
    text.TextSize = 12
    text.Font = Enum.Font.GothamBold
    text.Parent = billboard

    ESPObjects[npc] = {
        Highlight = highlight,
        Billboard = billboard
    }
end

local function UpdateESP()
    local active = {}

    for _, npc in ipairs(GetNPCs()) do
        active[npc] = true

        if State.ESP then
            CreateESP(npc)
        end

        local data = ESPObjects[npc]

        if data then
            data.Highlight.Enabled = State.ESP
            data.Billboard.Enabled = State.Names
        end
    end

    for npc in pairs(ESPObjects) do
        if not active[npc] or (not State.ESP and not State.Names) then
            RemoveESP(npc)
        end
    end
end

-- MAIN COMBAT UPDATE

local elapsed = 0

CombatConnection = N1K.Connect(RunService.RenderStepped, function(dt)
    if not State.Running then return end

    elapsed += dt

    Circle.Position = UDim2.fromOffset(
        Camera.ViewportSize.X / 2,
        Camera.ViewportSize.Y / 2
    )

    Circle.Size = UDim2.fromOffset(
        State.FOV * 2,
        State.FOV * 2
    )

    Circle.Visible = State.Open

    if elapsed >= 0.1 then
        elapsed = 0
        UpdateESP()
    end

    CurrentTarget = GetBestTarget()

    if CurrentTarget then
        Indicator.Text = "ALVO: " .. CurrentTarget.Name
        Indicator.TextColor3 = Theme.Green
    else
        Indicator.Text = "NENHUM ALVO"
        Indicator.TextColor3 = Theme.Muted
    end

    Indicator.Visible = State.TriggerAssist and State.Open

    -- Assistência exclusiva para NPCs de treinamento.
    if State.AimAssist and CurrentTarget then
        local head = CurrentTarget:FindFirstChild("Head")

        if head then
            local desired = CFrame.lookAt(
                Camera.CFrame.Position,
                head.Position
            )

            Camera.CFrame = Camera.CFrame:Lerp(
                desired,
                math.clamp(dt * 5, 0, 1)
            )
        end
    end
end)

print("[N1K] Parte 2 carregada.")
--==================================================
-- N1K HUB PREMIUM | PARTE 3/3
-- UTILITIES + CLEANUP
--==================================================

local N1K = _G.N1K_HUB
assert(N1K and N1K.State.Running, "Execute as Partes 1 e 2.")

local Theme = N1K.Theme
local State = N1K.State

local function Section(parent, title)
    N1K.Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 27),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.Blue,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent)
end

local function ActionButton(parent, title, callback)
    local button = N1K.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 43),
        BackgroundColor3 = Theme.Secondary,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, parent)

    N1K.Round(button, 8)
    N1K.Stroke(button, Theme.Blue)

    N1K.Connect(button.MouseButton1Click, function()
        N1K.Tween(button, {
            BackgroundColor3 = Theme.Blue
        }, 0.1)

        task.delay(0.15, function()
            if button.Parent then
                N1K.Tween(button, {
                    BackgroundColor3 = Theme.Secondary
                }, 0.15)
            end
        end)

        if callback then
            callback()
        end
    end)

    return button
end

-- UTILITIES PAGE

Section(N1K.UtilityPage, "CONTROLES DO SISTEMA")

ActionButton(N1K.UtilityPage, "ESCONDER / MOSTRAR MENU", function()
    N1K.SetMenuVisible(not State.Open)
end)

ActionButton(N1K.UtilityPage, "REINICIAR CONFIGURAÇÕES", function()
    State.AimAssist = false
    State.ESP = false
    State.Names = false
    State.TriggerAssist = false
    State.FOV = 120

    -- Reinicia os controles recriando a interface.
    -- Para aplicar todos os estados, use o botão de
    -- reinicialização do próprio ambiente.
    print("[N1K] Estados reiniciados.")
end)

ActionButton(N1K.UtilityPage, "DIAGNÓSTICO DO SISTEMA", function()
    local connections = 0

    for _, connection in ipairs(N1K.Connections) do
        if connection.Connected then
            connections += 1
        end
    end

    print("======= N1K DIAGNOSTIC =======")
    print("Sistema ativo:", State.Running)
    print("Menu aberto:", State.Open)
    print("Assistência:", State.AimAssist)
    print("ESP:", State.ESP)
    print("Nomes:", State.Names)
    print("FOV:", State.FOV)
    print("Conexões ativas:", connections)
    print("==============================")
end)

Section(N1K.UtilityPage, "INFORMAÇÕES")

local Status = N1K.Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = Theme.Secondary,
    Text = "N1K HUB PREMIUM\nSistema operacional\nRoblox Studio",
    TextColor3 = Theme.Green,
    TextSize = 12,
    Font = Enum.Font.GothamMedium
}, N1K.UtilityPage)

N1K.Round(Status, 8)

ActionButton(N1K.UtilityPage, "ENCERRAR N1K HUB", function()
    if N1K.Shutdown then
        N1K.Shutdown()
    end
end)

-- SAFE SHUTDOWN

function N1K.Shutdown()
    if not State.Running then return end

    State.Running = false
    State.Open = false

    -- Desconecta todos os eventos registrados.
    for _, connection in ipairs(N1K.Connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end

    table.clear(N1K.Connections)

    -- Remove elementos registrados.
    for _, object in ipairs(N1K.Objects) do
        if object and object.Parent then
            object:Destroy()
        end
    end

    table.clear(N1K.Objects)

    -- Remove interface inteira.
    if N1K.Screen then
        N1K.Screen:Destroy()
    end

    if _G.N1K_HUB == N1K then
        _G.N1K_HUB = nil
    end

    print("[N1K] Sistema encerrado e recursos liberados.")
end

print("[N1K] Parte 3 carregada.")
print("[N1K] HUB PREMIUM inicializado.")
