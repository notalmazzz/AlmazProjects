-- ==========================================
-- Noxus UI (fixed viewport bug, v7)
-- ==========================================
local Noxus = {}
Noxus.__index = Noxus

local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local Theme = {
    Bg        = Color3.fromRGB(15, 15, 19),
    Sidebar   = Color3.fromRGB(19, 19, 24),
    TopBar    = Color3.fromRGB(17, 17, 22),
    Panel     = Color3.fromRGB(24, 24, 31),
    Element   = Color3.fromRGB(33, 33, 43),
    ElementHi = Color3.fromRGB(42, 42, 56),
    Accent    = Color3.fromRGB(59, 130, 246),
    Accent2   = Color3.fromRGB(96, 165, 250),
    Text      = Color3.fromRGB(235, 236, 245),
    Dim       = Color3.fromRGB(135, 138, 158),
    Stroke    = Color3.fromRGB(38, 38, 50),
}

local function GetContainer()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    if syn and syn.protect_gui then
        local sg = Instance.new("ScreenGui")
        pcall(syn.protect_gui, sg)
        sg.Parent = CoreGui
        return sg
    end
    return CoreGui
end

local function Corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = obj
    return c
end

local function Stroke(obj, color, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Stroke
    s.Thickness = thick or 1
    s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function PurgeOldScreens(where)
    if not where then return end
    for _, c in ipairs(where:GetChildren()) do
        if c:IsA("ScreenGui") and (c.Name == "UILayer" or c.Name == "Config") then
            pcall(function() c:Destroy() end)
        end
    end
end

function Noxus:Notify(cfg)
    cfg = cfg or {}
    local win = self.CurrentWindow or Noxus.CurrentWindow
    local gui = self.Gui or (win and win.Gui) or Noxus.ActiveGui
    if not gui then return end
    Noxus._NotifCount = (Noxus._NotifCount or 0) + 1
    local slot = Noxus._NotifCount
    local f = New("Frame", {
        Size = UDim2.new(0, 310, 0, 64),
        Position = UDim2.new(1, -326, 0, 12 + (slot - 1) * 72),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 2500,
    }, gui)
    Corner(f, 8)
    Stroke(f, Theme.Accent, 1, 0.35)
    New("TextLabel", {
        Size = UDim2.new(1, -16, 0, 22),
        Position = UDim2.new(0, 8, 0, 4),
        BackgroundTransparency = 1,
        Text = cfg.Title or "Notification",
        TextColor3 = Theme.Accent2,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = f,
    })
    New("TextLabel", {
        Size = UDim2.new(1, -16, 0, 32),
        Position = UDim2.new(0, 8, 0, 26),
        BackgroundTransparency = 1,
        Text = cfg.Content or "",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = f,
    })
    task.delay(cfg.Duration or 5, function()
        if f and f.Parent then f:Destroy() end
    end)
end

function Noxus:CreateWindow(cfg)
    cfg = cfg or {}
    Noxus._NotifCount = 0
    Noxus.CurrentWindow = nil
    Noxus.ActiveGui = nil

    local container = GetContainer()
    PurgeOldScreens(container)
    pcall(PurgeOldScreens, CoreGui)
    local plr = game:GetService("Players").LocalPlayer
    if plr and plr:FindFirstChild("PlayerGui") then
        pcall(PurgeOldScreens, plr.PlayerGui)
    end

    local gui = New("ScreenGui", {
        Name = "UILayer",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 10,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, container)

    local win = setmetatable({
        Gui = gui,
        Name = cfg.Name or "Noxus UI",
        ToggleKey = cfg.ToggleUIKeybind or "RightShift",
        Tabs = {},
        TabButtons = {},
        Elements = {},
        FlagSetters = {},
        Flags = {},
        ConfigFolder = (cfg.ConfigurationSaving and cfg.ConfigurationSaving.FolderName) or "Noxus",
        ConfigFile = (cfg.ConfigurationSaving and cfg.ConfigurationSaving.FileName) or "Config",
        OpenDropdown = nil,
    }, { __index = Noxus })

    Noxus.CurrentWindow = win
    Noxus.ActiveGui = gui

    local main = New("Frame", {
        Name = "Surface",
        Size = UDim2.new(0, 820, 0, 500),
        Position = UDim2.new(0.5, -410, 0.5, -250),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Active = true,
        ClipsDescendants = true,
    }, gui)
    Corner(main, 10)
    Stroke(main, Theme.Stroke, 1, 0)
    win.Main = main

    local top = New("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Theme.TopBar,
        BorderSizePixel = 0,
        Parent = main,
    })
    Corner(top, 10)

    New("TextLabel", {
        Size = UDim2.new(0, 170, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = win.Name:upper(),
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBlack,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = top,
    })

    local saveBtn = New("TextButton", {
        Size = UDim2.new(0, 64, 0, 24),
        Position = UDim2.new(0, 185, 0.5, -12),
        BackgroundColor3 = Theme.Element,
        Text = "Save",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        Parent = top,
    })
    Corner(saveBtn, 5)
    saveBtn.MouseButton1Click:Connect(function()
        win:SaveConfiguration()
        Noxus:Notify({ Title = "Config", Content = "Saved: " .. win.ConfigFile, Duration = 3 })
    end)

    local loadBtn = New("TextButton", {
        Size = UDim2.new(0, 64, 0, 24),
        Position = UDim2.new(0, 255, 0.5, -12),
        BackgroundColor3 = Theme.Element,
        Text = "Load",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        Parent = top,
    })
    Corner(loadBtn, 5)
    loadBtn.MouseButton1Click:Connect(function()
        win:LoadConfiguration()
        Noxus:Notify({ Title = "Config", Content = "Loaded: " .. win.ConfigFile, Duration = 3 })
    end)

    local searchBox = New("TextBox", {
        Size = UDim2.new(0, 150, 0, 24),
        Position = UDim2.new(0, 330, 0.5, -12),
        BackgroundColor3 = Theme.Element,
        Text = "",
        PlaceholderText = "Search...",
        PlaceholderColor3 = Theme.Dim,
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        ClearTextOnFocus = false,
        Parent = top,
    })
    Corner(searchBox, 5)

    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = searchBox.Text:lower()
        for _, el in ipairs(win.Elements) do
            if el.Row then
                el.Row.Visible = (q == "") or ((el.Name or ""):lower():find(q, 1, true) ~= nil)
            end
        end
    end)

    local hideBtn = New("TextButton", {
        Size = UDim2.new(0, 28, 0, 24),
        Position = UDim2.new(1, -38, 0.5, -12),
        BackgroundColor3 = Theme.Element,
        Text = "-",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        Parent = top,
    })
    Corner(hideBtn, 5)
    hideBtn.MouseButton1Click:Connect(function()
        win:CloseDropdown()
        main.Visible = not main.Visible
    end)

    local side = New("Frame", {
        Size = UDim2.new(0, 170, 1, -42),
        Position = UDim2.new(0, 0, 0, 42),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = main,
    })
    win.Side = side

    local sideList = New("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = side,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = sideList,
    })
    win.SideList = sideList

    local content = New("Frame", {
        Size = UDim2.new(1, -186, 1, -54),
        Position = UDim2.new(0, 180, 0, 46),
        BackgroundTransparency = 1,
        Parent = main,
    })
    win.Content = content

    local blocker = New("TextButton", {
        Name = "OverlayBlocker",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 1999,
    }, gui)
    blocker.MouseButton1Click:Connect(function()
        win:CloseDropdown()
    end)
    win.Blocker = blocker

    local overlay = New("Frame", {
        Name = "Overlay",
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Active = true,
        Visible = false,
        ZIndex = 2000,
    }, gui)
    Corner(overlay, 6)
    Stroke(overlay, Theme.Stroke, 1, 0)
    win.Overlay = overlay

    local dragging, dragStart, startPos
    top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = main.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    local toggleEnum
    if typeof(win.ToggleKey) == "EnumItem" then
        toggleEnum = win.ToggleKey
    else
        toggleEnum = Enum.KeyCode[win.ToggleKey]
    end
    win.ToggleEnum = toggleEnum

    UIS.InputBegan:Connect(function(input, gp)
        if gp then return end
        if toggleEnum and input.KeyCode == toggleEnum then
            win:CloseDropdown()
            main.Visible = not main.Visible
        end
    end)

    return win
