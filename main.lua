-- ==========================================
-- ✦ STARCODE ULTIMATE HUB v3 (PC + MOBILE) ✦
-- Key: StarCode | Pure Roblox API (All Executors)
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer
local SECRET_KEY = "StarCode"

-- Linisin ang lumang instance kapag nag-re-execute
pcall(function()
    if type(_G.StarCodeClean) == "function" then
        _G.StarCodeClean()
    end
end)

-- ==========================================
-- CONFIGURATION & THEMES
-- ==========================================
local C = {
    Aim = false,
    Mode = "Always",
    Part = "Head",
    Priority = "Crosshair",
    Predict = true,
    Smooth = 0.50,
    FOV = 140,
    ShowFOV = true,
    TargetBots = false,

    HB = false,
    HBSize = 9,
    HBTrans = 0.72,

    ESP = false,
    Tracers = false,
    Crosshair = true,
    CamFOV = 70,
    Bright = false,

    Speed = 0,
    InfJump = false,
    Noclip = false,
    Wall = true,
    Team = true,
    Watermark = true,
    Theme = "Cyber Neon"
}

local Themes = {
    ["Cyber Neon"] = {A = Color3.fromRGB(0, 225, 255), B = Color3.fromRGB(255, 45, 130)},
    ["Star Gold"]  = {A = Color3.fromRGB(255, 205, 45), B = Color3.fromRGB(255, 95, 30)},
    ["Crimson"]    = {A = Color3.fromRGB(255, 40, 75), B = Color3.fromRGB(160, 35, 255)},
    ["Emerald"]    = {A = Color3.fromRGB(0, 255, 145), B = Color3.fromRGB(0, 175, 255)},
    ["Rainbow"]    = {A = Color3.fromRGB(0, 225, 255), B = Color3.fromRGB(255, 45, 130)}
}

local Con = {}
local ESPMap = {}
local TracerMap = {}
local ModP = {}
local CachedTargets = {}
local AccentStrokes = {}
local AccentGrads = {}
local AccentTexts = {}
local Dead = false
local Unlocked = false
local Hue = 0
local FPS = 60
local OB, OC, OF = Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd

local function Tw(obj, props, t, style)
    local tw = TS:Create(obj, TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

-- ==========================================
-- ROOT GUI (DELTA MOBILE & PC SAFE)
-- ==========================================
local SG = Instance.new("ScreenGui")
SG.Name = "StarCodeUltimateV3"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.DisplayOrder = 999999
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = LP:WaitForChild("PlayerGui")

local function addGradStroke(parent, thick)
    local st = Instance.new("UIStroke", parent)
    st.Thickness = thick or 1.8
    st.Color = Color3.new(1, 1, 1)
    local gr = Instance.new("UIGradient", st)
    gr.Color = ColorSequence.new(Themes[C.Theme].A, Themes[C.Theme].B)
    table.insert(AccentStrokes, st)
    table.insert(AccentGrads, gr)
    return st, gr
end

local function makeDraggable(handle, target)
    local dragging, dStart, sPos = false, nil, nil
    table.insert(Con, handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dStart = inp.Position
            sPos = target.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end))
    table.insert(Con, UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dStart
            target.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
        end
    end))
end

local function toast(msg, col)
    local n = Instance.new("Frame", SG)
    n.AnchorPoint = Vector2.new(0.5, 0)
    n.Position = UDim2.new(0.5, 0, 0, -55)
    n.Size = UDim2.fromOffset(275, 38)
    n.BackgroundColor3 = Color3.fromRGB(14, 17, 26)
    n.BorderSizePixel = 0
    Instance.new("UICorner", n).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", n)
    st.Color = col or Themes[C.Theme].A
    st.Thickness = 1.6
    local lb = Instance.new("TextLabel", n)
    lb.Size = UDim2.fromScale(1, 1)
    lb.BackgroundTransparency = 1
    lb.Font = Enum.Font.GothamBold
    lb.TextSize = 12
    lb.TextColor3 = Color3.new(1, 1, 1)
    lb.Text = msg
    Tw(n, {Position = UDim2.new(0.5, 0, 0, 18)}, 0.35, Enum.EasingStyle.Back)
    task.delay(2.8, function()
        if n and n.Parent then
            Tw(n, {Position = UDim2.new(0.5, 0, 0, -60)}, 0.3)
            task.wait(0.35)
            pcall(function() n:Destroy() end)
        end
    end)
end

-- ==========================================
-- CLEANUP FUNCTION
-- ==========================================
local function restoreHB()
    for pt, o in pairs(ModP) do
        pcall(function()
            if pt and pt.Parent then
                pt.Size = o.s
                pt.Transparency = o.t
                pt.CanCollide = o.c
                pt.Massless = o.m
            end
        end)
        ModP[pt] = nil
    end
end

local function clearESP()
    for k, d in pairs(ESPMap) do
        pcall(function() if d.h then d.h:Destroy() end end)
        pcall(function() if d.b then d.b:Destroy() end end)
        ESPMap[k] = nil
    end
end

local function clearTracers()
    for k, f in pairs(TracerMap) do
        pcall(function() f:Destroy() end)
        TracerMap[k] = nil
    end
end

