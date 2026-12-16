--!nocheck
-- NEXUS HUB — Part 1: Core
-- Serviços, Maid, Tema, helpers

local Players  = game:GetService("Players")
local UIS      = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TS       = game:GetService("TweenService")
local LP       = Players.LocalPlayer

-- Maid
local Maid = {}
Maid.__index = Maid
function Maid.new() return setmetatable({_t = {}}, Maid) end
function Maid:Give(i) table.insert(self._t, i); return i end
function Maid:Clean()
    for i = #self._t, 1, -1 do
        local it = table.remove(self._t, i)
        local k = typeof(it)
        if k == "function" then pcall(it)
        elseif k == "RBXScriptConnection" then pcall(function() it:Disconnect() end)
        elseif k == "Instance" then pcall(function() it:Destroy() end) end
    end
end

local maid = Maid.new()

-- Theme
local T = {
    Bg      = Color3.fromRGB(12, 12, 20),
    Surf    = Color3.fromRGB(20, 20, 32),
    SurfHi  = Color3.fromRGB(28, 28, 44),
    SurfAct = Color3.fromRGB(36, 36, 56),
    Bdr     = Color3.fromRGB(42, 42, 64),
    A1      = Color3.fromRGB(0, 170, 255),
    A2      = Color3.fromRGB(160, 60, 255),
    Txt     = Color3.fromRGB(238, 240, 250),
    TxtDim  = Color3.fromRGB(140, 145, 170),
    Danger  = Color3.fromRGB(255, 70, 90),
}

-- Helpers
local function Create(c, p)
    local i = Instance.new(c)
    if p then
        local par = p.Parent
        for k, v in pairs(p) do if k ~= "Parent" then i[k] = v end end
        if par then i.Parent = par end
    end
    return i
end

local function Tween(i, p, d, s)
    local t = TS:Create(i, TweenInfo.new(d or 0.2, s or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p)
    t:Play(); return t
end

local function Corner(p, r)
    return Create("UICorner", {CornerRadius = r or UDim.new(0, 8), Parent = p})
end

local function Stroke(p, c, t, tr)
    return Create("UIStroke", {
        Color = c or T.Bdr, Thickness = t or 1, Transparency = tr or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p,
    })
end

local function Gradient(p, r)
    return Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T.A1),
            ColorSequenceKeypoint.new(1, T.A2),
        }),
        Rotation = r or 0, Parent = p,
    })
end

local function GetHum()
    local ch = LP.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end
--!nocheck
-- NEXUS HUB — Part 2: Systems
-- Drag, State, Features, Resets

-- Drag
local function Draggable(panel, area)
    local on, s, sp = false, nil, nil
    maid:Give(area.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
            on = true; s = inp.Position; sp = panel.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then on = false end
            end)
        end
    end))
    maid:Give(UIS.InputChanged:Connect(function(inp)
        if on and (inp.UserInputType == Enum.UserInputType.MouseMovement
        or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - s
            panel.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end))
end

-- State
local S = {
    FOV = 70, TOD = 14, FB = false, FogOff = false,
    Walk = 16, Jump = 50, InfJump = false, AutoJump = false,
}

-- Features
local F = {}
local saved = {}
local initialFogEnd = Lighting.FogEnd

function F.FOV()
    local c = workspace.CurrentCamera
    if c then c.FieldOfView = S.FOV end
end

function F.TOD()
    if not S.FB then Lighting.ClockTime = S.TOD end
end

function F.Fullbright(v)
    if v then
        saved = {
            CT = Lighting.ClockTime,
            B  = Lighting.Brightness,
            A  = Lighting.Ambient,
            OA = Lighting.OutdoorAmbient,
        }
        Lighting.ClockTime      = 14
        Lighting.Brightness     = 3
        Lighting.Ambient        = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
    elseif saved.CT then
        Lighting.ClockTime      = saved.CT
        Lighting.Brightness     = saved.B
        Lighting.Ambient        = saved.A
        Lighting.OutdoorAmbient = saved.OA
    end
end

function F.Fog(v)
    Lighting.FogEnd = v and 1e5 or initialFogEnd
end

function F.Walk() local h = GetHum(); if h then h.WalkSpeed = S.Walk end end
function F.Jump() local h = GetHum(); if h then h.JumpPower = S.Jump end end
function F.Kill() local h = GetHum(); if h then h.Health = 0 end end

function F.ApplyVisual()
    F.FOV()
    if S.FB then F.Fullbright(true) else F.TOD() end
    if S.FogOff then F.Fog(true) end
end

function F.ApplyChar() F.Walk(); F.Jump() end

local UI = {}

function F.ResetVisuals()
    S.FOV, S.TOD, S.FB, S.FogOff = 70, 14, false, false
    if UI.fov then UI.fov.Set(70, true) end
    if UI.tod then UI.tod.Set(14, true) end
    if UI.fb  then UI.fb.Set(false, true) end
    if UI.fog then UI.fog.Set(false, true) end
    F.ApplyVisual()
end

function F.ResetChar()
    S.Walk, S.Jump, S.InfJump, S.AutoJump = 16, 50, false, false
    if UI.walk then UI.walk.Set(16, true) end
    if UI.jump then UI.jump.Set(50, true) end
    if UI.inf  then UI.inf.Set(false, true) end
    if UI.auto then UI.auto.Set(false, true) end
    F.ApplyChar()
end
--!nocheck
-- NEXUS HUB — Part 3: Builders
-- Section, Toggle, Slider, Button

local function Section(parent, title)
    local s = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1, Parent = parent,
    })
    Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = title, TextColor3 = T.A1, Font = Enum.Font.GothamBold,
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = s,
    })
    Gradient(Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = T.Bdr, BorderSizePixel = 0, Parent = s,
    }), 0)
    return s
