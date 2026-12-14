--========================================================--
--   AD v6.2 — Optimization + Brightness/Level              --
--========================================================--
if _G.__AD_CLEANUP then pcall(_G.__AD_CLEANUP) _G.__AD_CLEANUP = nil end

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")
local VirtualUser  = game:GetService("VirtualUser")
local Lighting     = game:GetService("Lighting")

local LP = Players.LocalPlayer
if not LP then return end
local PlayerGui = LP:WaitForChild("PlayerGui")
local Camera    = workspace.CurrentCamera

--// ---------------- FRIEND STORAGE ----------------
local Friends = {}
local FRIENDS_FILE = "AD_Friends.txt"
local StorageBackend, fsService = nil, nil
local function initStorage()
    if writefile and readfile and isfile then StorageBackend = "file" return end
    local ok, svc = pcall(function() return game:GetService("FileSystem") end)
    if ok and svc then fsService = svc StorageBackend = "fs" end
end
local function NormalizeName(name)
    if not name then return nil end
    return string.lower(string.gsub(name, "%s+", ""))
end
local function LoadFriends()
    if not StorageBackend then return end
    local ok, data
    if StorageBackend == "file" then
        if not isfile(FRIENDS_FILE) then return end
        ok, data = pcall(readfile, FRIENDS_FILE)
    else
        ok, data = pcall(function() return fsService.read(FRIENDS_FILE) end)
    end
    if ok and type(data) == "string" and #data > 0 then
        for name in string.gmatch(data, "[^\n]+") do
            if name and #name > 0 then Friends[name] = true end
        end
    end
end
local function SaveFriends()
    if not StorageBackend then return end
    local list = {}
    for name, _ in pairs(Friends) do table.insert(list, name) end
    local payload = table.concat(list, "\n")
    if StorageBackend == "file" then pcall(writefile, FRIENDS_FILE, payload)
    else pcall(function() fsService.write(FRIENDS_FILE, payload) end) end
end
initStorage(); LoadFriends()
local function IsFriend(plr)
    if not plr then return false end
    return Friends[plr.Name] == true or Friends[NormalizeName(plr.Name)] == true
end

