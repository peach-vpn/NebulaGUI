--========================================================--
--   AD v6.3 — Delta + Xeno | Always Day + Audit Fixes    --
--========================================================--
if _G.__AD_CLEANUP then pcall(_G.__AD_CLEANUP) _G.__AD_CLEANUP = nil end

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")
local Lighting     = game:GetService("Lighting")

local LP = Players.LocalPlayer
if not LP then return end
local PlayerGui = LP:WaitForChild("PlayerGui")
local Camera    = workspace.CurrentCamera

--// ---------------- INJECTOR & PLATFORM DETECTION ----------------
local IS_DELTA = (type(gethui) == "function") and (type(request) == "function" or type(http_request) == "function") and not (type(syn) == "table")
local IS_XENO  = (type(writefile) == "function" and type(readfile) == "function") and not IS_DELTA
local INJECTOR_NAME = IS_DELTA and "Delta" or (IS_XENO and "Xeno") or "Universal"
local IS_PC = UIS.KeyboardEnabled
local IS_MOBILE = UIS.TouchEnabled and not IS_PC
print("[AD v6.3] Detected: " .. INJECTOR_NAME .. " | Platform: " .. (IS_PC and "PC" or (IS_MOBILE and "Mobile" or "Unknown")))

--// ---------------- FRIEND SYSTEM CORE ----------------
local Friends = {}
local FRIENDS_FILE = "AD_Friends.txt"
local BACKUP_FILE  = "AD_Friends.bak.txt"

local function LoadFriends()
    local function parseFile(file)
        if type(readfile) == "function" then
            local ok, data = pcall(function() return readfile(file) end)
            if ok and data and #data > 0 then
                for line in string.gmatch(data, "[^\n]+") do
                    local uid, name, dname = string.match(line, "(%d+)|([^|]*)|([^|]*)")
                    if uid then
                        Friends[tonumber(uid)] = {Name = name, DisplayName = dname}
                    end
                end
            end
        end
    end
    parseFile(FRIENDS_FILE)
    if next(Friends) == nil then
        parseFile(BACKUP_FILE)
    end
end

local function SaveFriends()
    local list = {}
    for uid, data in pairs(Friends) do
        local safeName = data.Name:gsub("|", ""):gsub("\n", "")
        local safeDName = data.DisplayName:gsub("|", ""):gsub("\n", "")
        table.insert(list, string.format("%d|%s|%s", uid, safeName, safeDName))
    end
    local text = table.concat(list, "\n")
    if type(writefile) == "function" then
        pcall(function() writefile(FRIENDS_FILE, text) end)
        pcall(function() writefile(BACKUP_FILE, text) end)
    else
        pcall(function()
            local fs = game:GetService("FileSystem")
            if fs and fs.write then fs.write(FRIENDS_FILE, text) end
        end)
    end
end

LoadFriends()
local function IsFriend(plr)
    if not plr then return false end
    return Friends[plr.UserId] ~= nil
end

--// ---------------- CLEANUP ----------------
local conns = {}
local tasks = {}
local function bind(c) table.insert(conns, c) return c end
local function bindTask(t) table.insert(tasks, t) return t end
local function disconnectAll()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    for _, t in ipairs(tasks) do pcall(function() task.cancel(t) end) end
    tasks = {}
end
bind(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() Camera = workspace.CurrentCamera end))

--// ---------------- LOCALIZATION ----------------
local Locale = {
    EN = {
        title_main="Main", title_aim="AIM", title_esp="ESP", title_visuals="Visuals",
        title_fly="Fly", title_misc="Misc", title_friends="Friends", title_settings="Settings",
        btn_aim="AIM", btn_esp="ESP", btn_visuals="Visuals", btn_fly="Fly", btn_misc="Misc",
        btn_friends="Friends", btn_settings="Settings",
        sec_main="MAIN", sec_settings="SETTINGS", sec_friends="FRIENDS (ignored)",
        aim_info="Aimbot aims at Head. WallCheck filters visible.",
        aim_flick_info="2 camera flicks → release target",
        sec_aim_main="MAIN", aim_enable="Enable AIM", aim_hold="Hold-to-aim",
        aim_sticky="Sticky Target", aim_rotate_char="Rotate Character",
        aim_wallcheck="WallCheck", aim_flick="Flick-release",
        sec_aim_params="PARAMS", aim_range="Range (studs)",
        aim_fov="FOV (px)", aim_speed="Aim Speed", aim_body_smooth="Body Smooth",
        aim_prediction="Prediction",
        sec_esp_show="PLAYERS", esp_enable="Enable ESP", esp_box="Box", esp_highlight="Highlight",
        esp_name="Name", esp_health="HP bar", esp_distance="Distance", esp_tracer="Tracer",
        sec_esp_world="WORLD OBJECTS", esp_raid="Raid ESP", esp_res="Resources",
        sec_esp_params="PARAMS", esp_max_dist="Max ESP dist",
        sec_visuals="VISUALS", visual_fps="Show FPS", visual_ping="Show Ping", visual_watermark="Watermark",
        sec_fly="FLY", fly_enable="Enable Fly", fly_speed="Fly Speed",
        sec_speed="SPEED", misc_speed_boost="Speed Boost", misc_speed_value="Speed",
        sec_jump="JUMP", misc_jump_boost="Jump Boost", misc_jump_value="Jump",
        sec_noclip="NOCLIP", misc_noclip="NoClip", misc_noclip_info="Pass through walls.",
        sec_world="WORLD", misc_always_day="Always Day (No Night)",
        set_lang_label="Language", set_lang_en="English", set_lang_ru="Russian",
        set_theme_label="Theme", set_info="Applies instantly.",
        friends_server_list="SERVER PLAYERS", friends_saved_list="SAVED FRIENDS",
        btn_add="ADD", btn_added="ADDED", btn_remove="REMOVE", search_placeholder="Search name...",
    },
    RU = {
        title_main="Главное", title_aim="АИМ", title_esp="ESP", title_visuals="Визуалы",
        title_fly="Полёт", title_misc="Разное", title_friends="Друзья", title_settings="Настройки",
        btn_aim="АИМ", btn_esp="ESP", btn_visuals="Визуалы", btn_fly="Полёт", btn_misc="Разное",
        btn_friends="Друзья", btn_settings="Настройки",
        sec_main="ГЛАВНОЕ", sec_settings="НАСТРОЙКИ", sec_friends="ДРУЗЬЯ (игнорируются)",
        aim_info="Аимбот целится в голову. WallCheck фильтрует видимость.",
        aim_flick_info="2 рывка камерой → сброс цели",
        sec_aim_main="ОСНОВНОЕ", aim_enable="Включить АИМ", aim_hold="Hold-to-aim",
        aim_sticky="Sticky", aim_rotate_char="Поворот тела",
        aim_wallcheck="WallCheck", aim_flick="Flick-release",
        sec_aim_params="ПАРАМЕТРЫ", aim_range="Range (studs)",
        aim_fov="FOV (пикс)", aim_speed="Скорость прицела", aim_body_smooth="Body Smooth",
        aim_prediction="Prediction",
        sec_esp_show="ИГРОКИ", esp_enable="Включить ESP", esp_box="Бокс", esp_highlight="Highlight",
        esp_name="Имя", esp_health="HP", esp_distance="Дистанция", esp_tracer="Tracer",
        sec_esp_world="ОБЪЕКТЫ МИРА", esp_raid="Raid ESP", esp_res="Ресурсы",
        sec_esp_params="ПАРАМЕТРЫ", esp_max_dist="Max ESP dist",
        sec_visuals="ВИЗУАЛЫ", visual_fps="Показывать FPS", visual_ping="Показывать Ping", visual_watermark="Водяной знак",
        sec_fly="ПОЛЁТ", fly_enable="Включить полёт", fly_speed="Скорость полёта",
        sec_speed="СКОРОСТЬ", misc_speed_boost="Буст скорости", misc_speed_value="Скорость",
        sec_jump="ПРЫЖОК", misc_jump_boost="Буст прыжка", misc_jump_value="Прыжок",
        sec_noclip="NOCLIP", misc_noclip="NoClip", misc_noclip_info="Проход сквозь стены.",
        sec_world="МИР", misc_always_day="Всегда День (Без Ночи)",
        set_lang_label="Язык", set_lang_en="Английский", set_lang_ru="Русский",
        set_theme_label="Тема", set_info="Применяется сразу.",
        friends_server_list="ИГРОКИ НА СЕРВЕРЕ", friends_saved_list="СОХРАНЕННЫЕ ДРУЗЬЯ",
        btn_add="ДОБАВИТЬ", btn_added="ДОБАВЛЕН", btn_remove="УДАЛИТЬ", search_placeholder="Поиск...",
    },
}
local CurrentLang = "RU"
local function L(key) return (Locale[CurrentLang] or Locale.EN)[key] or key end

