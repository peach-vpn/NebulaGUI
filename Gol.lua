--==================================================================--
--   AD v6.7.3 — No AutoShoot + Smooth BodyRotate + Clean Core      --
--==================================================================--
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
local Camera = workspace.CurrentCamera
local isPC   = not UIS.TouchEnabled
local active, cleaned = true, false

--// ---------------- STORAGE ----------------
local Friends = {}
local FRIENDS_FILE, CONFIG_FILE, BINDS_FILE = "AD_Friends.txt", "AD_Config_v67.txt", "AD_Binds_v67.txt"
local StorageBackend, fsService = nil, nil

local function initStorage()
    if writefile and readfile and isfile then StorageBackend = "file" return end
    local ok, svc = pcall(function() return game:GetService("FileSystem") end)
    if ok and svc then fsService, StorageBackend = svc, "fs" end
end
local function readStore(path)
    if not StorageBackend then return nil end
    if StorageBackend == "file" then
        if not isfile(path) then return nil end
        local ok, d = pcall(readfile, path)
        return ok and type(d) == "string" and d or nil
    end
    local ok, d = pcall(function() return fsService.read(path) end)
    return ok and type(d) == "string" and d or nil
end
local function writeStore(path, data)
    if not StorageBackend then return end
    if StorageBackend == "file" then pcall(writefile, path, data)
    else pcall(function() fsService.write(path, data) end) end
end
initStorage()

local function normName(n) return n and string.lower(string.gsub(n, "%s+", "")) or nil end
local function loadFriends()
    local data = readStore(FRIENDS_FILE)
    if not data or #data == 0 then return end
    for name in string.gmatch(data, "[^\r\n]+") do
        if #name > 0 then Friends[name] = true end
    end
end
local function saveFriends()
    local list = {}
    for name in pairs(Friends) do table.insert(list, name) end
    writeStore(FRIENDS_FILE, table.concat(list, "\n"))
end
loadFriends()

local function isFriend(plr)
    return plr ~= nil and (Friends[plr.Name] == true or Friends[normName(plr.Name)] == true)
end

--// ---------------- LIFECYCLE ----------------
local conns, tasks = {}, {}
local function bind(c) table.insert(conns, c) return c end
local function bindTask(t) table.insert(tasks, t) return t end
bind(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() Camera = workspace.CurrentCamera end))

--// ---------------- LOCALE & THEMES ----------------
local Locale = {
    EN = {
        title_main="Main", title_aim="AIM", title_esp="ESP", title_visuals="Visuals",
        title_fly="Fly", title_misc="Misc", title_friends="Friends", title_binds="Keybinds (PC)", title_settings="Settings",
        btn_aim="AIM", btn_esp="ESP", btn_visuals="Visuals", btn_fly="Fly", btn_misc="Misc",
        btn_friends="Friends", btn_binds="Keybinds", btn_settings="Settings",
        sec_main="MAIN", sec_settings="SETTINGS", sec_friends="FRIENDS (Ignored by Aim/ESP)",
        sec_binds="PC KEYBINDS (Esc cancel, Del clear)", binds_press="Press key...", binds_none="None",
        aim_info="Smooth aim to selected part. WallCheck filters visible targets.", aim_flick_info="2 fast camera flicks → unlock",
        sec_aim_main="MAIN", aim_enable="Enable AIM", aim_hold="Hold-to-aim", aim_sticky="Sticky Target",
        aim_rotate_char="Rotate Character", aim_wallcheck="WallCheck", aim_flick="Flick-release",
        aim_instant="Instant snap", aim_part="Target part",
        aim_part_head="Head", aim_part_torso="Torso", sec_aim_params="DISTANCE & PARAMS",
        aim_range="Range", aim_fov="FOV", aim_speed="Aim Speed", aim_body_smooth="Body Smooth", aim_prediction="Prediction",
        sec_esp_show="DISPLAY", esp_enable="Enable ESP", esp_box="Box", esp_highlight="Highlight",
        esp_name="Name", esp_health="HP bar", esp_distance="Distance", esp_tracer="Tracer",
        esp_team_color="Team colors", esp_max_fps="Max FPS mode", sec_esp_params="PARAMETERS", esp_max_dist="Max dist",
        sec_visuals="VISUALS", visual_fps="Show FPS", visual_ping="Show Ping", visual_watermark="Watermark",
        sec_fly="FLY", fly_enable="Enable Fly", fly_speed="Fly Speed",
        sec_speed="SPEED", misc_speed_boost="Speed Boost", misc_speed_value="Speed",
        sec_jump="JUMP", misc_jump_boost="Jump Boost", misc_jump_value="Jump",
        sec_noclip="NOCLIP", misc_noclip="NoClip", misc_noclip_info="Pass through walls.",
        sec_afk="ANTI-AFK", misc_afk="Anti-AFK", misc_afk_info="Prevents idle kick.",
        sec_light="LIGHTING", misc_bright="FullBright", misc_bright_value="Brightness",
        misc_level_value="Ambient", misc_light_info="Locks brightness & day time.",
        set_lang_label="Language", set_lang_en="EN", set_lang_ru="RU",
        set_theme_label="Theme", set_autosave="Auto-save", set_info="Hide UI: RightShift or double-tap AD.",
        friends_add="Add by nickname", friends_server="ON SERVER", friends_list="SAVED",
        friends_empty="Empty.", friends_search="Search...", friends_saved="Storage: ",
        friends_fly_info="Joystick moves; look up + forward = climb.", spectate_stop="Stop spectate (",
    },
    RU = {
        title_main="Главное", title_aim="АИМ", title_esp="ESP", title_visuals="Визуалы",
        title_fly="Полёт", title_misc="Разное", title_friends="Друзья", title_binds="Бинды (ПК)", title_settings="Настройки",
        btn_aim="АИМ", btn_esp="ESP", btn_visuals="Визуалы", btn_fly="Полёт", btn_misc="Разное",
        btn_friends="Друзья", btn_binds="Бинды", btn_settings="Настройки",
        sec_main="ГЛАВНОЕ", sec_settings="НАСТРОЙКИ", sec_friends="ДРУЗЬЯ (Игнор в АИМ и ESP)",
        sec_binds="БИНДЫ ПК (Esc — отмена, Del — сброс)", binds_press="Клавиша...", binds_none="Нет",
        aim_info="Плавная доводка на выбранную часть. WallCheck — только видимых.", aim_flick_info="2 резких рывка → сброс цели",
        sec_aim_main="ОСНОВНОЕ", aim_enable="Включить АИМ", aim_hold="Hold-to-aim", aim_sticky="Sticky",
        aim_rotate_char="Поворот тела", aim_wallcheck="WallCheck", aim_flick="Flick-release",
        aim_instant="Instant snap", aim_part="Часть тела",
        aim_part_head="Голова", aim_part_torso="Торс", sec_aim_params="ДИСТАНЦИЯ И ПАРАМЕТРЫ",
        aim_range="Range", aim_fov="FOV", aim_speed="Скорость", aim_body_smooth="Body Smooth", aim_prediction="Prediction",
        sec_esp_show="ОТОБРАЖЕНИЕ", esp_enable="Включить ESP", esp_box="Бокс", esp_highlight="Highlight",
        esp_name="Имя", esp_health="HP", esp_distance="Дистанция", esp_tracer="Tracer",
        esp_team_color="Цвет команды", esp_max_fps="Max FPS режим", sec_esp_params="ПАРАМЕТРЫ", esp_max_dist="Max dist",
        sec_visuals="ВИЗУАЛЫ", visual_fps="FPS", visual_ping="Ping", visual_watermark="Водяной знак",
        sec_fly="ПОЛЁТ", fly_enable="Включить полёт", fly_speed="Скорость полёта",
        sec_speed="СКОРОСТЬ", misc_speed_boost="Буст скорости", misc_speed_value="Скорость",
        sec_jump="ПРЫЖОК", misc_jump_boost="Буст прыжка", misc_jump_value="Прыжок",
        sec_noclip="NOCLIP", misc_noclip="NoClip", misc_noclip_info="Проход сквозь стены.",
        sec_afk="АНТИ-АФК", misc_afk="Анти-АФК", misc_afk_info="Защита от кика за AFK.",
        sec_light="ОСВЕЩЕНИЕ", misc_bright="FullBright", misc_bright_value="Яркость",
        misc_level_value="Ambient", misc_light_info="Удерживает яркость и день.",
        set_lang_label="Язык", set_lang_en="EN", set_lang_ru="RU",
        set_theme_label="Тема", set_autosave="Автосохранение", set_info="Скрыть UI: RightShift или двойной тап по AD.",
        friends_add="Добавить по нику", friends_server="НА СЕРВЕРЕ", friends_list="СОХРАНЁННЫЕ",
        friends_empty="Пусто.", friends_search="Поиск...", friends_saved="Хранение: ",
        friends_fly_info="Джойстик задаёт направление; вверх + вперёд = подъём.", spectate_stop="Вернуть камеру (",
    },
}

local Themes = {
    Purple  = { Accent=Color3.fromRGB(135,80,255),  Accent2=Color3.fromRGB(180,130,255), Bg=Color3.fromRGB(14,14,20),  Sec=Color3.fromRGB(23,23,31), Text=Color3.fromRGB(230,230,235) },
    Ocean   = { Accent=Color3.fromRGB(0,170,255),   Accent2=Color3.fromRGB(90,200,255),  Bg=Color3.fromRGB(10,16,24),  Sec=Color3.fromRGB(18,26,36), Text=Color3.fromRGB(225,240,250) },
    Crimson = { Accent=Color3.fromRGB(255,60,90),   Accent2=Color3.fromRGB(255,120,140), Bg=Color3.fromRGB(22,12,16),  Sec=Color3.fromRGB(32,18,22), Text=Color3.fromRGB(250,225,230) },
}