end

local function Toggle(parent, opts)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1, Parent = parent,
    })
    Create("TextLabel", {
        Size = UDim2.new(1, -54, 1, 0), BackgroundTransparency = 1,
        Text = opts.label, TextColor3 = T.Txt,
        Font = Enum.Font.GothamMedium, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
    })
    local st = opts.default or false
    local track = Create("Frame", {
        Size = UDim2.new(0, 40, 0, 20),
        Position = UDim2.new(1, -40, 0.5, -10),
        BackgroundColor3 = st and T.A1 or T.SurfHi,
        BorderSizePixel = 0, Parent = row,
    })
    Corner(track, UDim.new(1, 0))
    local thumb = Create("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = st and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Parent = track,
    })
    Corner(thumb, UDim.new(1, 0))

    local function set(ns, silent)
        st = ns
        Tween(track, {BackgroundColor3 = st and T.A1 or T.SurfHi}, 0.15)
        Tween(thumb, {
            Position = st and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        }, 0.15)
        if not silent and opts.onChange then pcall(opts.onChange, st) end
    end

    local hit = Create("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 3, Parent = row,
    })
    hit.Activated:Connect(function() set(not st, false) end)

    return {Row = row, Set = set, Get = function() return st end}
end

local function Slider(parent, opts)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundTransparency = 1, Parent = parent,
    })
    Create("TextLabel", {
        Size = UDim2.new(1, -60, 0, 16), BackgroundTransparency = 1,
        Text = opts.label, TextColor3 = T.Txt,
        Font = Enum.Font.GothamMedium, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
    })
    local vl = Create("TextLabel", {
        Size = UDim2.new(0, 60, 0, 16), Position = UDim2.new(1, -60, 0, 0),
        BackgroundTransparency = 1, Text = "",
        TextColor3 = T.A1, Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right, Parent = row,
    })
    local track = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0, 30),
        BackgroundColor3 = T.SurfHi, BorderSizePixel = 0, Parent = row,
    })
    Corner(track, UDim.new(1, 0))
    local fill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.A1, BorderSizePixel = 0, Parent = track,
    })
    Corner(fill, UDim.new(1, 0)); Gradient(fill, 0)
    local thumb = Create("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, -6, 0.5, -6),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, ZIndex = 2, Parent = track,
    })
    Corner(thumb, UDim.new(1, 0))

    local v = opts.default or opts.min
    local function fmt(x)
        if opts.format then return opts.format(x) end
        if opts.step and opts.step < 1 then return string.format("%.1f", x) end
        return tostring(math.floor(x + 0.5))
    end
    local function vis()
        local a = math.clamp((v - opts.min) / (opts.max - opts.min), 0, 1)
        fill.Size       = UDim2.new(a, 0, 1, 0)
        thumb.Position  = UDim2.new(a, -6, 0.5, -6)
        vl.Text         = fmt(v)
    end
    local function set(nv, silent)
        if opts.step and opts.step > 0 then
            nv = math.floor((nv - opts.min) / opts.step + 0.5) * opts.step + opts.min
        end
        nv = math.clamp(nv, opts.min, opts.max)
        if nv == v then return end
        v = nv; vis()
        if not silent and opts.onChange then pcall(opts.onChange, v) end
    end
    vis()

    local slide = false
    local hit = Create("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 3, Parent = row,
    })
    local function fromX(px)
        local ok, tp, ts = pcall(function() return track.AbsolutePosition.X, track.AbsoluteSize.X end)
        if not ok or not ts or ts <= 0 then return end
        set(opts.min + math.clamp((px - tp) / ts, 0, 1) * (opts.max - opts.min))
    end
    hit.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
            slide = true; fromX(inp.Position.X)
        end
    end)
    maid:Give(UIS.InputChanged:Connect(function(inp)
        if slide and (inp.UserInputType == Enum.UserInputType.MouseMovement
        or inp.UserInputType == Enum.UserInputType.Touch) then
            fromX(inp.Position.X)
        end
    end))
    maid:Give(UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
            slide = false
        end
    end))

    return {Row = row, Set = set, Get = function() return v end}