--// ---------------- CLEANUP ----------------
local conns, tasks = {}, {}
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
        sec_main="MAIN", sec_settings="SETTINGS", sec_friends="FRIENDS (Aimbot/ESP ignore them)",
        aim_info="Aimbot always aims at selected part. WallCheck filters visible only.",
        aim_flick_info="Flick camera 2 times → releases target",
        sec_aim_main="MAIN", aim_enable="Enable AIM", aim_hold="Hold-to-aim",
        aim_sticky="Sticky Target", aim_rotate_char="Rotate Character",
        aim_wallcheck="WallCheck (visible only)", aim_flick="Flick-release",
        aim_auto="Auto-shoot (imba)", aim_instant="Instant snap (rage)",
        aim_part="Target part", aim_part_head="Head", aim_part_torso="Torso",
        sec_aim_params="DISTANCE & PARAMS", aim_range="Range (studs)",
        aim_fov="FOV (pixels)", aim_speed="Aim Speed", aim_body_smooth="Body Smooth",
        aim_prediction="Prediction",
        sec_esp_show="DISPLAY", esp_enable="Enable ESP", esp_box="Box", esp_highlight="Highlight",
        esp_name="Name", esp_health="HP bar", esp_distance="Distance", esp_tracer="Tracer",
        sec_esp_params="PARAMETERS", esp_max_dist="Max ESP dist",
        sec_visuals="VISUALS", visual_fps="Show FPS", visual_ping="Show Ping", visual_watermark="Watermark",
        sec_fly="FLY SETTINGS", fly_enable="Enable Fly", fly_speed="Fly Speed",
        sec_speed="SPEED", misc_speed_boost="Speed Boost", misc_speed_value="Speed value",
        sec_jump="JUMP", misc_jump_boost="Jump Boost", misc_jump_value="Jump value",
        sec_noclip="NOCLIP", misc_noclip="NoClip", misc_noclip_info="NoClip: body passes through walls.",
        sec_light="LIGHTING", misc_bright="Brightness boost", misc_bright_value="Brightness",
        misc_level_value="Level (ambient)", misc_light_info="Makes game brighter at night.",
        set_lang_label="Language", set_lang_en="English", set_lang_ru="Russian",
        set_theme_label="Theme", set_info="Changes apply instantly.",
        friends_add="Add friend", friends_remove="Remove", friends_list="FRIEND LIST",
        friends_empty="No friends added yet.", friends_add_hint="Enter player name:",
        friends_exists="Already in list.", friends_saved="Storage: ",
        friends_fly_info="Joystick controls direction. Look up + forward = climb.",
    },
    RU = {
        title_main="Главное", title_aim="АИМ", title_esp="ESP", title_visuals="Визуалы",
        title_fly="Полёт", title_misc="Разное", title_friends="Друзья", title_settings="Настройки",
        btn_aim="АИМ", btn_esp="ESP", btn_visuals="Визуалы", btn_fly="Полёт", btn_misc="Разное",
        btn_friends="Друзья", btn_settings="Настройки",
        sec_main="ГЛАВНОЕ", sec_settings="НАСТРОЙКИ", sec_friends="ДРУЗЬЯ (Аимбот/ESP их игнорируют)",
        aim_info="Аимбот целится в выбранную часть. WallCheck фильтрует видимость.",
        aim_flick_info="2 рывка камерой → сброс цели",
        sec_aim_main="ОСНОВНОЕ", aim_enable="Включить АИМ", aim_hold="Hold-to-aim",
        aim_sticky="Sticky", aim_rotate_char="Поворот тела",
        aim_wallcheck="WallCheck (только видимых)", aim_flick="Flick-release",
        aim_auto="Авто-стрельба (имба)", aim_instant="Мгновенный snap (rage)",
        aim_part="Целевая часть", aim_part_head="Голова", aim_part_torso="Торс",
        sec_aim_params="ДИСТАНЦИЯ И ПАРАМЕТРЫ", aim_range="Range (studs)",
        aim_fov="FOV (пикс)", aim_speed="Скорость прицела", aim_body_smooth="Body Smooth",
        aim_prediction="Prediction",
        sec_esp_show="ОТОБРАЖЕНИЕ", esp_enable="Включить ESP", esp_box="Бокс", esp_highlight="Highlight",
        esp_name="Имя", esp_health="HP", esp_distance="Дистанция", esp_tracer="Tracer",
        sec_esp_params="ПАРАМЕТРЫ", esp_max_dist="Max ESP dist",
        sec_visuals="ВИЗУАЛЫ", visual_fps="Показывать FPS", visual_ping="Показывать Ping", visual_watermark="Водяной знак",
        sec_fly="НАСТРОЙКИ ПОЛЁТА", fly_enable="Включить полёт", fly_speed="Скорость полёта",
        sec_speed="СКОРОСТЬ", misc_speed_boost="Буст скорости", misc_speed_value="Значение скорости",
        sec_jump="ПРЫЖОК", misc_jump_boost="Буст прыжка", misc_jump_value="Значение прыжка",
        sec_noclip="NOCLIP", misc_noclip="NoClip", misc_noclip_info="NoClip: тело проходит сквозь стены.",
        sec_light="ОСВЕЩЕНИЕ", misc_bright="Буст яркости", misc_bright_value="Яркость",
        misc_level_value="Уровень (ambient)", misc_light_info="Делает игру ярче ночью.",
        set_lang_label="Язык", set_lang_en="Английский", set_lang_ru="Русский",
        set_theme_label="Тема", set_info="Изменения применяются сразу.",
        friends_add="Добавить друга", friends_remove="Удалить", friends_list="СПИСОК ДРУЗЕЙ",
        friends_empty="Пока никого нет.", friends_add_hint="Введи имя игрока:",
        friends_exists="Уже в списке.", friends_saved="Хранение: ",
        friends_fly_info="Джойстик задаёт направление. Смотри вверх + вперёд = подъём.",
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
            elseif item.kind == "Text" then item.el[item.field] = T.Text
            elseif item.kind == "SwitchDynamic" and item.getter then
                item.el[item.field] = item.getter() and T.Accent or Color3.fromRGB(50,50,60)
            end
        end
    end
    themedElements = valid
end
local function pruneThemed()
    local valid = {}
    for _, item in ipairs(themedElements) do
        if item.el and item.el.Parent then table.insert(valid, item) end
    end
    themedElements = valid
end

--// ---------------- SETTINGS ----------------
local S = {
    Aim=false, AimRange=1000, AimFOV=100, AimSmooth=0.5, CharSmooth=0.3,
    RotateCharacter=true, WallCheck=true, StickyTarget=true, Prediction=0.15,
    HoldToAim=false, FlickRelease=true,
    AutoShoot=false, InstantSnap=false, TargetPart="Head",
    ShowFPS=false, ShowPing=false, ShowWatermark=false,
    FlyEnabled=false, FlySpeed=70,
    NoClip=false, SpeedBoost=false, SpeedValue=80,
    JumpBoost=false, JumpValue=100,
    ESP=false, Box=true, Highlight=true, Name=true, Health=true,
    Distance=true, Tracer=true, MaxDistance=2000,
    -- NEW: Lighting
    BrightBoost=false, BrightValue=2, LevelValue=128,
}

--// ---------------- GUI PARENT ----------------
local function guiParent()
    if gethui then local ok,h = pcall(gethui) if ok and h then return h end end
    if CoreGui then return CoreGui end
    return PlayerGui
end
local PARENT = guiParent()
local old = PARENT:FindFirstChild("AD_GUI_v62")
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
    Name="AD_GUI_v62", ResetOnSpawn=false, IgnoreGuiInset=true,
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
    Size=UDim2.fromOffset(320,370), Position=UDim2.new(0.5,-160,0.5,-185),
    BackgroundColor3=T.Bg, Visible=false, ClipsDescendants=true, Parent=GUI
})
Corner(Main, UDim.new(0,12))
local MainStroke = Stroke(Main, T.Accent, 1.5, 0.3)
local MainScale = Create("UIScale", { Scale = 1, Parent = Main })

local Header = Create("Frame", { Size=UDim2.new(1,0,0,40), BackgroundColor3=T.Sec, Parent=Main })
Corner(Header, UDim.new(0,12))