--// ---------------- THEMES ----------------
local Themes = {
    Purple  = { Accent=Color3.fromRGB(135,80,255),  Accent2=Color3.fromRGB(180,130,255), Bg=Color3.fromRGB(14,14,20),  Sec=Color3.fromRGB(23,23,31), Text=Color3.fromRGB(230,230,235) },
    Ocean   = { Accent=Color3.fromRGB(0,170,255),   Accent2=Color3.fromRGB(90,200,255),  Bg=Color3.fromRGB(10,16,24),  Sec=Color3.fromRGB(18,26,36), Text=Color3.fromRGB(225,240,250) },
    Crimson = { Accent=Color3.fromRGB(255,60,90),   Accent2=Color3.fromRGB(255,120,140), Bg=Color3.fromRGB(22,12,16),  Sec=Color3.fromRGB(32,18,22), Text=Color3.fromRGB(250,225,230) },
}
local CurrentTheme = "Purple"
local T = Themes[CurrentTheme]
local themedElements = {}
local function reg(el, field, kind)
    if not el or not field or not kind then return end
    table.insert(themedElements, { el = el, field = field, kind = kind })
end
local function applyTheme()
    T = Themes[CurrentTheme]
    local valid = {}
    for _, item in ipairs(themedElements) do
        if item.el and item.el.Parent then
            table.insert(valid, item)
            if item.kind == "Accent" then item.el[item.field] = T.Accent
            elseif item.kind == "Accent2" then item.el[item.field] = T.Accent2
            elseif item.kind == "Bg" then item.el[item.field] = T.Bg
            elseif item.kind == "Sec" then item.el[item.field] = T.Sec
            elseif item.kind == "Text" then item.el[item.field] = T.Text end
        end
    end
    themedElements = valid
end

--// ---------------- SETTINGS ----------------
local S = {
    Aim=false, AimRange=150, AimFOV=100, AimSmooth=0.5, CharSmooth=0.3,
    RotateCharacter=true, WallCheck=true, StickyTarget=true, Prediction=0.15,
    HoldToAim=false, FlickRelease=true,
    ShowFPS=false, ShowPing=false, ShowWatermark=false,
    FlyEnabled=false, FlySpeed=70,
    NoClip=false, SpeedBoost=false, SpeedValue=80,
    JumpBoost=false, JumpValue=100,
    ESP=false, Box=true, Highlight=true, Name=true, Health=true,
    Distance=true, Tracer=true, MaxDistance=2000,
    RaidESP=false, ResourceESP=false,
    AlwaysDay=false,
}

--// ---------------- LIGHTING STATE ----------------
local DefaultClockTime = Lighting.ClockTime
local DefaultFogEnd = Lighting.FogEnd
local DefaultBrightness = Lighting.Brightness

--// ---------------- AIM KEYBIND STATE ----------------
local AimKey = nil
local WaitingForAimKey = false
local AimKeyLabelRef = nil
local AimToggleRef = nil
local noclipTask = nil

--// ---------------- GUI PARENT ----------------
local function guiParent()
    if gethui then local ok,h = pcall(gethui) if ok and h then return h end end
    if CoreGui then return CoreGui end
    return PlayerGui
end
local PARENT = guiParent()
local old = PARENT:FindFirstChild("AD_GUI_v63")
if old then old:Destroy() end

--// ---------------- BUILDERS ----------------
local function Create(class, props)
    local o = Instance.new(class)
    local p = props.Parent
    for k, v in pairs(props) do if k ~= "Parent" then o[k] = v end end
    o.Parent = p
    return o
end
local function Corner(p, r) return Create("UICorner", { CornerRadius = r or UDim.new(0, 8), Parent = p }) end
local function Stroke(p, c, th, tr) return Create("UIStroke", { Color = c or T.Accent, Thickness = th or 1, Transparency = tr or 0, Parent = p }) end
local function Play(o, i, pr) TweenService:Create(o, i, pr):Play() end

--// ---------------- GUI ----------------
local GUI = Create("ScreenGui", {
    Name="AD_GUI_v63", ResetOnSpawn=false, IgnoreGuiInset=true,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=PARENT
})
bind(GUI.Destroying:Connect(disconnectAll))

local AD = Create("TextButton", {
    Size=UDim2.fromOffset(52,52), Position=UDim2.new(0,15,0.5,-26),
    BackgroundColor3=T.Bg, Text="AD", TextColor3=T.Accent, TextSize=17,
    Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=GUI
})
Corner(AD, UDim.new(1,0))
local ADStroke = Stroke(AD, T.Accent, 2)

local Main = Create("Frame", {
    Size=UDim2.fromOffset(340,460), Position=UDim2.new(0.5,-170,0.5,-230),
    BackgroundColor3=T.Bg, Visible=false, ClipsDescendants=true, Parent=GUI
})
Corner(Main, UDim.new(0,12))
local MainStroke = Stroke(Main, T.Accent, 1.5, 0.3)
local MainScale = Create("UIScale", { Scale = 1, Parent = Main })

local Header = Create("Frame", { Size=UDim2.new(1,0,0,40), BackgroundColor3=T.Sec, Parent=Main })
Corner(Header, UDim.new(0,12))

local Title = Create("TextLabel", {
    Size=UDim2.new(1,-80,1,0), Position=UDim2.fromOffset(12,0),
    BackgroundTransparency=1, Text="AD v6.3 | " .. INJECTOR_NAME,
    TextColor3=T.Accent, TextSize=16,
    Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=Header
})

local Back = Create("TextButton", {
    Size=UDim2.fromOffset(30,26), Position=UDim2.new(1,-68,0,7),
    BackgroundColor3=T.Bg, Text="‹", TextColor3=T.Text, TextSize=20,
    Font=Enum.Font.GothamBold, Visible=false, AutoButtonColor=false, Parent=Header
})
Corner(Back, UDim.new(0,6))

local Close = Create("TextButton", {
    Size=UDim2.fromOffset(30,26), Position=UDim2.new(1,-36,0,7),
    BackgroundColor3=T.Bg, Text="×", TextColor3=T.Text, TextSize=18,
    Font=Enum.Font.Gotham, AutoButtonColor=false, Parent=Header
})
Corner(Close, UDim.new(0,6))

local Content = Create("ScrollingFrame", {
    Size=UDim2.new(1,-10,1,-50), Position=UDim2.fromOffset(5,45),
    BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=2,
    ScrollBarImageColor3=T.Accent, ScrollingDirection=Enum.ScrollingDirection.Y,
    AutomaticCanvasSize=Enum.AutomaticSize.Y, CanvasSize=UDim2.new(),
    ElasticBehavior=Enum.ElasticBehavior.Always, Parent=Main
})
Create("UIPadding", { PaddingLeft=UDim.new(0,3), PaddingRight=UDim.new(0,3), PaddingBottom=UDim.new(0,10), Parent=Content })
Create("UIListLayout", { Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder, Parent=Content })

--// ---------------- COMPONENTS ----------------
local function Clear()
    for _, v in ipairs(Content:GetChildren()) do
        if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then v:Destroy() end
    end
end
local function Section(txt)
    local s = Create("TextLabel", { Size=UDim2.new(1,0,0,22), BackgroundTransparency=1, Text=txt, TextColor3=T.Accent2, TextSize=12, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=Content })
    reg(s, "TextColor3", "Accent2")
    return s
end
local function InfoBlock(txt)
    local i = Create("TextLabel", { Size=UDim2.new(1,0,0,30), BackgroundColor3=T.Sec, Text=txt, TextWrapped=true, TextColor3=T.Accent2, TextSize=10, Font=Enum.Font.Gotham, Parent=Content })
    reg(i, "BackgroundColor3", "Sec")
    reg(i, "TextColor3", "Accent2")
    return i
end
local function Button(txt, cb)
    local b = Create("TextButton", { Size=UDim2.new(1,0,0,32), BackgroundColor3=T.Sec, Text="", AutoButtonColor=false, Parent=Content })
    Corner(b, UDim.new(0,6))
    local label = Create("TextLabel", { Size=UDim2.new(1,-30,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=13, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=b })
    local arrow = Create("TextLabel", { Size=UDim2.fromOffset(20,32), Position=UDim2.new(1,-25,0,0), BackgroundTransparency=1, Text="›", TextColor3=T.Accent, TextSize=16, Font=Enum.Font.GothamBold, Parent=b })
    reg(b, "BackgroundColor3", "Sec")
    reg(label, "TextColor3", "Text")
    reg(arrow, "TextColor3", "Accent")
    b.MouseEnter:Connect(function() Play(b, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(T.Sec.R*255+20, T.Sec.G*255+20, T.Sec.B*255+20) }) end)
    b.MouseLeave:Connect(function() Play(b, TweenInfo.new(0.15), { BackgroundColor3 = T.Sec }) end)
    b.MouseButton1Click:Connect(function()
        Play(label, TweenInfo.new(0.08), { Position = UDim2.fromOffset(14, 0) })
        bindTask(task.delay(0.08, function() if label and label.Parent then Play(label, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(10, 0) }) end end))
        Play(b, TweenInfo.new(0.08), { BackgroundColor3 = T.Accent })
        bindTask(task.delay(0.08, function() if b and b.Parent then Play(b, TweenInfo.new(0.15), { BackgroundColor3 = T.Sec }) end end))
        cb()
    end)
    return b