end

local function Button(parent, opts)
    local b = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = opts.style == "danger" and T.Danger or T.SurfAct,
        BorderSizePixel = 0, Text = opts.label, TextColor3 = T.Txt,
        Font = Enum.Font.GothamBold, TextSize = 13,
        AutoButtonColor = false, Parent = parent,
    })
    Corner(b, UDim.new(0, 6)); Stroke(b, T.Bdr, 1, 0.4)
    b.MouseEnter:Connect(function()
        Tween(b, {BackgroundColor3 = opts.style == "danger" and Color3.fromRGB(220, 60, 80) or T.A1}, 0.15)
    end)
    b.MouseLeave:Connect(function()
        Tween(b, {BackgroundColor3 = opts.style == "danger" and T.Danger or T.SurfAct}, 0.15)
    end)
    b.Activated:Connect(function() pcall(opts.onClick) end)
    return b
end
--!nocheck
-- NEXUS HUB — Part 4: Main
-- Build panel, toggle button, events, cleanup

-- Cleanup previous run
if getgenv and getgenv().Nexus and getgenv().Nexus.Reset then
    pcall(getgenv().Nexus.Reset)
end
local old = LP.PlayerGui:FindFirstChild("NexusHub")
if old then old:Destroy() end

-- Responsive size
local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1024, 768)
local PW = math.min(320, vp.X - 32)
local PH = math.min(420, vp.Y - 120)

-- ScreenGui
local gui = Create("ScreenGui", {
    Name = "NexusHub", ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true, Parent = LP:WaitForChild("PlayerGui"),
})

-- Panel
local HH, TB = 40, 38
local panel = Create("Frame", {
    Name = "Panel",
    Size = UDim2.new(0, PW, 0, PH),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = T.Bg, BorderSizePixel = 0,
    ClipsDescendants = true, Visible = false, Parent = gui,
})
Corner(panel, UDim.new(0, 10))
Stroke(panel, T.Bdr, 1, 0)
local panelScale = Create("UIScale", {Scale = 1, Parent = panel})

Gradient(Create("Frame", {
    Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = T.A1,
    BorderSizePixel = 0, Parent = panel,
}), 0)

-- Header
local header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, HH), BackgroundColor3 = T.Surf,
    BorderSizePixel = 0, Parent = panel,
})
Create("TextLabel", {
    Size = UDim2.new(1, -70, 1, 0), Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1, Text = "NEXUS",
    TextColor3 = T.Txt, Font = Enum.Font.GothamBold, TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left, Parent = header,
})
local closeBtn = Create("TextButton", {
    Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, -34, 0.5, -13),
    BackgroundColor3 = T.SurfHi, BorderSizePixel = 0,
    Text = "×", TextColor3 = T.TxtDim, Font = Enum.Font.GothamBold,
    TextSize = 16, AutoButtonColor = false, Parent = header,
})
Corner(closeBtn, UDim.new(0, 6))