end

function Noxus:CloseDropdown()
    local win = self.CurrentWindow or Noxus.CurrentWindow
    if not win then return end
    win.OpenDropdown = nil
    if win.Overlay then
        win.Overlay.Visible = false
        for _, c in ipairs(win.Overlay:GetChildren()) do
            if not c:IsA("UICorner") and not c:IsA("UIStroke") then c:Destroy() end
        end
    end
    if win.Blocker then
        win.Blocker.Visible = false
    end
end

function Noxus:CreateTab(name, icon)
    local win = self.CurrentWindow or Noxus.CurrentWindow
    local tab = setmetatable({
        Name = name,
        Icon = icon,
        Window = win,
        Columns = {},
        ActiveColumn = 1,
        Page = nil,
    }, { __index = Noxus })

    local btn = New("TextButton", {
        Size = UDim2.new(1, -12, 0, 34),
        Position = UDim2.new(0, 6, 0, 0),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        Text = "  " .. ((icon and (icon .. "  ") or "") .. name),
        TextColor3 = Theme.Dim,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, win.SideList)
    Corner(btn, 6)

    local page = New("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = win.Content,
    })

    local function MakeColumn(xPos)
        local col = New("ScrollingFrame", {
            Size = UDim2.new(0.5, -6, 1, 0),
            Position = UDim2.new(xPos, 6, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = page,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = col,
        })
        return col
    end

    tab.Columns[1] = MakeColumn(0)
    tab.Columns[2] = MakeColumn(0.5)
    tab.Page = page

    table.insert(win.Tabs, tab)
    win.TabButtons[tab] = btn

    local function Switch()
        win:CloseDropdown()
        for _, t in ipairs(win.Tabs) do
            t.Page.Visible = (t == tab)
            local b = win.TabButtons[t]
            if b then
                b.BackgroundColor3 = (t == tab) and Theme.Element or Theme.Sidebar
                b.TextColor3 = (t == tab) and Theme.Text or Theme.Dim
            end
        end
    end

    btn.MouseButton1Click:Connect(Switch)
    if #win.Tabs == 1 then Switch() end

    return tab
end

function Noxus:CreateSection(name, colArg)
    local host = self
    local tab = host.Columns and host or host.Tab
    local win = (tab and tab.Window) or self.CurrentWindow or Noxus.CurrentWindow
    if not tab or not win then return end

    local colIdx = tab.ActiveColumn or 1
    if colArg == 2 or colArg == "right" then
        colIdx = 2
    elseif colArg == 1 or colArg == "left" then
        colIdx = 1
    end
    tab.ActiveColumn = colIdx
    local col = tab.Columns[colIdx]

    local secFrame = New("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
        Parent = col,
    })

    New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        Position = UDim2.new(0, 2, 0, 2),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = secFrame,
    })
    New("Frame", {
        Size = UDim2.new(1, -4, 0, 1),
        Position = UDim2.new(0, 2, 1, -2),
        BackgroundColor3 = Theme.Stroke,
        BorderSizePixel = 0,
        Parent = secFrame,
    })

    return setmetatable({
        Column = col,
        Tab = tab,
        Window = win,
        Name = name,
    }, { __index = Noxus })
end

local function ResolveCol(host)
    if host.Column then return host.Column end
    if host.Columns then return host.Columns[host.ActiveColumn or 1] end
    return nil
end

local function RegisterElement(win, host, name, row, flag, setter)
    local rec = { Name = name, Row = row, Flag = flag, Set = setter }
    table.insert(win.Elements, rec)
    if flag then
        win.FlagSetters[flag] = setter
    end
    return rec