end
local function Toggle(txt, initial, cb)
    local state = { v = initial }
    local b = Create("TextButton", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Sec, Text="", AutoButtonColor=false, Parent=Content })
    Corner(b, UDim.new(0,6))
    local lbl = Create("TextLabel", { Size=UDim2.new(1,-50,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=b })
    local sw = Create("Frame", { Size=UDim2.fromOffset(32,16), Position=UDim2.new(1,-40,0.5,-8), BackgroundColor3=Color3.fromRGB(50,50,60), Parent=b })
    Corner(sw, UDim.new(1,0))
    local dot = Create("Frame", { Size=UDim2.fromOffset(12,12), Position=UDim2.fromOffset(2,2), BackgroundColor3=Color3.fromRGB(200,200,210), Parent=sw })
    Corner(dot, UDim.new(1,0))
    reg(b, "BackgroundColor3", "Sec")
    reg(lbl, "TextColor3", "Text")
    local function apply(instant)
        local col = state.v and T.Accent or Color3.fromRGB(50,50,60)
        local pos = state.v and UDim2.fromOffset(18,2) or UDim2.fromOffset(2,2)
        if instant then sw.BackgroundColor3=col dot.Position=pos
        else Play(sw, TweenInfo.new(0.18), {BackgroundColor3=col}) Play(dot, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position=pos}) end
    end
    apply(true)
    local function setValue(v)
        state.v = v
        apply(false)
    end
    b.MouseButton1Click:Connect(function()
        state.v = not state.v
        apply(false)
        Play(b, TweenInfo.new(0.08), { BackgroundColor3 = T.Accent })
        bindTask(task.delay(0.08, function() if b and b.Parent then Play(b, TweenInfo.new(0.15), { BackgroundColor3 = T.Sec }) end end))
        if cb then local ok, err = pcall(cb, state.v) if not ok then warn(err) end end
    end)
    return b, state, setValue
end
local function Number(txt, initial, min, max, cb)
    local f = Create("Frame", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Sec, Parent=Content })
    Corner(f, UDim.new(0,6))
    local lbl = Create("TextLabel", { Size=UDim2.new(1,-70,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=f })
    local box = Create("TextBox", { Size=UDim2.fromOffset(55,20), Position=UDim2.new(1,-62,0.5,-10), BackgroundColor3=T.Bg, Text=tostring(initial), TextColor3=T.Accent, TextSize=11, Font=Enum.Font.GothamBold, ClearTextOnFocus=false, Parent=f })
    Corner(box, UDim.new(0,4))
    reg(f, "BackgroundColor3", "Sec")
    reg(lbl, "TextColor3", "Text")
    reg(box, "BackgroundColor3", "Bg")
    reg(box, "TextColor3", "Accent")
    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if not n then box.Text = tostring(initial) return end
        n = math.clamp(n, min, max)
        box.Text = tostring(n)
        if cb then local ok, err = pcall(cb, n) if not ok then warn(err) end end
    end)
    return f
end
local function Slider(txt, initial, min, max, cb)
    local frame = Create("Frame", { Size=UDim2.new(1,0,0,44), BackgroundColor3=T.Sec, Parent=Content })
    Corner(frame, UDim.new(0,6))
    local lbl = Create("TextLabel", { Size=UDim2.new(0.6,-10,0,20), Position=UDim2.fromOffset(10,2), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=frame })
    local valueLabel = Create("TextLabel", { Size=UDim2.new(0.4,-10,0,20), Position=UDim2.new(0.6,0,0,2), BackgroundTransparency=1, Text=string.format("%s/%s", tostring(initial), tostring(max)), TextColor3=T.Accent, TextSize=12, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Right, Parent=frame })
    local track = Create("Frame", { Size=UDim2.new(1,-20,0,8), Position=UDim2.new(0,10,0,28), BackgroundColor3=Color3.fromRGB(40,44,54), BorderSizePixel=0, Parent=frame })
    Corner(track, UDim.new(1,0))
    local fill = Create("Frame", { Size=UDim2.new(0,0,1,0), BackgroundColor3=T.Accent, BorderSizePixel=0, Parent=track })
    Corner(fill, UDim.new(1,0))
    local knob = Create("Frame", { Size=UDim2.fromOffset(16,16), AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0,0,0.5,0), BackgroundColor3=Color3.fromRGB(240,244,255), BorderSizePixel=0, ZIndex=2, Parent=track })
    Corner(knob, UDim.new(1,0))
    Create("UIStroke", { Color=T.Accent, Thickness=2, Parent=knob })
    local hitbox = Create("TextButton", { Size=UDim2.new(1,0,0,32), Position=UDim2.new(0,0,0,-12), BackgroundTransparency=1, Text="", AutoButtonColor=false, Parent=track })
    reg(frame, "BackgroundColor3", "Sec")
    reg(lbl, "TextColor3", "Text")
    reg(valueLabel, "TextColor3", "Accent")
    reg(fill, "BackgroundColor3", "Accent")

    local value = math.clamp(initial, min, max)
    local dragging = false
    local function fmt(v)
        if v % 1 == 0 then return string.format("%d", v) else return string.format("%.2f", v) end
    end
    local function updateVisual(animate)
        local ratio = (value - min) / math.max(max - min, 1)
        if animate then
            Play(fill, TweenInfo.new(0.12), { Size = UDim2.new(ratio,0,1,0) })
            Play(knob, TweenInfo.new(0.12), { Position = UDim2.new(ratio,0,0.5,0) })
        else
            fill.Size = UDim2.new(ratio,0,1,0)
            knob.Position = UDim2.new(ratio,0,0.5,0)
        end
        valueLabel.Text = fmt(value) .. "/" .. fmt(max)
    end
    local function setFromX(x)
        local trackAbs = track.AbsolutePosition
        local trackSize = track.AbsoluteSize.X
        if trackSize <= 0 then return end
        local rel = math.clamp((x - trackAbs.X) / trackSize, 0, 1)
        value = min + rel * (max - min)
        updateVisual(false)
        if cb then local ok, err = pcall(cb, value) if not ok then warn(err) end end
    end
    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            Play(knob, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(22,22) })
            setFromX(input.Position.X)
        end
    end)
    
    local inputConn
    inputConn = UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if not track.Parent then inputConn:Disconnect() return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            setFromX(input.Position.X)
        end
    end)
    bind(inputConn)
    
    bind(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                dragging = false
                Play(knob, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(16,16) })
            end
        end
    end))
    updateVisual(true)
    return frame
end
local function LanguageSelector()
    local row = Create("Frame", { Size=UDim2.new(1,0,0,32), BackgroundColor3=T.Sec, Parent=Content })
    Corner(row, UDim.new(0,6))
    local left = Create("TextButton", { Size=UDim2.new(0.5,-3,1,-4), Position=UDim2.fromOffset(2,2), BackgroundColor3=(CurrentLang=="EN") and T.Accent or Color3.fromRGB(35,38,46), Text=L("set_lang_en"), TextColor3=Color3.fromRGB(240,240,250), TextSize=12, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row })
    Corner(left, UDim.new(0,5))
    local right = Create("TextButton", { Size=UDim2.new(0.5,-3,1,-4), Position=UDim2.new(0.5,1,0,2), BackgroundColor3=(CurrentLang=="RU") and T.Accent or Color3.fromRGB(35,38,46), Text=L("set_lang_ru"), TextColor3=Color3.fromRGB(240,240,250), TextSize=12, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row })
    Corner(right, UDim.new(0,5))
    reg(row, "BackgroundColor3", "Sec")
    left.MouseButton1Click:Connect(function() if CurrentLang ~= "EN" then CurrentLang = "EN" SettingsPage() end end)
    right.MouseButton1Click:Connect(function() if CurrentLang ~= "RU" then CurrentLang = "RU" SettingsPage() end end)
end
local function ThemeSelector()
    local row = Create("Frame", { Size=UDim2.new(1,0,0,44), BackgroundColor3=T.Sec, Parent=Content })
    Corner(row, UDim.new(0,6))
    local tlbl = Create("TextLabel", { Size=UDim2.new(1,-10,0,16), Position=UDim2.fromOffset(10,4), BackgroundTransparency=1, Text=L("set_theme_label"), TextColor3=T.Text, TextSize=11, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=row })
    reg(row, "BackgroundColor3", "Sec")
    reg(tlbl, "TextColor3", "Text")
    local colorRow = Create("Frame", { Size=UDim2.new(1,-20,0,22), Position=UDim2.fromOffset(10,20), BackgroundTransparency=1, Parent=row })
    Create("UIListLayout", { FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder, Parent=colorRow })
    for i, name in ipairs({"Purple", "Ocean", "Crimson"}) do
        local c = Themes[name]
        local swatch = Create("TextButton", { Size = UDim2.fromOffset(24,22), BackgroundColor3 = c.Accent, Text = "", AutoButtonColor = false, LayoutOrder = i, Parent = colorRow })
        Corner(swatch, UDim.new(0,6))
        if CurrentTheme == name then Stroke(swatch, Color3.fromRGB(255,255,255), 2) end
        swatch.MouseButton1Click:Connect(function()
            if CurrentTheme ~= name then
                CurrentTheme = name
                applyTheme()
                SettingsPage()
            end
        end)
    end