--// ---------------- SETTINGS + CONFIG + KEYBINDS ----------------
local S = {
    Aim=false, AimRange=550, AimFOV=80, AimSmooth=0.45, CharSmooth=0.35,
    RotateCharacter=true, WallCheck=true, StickyTarget=true, Prediction=0.14,
    HoldToAim=false, FlickRelease=true, InstantSnap=false, TargetPart="Head",
    ShowFPS=false, ShowPing=false, ShowWatermark=false,
    FlyEnabled=false, FlySpeed=70,
    NoClip=false, AntiAFK=false, SpeedBoost=false, SpeedValue=80, JumpBoost=false, JumpValue=100,
    ESP=false, Box=true, Highlight=false, Name=true, Health=true, Distance=false, Tracer=false,
    TeamColorESP=false, MaxFPSMode=true, MaxDistance=450,
    BrightBoost=false, BrightValue=2, LevelValue=160,
    AutoSave=true, Lang="RU", Theme="Purple",
}

local Keybinds = {
    Aim=nil, ESP=nil, FlyEnabled=nil, SpeedBoost=nil, JumpBoost=nil, NoClip=nil, AntiAFK=nil, BrightBoost=nil,
}
local BindableFeatures = {
    { key="Aim", labelKey="aim_enable" }, { key="ESP", labelKey="esp_enable" },
    { key="FlyEnabled", labelKey="fly_enable" }, { key="SpeedBoost", labelKey="misc_speed_boost" },
    { key="JumpBoost", labelKey="misc_jump_boost" }, { key="NoClip", labelKey="misc_noclip" },
    { key="AntiAFK", labelKey="misc_afk" }, { key="BrightBoost", labelKey="misc_bright" },
}

local function saveBinds()
    if not isPC or not S.AutoSave or not StorageBackend then return end
    local lines = {}
    for feat, kcName in pairs(Keybinds) do
        if type(kcName) == "string" and #kcName > 0 then table.insert(lines, feat .. "=" .. kcName) end
    end
    writeStore(BINDS_FILE, table.concat(lines, "\n"))
end
local function loadBinds()
    if not isPC then return end
    local raw = readStore(BINDS_FILE)
    if not raw or #raw == 0 then return end
    for line in string.gmatch(raw, "[^\r\n]+") do
        local feat, kcName = string.match(line, "^([%w_]+)=([%w_]+)$")
        if feat and kcName and Keybinds[feat] ~= nil then
            local ok, kc = pcall(function() return Enum.KeyCode[kcName] end)
            if ok and typeof(kc) == "EnumItem" then Keybinds[feat] = kc.Name end
        end
    end
end
local function saveConfig()
    if not S.AutoSave or not StorageBackend then return end
    local parts = {}
    for k, v in pairs(S) do
        if type(v) == "boolean" then table.insert(parts, k .. "=" .. (v and "1" or "0"))
        elseif type(v) == "number" then table.insert(parts, k .. "=" .. tostring(v))
        elseif type(v) == "string" then table.insert(parts, k .. "=" .. string.gsub(v, "[\r\n=]", "")) end
    end
    writeStore(CONFIG_FILE, table.concat(parts, "\n"))
    saveBinds()
end
local function loadConfig()
    local raw = readStore(CONFIG_FILE)
    if not raw or #raw == 0 then return end
    for line in string.gmatch(raw, "[^\r\n]+") do
        local k, val = string.match(line, "^([%w_]+)=(.+)$")
        if k and S[k] ~= nil then
            local cur = S[k]
            if type(cur) == "boolean" then S[k] = (val == "1")
            elseif type(cur) == "number" then
                local n = tonumber(val)
                if n and n == n and n ~= math.huge and n ~= -math.huge then S[k] = n end
            elseif type(cur) == "string" then S[k] = val end
        end
    end
    if not Themes[S.Theme] then S.Theme = "Purple" end
    if not Locale[S.Lang] then S.Lang = "RU" end
    S.TargetPart = (S.TargetPart == "Torso") and "Torso" or "Head"
end
loadConfig(); loadBinds()

local function L(k) return (Locale[S.Lang] or Locale.EN)[k] or k end
local T = Themes[S.Theme]
local themedElements, updateFOVVisual = {}, nil

local function reg(el, field, kind, getter)
    if el and field and kind then table.insert(themedElements, { el=el, field=field, kind=kind, getter=getter }) end
end
local function compactThemes(paint)
    local valid = {}
    for _, item in ipairs(themedElements) do
        if item.el and item.el.Parent then
            table.insert(valid, item)
            if paint then
                if item.kind == "SwitchDynamic" and item.getter then
                    item.el[item.field] = item.getter() and T.Accent or Color3.fromRGB(50,50,60)
                elseif T[item.kind] then
                    item.el[item.field] = T[item.kind]
                end
            end
        end
    end
    themedElements = valid
end
local function applyTheme()
    T = Themes[S.Theme] or Themes.Purple
    compactThemes(true)
    if updateFOVVisual then updateFOVVisual(nil, true) end
end

--// ---------------- GUI & BUILDERS ----------------
local function guiParent()
    if gethui then local ok, h = pcall(gethui) if ok and h then return h end end
    return CoreGui or LP:WaitForChild("PlayerGui")
end
local PARENT = guiParent()
local old = PARENT:FindFirstChild("AD_GUI_v67")
if old then old:Destroy() end

local function Create(class, props)
    local o = Instance.new(class)
    local p = props.Parent
    for k, v in pairs(props) do if k ~= "Parent" then o[k] = v end end
    o.Parent = p
    return o
end
local Corner = function(p, r) return Create("UICorner", { CornerRadius=r or UDim.new(0,8), Parent=p }) end
local Stroke = function(p, c, th, tr) return Create("UIStroke", { Color=c or T.Accent, Thickness=th or 1, Transparency=tr or 0, Parent=p }) end
local Play = function(o, info, pr) TweenService:Create(o, info, pr):Play() end

local GUI = Create("ScreenGui", { Name="AD_GUI_v67", ResetOnSpawn=false, IgnoreGuiInset=true, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=PARENT })
local AD = Create("TextButton", { Size=UDim2.fromOffset(52,52), Position=UDim2.new(0,15,0.5,-26), BackgroundColor3=T.Bg, Text="AD", TextColor3=T.Accent, TextSize=17, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=GUI })
Corner(AD, UDim.new(1,0)); local ADStroke = Stroke(AD, T.Accent, 2)

local Main = Create("Frame", { Size=UDim2.fromOffset(320,370), Position=UDim2.new(0.5,-160,0.5,-185), BackgroundColor3=T.Bg, Visible=false, ClipsDescendants=true, Parent=GUI })
Corner(Main, UDim.new(0,12)); local MainStroke = Stroke(Main, T.Accent, 1.5, 0.3); local MainScale = Create("UIScale", { Scale=1, Parent=Main })

local Header = Create("Frame", { Size=UDim2.new(1,0,0,40), BackgroundColor3=T.Sec, Parent=Main })
Corner(Header, UDim.new(0,12))
local Title = Create("TextLabel", { Size=UDim2.new(1,-80,1,0), Position=UDim2.fromOffset(12,0), BackgroundTransparency=1, Text="AD v6.7.3", TextColor3=T.Accent, TextSize=16, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=Header })
local Back = Create("TextButton", { Size=UDim2.fromOffset(30,26), Position=UDim2.new(1,-68,0,7), BackgroundColor3=T.Bg, Text="‹", TextColor3=T.Text, TextSize=20, Font=Enum.Font.GothamBold, Visible=false, AutoButtonColor=false, Parent=Header })
local Close = Create("TextButton", { Size=UDim2.fromOffset(30,26), Position=UDim2.new(1,-36,0,7), BackgroundColor3=T.Bg, Text="×", TextColor3=T.Text, TextSize=18, Font=Enum.Font.Gotham, AutoButtonColor=false, Parent=Header })
Corner(Back, UDim.new(0,6)); Corner(Close, UDim.new(0,6))

local Content = Create("ScrollingFrame", {
    Size=UDim2.new(1,-10,1,-50), Position=UDim2.fromOffset(5,45), BackgroundTransparency=1, BorderSizePixel=0,
    ScrollBarThickness=2, ScrollBarImageColor3=T.Accent, ScrollingDirection=Enum.ScrollingDirection.Y,
    AutomaticCanvasSize=Enum.AutomaticSize.Y, CanvasSize=UDim2.new(), ElasticBehavior=Enum.ElasticBehavior.Always, Parent=Main
})
Create("UIPadding", { PaddingLeft=UDim.new(0,3), PaddingRight=UDim.new(0,3), PaddingBottom=UDim.new(0,10), Parent=Content })
Create("UIListLayout", { Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder, Parent=Content })

reg(AD,"BackgroundColor3","Bg"); reg(AD,"TextColor3","Accent"); reg(ADStroke,"Color","Accent")
reg(Main,"BackgroundColor3","Bg"); reg(MainStroke,"Color","Accent"); reg(Header,"BackgroundColor3","Sec")
reg(Title,"TextColor3","Accent"); reg(Back,"BackgroundColor3","Bg"); reg(Back,"TextColor3","Text")
reg(Close,"BackgroundColor3","Bg"); reg(Close,"TextColor3","Text"); reg(Content,"ScrollBarImageColor3","Accent")

local function Clear()
    for _, v in ipairs(Content:GetChildren()) do
        if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then v:Destroy() end
    end
    compactThemes(false)
end
local function Section(txt)
    local s = Create("TextLabel", { Size=UDim2.new(1,0,0,22), BackgroundTransparency=1, Text=txt, TextColor3=T.Accent2, TextSize=12, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=Content })
    reg(s, "TextColor3", "Accent2"); return s