-- Tab bar
local tabBar = Create("Frame", {
    Size = UDim2.new(1, 0, 0, TB), Position = UDim2.new(0, 0, 0, HH),
    BackgroundColor3 = T.Surf, BorderSizePixel = 0, Parent = panel,
})
Create("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = T.Bdr, BorderSizePixel = 0, Parent = tabBar,
})
Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tabBar,
})
Create("UIPadding", {PaddingLeft = UDim.new(0, 8), Parent = tabBar})

-- Content
local content = Create("Frame", {
    Size = UDim2.new(1, 0, 0, PH - HH - TB), Position = UDim2.new(0, 0, 0, HH + TB),
    BackgroundTransparency = 1, Parent = panel,
})

-- Tabs
local tabs, active = {}, nil
local function switch(name)
    if active == name then return end
    active = name
    for n, tb in pairs(tabs) do
        local on = n == name
        tb.Content.Visible = on
        Tween(tb.Button, {BackgroundColor3 = on and T.SurfAct or T.Surf}, 0.15)
        Tween(tb.Label, {TextColor3 = on and T.A1 or T.TxtDim}, 0.15)
        tb.Ind.Visible = on
    end
end

local function makeTab(name, order)
    local b = Create("TextButton", {
        Size = UDim2.new(0, 100, 0, TB - 12),
        BackgroundColor3 = T.Surf, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false,
        LayoutOrder = order, Parent = tabBar,
    })
    Corner(b, UDim.new(0, 6))
    local lbl = Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = name, TextColor3 = T.TxtDim,
        Font = Enum.Font.GothamBold, TextSize = 11, Parent = b,
    })
    local ind = Create("Frame", {
        Size = UDim2.new(1, -16, 0, 2), Position = UDim2.new(0, 8, 1, -2),
        BackgroundColor3 = T.A1, BorderSizePixel = 0,
        Visible = false, Parent = b,
    })
    Gradient(ind, 0)
    local cf = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Bdr, CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, Parent = content,
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = cf,
    })
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = cf,
    })
    b.Activated:Connect(function() switch(name) end)
    tabs[name] = {Button = b, Label = lbl, Ind = ind, Content = cf}
    return cf
end

-- Tab 1: Visual
local vc = makeTab("Visual", 1)
Section(vc, "CÂMERA").LayoutOrder = 1
UI.fov = Slider(vc, {
    label = "Field of View", min = 60, max = 120, step = 1, default = S.FOV,
    onChange = function(v) S.FOV = v; F.FOV() end,
}); UI.fov.Row.LayoutOrder = 2

Section(vc, "ILUMINAÇÃO").LayoutOrder = 3
UI.tod = Slider(vc, {
    label = "Hora do dia", min = 0, max = 24, step = 0.5, default = S.TOD,
    format = function(v) return string.format("%.1fh", v) end,
    onChange = function(v) S.TOD = v; if not S.FB then F.TOD() end end,
}); UI.tod.Row.LayoutOrder = 4

UI.fb = Toggle(vc, {
    label = "Fullbright", default = S.FB,
    onChange = function(v) S.FB = v; F.Fullbright(v) end,
}); UI.fb.Row.LayoutOrder = 5

UI.fog = Toggle(vc, {
    label = "Remover névoa", default = S.FogOff,
    onChange = function(v) S.FogOff = v; F.Fog(v) end,
}); UI.fog.Row.LayoutOrder = 6

Button(vc, {label = "Redefinir visuais", style = "primary", onClick = F.ResetVisuals}).LayoutOrder = 7

-- Tab 2: Personagem
local cc = makeTab("Personagem", 2)
Section(cc, "MOVIMENTO").LayoutOrder = 1
UI.walk = Slider(cc, {
    label = "Velocidade", min = 8, max = 100, step = 1, default = S.Walk,
    onChange = function(v) S.Walk = v; F.Walk() end,
}); UI.walk.Row.LayoutOrder = 2

UI.jump = Slider(cc, {
    label = "Pulo", min = 50, max = 250, step = 5, default = S.Jump,
    onChange = function(v) S.Jump = v; F.Jump() end,
}); UI.jump.Row.LayoutOrder = 3

