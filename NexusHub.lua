--!nocheck
--============================================================
-- PARTE 1 — CORE
-- Serviços, Maid, Tema, helpers primitivos
--============================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local TweenService     = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

--============================================================
-- MAID — cleanup centralizado (conexões, instâncias, tasks)
--============================================================
local Maid = {}
Maid.__index = Maid

function Maid.new()
    return setmetatable({ _tasks = {} }, Maid)
end

function Maid:Give(item)
    table.insert(self._tasks, item)
    return item
end

function Maid:DoCleaning()
    local tasks = self._tasks
    self._tasks = {}
    for i = #tasks, 1, -1 do
        local item = tasks[i]
        local kind = typeof(item)
        if kind == "function" then
            pcall(item)
        elseif kind == "RBXScriptConnection" then
            pcall(function() item:Disconnect() end)
        elseif kind == "Instance" then
            pcall(function() item:Destroy() end)
        end
    end
end

--============================================================
-- TEMA — design tokens centralizados
--============================================================
local Theme = {
    Background     = Color3.fromRGB(12, 12, 20),
    Surface        = Color3.fromRGB(20, 20, 32),
    SurfaceHover   = Color3.fromRGB(28, 28, 44),
    SurfaceActive  = Color3.fromRGB(36, 36, 56),
    Border         = Color3.fromRGB(42, 42, 64),
    Accent         = Color3.fromRGB(0, 170, 255),
    Accent2        = Color3.fromRGB(160, 60, 255),
    Text           = Color3.fromRGB(238, 240, 250),
    TextDim        = Color3.fromRGB(140, 145, 170),
    TextMuted      = Color3.fromRGB(85, 90, 115),
    Danger         = Color3.fromRGB(255, 70, 90),
}

local function gradientSeq()
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(1, Theme.Accent2),
    })
end

--============================================================
-- HELPERS — criação e decoração de instâncias
--============================================================
local function Create(className, props)
    local inst = Instance.new(className)
    if props then
        local parent = props.Parent
        for k, v in pairs(props) do
            if k ~= "Parent" then
                inst[k] = v
            end
        end
        if parent then inst.Parent = parent end
    end
    return inst
end

local function Tween(instance, properties, duration, style, direction)
    local info = TweenInfo.new(
        duration or 0.22,
        style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(instance, info, properties)
    t:Play()
    return t
end

local function Corner(parent, radius)
    return Create("UICorner", {
        CornerRadius = radius or UDim.new(0, 8),
        Parent = parent,
    })
end

local function Stroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color or Theme.Border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function Padding(parent, all)
    return Create("UIPadding", {
        PaddingTop = UDim.new(0, all),
        PaddingBottom = UDim.new(0, all),
        PaddingLeft = UDim.new(0, all),
        PaddingRight = UDim.new(0, all),
        Parent = parent,
    })
end

local function Gradient(parent, rotation)
    return Create("UIGradient", {
        Color = gradientSeq(),
        Rotation = rotation or 0,
        Parent = parent,
    })
end

--============================================================
-- ACCESSORS DE ESTADO DE JOGO
--============================================================
local function GetHumanoid()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function GetCamera()
    return workspace.CurrentCamera
end
--!nocheck
--============================================================
-- PARTE 2 — SYSTEMS
-- Drag/Resize, State, Features, Resets
--============================================================

--============================================================
-- DRAG — arrastar painel por qualquer área designada
--============================================================
local function MakeDraggable(panel, dragArea)
    local dragging = false
    local dragStart, startPos

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = panel.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

--============================================================
-- RESIZE — redimensionar pelo handle no canto inferior direito
--============================================================
local function MakeResizable(panel, handle, minW, minH, maxW, maxH)
    local resizing = false
    local startSize, startInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            resizing = true
            startSize = panel.Size
            startInput = input.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    resizing = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            local newW = math.clamp(startSize.X.Offset + delta.X, minW, maxW)
            local newH = math.clamp(startSize.Y.Offset + delta.Y, minH, maxH)
            panel.Size = UDim2.new(startSize.X.Scale, newW, startSize.Y.Scale, newH)
        end
    end)
end

--============================================================
-- STATE — fonte única de verdade
--============================================================
local State = {
    FOV          = 70,
    TimeOfDay    = 14,
    Fullbright   = false,
    FogDisabled  = false,
    WalkSpeed    = 16,
    JumpPower    = 50,
    InfiniteJump = false,
    AutoJump     = false,
}