end
local function Info(txt)
    local i = Create("TextLabel", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Sec, Text=txt, TextWrapped=true, TextColor3=T.Accent2, TextSize=10, Font=Enum.Font.Gotham, AutomaticSize=Enum.AutomaticSize.Y, Parent=Content })
    Create("UIPadding", { PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6), PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4), Parent=i })
    reg(i, "BackgroundColor3", "Sec"); reg(i, "TextColor3", "Accent2"); return i
end
local function Button(txt, cb)
    local b = Create("TextButton", { Size=UDim2.new(1,0,0,32), BackgroundColor3=T.Sec, Text="", AutoButtonColor=false, Parent=Content })
    Corner(b, UDim.new(0,6))
    local lbl = Create("TextLabel", { Size=UDim2.new(1,-30,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=13, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=b })
    local arr = Create("TextLabel", { Size=UDim2.fromOffset(20,32), Position=UDim2.new(1,-25,0,0), BackgroundTransparency=1, Text="›", TextColor3=T.Accent, TextSize=16, Font=Enum.Font.GothamBold, Parent=b })
    reg(b, "BackgroundColor3", "Sec"); reg(lbl, "TextColor3", "Text"); reg(arr, "TextColor3", "Accent")
    b.MouseButton1Click:Connect(function() if cb then local ok, err = pcall(cb) if not ok then warn(err) end end end)
    return b
end
local function Toggle(txt, initial, cb)
    local st = { v=initial }
    local b = Create("TextButton", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Sec, Text="", AutoButtonColor=false, Parent=Content })
    Corner(b, UDim.new(0,6))
    local lbl = Create("TextLabel", { Size=UDim2.new(1,-50,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=b })
    local sw = Create("Frame", { Size=UDim2.fromOffset(32,16), Position=UDim2.new(1,-40,0.5,-8), BackgroundColor3=Color3.fromRGB(50,50,60), Parent=b })
    Corner(sw, UDim.new(1,0))
    local dot = Create("Frame", { Size=UDim2.fromOffset(12,12), Position=UDim2.fromOffset(2,2), BackgroundColor3=Color3.fromRGB(200,200,210), Parent=sw })
    Corner(dot, UDim.new(1,0))
    reg(b, "BackgroundColor3", "Sec"); reg(lbl, "TextColor3", "Text"); reg(sw, "BackgroundColor3", "SwitchDynamic", function() return st.v end)
    local function apply(inst)
        local col = st.v and T.Accent or Color3.fromRGB(50,50,60)
        local pos = st.v and UDim2.fromOffset(18,2) or UDim2.fromOffset(2,2)
        if inst then sw.BackgroundColor3, dot.Position = col, pos
        else Play(sw, TweenInfo.new(0.14), {BackgroundColor3=col}); Play(dot, TweenInfo.new(0.15), {Position=pos}) end
    end
    apply(true)
    b.MouseButton1Click:Connect(function()
        st.v = not st.v; apply(false)
        if cb then local ok, err = pcall(cb, st.v) if not ok then warn(err) end end
        saveConfig()
    end)
    return b, st
end
local function Number(txt, initial, minV, maxV, cb)
    local lastValid = initial
    local f = Create("Frame", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Sec, Parent=Content })
    Corner(f, UDim.new(0,6))
    local lbl = Create("TextLabel", { Size=UDim2.new(1,-70,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=f })
    local box = Create("TextBox", { Size=UDim2.fromOffset(55,20), Position=UDim2.new(1,-62,0.5,-10), BackgroundColor3=T.Bg, Text=tostring(initial), TextColor3=T.Accent, TextSize=11, Font=Enum.Font.GothamBold, ClearTextOnFocus=false, Parent=f })
    Corner(box, UDim.new(0,4))
    reg(f, "BackgroundColor3", "Sec"); reg(lbl, "TextColor3", "Text"); reg(box, "BackgroundColor3", "Bg"); reg(box, "TextColor3", "Accent")
    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if not n then box.Text = tostring(lastValid) return end
        n = math.clamp(n, minV, maxV); lastValid = n; box.Text = tostring(n)
        if cb then local ok, err = pcall(cb, n) if not ok then warn(err) end end
        saveConfig()
    end)
    return f
end
local function Slider(txt, initial, minV, maxV, cb)
    local frame = Create("Frame", { Size=UDim2.new(1,0,0,44), BackgroundColor3=T.Sec, Parent=Content })
    Corner(frame, UDim.new(0,6))
    local lbl = Create("TextLabel", { Size=UDim2.new(0.6,-10,0,20), Position=UDim2.fromOffset(10,2), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=frame })
    local valLbl = Create("TextLabel", { Size=UDim2.new(0.4,-10,0,20), Position=UDim2.new(0.6,0,0,2), BackgroundTransparency=1, Text="", TextColor3=T.Accent, TextSize=12, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Right, Parent=frame })
    local track = Create("Frame", { Size=UDim2.new(1,-20,0,8), Position=UDim2.fromOffset(10,28), BackgroundColor3=Color3.fromRGB(40,44,54), BorderSizePixel=0, Parent=frame })
    Corner(track, UDim.new(1,0))
    local fill = Create("Frame", { Size=UDim2.new(0,0,1,0), BackgroundColor3=T.Accent, BorderSizePixel=0, Parent=track })
    Corner(fill, UDim.new(1,0))
    local knob = Create("Frame", { Size=UDim2.fromOffset(16,16), AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0,0,0.5,0), BackgroundColor3=Color3.fromRGB(240,244,255), BorderSizePixel=0, ZIndex=2, Parent=track })
    Corner(knob, UDim.new(1,0)); local kStroke = Stroke(knob, T.Accent, 2)
    local hit = Create("TextButton", { Size=UDim2.new(1,0,0,32), Position=UDim2.fromOffset(0,-12), BackgroundTransparency=1, Text="", AutoButtonColor=false, Parent=track })
    reg(frame, "BackgroundColor3", "Sec"); reg(lbl, "TextColor3", "Text"); reg(valLbl, "TextColor3", "Accent"); reg(fill, "BackgroundColor3", "Accent"); reg(kStroke, "Color", "Accent")
    local value, dragging = math.clamp(initial, minV, maxV), false
    local fmt = function(v) return v % 1 == 0 and string.format("%d", v) or string.format("%.2f", v) end
    local function sync()
        local r = (value - minV) / math.max(maxV - minV, 1)
        fill.Size, knob.Position = UDim2.new(r,0,1,0), UDim2.new(r,0,0.5,0)
        valLbl.Text = fmt(value) .. "/" .. fmt(maxV)
    end
    local function setX(x)
        local w = track.AbsoluteSize.X; if w <= 0 then return end
        value = minV + math.clamp((x - track.AbsolutePosition.X) / w, 0, 1) * (maxV - minV)
        sync()
        if cb then local ok, err = pcall(cb, value) if not ok then warn(err) end end
    end
    hit.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true; knob.Size = UDim2.fromOffset(20,20); setX(inp.Position.X)
        end
    end)
    bind(UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then setX(inp.Position.X) end
    end))
    bind(UIS.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false; knob.Size = UDim2.fromOffset(16,16); saveConfig()
        end
    end))
    sync(); return frame