local Title = Create("TextLabel", {
    Size=UDim2.new(1,-80,1,0), Position=UDim2.fromOffset(12,0),
    BackgroundTransparency=1, Text="AD v6.2", TextColor3=T.Accent, TextSize=16,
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
    pruneThemed()
end
local function Section(txt)
    local s = Create("TextLabel", { Size=UDim2.new(1,0,0,22), BackgroundTransparency=1, Text=txt, TextColor3=T.Accent2, TextSize=12, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=Content })
    reg(s, "TextColor3", "Accent2")
    return s
end
local function Info(txt)
    local i = Create("TextLabel", { Size=UDim2.new(1,0,0,30), BackgroundColor3=T.Sec, Text=txt, TextWrapped=true, TextColor3=T.Accent2, TextSize=10, Font=Enum.Font.Gotham, Parent=Content })
    i.AutomaticSize = Enum.AutomaticSize.Y
    Create("UIPadding", { PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6), PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4), Parent=i })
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
    table.insert(themedElements, { el = sw, field = "__dynamic_switch", kind = "SwitchDynamic", getter = function() return state.v end })
    local function apply(instant)
        local col = state.v and T.Accent or Color3.fromRGB(50,50,60)
        local pos = state.v and UDim2.fromOffset(18,2) or UDim2.fromOffset(2,2)
        if instant then sw.BackgroundColor3=col dot.Position=pos
        else Play(sw, TweenInfo.new(0.18), {BackgroundColor3=col}) Play(dot, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position=pos}) end
    end
    apply(true)
    b.MouseButton1Click:Connect(function()
        state.v = not state.v
        apply(false)
        Play(b, TweenInfo.new(0.08), { BackgroundColor3 = T.Accent })
        bindTask(task.delay(0.08, function() if b and b.Parent then Play(b, TweenInfo.new(0.15), { BackgroundColor3 = T.Sec }) end end))
        if cb then local ok, err = pcall(cb, state.v) if not ok then warn(err) end end
    end)
    return b, state
end
local function Number(txt, initial, min, max, cb)
    local lastValid = initial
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
        if not n then box.Text = tostring(lastValid) return end
        n = math.clamp(n, min, max)
        lastValid = n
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
    local function fmt(v) if v % 1 == 0 then return string.format("%d", v) else return string.format("%.2f", v) end end
    local function updateVisual(animate)
        local ratio = (value - min) / math.max(max - min, 1)
        if animate then
            Play(fill, TweenInfo.new(0.12), { Size = UDim2.new(ratio,0,1,0) })
            Play(knob, TweenInfo.new(0.12), { Position = UDim2.new(ratio,0,0.5,0) })
        else
            fill.Size = UDim2.new(ratio,0,1,0); knob.Position = UDim2.new(ratio,0,0.5,0)
        end
        valueLabel.Text = fmt(value) .. "/" .. fmt(max)
    end
    local function setFromX(x)
        local trackAbs = track.AbsolutePosition; local trackSize = track.AbsoluteSize.X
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
    bind(UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            setFromX(input.Position.X)
        end
    end))
    bind(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then dragging = false Play(knob, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(16,16) }) end
        end
    end))
    updateVisual(true)
    return frame
end
local function Segmented(txt, options, initial, cb)
    local row = Create("Frame", { Size=UDim2.new(1,0,0,32), BackgroundColor3=T.Sec, Parent=Content })
    Corner(row, UDim.new(0,6))
    local lbl = Create("TextLabel", { Size=UDim2.new(0.45,-10,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=row })
    reg(row, "BackgroundColor3", "Sec")
    reg(lbl, "TextColor3", "Text")
    local cur = initial; local buttons = {}; local n = #options
    for i, opt in ipairs(options) do
        local bw = (0.55 - 0.02*(n-1)) / n
        local b = Create("TextButton", { Size = UDim2.new(bw, 0, 1, -6), Position = UDim2.new(0.45 + (i-1)*(bw+0.02), 0, 0, 3), BackgroundColor3 = (opt.value == cur) and T.Accent or Color3.fromRGB(35,38,46), Text = opt.label, TextColor3 = Color3.fromRGB(240,240,250), TextSize = 11, Font = Enum.Font.GothamBold, AutoButtonColor = false, Parent = row })
        Corner(b, UDim.new(0,4))
        buttons[opt.value] = b
        b.MouseButton1Click:Connect(function()
            cur = opt.value
            for v, btn in pairs(buttons) do btn.BackgroundColor3 = (v == cur) and T.Accent or Color3.fromRGB(35,38,46) end
            if cb then local ok, err = pcall(cb, cur) if not ok then warn(err) end end
        end)
    end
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
            if CurrentTheme ~= name then CurrentTheme = name applyTheme() SettingsPage() end
        end)
    end
end

--// ---------------- FOV ----------------
local FOV = Create("Frame", { AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(180,180), BackgroundTransparency=1, Visible=false, ZIndex=100, Active=false, Parent=GUI })
Corner(FOV, UDim.new(1,0))
local FOVStroke = Stroke(FOV, T.Accent, 1.5, 0.15)
local FOVDot = Create("Frame", { AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(3,3), BackgroundColor3=T.Accent, Parent=FOV })
Corner(FOVDot, UDim.new(1,0))
reg(FOVStroke, "Color", "Accent")
reg(FOVDot, "BackgroundColor3", "Accent")
local function UpdateFOV() FOV.Size = UDim2.fromOffset(S.AimFOV*2, S.AimFOV*2) end

--// ---------------- TRACER ----------------
local TracerFrame = Create("Frame", { AnchorPoint=Vector2.new(0.5,1), Position=UDim2.new(0.5,0,1,-60), Size=UDim2.fromOffset(2,0), BackgroundColor3=T.Accent, BorderSizePixel=0, Visible=false, ZIndex=90, Parent=GUI })
reg(TracerFrame, "BackgroundColor3", "Accent")