--============================================================
-- FEATURES — aplicadores reais (efeitos observáveis)
--============================================================
local Features = {}
local savedLighting = {}

function Features.ApplyFOV()
    local cam = GetCamera()
    if cam then
        cam.FieldOfView = State.FOV
    end
end

function Features.ApplyTimeOfDay()
    if State.Fullbright then return end
    Lighting.ClockTime = State.TimeOfDay
end

function Features.ApplyFullbright(enabled)
    if enabled then
        savedLighting.ClockTime      = Lighting.ClockTime
        savedLighting.Brightness     = Lighting.Brightness
        savedLighting.Ambient        = Lighting.Ambient
        savedLighting.OutdoorAmbient = Lighting.OutdoorAmbient
        savedLighting.FogEnd         = Lighting.FogEnd

        Lighting.ClockTime      = 14
        Lighting.Brightness     = 3
        Lighting.Ambient        = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.FogEnd         = 100000
    else
        if savedLighting.ClockTime then
            Lighting.ClockTime      = savedLighting.ClockTime
            Lighting.Brightness     = savedLighting.Brightness
            Lighting.Ambient        = savedLighting.Ambient
            Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
            Lighting.FogEnd         = savedLighting.FogEnd
        end
    end
end

function Features.ApplyFog(disabled)
    if disabled then
        savedLighting.FogEndBackup = savedLighting.FogEndBackup or Lighting.FogEnd
        Lighting.FogEnd = 100000
    else
        if savedLighting.FogEndBackup then
            Lighting.FogEnd = savedLighting.FogEndBackup
        end
    end
end

function Features.ApplyWalkSpeed()
    local humanoid = GetHumanoid()
    if humanoid then
        humanoid.WalkSpeed = State.WalkSpeed
    end
end

function Features.ApplyJumpPower()
    local humanoid = GetHumanoid()
    if humanoid then
        humanoid.JumpPower = State.JumpPower
    end
end

function Features.ApplyVisualAll()
    Features.ApplyFOV()
    if State.Fullbright then
        Features.ApplyFullbright(true)
    else
        Features.ApplyTimeOfDay()
    end
    if State.FogDisabled then
        Features.ApplyFog(true)
    end
end

function Features.ApplyCharacterAll()
    Features.ApplyWalkSpeed()
    Features.ApplyJumpPower()
end

function Features.ResetCharacter()
    local humanoid = GetHumanoid()
    if humanoid then
        humanoid.Health = 0
    end
end

--============================================================
-- UI REFS — tabela populada na Parte 4, usada pelos resets
--============================================================
local UI = {}

--============================================================
-- RESETS — restauram estado e sincronizam controles visuais
--============================================================
function Features.ResetVisuals()
    State.FOV         = 70
    State.TimeOfDay   = 14
    State.Fullbright  = false
    State.FogDisabled = false

    if UI.fovSlider        then UI.fovSlider.SetValue(70, true)        end
    if UI.todSlider        then UI.todSlider.SetValue(14, true)        end
    if UI.fullbrightToggle then UI.fullbrightToggle.SetState(false, true) end
    if UI.fogToggle        then UI.fogToggle.SetState(false, true)     end

    Features.ApplyVisualAll()
end

function Features.ResetCharacterSettings()
    State.WalkSpeed    = 16
    State.JumpPower    = 50
    State.InfiniteJump = false
    State.AutoJump     = false

    if UI.walkSlider     then UI.walkSlider.SetValue(16, true)        end
    if UI.jumpSlider     then UI.jumpSlider.SetValue(50, true)        end
    if UI.infJumpToggle  then UI.infJumpToggle.SetState(false, true)  end
    if UI.autoJumpToggle then UI.autoJumpToggle.SetState(false, true) end

    Features.ApplyCharacterAll()
end
--!nocheck
--============================================================
-- PARTE 3 — BUILDERS
-- Componentes visuais reutilizáveis
--============================================================

--============================================================
-- SECTION — cabeçalho de seção com linha gradiente
--============================================================
local function CreateSection(parent, title)
    local section = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
        Parent = parent,
    })

    Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = section,
    })

    local line = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -3),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = section,
    })
    Gradient(line, 0)

    return section
end