local function restoreNoclip()
    if LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") and (p.Name == "HumanoidRootPart" or p.Name == "UpperTorso" or p.Name == "LowerTorso" or p.Name == "Torso" or p.Name == "Head") then
                pcall(function() p.CanCollide = true end)
            end
        end
    end
end

local function cleanup()
    if Dead then return end
    Dead = true
    C.Aim = false; C.ESP = false; C.HB = false; C.Tracers = false
    C.InfJump = false; C.Noclip = false; C.Speed = 0
    restoreHB(); clearESP(); clearTracers(); restoreNoclip()
    pcall(function()
        Lighting.Brightness = OB
        Lighting.ClockTime = OC
        Lighting.FogEnd = OF
    end)
    if Workspace.CurrentCamera then
        Workspace.CurrentCamera.FieldOfView = 70
    end
    for _, cn in ipairs(Con) do
        pcall(function() cn:Disconnect() end)
    end
    if SG then pcall(function() SG:Destroy() end) end
end
_G.StarCodeClean = cleanup

-- ==========================================
-- MAIN CHEAT HUB (BUKASAN PAGKATAPOS NG KEY)
-- ==========================================
local function launchUltimateHub()
    if Dead or Unlocked then return end
    Unlocked = true

    local EF = Instance.new("Folder", SG); EF.Name = "ESPStorage"
    local TF = Instance.new("Folder", SG); TF.Name = "TracerStorage"

    -- Dynamic FOV Circle
    local Fov = Instance.new("Frame", SG)
    Fov.AnchorPoint = Vector2.new(0.5, 0.5)
    Fov.Position = UDim2.new(0.5, 0, 0.5, 0)
    Fov.Size = UDim2.fromOffset(C.FOV * 2, C.FOV * 2)
    Fov.BackgroundTransparency = 1
    Fov.Visible = false
    Instance.new("UICorner", Fov).CornerRadius = UDim.new(1, 0)
    local FovS = Instance.new("UIStroke", Fov)
    FovS.Color = Themes[C.Theme].A
    FovS.Thickness = 1.6
    FovS.Transparency = 0.2

    local LockL = Instance.new("TextLabel", SG)
    LockL.AnchorPoint = Vector2.new(0.5, 0)
    LockL.Position = UDim2.new(0.5, 0, 0.5, C.FOV + 8)
    LockL.Size = UDim2.fromOffset(250, 20)
    LockL.BackgroundTransparency = 1
    LockL.Font = Enum.Font.GothamBlack
    LockL.TextSize = 12
    LockL.TextColor3 = Color3.fromRGB(0, 255, 145)
    LockL.TextStrokeTransparency = 0.2
    LockL.Text = ""
    LockL.Visible = false

    -- Dynamic Neon Crosshair
    local CH = Instance.new("Frame", SG)
    CH.AnchorPoint = Vector2.new(0.5, 0.5)
    CH.Position = UDim2.new(0.5, 0, 0.5, 0)
    CH.Size = UDim2.fromOffset(24, 24)
    CH.BackgroundTransparency = 1
    CH.Visible = C.Crosshair
    local CHParts = {}
    local function mkLine(sz, pos)
        local f = Instance.new("Frame", CH)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Size = sz; f.Position = pos
        f.BackgroundColor3 = Themes[C.Theme].A
        f.BorderSizePixel = 0
        Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
        table.insert(CHParts, f)
    end
    mkLine(UDim2.fromOffset(2, 7), UDim2.new(0.5, 0, 0.5, -8))
    mkLine(UDim2.fromOffset(2, 7), UDim2.new(0.5, 0, 0.5, 8))
    mkLine(UDim2.fromOffset(7, 2), UDim2.new(0.5, -8, 0.5, 0))
    mkLine(UDim2.fromOffset(7, 2), UDim2.new(0.5, 8, 0.5, 0))
    mkLine(UDim2.fromOffset(3, 3), UDim2.new(0.5, 0, 0.5, 0))

    -- Live HUD Watermark
    local WM = Instance.new("Frame", SG)
    WM.AnchorPoint = Vector2.new(0.5, 0)
    WM.Position = UDim2.new(0.5, 0, 0, 10)
    WM.Size = UDim2.fromOffset(300, 28)
    WM.BackgroundColor3 = Color3.fromRGB(13, 16, 24)
    WM.BackgroundTransparency = 0.12
    WM.BorderSizePixel = 0
    WM.Visible = C.Watermark
    Instance.new("UICorner", WM).CornerRadius = UDim.new(1, 0)
    addGradStroke(WM, 1.4)
    local WML = Instance.new("TextLabel", WM)
    WML.Size = UDim2.fromScale(1, 1)
    WML.BackgroundTransparency = 1
    WML.Font = Enum.Font.GothamBold
    WML.TextSize = 11
    WML.TextColor3 = Color3.fromRGB(235, 245, 255)
    WML.Text = "✦ STARCODE v3  |  FPS: 60  |  IDLE"
    makeDraggable(WM, WM)

    -- Main Window
    local MF = Instance.new("Frame", SG)
    MF.Size = UDim2.fromOffset(280, 345)
    MF.Position = UDim2.new(0.03, 0, 0.2, 0)
    MF.BackgroundColor3 = Color3.fromRGB(12, 15, 23)
    MF.BackgroundTransparency = 0.05
    MF.BorderSizePixel = 0
    MF.ClipsDescendants = true
    Instance.new("UICorner", MF).CornerRadius = UDim.new(0, 13)
    addGradStroke(MF, 2)

    local HD = Instance.new("Frame", MF)
    HD.Size = UDim2.new(1, 0, 0, 40)
    HD.BackgroundColor3 = Color3.fromRGB(18, 22, 34)
    HD.BorderSizePixel = 0
    Instance.new("UICorner", HD).CornerRadius = UDim.new(0, 13)

    local TL = Instance.new("TextLabel", HD)
    TL.Size = UDim2.new(1, -80, 1, 0)
    TL.Position = UDim2.fromOffset(12, 0)
    TL.BackgroundTransparency = 1
    TL.Text = "✦ STARCODE v3"
    TL.Font = Enum.Font.GothamBlack
    TL.TextSize = 14
    TL.TextColor3 = Themes[C.Theme].A
    TL.TextXAlignment = Enum.TextXAlignment.Left
    table.insert(AccentTexts, TL)

    local MB = Instance.new("TextButton", HD)
    MB.Size = UDim2.fromOffset(26, 24)
    MB.Position = UDim2.new(1, -60, 0.5, -12)
    MB.BackgroundColor3 = Color3.fromRGB(32, 38, 56)
    MB.Text = "-"
    MB.Font = Enum.Font.GothamBold
    MB.TextSize = 16
    MB.TextColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", MB).CornerRadius = UDim.new(0, 6)

    local CB = Instance.new("TextButton", HD)
    CB.Size = UDim2.fromOffset(26, 24)
    CB.Position = UDim2.new(1, -30, 0.5, -12)
    CB.BackgroundColor3 = Color3.fromRGB(220, 45, 85)
    CB.Text = "X"
    CB.Font = Enum.Font.GothamBold
    CB.TextSize = 12
    CB.TextColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", CB).CornerRadius = UDim.new(0, 6)
    makeDraggable(HD, MF)

    -- Minimized Floating Pill
    local Pill = Instance.new("TextButton", SG)
    Pill.Size = UDim2.fromOffset(52, 52)
    Pill.Position = UDim2.new(0.03, 0, 0.18, 0)
    Pill.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
    Pill.Text = "✦SC"
    Pill.Font = Enum.Font.GothamBlack
    Pill.TextSize = 14
    Pill.TextColor3 = Themes[C.Theme].A
    Pill.Visible = false
    Instance.new("UICorner", Pill).CornerRadius = UDim.new(1, 0)
    addGradStroke(Pill, 2)
    table.insert(AccentTexts, Pill)
    makeDraggable(Pill, Pill)

    -- 4 Tabs Bar
    local TB = Instance.new("Frame", MF)
    TB.Size = UDim2.new(1, -16, 0, 28)
    TB.Position = UDim2.fromOffset(8, 46)
    TB.BackgroundColor3 = Color3.fromRGB(18, 22, 34)
    TB.BorderSizePixel = 0
    Instance.new("UICorner", TB).CornerRadius = UDim.new(0, 8)
    local TBL = Instance.new("UIListLayout", TB)
    TBL.FillDirection = Enum.FillDirection.Horizontal
    TBL.HorizontalAlignment = Enum.HorizontalAlignment.Center
    TBL.VerticalAlignment = Enum.VerticalAlignment.Center
    TBL.Padding = UDim.new(0, 4)

    local Pgs, TBs, ActiveTab = {}, {}, "COMBAT"
    local function mkTab(nm, ix)
        local b = Instance.new("TextButton", TB)
        b.Size = UDim2.new(0.25, -5, 1, -6)
        b.BackgroundColor3 = (ix == 1) and Themes[C.Theme].A or Color3.fromRGB(28, 33, 48)
        b.Text = nm
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        b.TextColor3 = (ix == 1) and Color3.fromRGB(10, 14, 22) or Color3.new(1, 1, 1)
        b.BorderSizePixel = 0
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

        local pg = Instance.new("ScrollingFrame", MF)
        pg.Size = UDim2.new(1, -16, 1, -86)
        pg.Position = UDim2.fromOffset(8, 80)
        pg.BackgroundTransparency = 1
        pg.ScrollBarThickness = 3
        pg.CanvasSize = UDim2.new()
        pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
        pg.BorderSizePixel = 0
        pg.Visible = (ix == 1)
        Instance.new("UIListLayout", pg).Padding = UDim.new(0, 6)

        Pgs[nm] = pg; TBs[nm] = b
        b.MouseButton1Click:Connect(function()
            ActiveTab = nm
            local ac = Themes[C.Theme].A
            for k, p in pairs(Pgs) do
                p.Visible = (k == nm)
                Tw(TBs[k], {
                    BackgroundColor3 = (k == nm) and ac or Color3.fromRGB(28, 33, 48),
                    TextColor3 = (k == nm) and Color3.fromRGB(10, 14, 22) or Color3.new(1, 1, 1)
                }, 0.15)
            end
        end)
        return pg
    end

    local P1 = mkTab("COMBAT", 1)
    local P2 = mkTab("VISUAL", 2)
    local P3 = mkTab("MOVE", 3)
    local P4 = mkTab("EXTRA", 4)

    local function applyTheme(name)
        C.Theme = name
        local th = Themes[name]
        for _, gr in ipairs(AccentGrads) do
            gr.Color = ColorSequence.new(th.A, th.B)
        end
        for _, tx in ipairs(AccentTexts) do
            tx.TextColor3 = th.A
        end
        if TBs[ActiveTab] then
            TBs[ActiveTab].BackgroundColor3 = th.A
        end
    end

    local function addTog(pg, tx, df, cb)
        local st = df
        local r = Instance.new("TextButton", pg)
        r.Size = UDim2.new(1, -4, 0, 34)
        r.BackgroundColor3 = Color3.fromRGB(22, 27, 40)
        r.Text = ""
        r.AutoButtonColor = false
        r.BorderSizePixel = 0
        Instance.new("UICorner", r).CornerRadius = UDim.new(0, 8)
        local lb = Instance.new("TextLabel", r)
        lb.Size = UDim2.new(1, -56, 1, 0)
        lb.Position = UDim2.fromOffset(10, 0)
        lb.BackgroundTransparency = 1
        lb.Text = tx
        lb.Font = Enum.Font.GothamSemibold
        lb.TextSize = 12
        lb.TextColor3 = Color3.fromRGB(235, 240, 255)
        lb.TextXAlignment = Enum.TextXAlignment.Left
        local tr = Instance.new("Frame", r)
        tr.Size = UDim2.fromOffset(38, 20)
        tr.Position = UDim2.new(1, -46, 0.5, -10)
        tr.BackgroundColor3 = st and Color3.fromRGB(0, 205, 145) or Color3.fromRGB(50, 56, 76)
        tr.BorderSizePixel = 0
        Instance.new("UICorner", tr).CornerRadius = UDim.new(1, 0)
        local kn = Instance.new("Frame", tr)
        kn.Size = UDim2.fromOffset(14, 14)
        kn.Position = st and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        kn.BackgroundColor3 = Color3.new(1, 1, 1)
        kn.BorderSizePixel = 0
        Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)
        r.MouseButton1Click:Connect(function()
            st = not st
            Tw(tr, {BackgroundColor3 = st and Color3.fromRGB(0, 205, 145) or Color3.fromRGB(50, 56, 76)}, 0.16)
            Tw(kn, {Position = st and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)}, 0.16)
            cb(st)
        end)
    end

    local function addCyc(pg, tx, op, si, cb)
        local ix = si
        local b = Instance.new("TextButton", pg)
        b.Size = UDim2.new(1, -4, 0, 32)
        b.BackgroundColor3 = Color3.fromRGB(28, 34, 52)
        b.TextColor3 = Color3.fromRGB(220, 235, 255)
        b.Font = Enum.Font.GothamSemibold
        b.TextSize = 12
        b.BorderSizePixel = 0
        b.Text = tx .. ": " .. tostring(op[ix])
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        b.MouseButton1Click:Connect(function()
            ix = (ix % #op) + 1
            b.Text = tx .. ": " .. tostring(op[ix])
            cb(op[ix])
        end)
    end

    -- COMBAT Controls
    addTog(P1, "Aimbot Lock", C.Aim, function(v) C.Aim = v end)
    addTog(P1, "Aim Prediction", C.Predict, function(v) C.Predict = v end)
    addCyc(P1, "Aim Mode", {"Always", "HoldRMB"}, 1, function(v) C.Mode = v end)
    addCyc(P1, "Target Part", {"Head", "HumanoidRootPart", "Closest"}, 1, function(v) C.Part = v end)
    addCyc(P1, "Lock Priority", {"Crosshair", "Distance"}, 1, function(v) C.Priority = v end)
    addCyc(P1, "Smoothness", {1.0, 0.75, 0.50, 0.30, 0.15}, 3, function(v) C.Smooth = v end)
    addCyc(P1, "FOV Radius", {90, 140, 200, 280, 360}, 2, function(v)
        C.FOV = v
        Fov.Size = UDim2.fromOffset(v * 2, v * 2)
        LockL.Position = UDim2.new(0.5, 0, 0.5, v + 8)
    end)
    addTog(P1, "Hitbox Expander", C.HB, function(v) C.HB = v; if not v then restoreHB() end end)
    addCyc(P1, "Hitbox Size", {5, 9, 13, 18, 22}, 2, function(v) C.HBSize = v end)
    addTog(P1, "Target Bots / NPCs", C.TargetBots, function(v) C.TargetBots = v end)

    -- VISUAL Controls
    addTog(P2, "Pro ESP + HP Bar", C.ESP, function(v) C.ESP = v; if not v then clearESP() end end)
    addTog(P2, "Enemy Tracers", C.Tracers, function(v) C.Tracers = v; if not v then clearTracers() end end)
    addTog(P2, "Neon Crosshair", C.Crosshair, function(v) C.Crosshair = v; CH.Visible = v end)
    addTog(P2, "Show FOV Circle", C.ShowFOV, function(v) C.ShowFOV = v end)
    addCyc(P2, "Camera FOV", {70, 85, 100, 115, 120}, 1, function(v)
        C.CamFOV = v
        if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = v end
    end)
    addTog(P2, "Fullbright", C.Bright, function(v)
        C.Bright = v
        if v then
            Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.FogEnd = 1e5
        else
            Lighting.Brightness = OB; Lighting.ClockTime = OC; Lighting.FogEnd = OF
        end
    end)

    -- MOVE Controls
    addCyc(P3, "Speed Boost", {"OFF", "1.3x", "1.8x", "2.5x", "3.5x"}, 1, function(v)
        local map = {["OFF"] = 0, ["1.3x"] = 0.45, ["1.8x"] = 0.9, ["2.5x"] = 1.6, ["3.5x"] = 2.5}
        C.Speed = map[v] or 0
    end)
    addTog(P3, "Infinite Jump", C.InfJump, function(v) C.InfJump = v end)
    addTog(P3, "Noclip (Tagos Pader)", C.Noclip, function(v)
        C.Noclip = v
        if not v then restoreNoclip() end
    end)

    -- EXTRA / THEME Controls
    addCyc(P4, "UI Theme", {"Cyber Neon", "Star Gold", "Crimson", "Emerald", "Rainbow"}, 1, function(v)
        applyTheme(v)
    end)
    addTog(P4, "HUD Watermark", C.Watermark, function(v) C.Watermark = v; WM.Visible = v end)
    addTog(P4, "Wall Check", C.Wall, function(v) C.Wall = v end)
    addTog(P4, "Team Check", C.Team, function(v) C.Team = v end)

    -- Minimize / Close / RightShift
    local function setMenu(vis)
        MF.Visible = vis
        Pill.Visible = not vis
    end
    MB.MouseButton1Click:Connect(function() setMenu(false) end)
    Pill.MouseButton1Click:Connect(function() setMenu(true) end)
    CB.MouseButton1Click:Connect(cleanup)

    table.insert(Con, UIS.InputBegan:Connect(function(inp, gp)
        if not gp and inp.KeyCode == Enum.KeyCode.RightShift then
            setMenu(not MF.Visible)
        end
    end))

    table.insert(Con, UIS.JumpRequest:Connect(function()
        if C.InfJump and LP.Character then
            local h = LP.Character:FindFirstChildOfClass("Humanoid")
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end))

    -- ==========================================
    -- TARGETING, ESP, TRACERS & HITBOX ENGINE
    -- ==========================================
    local function isEnemyPlayer(pl)
        if pl == LP then return false end
        if not C.Team then return true end
        if LP.Team and pl.Team then return pl.Team ~= LP.Team end
        if not LP.Neutral and not pl.Neutral then return LP.TeamColor ~= pl.TeamColor end
        return true
    end

    local function isAlive(ch)
        if not ch or not ch.Parent then return false end
        local h = ch:FindFirstChildOfClass("Humanoid")
        return h ~= nil and h.Health > 0
    end

    local function refreshTargets()
        local list = {}
        local seen = {}
        for _, pl in ipairs(Players:GetPlayers()) do
            if isEnemyPlayer(pl) and isAlive(pl.Character) then
                seen[pl.Character] = true
                table.insert(list, {char = pl.Character, name = pl.Name})
            end
        end
        if C.TargetBots then
            for _, obj in ipairs(Workspace:GetChildren()) do
                if obj:IsA("Model") and obj ~= LP.Character and not seen[obj] and isAlive(obj) then
                    if obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart") then
                        seen[obj] = true
                        table.insert(list, {char = obj, name = obj.Name})
                    end
                end
            end
        end
        CachedTargets = list
    end

    local function isVisible(pt, ch, cam)
        if not C.Wall then return true end
        local o = cam.CFrame.Position
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        local fl = {cam}
        if LP.Character then table.insert(fl, LP.Character) end
        rp.FilterDescendantsInstances = fl
        rp.IgnoreWater = true
        local res = Workspace:Raycast(o, pt.Position - o, rp)
        return (not res) or res.Instance:IsDescendantOf(ch)
    end

    local function pickPart(ch, cam, mid)
        if C.Part == "Closest" then
            local hd = ch:FindFirstChild("Head")
            local hrp = ch:FindFirstChild("HumanoidRootPart")
            if hd and hrp then
                local p1 = cam:WorldToViewportPoint(hd.Position)
                local p2 = cam:WorldToViewportPoint(hrp.Position)
                local d1 = (Vector2.new(p1.X, p1.Y) - mid).Magnitude
                local d2 = (Vector2.new(p2.X, p2.Y) - mid).Magnitude
                return (d1 <= d2) and hd or hrp
            end
            return hd or hrp
        end
        return ch:FindFirstChild(C.Part) or ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head")
    end

    local function getBestTarget(cam)
        local bestPt, bestName, bestScore = nil, nil, math.huge
        local mid = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        for _, item in ipairs(CachedTargets) do
            local ch = item.char
            if isAlive(ch) then
                local pt = pickPart(ch, cam, mid)
                if pt and pt:IsA("BasePart") then
                    local sp, on = cam:WorldToViewportPoint(pt.Position)
                    if on and sp.Z > 0 then
                        local fovDist = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
                        if fovDist <= C.FOV and isVisible(pt, ch, cam) then
                            local score = (C.Priority == "Distance") and (pt.Position - cam.CFrame.Position).Magnitude or fovDist
                            if score < bestScore then
                                bestScore = score
                                bestPt = pt
                                bestName = item.name
                            end
                        end
                    end
                end
            end
        end
        return bestPt, bestName
    end

    local function updateESP()
        if not C.ESP then
            if next(ESPMap) ~= nil then clearESP() end
            return
        end
        local active = {}
        local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local accent = Themes[C.Theme].A
        for _, item in ipairs(CachedTargets) do
            local ch = item.char
            if isAlive(ch) then
                active[ch] = true
                local d = ESPMap[ch]
                if not d then
                    local h = Instance.new("Highlight", EF)
                    h.FillColor = Color3.fromRGB(255, 45, 95)
                    h.FillTransparency = 0.62
                    h.OutlineColor = accent
                    h.OutlineTransparency = 0.05
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

                    local b = Instance.new("BillboardGui", EF)
                    b.Size = UDim2.fromOffset(150, 38)
                    b.StudsOffset = Vector3.new(0, 2.9, 0)
                    b.AlwaysOnTop = true

                    local t = Instance.new("TextLabel", b)
                    t.Size = UDim2.new(1, 0, 0, 18)
                    t.BackgroundTransparency = 1
                    t.Font = Enum.Font.GothamBold
                    t.TextSize = 11
                    t.TextColor3 = Color3.new(1, 1, 1)
                    t.TextStrokeTransparency = 0.2

                    local bg = Instance.new("Frame", b)
                    bg.Size = UDim2.new(0.72, 0, 0, 5)
                    bg.Position = UDim2.new(0.14, 0, 0, 21)
                    bg.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
                    bg.BorderSizePixel = 0
                    Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)

                    local bar = Instance.new("Frame", bg)
                    bar.Size = UDim2.fromScale(1, 1)
                    bar.BorderSizePixel = 0
                    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

                    d = {h = h, b = b, t = t, bar = bar}
                    ESPMap[ch] = d
                end
                d.h.Adornee = ch
                d.h.OutlineColor = accent
                local hd = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
                local hm = ch:FindFirstChildOfClass("Humanoid")
                if hd and hm then
                    d.b.Adornee = hd
                    local ds = myRoot and (" | " .. math.floor((hd.Position - myRoot.Position).Magnitude) .. "m") or ""
                    local pc = math.clamp(hm.Health / math.max(hm.MaxHealth, 1), 0, 1)
                    d.t.Text = item.name .. ds
                    d.bar.Size = UDim2.fromScale(pc, 1)
                    d.bar.BackgroundColor3 = Color3.fromRGB(math.floor(255 * (1 - pc)), math.floor(255 * pc), 75)
                end
            end
        end
        for ch, d in pairs(ESPMap) do
            if not active[ch] then
                pcall(function() d.h:Destroy() end)
                pcall(function() d.b:Destroy() end)
                ESPMap[ch] = nil
            end
        end
    end

    local function updateHB()
        if not C.HB then
            if next(ModP) ~= nil then restoreHB() end
            return
        end
        local active = {}
        for _, item in ipairs(CachedTargets) do
            local ch = item.char
            if isAlive(ch) then
                local pt = ch:FindFirstChild(C.Part == "Closest" and "Head" or C.Part) or ch:FindFirstChild("Head")
                if pt and pt:IsA("BasePart") then
                    active[pt] = true
                    if not ModP[pt] then
                        ModP[pt] = {s = pt.Size, t = pt.Transparency, c = pt.CanCollide, m = pt.Massless}
                    end
                    pcall(function()
                        pt.Size = Vector3.new(C.HBSize, C.HBSize, C.HBSize)
                        pt.Transparency = C.HBTrans
                        pt.CanCollide = false
                        pt.Massless = true
                    end)
                end
            end
        end
        for pt, o in pairs(ModP) do
            if not active[pt] then
                pcall(function()
                    if pt and pt.Parent then
                        pt.Size = o.s; pt.Transparency = o.t; pt.CanCollide = o.c; pt.Massless = o.m
                    end
                end)
                ModP[pt] = nil
            end
        end
    end

    local function updateTracers(cam, accent)
        if not C.Tracers then
            if next(TracerMap) ~= nil then clearTracers() end
            return
        end
        local active = {}
        local vp = cam.ViewportSize
        local origin = Vector2.new(vp.X / 2, vp.Y - 10)
        for _, item in ipairs(CachedTargets) do
            local ch = item.char
            local hrp = isAlive(ch) and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head"))
            if hrp then
                active[ch] = true
                local line = TracerMap[ch]
                if not line then
                    line = Instance.new("Frame", TF)
                    line.AnchorPoint = Vector2.new(0.5, 0.5)
                    line.BorderSizePixel = 0
                    line.BackgroundTransparency = 0.25
                    TracerMap[ch] = line
                end
                local sp, on = cam:WorldToViewportPoint(hrp.Position)
                if on and sp.Z > 0 then
                    local dest = Vector2.new(sp.X, sp.Y)
                    local diff = dest - origin
                    local mid = (origin + dest) * 0.5
                    line.Visible = true
                    line.BackgroundColor3 = accent
                    line.Position = UDim2.fromOffset(mid.X, mid.Y)
                    line.Size = UDim2.fromOffset(diff.Magnitude, 1.6)
                    line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
                else
                    line.Visible = false
                end
            end
        end
        for ch, f in pairs(TracerMap) do
            if not active[ch] then
                pcall(function() f:Destroy() end)
                TracerMap[ch] = nil
            end
        end
    end

    -- Main RenderStepped Loop
    local lockedTargetName = "IDLE"
    table.insert(Con, RunService.RenderStepped:Connect(function(dt)
        if Dead then return end
        FPS = math.floor(1 / math.max(dt, 0.001))

        -- Rainbow & Rotating Border
        if C.Theme == "Rainbow" then
            Hue = (Hue + dt * 0.25) % 1
            Themes.Rainbow.A = Color3.fromHSV(Hue, 0.9, 1)
            Themes.Rainbow.B = Color3.fromHSV((Hue + 0.35) % 1, 0.9, 1)
            applyTheme("Rainbow")
        end
        for _, gr in ipairs(AccentGrads) do
            gr.Rotation = (gr.Rotation + 1.6) % 360
        end

        local cam = Workspace.CurrentCamera
        if not cam then return end
        if C.CamFOV ~= 70 then cam.FieldOfView = C.CamFOV end

        local accent = Themes[C.Theme].A
        Fov.Visible = C.Aim and C.ShowFOV

        local locked = false
        lockedTargetName = "IDLE"
        if C.Aim then
            local go = (C.Mode == "Always") or (C.Mode == "HoldRMB" and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
            if go then
                local pt, nm = getBestTarget(cam)
                if pt then
                    locked = true
                    lockedTargetName = nm or "TARGET"
                    local aimPos = pt.Position
                    if C.Predict then
                        local okV, vel = pcall(function() return pt.AssemblyLinearVelocity end)
                        if okV and vel then
                            aimPos = aimPos + (vel * 0.11)
                        end
                    end
                    local goal = CFrame.new(cam.CFrame.Position, aimPos)
                    cam.CFrame = (C.Smooth >= 1) and goal or cam.CFrame:Lerp(goal, C.Smooth)
                    LockL.Text = "✦ LOCKED: " .. lockedTargetName
                end
            end
        end

        local stateColor = locked and Color3.fromRGB(0, 255, 145) or accent
        FovS.Color = stateColor
        LockL.Visible = locked and C.ShowFOV
        for _, p in ipairs(CHParts) do
            p.BackgroundColor3 = stateColor
        end

        updateTracers(cam, accent)
    end))

    -- Movement Loop (CFrame Speed + Noclip)
    table.insert(Con, RunService.Heartbeat:Connect(function(dt)
        if Dead then return end
        local ch = LP.Character
        if not ch then return end
        if C.Speed > 0 then
            local hum = ch:FindFirstChildOfClass("Humanoid")
            local hrp = ch:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.MoveDirection.Magnitude > 0 then
                hrp.CFrame = hrp.CFrame + (hum.MoveDirection * (C.Speed * 20 * dt))
            end
        end
        if C.Noclip then
            for _, p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end))

    -- Background Refresh Loop (ESP, Hitbox, Targets, Watermark)
    task.spawn(function()
        while not Dead do
            pcall(refreshTargets)
            pcall(updateESP)
            pcall(updateHB)
            if C.Bright then
                pcall(function()
                    Lighting.Brightness = 2
                    Lighting.ClockTime = 14
                    Lighting.FogEnd = 1e5
                end)
            end
            if C.Watermark then
                local ping = 0
                pcall(function()
                    ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
                end)
                WML.Text = string.format("✦ STARCODE v3  |  %d FPS  |  %dms  |  %s", FPS, ping, lockedTargetName)
            end
            task.wait(0.18)
        end
    end)

    -- Opening Pop-In Animation
    MF.Size = UDim2.fromOffset(280, 0)
    Tw(MF, {Size = UDim2.fromOffset(280, 345)}, 0.35, Enum.EasingStyle.Back)
    toast("✦ STARCODE ULTIMATE v3 ACTIVATED ✦")
end

-- ==========================================
-- PASSWORD / KEY SYSTEM GATE ("StarCode")
-- ==========================================
do
    local KF = Instance.new("Frame", SG)
    KF.AnchorPoint = Vector2.new(0.5, 0.5)
    KF.Position = UDim2.new(0.5, 0, 0.5, 0)
    KF.Size = UDim2.fromOffset(0, 0)
    KF.BackgroundColor3 = Color3.fromRGB(13, 16, 25)
    KF.BackgroundTransparency = 0.04
    KF.BorderSizePixel = 0
    KF.ClipsDescendants = true
    Instance.new("UICorner", KF).CornerRadius = UDim.new(0, 14)
    local kStroke, kGrad = addGradStroke(KF, 2.2)

    local KClose = Instance.new("TextButton", KF)
    KClose.Size = UDim2.fromOffset(24, 24)
    KClose.Position = UDim2.new(1, -32, 0, 8)
    KClose.BackgroundColor3 = Color3.fromRGB(210, 45, 80)
    KClose.Text = "X"
    KClose.Font = Enum.Font.GothamBold
    KClose.TextSize = 12
    KClose.TextColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", KClose).CornerRadius = UDim.new(0, 6)
    KClose.MouseButton1Click:Connect(cleanup)

    local KTitle = Instance.new("TextLabel", KF)
    KTitle.Size = UDim2.new(1, -40, 0, 30)
    KTitle.Position = UDim2.fromOffset(20, 14)
    KTitle.BackgroundTransparency = 1
    KTitle.Text = "✦ STARCODE HUB v3 ✦"
    KTitle.Font = Enum.Font.GothamBlack
    KTitle.TextSize = 18
    KTitle.TextColor3 = Color3.fromRGB(0, 225, 255)

    local KSub = Instance.new("TextLabel", KF)
    KSub.Size = UDim2.new(1, -30, 0, 18)
    KSub.Position = UDim2.fromOffset(15, 44)
    KSub.BackgroundTransparency = 1
    KSub.Text = "KEY SYSTEM • ENTER PASSWORD TO UNLOCK"
    KSub.Font = Enum.Font.GothamSemibold
    KSub.TextSize = 10
    KSub.TextColor3 = Color3.fromRGB(165, 178, 205)

    local KBox = Instance.new("TextBox", KF)
    KBox.Size = UDim2.new(1, -36, 0, 38)
    KBox.Position = UDim2.fromOffset(18, 76)
    KBox.BackgroundColor3 = Color3.fromRGB(22, 27, 42)
    KBox.PlaceholderText = "Enter Password..."
    KBox.PlaceholderColor3 = Color3.fromRGB(115, 128, 155)
    KBox.Text = ""
    KBox.ClearTextOnFocus = false
    KBox.Font = Enum.Font.GothamBold
    KBox.TextSize = 14
    KBox.TextColor3 = Color3.new(1, 1, 1)
    KBox.BorderSizePixel = 0
    Instance.new("UICorner", KBox).CornerRadius = UDim.new(0, 9)
    local kbStroke = Instance.new("UIStroke", KBox)
    kbStroke.Color = Color3.fromRGB(50, 62, 90)
    kbStroke.Thickness = 1.4

    local KBtn = Instance.new("TextButton", KF)
    KBtn.Size = UDim2.new(1, -36, 0, 38)
    KBtn.Position = UDim2.fromOffset(18, 124)
    KBtn.BackgroundColor3 = Color3.fromRGB(0, 185, 225)
    KBtn.Text = "UNLOCK ACCESS"
    KBtn.Font = Enum.Font.GothamBlack
    KBtn.TextSize = 13
    KBtn.TextColor3 = Color3.fromRGB(10, 14, 22)
    KBtn.BorderSizePixel = 0
    Instance.new("UICorner", KBtn).CornerRadius = UDim.new(0, 9)

    local KStat = Instance.new("TextLabel", KF)
    KStat.Size = UDim2.new(1, -30, 0, 20)
    KStat.Position = UDim2.fromOffset(15, 168)
    KStat.BackgroundTransparency = 1
    KStat.Text = "STATUS: LOCKED"
    KStat.Font = Enum.Font.GothamBold
    KStat.TextSize = 11
    KStat.TextColor3 = Color3.fromRGB(140, 155, 185)

    -- Border spin animation habang nasa Key Gate
    local spinCon
    spinCon = RunService.RenderStepped:Connect(function()
        if not KF or not KF.Parent then
            if spinCon then spinCon:Disconnect() end
            return
        end
        kGrad.Rotation = (kGrad.Rotation + 2) % 360
    end)
    table.insert(Con, spinCon)

    makeDraggable(KF, KF)
    Tw(KF, {Size = UDim2.fromOffset(300, 198)}, 0.35, Enum.EasingStyle.Back)

    local checking = false
    local function verifyKey()
        if checking or Unlocked then return end
        checking = true
        local inputKey = string.gsub(KBox.Text or "", "^%s*(.-)%s*$", "%1")
        if inputKey == SECRET_KEY then
            KStat.Text = "✦ ACCESS GRANTED! LOADING HUB... ✦"
            KStat.TextColor3 = Color3.fromRGB(0, 255, 145)
            kbStroke.Color = Color3.fromRGB(0, 255, 145)
            Tw(KBtn, {BackgroundColor3 = Color3.fromRGB(0, 225, 145)}, 0.2)
            KBtn.Text = "UNLOCKED"
            task.wait(0.55)
            Tw(KF, {Size = UDim2.fromOffset(0, 0)}, 0.28, Enum.EasingStyle.Back)
            task.wait(0.3)
            if spinCon then spinCon:Disconnect() end
            if KF then KF:Destroy() end
            launchUltimateHub()
        else
            KStat.Text = "✖ WRONG PASSWORD! TRY AGAIN"
            KStat.TextColor3 = Color3.fromRGB(255, 70, 95)
            kbStroke.Color = Color3.fromRGB(255, 60, 85)
            local basePos = KF.Position
            for _, off in ipairs({-10, 10, -7, 7, -3, 3, 0}) do
                KF.Position = UDim2.new(basePos.X.Scale, basePos.X.Offset + off, basePos.Y.Scale, basePos.Y.Offset)
                task.wait(0.03)
            end
            checking = false
        end
    end

    KBtn.MouseButton1Click:Connect(verifyKey)
    KBox.FocusLost:Connect(function(enter)
        if enter then verifyKey() end
    end)
end