reg(AD, "BackgroundColor3", "Bg"); reg(AD, "TextColor3", "Accent")
reg(ADStroke, "Color", "Accent"); reg(Main, "BackgroundColor3", "Bg")
reg(MainStroke, "Color", "Accent"); reg(Header, "BackgroundColor3", "Sec")
reg(Title, "TextColor3", "Accent"); reg(Back, "BackgroundColor3", "Bg")
reg(Back, "TextColor3", "Text"); reg(Close, "BackgroundColor3", "Bg")
reg(Close, "TextColor3", "Text")

--// ---------------- CHAR CACHE (OPTIMIZED) ----------------
local CharCache = {}  -- [player] = { char, root, hum, head }
local function refreshChar(player)
    local c = player.Character
    if not c or not c.Parent or not c:IsDescendantOf(workspace) then
        CharCache[player] = nil
        return
    end
    CharCache[player] = {
        char = c,
        root = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso"),
        hum = c:FindFirstChildOfClass("Humanoid"),
        head = c:FindFirstChild("Head"),
    }
end
local function watchPlayer(plr)
    if plr == LP then return end
    refreshChar(plr)
    bind(plr.CharacterAdded:Connect(function() task.wait(0.2) refreshChar(plr) end))
    bind(plr.CharacterRemoving:Connect(function() CharCache[plr] = nil end))
end
for _, plr in ipairs(Players:GetPlayers()) do watchPlayer(plr) end
bind(Players.PlayerAdded:Connect(watchPlayer))
bind(Players.PlayerRemoving:Connect(function(plr) CharCache[plr] = nil end))
local function getCharData(player)
    local d = CharCache[player]
    if d and d.char and d.char.Parent then return d end
    return nil
end

--// ---------------- PLAYERS CACHE (OPTIMIZED) ----------------
local CachedPlayers = {}
for _, p in ipairs(Players:GetPlayers()) do table.insert(CachedPlayers, p) end
bind(Players.PlayerAdded:Connect(function(p) table.insert(CachedPlayers, p) end))
bind(Players.PlayerRemoving:Connect(function(p)
    for i, cp in ipairs(CachedPlayers) do
        if cp == p then table.remove(CachedPlayers, i) break end
    end
end))

local function isTargetable(plr)
    if not plr or plr == LP then return false end
    if not plr.Parent then return false end
    local d = getCharData(plr)
    if not d or not d.hum or d.hum.Health <= 0 then return false end
    return true
end
local function isEnemy(plr)
    if not plr or plr == LP then return false end
    if IsFriend(plr) then return false end
    if LP.Team and plr.Team and LP.Team == plr.Team then return false end
    return true
end

--// ---------------- VISIBILITY CACHE (OPTIMIZED) ----------------
local VisCache = {}
local VIS_TTL = 0.1
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local filterList = { Camera }
bind(LP.CharacterAdded:Connect(function() if LP.Character then filterList[2] = LP.Character end end))
if LP.Character then table.insert(filterList, LP.Character) end

local function isVisibleRaw(char, part)
    if not char or not Camera or not part then return false end
    rayParams.FilterDescendantsInstances = filterList
    local camPos = Camera.CFrame.Position
    local hit = workspace:Raycast(camPos, part.Position - camPos, rayParams)
    return (not hit) or hit.Instance:IsDescendantOf(char)
end
local function isVisible(player, char, part)
    if not S.WallCheck then return true end
    local now = tick()
    local c = VisCache[player]
    if c and (now - c.t) < VIS_TTL then return c.v end
    local v = isVisibleRaw(char, part)
    VisCache[player] = { t = now, v = v }
    return v
end
bind(Players.PlayerRemoving:Connect(function(p) VisCache[p] = nil end))

--// ---------------- AIM ----------------
local LockedTarget, HoldActive, LastTargetSwitch = nil, false, 0
local TARGET_SWITCH_CD = 0.15
local UNLOCK_COOLDOWN = 1.0
local FLICK_ANGLE_THRESHOLD = math.rad(25)
local FLICK_WINDOW = 1.0
local FLICKS_TO_UNLOCK = 2
local lastCamDir, flickCount, lastFlickTime, unlockUntil = nil, 0, 0, 0
local autoShootLastTick = 0
local lastFindTime = 0
local FIND_INTERVAL = 0.1  -- 10 Hz

local function getAimPart(char)
    if not char then return nil end
    if S.TargetPart == "Torso" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("Head")
    end
    return char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
end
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
    for _, plr in ipairs(CachedPlayers) do
        if isEnemy(plr) and isTargetable(plr) then
            local d = getCharData(plr)
            local char = d and d.char
            local part = char and getAimPart(char)
            if part and (part.Position - camPos).Magnitude <= S.AimRange then
                if isVisible(plr, char, part) then
                    local sc = pixelScore(part, S.AimFOV)
                    if sc < bestScore then bestScore = sc best = plr end
                end
            end
        end
    end
    return best