--============================================================
-- TOGGLE — switch animado com estado
-- Retorno: { Row, SetState(state, silent), GetState() }
--============================================================
local function CreateToggle(parent, opts)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
        Parent = parent,
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = opts.label,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })

    local state = opts.default or false

    local track = Create("Frame", {
        Size = UDim2.new(0, 44, 0, 22),
        Position = UDim2.new(1, -44, 0.5, -11),
        BackgroundColor3 = state and Theme.Accent or Theme.SurfaceHover,
        BorderSizePixel = 0,
        Parent = row,
    })
    Corner(track, UDim.new(1, 0))

    local thumb = Create("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = state and UDim2.new(1, -19, 0.5, -8)
                       or UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Parent = track,
    })
    Corner(thumb, UDim.new(1, 0))

    local function setState(newState, silent)
        state = newState
        Tween(track, {
            BackgroundColor3 = state and Theme.Accent or Theme.SurfaceHover,
        }, 0.15)
        Tween(thumb, {
            Position = state and UDim2.new(1, -19, 0.5, -8)
                             or UDim2.new(0, 3, 0.5, -8),
        }, 0.15)
        if not silent and opts.onChange then
            local ok, err = pcall(opts.onChange, state)
            if not ok then warn("[Panel] Toggle error:", err) end
        end
    end

    local hitbox = Create("TextButton", {
        Size = UDim2.new(0, 52, 0, 30),
        Position = UDim2.new(1, -52, 0.5, -15),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Parent = row,
    })

    hitbox.Activated:Connect(function()
        setState(not state, false)
    end)

    return { Row = row, SetState = setState, GetState = function() return state end }
end

--============================================================
-- SLIDER — trilho + thumb + valor, snap ao step, mouse/touch
-- Retorno: { Row, SetValue(v, silent), GetValue() }
--============================================================
local function CreateSlider(parent, opts)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        Parent = parent,
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -70, 0, 18),
        BackgroundTransparency = 1,
        Text = opts.label,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })

    local valueLabel = Create("TextLabel", {
        Size = UDim2.new(0, 70, 0, 18),
        Position = UDim2.new(1, -70, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = row,
    })

    local track = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 4),
        Position = UDim2.new(0, 0, 0, 32),
        BackgroundColor3 = Theme.SurfaceHover,
        BorderSizePixel = 0,
        Parent = row,
    })
    Corner(track, UDim.new(1, 0))

    local fill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = track,
    })
    Corner(fill, UDim.new(1, 0))
    Gradient(fill, 0)

    local thumb = Create("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, -7, 0.5, -7),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = track,
    })
    Corner(thumb, UDim.new(1, 0))

    local value = opts.default or opts.min

    local function format(v)
        if opts.formatValue then return opts.formatValue(v) end
        if opts.step and opts.step < 1 then
            return string.format("%.2f", v)
        end
        return tostring(math.floor(v + 0.5))
    end

    local function updateVisual()
        local alpha = (value - opts.min) / (opts.max - opts.min)
        alpha = math.clamp(alpha, 0, 1)
        fill.Size       = UDim2.new(alpha, 0, 1, 0)
        thumb.Position  = UDim2.new(alpha, -7, 0.5, -7)
        valueLabel.Text = format(value)
    end

    local function setValue(v, silent)
        if opts.step and opts.step > 0 then
            v = math.floor((v - opts.min) / opts.step + 0.5) * opts.step + opts.min
        end
        v = math.clamp(v, opts.min, opts.max)
        if v == value then return end
        value = v
        updateVisual()
        if not silent and opts.onChange then
            local ok, err = pcall(opts.onChange, value)
            if not ok then warn("[Panel] Slider error:", err) end
        end
    end

    updateVisual()

    local sliding = false
    local function updateFromInput(posX)
        local trackPos  = track.AbsolutePosition.X
        local trackSize = track.AbsoluteSize.X
        if trackSize <= 0 then return end
        local alpha = math.clamp((posX - trackPos) / trackSize, 0, 1)
        local v = opts.min + alpha * (opts.max - opts.min)
        setValue(v)
    end

    local hitbox = Create("TextButton", {
        Size = UDim2.new(1, 20, 0, 22),
        Position = UDim2.new(0, -10, 0, 23),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Parent = row,
    })

    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            updateFromInput(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)

    return { Row = row, SetValue = setValue, GetValue = function() return value end }
end