end

function Noxus:CreateToggle(cfg)
    cfg = cfg or {}
    local tab = self.Columns and self or self.Tab
    local win = (tab and tab.Window) or self.CurrentWindow or Noxus.CurrentWindow
    local col = ResolveCol(self)
    if not col or not win then return end

    local state = cfg.CurrentValue and true or false
    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = col,
    })
    Corner(row, 6)

    New("TextLabel", {
        Size = UDim2.new(1, -46, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = cfg.Name or "Toggle",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })

    local circle = New("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(1, -26, 0.5, -8),
        BackgroundColor3 = state and Theme.Accent or Theme.Element,
        BorderSizePixel = 0,
        Parent = row,
    })
    Corner(circle, 99)
    local cStroke = Stroke(circle, state and Theme.Accent2 or Theme.Stroke, 1, state and 0 or 0.4)

    local inner = New("Frame", {
        Size = UDim2.new(0, 6, 0, 6),
        Position = UDim2.new(0.5, -3, 0.5, -3),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Visible = state,
        Parent = circle,
    })
    Corner(inner, 99)

    local function Apply(v, fire)
        state = v
        TweenService:Create(circle, TweenInfo.new(0.12), {
            BackgroundColor3 = v and Theme.Accent or Theme.Element,
        }):Play()
        TweenService:Create(cStroke, TweenInfo.new(0.12), {
            Color = v and Theme.Accent2 or Theme.Stroke,
            Transparency = v and 0 or 0.4,
        }):Play()
        inner.Visible = v
        if cfg.Flag then win.Flags[cfg.Flag] = v end
        if fire and cfg.Callback then task.spawn(function() cfg.Callback(v) end) end
    end

    row.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            Apply(not state, true)
        end
    end)

    if cfg.Flag then win.Flags[cfg.Flag] = state end
    RegisterElement(win, self, cfg.Name or "Toggle", row, cfg.Flag, function(v) Apply(v == true, false) end)

    return {
        Frame = row,
        Set = function(v) Apply(v == true, true) end,
        Get = function() return state end,
    }
end