end
local function validateTarget(plr)
    if not plr or not isTargetable(plr) or not isEnemy(plr) then return false end
    local d = getCharData(plr)
    local char = d and d.char
    local part = char and getAimPart(char)
    if not part then return false end
    if (part.Position - Camera.CFrame.Position).Magnitude > S.AimRange then return false end
    if not isVisible(plr, char, part) then return false end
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
    FOV.Visible = S.Aim and (not S.HoldToAim or HoldActive)
    if not (aimActive and Camera) then LockedTarget = nil lastCamDir = nil return end
    if LockedTarget and not validateTarget(LockedTarget) then LockedTarget = nil end
    updateFlick()
    if tick() < unlockUntil then return end
    local now = tick()
    local shouldRescan = (not S.StickyTarget) or (not LockedTarget) or ((now - LastTargetSwitch) > TARGET_SWITCH_CD)
    if shouldRescan then
        if (now - lastFindTime) >= FIND_INTERVAL then
            lastFindTime = now
            local nt = findTarget()
            if nt and nt ~= LockedTarget then
                if S.StickyTarget and LockedTarget and validateTarget(LockedTarget) then
                    -- sticky: остаёмся
                else
                    LockedTarget = nt LastTargetSwitch = now
                end
            end
        end
    end
    if LockedTarget then
        local d = getCharData(LockedTarget)
        local char = d and d.char
        local part = char and getAimPart(char)
        if not isTargetable(LockedTarget) or not part then LockedTarget = nil return end
        local aimPos = predictPosition(part)
        local desiredCam = CFrame.lookAt(Camera.CFrame.Position, aimPos)
        if S.InstantSnap or S.AimSmooth >= 0.99 then
            Camera.CFrame = desiredCam
        else
            local alpha = 1 - math.exp(-S.AimSmooth * 60 * dt)
            alpha = math.clamp(alpha, 0, 1)
            Camera.CFrame = Camera.CFrame:Lerp(desiredCam, alpha)
        end
        if S.AutoShoot and (now - autoShootLastTick) >= 0.05 then
            autoShootLastTick = now
            pcall(function()
                VirtualUser:Button1Down(Vector2.new(0.5, 0.5))
                task.wait(0.01)
                VirtualUser:Button1Up(Vector2.new(0.5, 0.5))
            end)
        end
        if S.RotateCharacter then
            local myChar = LP.Character
            local hrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if hrp then
                local myPos = hrp.Position
                local look = Vector3.new(aimPos.X, myPos.Y, aimPos.Z)
                local desiredBody = CFrame.lookAt(myPos, look)
                local bodyAlpha = 1 - math.exp(-S.CharSmooth * 60 * dt)
                local cur = hrp.CFrame
                local newRot = cur.Rotation:Lerp(desiredBody.Rotation, math.clamp(bodyAlpha, 0, 1))
                hrp.CFrame = CFrame.new(cur.Position) * newRot
            end
        end
    end
end

--// ---------------- ESP ----------------
local espFolder = Create("Folder", { Name="AD_ESP_v62", Parent=PARENT })
local ESPData = {}
local BOX_COLOR = Color3.fromRGB(255,90,90)
local NAME_COLOR = Color3.fromRGB(255,240,240)
local HL_COLORS = {
    Color3.new(1, 1, 0.2),
    Color3.new(1, 0.7, 0.2),
    Color3.new(1, 0.4, 0.2),
    Color3.new(1, 0.2, 0.2),
    Color3.new(0.9, 0.1, 0.1),
}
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
    data.Highlight = Create("Highlight", { Name="ESP_HL", FillColor=HL_COLORS[1], FillTransparency=0.7, OutlineColor=Color3.fromRGB(255,255,255), OutlineTransparency=0.4, DepthMode=Enum.HighlightDepthMode.AlwaysOnTop, Enabled=false, Parent=espFolder })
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
    if not Camera then TracerFrame.Visible = false return end
    local d = getCharData(target)
    local char = d and d.char
    local part = char and getAimPart(char)
    if not part then TracerFrame.Visible = false return end
    local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
    if not onScreen or pos.Z <= 0 then TracerFrame.Visible = false return end
    local vp = Camera.ViewportSize
    local ox, oy = vp.X/2, vp.Y-60
    local dx, dy = pos.X-ox, pos.Y-oy
    local len = math.sqrt(dx*dx+dy*dy)
    local ang = math.deg(math.atan2(dy, dx)) + 90
    TracerFrame.Size = UDim2.fromOffset(2,len)
    TracerFrame.Position = UDim2.fromOffset(ox,oy)
    TracerFrame.Rotation = ang
    TracerFrame.Visible = true
end

--// ---------------- VISUALS ----------------
local fpsLabel = Create("TextLabel", { Size=UDim2.fromOffset(120,20), Position=UDim2.new(0,10,0,10), BackgroundTransparency=1, Text="FPS: --", TextColor3=Color3.fromRGB(0,255,0), TextSize=14, Font=Enum.Font.Code, TextXAlignment=Enum.TextXAlignment.Left, Visible=false, Parent=GUI })
local pingLabel = Create("TextLabel", { Size=UDim2.fromOffset(120,20), Position=UDim2.new(0,10,0,30), BackgroundTransparency=1, Text="Ping: -- ms", TextColor3=Color3.fromRGB(255,255,0), TextSize=14, Font=Enum.Font.Code, TextXAlignment=Enum.TextXAlignment.Left, Visible=false, Parent=GUI })
local watermarkLabel = Create("TextLabel", { Size=UDim2.fromOffset(200,20), Position=UDim2.new(1,-210,0,10), BackgroundTransparency=1, Text="AD v6.2", TextColor3=Color3.fromRGB(200,200,255), TextSize=14, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Right, Visible=false, Parent=GUI })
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
        if hrp and hum and flyBV and flyBG and flyBV.Parent == hrp then
            local move = hum.MoveDirection
            local look = Camera.CFrame.LookVector
            local targetVel = Vector3.zero
            if move.Magnitude > 0.05 then
                targetVel = move.Unit * S.FlySpeed
                local flatLook = Vector3.new(look.X, 0, look.Z)
                if flatLook.Magnitude > 0.01 then
                    local forwardDot = move:Dot(flatLook.Unit)
                    if forwardDot > 0.1 then targetVel = targetVel + Vector3.new(0, look.Y * S.FlySpeed * forwardDot, 0) end
                end
            end
            flyLastVel = flyLastVel:Lerp(targetVel, math.clamp(dt * 12, 0, 1))
            flyBV.Velocity = flyLastVel
            flyBG.CFrame = Camera.CFrame
        else
            if S.FlyEnabled then startFly() end
        end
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