--============================================================
-- BUTTON — botão com hover animado e estilos
--============================================================
local function CreateButton(parent, opts)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = opts.style == "danger" and Theme.Danger or Theme.SurfaceActive,
        BorderSizePixel = 0,
        Text = opts.label,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        Parent = parent,
    })
    Corner(btn, UDim.new(0, 6))
    Stroke(btn, Theme.Border, 1, 0.4)

    btn.MouseEnter:Connect(function()
        Tween(btn, {
            BackgroundColor3 = opts.style == "danger"
                and Color3.fromRGB(220, 60, 80)
                or Theme.Accent,
        }, 0.15)
    end)

    btn.MouseLeave:Connect(function()
        Tween(btn, {
            BackgroundColor3 = opts.style == "danger"
                and Theme.Danger
                or Theme.SurfaceActive,
        }, 0.15)
    end)

    btn.Activated:Connect(function()
        local ok, err = pcall(opts.onClick)
        if not ok then warn("[Panel] Button error:", err) end
    end)

    return btn
end
--!nocheck
--============================================================
-- PARTE 4 — MAIN
-- BuildPanel, inicialização, eventos, cleanup
--============================================================

local function BuildPanel()
    -- Limpeza idempotente: recarregar o script não duplica painel
    local oldPanel = LocalPlayer.PlayerGui:FindFirstChild("PremiumPanel")
    if oldPanel then oldPanel:Destroy() end

    local screenGui = Create("ScreenGui", {
        Name = "PremiumPanel",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = LocalPlayer:WaitForChild("PlayerGui"),
    })

    local HEADER_H     = 42
    local TABBAR_H     = 40
    local EXPANDED_H   = 560
    local COLLAPSED_H  = HEADER_H
    local MIN_W        = 400
    local MIN_H        = 320

    local panel = Create("Frame", {
        Name = "Panel",
        Size = UDim2.new(0, 480, 0, EXPANDED_H),
        Position = UDim2.new(0.5, -240, 0.5, -280),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = screenGui,
    })
    Corner(panel, UDim.new(0, 10))
    local panelStroke = Stroke(panel, Theme.Border, 1, 0)

    -- Glow no topo
    local glow = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = panel,
    })
    Gradient(glow, 0)

    -- ---------- HEADER ----------
    local header = Create("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, HEADER_H),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Parent = panel,
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -80, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = "PREMIUM PANEL",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = header,
    })

    local minimizeBtn = Create("TextButton", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -36, 0.5, -14),
        BackgroundColor3 = Theme.SurfaceHover,
        BorderSizePixel = 0,
        Text = "—",
        TextColor3 = Theme.TextDim,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
        Parent = header,
    })
    Corner(minimizeBtn, UDim.new(0, 6))

    -- ---------- TAB BAR ----------
    local tabBar = Create("Frame", {
        Name = "TabBar",
        Size = UDim2.new(1, 0, 0, TABBAR_H),
        Position = UDim2.new(0, 0, 0, HEADER_H),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Parent = panel,
    })

    Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = tabBar,
    })

    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tabBar,
    })

    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 10),
        Parent = tabBar,
    })

    -- ---------- CONTENT AREA ----------
    local contentArea = Create("Frame", {
        Name = "ContentArea",
        Size = UDim2.new(1, 0, 0, EXPANDED_H - HEADER_H - TABBAR_H),
        Position = UDim2.new(0, 0, 0, HEADER_H + TABBAR_H),
        BackgroundTransparency = 1,
        Parent = panel,
    })

    -- ---------- RESIZE HANDLE ----------
    local resizeHandle = Create("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(1, -16, 1, -16),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.6,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = panel,
    })
    Corner(resizeHandle, UDim.new(0, 4))

    -- ---------- TABS ----------
    local tabs = {}
    local activeTab = nil

    local function switchTab(name)
        if activeTab == name then return end
        activeTab = name
        for tabName, tab in pairs(tabs) do
            local isActive = (tabName == name)
            tab.Content.Visible = isActive
            Tween(tab.Button, {
                BackgroundColor3 = isActive and Theme.SurfaceActive or Theme.Surface,
            }, 0.15)
            Tween(tab.Button.TextLabel, {
                TextColor3 = isActive and Theme.Accent or Theme.TextDim,
            }, 0.15)
            tab.Indicator.Visible = isActive
        end
    end

    local function createTab(name, layoutOrder)
        local btn = Create("TextButton", {
            Size = UDim2.new(0, 110, 0, TABBAR_H - 12),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = layoutOrder,
            Parent = tabBar,
        })
        Corner(btn, UDim.new(0, 6))

        local textLabel = Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.TextDim,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            Parent = btn,
        })

        local indicator = Create("Frame", {
            Size = UDim2.new(1, -20, 0, 2),
            Position = UDim2.new(0, 10, 1, -2),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            Parent = btn,
        })
        Gradient(indicator, 0)

        local content = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = Theme.Border,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            Parent = contentArea,
        })

        Create("UIListLayout", {
            Padding = UDim.new(0, 12),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = content,
        })
        Create("UIPadding", {
            PaddingTop    = UDim.new(0, 14),
            PaddingBottom = UDim.new(0, 14),
            PaddingLeft   = UDim.new(0, 16),
            PaddingRight  = UDim.new(0, 16),
            Parent = content,
        })

        btn.Activated:Connect(function() switchTab(name) end)

        tabs[name] = {
            Button = btn,
            TextLabel = textLabel,
            Indicator = indicator,
            Content = content,
        }
        return content
    end

    -- ============================================================
    -- ABA 1: VISUAL
    -- ============================================================
    local visualContent = createTab("Visual", 1)

    CreateSection(visualContent, "CÂMERA").LayoutOrder = 1

    local fovCtrl = CreateSlider(visualContent, {
        label = "Field of View",
        min = 60, max = 120, step = 1, default = State.FOV,
        onChange = function(v)
            State.FOV = v
            Features.ApplyFOV()
        end,
    })
    fovCtrl.Row.LayoutOrder = 2
    UI.fovSlider = fovCtrl

    CreateSection(visualContent, "ILUMINAÇÃO").LayoutOrder = 3

    local todCtrl = CreateSlider(visualContent, {
        label = "Hora do dia",
        min = 0, max = 24, step = 0.5, default = State.TimeOfDay,
        formatValue = function(v) return string.format("%.1fh", v) end,
        onChange = function(v)
            State.TimeOfDay = v
            if not State.Fullbright then
                Features.ApplyTimeOfDay()
            end
        end,
    })
    todCtrl.Row.LayoutOrder = 4
    UI.todSlider = todCtrl

    local fbCtrl = CreateToggle(visualContent, {
        label = "Fullbright",
        default = State.Fullbright,
        onChange = function(v)
            State.Fullbright = v
            Features.ApplyFullbright(v)
        end,
    })
    fbCtrl.Row.LayoutOrder = 5
    UI.fullbrightToggle = fbCtrl

    local fogCtrl = CreateToggle(visualContent, {
        label = "Remover névoa",
        default = State.FogDisabled,
        onChange = function(v)
            State.FogDisabled = v
            Features.ApplyFog(v)
        end,
    })
    fogCtrl.Row.LayoutOrder = 6
    UI.fogToggle = fogCtrl

    CreateButton(visualContent, {
        label = "Redefinir padrões visuais",
        style = "primary",
        onClick = Features.ResetVisuals,
    }).LayoutOrder = 7

    -- ============================================================
    -- ABA 2: PERSONAGEM
    -- ============================================================
    local charContent = createTab("Personagem", 2)

    CreateSection(charContent, "MOVIMENTO").LayoutOrder = 1

    local walkCtrl = CreateSlider(charContent, {
        label = "Velocidade",
        min = 8, max = 100, step = 1, default = State.WalkSpeed,
        onChange = function(v)
            State.WalkSpeed = v
            Features.ApplyWalkSpeed()
        end,
    })
    walkCtrl.Row.LayoutOrder = 2
    UI.walkSlider = walkCtrl

    local jumpCtrl = CreateSlider(charContent, {
        label = "Força do pulo",
        min = 50, max = 250, step = 5, default = State.JumpPower,
        onChange = function(v)
            State.JumpPower = v
            Features.ApplyJumpPower()
        end,
    })
    jumpCtrl.Row.LayoutOrder = 3
    UI.jumpSlider = jumpCtrl

    CreateSection(charContent, "HABILIDADES").LayoutOrder = 4

    local infCtrl = CreateToggle(charContent, {
        label = "Pulo infinito",
        default = State.InfiniteJump,
        onChange = function(v)
            State.InfiniteJump = v
        end,
    })
    infCtrl.Row.LayoutOrder = 5
    UI.infJumpToggle = infCtrl

    local autoCtrl = CreateToggle(charContent, {
        label = "Pulo automático",
        default = State.AutoJump,
        onChange = function(v)
            State.AutoJump = v
        end,
    })
    autoCtrl.Row.LayoutOrder = 6
    UI.autoJumpToggle = autoCtrl

    CreateSection(charContent, "AÇÕES").LayoutOrder = 7

    CreateButton(charContent, {
        label = "Respawnar personagem",
        style = "danger",
        onClick = Features.ResetCharacter,
    }).LayoutOrder = 8

    CreateButton(charContent, {
        label = "Redefinir configurações",
        style = "primary",
        onClick = Features.ResetCharacterSettings,
    }).LayoutOrder = 9

    -- ---------- DRAG / RESIZE ----------
    MakeDraggable(panel, header)
    MakeResizable(panel, resizeHandle, MIN_W, MIN_H, 900, 900)

    -- ---------- MINIMIZE ----------
    local minimized = false
    local function toggleMinimize()
        minimized = not minimized
        Tween(panel, {
            Size = UDim2.new(
                panel.Size.X.Scale, panel.Size.X.Offset,
                0, minimized and COLLAPSED_H or EXPANDED_H
            ),
        }, 0.22)
        minimizeBtn.Text = minimized and "+" or "—"
    end
    minimizeBtn.Activated:Connect(toggleMinimize)

    -- ---------- HOVER DO PAINEL ----------
    panel.MouseEnter:Connect(function()
        Tween(panelStroke, { Color = Theme.Accent }, 0.2)
    end)
    panel.MouseLeave:Connect(function()
        Tween(panelStroke, { Color = Theme.Border }, 0.2)
    end)

    -- ---------- TAB PADRÃO ----------
    switchTab("Visual")

    return screenGui, panel, tabs