function Noxus:CreateSlider(cfg)
    cfg = cfg or {}
    local tab = self.Columns and self or self.Tab
    local win = (tab and tab.Window) or self.CurrentWindow or Noxus.CurrentWindow
    local col = ResolveCol(self)
    if not col or not win then return end

    local minV = (cfg.Range and cfg.Range[1]) or 0
    local maxV = (cfg.Range and cfg.Range[2]) or 100
    local step = cfg.Increment or 1
    local val = cfg.CurrentValue or minV

    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = col,
    })
    Corner(row, 6)

    New("TextLabel", {
        Size = UDim2.new(1, -80, 0, 16),
        Position = UDim2.new(0, 10, 0, 4),
        BackgroundTransparency = 1,
        Text = cfg.Name or "Slider",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })

    local valueLbl = New("TextLabel", {
        Size = UDim2.new(0, 60, 0, 16),
        Position = UDim2.new(1, -68, 0, 4),
        BackgroundTransparency = 1,
        Text = tostring(val),
        TextColor3 = Theme.Dim,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = row,
    })

    local bar = New("TextButton", {
        Size = UDim2.new(1, -20, 0, 8),
        Position = UDim2.new(0, 10, 0, 26),
        BackgroundColor3 = Theme.Element,
        Text = "",
        AutoButtonColor = false,
        Parent = row,
    })
    Corner(bar, 99)

    local fill = New("Frame", {
        Size = UDim2.new((val - minV) / math.max(maxV - minV, 1), 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = bar,
    })
    Corner(fill, 99)

    local knob = New("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((val - minV) / math.max(maxV - minV, 1), 0, 0.5, 0),
        BackgroundColor3 = Theme.Accent2,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = bar,
    })
    Corner(knob, 99)

    local function Format(v)
        if step < 1 then
            return (string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", ""))
        end
        return tostring(math.floor(v + 0.5))
    end

    local function Apply(v, fire)
        v = math.clamp(v, minV, maxV)
        local rel = (v - minV) / math.max(maxV - minV, 1)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        valueLbl.Text = Format(v)
        if cfg.Flag then win.Flags[cfg.Flag] = v end
        if fire and cfg.Callback then task.spawn(function() cfg.Callback(v) end) end
    end

    local dragging = false
    local function FromInput(input)
        if bar.AbsoluteSize.X <= 0 then return end
        local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local raw = minV + rel * (maxV - minV)
        local v = math.floor(raw / step + 0.5) * step
        Apply(v, true)
    end

    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            FromInput(i)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            FromInput(i)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    if cfg.Flag then win.Flags[cfg.Flag] = val end
    RegisterElement(win, self, cfg.Name or "Slider", row, cfg.Flag, function(v)
        if type(v) == "number" then Apply(v, false) end
    end)

    return {
        Frame = row,
        Set = function(v) Apply(v, true) end,
        Get = function() return win.Flags[cfg.Flag] or val end,
    }
end

function Noxus:CreateDropdown(cfg)
    cfg = cfg or {}
    local tab = self.Columns and self or self.Tab
    local win = (tab and tab.Window) or self.CurrentWindow or Noxus.CurrentWindow
    local col = ResolveCol(self)
    if not col or not win then return end

    local options = {}
    for _, v in ipairs(cfg.Options or {}) do table.insert(options, v) end

    local multiple = cfg.MultipleOptions or false
    local selected = {}

    local function InitSelected(init)
        selected = {}
        if type(init) == "table" then
            for _, v in ipairs(init) do
                if table.find(options, v) then selected[v] = true end
            end
        elseif type(init) == "string" then
            if table.find(options, init) then selected[init] = true end
        end
        if (not multiple) and (not next(selected)) and options[1] then
            selected[options[1]] = true
        end
    end
    InitSelected(cfg.CurrentOption)

    local function GetList()
        local t = {}
        for _, o in ipairs(options) do
            if selected[o] then table.insert(t, o) end
        end
        return t
    end

    local function Display()
        local l = GetList()
        if #l == 0 then return "Select..." end
        if multiple then return table.concat(l, ", ") end
        return l[1] or "Select..."
    end

    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = col,
    })
    Corner(row, 6)

    New("TextLabel", {
        Size = UDim2.new(0.5, -10, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = cfg.Name or "Dropdown",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })

    local btn = New("TextButton", {
        Size = UDim2.new(0, 140, 0, 22),
        Position = UDim2.new(1, -148, 0.5, -11),
        BackgroundColor3 = Theme.Element,
        Text = Display() .. "  v",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = row,
    })
    Corner(btn, 5)

    local function FireChange(fire)
        btn.Text = Display() .. "  v"
        local list = GetList()
        if cfg.Flag then win.Flags[cfg.Flag] = list end
        if fire and cfg.Callback then
            task.spawn(function() cfg.Callback(list) end)
        end
    end

    btn.MouseButton1Click:Connect(function()
        if win.OpenDropdown == cfg then
            win:CloseDropdown()
            return
        end
        win:CloseDropdown()

        local ov = win.Overlay
        local width = math.max(row.AbsoluteSize.X, 170)
        local maxVisible = math.min(#options, 8)
        local height = math.max(maxVisible * 24 + 8, 32)

        for _, c in ipairs(ov:GetChildren()) do
            if not c:IsA("UICorner") and not c:IsA("UIStroke") then c:Destroy() end
        end

        local abs = row.AbsolutePosition
        local vp = Cam and Cam.ViewportSize or Vector2.new(1920, 1080)
        local x = abs.X
        local y = abs.Y + row.AbsoluteSize.Y + 2
        if y + height > vp.Y - 10 then
            y = abs.Y - height - 2
        end

        ov.Position = UDim2.fromOffset(x, y)
        ov.Size = UDim2.fromOffset(width, height)
        ov.Visible = true
        if win.Blocker then win.Blocker.Visible = true end
        win.OpenDropdown = cfg

        local listFrame = New("ScrollingFrame", {
            Size = UDim2.new(1, -4, 1, -4),
            Position = UDim2.new(0, 2, 0, 2),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = ov,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            Parent = listFrame,
        })

        if #options == 0 then
            New("TextLabel", {
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                Text = "No players",
                TextColor3 = Theme.Dim,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                Parent = listFrame,
            })
        else
            for _, opt in ipairs(options) do
                local isSel = selected[opt] == true
                local ob = New("TextButton", {
                    Size = UDim2.new(1, 0, 0, 22),
                    BackgroundColor3 = isSel and Theme.ElementHi or Theme.Panel,
                    Text = (multiple and (isSel and "  [+] " or "  [ ] ") or "  ") .. tostring(opt),
                    TextColor3 = isSel and Theme.Accent2 or Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutoButtonColor = false,
                    Parent = listFrame,
                })
                Corner(ob, 4)

                ob.MouseButton1Click:Connect(function()
                    if multiple then
                        selected[opt] = not selected[opt]
                        local now = selected[opt] == true
                        ob.BackgroundColor3 = now and Theme.ElementHi or Theme.Panel
                        ob.TextColor3 = now and Theme.Accent2 or Theme.Text
                        ob.Text = (now and "  [+] " or "  [ ] ") .. tostring(opt)
                        FireChange(true)
                    else
                        selected = { [opt] = true }
                        FireChange(true)
                        win:CloseDropdown()
                    end
                end)
            end
        end
    end)

    if cfg.Flag then win.Flags[cfg.Flag] = GetList() end

    RegisterElement(win, self, cfg.Name or "Dropdown", row, cfg.Flag, function(v)
        if type(v) == "table" then
            selected = {}
            for _, x in ipairs(v) do
                if table.find(options, x) then selected[x] = true end
            end
            FireChange(false)
        elseif type(v) == "string" then
            selected = { [v] = true }
            FireChange(false)
        end
    end)

    return {
        Frame = row,
        Refresh = function(self, newOptions, keepCurrent)
            if type(newOptions) == "table" then
                options = {}
                for _, v in ipairs(newOptions) do table.insert(options, v) end
            end

            if keepCurrent then
                local newSel = {}
                for k, v in pairs(selected) do
                    if table.find(options, k) and v then newSel[k] = true end
                end
                selected = newSel
                if (not multiple) and (not next(selected)) and options[1] then
                    selected[options[1]] = true
                end
            else
                selected = {}
                InitSelected(cfg.CurrentOption)
            end

            btn.Text = Display() .. "  v"
            local list = GetList()
            if cfg.Flag then win.Flags[cfg.Flag] = list end
            if cfg.Callback then task.spawn(function() cfg.Callback(list) end) end
            if win.OpenDropdown == cfg then
                win:CloseDropdown()
            end
        end,
    }
end

function Noxus:CreateButton(cfg)
    cfg = cfg or {}
    local tab = self.Columns and self or self.Tab
    local win = (tab and tab.Window) or self.CurrentWindow or Noxus.CurrentWindow
    local col = ResolveCol(self)
    if not col or not win then return end

    local b = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Theme.Panel,
        Text = cfg.Name or "Button",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        Parent = col,
    })
    Corner(b, 6)
    b.MouseButton1Click:Connect(function()
        if cfg.Callback then task.spawn(function() cfg.Callback() end) end
    end)

    RegisterElement(win, self, cfg.Name or "Button", b, nil, nil)
    return { Frame = b }
end