--// ---------------- LIGHTING ----------------
local origLighting = nil
local function applyLighting()
    if not origLighting then
        origLighting = {
            Brightness = Lighting.Brightness,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
        }
    end
    if S.BrightBoost then
        Lighting.Brightness = S.BrightValue
        local amb = S.LevelValue / 255
        Lighting.Ambient = Color3.new(amb, amb, amb)
        Lighting.OutdoorAmbient = Color3.new(amb, amb, amb)
    else
        Lighting.Brightness = origLighting.Brightness
        Lighting.Ambient = origLighting.Ambient
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
    end
end

--// ---------------- MAIN LOOP (OPTIMIZED) ----------------
local accumESP = 0
local accumText = 0
local accumHP = 0
local accumTracer = 0
local UPDATE_ESP = 1/25     -- 25 Hz: Box, Highlight Adornee
local UPDATE_TEXT = 1/10    -- 10 Hz: Name, Distance
local UPDATE_HP = 1/5       -- 5 Hz: HP bar, Highlight Color
local UPDATE_TRACER = 1/60  -- 60 Hz: Tracer (плавно)
local tracerTarget = nil
local tracerTargetDist = math.huge

bind(RunService.RenderStepped:Connect(function(dt)
    aimApply(dt)

    accumTracer = accumTracer + dt
    if accumTracer >= UPDATE_TRACER then
        accumTracer = 0
        if S.Tracer and S.ESP and tracerTarget then updateTracer(tracerTarget)
        else TracerFrame.Visible = false end
    end

    accumESP = accumESP + dt
    if accumESP >= UPDATE_ESP then
        accumESP = 0
        if S.ESP then
            local camPos = Camera and Camera.CFrame.Position or Vector3.zero
            local bestTracerDist = math.huge
            local bestTracerPlr = nil
            for plr, d in pairs(ESPData) do
                if not isEnemy(plr) or not isTargetable(plr) then
                    d.Info.Enabled=false d.Highlight.Enabled=false d.Box.Visible=false
                else
                    local cd = getCharData(plr)
                    local root = cd and cd.root
                    local char = cd and cd.char
                    if root and char then
                        local distance = (root.Position - camPos).Magnitude
                        if distance > S.MaxDistance then
                            d.Info.Enabled=false d.Highlight.Enabled=false d.Box.Visible=false
                        else
                            d.Highlight.Enabled = S.Highlight
                            if S.Highlight then
                                d.Highlight.Adornee = char
                            end
                            d.Box.Visible = S.Box
                            if S.Box then
                                d.Box.Adornee = root
                                d.Box.Size = Vector3.new(2,3,1)
                                d.Box.Color3 = BOX_COLOR
                            else d.Box.Adornee = nil end
                            d.Info.Enabled = true
                            d.Info.Adornee = cd.head or root
                            d.Info.MaxDistance = S.MaxDistance
                            if S.Tracer and distance < bestTracerDist then
                                bestTracerDist = distance
                                bestTracerPlr = plr
                            end
                        end
                    end
                end
            end
            tracerTarget = bestTracerPlr
            tracerTargetDist = bestTracerDist
        else
            for _, d in pairs(ESPData) do d.Info.Enabled=false d.Highlight.Enabled=false d.Box.Visible=false end
            tracerTarget = nil
        end
    end

    accumText = accumText + dt
    if accumText >= UPDATE_TEXT then
        accumText = 0
        if S.ESP then
            local camPos = Camera and Camera.CFrame.Position or Vector3.zero
            for plr, d in pairs(ESPData) do
                if d.Info.Enabled then
                    local cd = getCharData(plr)
                    local root = cd and cd.root
                    if root then
                        local distance = (root.Position - camPos).Magnitude
                        d.Name.Visible = S.Name
                        d.Name.Text = plr.Name
                        d.Dist.Visible = S.Distance
                        d.Dist.Text = string.format("%d m", math.floor(distance))
                    end
                end
            end
        end
    end

    accumHP = accumHP + dt
    if accumHP >= UPDATE_HP then
        accumHP = 0
        if S.ESP then
            local camPos = Camera and Camera.CFrame.Position or Vector3.zero
            for plr, d in pairs(ESPData) do
                if d.Info.Enabled then
                    local cd = getCharData(plr)
                    local hum = cd and cd.hum
                    local root = cd and cd.root
                    if hum and root then
                        if S.Health then
                            d.HPBack.Visible = true
                            local ratio = math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
                            d.HPFill.Size = UDim2.fromScale(ratio,1)
                            d.HPFill.BackgroundColor3 = ratio>0.5 and Color3.fromRGB(60,255,100) or ratio>0.25 and Color3.fromRGB(255,200,60) or Color3.fromRGB(255,60,60)
                        else d.HPBack.Visible = false end
                        if S.Highlight then
                            local distance = (root.Position - camPos).Magnitude
                            local t = math.clamp(distance/S.MaxDistance,0,1)
                            local idx = math.clamp(math.floor(t * #HL_COLORS) + 1, 1, #HL_COLORS)
                            d.Highlight.FillColor = HL_COLORS[idx]
                        end
                    end
                end
            end
        end
    end
end))

--// ---------------- SPEED/JUMP BOOST + NOCLIP ----------------
local noclipCache = {}
local noclipApplied = false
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
bind(LP.CharacterRemoving:Connect(function()
    noclipCache = {}
    noclipApplied = false
end))
bind(RunService.Stepped:Connect(function()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if S.SpeedBoost then
        if hum.WalkSpeed ~= S.SpeedValue then hum.WalkSpeed = S.SpeedValue end
    end
    if S.JumpBoost then
        if not hum.UseJumpPower then hum.UseJumpPower = true end
        if hum.JumpPower ~= S.JumpValue then hum.JumpPower = S.JumpValue end
    end
    if S.NoClip and not noclipApplied then
        setNoClip(true); noclipApplied = true
    elseif not S.NoClip and noclipApplied then
        setNoClip(false); noclipApplied = false
    end
end))

--// ---------------- PAGE ANIMATION ----------------
local function animatePageIn()
    Content.CanvasPosition = Vector2.new(0, 0)
    local i = 0
    for _, el in ipairs(Content:GetChildren()) do
        if el:IsA("GuiObject") then
            i = i + 1
            local oldTrans = el.BackgroundTransparency
            if oldTrans < 1 then
                el.BackgroundTransparency = 1
                bindTask(task.delay((i-1) * 0.02, function()
                    if el and el.Parent then Play(el, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = oldTrans }) end
                end))
            end
        end
    end
end

--// ---------------- FRIEND PAGE ----------------
local function FriendPage()
    Clear(); Title.Text = L("title_friends"); Back.Visible = true
    Section(L("sec_friends"))
    Info(L("friends_add_hint"))
    Info(L("friends_saved") .. (StorageBackend or "none"))
    local addBox = Create("TextBox", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Sec, Text="", PlaceholderText="Nickname", TextColor3=T.Text, PlaceholderColor3=Color3.fromRGB(150,150,150), TextSize=12, Font=Enum.Font.GothamMedium, ClearTextOnFocus=false, Parent=Content })
    Corner(addBox, UDim.new(0,6))
    Button(L("friends_add"), function()
        local name = addBox.Text
        if name and #name > 0 then
            local norm = NormalizeName(name)
            local exists = false
            for fname, _ in pairs(Friends) do if NormalizeName(fname) == norm then exists = true break end end
            if not exists then
                Friends[name] = true
                SaveFriends()
                addBox.Text = ""
            else addBox.Text = L("friends_exists") end
            FriendPage()
        end
    end)
    Section(L("friends_list"))
    local any = false
    for name, _ in pairs(Friends) do
        any = true
        local row = Create("Frame", { Size=UDim2.new(1,0,0,32), BackgroundColor3=T.Sec, Parent=Content })
        Corner(row, UDim.new(0,6))
        local lbl = Create("TextLabel", { Size=UDim2.new(1,-50,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=name, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=row })
        local rem = Create("TextButton", { Size=UDim2.fromOffset(40,22), Position=UDim2.new(1,-50,0.5,-11), BackgroundColor3=Color3.fromRGB(255,60,60), Text="X", TextColor3=Color3.fromRGB(255,255,255), TextSize=11, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row })
        Corner(rem, UDim.new(0,4))
        rem.MouseButton1Click:Connect(function()
            Friends[name] = nil; SaveFriends(); FriendPage()
        end)
    end
    if not any then
        Create("TextLabel", { Size=UDim2.new(1,0,0,20), BackgroundTransparency=1, Text=L("friends_empty"), TextColor3=Color3.fromRGB(150,150,150), TextSize=12, Font=Enum.Font.Gotham, Parent=Content })
    end
    animatePageIn()
end

--// ---------------- PAGES ----------------
local MainPage, AimPage, ESPPage, VisualsPage, FlyPage, MiscPage, SettingsPage

MainPage = function()
    Clear(); Title.Text = "AD v6.2"; Back.Visible = false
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

AimPage = function()
    Clear(); Title.Text = L("title_aim"); Back.Visible = true
    Info(L("aim_info")); Section(L("sec_aim_main"))
    Toggle(L("aim_enable"), S.Aim, function(v) S.Aim=v FOV.Visible=v and (not S.HoldToAim) if not v then LockedTarget=nil end end)
    Toggle(L("aim_hold"), S.HoldToAim, function(v) S.HoldToAim=v FOV.Visible=S.Aim and (not S.HoldToAim) end)
    Toggle(L("aim_sticky"), S.StickyTarget, function(v) S.StickyTarget=v end)
    Toggle(L("aim_wallcheck"), S.WallCheck, function(v) S.WallCheck=v VisCache = {} end)
    Toggle(L("aim_rotate_char"), S.RotateCharacter, function(v) S.RotateCharacter=v end)
    Toggle(L("aim_flick"), S.FlickRelease, function(v) S.FlickRelease=v end)
    Toggle(L("aim_auto"), S.AutoShoot, function(v) S.AutoShoot=v end)
    Toggle(L("aim_instant"), S.InstantSnap, function(v) S.InstantSnap=v end)
    Info(L("aim_flick_info"))
    Section(L("sec_aim_params"))
    Number(L("aim_range"), S.AimRange, 10, 1000, function(v) S.AimRange=v end)
    Number(L("aim_fov"), S.AimFOV, 20, 1000, function(v) S.AimFOV=v UpdateFOV() end)
    Slider(L("aim_speed"), math.floor(S.AimSmooth*100), 0, 100, function(v) S.AimSmooth=math.clamp(v/100,0.01,1) end)
    Number(L("aim_body_smooth"), S.CharSmooth, 0.05, 1, function(v) S.CharSmooth=v end)
    Number(L("aim_prediction"), S.Prediction, 0, 0.5, function(v) S.Prediction=v end)
    Segmented(L("aim_part"), {
        { label = L("aim_part_head"), value = "Head" },
        { label = L("aim_part_torso"), value = "Torso" },
    }, S.TargetPart, function(v) S.TargetPart = v end)
    animatePageIn()
end

ESPPage = function()
    Clear(); Title.Text = L("title_esp"); Back.Visible = true
    Section(L("sec_esp_show"))
    Toggle(L("esp_enable"), S.ESP, function(v) S.ESP=v end)
    Toggle(L("esp_box"), S.Box, function(v) S.Box=v end)
    Toggle(L("esp_highlight"), S.Highlight, function(v) S.Highlight=v end)
    Toggle(L("esp_name"), S.Name, function(v) S.Name=v end)
    Toggle(L("esp_health"), S.Health, function(v) S.Health=v end)
    Toggle(L("esp_distance"), S.Distance, function(v) S.Distance=v end)
    Toggle(L("esp_tracer"), S.Tracer, function(v) S.Tracer=v end)
    Section(L("sec_esp_params"))
    Number(L("esp_max_dist"), S.MaxDistance, 50, 2000, function(v)
        S.MaxDistance = v
        for _,d in pairs(ESPData) do d.Info.MaxDistance = v end
    end)
    animatePageIn()
end

VisualsPage = function()
    Clear(); Title.Text = L("title_visuals"); Back.Visible = true
    Section(L("sec_visuals"))
    Toggle(L("visual_fps"), S.ShowFPS, function(v) S.ShowFPS=v fpsLabel.Visible=v end)
    Toggle(L("visual_ping"), S.ShowPing, function(v) S.ShowPing=v pingLabel.Visible=v end)
    Toggle(L("visual_watermark"), S.ShowWatermark, function(v) S.ShowWatermark=v watermarkLabel.Visible=v end)
    animatePageIn()
end

FlyPage = function()
    Clear(); Title.Text = L("title_fly"); Back.Visible = true
    Section(L("sec_fly"))
    Toggle(L("fly_enable"), S.FlyEnabled, function(v) S.FlyEnabled=v if v then startFly() else stopFly() end end)
    Slider(L("fly_speed"), S.FlySpeed, 10, 300, function(v) S.FlySpeed=v end)
    Info(L("friends_fly_info"))
    animatePageIn()
end

MiscPage = function()
    Clear(); Title.Text = L("title_misc"); Back.Visible = true
    Section(L("sec_speed"))
    Toggle(L("misc_speed_boost"), S.SpeedBoost, function(v) S.SpeedBoost=v end)
    Number(L("misc_speed_value"), S.SpeedValue, 16, 500, function(v) S.SpeedValue=v end)
    Section(L("sec_jump"))
    Toggle(L("misc_jump_boost"), S.JumpBoost, function(v) S.JumpBoost=v end)
    Number(L("misc_jump_value"), S.JumpValue, 50, 1000, function(v) S.JumpValue=v end)
    Section(L("sec_noclip"))
    Toggle(L("misc_noclip"), S.NoClip, function(v) S.NoClip = v end)
    Info(L("misc_noclip_info"))
    Section(L("sec_light"))
    Toggle(L("misc_bright"), S.BrightBoost, function(v) S.BrightBoost = v applyLighting() end)
    Number(L("misc_bright_value"), S.BrightValue, 0, 5, function(v) S.BrightValue = v if S.BrightBoost then applyLighting() end end)
    Number(L("misc_level_value"), S.LevelValue, 0, 255, function(v) S.LevelValue = v if S.BrightBoost then applyLighting() end end)
    Info(L("misc_light_info"))
    animatePageIn()
end

SettingsPage = function()
    Clear(); Title.Text = L("title_settings"); Back.Visible = true
    Section(L("set_lang_label")); LanguageSelector()
    Section(L("set_theme_label")); ThemeSelector()
    Section(L("sec_settings"))
    Info(L("set_info"))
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
Back.MouseButton1Click:Connect(function() MainPage() end)
Close.MouseButton1Click:Connect(function() Main.Visible = false end)
AD.MouseButton1Click:Connect(function()
    if Main.Visible then
        MainScale.Scale = 1
        Play(MainScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Scale = 0.5 })
        bindTask(task.delay(0.2, function() if Main and Main.Parent then Main.Visible = false MainScale.Scale = 1 end end))
    else
        Main.Visible = true
        MainScale.Scale = 0.5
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
        if hum then pcall(function() hum.WalkSpeed = 16 end) end
    end
    if origLighting then
        pcall(function()
            Lighting.Brightness = origLighting.Brightness
            Lighting.Ambient = origLighting.Ambient
            Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        end)
    end
    noclipCache = {}
    disconnectAll()
    stopFly()
    pcall(function() GUI:Destroy() end)
    pcall(function() espFolder:Destroy() end)
end

UpdateFOV()
MainPage()
print("[AD v6.2] loaded | storage:", StorageBackend or "none")