end
local function Segmented(txt, opts, initial, cb)
    local row = Create("Frame", { Size=UDim2.new(1,0,0,32), BackgroundColor3=T.Sec, Parent=Content })
    Corner(row, UDim.new(0,6))
    local hasLbl = txt and #txt > 0
    local sx, aw = hasLbl and 0.45 or 0.02, hasLbl and 0.53 or 0.96
    if hasLbl then
        local lbl = Create("TextLabel", { Size=UDim2.new(0.43,-10,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=txt, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=row })
        reg(lbl, "TextColor3", "Text")
    end
    reg(row, "BackgroundColor3", "Sec")
    local cur, btns, n = initial, {}, #opts
    for i, opt in ipairs(opts) do
        local bw = (aw - 0.02*(n-1)) / n
        local b = Create("TextButton", { Size=UDim2.new(bw,0,1,-6), Position=UDim2.new(sx+(i-1)*(bw+0.02),0,0,3), BackgroundColor3=(opt.value==cur) and T.Accent or Color3.fromRGB(35,38,46), Text=opt.label, TextColor3=Color3.fromRGB(240,240,250), TextSize=11, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row })
        Corner(b, UDim.new(0,4)); btns[opt.value] = b
        b.MouseButton1Click:Connect(function()
            cur = opt.value
            for v, btn in pairs(btns) do btn.BackgroundColor3 = (v==cur) and T.Accent or Color3.fromRGB(35,38,46) end
            if cb then local ok, err = pcall(cb, cur) if not ok then warn(err) end end
            saveConfig()
        end)
    end
end

--// ---------------- AIM FOV RING & TRACER ----------------
local FOV = Create("Frame", { AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(160,160), BackgroundTransparency=1, Visible=false, ZIndex=100, Active=false, Parent=GUI })
Corner(FOV, UDim.new(1,0)); local FOVStroke = Stroke(FOV, T.Accent, 1.5, 0.25)
local FOVDot = Create("Frame", { AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(3,3), BackgroundColor3=T.Accent, Parent=FOV })
Corner(FOVDot, UDim.new(1,0))

local fovLockedState = false
updateFOVVisual = function(isLocked, force)
    local state = (isLocked ~= nil) and isLocked or fovLockedState
    if not force and state == fovLockedState then return end
    fovLockedState = state
    if state then
        FOVStroke.Color, FOVStroke.Transparency, FOVStroke.Thickness, FOVDot.BackgroundColor3 = T.Accent2, 0.04, 2, T.Accent2
    else
        FOVStroke.Color, FOVStroke.Transparency, FOVStroke.Thickness, FOVDot.BackgroundColor3 = T.Accent, 0.25, 1.5, T.Accent
    end
end
local function UpdateFOV() FOV.Size = UDim2.fromOffset(S.AimFOV*2, S.AimFOV*2) end

local TracerFrame = Create("Frame", { AnchorPoint=Vector2.new(0.5,1), Position=UDim2.new(0.5,0,1,-60), Size=UDim2.fromOffset(2,0), BackgroundColor3=T.Accent, BorderSizePixel=0, Visible=false, ZIndex=90, Parent=GUI })
reg(TracerFrame, "BackgroundColor3", "Accent")

--// ---------------- ESP SETUP ----------------
local espFolder, ESPData = Create("Folder", { Name="AD_ESP_v67", Parent=PARENT }), {}
local BOX_COLOR, NAME_COLOR, LOCK_COLOR = Color3.fromRGB(255,90,90), Color3.fromRGB(255,240,240), Color3.fromRGB(255,255,255)
local HL_COLORS = { Color3.new(1,1,0.2), Color3.new(1,0.7,0.2), Color3.new(1,0.4,0.2), Color3.new(1,0.2,0.2), Color3.new(0.9,0.1,0.1) }

local function hideEspEntry(d)
    if d.Info.Enabled then d.Info.Enabled = false end
    if d.Highlight.Enabled then d.Highlight.Enabled = false end
    if d.Box.Visible then d.Box.Visible = false end
end
local function removeESP(plr)
    local d = ESPData[plr]; if not d then return end
    for _, obj in pairs(d) do if typeof(obj) == "Instance" then pcall(function() obj:Destroy() end) end end
    ESPData[plr] = nil
end
local function createESP(plr)
    if plr == LP or ESPData[plr] then return end
    local box = Create("BoxHandleAdornment", { Name="ESP_Box", Size=Vector3.new(2,3,1), AlwaysOnTop=true, ZIndex=6, Transparency=0.55, Color3=BOX_COLOR, Visible=false, Parent=espFolder })
    local hl = Create("Highlight", { Name="ESP_HL", FillColor=HL_COLORS[1], FillTransparency=0.7, OutlineColor=Color3.fromRGB(255,255,255), OutlineTransparency=0.4, DepthMode=Enum.HighlightDepthMode.AlwaysOnTop, Enabled=false, Parent=espFolder })
    local bb = Create("BillboardGui", { Name="ESP_Info", Size=UDim2.fromOffset(140,34), StudsOffsetWorldSpace=Vector3.new(0,3.4,0), AlwaysOnTop=true, Enabled=false, MaxDistance=S.MaxDistance, Parent=espFolder })
    local nm = Create("TextLabel", { Size=UDim2.new(1,0,0,16), BackgroundTransparency=1, TextColor3=NAME_COLOR, TextStrokeTransparency=0.4, TextStrokeColor3=Color3.fromRGB(0,0,0), Font=Enum.Font.GothamBold, TextSize=13, Text=plr.Name, Parent=bb })
    local ds = Create("TextLabel", { Size=UDim2.new(1,0,0,12), Position=UDim2.fromOffset(0,16), BackgroundTransparency=1, TextColor3=Color3.fromRGB(200,240,210), TextStrokeTransparency=0.4, TextStrokeColor3=Color3.fromRGB(0,0,0), Font=Enum.Font.Gotham, TextSize=11, Parent=bb })
    local hpBack = Create("Frame", { Size=UDim2.new(0.9,0,0,3), Position=UDim2.new(0.05,0,1,-6), BackgroundColor3=Color3.fromRGB(40,40,50), BorderSizePixel=0, Parent=bb })
    Corner(hpBack, UDim.new(1,0))
    local hpFill = Create("Frame", { Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.fromRGB(60,255,100), BorderSizePixel=0, Parent=hpBack })
    Corner(hpFill, UDim.new(1,0))
    ESPData[plr] = { Box=box, Highlight=hl, Info=bb, Name=nm, Dist=ds, HPBack=hpBack, HPFill=hpFill, _lastDist=0 }
end

--// ---------------- PLAYER, SPECTATE & VISIBILITY ----------------
local CharCache, CachedPlayers, VisCache = {}, {}, {}
local SpectateTarget, onSpectateChanged = nil, nil

local function syncSpectateCam()
    if not Camera then return end
    if SpectateTarget and SpectateTarget.Parent then
        local hum = SpectateTarget.Character and SpectateTarget.Character:FindFirstChildOfClass("Humanoid")
        if hum then Camera.CameraType = Enum.CameraType.Custom; Camera.CameraSubject = hum end
    else
        SpectateTarget = nil
        Camera.CameraType = Enum.CameraType.Custom
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then Camera.CameraSubject = hum end
    end
end
local function stopSpectate() SpectateTarget = nil; syncSpectateCam(); if onSpectateChanged then onSpectateChanged() end end
local function setSpectate(plr)
    if not plr or plr == LP or not plr.Parent or SpectateTarget == plr then stopSpectate() return end
    SpectateTarget = plr; syncSpectateCam(); if onSpectateChanged then onSpectateChanged() end
end

local function populateChar(plr, c)
    if not c or not c.Parent or not c:IsDescendantOf(workspace) then CharCache[plr] = nil return nil end
    local root = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso")
    local head = c:FindFirstChild("Head")
    local torso = c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or head
    local entry = { char=c, root=root, hum=c:FindFirstChildOfClass("Humanoid"), head=head, torso=torso, _t=os.clock() }
    CharCache[plr] = entry
    if SpectateTarget == plr then syncSpectateCam() end
    return entry
end
local function registerPlayer(plr)
    if plr == LP then return end
    table.insert(CachedPlayers, plr)
    createESP(plr)
    populateChar(plr, plr.Character)
    bind(plr.CharacterAdded:Connect(function(c)
        populateChar(plr, c)
        task.delay(0.25, function() if active and plr.Parent and plr.Character == c then populateChar(plr, c) end end)
    end))
    bind(plr.CharacterRemoving:Connect(function() CharCache[plr] = nil end))
end
for _, p in ipairs(Players:GetPlayers()) do registerPlayer(p) end
bind(Players.PlayerAdded:Connect(registerPlayer))
bind(Players.PlayerRemoving:Connect(function(p)
    CharCache[p], VisCache[p] = nil, nil
    for i, cp in ipairs(CachedPlayers) do if cp == p then table.remove(CachedPlayers, i) break end end
    if SpectateTarget == p then stopSpectate() end
    removeESP(p)
end))

local function getCharData(plr)
    local d = CharCache[plr]
    if not d or not d.char or not d.char.Parent then
        return plr and plr.Character and plr.Character.Parent and populateChar(plr, plr.Character) or nil
    end
    if (not d.root or not d.hum or not d.head) and (os.clock() - (d._t or 0)) >= 0.35 then
        return populateChar(plr, d.char)
    end
    return d
end
local function isTargetable(plr, d)
    if not plr or plr == LP or not plr.Parent then return false end
    local data = d or getCharData(plr)
    return data ~= nil and data.hum ~= nil and data.hum.Health > 0
end
local function isEnemy(plr)
    if not plr or plr == LP or isFriend(plr) then return false end
    return not (LP.Team and plr.Team and LP.Team == plr.Team)
end

local rayParams = RaycastParams.new(); rayParams.FilterType = Enum.RaycastFilterType.Exclude
local filterList = { Camera }; if LP.Character then table.insert(filterList, LP.Character) end
bind(LP.CharacterAdded:Connect(function(c)
    filterList = { Camera, c }
    if SpectateTarget then syncSpectateCam() end
end))
local function isVisible(plr, char, part)
    if not S.WallCheck then return true end
    if not char or not Camera or not part then return false end
    local now, c = os.clock(), VisCache[plr]
    if c and (now - c.t) < 0.14 then return c.v end
    filterList[1] = Camera; rayParams.FilterDescendantsInstances = filterList
    local camPos = Camera.CFrame.Position
    local hit = workspace:Raycast(camPos, part.Position - camPos, rayParams)
    local v = (not hit) or hit.Instance:IsDescendantOf(char)
    VisCache[plr] = { t=now, v=v }; return v
end

--// ---------------- AIM & BODY ROTATE ----------------
local LockedTarget, HoldActive, LastTargetSwitch = nil, false, 0
local lastCamDir, flickCount, lastFlickTime, unlockUntil, lastFindTime = nil, 0, 0, 0, 0
local origAutoRotate, autoRotateManaged = nil, false

local function restoreAutoRotate()
    if not autoRotateManaged then return end
    autoRotateManaged = false
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum and origAutoRotate ~= nil then hum.AutoRotate = origAutoRotate end
    origAutoRotate = nil
end

local function getAimPart(d)
    if not d then return nil end
    return S.TargetPart == "Torso" and (d.torso or d.head or d.root) or (d.head or d.torso or d.root)
end
local function findTarget()
    if not Camera then return nil end
    local best, bestScore, camPos = nil, math.huge, Camera.CFrame.Position
    local vp = Camera.ViewportSize; local cx, cy = vp.X * 0.5, vp.Y * 0.5
    local fovSq, rangeSq = S.AimFOV * S.AimFOV, S.AimRange * S.AimRange
    for _, plr in ipairs(CachedPlayers) do
        if isEnemy(plr) then
            local d = getCharData(plr); local part = isTargetable(plr, d) and getAimPart(d)
            if part then
                local off = part.Position - camPos; local rSq = off:Dot(off)
                if rSq <= rangeSq then
                    local sp, onScr = Camera:WorldToViewportPoint(part.Position)
                    if onScr and sp.Z > 0 then
                        local dx, dy = sp.X - cx, sp.Y - cy; local dSq = dx*dx + dy*dy
                        if dSq <= fovSq and isVisible(plr, d.char, part) then
                            local sc = math.sqrt(dSq) + math.sqrt(rSq) * 0.04
                            if sc < bestScore then bestScore, best = sc, plr end
                        end
                    end
                end
            end
        end
    end
    return best
end
local function validTarget(plr)
    if not plr or not isEnemy(plr) or not Camera then return false end
    local d = getCharData(plr); local part = isTargetable(plr, d) and getAimPart(d)
    if not part then return false end
    local off = part.Position - Camera.CFrame.Position
    return off:Dot(off) <= (S.AimRange * S.AimRange) and isVisible(plr, d.char, part)
end
local function updateFlick()
    if not S.FlickRelease or not Camera then return end
    local dir, now = Camera.CFrame.LookVector, os.clock()
    if lastCamDir and math.acos(math.clamp(lastCamDir:Dot(dir), -1, 1)) > math.rad(25) then
        if (now - lastFlickTime) > 1.0 then flickCount = 0 end
        flickCount += 1; lastFlickTime = now
        if flickCount >= 2 then LockedTarget, unlockUntil, flickCount = nil, now + 1.0, 0 end
    elseif (now - lastFlickTime) > 1.0 then flickCount = 0 end
    lastCamDir = dir
end
local function aimApply(dt)
    local en = S.Aim and (not S.HoldToAim or HoldActive)
    if FOV.Visible ~= en then FOV.Visible = en end
    if not (en and Camera) then
        LockedTarget, lastCamDir = nil, nil
        restoreAutoRotate(); updateFOVVisual(false, false)
        return
    end
    if LockedTarget and not validTarget(LockedTarget) then LockedTarget = nil end
    updateFlick()
    local now = os.clock()
    if now < unlockUntil then
        restoreAutoRotate(); updateFOVVisual(false, false)
        return
    end
    if ((not S.StickyTarget) or (not LockedTarget) or (now - LastTargetSwitch) > 0.15) and (now - lastFindTime) >= 0.1 then
        lastFindTime = now
        local nt = findTarget()
        if nt and nt ~= LockedTarget and not (S.StickyTarget and LockedTarget and validTarget(LockedTarget)) then
            LockedTarget, LastTargetSwitch = nt, now
        end
    end
    if LockedTarget then
        local d = getCharData(LockedTarget); local part = isTargetable(LockedTarget, d) and getAimPart(d)
        if not part then
            LockedTarget = nil
            restoreAutoRotate(); updateFOVVisual(false, false)
            return
        end
        updateFOVVisual(true, false)
        local camPos = Camera.CFrame.Position
        local dist = (part.Position - camPos).Magnitude
        local aimPos = S.Prediction > 0 and (part.Position + part.AssemblyLinearVelocity * (S.Prediction * (dist / 500))) or part.Position
        local desiredCam = CFrame.lookAt(camPos, aimPos)
        if S.InstantSnap or S.AimSmooth >= 0.99 then Camera.CFrame = desiredCam
        else Camera.CFrame = Camera.CFrame:Lerp(desiredCam, math.clamp(1 - math.exp(-(S.AimSmooth * 18) * dt), 0, 1)) end

        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if S.RotateCharacter and hrp and hum and hum.Health > 0 then
            if origAutoRotate == nil then origAutoRotate = hum.AutoRotate end
            autoRotateManaged = true
            if hum.AutoRotate then hum.AutoRotate = false end
            local look = Vector3.new(aimPos.X, hrp.Position.Y, aimPos.Z)
            if (look - hrp.Position).Magnitude > 1e-4 then
                local a = math.clamp(1 - math.exp(-(S.CharSmooth * 16) * dt), 0, 1)
                hrp.CFrame = CFrame.new(hrp.Position) * hrp.CFrame.Rotation:Lerp(CFrame.lookAt(hrp.Position, look).Rotation, a)
            end
        else
            restoreAutoRotate()
        end
    else
        restoreAutoRotate()
        updateFOVVisual(false, false)
    end
end

--// ---------------- TRACER & HUD ----------------
local function updateTracer(target)
    if S.MaxFPSMode or not S.Tracer or not S.ESP or not target or not Camera or not isEnemy(target) or not isTargetable(target) then
        if TracerFrame.Visible then TracerFrame.Visible = false end
        return
    end
    local part = getAimPart(getCharData(target))
    if not part then if TracerFrame.Visible then TracerFrame.Visible = false end return end
    local pos, onScr = Camera:WorldToViewportPoint(part.Position)
    if not onScr or pos.Z <= 0 then if TracerFrame.Visible then TracerFrame.Visible = false end return end
    local vp = Camera.ViewportSize
    local ox, oy = vp.X * 0.5, vp.Y - 60
    local dx, dy = pos.X - ox, pos.Y - oy
    local len = math.sqrt(dx*dx + dy*dy)
    if len <= 1 then if TracerFrame.Visible then TracerFrame.Visible = false end return end
    TracerFrame.Size = UDim2.fromOffset(2, len)
    TracerFrame.Position = UDim2.fromOffset(ox, oy)
    TracerFrame.Rotation = math.deg(math.atan2(dy, dx)) + 90
    TracerFrame.Visible = true
end

local fpsLabel = Create("TextLabel", { Size=UDim2.fromOffset(120,20), Position=UDim2.new(0,10,0,10), BackgroundTransparency=1, Text="FPS: --", TextColor3=Color3.fromRGB(0,255,0), TextSize=14, Font=Enum.Font.Code, TextXAlignment=Enum.TextXAlignment.Left, Visible=S.ShowFPS, Parent=GUI })
local pingLabel = Create("TextLabel", { Size=UDim2.fromOffset(120,20), Position=UDim2.new(0,10,0,30), BackgroundTransparency=1, Text="Ping: -- ms", TextColor3=Color3.fromRGB(255,255,0), TextSize=14, Font=Enum.Font.Code, TextXAlignment=Enum.TextXAlignment.Left, Visible=S.ShowPing, Parent=GUI })
local watermarkLabel = Create("TextLabel", { Size=UDim2.fromOffset(200,20), Position=UDim2.new(1,-210,0,10), BackgroundTransparency=1, Text="AD v6.7.3", TextColor3=Color3.fromRGB(200,200,255), TextSize=14, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Right, Visible=S.ShowWatermark, Parent=GUI })

bindTask(task.spawn(function()
    while active and GUI.Parent do
        if not S.ShowFPS then task.wait(0.5)
        else
            local frames, t0 = 0, os.clock()
            while active and S.ShowFPS and (os.clock() - t0) < 1 do RunService.RenderStepped:Wait(); frames += 1 end
            if active and S.ShowFPS then fpsLabel.Text = "FPS: " .. frames end
        end
    end
end))
bindTask(task.spawn(function()
    while active and GUI.Parent do
        if S.ShowPing then
            local ok, p = pcall(function() return LP:GetNetworkPing() end)
            if ok and p then pingLabel.Text = string.format("Ping: %d ms", math.floor(p * 1000)) end
        end
        task.wait(1)
    end
end))

--// ---------------- FLY, ANTI-AFK & LIGHTING ----------------
local flyBV, flyBG, flyVel = nil, nil, Vector3.zero
local function stopFly()
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
    flyVel = Vector3.zero
end
local function startFly()
    stopFly()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    flyBV = Create("BodyVelocity", { MaxForce=Vector3.new(1e5,1e5,1e5), P=6500, Velocity=Vector3.zero, Parent=hrp })
    flyBG = Create("BodyGyro", { MaxTorque=Vector3.new(1e5,1e5,1e5), P=14000, D=240, Parent=hrp })
end
bind(LP.CharacterAdded:Connect(function() if S.FlyEnabled then task.wait(0.25); if active and S.FlyEnabled then startFly() end end end))
bind(LP.CharacterRemoving:Connect(stopFly))

bind(LP.Idled:Connect(function()
    if not active or not S.AntiAFK then return end
    pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.zero) end)
end))