function Noxus:CreateKeybind(cfg)
    cfg = cfg or {}
    local tab = self.Columns and self or self.Tab
    local win = (tab and tab.Window) or self.CurrentWindow or Noxus.CurrentWindow
    local col = ResolveCol(self)
    if not col or not win then return end

    local current = cfg.CurrentKeybind or ""
    local binding = false

    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = col,
    })
    Corner(row, 6)

    New("TextLabel", {
        Size = UDim2.new(1, -100, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = cfg.Name or "Keybind",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })

    local btn = New("TextButton", {
        Size = UDim2.new(0, 82, 0, 22),
        Position = UDim2.new(1, -90, 0.5, -11),
        BackgroundColor3 = Theme.Element,
        Text = (current ~= "" and current) or "None",
        TextColor3 = Theme.Accent2,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        Parent = row,
    })
    Corner(btn, 5)

    local function ApplyKey(keyName)
        current = keyName or ""
        btn.Text = (current ~= "" and current) or "None"
        if cfg.Flag then win.Flags[cfg.Flag] = current end
    end

    btn.MouseButton1Click:Connect(function()
        binding = true
        btn.Text = "Press key..."
    end)

    UIS.InputBegan:Connect(function(input, gp)
        if binding then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                binding = false
                ApplyKey(input.KeyCode.Name)
            end
            return
        end
        if gp then return end
        if current ~= "" and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == current then
            if cfg.Callback then task.spawn(function() cfg.Callback() end) end
        end
    end)

    if cfg.Flag then win.Flags[cfg.Flag] = current end
    RegisterElement(win, self, cfg.Name or "Keybind", row, cfg.Flag, function(v)
        if type(v) == "string" then ApplyKey(v) end
    end)

    return { Frame = row }
end

function Noxus:CreateParagraph(cfg)
    cfg = cfg or {}
    local tab = self.Columns and self or self.Tab
    local win = (tab and tab.Window) or self.CurrentWindow or Noxus.CurrentWindow
    local col = ResolveCol(self)
    if not col or not win then return end

    local content = cfg.Content or ""
    local lines = math.max(1, math.ceil(#content / 42))
    local height = 26 + lines * 14

    local p = New("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = col,
    })
    Corner(p, 6)

    New("TextLabel", {
        Size = UDim2.new(1, -16, 0, 18),
        Position = UDim2.new(0, 8, 0, 4),
        BackgroundTransparency = 1,
        Text = cfg.Title or "",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = p,
    })

    New("TextLabel", {
        Size = UDim2.new(1, -16, 0, height - 24),
        Position = UDim2.new(0, 8, 0, 22),
        BackgroundTransparency = 1,
        Text = content,
        TextColor3 = Theme.Dim,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = p,
    })

    RegisterElement(win, self, cfg.Title or "Paragraph", p, nil, nil)
    return { Frame = p }
end

-- ==========================================
-- MAIN (Durka)
-- ==========================================
local version = "2.0"
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Cam = Workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Window = Noxus:CreateWindow({
    Name = "Almaz Ware | Version " .. version,
    ToggleUIKeybind = "U",
    KeySystem = false,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "NoxusConfigs",
        FileName = "Example"
    }
})

local MainTab = Window:CreateTab("Aimbot")
local VisualTab = Window:CreateTab("Visuals")
local TeleportTab = Window:CreateTab("Teleport")
local PlayerTab = Window:CreateTab("Player")
local MiscTab = Window:CreateTab("Misc")

local currentChar, currentHRP, currentHead

local ESPContainer = (gethui and gethui()) or game.CoreGui
local ESPLayer = nil
local ESPLayerName = "_L"
local function EnsureESPLayer()
    if not ESPLayer or not ESPLayer.Parent then
        ESPLayer = Instance.new("ScreenGui")
        ESPLayer.Name = ESPLayerName
        ESPLayer.ResetOnSpawn = false
        ESPLayer.IgnoreGuiInset = true
        ESPLayer.DisplayOrder = 1
        ESPLayer.Parent = ESPContainer
    end
    return ESPLayer
end

local SafeZoneESP = { Enabled = false, IndicatorEnabled = false, Tracked = {}, IndicatorsObjects = {}, Connection = nil }
local Fly = { Enabled = false, Noclip = true, Speed = 20, Pos = nil, Event = nil }
local GunESP = { Enabled = false, Tracked = {}, Connections = {} }
local PlayerESP = { Enabled = false, Objects = {}, Connections = {} }
local AutoFire = { Enabled = false, AimPart = "Head", MaxDistance = 1000, UsePrediction = false, PredictionAmount = 0, UseTargetList = false, TargetList = {} }
local AimLock = { Enabled = false, AimPart = "Head", Target = nil, Event = nil }
local TPWalk = { Enabled = false, Speed = 10, Connection = nil }
local CurrentGun, CurrentGunConfig, OriginalRecoil = nil, nil, {}
local NoRecoilEnabled, AutoReloadEnabled = false, false
local EnabledTpToSky, TargetForTpToPlayer, EnabledTpToPlayer, EnabledNoFallDamage = false, nil, false, false

local ReplicationManager = ReplicatedStorage:FindFirstChild("ReplicationManager")
local reloadEventRM = ReplicationManager and ReplicationManager:FindFirstChild("reload")
local fireEventRM = ReplicationManager and ReplicationManager:FindFirstChild("Fire")
local rems = ReplicatedStorage:FindFirstChild("rems")
local events = rems and rems:FindFirstChild("events")
local server = events and events:FindFirstChild("server")
local reloadEvent = server and server:FindFirstChild("reload")
local fireEvent = server and server:FindFirstChild("fire")

local CheckAdmin = false
local AdminAction = "Сообщение"
local AdminNicknames = { "BanDimon2014", "karasTV9", "Mosristria", "enotek5151", "Pycc_TyT", "VIP_B0t" }
local UserIds = { 2950286522, 3853153492, 11127671047, 7797944122, 8927297163, 2451708225, 1702966200 }

local function GetTeamColor(plr)
    if plr.TeamColor and plr.TeamColor ~= BrickColor.new("White") then
        return plr.TeamColor.Color
    end
    return Color3.fromRGB(255, 255, 255)
end
local function IsGun(tool) return tool and tool:IsA("Tool") and tool:FindFirstChild("ConfigGun") ~= nil end
local function IsInPlayerChar(tool)
    if not (tool and tool:IsA("Tool")) then return true end
    local parent = tool.Parent
    if parent and Players:GetPlayerFromCharacter(parent) then return true end
    if parent and parent:IsA("Backpack") then return true end
    return false
end
local function IsInSafeZone(plr)
    if not plr or not plr.Character then return false end
    local char = plr.Character
    if char:FindFirstChildOfClass("ForceField") then return true end
    if plr:GetAttribute("SafeZone") == true or char:GetAttribute("SafeZone") == true then return true end
    local zones = Workspace:FindFirstChild("SafeZones")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if zones and hrp then
        for _, zone in ipairs(zones:GetChildren()) do
            if zone:IsA("BasePart") then
                if (hrp.Position - zone.Position).Magnitude <= zone.Size.Magnitude / 2 then return true end
            end
        end
    end
    return false
end
local function IsPlayerTargeted(player, userList, targets)
    if not userList then return true end
    if not targets or #targets == 0 then return false end
    return table.find(targets, player.Name) ~= nil
end

local function AddPlayerESP(plr)
    if plr == LocalPlayer or not plr.Character then return end
    if PlayerESP.Objects[plr] then
        for _, obj in ipairs(PlayerESP.Objects[plr]) do if obj then obj:Destroy() end end
        PlayerESP.Objects[plr] = nil
    end
    local layer = EnsureESPLayer()
    local box = Instance.new("Frame")
    box.Name = "_a"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.Parent = layer
    local stroke = Instance.new("UIStroke")
    stroke.Color = GetTeamColor(plr)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.1
    stroke.Parent = box
    local label = Instance.new("TextLabel")
    label.Name = "_b"
    label.BackgroundTransparency = 1
    label.TextColor3 = GetTeamColor(plr)
    label.TextSize = 12
    label.Font = Enum.Font.GothamBold
    label.TextStrokeTransparency = 0.2
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.Parent = layer
    PlayerESP.Objects[plr] = {box, label, stroke}
end

local function RemovePlayerESP(plr)
    if PlayerESP.Objects[plr] then
        for _, obj in ipairs(PlayerESP.Objects[plr]) do if obj then obj:Destroy() end end
        PlayerESP.Objects[plr] = nil
    end
end

local function StartPlayerESP()
    if PlayerESP.Enabled then return end
    PlayerESP.Enabled = true
    EnsureESPLayer()
    for _, plr in ipairs(Players:GetPlayers()) do AddPlayerESP(plr) end
    PlayerESP.Connections.PlayerAdded = Players.PlayerAdded:Connect(function(plr)
        plr.CharacterAdded:Connect(function()
            task.wait(0.5)
            if PlayerESP.Enabled then AddPlayerESP(plr) end
        end)
        if plr.Character then AddPlayerESP(plr) end
    end)
    PlayerESP.Connections.PlayerRemoving = Players.PlayerRemoving:Connect(RemovePlayerESP)
    task.spawn(function()
        while PlayerESP.Enabled do
            local localHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            for plr, objs in pairs(PlayerESP.Objects) do
                local char = plr.Character
                local box, label, stroke = objs[1], objs[2], objs[3]
                if char and box and label then
                    local hum = char:FindFirstChild("Humanoid")
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    local head = char:FindFirstChild("Head")
                    if hum and hum.Health > 0 and hrp and head then
                        local topPos, topOn = Cam:WorldToScreenPoint(head.Position + Vector3.new(0, 2.5, 0))
                        local botPos, botOn = Cam:WorldToScreenPoint(hrp.Position - Vector3.new(0, 3, 0))
                        if topOn and botOn and topPos.Z > 0 and botPos.Z > 0 then
                            local height = math.max(math.abs(botPos.Y - topPos.Y), 10)
                            local width = height * 0.55
                            local x, y = topPos.X - width / 2, topPos.Y
                            box.Visible = true
                            box.Position = UDim2.fromOffset(x, y)
                            box.Size = UDim2.fromOffset(width, height)
                            if stroke then stroke.Color = GetTeamColor(plr) end
                            local distance = localHRP and math.floor((localHRP.Position - hrp.Position).Magnitude) or 0
                            label.Visible = true
                            label.Text = plr.Name .. " | " .. math.floor(hum.Health) .. " HP | [" .. distance .. " studs]"
                            label.TextColor3 = GetTeamColor(plr)
                            label.Position = UDim2.fromOffset(x - 40, y - 20)
                            label.Size = UDim2.fromOffset(width + 80, 18)
                        else
                            box.Visible = false; label.Visible = false
                        end
                    else
                        box.Visible = false; label.Visible = false
                    end
                end
            end
            task.wait()
        end
    end)
end

local function StopPlayerESP()
    PlayerESP.Enabled = false
    for plr in pairs(PlayerESP.Objects) do RemovePlayerESP(plr) end
    for _, conn in pairs(PlayerESP.Connections) do if conn then conn:Disconnect() end end
    PlayerESP.Connections = {}
end

local function CreateGunEsp(tool)
    if not GunESP.Enabled or not tool or not IsGun(tool) or GunESP.Tracked[tool] or IsInPlayerChar(tool) then return end
    local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
    if not handle then return end
    local layer = EnsureESPLayer()
    local label = Instance.new("TextLabel")
    label.Name = "_c"
    label.BackgroundTransparency = 1
    label.TextSize = 14
    label.TextColor3 = Color3.fromRGB(0, 236, 220)
    label.TextStrokeTransparency = 0.4
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.Font = Enum.Font.SourceSansBold
    label.Text = tool.Name
    label.Size = UDim2.fromOffset(200, 40)
    label.Visible = false
    label.Parent = layer
    GunESP.Tracked[tool] = {label = label, handle = handle}
end

local function RemoveGunESP(tool)
    local track = GunESP.Tracked[tool]
    if track then if track.label then track.label:Destroy() end; GunESP.Tracked[tool] = nil end
end

local function StartGunEsp()
    if GunESP.Enabled then return end
    GunESP.Enabled = true
    EnsureESPLayer()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Tool") and IsGun(obj) and not IsInPlayerChar(obj) then CreateGunEsp(obj) end
    end
    GunESP.Connections.DescendantAdded = Workspace.DescendantAdded:Connect(function(obj)
        if GunESP.Enabled and obj:IsA("Tool") then
            task.delay(0.5, function()
                if obj and obj.Parent and IsGun(obj) and not IsInPlayerChar(obj) then CreateGunEsp(obj) end
            end)
        end
    end)
    GunESP.Connections.DescendantRemoving = Workspace.DescendantRemoving:Connect(function(obj)
        if obj:IsA("Tool") and GunESP.Tracked[obj] then RemoveGunESP(obj) end
    end)
    task.spawn(function()
        while GunESP.Enabled do
            local localHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            for tool, track in pairs(GunESP.Tracked) do
                if tool.Parent and track.handle and track.label then
                    local pos, on = Cam:WorldToScreenPoint(track.handle.Position)
                    if on and pos.Z > 0 then
                        local dist = localHRP and math.floor((localHRP.Position - track.handle.Position).Magnitude) or 0
                        track.label.Visible = true
                        track.label.Text = tool.Name .. " [" .. dist .. "]"
                        track.label.Position = UDim2.fromOffset(pos.X - 100, pos.Y - 20)
                    else
                        track.label.Visible = false
                    end
                else
                    RemoveGunESP(tool)
                end
            end
            task.wait(0.05)
        end
    end)
end

local function StopGunEsp()
    GunESP.Enabled = false
    for tool in pairs(GunESP.Tracked) do RemoveGunESP(tool) end
    for _, conn in pairs(GunESP.Connections) do if conn then conn:Disconnect() end end
    GunESP.Connections = {}
end

local function CreateSafeZoneESP(zone)
    if not SafeZoneESP.Enabled or not zone or not zone:IsA("BasePart") or SafeZoneESP.Tracked[zone] then return end
    local layer = EnsureESPLayer()
    local label = Instance.new("TextLabel")
    label.Name = "_d"
    label.BackgroundTransparency = 1
    label.Text = "SAFE"
    label.TextColor3 = Color3.fromRGB(0, 170, 255)
    label.TextSize = 12
    label.Font = Enum.Font.GothamBold
    label.Size = UDim2.fromOffset(80, 16)
    label.Visible = false
    label.Parent = layer
    SafeZoneESP.Tracked[zone] = label
end

local function RemoveSafeZoneESP(zone)
    local label = SafeZoneESP.Tracked[zone]
    if label then label:Destroy(); SafeZoneESP.Tracked[zone] = nil end
end

local function StartSafeZoneESP()
    if SafeZoneESP.Enabled then return end
    SafeZoneESP.Enabled = true
    EnsureESPLayer()
    local zones = Workspace:FindFirstChild("SafeZones")
    if zones then
        for _, z in ipairs(zones:GetChildren()) do if z:IsA("BasePart") then CreateSafeZoneESP(z) end end
        SafeZoneESP.Connection = zones.ChildAdded:Connect(function(obj)
            if SafeZoneESP.Enabled and obj:IsA("BasePart") then CreateSafeZoneESP(obj) end
        end)
        zones.ChildRemoved:Connect(RemoveSafeZoneESP)
    end
    task.spawn(function()
        while SafeZoneESP.Enabled do
            for zone, label in pairs(SafeZoneESP.Tracked) do
                if zone.Parent and label then
                    local pos, on = Cam:WorldToScreenPoint(zone.Position)
                    if on and pos.Z > 0 then
                        label.Visible = true
                        label.Position = UDim2.fromOffset(pos.X - 40, pos.Y - 8)
                    else
                        label.Visible = false
                    end
                else
                    RemoveSafeZoneESP(zone)
                end
            end
            task.wait(0.1)
        end
    end)
end

local function StopSafeZoneEsp()
    SafeZoneESP.Enabled = false
    for zone in pairs(SafeZoneESP.Tracked) do RemoveSafeZoneESP(zone) end
    if SafeZoneESP.Connection then SafeZoneESP.Connection:Disconnect(); SafeZoneESP.Connection = nil end
end

local function GetAllPlayers()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(names, p.Name) end
    end
    return names
end

local function CanSee(from, to, ignore)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore or {}
    params.IgnoreWater = true
    return Workspace:Raycast(from, to - from, params) == nil
end

local function ClosestPlayer()
    local mousePos = UIS:GetMouseLocation()
    local myChar = LocalPlayer.Character
    if not myChar then return nil, nil, nil end
    local myHead = myChar:FindFirstChild("Head") or myChar:FindFirstChild("HumanoidRootPart")
    if not myHead then return nil, nil, nil end
    local closest, closestPos, closestPart, bestDist = nil, nil, nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and IsPlayerTargeted(plr, AutoFire.UseTargetList, AutoFire.TargetList) then
            local char = plr.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local head = char:FindFirstChild(AutoFire.AimPart) or char:FindFirstChild("Head")
                if hum and hum.Health > 0 and head then
                    local screenPos, onScreen = Cam:WorldToViewportPoint(head.Position)
                    if onScreen and screenPos.Z > 0 then
                        local d = (mousePos - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                        if d < bestDist and CanSee(myHead.Position, head.Position, {myChar, char}) then
                            bestDist = d; closest = plr; closestPart = head; closestPos = head.Position
                        end
                    end
                end
            end
        end
    end
    return closest, closestPos, closestPart
end

local MainSec1 = MainTab:CreateSection("AimLock", 1)
local MainSec2 = MainTab:CreateSection("AutoFire", 2)

MainSec1:CreateToggle({ Name = "Enable Aimlock", CurrentValue = false, Flag = "Aimlock", Callback = function(v) AimLock.Enabled = v end })
MainSec1:CreateDropdown({
    Name = "Aim Part",
    Options = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"},
    CurrentOption = {"Head"},
    MultipleOptions = false,
    Flag = "AimLockPartDrop",
    Callback = function(opts) AimLock.AimPart = opts[1] or "Head" end
})
MainSec1:CreateKeybind({
    Name = "Aimlock Key",
    CurrentKeybind = "",
    Flag = "KeybindAimLock",
    Callback = function()
        if not AimLock.Enabled then return end
        if AimLock.Target then AimLock.Target = nil; UIS.MouseBehavior = Enum.MouseBehavior.Default; return end
        local mousePos = UIS:GetMouseLocation()
        local closest, bestDist = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local char = plr.Character
                local hum = char:FindFirstChild("Humanoid")
                if hum and hum.Health > 0 then
                    local part = char:FindFirstChild(AimLock.AimPart) or char:FindFirstChild("Head")
                    if part then
                        local pos, onScreen = Cam:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local distance = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                            if distance < bestDist then bestDist = distance; closest = plr end
                        end
                    end
                end
            end
        end
        if closest then AimLock.Target = closest; UIS.MouseBehavior = Enum.MouseBehavior.LockCenter end
    end
})

MainSec2:CreateToggle({ Name = "Auto Fire", CurrentValue = false, Flag = "AutoFireToggle", Callback = function(v) AutoFire.Enabled = v end })
MainSec2:CreateToggle({ Name = "Use Prediction", CurrentValue = false, Flag = "AutoFireUsePrediction", Callback = function(v) AutoFire.UsePrediction = v end })
MainSec2:CreateSlider({ Name = "Prediction Amount", Range = {0, 1}, Increment = 0.01, CurrentValue = 0, Flag = "PredictionAmountAutoFireSlider", Callback = function(v) AutoFire.PredictionAmount = v end })
MainSec2:CreateToggle({ Name = "Use Target List", CurrentValue = false, Flag = "ToggleTargetListAutoFire", Callback = function(v) AutoFire.UseTargetList = v end })

local TargetListAutoFire = MainSec2:CreateDropdown({
    Name = "Target List",
    Options = GetAllPlayers(),
    CurrentOption = {},
    MultipleOptions = true,
    Flag = "TargetListAutoFireDropdown",
    Callback = function(opts) AutoFire.TargetList = opts or {} end
})

local VisSec1 = VisualTab:CreateSection("ESP", 1)
local VisSec2 = VisualTab:CreateSection("World", 2)
VisSec1:CreateToggle({ Name = "Player ESP", CurrentValue = false, Flag = "PlayerESPToggle", Callback = function(v) if v then StartPlayerESP() else StopPlayerESP() end end })
VisSec1:CreateToggle({ Name = "Gun ESP", CurrentValue = false, Flag = "GunESPToggle", Callback = function(v) if v then StartGunEsp() else StopGunEsp() end end })
VisSec1:CreateToggle({ Name = "SafeZone ESP", CurrentValue = false, Flag = "SafeZoneEspToggle", Callback = function(v) if v then StartSafeZoneESP() else StopSafeZoneEsp() end end })
VisSec2:CreateButton({
    Name = "Baseplate to Grass",
    Callback = function()
        for _, part in ipairs(Workspace:GetDescendants()) do
            if part:IsA("BasePart") and part.Name == "Baseplate" then
                part.Color = Color3.fromRGB(75, 151, 75)
                part.Material = Enum.Material.Grass
            end
        end
    end
})

local TeleSec1 = TeleportTab:CreateSection("Teleport", 1)
local TeleSec2 = TeleportTab:CreateSection("Keybinds", 2)
TeleSec1:CreateToggle({ Name = "TP to Sky", CurrentValue = false, Flag = "TpToSkyToggle", Callback = function(v) EnabledTpToSky = v end })
TeleSec1:CreateToggle({ Name = "TP to Player", CurrentValue = false, Flag = "TpToPlayerToggle", Callback = function(v) EnabledTpToPlayer = v end })
local TpToPlayerDropdown = TeleSec1:CreateDropdown({
    Name = "TP Target",
    Options = GetAllPlayers(),
    CurrentOption = {},
    MultipleOptions = false,
    Flag = "TpPlayerDropdown",
    Callback = function(opts) TargetForTpToPlayer = opts[1] end
})
TeleSec2:CreateKeybind({
    Name = "TP to Sky Key", CurrentKeybind = "", Flag = "TpToSkyKeybind",
    Callback = function()
        if not EnabledTpToSky then return end
        if currentChar and currentHRP then
            local oldPos = currentHRP.Position
            currentHRP.CFrame = CFrame.new(oldPos + Vector3.new(30, 800, 30))
            currentHRP.Velocity = Vector3.new(0, 30, 0)
        end
    end
})
TeleSec2:CreateKeybind({
    Name = "TP to Player Key", CurrentKeybind = "", Flag = "TpToPlayerKeybind",
    Callback = function()
        if not EnabledTpToPlayer or not TargetForTpToPlayer then return end
        local plr = Players:FindFirstChild(TargetForTpToPlayer)
        if not plr or not plr.Character then return end
        local targetHRP = plr.Character:FindFirstChild("HumanoidRootPart")
        local localHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetHRP and localHRP then
            localHRP.CFrame = CFrame.new(targetHRP.Position + targetHRP.CFrame.LookVector * -5 + Vector3.new(0, 3, 0))
        end
    end
})

local function RefreshAllDropdowns()
    if TpToPlayerDropdown then TpToPlayerDropdown:Refresh(GetAllPlayers(), true) end
    if TargetListAutoFire then TargetListAutoFire:Refresh(GetAllPlayers(), true) end
end

Players.PlayerAdded:Connect(function() task.wait(0.3); RefreshAllDropdowns() end)
Players.PlayerRemoving:Connect(function() task.wait(0.3); RefreshAllDropdowns() end)
task.defer(RefreshAllDropdowns)

Noxus:Notify({
    Title = "Almaz Ware | Version " .. version,
    Content = "v7: дропдаун исправлен (Cam.ViewportSize). U - скрыть меню.",
    Duration = 5
})
print("[Noxus] v7 loaded — dropdown fixed")
