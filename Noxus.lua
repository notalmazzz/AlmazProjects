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
                if q == "" then
                    el.Row.Visible = true
                else
                    el.Row.Visible = (el.Name or ""):lower():find(q, 1, true) ~= nil
                end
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

    if cfg.KeySystem == true and cfg.KeySettings then
        local ks = cfg.KeySettings
        local valid = ks.Key
        local keyPath = win.ConfigFolder .. "/" .. (ks.FileName or "Key") .. ".txt"
        local saved = ""
        if isfile and readfile then
            local ok, d = pcall(readfile, keyPath)
            if ok then saved = d end
        end
        local function IsValid(k)
            if type(valid) == "table" then
                for _, v in ipairs(valid) do if v == k then return true end end
                return false
            elseif type(valid) == "string" then
                return k == valid
            end
            return true
        end

        if saved ~= "" and IsValid(saved) then
        else
            main.Visible = false
            local gate = New("Frame", {
                Size = UDim2.new(0, 340, 0, 190),
                Position = UDim2.new(0.5, -170, 0.5, -95),
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Active = true,
            }, gui)
            Corner(gate, 10)
            Stroke(gate, Theme.Accent, 1, 0.3)

            New("TextLabel", {
                Size = UDim2.new(1, 0, 0, 30),
                Position = UDim2.new(0, 0, 0, 12),
                BackgroundTransparency = 1,
                Text = ks.Title or "Key System",
                TextColor3 = Theme.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 15,
                Parent = gate,
            })
            New("TextLabel", {
                Size = UDim2.new(1, -24, 0, 36),
                Position = UDim2.new(0, 12, 0, 44),
                BackgroundTransparency = 1,
                Text = ks.Note or "",
                TextColor3 = Theme.Dim,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextWrapped = true,
                Parent = gate,
            })
            local input = New("TextBox", {
                Size = UDim2.new(1, -24, 0, 30),
                Position = UDim2.new(0, 12, 0, 86),
                BackgroundColor3 = Theme.Element,
                PlaceholderText = "Enter key...",
                PlaceholderColor3 = Theme.Dim,
                Text = "",
                TextColor3 = Theme.Text,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                ClearTextOnFocus = false,
                Parent = gate,
            })
            Corner(input, 6)
            local checkBtn = New("TextButton", {
                Size = UDim2.new(1, -24, 0, 30),
                Position = UDim2.new(0, 12, 0, 128),
                BackgroundColor3 = Theme.Accent,
                Text = "Check",
                TextColor3 = Color3.new(1, 1, 1),
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                Parent = gate,
            })
            Corner(checkBtn, 6)
            checkBtn.MouseButton1Click:Connect(function()
                if IsValid(input.Text) then
                    if writefile and ks.SaveKey ~= false then
                        if makefolder and isfolder and not isfolder(win.ConfigFolder) then pcall(makefolder, win.ConfigFolder) end
                        pcall(writefile, keyPath, input.Text)
                    end
                    gate:Destroy()
                    main.Visible = true
                else
                    Noxus:Notify({ Title = "Invalid key", Content = "Try again", Duration = 3 })
                end
            end)
        end
    end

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

function Noxus:SelectColumn(col)
    local c = (col == 2 or col == "right") and 2 or 1
    self.ActiveColumn = c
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
    for _, v in ipairs(cfg.Options or {}) do
        table.insert(options, v)
    end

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
        win.OpenDropdown = cfg

        local ov = win.Overlay
        local width = math.max(row.AbsoluteSize.X, 170)
        local maxVisible = math.min(#options, 8)
        local height = math.max(maxVisible * 24 + 8, 32)

        for _, c in ipairs(ov:GetChildren()) do
            if not c:IsA("UICorner") and not c:IsA("UIStroke") then c:Destroy() end
        end

        local abs = row.AbsolutePosition
        local vp = UIS:GetViewportSize()
        local x = abs.X
        local y = abs.Y + row.AbsoluteSize.Y + 2
        if y + height > vp.Y - 10 then
            y = abs.Y - height - 2
        end

        ov.Position = UDim2.fromOffset(x, y)
        ov.Size = UDim2.fromOffset(width, height)
        ov.Visible = true
        if win.Blocker then win.Blocker.Visible = true end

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
            local empty = New("TextLabel", {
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

    local dropdownObj = {
        Frame = row,
        Refresh = function(selfOrOpts, maybeOpts, maybeKeep)
            local newOptions, keepCurrent
            if type(selfOrOpts) == "table" and selfOrOpts ~= options then
                newOptions = selfOrOpts
                keepCurrent = maybeOpts
            else
                newOptions = maybeOpts or selfOrOpts
                keepCurrent = maybeKeep
            end

            if type(newOptions) == "table" then
                options = {}
                for _, v in ipairs(newOptions) do
                    table.insert(options, v)
                end
            end

            if not keepCurrent then
                selected = {}
                InitSelected(cfg.CurrentOption)
            else
                local newSel = {}
                for k, v in pairs(selected) do
                    if table.find(options, k) and v then newSel[k] = true end
                end
                selected = newSel
                if (not multiple) and (not next(selected)) and options[1] then
                    selected[options[1]] = true
                end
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
    return dropdownObj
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

    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.1), { BackgroundColor3 = Theme.ElementHi }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.1), { BackgroundColor3 = Theme.Panel }):Play()
    end)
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

function Noxus:SaveConfiguration()
    local win = self.CurrentWindow or Noxus.CurrentWindow
    if not win then return end
    if not writefile then warn("[Noxus] writefile is not available") return end
    if makefolder and isfolder and not isfolder(win.ConfigFolder) then
        pcall(makefolder, win.ConfigFolder)
    end
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(win.Flags)
    end)
    if not ok then warn("[Noxus] Failed to serialize config") return end
    local path = win.ConfigFolder .. "/" .. win.ConfigFile .. ".json"
    pcall(writefile, path, encoded)
end

function Noxus:LoadConfiguration()
    local win = self.CurrentWindow or Noxus.CurrentWindow
    if not win then return end
    if not readfile or not isfile then return end
    local path = win.ConfigFolder .. "/" .. win.ConfigFile .. ".json"
    if not isfile(path) then return end
    local okRead, raw = pcall(readfile, path)
    if not okRead or not raw or raw == "" then return end
    local okDec, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not okDec or type(data) ~= "table" then return end
    for flag, val in pairs(data) do
        win.Flags[flag] = val
        local setter = win.FlagSetters[flag]
        if setter then
            pcall(setter, val)
        end
    end
end

function Noxus:GetFlag(flag)
    local win = self.CurrentWindow or Noxus.CurrentWindow
    if not win then return nil end
    return win.Flags[flag]
end

function Noxus:SetFlag(flag, value)
    local win = self.CurrentWindow or Noxus.CurrentWindow
    if not win then return end
    win.Flags[flag] = value
    local setter = win.FlagSetters[flag]
    if setter then pcall(setter, value) end
end

return Noxus