Section(cc, "HABILIDADES").LayoutOrder = 4
UI.inf = Toggle(cc, {
    label = "Pulo infinito", default = S.InfJump,
    onChange = function(v) S.InfJump = v end,
}); UI.inf.Row.LayoutOrder = 5

UI.auto = Toggle(cc, {
    label = "Pulo automático", default = S.AutoJump,
    onChange = function(v) S.AutoJump = v end,
}); UI.auto.Row.LayoutOrder = 6

Section(cc, "AÇÕES").LayoutOrder = 7
Button(cc, {label = "Respawnar", style = "danger", onClick = F.Kill}).LayoutOrder = 8
Button(cc, {label = "Redefinir configurações", style = "primary", onClick = F.ResetChar}).LayoutOrder = 9

-- Floating toggle button (top-right)
local toggleBtn = Create("TextButton", {
    Name = "ToggleBtn",
    Size = UDim2.new(0, 52, 0, 52),
    Position = UDim2.new(1, -68, 0, 16),
    BackgroundColor3 = T.A1, BorderSizePixel = 0,
    Text = "N", TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBlack, TextSize = 24,
    AutoButtonColor = false, Parent = gui,
})
Corner(toggleBtn, UDim.new(1, 0))
Gradient(toggleBtn, 45)
Stroke(toggleBtn, T.A2, 3, 0.45)
local btnScale = Create("UIScale", {Scale = 1, Parent = toggleBtn})

-- Show/hide
local shown = false
local function setShown(v)
    if shown == v then return end
    shown = v
    if v then
        panel.Visible = true
        panelScale.Scale = 0.85
        panel.BackgroundTransparency = 1
        Tween(panelScale, {Scale = 1}, 0.25, Enum.EasingStyle.Back)
        Tween(panel, {BackgroundTransparency = 0}, 0.2)
    else
        Tween(panelScale, {Scale = 0.85}, 0.2)
        Tween(panel, {BackgroundTransparency = 1}, 0.2).Completed:Connect(function()
            if not shown then panel.Visible = false end
        end)
    end
end

local function btnPulse()
    Tween(btnScale, {Scale = 0.85}, 0.08)
    task.delay(0.08, function()
        Tween(btnScale, {Scale = 1}, 0.2, Enum.EasingStyle.Back)
    end)
end

toggleBtn.Activated:Connect(function()
    btnPulse()
    setShown(not shown)
end)
closeBtn.Activated:Connect(function()
    setShown(false)
end)

-- Drag
Draggable(panel, header)

-- Default tab
switch("Visual")

-- Initial apply
F.ApplyVisual()
F.ApplyChar()

-- Character respawn
local function onChar(ch)
    local h = ch:WaitForChild("Humanoid", 5)
    if h then h.WalkSpeed = S.Walk; h.JumpPower = S.Jump end
end
maid:Give(LP.CharacterAdded:Connect(onChar))
if LP.Character then task.spawn(onChar, LP.Character) end

-- Camera tracking
maid:Give(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.defer(function()
        local c = workspace.CurrentCamera
        if c then c.FieldOfView = S.FOV end
    end)
end))

-- Infinite jump
maid:Give(UIS.JumpRequest:Connect(function()
    if not S.InfJump then return end
    local h = GetHum(); if not h then return end
    local r = h.RootPart
    if r then
        r.Velocity = Vector3.new(
            r.Velocity.X,
            math.max(r.Velocity.Y, h.JumpPower),
            r.Velocity.Z
        )
    end
end))

-- Auto jump
local autoOn = true
task.spawn(function()
    while autoOn do
        task.wait(0.15)
        if S.AutoJump then
            local h = GetHum()
            if h and h.Health > 0 then h.Jump = true end
        end
    end
end)
maid:Give(function() autoOn = false end)

-- Cleanup
maid:Give(function() pcall(function() gui:Destroy() end) end)
maid:Give(LP.AncestryChanged:Connect(function(_, p)
    if not p then maid:Clean() end
end))

getgenv = getgenv or function() return _G end
getgenv().Nexus = {Panel = panel, State = S, Reset = function() maid:Clean() end}

print("[Nexus] Carregado.")