local origLighting = {
    Brightness=Lighting.Brightness, Ambient=Lighting.Ambient, OutdoorAmbient=Lighting.OutdoorAmbient,
    ClockTime=Lighting.ClockTime, FogEnd=Lighting.FogEnd,
}
local lightingGuard = false
local function applyLighting()
    if lightingGuard then return end
    lightingGuard = true
    if S.BrightBoost then
        local a = S.LevelValue / 255; local c = Color3.new(a, a, a)
        if Lighting.Brightness ~= S.BrightValue then Lighting.Brightness = S.BrightValue end
        if Lighting.Ambient ~= c then Lighting.Ambient = c end
        if Lighting.OutdoorAmbient ~= c then Lighting.OutdoorAmbient = c end
        if Lighting.ClockTime ~= 14 then Lighting.ClockTime = 14 end
        if Lighting.FogEnd < 10000 then Lighting.FogEnd = 100000 end
    else
        for k, v in pairs(origLighting) do if Lighting[k] ~= v then Lighting[k] = v end end
    end
    lightingGuard = false
end
bind(Lighting.Changed:Connect(function(prop)
    if active and S.BrightBoost and not lightingGuard and origLighting[prop] ~= nil then applyLighting() end
end))
bindTask(task.spawn(function()
    while active and GUI.Parent do
        if S.BrightBoost then applyLighting() end
        task.wait(0.6)
    end
end))
if S.BrightBoost then applyLighting() end

--// ---------------- REINFORCED MOVEMENT & BINDS ----------------
local noclipCache, noclipApplied = {}, false
local origWS, origJP, origUJP = nil, nil, nil
local speedApplied, jumpApplied = false, false

local function capSpeed(h) if h and origWS == nil and h.WalkSpeed > 0 and math.abs(h.WalkSpeed - S.SpeedValue) > 0.05 then origWS = h.WalkSpeed end end
local function capJump(h) if h then if origJP == nil and math.abs(h.JumpPower - S.JumpValue) > 0.05 then origJP = h.JumpPower end; if origUJP == nil then origUJP = h.UseJumpPower end end end
local function clearSpeed(h) if h and speedApplied then h.WalkSpeed = origWS or 16 end; speedApplied = false end
local function clearJump(h)
    if h and jumpApplied then
        if origUJP ~= nil then h.UseJumpPower = origUJP end
        h.JumpPower = origJP or 50
    end
    jumpApplied = false