end

--// ---------------- FOV / TRACER ----------------
local FOV = Create("Frame", { AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(180,180), BackgroundTransparency=1, Visible=false, ZIndex=100, Active=false, Parent=GUI })
Corner(FOV, UDim.new(1,0))
local FOVStroke = Stroke(FOV, T.Accent, 1.5, 0.15)
local FOVDot = Create("Frame", { AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(3,3), BackgroundColor3=T.Accent, Parent=FOV })
Corner(FOVDot, UDim.new(1,0))
reg(FOVStroke, "Color", "Accent")
reg(FOVDot, "BackgroundColor3", "Accent")
local function UpdateFOV() FOV.Size = UDim2.fromOffset(S.AimFOV*2, S.AimFOV*2) end

local TracerFrame = Create("Frame", { AnchorPoint=Vector2.new(0.5,1), Position=UDim2.new(0.5,0,1,-60), Size=UDim2.fromOffset(2,0), BackgroundColor3=T.Accent, BorderSizePixel=0, Visible=false, ZIndex=90, Parent=GUI })
reg(TracerFrame, "BackgroundColor3", "Accent")

reg(AD, "BackgroundColor3", "Bg")
reg(AD, "TextColor3", "Accent")
reg(ADStroke, "Color", "Accent")
reg(Main, "BackgroundColor3", "Bg")
reg(MainStroke, "Color", "Accent")
reg(Header, "BackgroundColor3", "Sec")
reg(Title, "TextColor3", "Accent")
reg(Back, "BackgroundColor3", "Bg")
reg(Back, "TextColor3", "Text")
reg(Close, "BackgroundColor3", "Bg")
reg(Close, "TextColor3", "Text")

--// ---------------- CHARACTER CACHE ----------------
local CharCache = {}
local function setCharacter(player, char)
    CharCache[player] = char
    if not char then return end
    bind(char.AncestryChanged:Connect(function(_, parent) if not parent then CharCache[player] = nil end end))
end
local function watchPlayer(plr)
    if plr == LP then return end
    setCharacter(plr, plr.Character)
    bind(plr.CharacterAdded:Connect(function(c) task.wait(0.2) setCharacter(plr, c) end))
    bind(plr.CharacterRemoving:Connect(function() CharCache[plr] = nil end))
end
for _, plr in ipairs(Players:GetPlayers()) do watchPlayer(plr) end
bind(Players.PlayerAdded:Connect(watchPlayer))
bind(Players.PlayerRemoving:Connect(function(plr) CharCache[plr] = nil end))
local function getCharacter(player)
    local c = CharCache[player]
    if c and c.Parent and c:IsDescendantOf(workspace) then return c end
    return nil
end
local function getRoot(char)
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
end
local function getHumanoid(char) return char and char:FindFirstChildOfClass("Humanoid") end
local function getHead(char) return char and char:FindFirstChild("Head") end

local function isTargetable(plr)
    if not plr or plr == LP then return false end
    if not plr.Parent then return false end
    local char = getCharacter(plr)
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    return true
end
local function isEnemy(plr)
    if not plr or plr == LP then return false end
    if IsFriend(plr) then return false end
    if LP.Team and plr.Team and LP.Team == plr.Team then return false end
    return true
end
local function isVisible(char, part)
    if not S.WallCheck then return true end
    if not char or not Camera or not part then return false end
    local filter = { Camera }
    if LP.Character then table.insert(filter, LP.Character) end
    local points = {part.Position}
    if part.Name == "Head" then
        table.insert(points, (part.CFrame * CFrame.new(0, 0.5, 0)).Position)
        table.insert(points, (part.CFrame * CFrame.new(0, -0.5, 0)).Position)
    end
    for _, pos in ipairs(points) do
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = filter
        local hit = workspace:Raycast(Camera.CFrame.Position, pos - Camera.CFrame.Position, params)
        if not hit or hit.Instance:IsDescendantOf(char) then return true end
    end
    return false
end

--// ---------------- AIM ----------------
local LockedTarget, HoldActive, LastTargetSwitch = nil, false, 0
local lastTargetCheck = 0
local TARGET_SWITCH_CD = 0.15
local UNLOCK_COOLDOWN = 1.0
local FLICK_ANGLE_THRESHOLD = math.rad(25)
local FLICK_WINDOW = 1.0
local FLICKS_TO_UNLOCK = 2
local lastCamDir, flickCount, lastFlickTime, unlockUntil = nil, 0, 0, 0

local function getAimPart(char) return char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")) end
local function predictPosition(part)
    if not part then return nil end
    local vel = part.AssemblyLinearVelocity or part.Velocity or Vector3.zero
    local dist = (part.Position - Camera.CFrame.Position).Magnitude
    local t = dist / 500
    return part.Position + vel * (S.Prediction * t)
end
local function pixelScore(part, fovLimit)
    if not Camera then return math.huge end
    local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
    if not onScreen or pos.Z <= 0 then return math.huge end
    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
    if d > fovLimit then return math.huge end
    local distBonus = (part.Position - Camera.CFrame.Position).Magnitude * 0.05
    return d + distBonus
end
local function findTarget()
    if not Camera then return nil end
    local best, bestScore = nil, math.huge
    local camPos = Camera.CFrame.Position
    for _, plr in ipairs(Players:GetPlayers()) do
        if isEnemy(plr) and isTargetable(plr) then
            local char = getCharacter(plr)
            local head = char and char:FindFirstChild("Head")
            if head and (head.Position - camPos).Magnitude <= S.AimRange then
                if isVisible(char, head) then
                    local sc = pixelScore(head, S.AimFOV)
                    if sc < bestScore then bestScore = sc best = plr end
                end
            end
        end
    end
    return best
end
local function validateTarget(plr)
    if not plr or not isTargetable(plr) or not isEnemy(plr) then return false end
    local char = getCharacter(plr)
    local head = char and char:FindFirstChild("Head")
    if not head then return false end
    if (head.Position - Camera.CFrame.Position).Magnitude > S.AimRange then return false end
    if not isVisible(char, head) then return false end
    return true
end
local function updateFlick()
    if not S.FlickRelease or not Camera then return end
    local dir = Camera.CFrame.LookVector
    if lastCamDir then
        local delta = math.acos(math.clamp(lastCamDir:Dot(dir), -1, 1))
        if delta > FLICK_ANGLE_THRESHOLD then
            local now = tick()
            if now - lastFlickTime > FLICK_WINDOW then flickCount = 0 end
            flickCount = flickCount + 1
            lastFlickTime = now
            if flickCount >= FLICKS_TO_UNLOCK then
                LockedTarget = nil
                unlockUntil = now + UNLOCK_COOLDOWN
                flickCount = 0
            end
        end
    end
    lastCamDir = dir
    if tick() - lastFlickTime > FLICK_WINDOW then flickCount = 0 end
end
local function aimApply(dt)
    local aimActive = S.Aim and (not S.HoldToAim or HoldActive)
    if not (aimActive and Camera) then LockedTarget = nil lastCamDir = nil return end
    if LockedTarget and not validateTarget(LockedTarget) then LockedTarget = nil end
    updateFlick()
    if tick() < unlockUntil then return end
    local now = tick()

    if now - lastTargetCheck > 0.1 then
        lastTargetCheck = now
        if not LockedTarget then
            local nt = findTarget()
            if nt then LockedTarget = nt LastTargetSwitch = now end
        elseif not S.StickyTarget and (now - LastTargetSwitch) > TARGET_SWITCH_CD then
            local nt = findTarget()
            if nt and nt ~= LockedTarget then LockedTarget = nt LastTargetSwitch = now end
        end
    end

    if LockedTarget then
        local char = getCharacter(LockedTarget)
        local head = char and char:FindFirstChild("Head")
        if not isTargetable(LockedTarget) or not head then LockedTarget = nil return end
        local aimPos = predictPosition(head)
        local desiredCam = CFrame.lookAt(Camera.CFrame.Position, aimPos)
        if S.AimSmooth >= 0.99 then Camera.CFrame = desiredCam
        else
            local smooth = math.clamp(S.AimSmooth * (dt * 60), 0.01, 1)
            smooth = smooth * (2 - smooth)
            Camera.CFrame = Camera.CFrame:Lerp(desiredCam, smooth)
        end
        if S.RotateCharacter then
            local myChar = LP.Character
            local hrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if hrp then
                local myPos = hrp.Position
                local look = Vector3.new(aimPos.X, myPos.Y, aimPos.Z)
                local desiredBody = CFrame.lookAt(myPos, look)
                local bodySmooth = math.clamp(S.CharSmooth * (dt * 60), 0.01, 1)
                local cur = hrp.CFrame
                local newRot = cur.Rotation:Lerp(desiredBody.Rotation, bodySmooth)
                hrp.CFrame = CFrame.new(cur.Position) * newRot
            end
        end
    end
end