end

--============================================================
-- INICIALIZAÇÃO
--============================================================
local PanelMaid = Maid.new()
local screenGui, panel, tabs = BuildPanel()

-- Aplicar estado inicial
Features.ApplyVisualAll()
Features.ApplyCharacterAll()

-- ---------- EVENTOS DE PERSONAGEM ----------
local function onCharacterAdded(char)
    local humanoid = char:WaitForChild("Humanoid", 5)
    if humanoid then
        humanoid.WalkSpeed = State.WalkSpeed
        humanoid.JumpPower = State.JumpPower
    end
end

PanelMaid:Give(LocalPlayer.CharacterAdded:Connect(onCharacterAdded))
if LocalPlayer.Character then
    task.spawn(onCharacterAdded, LocalPlayer.Character)
end

-- ---------- CÂMERA ----------
PanelMaid:Give(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.defer(function()
        local cam = workspace.CurrentCamera
        if cam then
            cam.FieldOfView = State.FOV
        end
    end)
end))

-- ---------- PULO INFINITO ----------
PanelMaid:Give(UserInputService.JumpRequest:Connect(function()
    if not State.InfiniteJump then return end
    local humanoid = GetHumanoid()
    if not humanoid then return end
    local root = humanoid.RootPart
    if root then
        root.Velocity = Vector3.new(
            root.Velocity.X,
            math.max(root.Velocity.Y, humanoid.JumpPower),
            root.Velocity.Z
        )
    end
end))

-- ---------- PULO AUTOMÁTICO ----------
task.spawn(function()
    while PanelMaid and #PanelMaid._tasks > 0 do
        task.wait(0.15)
        if State.AutoJump then
            local humanoid = GetHumanoid()
            if humanoid and humanoid.Health > 0 then
                humanoid.Jump = true
            end
        end
    end
end)

-- ---------- CLEANUP ----------
PanelMaid:Give(function()
    if screenGui then
        pcall(function() screenGui:Destroy() end)
    end
end)

PanelMaid:Give(LocalPlayer.AncestryChanged:Connect(function(_, parent)
    if not parent then
        PanelMaid:DoCleaning()
    end
end))

-- ---------- API DE DEBUG ----------
getgenv = getgenv or function() return _G end
getgenv().PremiumPanel = {
    Panel = panel,
    State = State,
    Reset = function() PanelMaid:DoCleaning() end,
}

print("[PremiumPanel] Carregado com sucesso.")