end
local function applyNoClipStep(char)
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            if noclipCache[d] == nil then noclipCache[d] = d.CanCollide end
            if d.CanCollide then d.CanCollide = false end
        end
    end
end
local function restoreNoClip(char)
    for part, wasCollide in pairs(noclipCache) do
        if part and part.Parent and (not char or part:IsDescendantOf(char)) then
            part.CanCollide = wasCollide
        end
    end
    table.clear(noclipCache)
end

bind(LP.CharacterRemoving:Connect(function()
    restoreNoClip(nil)
    noclipApplied, speedApplied, jumpApplied, autoRotateManaged = false, false, false, false
    origWS, origJP, origUJP, origAutoRotate = nil, nil, nil, nil
end))

local listeningFeature, onBindChanged = nil, nil
local function setFeatureState(featKey, newState)
    S[featKey] = newState
    local char = LP.Character
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if featKey == "Aim" and not newState then LockedTarget = nil; restoreAutoRotate(); updateFOVVisual(false, false)
    elseif featKey == "FlyEnabled" then if newState then startFly() else stopFly() end
    elseif featKey == "SpeedBoost" then if newState then capSpeed(h) else clearSpeed(h) end
    elseif featKey == "JumpBoost" then if newState then capJump(h) else clearJump(h) end
    elseif featKey == "NoClip" then if not newState then restoreNoClip(char); noclipApplied = false end
    elseif featKey == "BrightBoost" then applyLighting() end
    saveConfig()
end

local uiHidden = false
local function toggleHideAllUI()
    uiHidden = not uiHidden; AD.Visible = not uiHidden
    if uiHidden then Main.Visible = false; HoldActive = false end
end

bind(UIS.InputBegan:Connect(function(inp, proc)
    if isPC and listeningFeature and inp.UserInputType == Enum.UserInputType.Keyboard then
        if inp.KeyCode == Enum.KeyCode.Escape then listeningFeature = nil; if onBindChanged then onBindChanged() end; return
        elseif inp.KeyCode == Enum.KeyCode.Delete or inp.KeyCode == Enum.KeyCode.Backspace then
            Keybinds[listeningFeature] = nil; listeningFeature = nil; saveBinds(); if onBindChanged then onBindChanged() end; return
        elseif inp.KeyCode ~= Enum.KeyCode.Unknown then
            for otherFeat, boundKc in pairs(Keybinds) do
                if otherFeat ~= listeningFeature and boundKc == inp.KeyCode.Name then Keybinds[otherFeat] = nil end
            end
            Keybinds[listeningFeature] = inp.KeyCode.Name; listeningFeature = nil; saveBinds()
            if onBindChanged then onBindChanged() end; return
        end
    end
    if isPC and inp.KeyCode == Enum.KeyCode.RightShift and not proc then toggleHideAllUI() return end
    if isPC and not proc and not listeningFeature and inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode ~= Enum.KeyCode.Unknown then
        for featKey, kcName in pairs(Keybinds) do
            if kcName == inp.KeyCode.Name then setFeatureState(featKey, not S[featKey]) break end
        end
    end
    if not proc and S.HoldToAim and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) then HoldActive = true end
end))
bind(UIS.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then HoldActive = false end
end))

--// ---------------- LOOPS ----------------
local accumText, accumHP = 0, 0
local espIndex, nearestEnemy, espCleared = 1, nil, false
local HL_MAX_SQ = 250 * 250