--// ---------------- ESP (PLAYERS) ----------------
local espFolder = Create("Folder", { Name="AD_ESP_v63", Parent=workspace })
local ESPData = {}
local BOX_COLOR = Color3.fromRGB(255,90,90)
local NAME_COLOR = Color3.fromRGB(255,240,240)
local HL_COLOR = Color3.fromRGB(255,60,60)
local HIGHLIGHT_OK = pcall(function()
    local h = Instance.new("Highlight")
    h.DepthMode = Enum.HighlightDepthMode.Occluded
    h.FillTransparency = 0.5
    h:Destroy()
    return true
end)

local function removeESP(plr)
    local d = ESPData[plr]
    if not d then return end
    for _, obj in pairs(d) do if typeof(obj)=="Instance" then pcall(function() obj:Destroy() end) end end
    ESPData[plr] = nil
end
local function createESP(plr)
    if plr == LP or ESPData[plr] then return end
    local data = {}
    data.Box = Create("BoxHandleAdornment", { Name="ESP_Box", Size=Vector3.new(2,3,1), AlwaysOnTop=true, ZIndex=6, Transparency=0.55, Color3=BOX_COLOR, Visible=false, Parent=espFolder })
    if HIGHLIGHT_OK then
        data.Highlight = Create("Highlight", { Name="ESP_HL", FillColor=HL_COLOR, FillTransparency=0.7, OutlineColor=Color3.fromRGB(255,255,255), OutlineTransparency=0.4, DepthMode=Enum.HighlightDepthMode.Occluded, Enabled=false, Parent=espFolder })
    end
    local bb = Create("BillboardGui", { Name="ESP_Info", Size=UDim2.fromOffset(140,34), StudsOffsetWorldSpace=Vector3.new(0,3.4,0), AlwaysOnTop=true, Enabled=false, MaxDistance=S.MaxDistance, Parent=espFolder })
    data.Info = bb
    data.Name = Create("TextLabel", { Size=UDim2.new(1,0,0,16), BackgroundTransparency=1, TextColor3=NAME_COLOR, TextStrokeTransparency=0.4, TextStrokeColor3=Color3.fromRGB(0,0,0), Font=Enum.Font.GothamBold, TextSize=13, Text=plr.Name, Parent=bb })
    data.Dist = Create("TextLabel", { Size=UDim2.new(1,0,0,12), Position=UDim2.fromOffset(0,16), BackgroundTransparency=1, TextColor3=Color3.fromRGB(200,240,210), TextStrokeTransparency=0.4, TextStrokeColor3=Color3.fromRGB(0,0,0), Font=Enum.Font.Gotham, TextSize=11, Parent=bb })
    local hpBack = Create("Frame", { Size=UDim2.new(0.9,0,0,3), Position=UDim2.new(0.05,0,1,-6), BackgroundColor3=Color3.fromRGB(40,40,50), BorderSizePixel=0, Parent=bb })
    Corner(hpBack, UDim.new(1,0))
    data.HPBack = hpBack
    data.HPFill = Create("Frame", { Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.fromRGB(60,255,100), BorderSizePixel=0, Parent=hpBack })
    Corner(data.HPFill, UDim.new(1,0))
    ESPData[plr] = data
end
local function updateTracer(target)
    if not S.Tracer or not S.ESP or not target then TracerFrame.Visible = false return end
    local char = getCharacter(target)
    local part = char and getAimPart(char)
    if not part then TracerFrame.Visible = false return end
    local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
    if not onScreen or pos.Z <= 0 then TracerFrame.Visible = false return end
    local vp = Camera.ViewportSize
    local ox, oy = vp.X/2, vp.Y-60
    local dx, dy = pos.X-ox, pos.Y-oy
    local len = math.sqrt(dx*dx+dy*dy)
    local ang = math.deg(math.atan2(dy,dx))-90
    TracerFrame.Size = UDim2.fromOffset(2,len)
    TracerFrame.Position = UDim2.fromOffset(ox,oy)
    TracerFrame.Rotation = ang
    TracerFrame.Visible = true
end

--// ---------------- RAID & RESOURCE ESP ----------------
local RaidFolder = Create("Folder", { Name="AD_RaidESP", Parent=workspace })
local RaidData = {}
local ResourceData = {}
local RaidTargets = {
    ["Tool Cupboard"] = {Name = "TC", Color = Color3.fromRGB(255, 50, 50)},
    ["ToolCupboard"]  = {Name = "TC", Color = Color3.fromRGB(255, 50, 50)},
    ["Storage Box"]   = {Name = "BOX", Color = Color3.fromRGB(255, 200, 0)},
    ["StorageBox"]    = {Name = "BOX", Color = Color3.fromRGB(255, 200, 0)},
    ["Furnace"]       = {Name = "FUR", Color = Color3.fromRGB(255, 120, 0)},
    ["Auto Turret"]   = {Name = "TUR", Color = Color3.fromRGB(50, 255, 50)},
    ["Turret"]        = {Name = "TUR", Color = Color3.fromRGB(50, 255, 50)},
}
local ResTargets = {
    ["Tree"] = {Name = "TREE", Color = Color3.fromRGB(139, 69, 19)},
    ["Rock"] = {Name = "ROCK", Color = Color3.fromRGB(128, 128, 128)},
    ["Ore"]  = {Name = "ORE", Color = Color3.fromRGB(0, 191, 255)},
}

local function matchTarget(part, table_)
    for k, data in pairs(table_) do
        if string.find(part.Name, k, 1, true) then return data end
    end
    return nil
end

local function addRaidObj(obj, data)
    if not obj or not obj:IsA("BasePart") then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = data.Color
    hl.OutlineColor = data.Color
    hl.FillTransparency = 0.6
    hl.OutlineTransparency = 0.2
    hl.DepthMode = Enum.HighlightDepthMode.Occluded
    hl.Adornee = obj
    hl.Parent = RaidFolder

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(100, 20)
    bb.StudsOffset = Vector3.new(0, 2, 0)
    bb.AlwaysOnTop = true
    bb.Parent = RaidFolder
    bb.Adornee = obj

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = data.Name .. " [0m]"
    label.TextColor3 = data.Color
    label.TextStrokeTransparency = 0.3
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.Parent = bb

    RaidData[obj] = {hl = hl, bb = bb, label = label, name = data.Name}
end

local function addResObj(obj, data)
    local hl = Instance.new("Highlight")
    hl.FillColor = data.Color
    hl.OutlineColor = data.Color
    hl.FillTransparency = 0.8
    hl.OutlineTransparency = 0.4
    hl.DepthMode = Enum.HighlightDepthMode.Occluded
    hl.Adornee = obj
    hl.Parent = RaidFolder
    ResourceData[obj] = {hl = hl}
end

local function scanWorldObjects()
    if not S.RaidESP and not S.ResourceESP then return end
    task.spawn(function()
        local count = 0
        for _, obj in ipairs(workspace:GetDescendants()) do
            count = count + 1
            if count % 500 == 0 then task.wait() end
            if not (S.RaidESP or S.ResourceESP) then return end
            if obj:IsA("BasePart") then
                if S.RaidESP and not RaidData[obj] then
                    local data = matchTarget(obj, RaidTargets)
                    if data then addRaidObj(obj, data) end
                end
                if S.ResourceESP and not ResourceData[obj] then
                    local data = matchTarget(obj, ResTargets)
                    if data then addResObj(obj, data) end
                end
            end
        end
    end)
end

bind(workspace.DescendantAdded:Connect(function(obj)
    if not (S.RaidESP or S.ResourceESP) then return end
    if obj:IsA("BasePart") then
        if S.RaidESP and not RaidData[obj] then
            local data = matchTarget(obj, RaidTargets)
            if data then addRaidObj(obj, data) end
        end
        if S.ResourceESP and not ResourceData[obj] then
            local data = matchTarget(obj, ResTargets)
            if data then addResObj(obj, data) end
        end
    end
end))

local function updateWorldESP()
    local camPos = Camera.CFrame.Position
    for obj, data in pairs(RaidData) do
        if obj and obj.Parent then
            local dist = (obj.Position - camPos).Magnitude
            if S.RaidESP and dist <= S.MaxDistance then
                data.hl.Enabled = true
                data.bb.Enabled = true
                data.label.Text = data.name .. " [" .. math.floor(dist) .. "m]"
            else
                data.hl.Enabled = false
                data.bb.Enabled = false
            end
        else
            if data.hl then data.hl:Destroy() end
            if data.bb then data.bb:Destroy() end
            RaidData[obj] = nil
        end
    end
    for obj, data in pairs(ResourceData) do
        if obj and obj.Parent then
            local dist = (obj.Position - Camera.CFrame.Position).Magnitude
            data.hl.Enabled = S.ResourceESP and (dist <= S.MaxDistance)
        else
            if data.hl then data.hl:Destroy() end
            ResourceData[obj] = nil
        end
    end
end

--// ---------------- VISUALS ----------------
local fpsLabel = Create("TextLabel", { Size=UDim2.fromOffset(120,20), Position=UDim2.new(0,10,0,10), BackgroundTransparency=1, Text="FPS: --", TextColor3=Color3.fromRGB(0,255,0), TextSize=14, Font=Enum.Font.Code, TextXAlignment=Enum.TextXAlignment.Left, Visible=false, Parent=GUI })
local pingLabel = Create("TextLabel", { Size=UDim2.fromOffset(120,20), Position=UDim2.new(0,10,0,30), BackgroundTransparency=1, Text="Ping: -- ms", TextColor3=Color3.fromRGB(255,255,0), TextSize=14, Font=Enum.Font.Code, TextXAlignment=Enum.TextXAlignment.Left, Visible=false, Parent=GUI })
local watermarkLabel = Create("TextLabel", { Size=UDim2.fromOffset(200,20), Position=UDim2.new(1,-210,0,10), BackgroundTransparency=1, Text="AD v6.3 | " .. INJECTOR_NAME, TextColor3=Color3.fromRGB(200,200,255), TextSize=14, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Right, Visible=false, Parent=GUI })
bindTask(task.spawn(function()
    while GUI and GUI.Parent do
        local frames = 0
        local startTime = tick()
        while tick() - startTime < 1 do RunService.RenderStepped:Wait() frames = frames + 1 end
        if S.ShowFPS then fpsLabel.Text = "FPS: " .. frames end
    end
end))
bindTask(task.spawn(function()
    while GUI and GUI.Parent do
        local ok, ping = pcall(function() return LP:GetNetworkPing() end)
        if ok and S.ShowPing then pingLabel.Text = string.format("Ping: %d ms", math.floor(ping * 1000)) end
        task.wait(1)
    end
end))

--// ---------------- FLY ----------------
local flyBV, flyBG = nil, nil
local flyLastVel = Vector3.zero
local function stopFly()
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
    flyLastVel = Vector3.zero
end
local function startFly()
    stopFly()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.P = 5000
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = hrp
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 12000
    flyBG.D = 200
    flyBG.Parent = hrp
end
bind(LP.CharacterAdded:Connect(function() if S.FlyEnabled then task.wait(0.3) startFly() end end))
bind(LP.CharacterRemoving:Connect(stopFly))
bind(RunService.Heartbeat:Connect(function(dt)
    if S.FlyEnabled then
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        
        if not flyBV or flyBV.Parent ~= hrp then
            startFly()
            return
        end

        local move = hum.MoveDirection
        local look = Camera.CFrame.LookVector
        local targetVel = Vector3.zero
        if move.Magnitude > 0.05 then
            targetVel = move.Unit * S.FlySpeed
            local horiz = Vector3.new(look.X, 0, look.Z)
            if horiz.Magnitude > 0.01 then
                local forwardDot = move:Dot(horiz.Unit)
                if forwardDot > 0.1 then targetVel = targetVel + Vector3.new(0, look.Y * S.FlySpeed * forwardDot, 0) end
            end
        end
        flyLastVel = flyLastVel:Lerp(targetVel, math.clamp(dt * 12, 0, 1))
        flyBV.Velocity = flyLastVel
        flyBG.CFrame = Camera.CFrame
    else
        if flyBV or flyBG then stopFly() end
    end
end))

--// ---------------- HOLD-TO-AIM ----------------
bind(UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if S.HoldToAim and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then HoldActive = true end
end))
bind(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then HoldActive = false end
end))

--// ---------------- AIM KEYBIND HANDLER ----------------
bind(UIS.InputBegan:Connect(function(input, gp)
    if WaitingForAimKey then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape then
                AimKey = nil
            else
                AimKey = input.KeyCode
            end
            WaitingForAimKey = false
            if AimKeyLabelRef and AimKeyLabelRef.Parent then
                AimKeyLabelRef.Text = AimKey and AimKey.Name or "None"
                AimKeyLabelRef.TextColor3 = AimKey and T.Accent or Color3.fromRGB(150,150,150)
            end
        end
        return
    end
    if gp then return end
    if AimKey and input.KeyCode == AimKey then
        local newVal = not S.Aim
        S.Aim = newVal
        FOV.Visible = newVal
        if not newVal then LockedTarget = nil end
        if AimToggleRef and AimToggleRef.setValue then
            AimToggleRef.setValue(newVal)
        end
    end
end))

--// ---------------- MAIN LOOP ----------------
local accum = 0
local UPDATE_STEP = 1/25
local tracerTarget = nil
bind(RunService.RenderStepped:Connect(function(dt)
    aimApply(dt)
    accum = accum + dt
    if accum >= UPDATE_STEP then
        accum = 0
        tracerTarget = nil
        if S.ESP then
            local camPos = Camera and Camera.CFrame.Position or Vector3.zero
            local bestTracerDist = math.huge
            for plr, d in pairs(ESPData) do
                if not isEnemy(plr) or not isTargetable(plr) then
                    d.Info.Enabled=false if d.Highlight then d.Highlight.Enabled=false end d.Box.Visible=false
                else
                    local char = getCharacter(plr)
                    local root = char and getRoot(char)
                    local hum = char and getHumanoid(char)
                    local head = char and getHead(char)
                    if root then
                        local distance = (root.Position - camPos).Magnitude
                        if distance > S.MaxDistance then
                            d.Info.Enabled=false if d.Highlight then d.Highlight.Enabled=false end d.Box.Visible=false
                        else
                            if d.Highlight then
                                d.Highlight.Enabled = S.Highlight
                                if S.Highlight then d.Highlight.Adornee = char local t = math.clamp(distance/S.MaxDistance,0,1) d.Highlight.FillColor = Color3.new(1,1-t,0.2) end
                            end
                            d.Box.Visible = S.Box
                            if S.Box then d.Box.Adornee = root d.Box.Size = Vector3.new(2,3,1) d.Box.Color3 = BOX_COLOR else d.Box.Adornee = nil end
                            d.Info.Enabled = true
                            d.Info.Adornee = head or root
                            d.Info.MaxDistance = S.MaxDistance
                            d.Name.Visible = S.Name
                            d.Name.Text = plr.Name
                            d.Dist.Visible = S.Distance
                            d.Dist.Text = string.format("%d m", math.floor(distance))
                            if S.Health and hum then
                                d.HPBack.Visible = true
                                local ratio = math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
                                d.HPFill.Size = UDim2.fromScale(ratio,1)
                                d.HPFill.BackgroundColor3 = ratio>0.5 and Color3.fromRGB(60,255,100) or ratio>0.25 and Color3.fromRGB(255,200,60) or Color3.fromRGB(255,60,60)
                            else d.HPBack.Visible = false end
                            if S.Tracer and distance < bestTracerDist then bestTracerDist = distance tracerTarget = plr end
                        end
                    end
                end
            end
        else
            for _, d in pairs(ESPData) do d.Info.Enabled=false if d.Highlight then d.Highlight.Enabled=false end d.Box.Visible=false end
        end
    end
    if S.Tracer and S.ESP and tracerTarget then updateTracer(tracerTarget) else TracerFrame.Visible = false end
    updateWorldESP()

    -- Always Day Logic
    if S.AlwaysDay then
        if Lighting.ClockTime ~= 12 then Lighting.ClockTime = 12 end
        if Lighting.FogEnd ~= 100000 then Lighting.FogEnd = 100000 end
    elseif Lighting.ClockTime == 12 and Lighting.FogEnd == 100000 and DefaultClockTime then
        Lighting.ClockTime = DefaultClockTime
        Lighting.FogEnd = DefaultFogEnd
        DefaultClockTime = nil
    end
end))

--// ---------------- SPEED/JUMP BOOST + NOCLIP ----------------
local noclipCache = {}
local function setNoClip(state)
    local char = LP.Character
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            if state then
                if noclipCache[d] == nil then noclipCache[d] = d.CanCollide end
                d.CanCollide = false
            else
                if noclipCache[d] ~= nil then d.CanCollide = noclipCache[d] end
            end
        end
    end
    if not state then noclipCache = {} end
end
bind(LP.CharacterAdded:Connect(function() 
    noclipCache = {} 
    if S.NoClip then
        if noclipTask then task.cancel(noclipTask) end
        noclipTask = task.delay(0.3, function() 
            if LP.Character then setNoClip(true) end 
        end)
    end
end))
bind(LP.CharacterRemoving:Connect(function() 
    noclipCache = {} 
    if noclipTask then task.cancel(noclipTask) noclipTask = nil end
end))

local humanoidHooks = {}
local function hookHumanoid(hum)
    if humanoidHooks[hum] then return end
    humanoidHooks[hum] = true
    bind(hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if S.SpeedBoost and hum.WalkSpeed ~= S.SpeedValue then hum.WalkSpeed = S.SpeedValue end
    end))
    bind(hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
        if S.JumpBoost and hum.JumpPower ~= S.JumpValue then hum.JumpPower = S.JumpValue end
    end))
end
bind(RunService.Stepped:Connect(function()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    hookHumanoid(hum)
    if S.SpeedBoost then
        if hum.WalkSpeed ~= S.SpeedValue then hum.WalkSpeed = S.SpeedValue end
    else
        if hum.WalkSpeed ~= 16 then hum.WalkSpeed = 16 end
    end
    hum.UseJumpPower = true
    if S.JumpBoost then
        if hum.JumpPower ~= S.JumpValue then hum.JumpPower = S.JumpValue end
    else
        if hum.JumpPower ~= 50 then hum.JumpPower = 50 end
    end
    if S.NoClip then setNoClip(true) end
end))