bind(RunService.RenderStepped:Connect(function(dt)
    local cdt = math.min(dt, 0.05)
    aimApply(cdt)
    if SpectateTarget then syncSpectateCam() end

    local tt = (LockedTarget and isTargetable(LockedTarget)) and LockedTarget or nearestEnemy
    if not S.MaxFPSMode and S.Tracer and S.ESP and tt then updateTracer(tt)
    elseif TracerFrame.Visible then TracerFrame.Visible = false end

    if S.ESP then
        espCleared = false
        if nearestEnemy then
            local td = ESPData[nearestEnemy]
            if not td or not td.Info.Enabled or not isEnemy(nearestEnemy) or not isTargetable(nearestEnemy) then nearestEnemy = nil end
        end
        local total = #CachedPlayers
        if total > 0 and Camera then
            local camPos, maxSq = Camera.CFrame.Position, S.MaxDistance * S.MaxDistance
            for _ = 1, math.min(3, total) do
                if espIndex > total then espIndex = 1 end
                local plr = CachedPlayers[espIndex]; espIndex += 1
                local d = plr and ESPData[plr]
                if d then
                    local cd = getCharData(plr); local root, char = cd and cd.root, cd and cd.char
                    if not isEnemy(plr) or not isTargetable(plr, cd) or not root or not char then
                        hideEspEntry(d); if nearestEnemy == plr then nearestEnemy = nil end
                    else
                        local off = root.Position - camPos; local dSq = off:Dot(off)
                        if dSq > maxSq then
                            hideEspEntry(d); if nearestEnemy == plr then nearestEnemy = nil end
                        else
                            local dist = math.sqrt(dSq); d._lastDist = dist
                            local useHL = (not S.MaxFPSMode) and S.Highlight and dSq <= HL_MAX_SQ
                            if d.Highlight.Enabled ~= useHL then d.Highlight.Enabled = useHL end
                            local hlAd = useHL and char or nil
                            if d.Highlight.Adornee ~= hlAd then d.Highlight.Adornee = hlAd end
                            if d.Box.Visible ~= S.Box then d.Box.Visible = S.Box end
                            local boxAd = S.Box and root or nil
                            if d.Box.Adornee ~= boxAd then d.Box.Adornee = boxAd end
                            if not d.Info.Enabled then d.Info.Enabled = true end
                            local infoAd = cd.head or root
                            if d.Info.Adornee ~= infoAd then d.Info.Adornee = infoAd end
                            local isLocked = (LockedTarget == plr)
                            local col = isLocked and LOCK_COLOR or (S.TeamColorESP and plr.TeamColor and plr.TeamColor.Color or BOX_COLOR)
                            d.Box.Color3 = col
                            d.Name.TextColor3 = isLocked and LOCK_COLOR or (S.TeamColorESP and plr.TeamColor and plr.TeamColor.Color or NAME_COLOR)
                            if (not S.MaxFPSMode) and S.Tracer and (not nearestEnemy or not ESPData[nearestEnemy] or not ESPData[nearestEnemy].Info.Enabled or dist < (ESPData[nearestEnemy]._lastDist or math.huge)) then
                                nearestEnemy = plr
                            end
                        end
                    end
                end
            end
        end
    elseif not espCleared then
        espCleared = true
        for _, d in pairs(ESPData) do hideEspEntry(d) end
        nearestEnemy = nil
    end

    accumText += cdt
    if accumText >= 0.1 and S.ESP then
        accumText = 0
        for plr, d in pairs(ESPData) do
            if d.Info.Enabled then
                if d.Name.Visible ~= S.Name then d.Name.Visible = S.Name end
                if S.Name then d.Name.Text = (LockedTarget == plr) and ("[" .. plr.Name .. "]") or plr.Name end
                if d.Dist.Visible ~= S.Distance then d.Dist.Visible = S.Distance end
                if S.Distance then d.Dist.Text = string.format("%d m", math.floor(d._lastDist or 0)) end
            end
        end
    end

    accumHP += cdt
    if accumHP >= 0.2 and S.ESP then
        accumHP = 0
        local maxD = math.max(S.MaxDistance, 1)
        for plr, d in pairs(ESPData) do
            if d.Info.Enabled then
                local cd = getCharData(plr); local hum = cd and cd.hum
                if hum then
                    if S.Health then
                        if not d.HPBack.Visible then d.HPBack.Visible = true end
                        local r = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        d.HPFill.Size = UDim2.fromScale(r, 1)
                        d.HPFill.BackgroundColor3 = r > 0.5 and Color3.fromRGB(60,255,100) or r > 0.25 and Color3.fromRGB(255,200,60) or Color3.fromRGB(255,60,60)
                    elseif d.HPBack.Visible then d.HPBack.Visible = false end
                    if d.Highlight.Enabled then
                        local idx = math.clamp(math.floor(math.clamp((d._lastDist or 0) / maxD, 0, 1) * #HL_COLORS) + 1, 1, #HL_COLORS)
                        d.Highlight.FillColor = HL_COLORS[idx]
                    end
                end
            end
        end
    end
end))

bind(RunService.Heartbeat:Connect(function(dt)
    local cdt = math.min(dt, 0.05)
    if S.FlyEnabled then
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hrp and hum and Camera then
            if not flyBV or not flyBG or flyBV.Parent ~= hrp then startFly() end
            if flyBV and flyBG and flyBV.Parent == hrp then
                local move, look = hum.MoveDirection, Camera.CFrame.LookVector; local tv = Vector3.zero
                if move.Magnitude > 0.05 then
                    tv = move.Unit * S.FlySpeed
                    local flat = Vector3.new(look.X, 0, look.Z)
                    if flat.Magnitude > 0.01 then
                        local dot = move:Dot(flat.Unit)
                        if dot > 0.1 then tv += Vector3.new(0, look.Y * S.FlySpeed * dot, 0) end
                    end
                end
                flyVel = flyVel:Lerp(tv, math.clamp(1 - math.exp(-15 * cdt), 0, 1))
                flyBV.Velocity, flyBG.CFrame = flyVel, Camera.CFrame
            end
        end
    elseif flyBV or flyBG then stopFly() end
end))

bind(RunService.Stepped:Connect(function()
    local char = LP.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if S.SpeedBoost then
            capSpeed(hum); speedApplied = true
            if math.abs(hum.WalkSpeed - S.SpeedValue) > 0.05 then hum.WalkSpeed = S.SpeedValue end
        elseif speedApplied then clearSpeed(hum) end

        if S.JumpBoost then
            capJump(hum); jumpApplied = true
            if not hum.UseJumpPower then hum.UseJumpPower = true end
            if math.abs(hum.JumpPower - S.JumpValue) > 0.05 then hum.JumpPower = S.JumpValue end
        elseif jumpApplied then clearJump(hum) end
    end
    if S.NoClip then
        noclipApplied = true
        applyNoClipStep(char)
    elseif noclipApplied then
        restoreNoClip(char); noclipApplied = false
    end
end))

--// ---------------- PAGES ----------------
local MainPage, AimPage, ESPPage, VisualsPage, FlyPage, MiscPage, FriendPage, BindsPage, SettingsPage
local friendQuery = ""

local function openPage(titleText, showBack)
    listeningFeature, onSpectateChanged, onBindChanged = nil, nil, nil
    Clear()
    Title.Text, Back.Visible = titleText, showBack
    Content.CanvasPosition = Vector2.zero
end

BindsPage = function()
    if not isPC then MainPage() return end
    openPage(L("title_binds"), true); Section(L("sec_binds"))
    local container = Create("Frame", { Size=UDim2.new(1,0,0,0), BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y, Parent=Content })
    Create("UIListLayout", { Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder, Parent=container })
    local function rebuildBinds()
        for _, ch in ipairs(container:GetChildren()) do if not ch:IsA("UIListLayout") then ch:Destroy() end end
        for _, item in ipairs(BindableFeatures) do
            local feat = item.key
            local row = Create("Frame", { Size=UDim2.new(1,0,0,30), BackgroundColor3=T.Sec, Parent=container }); Corner(row, UDim.new(0,6)); reg(row, "BackgroundColor3", "Sec")
            local lbl = Create("TextLabel", { Size=UDim2.new(1,-122,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=L(item.labelKey), TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd, Parent=row }); reg(lbl, "TextColor3", "Text")
            local isL = (listeningFeature == feat)
            local keyBtn = Create("TextButton", { Size=UDim2.fromOffset(76,22), Position=UDim2.new(1,-112,0.5,-11), BackgroundColor3=isL and T.Accent or T.Bg, Text=isL and L("binds_press") or (Keybinds[feat] or L("binds_none")), TextColor3=isL and Color3.fromRGB(255,255,255) or T.Accent, TextSize=10, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row })
            Corner(keyBtn, UDim.new(0,4)); reg(keyBtn, "BackgroundColor3", isL and "Accent" or "Bg"); reg(keyBtn, "TextColor3", isL and "Text" or "Accent")
            local clrBtn = Create("TextButton", { Size=UDim2.fromOffset(24,22), Position=UDim2.new(1,-30,0.5,-11), BackgroundColor3=Color3.fromRGB(255,60,60), Text="×", TextColor3=Color3.fromRGB(255,255,255), TextSize=13, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row }); Corner(clrBtn, UDim.new(0,4))
            keyBtn.MouseButton1Click:Connect(function() listeningFeature = isL and nil or feat; rebuildBinds() end)
            clrBtn.MouseButton1Click:Connect(function() if listeningFeature == feat then listeningFeature = nil end; Keybinds[feat] = nil; saveBinds(); rebuildBinds() end)
        end
    end
    onBindChanged = rebuildBinds; rebuildBinds()
end

FriendPage = function()
    openPage(L("title_friends"), true); Section(L("sec_friends")); Info(L("friends_saved") .. (StorageBackend or "none"))
    local searchBox = Create("TextBox", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Sec, Text=friendQuery, PlaceholderText=L("friends_search"), TextColor3=T.Text, PlaceholderColor3=Color3.fromRGB(150,150,150), TextSize=12, Font=Enum.Font.GothamMedium, ClearTextOnFocus=false, Parent=Content })
    Corner(searchBox, UDim.new(0,6)); reg(searchBox, "BackgroundColor3", "Sec"); reg(searchBox, "TextColor3", "Text")
    local listContainer = Create("Frame", { Size=UDim2.new(1,0,0,0), BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y, Parent=Content })
    Create("UIListLayout", { Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder, Parent=listContainer })
    local function rebuildFriendLists()
        for _, ch in ipairs(listContainer:GetChildren()) do if not ch:IsA("UIListLayout") then ch:Destroy() end end
        local q = normName(friendQuery) or ""
        local function match(str) if #q == 0 then return true end; return string.find(normName(str) or "", q, 1, true) ~= nil end
        if SpectateTarget and SpectateTarget.Parent then
            local stopBtn = Create("TextButton", { Size=UDim2.new(1,0,0,28), BackgroundColor3=T.Accent, Text=L("spectate_stop") .. SpectateTarget.Name .. ")", TextColor3=Color3.fromRGB(255,255,255), TextSize=11, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=listContainer })
            Corner(stopBtn, UDim.new(0,6)); stopBtn.MouseButton1Click:Connect(function() stopSpectate(); rebuildFriendLists() end)
        end
        local srvHeader = Create("TextLabel", { Size=UDim2.new(1,0,0,20), BackgroundTransparency=1, Text=L("friends_server"), TextColor3=T.Accent2, TextSize=11, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=listContainer }); reg(srvHeader, "TextColor3", "Accent2")
        local srvPlayers = {}
        for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and (match(plr.Name) or match(plr.DisplayName)) then table.insert(srvPlayers, plr) end end
        table.sort(srvPlayers, function(a, b) local fa, fb = isFriend(a), isFriend(b); if fa ~= fb then return fa end; return string.lower(a.Name) < string.lower(b.Name) end)
        for _, plr in ipairs(srvPlayers) do
            local added, isSpec = isFriend(plr), (SpectateTarget == plr)
            local row = Create("Frame", { Size=UDim2.new(1,0,0,30), BackgroundColor3=T.Sec, Parent=listContainer }); Corner(row, UDim.new(0,6)); reg(row, "BackgroundColor3", "Sec")
            local nl = Create("TextLabel", { Size=UDim2.new(1,-82,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=(plr.DisplayName ~= plr.Name) and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name, TextColor3=T.Text, TextSize=11, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd, Parent=row }); reg(nl, "TextColor3", "Text")
            local specBtn = Create("TextButton", { Size=UDim2.fromOffset(32,22), Position=UDim2.new(1,-76,0.5,-11), BackgroundColor3=isSpec and Color3.fromRGB(60,190,110) or T.Bg, Text="👁", TextColor3=Color3.fromRGB(255,255,255), TextSize=12, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row }); Corner(specBtn, UDim.new(0,4))
            specBtn.MouseButton1Click:Connect(function() setSpectate(plr); rebuildFriendLists() end)
            local act = Create("TextButton", { Size=UDim2.fromOffset(34,22), Position=UDim2.new(1,-40,0.5,-11), BackgroundColor3=added and Color3.fromRGB(255,60,60) or T.Accent, Text=added and "−" or "+", TextColor3=Color3.fromRGB(255,255,255), TextSize=14, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row }); Corner(act, UDim.new(0,4))
            act.MouseButton1Click:Connect(function()
                if isFriend(plr) then Friends[plr.Name] = nil; Friends[normName(plr.Name)] = nil else Friends[plr.Name] = true end
                saveFriends(); rebuildFriendLists()
            end)
        end
        if #srvPlayers == 0 then Create("TextLabel", { Size=UDim2.new(1,0,0,18), BackgroundTransparency=1, Text="—", TextColor3=Color3.fromRGB(140,140,150), TextSize=11, Font=Enum.Font.Gotham, Parent=listContainer }) end
        local savHeader = Create("TextLabel", { Size=UDim2.new(1,0,0,20), BackgroundTransparency=1, Text=L("friends_list"), TextColor3=T.Accent2, TextSize=11, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left, Parent=listContainer }); reg(savHeader, "TextColor3", "Accent2")
        local anySaved = false
        for name in pairs(Friends) do
            if match(name) then
                anySaved = true
                local row = Create("Frame", { Size=UDim2.new(1,0,0,30), BackgroundColor3=T.Sec, Parent=listContainer }); Corner(row, UDim.new(0,6)); reg(row, "BackgroundColor3", "Sec")
                local nl = Create("TextLabel", { Size=UDim2.new(1,-48,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=name, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, Parent=row }); reg(nl, "TextColor3", "Text")
                local rem = Create("TextButton", { Size=UDim2.fromOffset(34,22), Position=UDim2.new(1,-40,0.5,-11), BackgroundColor3=Color3.fromRGB(255,60,60), Text="×", TextColor3=Color3.fromRGB(255,255,255), TextSize=13, Font=Enum.Font.GothamBold, AutoButtonColor=false, Parent=row }); Corner(rem, UDim.new(0,4))
                rem.MouseButton1Click:Connect(function() Friends[name] = nil; saveFriends(); rebuildFriendLists() end)
            end
        end
        if not anySaved then Create("TextLabel", { Size=UDim2.new(1,0,0,18), BackgroundTransparency=1, Text=L("friends_empty"), TextColor3=Color3.fromRGB(140,140,150), TextSize=11, Font=Enum.Font.Gotham, Parent=listContainer }) end
    end
    onSpectateChanged = rebuildFriendLists
    searchBox:GetPropertyChangedSignal("Text"):Connect(function() friendQuery = searchBox.Text; rebuildFriendLists() end)
    Button(L("friends_add"), function()
        local name = string.gsub(searchBox.Text or "", "^%s*(.-)%s*$", "%1")
        if #name > 0 then
            local norm, exists = normName(name), false
            for fn in pairs(Friends) do if normName(fn) == norm then exists = true break end end
            if not exists then Friends[name] = true; saveFriends(); friendQuery = ""; searchBox.Text = "" end
            rebuildFriendLists()
        end
    end)
    rebuildFriendLists()
end

MainPage = function()
    openPage("AD v6.7.3", false); Section(L("sec_main"))
    local pages = {
        { L("btn_aim"), AimPage }, { L("btn_esp"), ESPPage }, { L("btn_visuals"), VisualsPage },
        { L("btn_fly"), FlyPage }, { L("btn_misc"), MiscPage }, { L("btn_friends"), FriendPage },
    }
    if isPC then table.insert(pages, { L("btn_binds"), BindsPage }) end
    table.insert(pages, { L("btn_settings"), SettingsPage })
    for _, item in ipairs(pages) do Button(item[1], item[2]) end
end

AimPage = function()
    openPage(L("title_aim"), true); Info(L("aim_info")); Section(L("sec_aim_main"))
    Toggle(L("aim_enable"), S.Aim, function(v) S.Aim = v; if not v then LockedTarget = nil; restoreAutoRotate(); updateFOVVisual(false, false) end end)
    Toggle(L("aim_hold"), S.HoldToAim, function(v) S.HoldToAim = v; if not v then HoldActive = false end end)
    Toggle(L("aim_sticky"), S.StickyTarget, function(v) S.StickyTarget = v end)
    Toggle(L("aim_wallcheck"), S.WallCheck, function(v) S.WallCheck = v; table.clear(VisCache) end)
    Toggle(L("aim_rotate_char"), S.RotateCharacter, function(v) S.RotateCharacter = v; if not v then restoreAutoRotate() end end)
    Toggle(L("aim_flick"), S.FlickRelease, function(v) S.FlickRelease = v end)
    Toggle(L("aim_instant"), S.InstantSnap, function(v) S.InstantSnap = v end)
    Info(L("aim_flick_info")); Section(L("sec_aim_params"))
    Number(L("aim_range"), S.AimRange, 10, 5000, function(v) S.AimRange = v end)
    Number(L("aim_fov"), S.AimFOV, 20, 1000, function(v) S.AimFOV = v; UpdateFOV() end)
    Slider(L("aim_speed"), math.floor(S.AimSmooth*100), 0, 100, function(v) S.AimSmooth = math.clamp(v/100, 0.01, 1) end)
    Number(L("aim_body_smooth"), S.CharSmooth, 0.05, 1, function(v) S.CharSmooth = v end)
    Number(L("aim_prediction"), S.Prediction, 0, 0.5, function(v) S.Prediction = v end)
    Segmented(L("aim_part"), { {label=L("aim_part_head"), value="Head"}, {label=L("aim_part_torso"), value="Torso"} }, S.TargetPart, function(v) S.TargetPart = v end)
end

ESPPage = function()
    openPage(L("title_esp"), true); Section(L("sec_esp_show"))
    Toggle(L("esp_enable"), S.ESP, function(v) S.ESP = v; espCleared = false end)
    Toggle(L("esp_box"), S.Box, function(v) S.Box = v end)
    Toggle(L("esp_highlight"), S.Highlight, function(v) S.Highlight = v end)
    Toggle(L("esp_name"), S.Name, function(v) S.Name = v end)
    Toggle(L("esp_health"), S.Health, function(v) S.Health = v end)
    Toggle(L("esp_distance"), S.Distance, function(v) S.Distance = v end)
    Toggle(L("esp_tracer"), S.Tracer, function(v) S.Tracer = v end)
    Toggle(L("esp_team_color"), S.TeamColorESP, function(v) S.TeamColorESP = v end)
    Toggle(L("esp_max_fps"), S.MaxFPSMode, function(v) S.MaxFPSMode = v end)
    Section(L("sec_esp_params"))
    Number(L("esp_max_dist"), S.MaxDistance, 50, 5000, function(v) S.MaxDistance = v; for _, d in pairs(ESPData) do d.Info.MaxDistance = v end end)
end

VisualsPage = function()
    openPage(L("title_visuals"), true); Section(L("sec_visuals"))
    Toggle(L("visual_fps"), S.ShowFPS, function(v) S.ShowFPS = v; fpsLabel.Visible = v end)
    Toggle(L("visual_ping"), S.ShowPing, function(v) S.ShowPing = v; pingLabel.Visible = v end)
    Toggle(L("visual_watermark"), S.ShowWatermark, function(v) S.ShowWatermark = v; watermarkLabel.Visible = v end)
end

FlyPage = function()
    openPage(L("title_fly"), true); Section(L("sec_fly"))
    Toggle(L("fly_enable"), S.FlyEnabled, function(v) S.FlyEnabled = v; if v then startFly() else stopFly() end end)
    Slider(L("fly_speed"), S.FlySpeed, 10, 300, function(v) S.FlySpeed = v end)
    Info(L("friends_fly_info"))
end

MiscPage = function()
    openPage(L("title_misc"), true); Section(L("sec_speed"))
    Toggle(L("misc_speed_boost"), S.SpeedBoost, function(v)
        S.SpeedBoost = v; local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if v then capSpeed(h) else clearSpeed(h) end
    end)
    Number(L("misc_speed_value"), S.SpeedValue, 16, 500, function(v) S.SpeedValue = v end)
    Section(L("sec_jump"))
    Toggle(L("misc_jump_boost"), S.JumpBoost, function(v)
        S.JumpBoost = v; local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if v then capJump(h) else clearJump(h) end
    end)
    Number(L("misc_jump_value"), S.JumpValue, 50, 1000, function(v) S.JumpValue = v end)
    Section(L("sec_noclip"))
    Toggle(L("misc_noclip"), S.NoClip, function(v)
        S.NoClip = v
        if not v then restoreNoClip(LP.Character); noclipApplied = false end
    end)
    Info(L("misc_noclip_info"))
    Section(L("sec_afk")); Toggle(L("misc_afk"), S.AntiAFK, function(v) S.AntiAFK = v end); Info(L("misc_afk_info"))
    Section(L("sec_light"))
    Toggle(L("misc_bright"), S.BrightBoost, function(v) S.BrightBoost = v; applyLighting() end)
    Number(L("misc_bright_value"), S.BrightValue, 0, 5, function(v) S.BrightValue = v; if S.BrightBoost then applyLighting() end end)
    Number(L("misc_level_value"), S.LevelValue, 0, 255, function(v) S.LevelValue = v; if S.BrightBoost then applyLighting() end end)
    Info(L("misc_light_info"))
end

SettingsPage = function()
    openPage(L("title_settings"), true); Section(L("set_lang_label"))
    Segmented("", { {label=L("set_lang_en"), value="EN"}, {label=L("set_lang_ru"), value="RU"} }, S.Lang, function(v)
        if S.Lang ~= v then S.Lang = v; SettingsPage() end
    end)
    Section(L("set_theme_label"))
    local row = Create("Frame", { Size=UDim2.new(1,0,0,34), BackgroundColor3=T.Sec, Parent=Content }); Corner(row, UDim.new(0,6)); reg(row, "BackgroundColor3", "Sec")
    local colorRow = Create("Frame", { Size=UDim2.new(1,-20,0,22), Position=UDim2.fromOffset(10,6), BackgroundTransparency=1, Parent=row })
    Create("UIListLayout", { FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder, Parent=colorRow })
    for i, name in ipairs({"Purple", "Ocean", "Crimson"}) do
        local sw = Create("TextButton", { Size=UDim2.fromOffset(24,22), BackgroundColor3=Themes[name].Accent, Text="", AutoButtonColor=false, LayoutOrder=i, Parent=colorRow }); Corner(sw, UDim.new(0,6))
        if S.Theme == name then Stroke(sw, Color3.fromRGB(255,255,255), 2) end
        sw.MouseButton1Click:Connect(function() if S.Theme ~= name then S.Theme = name; applyTheme(); saveConfig(); SettingsPage() end end)
    end
    Section(L("sec_settings"))
    Toggle(L("set_autosave"), S.AutoSave, function(v) S.AutoSave = v; if v then saveConfig() end end)
    Info(L("set_info"))
end

--// ---------------- DRAG, BUTTONS & CLEANUP ----------------
local function makeDraggable(handle, target)
    local drag, dStart, sPos = false, nil, nil
    bind(handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then drag, dStart, sPos = true, inp.Position, target.Position end
    end))
    bind(UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then drag = false end
    end))
    bind(UIS.InputChanged:Connect(function(inp)
        if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dStart
            target.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + delta.X, sPos.Y.Scale, sPos.Y.Offset + delta.Y)
        end
    end))
end
makeDraggable(Header, Main); makeDraggable(AD, AD)

Back.MouseButton1Click:Connect(function() MainPage() end)
Close.MouseButton1Click:Connect(function() listeningFeature = nil; Main.Visible = false; HoldActive = false end)

local lastAdTap = 0
AD.MouseButton1Click:Connect(function()
    local now = os.clock()
    if (now - lastAdTap) < 0.28 then lastAdTap = 0; toggleHideAllUI() return end
    lastAdTap = now
    if Main.Visible then listeningFeature = nil; Main.Visible, MainScale.Scale = false, 1; HoldActive = false
    else Main.Visible, MainScale.Scale = true, 0.94; Play(MainScale, TweenInfo.new(0.14), {Scale=1}); MainPage() end
end)

_G.__AD_CLEANUP = function()
    if cleaned then return end; cleaned = true; active = false
    listeningFeature, onSpectateChanged, onBindChanged = nil, nil, nil
    restoreAutoRotate(); stopSpectate(); stopFly()
    local char = LP.Character
    if char then
        restoreNoClip(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then clearSpeed(hum); clearJump(hum) end
    end
    pcall(function() for k, v in pairs(origLighting) do Lighting[k] = v end end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end; table.clear(conns)
    for _, t in ipairs(tasks) do pcall(function() task.cancel(t) end) end; table.clear(tasks)
    pcall(function() GUI:Destroy() end); pcall(function() espFolder:Destroy() end)
end
bind(GUI.Destroying:Connect(function() if _G.__AD_CLEANUP then pcall(_G.__AD_CLEANUP) end end))

UpdateFOV(); updateFOVVisual(false, true); MainPage()
print("[AD v6.7.3] loaded | pc:", tostring(isPC), "| storage:", StorageBackend or "none")