--// ---------------- PAGE ANIMATION ----------------
local function animatePageIn()
    Content.CanvasPosition = Vector2.new(0, 0)
    local i = 0
    for _, el in ipairs(Content:GetChildren()) do
        if el:IsA("GuiObject") then
            i = i + 1
            local oldPos = el.Position
            local oldTrans = el.BackgroundTransparency
            el.Position = UDim2.new(oldPos.X.Scale, oldPos.X.Offset + 30, oldPos.Y.Scale, oldPos.Y.Offset)
            if oldTrans < 1 then el.BackgroundTransparency = 1 end
            bindTask(task.delay((i-1) * 0.02, function()
                if el and el.Parent then Play(el, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = oldPos, BackgroundTransparency = oldTrans }) end
            end))
        end
    end
end

--// ---------------- FRIEND SYSTEM UI ----------------
local FriendPageActive = false
local PlayerCards = {} 
local SavedCards = {}  
local SearchQuery = ""

local function CreateAvatar(parent, userId)
    local bg = Create("Frame", { Size=UDim2.fromOffset(40,40), Position=UDim2.fromOffset(8,8), BackgroundColor3=Color3.fromRGB(30,30,35), Parent=parent })
    Corner(bg, UDim.new(1,0))
    local img = Create("ImageLabel", { Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Image="rbxthumb://type=AvatarHeadShot&id="..tostring(userId).."&w=48&h=48", Parent=bg })
    Corner(img, UDim.new(1,0))
    img.ImageFailed:Connect(function()
        img.Image = "rbxassetid://0"
    end)
end

local function UpdateButtonState(userId)
    local isSaved = Friends[userId] ~= nil
    
    if PlayerCards[userId] then
        local btn = PlayerCards[userId].Btn
        local txt = PlayerCards[userId].BtnText
        txt.Text = isSaved and L("btn_added") or L("btn_add")
        btn.BackgroundColor3 = isSaved and Color3.fromRGB(255,60,60) or Color3.fromRGB(0,180,80)
    end
    
    if not isSaved and SavedCards[userId] then
        SavedCards[userId].Frame:Destroy()
        SavedCards[userId] = nil
        return
    end

    if isSaved and not SavedCards[userId] and FriendPageActive then
        local data = Friends[userId]
        local card = Create("Frame", { Size=UDim2.new(1,0,0,56), BackgroundColor3=T.Sec, Parent=Content })
        Corner(card, UDim.new(0,6))
        CreateAvatar(card, userId)
        
        Create("TextLabel", { Size=UDim2.new(1,-120,0,18), Position=UDim2.fromOffset(56,6), BackgroundTransparency=1, Text=data.DisplayName, TextColor3=T.Text, TextSize=14, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=card })
        Create("TextLabel", { Size=UDim2.new(1,-120,0,14), Position=UDim2.fromOffset(56,24), BackgroundTransparency=1, Text="@"..data.Name.." | "..tostring(userId), TextColor3=Color3.fromRGB(150,150,160), TextSize=11, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=card })

        local btn = Create("TextButton", { Size=UDim2.fromOffset(70,26), Position=UDim2.new(1,-78,0.5,-13), BackgroundColor3=Color3.fromRGB(255,60,60), Text="", AutoButtonColor=false, Parent=card })
        Corner(btn, UDim.new(0,4))
        local txt = Create("TextLabel", { Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=L("btn_remove"), TextColor3=Color3.fromRGB(255,255,255), TextSize=11, Font=Enum.Font.GothamBold, Parent=btn })
        
        btn.MouseButton1Click:Connect(function()
            if Friends[userId] then
                Friends[userId] = nil
                SaveFriends()
                UpdateButtonState(userId)
            end
        end)
        SavedCards[userId] = {Frame = card, Btn = btn, BtnText = txt}
    end
end

local function CreatePlayerCard(plr)
    local card = Create("Frame", { Size=UDim2.new(1,0,0,56), BackgroundColor3=T.Sec, Parent=Content })
    Corner(card, UDim.new(0,6))
    CreateAvatar(card, plr.UserId)

    Create("TextLabel", { Size=UDim2.new(1,-120,0,18), Position=UDim2.fromOffset(56,6), BackgroundTransparency=1, Text=plr.DisplayName, TextColor3=T.Text, TextSize=14, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=card })
    Create("TextLabel", { Size=UDim2.new(1,-120,0,14), Position=UDim2.fromOffset(56,24), BackgroundTransparency=1, Text="@"..plr.Name.." | "..tostring(plr.UserId), TextColor3=Color3.fromRGB(150,150,160), TextSize=11, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=card })

    local isSaved = Friends[plr.UserId] ~= nil
    local btn = Create("TextButton", { Size=UDim2.fromOffset(70,26), Position=UDim2.new(1,-78,0.5,-13), BackgroundColor3=isSaved and Color3.fromRGB(255,60,60) or Color3.fromRGB(0,180,80), Text="", AutoButtonColor=false, Parent=card })
    Corner(btn, UDim.new(0,4))
    local txt = Create("TextLabel", { Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=isSaved and L("btn_added") or L("btn_add"), TextColor3=Color3.fromRGB(255,255,255), TextSize=11, Font=Enum.Font.GothamBold, Parent=btn })

    btn.MouseButton1Click:Connect(function()
        if not Friends[plr.UserId] then
            Friends[plr.UserId] = {Name = plr.Name, DisplayName = plr.DisplayName}
        else
            Friends[plr.UserId] = nil
        end
        SaveFriends()
        UpdateButtonState(plr.UserId)
    end)
    return card, btn, txt, plr
end

local function RefreshServerList()
    if not FriendPageActive then return end
    for _, data in pairs(PlayerCards) do
        data.Frame:Destroy()
    end
    PlayerCards = {}

    local players = Players:GetPlayers()
    table.sort(players, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)

    for _, plr in ipairs(players) do
        if plr ~= LP then
            if SearchQuery == "" or (plr.Name:lower():find(SearchQuery, 1, true) or plr.DisplayName:lower():find(SearchQuery, 1, true)) then
                local card, btn, txt = CreatePlayerCard(plr)
                PlayerCards[plr.UserId] = {Frame = card, Btn = btn, BtnText = txt}
            end
        end
    end
end

function FriendPage()
    Clear(); Title.Text = L("title_friends"); Back.Visible = true
    FriendPageActive = true
    SearchQuery = ""
    PlayerCards = {}
    SavedCards = {}

    local search = Create("TextBox", { Size=UDim2.new(1,0,0,30), BackgroundColor3=T.Sec, Text="", PlaceholderText=L("search_placeholder"), TextColor3=T.Text, PlaceholderColor3=Color3.fromRGB(100,100,100), TextSize=12, Font=Enum.Font.GothamMedium, ClearTextOnFocus=false, Parent=Content })
    Corner(search, UDim.new(0,6))
    search.Changed:Connect(function(prop)
        if prop == "Text" then
            SearchQuery = search.Text:lower()
            RefreshServerList()
        end
    end)

    Section(L("friends_server_list"))
    RefreshServerList()

    Section(L("friends_saved_list"))
    for uid, data in pairs(Friends) do
        UpdateButtonState(uid)
    end

    if next(Friends) == nil then
        Create("TextLabel", { Size=UDim2.new(1,0,0,20), BackgroundTransparency=1, Text="Empty.", TextColor3=Color3.fromRGB(150,150,150), TextSize=12, Font=Enum.Font.Gotham, Parent=Content })
    end
    animatePageIn()
end

bind(Players.PlayerAdded:Connect(function(plr)
    if FriendPageActive then
        task.wait(0.5)
        RefreshServerList()
        if Friends[plr.UserId] then
            Friends[plr.UserId].Name = plr.Name
            Friends[plr.UserId].DisplayName = plr.DisplayName
            SaveFriends()
        end
    end
end))
bind(Players.PlayerRemoving:Connect(function(plr)
    if FriendPageActive then
        if PlayerCards[plr.UserId] then
            PlayerCards[plr.UserId].Frame:Destroy()
            PlayerCards[plr.UserId] = nil
        end
    end
end))

--// ---------------- PAGES ----------------
local function MainPage()
    Clear(); Title.Text = "AD v6.3 | " .. INJECTOR_NAME; Back.Visible = false
    FriendPageActive = false
    Section(L("sec_main"))
    Button(L("btn_aim"), function() AimPage() end)
    Button(L("btn_esp"), function() ESPPage() end)
    Button(L("btn_visuals"), function() VisualsPage() end)
    Button(L("btn_fly"), function() FlyPage() end)
    Button(L("btn_misc"), function() MiscPage() end)
    Button(L("btn_friends"), function() FriendPage() end)
    Button(L("btn_settings"), function() SettingsPage() end)
    animatePageIn()
end

function AimPage()
    Clear(); Title.Text = L("title_aim"); Back.Visible = true; FriendPageActive = false
    InfoBlock(L("aim_info")); Section(L("sec_aim_main"))
    
    local aimToggle, aimState, aimSetValue = Toggle(L("aim_enable"), S.Aim, function(v) 
        S.Aim=v FOV.Visible=v 
        if not v then LockedTarget=nil end 
    end)
    AimToggleRef = { state = aimState, setValue = aimSetValue }
    
    if IS_PC then
        local kbRow = Create("Frame", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Sec, Parent=Content })
        Corner(kbRow, UDim.new(0,6))
        Create("TextLabel", { Size=UDim2.new(1,-120,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text="Keybind:", TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=kbRow })
        AimKeyLabelRef = Create("TextButton", { Size=UDim2.fromOffset(100,20), Position=UDim2.new(1,-110,0.5,-10), BackgroundColor3=T.Bg, Text=(AimKey and AimKey.Name) or "None", TextColor3=AimKey and T.Accent or Color3.fromRGB(150,150,150), TextSize=11, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=kbRow })
        Corner(AimKeyLabelRef, UDim.new(0,4))
        AimKeyLabelRef.MouseButton1Click:Connect(function()
            WaitingForAimKey = true
            AimKeyLabelRef.Text = "Press key..."
            AimKeyLabelRef.TextColor3 = T.Accent2
        end)
    end
    
    Toggle(L("aim_hold"), S.HoldToAim, function(v) S.HoldToAim=v end)
    Toggle(L("aim_sticky"), S.StickyTarget, function(v) S.StickyTarget=v end)
    Toggle(L("aim_wallcheck"), S.WallCheck, function(v) S.WallCheck=v end)
    Toggle(L("aim_rotate_char"), S.RotateCharacter, function(v) S.RotateCharacter=v end)
    Toggle(L("aim_flick"), S.FlickRelease, function(v) S.FlickRelease=v end)
    InfoBlock(L("aim_flick_info"))
    Section(L("sec_aim_params"))
    Number(L("aim_range"), S.AimRange, 10, 500, function(v) S.AimRange=v end)
    Number(L("aim_fov"), S.AimFOV, 20, 600, function(v) S.AimFOV=v UpdateFOV() end)
    Slider(L("aim_speed"), math.floor(S.AimSmooth*100), 0, 100, function(v) S.AimSmooth=math.clamp(v/100,0.01,1) end)
    Number(L("aim_body_smooth"), S.CharSmooth, 0.05, 1, function(v) S.CharSmooth=v end)
    Number(L("aim_prediction"), S.Prediction, 0, 0.5, function(v) S.Prediction=v end)
    animatePageIn()
end

function ESPPage()
    Clear(); Title.Text = L("title_esp"); Back.Visible = true; FriendPageActive = false
    Section(L("sec_esp_show"))
    Toggle(L("esp_enable"), S.ESP, function(v) S.ESP=v end)
    Toggle(L("esp_box"), S.Box, function(v) S.Box=v end)
    Toggle(L("esp_highlight"), S.Highlight, function(v) S.Highlight=v end)
    Toggle(L("esp_name"), S.Name, function(v) S.Name=v end)
    Toggle(L("esp_health"), S.Health, function(v) S.Health=v end)
    Toggle(L("esp_distance"), S.Distance, function(v) S.Distance=v end)
    Toggle(L("esp_tracer"), S.Tracer, function(v) S.Tracer=v end)
    Section(L("sec_esp_world"))
    Toggle(L("esp_raid"), S.RaidESP, function(v) 
        S.RaidESP = v 
        if v then task.spawn(scanWorldObjects) end
    end)
    Toggle(L("esp_res"), S.ResourceESP, function(v) 
        S.ResourceESP = v 
        if v then task.spawn(scanWorldObjects) end
    end)
    Section(L("sec_esp_params"))
    Number(L("esp_max_dist"), S.MaxDistance, 50, 5000, function(v) 
        S.MaxDistance = v 
        for _,d in pairs(ESPData) do d.Info.MaxDistance=v end 
    end)
    animatePageIn()
end

function VisualsPage()
    Clear(); Title.Text = L("title_visuals"); Back.Visible = true; FriendPageActive = false
    Section(L("sec_visuals"))
    Toggle(L("visual_fps"), S.ShowFPS, function(v) S.ShowFPS=v fpsLabel.Visible=v end)
    Toggle(L("visual_ping"), S.ShowPing, function(v) S.ShowPing=v pingLabel.Visible=v end)
    Toggle(L("visual_watermark"), S.ShowWatermark, function(v) S.ShowWatermark=v watermarkLabel.Visible=v end)
    animatePageIn()
end

function FlyPage()
    Clear(); Title.Text = L("title_fly"); Back.Visible = true; FriendPageActive = false
    Section(L("sec_fly"))
    Toggle(L("fly_enable"), S.FlyEnabled, function(v) S.FlyEnabled=v if v then startFly() else stopFly() end end)
    Slider(L("fly_speed"), S.FlySpeed, 10, 300, function(v) S.FlySpeed=v end)
    InfoBlock(L("friends_fly_info"))
    animatePageIn()
end

function MiscPage()
    Clear(); Title.Text = L("title_misc"); Back.Visible = true; FriendPageActive = false
    Section(L("sec_speed"))
    Toggle(L("misc_speed_boost"), S.SpeedBoost, function(v) S.SpeedBoost=v end)
    Number(L("misc_speed_value"), S.SpeedValue, 16, 200, function(v) S.SpeedValue=v end)
    Section(L("sec_jump"))
    Toggle(L("misc_jump_boost"), S.JumpBoost, function(v) S.JumpBoost=v end)
    Number(L("misc_jump_value"), S.JumpValue, 50, 500, function(v) S.JumpValue=v end)
    Section(L("sec_noclip"))
    Toggle(L("misc_noclip"), S.NoClip, function(v)
        S.NoClip = v
        setNoClip(v)
    end)
    InfoBlock(L("misc_noclip_info"))
    Section(L("sec_world"))
    Toggle(L("misc_always_day"), S.AlwaysDay, function(v)
        S.AlwaysDay = v
        if v then
            DefaultClockTime = Lighting.ClockTime
            DefaultFogEnd = Lighting.FogEnd
        else
            Lighting.ClockTime = DefaultClockTime
            Lighting.FogEnd = DefaultFogEnd
        end
    end)
    animatePageIn()
end

function SettingsPage()
    Clear(); Title.Text = L("title_settings"); Back.Visible = true; FriendPageActive = false
    Section(L("set_lang_label"))
    LanguageSelector()
    Section(L("set_theme_label"))
    ThemeSelector()
    Section(L("sec_settings"))
    InfoBlock(L("set_info"))
    animatePageIn()
end

--// ---------------- DRAG ----------------
local function MakeDraggable(handle, target)
    local dragging, dragStart, startPos = false, nil, nil
    local function startDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true dragStart = input.Position startPos = target.Position
        end
    end
    local function stopDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end
    local function moveDrag(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end
    bind(handle.InputBegan:Connect(startDrag))
    bind(handle.InputEnded:Connect(stopDrag))
    bind(UIS.InputEnded:Connect(stopDrag))
    bind(UIS.InputChanged:Connect(moveDrag))
end
MakeDraggable(Header, Main)
MakeDraggable(AD, AD)

--// ---------------- BUTTONS ----------------
Back.MouseButton1Click:Connect(MainPage)
Close.MouseButton1Click:Connect(function()
    WaitingForAimKey = false
    Play(Main, TweenInfo.new(0.15), { BackgroundTransparency = 1 })
    bindTask(task.delay(0.15, function() if Main and Main.Parent then Main.Visible = false Main.BackgroundTransparency = 0.05 end end))
end)
AD.MouseButton1Click:Connect(function()
    if Main.Visible then
        WaitingForAimKey = false
        MainScale.Scale = 1
        Play(MainScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Scale = 0.5 })
        Play(Main, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
        bindTask(task.delay(0.2, function() if Main and Main.Parent then Main.Visible = false Main.BackgroundTransparency = 0.05 MainScale.Scale = 1 end end))
    else
        Main.Visible = true
        Main.BackgroundTransparency = 1
        MainScale.Scale = 0.5
        Play(Main, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { BackgroundTransparency = 0.05 })
        Play(MainScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
        MainPage()
    end
end)

--// ---------------- INIT ----------------
for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP then createESP(plr) end end
bind(Players.PlayerAdded:Connect(function(plr) if plr ~= LP then task.wait(0.5) createESP(plr) end end))
bind(Players.PlayerRemoving:Connect(removeESP))

--// ---------------- CLEANUP ----------------
_G.__AD_CLEANUP = function()
    local char = LP.Character
    if char then
        for _,d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and noclipCache[d] ~= nil then pcall(function() d.CanCollide = noclipCache[d] end) end
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.WalkSpeed = 16 hum.JumpPower = 50 end) end
    end
    noclipCache = {}
    table.clear(RaidData)
    table.clear(ResourceData)
    table.clear(ESPData)
    
    if DefaultClockTime then
        Lighting.ClockTime = DefaultClockTime
        Lighting.FogEnd = DefaultFogEnd
    end

    disconnectAll()
    stopFly()
    pcall(function() GUI:Destroy() end)
    pcall(function() espFolder:Destroy() end)
    pcall(function() RaidFolder:Destroy() end)
end

UpdateFOV()
MainPage()
print("[AD v6.3] loaded — Always Day + Audit Fixes")
