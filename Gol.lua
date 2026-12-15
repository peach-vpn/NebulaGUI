--========================================================--
--   AD v7.0 — Full Quality Upgrade (UI, Themes, Config)  --
--========================================================--
if _G.__AD_CLEANUP then
    pcall(_G.__AD_CLEANUP)
    _G.__AD_CLEANUP = nil
end

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")
local VirtualUser  = game:GetService("VirtualUser")
local Lighting     = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local LP = Players.LocalPlayer
if not LP then return end
local PlayerGui = LP:WaitForChild("PlayerGui")
local Camera    = workspace.CurrentCamera

local scriptActive = true
local cleanupRunning = false
local startClock = os.clock()
local diagLogs = {}

local function pushDiag(level, msg)
    local entry = string.format("[%s] %s", tostring(level), tostring(msg))
    table.insert(diagLogs, entry)
    if #diagLogs > 25 then
        table.remove(diagLogs, 1)
    end
end

--// ---------------- LIFECYCLE & CLEANUP ----------------
local conns, tasks, tempObjects = {}, {}, {}

local function bind(c)
    if c then table.insert(conns, c) end
    return c
end
local function bindTask(t)
    if t then table.insert(tasks, t) end
    return t
end
local function trackObj(o)
    if o then table.insert(tempObjects, o) end
    return o
end

bind(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera
end))

--// ---------------- STORAGE BACKEND ----------------
local FRIENDS_FILE = "AD_Friends.txt"
local CONFIG_PREFIX = "AD_v70_Cfg_"
local StorageBackend, fsService = nil, nil

local function initStorage()
    if writefile and readfile and isfile then
        StorageBackend = "file"
        return
    end
    local ok, svc = pcall(function() return game:GetService("FileSystem") end)
    if ok and svc and svc.read and svc.write then
        fsService = svc
        StorageBackend = "fs"
        return
    end
    StorageBackend = "memory"
end

local function storageExists(path)
    if StorageBackend == "file" then
        local ok, res = pcall(isfile, path)
        return ok and res == true
    elseif StorageBackend == "fs" and fsService.exists then
        local ok, res = pcall(function() return fsService.exists(path) end)
        return ok and res == true
    end
    return false
end

local function storageRead(path)
    if StorageBackend == "file" then
        if not storageExists(path) then return nil end
        local ok, data = pcall(readfile, path)
        return ok and type(data) == "string" and data or nil
    elseif StorageBackend == "fs" then
        local ok, data = pcall(function() return fsService.read(path) end)
        return ok and type(data) == "string" and data or nil
    end
    return nil
end

local function storageWrite(path, content)
    if StorageBackend == "file" then
        return pcall(writefile, path, content)
    elseif StorageBackend == "fs" then
        return pcall(function() fsService.write(path, content) end)
    end
    return false
end

initStorage()

--// ---------------- FRIEND STORAGE ----------------
local Friends = {}
local function normName(n)
    return n and string.lower(string.gsub(n, "%s+", "")) or nil
end
local function loadFriends()
    local raw = storageRead(FRIENDS_FILE)
    if not raw or #raw == 0 then return end
    for name in string.gmatch(raw, "[^\r\n]+") do
        if #name > 0 and #name <= 64 then
            Friends[name] = true
        end
    end
end
local function saveFriends()
    local list = {}
    for name in pairs(Friends) do table.insert(list, name) end
    local ok = storageWrite(FRIENDS_FILE, table.concat(list, "\n"))
    if not ok and StorageBackend ~= "memory" then
        pushDiag("WARN", "Failed to save friends list")
    end
end
loadFriends()

local function isFriend(plr)
    if not plr then return false end
    return Friends[plr.Name] == true or Friends[normName(plr.Name)] == true
end

--// ---------------- THEMES ----------------
local Themes = {
    NebulaPurple = {
        Bg = Color3.fromRGB(14, 14, 22),
        Sec = Color3.fromRGB(22, 22, 34),
        Accent = Color3.fromRGB(138, 78, 255),
        Accent2 = Color3.fromRGB(186, 138, 255),
        Text = Color3.fromRGB(234, 234, 244),
    },
    MidnightBlue = {
        Bg = Color3.fromRGB(10, 16, 26),
        Sec = Color3.fromRGB(17, 26, 40),
        Accent = Color3.fromRGB(38, 136, 255),
        Accent2 = Color3.fromRGB(110, 185, 255),
        Text = Color3.fromRGB(228, 240, 252),
    },
    Crimson = {
        Bg = Color3.fromRGB(20, 11, 15),
        Sec = Color3.fromRGB(31, 17, 23),
        Accent = Color3.fromRGB(245, 58, 88),
        Accent2 = Color3.fromRGB(255, 124, 144),
        Text = Color3.fromRGB(248, 228, 232),
    },
    Emerald = {
        Bg = Color3.fromRGB(10, 19, 16),
        Sec = Color3.fromRGB(17, 30, 25),
        Accent = Color3.fromRGB(32, 205, 130),
        Accent2 = Color3.fromRGB(110, 235, 175),
        Text = Color3.fromRGB(226, 246, 238),
    },
    Arctic = {
        Bg = Color3.fromRGB(15, 21, 28),
        Sec = Color3.fromRGB(24, 33, 44),
        Accent = Color3.fromRGB(70, 210, 245),
        Accent2 = Color3.fromRGB(150, 232, 255),
        Text = Color3.fromRGB(236, 246, 252),
    },
    AMOLEDBlack = {
        Bg = Color3.fromRGB(0, 0, 0),
        Sec = Color3.fromRGB(12, 12, 14),
        Accent = Color3.fromRGB(155, 92, 255),
        Accent2 = Color3.fromRGB(195, 152, 255),
        Text = Color3.fromRGB(240, 240, 245),
    },
    Custom = {
        Bg = Color3.fromRGB(14, 14, 22),
        Sec = Color3.fromRGB(22, 22, 34),
        Accent = Color3.fromRGB(138, 78, 255),
        Accent2 = Color3.fromRGB(186, 138, 255),
        Text = Color3.fromRGB(234, 234, 244),
    },
}

local ThemeOrder = {
    "NebulaPurple",
    "MidnightBlue",
    "Crimson",
    "Emerald",
    "Arctic",
    "AMOLEDBlack",
    "Custom",
}

local CurrentTheme = "NebulaPurple"
local T = {
    Bg = Themes.NebulaPurple.Bg,
    Sec = Themes.NebulaPurple.Sec,
    Accent = Themes.NebulaPurple.Accent,
    Accent2 = Themes.NebulaPurple.Accent2,
    Text = Themes.NebulaPurple.Text,
}

local function cloneColor(c)
    return typeof(c) == "Color3" and Color3.new(c.R, c.G, c.B) or Color3.fromRGB(138, 78, 255)
end

local function syncThemePalette()
    local src = Themes[CurrentTheme] or Themes.NebulaPurple
    T.Bg = cloneColor(src.Bg)
    T.Sec = cloneColor(src.Sec)
    T.Accent = cloneColor(src.Accent)
    T.Accent2 = cloneColor(src.Accent2)
    T.Text = cloneColor(src.Text)
end
syncThemePalette()

--// ---------------- SETTINGS & CONFIG SCHEMA ----------------
local Defaults = {
    Aim = false, AimRange = 1000, AimFOV = 100, AimSmooth = 0.5, CharSmooth = 0.3,
    RotateCharacter = true, WallCheck = true, StickyTarget = true, Prediction = 0.15,
    HoldToAim = false, FlickRelease = true, AutoShoot = false, InstantSnap = false, TargetPart = "Head",
    ShowFPS = false, ShowPing = false, ShowWatermark = false, ShowMonitor = false,
    FlyEnabled = false, FlySpeed = 70,
    NoClip = false, SpeedBoost = false, SpeedValue = 80, JumpBoost = false, JumpValue = 100,
    ESP = false, Box = true, Highlight = true, Name = true, Health = true, Distance = true, Tracer = true, MaxDistance = 2000,
    BrightBoost = false, BrightValue = 2, LevelValue = 128,
    CompactMode = false, AutoSaveConfig = true, ActiveProfile = "default",
    SoundEnabled = true, SoundVolume = 0.45,
    Lang = "RU", Theme = "NebulaPurple",
    CustomBg = {14, 14, 22}, CustomSec = {22, 22, 34}, CustomAccent = {138, 78, 255},
}

local S = {}
for k, v in pairs(Defaults) do
    S[k] = type(v) == "table" and {v[1], v[2], v[3]} or v
end

local function clampNum(v, minV, maxV, fallback)
    if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
        return fallback
    end
    return math.clamp(v, minV, maxV)
end

local function clampRgbTable(tbl, fallback)
    if type(tbl) ~= "table" then return {fallback[1], fallback[2], fallback[3]} end
    return {
        math.floor(clampNum(tbl[1], 0, 255, fallback[1])),
        math.floor(clampNum(tbl[2], 0, 255, fallback[2])),
        math.floor(clampNum(tbl[3], 0, 255, fallback[3])),
    }
end

local function applyCustomColorsFromState()
    S.CustomBg = clampRgbTable(S.CustomBg, Defaults.CustomBg)
    S.CustomSec = clampRgbTable(S.CustomSec, Defaults.CustomSec)
    S.CustomAccent = clampRgbTable(S.CustomAccent, Defaults.CustomAccent)

    local acc = Color3.fromRGB(S.CustomAccent[1], S.CustomAccent[2], S.CustomAccent[3])
    local acc2 = Color3.fromRGB(
        math.clamp(S.CustomAccent[1] + 45, 0, 255),
        math.clamp(S.CustomAccent[2] + 45, 0, 255),
        math.clamp(S.CustomAccent[3] + 45, 0, 255)
    )
    Themes.Custom.Bg = Color3.fromRGB(S.CustomBg[1], S.CustomBg[2], S.CustomBg[3])
    Themes.Custom.Sec = Color3.fromRGB(S.CustomSec[1], S.CustomSec[2], S.CustomSec[3])
    Themes.Custom.Accent = acc
    Themes.Custom.Accent2 = acc2
end

--// ---------------- LOCALIZATION ----------------
local Locale = {
    EN = {
        title_main="Main", title_aim="AIM", title_esp="ESP", title_visuals="Visuals",
        title_fly="Fly", title_misc="Misc", title_friends="Friends", title_settings="Settings",
        btn_aim="AIM", btn_esp="ESP", btn_visuals="Visuals", btn_fly="Fly", btn_misc="Misc",
        btn_friends="Friends", btn_settings="Settings",
        sec_main="MAIN", sec_settings="SETTINGS & CONFIG", sec_friends="FRIENDS (Aimbot/ESP ignore them)",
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
        sec_visuals="VISUALS & MONITOR", visual_fps="Show FPS", visual_ping="Show Ping",
        visual_watermark="Watermark", visual_monitor="Diagnostics & Monitor",
        sec_fly="FLY SETTINGS", fly_enable="Enable Fly", fly_speed="Fly Speed",
        sec_speed="SPEED", misc_speed_boost="Speed Boost", misc_speed_value="Speed value",
        sec_jump="JUMP", misc_jump_boost="Jump Boost", misc_jump_value="Jump value",
        sec_noclip="NOCLIP", misc_noclip="NoClip", misc_noclip_info="NoClip: body passes through walls.",
        sec_light="LIGHTING", misc_bright="Brightness boost", misc_bright_value="Brightness",
        misc_level_value="Level (ambient)", misc_light_info="Makes game brighter at night.",
        set_lang_label="Language", set_lang_en="English", set_lang_ru="Russian",
        set_theme_label="Theme & Live Preview", set_info="Changes apply instantly.",
        sec_custom_theme="CUSTOM THEME (R / G / B)",
        custom_bg_r="Bg R", custom_bg_g="Bg G", custom_bg_b="Bg B",
        custom_sec_r="Sec R", custom_sec_g="Sec G", custom_sec_b="Sec B",
        custom_acc_r="Accent R", custom_acc_g="Accent G", custom_acc_b="Accent B",
        sec_config="CONFIG PROFILES", cfg_profile_hint="Profile name (default, legit, rage):",
        cfg_save="Save Config", cfg_load="Load Config", cfg_reset="Reset Config",
        cfg_autosave="Auto Save",
        sec_sound="SOUND DESIGN", snd_enable="Enable Sound", snd_volume="Volume",
        sec_ui_mode="INTERFACE", ui_compact="Compact Mode",
        friends_add="Add friend", friends_list="FRIEND LIST",
        friends_empty="No friends added yet.", friends_add_hint="Enter player name:",
        friends_exists="Already in list.", friends_saved="Storage: ",
        friends_fly_info="Joystick controls direction. Look up + forward = climb.",
    },
    RU = {
        title_main="Главное", title_aim="АИМ", title_esp="ESP", title_visuals="Визуалы",
        title_fly="Полёт", title_misc="Разное", title_friends="Друзья", title_settings="Настройки",
        btn_aim="АИМ", btn_esp="ESP", btn_visuals="Визуалы", btn_fly="Полёт", btn_misc="Разное",
        btn_friends="Друзья", btn_settings="Настройки",
        sec_main="ГЛАВНОЕ", sec_settings="НАСТРОЙКИ И КОНФИГИ", sec_friends="ДРУЗЬЯ (Аимбот/ESP их игнорируют)",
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
        sec_visuals="ВИЗУАЛЫ И МОНИТОРИНГ", visual_fps="Показывать FPS", visual_ping="Показывать Ping",
        visual_watermark="Водяной знак", visual_monitor="Панель мониторинга",
        sec_fly="НАСТРОЙКИ ПОЛЁТА", fly_enable="Включить полёт", fly_speed="Скорость полёта",
        sec_speed="СКОРОСТЬ", misc_speed_boost="Буст скорости", misc_speed_value="Значение скорости",
        sec_jump="ПРЫЖОК", misc_jump_boost="Буст прыжка", misc_jump_value="Значение прыжка",
        sec_noclip="NOCLIP", misc_noclip="NoClip", misc_noclip_info="NoClip: тело проходит сквозь стены.",
        sec_light="ОСВЕЩЕНИЕ", misc_bright="Буст яркости", misc_bright_value="Яркость",
        misc_level_value="Уровень (ambient)", misc_light_info="Делает игру ярче ночью.",
        set_lang_label="Язык", set_lang_en="Английский", set_lang_ru="Русский",
        set_theme_label="Тема и предпросмотр", set_info="Изменения применяются сразу.",
        sec_custom_theme="СВОЯ ТЕМА (R / G / B)",
        custom_bg_r="Фон R", custom_bg_g="Фон G", custom_bg_b="Фон B",
        custom_sec_r="Блок R", custom_sec_g="Блок G", custom_sec_b="Блок B",
        custom_acc_r="Акцент R", custom_acc_g="Акцент G", custom_acc_b="Акцент B",
        sec_config="ПРОФИЛИ КОНФИГОВ", cfg_profile_hint="Имя профиля (default, legit, rage):",
        cfg_save="Сохранить конфиг", cfg_load="Загрузить конфиг", cfg_reset="Сбросить конфиг",
        cfg_autosave="Автосохранение",
        sec_sound="ЗВУКИ", snd_enable="Включить звуки", snd_volume="Громкость",
        sec_ui_mode="ИНТЕРФЕЙС", ui_compact="Компактный режим",
        friends_add="Добавить друга", friends_list="СПИСОК ДРУЗЕЙ",
        friends_empty="Пока никого нет.", friends_add_hint="Введи имя игрока:",
        friends_exists="Уже в списке.", friends_saved="Хранение: ",
        friends_fly_info="Джойстик задаёт направление. Смотри вверх + вперёд = подъём.",
    },
}

local function L(k)
    local dict = Locale[S.Lang] or Locale.RU
    return dict[k] or Locale.EN[k] or k
end

--// ---------------- GUI PARENT & BUILDERS ----------------
local function guiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and typeof(h) == "Instance" then return h end
    end
    local okCore, core = pcall(function() return CoreGui end)
    if okCore and typeof(core) == "Instance" then return core end
    return PlayerGui
end

local PARENT = guiParent()
local oldGui = PARENT:FindFirstChild("AD_GUI_v70")
if oldGui then pcall(function() oldGui:Destroy() end) end
local oldEsp = PARENT:FindFirstChild("AD_ESP_v70")
if oldEsp then pcall(function() oldEsp:Destroy() end) end

local function Create(class, props)
    local ok, o = pcall(function() return Instance.new(class) end)
    if not ok or not o then
        pushDiag("ERR", "Failed to create instance: " .. tostring(class))
        return nil
    end
    local p = props.Parent
    for k, v in pairs(props) do
        if k ~= "Parent" then
            pcall(function() o[k] = v end)
        end
    end
    if p then pcall(function() o.Parent = p end) end
    return trackObj(o)
end

local function Corner(p, r)
    return Create("UICorner", { CornerRadius = r or UDim.new(0, 8), Parent = p })
end
local function Stroke(p, c, th, tr)
    return Create("UIStroke", { Color = c or T.Accent, Thickness = th or 1, Transparency = tr or 0, Parent = p })
end
local function Gradient(p, c0, c1, rot)
    return Create("UIGradient", {
        Color = ColorSequence.new(c0, c1),
        Rotation = rot or 90,
        Parent = p,
    })
end
local function Play(o, info, pr)
    if not o or not o.Parent then return end
    local ok, tw = pcall(function() return TweenService:Create(o, info, pr) end)
    if ok and tw then tw:Play() end
end

--// ---------------- SOUND DESIGN ----------------
local SoundBank = {}
local soundFolder = Create("Folder", { Name = "AD_Sounds_v70", Parent = SoundService })

local function buildSound(name, soundId, basePitch)
    local snd = Create("Sound", {
        Name = name,
        SoundId = soundId,
        Volume = S.SoundEnabled and S.SoundVolume or 0,
        PlaybackSpeed = basePitch or 1,
        Parent = soundFolder,
    })
    SoundBank[name] = snd
end

-- Standard Roblox UI feedback sounds
buildSound("click", "rbxasset://sounds/uuhhh.wav", 1.35)
buildSound("tab", "rbxasset://sounds/electronicpingshort.wav", 1.15)
buildSound("open", "rbxasset://sounds/electronicpingshort.wav", 1.30)
buildSound("close", "rbxasset://sounds/electronicpingshort.wav", 0.85)
buildSound("notify", "rbxasset://sounds/electronicpingshort.wav", 1.0)

local function refreshSoundVolumes()
    local vol = S.SoundEnabled and clampNum(S.SoundVolume, 0, 1, 0.45) or 0
    for _, snd in pairs(SoundBank) do
        if snd and snd.Parent then
            pcall(function() snd.Volume = vol end)
        end
    end
end

local function playSound(kind)
    if not scriptActive or not S.SoundEnabled then return end
    local snd = SoundBank[kind]
    if snd and snd.Parent then
        pcall(function()
            snd.Volume = clampNum(S.SoundVolume, 0, 1, 0.45)
            snd.TimePosition = 0
            snd:Play()
        end)
    end
end

--// ---------------- NOTIFICATIONS ----------------
local notifHolder = Create("Frame", {
    Name = "AD_Notifs",
    Size = UDim2.new(0, 260, 1, -20),
    Position = UDim2.new(1, -270, 0, 10),
    BackgroundTransparency = 1,
    ZIndex = 120,
    Parent = Create("ScreenGui", {
        Name = "AD_GUI_v70",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = PARENT,
    }),
})
local GUI = notifHolder.Parent
Create("UIListLayout", {
    Padding = UDim.new(0, 6),
    VerticalAlignment = Enum.VerticalAlignment.Top,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = notifHolder,
})

local function notify(text, duration)
    if not scriptActive or not notifHolder or not notifHolder.Parent then return end
    playSound("notify")
    local card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = T.Sec,
        BackgroundTransparency = 0.08,
        ClipsDescendants = true,
        ZIndex = 125,
        Parent = notifHolder,
    })
    Corner(card, UDim.new(0, 8))
    Stroke(card, T.Accent, 1.2, 0.25)
    local bar = Create("Frame", {
        Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
        ZIndex = 126,
        Parent = card,
    })
    local lbl = Create("TextLabel", {
        Size = UDim2.new(1, -14, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = tostring(text),
        TextColor3 = T.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 126,
        Parent = card,
    })
    bindTask(task.delay(duration or 2.2, function()
        if card and card.Parent then
            Play(card, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
            Play(lbl, TweenInfo.new(0.2), { TextTransparency = 1 })
            Play(bar, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
            task.wait(0.22)
            if card and card.Parent then pcall(function() card:Destroy() end) end
        end
    end))
end

--// ---------------- THEME REGISTRY ----------------
local themedElements = {}
local function reg(el, field, kind, getter)
    if el and field and kind then
        table.insert(themedElements, { el = el, field = field, kind = kind, getter = getter })
    end
end

local function pruneThemed()
    local alive = {}
    for _, item in ipairs(themedElements) do
        if item.el and item.el.Parent then
            table.insert(alive, item)
        end
    end
    themedElements = alive
end

local function applyTheme()
    syncThemePalette()
    pruneThemed()
    for _, item in ipairs(themedElements) do
        if item.kind == "SwitchDynamic" and item.getter then
            item.el[item.field] = item.getter() and T.Accent or Color3.fromRGB(50, 50, 62)
        elseif item.kind == "BgGrad" then
            item.el.Color = ColorSequence.new(T.Sec, T.Bg)
        elseif T[item.kind] then
            item.el[item.field] = T[item.kind]
        end
    end
end

--// ---------------- CONFIG SYSTEM ----------------
local function sanitizeProfileName(name)
    if type(name) ~= "string" then return "default" end
    local clean = string.gsub(name, "[^%w_%-]", "")
    clean = string.sub(clean, 1, 24)
    return #clean > 0 and clean or "default"
end

local function serializeConfig()
    local parts = {}
    local function esc(s) return string.gsub(tostring(s), "[\\\"\n\r]", "") end
    for k, v in pairs(Defaults) do
        local cur = S[k]
        if type(v) == "boolean" then
            table.insert(parts, string.format('"%s":%s', k, (cur == true) and "true" or "false"))
        elseif type(v) == "number" then
            table.insert(parts, string.format('"%s":%s', k, tostring(tonumber(cur) or v)))
        elseif type(v) == "string" then
            table.insert(parts, string.format('"%s":"%s"', k, esc(cur or v)))
        elseif type(v) == "table" then
            local t = clampRgbTable(cur, v)
            table.insert(parts, string.format('"%s":[%d,%d,%d]', k, t[1], t[2], t[3]))
        end
    end
    return "{" .. table.concat(parts, ",") .. "}"
end

local function parseConfig(raw)
    if type(raw) ~= "string" or #raw < 2 or #raw > 16384 then return nil end
    local parsed = {}
    for key, val in string.gmatch(raw, '"([%w_]+)"%s*:%s*([^,}]+)') do
        if Defaults[key] ~= nil then
            if val == "true" then parsed[key] = true
            elseif val == "false" then parsed[key] = false
            elseif string.sub(val, 1, 1) == '"' and string.sub(val, -1) == '"' then
                parsed[key] = string.sub(val, 2, -2)
            elseif string.sub(val, 1, 1) == "[" and string.sub(val, -1) == "]" then
                local nums = {}
                for n in string.gmatch(string.sub(val, 2, -2), "%-?%d+") do
                    table.insert(nums, tonumber(n))
                end
                if #nums >= 3 then parsed[key] = {nums[1], nums[2], nums[3]} end
            else
                local num = tonumber(val)
                if num then parsed[key] = num end
            end
        end
    end
    return parsed
end

local applyLayoutMode, applyLighting, UpdateFOV
local MainPage

local function applyAllState(silent)
    S.AimRange = clampNum(S.AimRange, 10, 5000, Defaults.AimRange)
    S.AimFOV = clampNum(S.AimFOV, 20, 1000, Defaults.AimFOV)
    S.AimSmooth = clampNum(S.AimSmooth, 0.01, 1, Defaults.AimSmooth)
    S.CharSmooth = clampNum(S.CharSmooth, 0.05, 1, Defaults.CharSmooth)
    S.Prediction = clampNum(S.Prediction, 0, 0.5, Defaults.Prediction)
    S.TargetPart = (S.TargetPart == "Torso") and "Torso" or "Head"
    S.FlySpeed = clampNum(S.FlySpeed, 10, 300, Defaults.FlySpeed)
    S.SpeedValue = clampNum(S.SpeedValue, 16, 500, Defaults.SpeedValue)
    S.JumpValue = clampNum(S.JumpValue, 50, 1000, Defaults.JumpValue)
    S.MaxDistance = clampNum(S.MaxDistance, 50, 5000, Defaults.MaxDistance)
    S.BrightValue = clampNum(S.BrightValue, 0, 5, Defaults.BrightValue)
    S.LevelValue = clampNum(S.LevelValue, 0, 255, Defaults.LevelValue)
    S.SoundVolume = clampNum(S.SoundVolume, 0, 1, Defaults.SoundVolume)
    S.Lang = (S.Lang == "EN") and "EN" or "RU"
    S.ActiveProfile = sanitizeProfileName(S.ActiveProfile)

    applyCustomColorsFromState()
    CurrentTheme = Themes[S.Theme] and S.Theme or "NebulaPurple"
    S.Theme = CurrentTheme

    applyTheme()
    refreshSoundVolumes()
    if UpdateFOV then UpdateFOV() end
    if applyLighting then applyLighting() end
    if applyLayoutMode then applyLayoutMode() end
    if not silent then
        notify(S.Lang == "RU" and ("Применён профиль: " .. S.ActiveProfile) or ("Applied profile: " .. S.ActiveProfile), 1.8)
    end
end

local function saveConfig(profileName, silent)
    local prof = sanitizeProfileName(profileName or S.ActiveProfile)
    S.ActiveProfile = prof
    local ok = storageWrite(CONFIG_PREFIX .. prof .. ".json", serializeConfig())
    if ok then
        pushDiag("INFO", "Saved config profile: " .. prof)
        if not silent then
            notify(S.Lang == "RU" and ("Конфиг сохранён: " .. prof) or ("Saved config: " .. prof), 1.8)
        end
    elseif not silent then
        notify(S.Lang == "RU" and "Хранилище недоступно (сессия)" or "Storage unavailable (session only)", 2.0)
    end
    return ok
end

local function loadConfig(profileName, silent)
    local prof = sanitizeProfileName(profileName or S.ActiveProfile)
    S.ActiveProfile = prof
    local raw = storageRead(CONFIG_PREFIX .. prof .. ".json")
    if not raw then
        if not silent then
            notify(S.Lang == "RU" and ("Конфиг не найден: " .. prof) or ("Config not found: " .. prof), 2.0)
        end
        return false
    end
    local data = parseConfig(raw)
    if not data then
        pushDiag("WARN", "Corrupted config in profile: " .. prof)
        if not silent then
            notify(S.Lang == "RU" and "Повреждённый конфиг, пропуск" or "Corrupted config, skipped", 2.2)
        end
        return false
    end
    for k, v in pairs(Defaults) do
        if data[k] ~= nil and type(data[k]) == type(v) then
            S[k] = type(v) == "table" and clampRgbTable(data[k], v) or data[k]
        end
    end
    applyAllState(true)
    if not silent then
        notify(S.Lang == "RU" and ("Конфиг загружен: " .. prof) or ("Loaded config: " .. prof), 1.8)
    end
    return true
end

local function resetConfig(silent)
    for k, v in pairs(Defaults) do
        S[k] = type(v) == "table" and {v[1], v[2], v[3]} or v
    end
    applyAllState(true)
    if not silent then
        notify(S.Lang == "RU" and "Настройки сброшены" or "Settings reset to default", 1.8)
    end
end

local function autoSaveTick()
    if scriptActive and S.AutoSaveConfig then
        saveConfig(S.ActiveProfile, true)
    end
end

-- Load default profile if present
loadConfig(S.ActiveProfile, true)

--// ---------------- MAIN GUI & MOBILE ADAPTATION ----------------
local shadowFrame = Create("Frame", {
    Name = "AD_Shadow",
    Size = UDim2.fromOffset(332, 392),
    Position = UDim2.new(0.5, -166, 0.5, -196),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.55,
    Visible = false,
    ZIndex = 18,
    Parent = GUI,
})
Corner(shadowFrame, UDim.new(0, 16))

local Main = Create("Frame", {
    Name = "AD_Main",
    Size = UDim2.fromOffset(320, 380),
    Position = UDim2.new(0.5, -160, 0.5, -190),
    BackgroundColor3 = T.Bg,
    Visible = false,
    ClipsDescendants = true,
    ZIndex = 20,
    Parent = GUI,
})
Corner(Main, UDim.new(0, 12))
local MainStroke = Stroke(Main, T.Accent, 1.5, 0.25)
local MainGrad = Gradient(Main, T.Sec, T.Bg, 135)
local MainScale = Create("UIScale", { Scale = 1, Parent = Main })

local Header = Create("Frame", {
    Name = "AD_Header",
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = T.Sec,
    ZIndex = 22,
    Parent = Main,
})
Corner(Header, UDim.new(0, 12))

local Title = Create("TextLabel", {
    Size = UDim2.new(1, -84, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "AD v7.0",
    TextColor3 = T.Accent,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 23,
    Parent = Header,
})

local Back = Create("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -68, 0.5, -14),
    BackgroundColor3 = T.Bg,
    Text = "‹",
    TextColor3 = T.Text,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    Visible = false,
    AutoButtonColor = false,
    ZIndex = 23,
    Parent = Header,
})
Corner(Back, UDim.new(0, 6))

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -36, 0.5, -14),
    BackgroundColor3 = T.Bg,
    Text = "×",
    TextColor3 = T.Text,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 23,
    Parent = Header,
})
Corner(Close, UDim.new(0, 6))

local Content = Create("ScrollingFrame", {
    Size = UDim2.new(1, -10, 1, -50),
    Position = UDim2.fromOffset(5, 46),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = T.Accent,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
    ElasticBehavior = Enum.ElasticBehavior.Always,
    ZIndex = 21,
    Parent = Main,
})
Create("UIPadding", {
    PaddingLeft = UDim.new(0, 3),
    PaddingRight = UDim.new(0, 3),
    PaddingBottom = UDim.new(0, 12),
    Parent = Content,
})
local listLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = Content,
})

local AD = Create("TextButton", {
    Name = "AD_ToggleBtn",
    Size = UDim2.fromOffset(54, 54),
    Position = UDim2.new(0, 14, 0.5, -27),
    BackgroundColor3 = T.Bg,
    Text = "AD",
    TextColor3 = T.Accent,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 30,
    Parent = GUI,
})
Corner(AD, UDim.new(1, 0))
local ADStroke = Stroke(AD, T.Accent, 2, 0.1)

reg(Main, "BackgroundColor3", "Bg")
reg(MainStroke, "Color", "Accent")
reg(MainGrad, "Color", "BgGrad")
reg(Header, "BackgroundColor3", "Sec")
reg(Title, "TextColor3", "Accent")
reg(Back, "BackgroundColor3", "Bg")
reg(Back, "TextColor3", "Text")
reg(Close, "BackgroundColor3", "Bg")
reg(Close, "TextColor3", "Text")
reg(Content, "ScrollBarImageColor3", "Accent")
reg(AD, "BackgroundColor3", "Bg")
reg(AD, "TextColor3", "Accent")
reg(ADStroke, "Color", "Accent")

local function syncShadow()
    if not shadowFrame or not shadowFrame.Parent or not Main or not Main.Parent then return end
    shadowFrame.Visible = Main.Visible
    local w = Main.Size.X.Offset + 12
    local h = Main.Size.Y.Offset + 12
    shadowFrame.Size = UDim2.fromOffset(w, h)
    shadowFrame.Position = UDim2.new(
        Main.Position.X.Scale,
        Main.Position.X.Offset - 6,
        Main.Position.Y.Scale,
        Main.Position.Y.Offset - 6
    )
end

applyLayoutMode = function()
    local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
    local isPortrait = vp.Y > vp.X
    local isSmall = math.min(vp.X, vp.Y) < 520

    local baseW = S.CompactMode and 276 or 320
    local baseH = S.CompactMode and 300 or (isPortrait and 410 or 380)
    if baseW > vp.X - 24 then baseW = math.max(240, vp.X - 24) end
    if baseH > vp.Y - 36 then baseH = math.max(240, vp.Y - 36) end

    Main.Size = UDim2.fromOffset(baseW, baseH)
    Main.Position = UDim2.new(0.5, -baseW * 0.5, 0.5, -baseH * 0.5)
    listLayout.Padding = UDim.new(0, S.CompactMode and 3 or 5)

    local btnSize = isSmall and 58 or 54
    AD.Size = UDim2.fromOffset(btnSize, btnSize)
    syncShadow()
end

bind(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if Camera then
        bind(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayoutMode))
    end
    applyLayoutMode()
end))
if Camera then
    bind(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayoutMode))
end
applyLayoutMode()

--// ---------------- UI COMPONENTS ----------------
local function Clear()
    for _, v in ipairs(Content:GetChildren()) do
        if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
            pcall(function() v:Destroy() end)
        end
    end
    pruneThemed()
end

local function rowHeight(normalH, compactH)
    return S.CompactMode and (compactH or math.max(24, normalH - 5)) or normalH
end

local function Section(txt)
    local s = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, rowHeight(22, 18)),
        BackgroundTransparency = 1,
        Text = txt,
        TextColor3 = T.Accent2,
        TextSize = S.CompactMode and 11 or 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 22,
        Parent = Content,
    })
    reg(s, "TextColor3", "Accent2")
    return s
end

local function Info(txt)
    local i = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = T.Sec,
        BackgroundTransparency = 0.15,
        Text = txt,
        TextWrapped = true,
        TextColor3 = T.Accent2,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 22,
        Parent = Content,
    })
    Corner(i, UDim.new(0, 6))
    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4),
        Parent = i,
    })
    reg(i, "BackgroundColor3", "Sec")
    reg(i, "TextColor3", "Accent2")
    return i
end

local function Button(txt, cb)
    local h = rowHeight(34, 28)
    local b = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, h),
        BackgroundColor3 = T.Sec,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 22,
        Parent = Content,
    })
    Corner(b, UDim.new(0, 7))
    local st = Stroke(b, T.Accent, 1, 0.72)
    local lbl = Create("TextLabel", {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = txt,
        TextColor3 = T.Text,
        TextSize = S.CompactMode and 12 or 13,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 23,
        Parent = b,
    })
    local arr = Create("TextLabel", {
        Size = UDim2.fromOffset(20, h),
        Position = UDim2.new(1, -24, 0, 0),
        BackgroundTransparency = 1,
        Text = "›",
        TextColor3 = T.Accent,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        ZIndex = 23,
        Parent = b,
    })
    reg(b, "BackgroundColor3", "Sec")
    reg(st, "Color", "Accent")
    reg(lbl, "TextColor3", "Text")
    reg(arr, "TextColor3", "Accent")

    b.MouseEnter:Connect(function()
        Play(st, TweenInfo.new(0.12), { Transparency = 0.25 })
    end)
    b.MouseLeave:Connect(function()
        Play(st, TweenInfo.new(0.12), { Transparency = 0.72 })
    end)
    b.MouseButton1Down:Connect(function()
        playSound("click")
        b.BackgroundColor3 = T.Bg
    end)
    b.MouseButton1Up:Connect(function()
        b.BackgroundColor3 = T.Sec
    end)
    b.MouseButton1Click:Connect(function()
        if cb then
            local ok, err = pcall(cb)
            if not ok then
                pushDiag("ERR", "Button cb: " .. tostring(err))
                warn(err)
            end
        end
    end)
    return b
end

local function Toggle(txt, initial, cb)
    local st = { v = initial == true }
    local h = rowHeight(30, 25)
    local b = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, h),
        BackgroundColor3 = T.Sec,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 22,
        Parent = Content,
    })
    Corner(b, UDim.new(0, 7))
    local lbl = Create("TextLabel", {
        Size = UDim2.new(1, -52, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = txt,
        TextColor3 = T.Text,
        TextSize = S.CompactMode and 11 or 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
        Parent = b,
    })
    local sw = Create("Frame", {
        Size = UDim2.fromOffset(34, 18),
        Position = UDim2.new(1, -42, 0.5, -9),
        BackgroundColor3 = Color3.fromRGB(50, 50, 62),
        ZIndex = 23,
        Parent = b,
    })
    Corner(sw, UDim.new(1, 0))
    local dot = Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = Color3.fromRGB(235, 238, 248),
        ZIndex = 24,
        Parent = sw,
    })
    Corner(dot, UDim.new(1, 0))

    reg(b, "BackgroundColor3", "Sec")
    reg(lbl, "TextColor3", "Text")
    reg(sw, "BackgroundColor3", "SwitchDynamic", function() return st.v end)

    local function apply(inst)
        local col = st.v and T.Accent or Color3.fromRGB(50, 50, 62)
        local pos = st.v and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2)
        if inst then
            sw.BackgroundColor3 = col
            dot.Position = pos
        else
            Play(sw, TweenInfo.new(0.14), { BackgroundColor3 = col })
            Play(dot, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = pos })
        end
    end
    apply(true)

    b.MouseButton1Click:Connect(function()
        playSound("click")
        st.v = not st.v
        apply(false)
        if cb then
            local ok, err = pcall(cb, st.v)
            if not ok then
                pushDiag("ERR", "Toggle cb: " .. tostring(err))
                warn(err)
            end
        end
        autoSaveTick()
    end)
    return b, st
end

local function Number(txt, initial, minV, maxV, cb)
    local lastValid = initial
    local h = rowHeight(30, 25)
    local f = Create("Frame", {
        Size = UDim2.new(1, 0, 0, h),
        BackgroundColor3 = T.Sec,
        ZIndex = 22,
        Parent = Content,
    })
    Corner(f, UDim.new(0, 7))
    local lbl = Create("TextLabel", {
        Size = UDim2.new(1, -74, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = txt,
        TextColor3 = T.Text,
        TextSize = S.CompactMode and 11 or 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
        Parent = f,
    })
    local box = Create("TextBox", {
        Size = UDim2.fromOffset(58, 22),
        Position = UDim2.new(1, -66, 0.5, -11),
        BackgroundColor3 = T.Bg,
        Text = tostring(initial),
        TextColor3 = T.Accent,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ClearTextOnFocus = false,
        ZIndex = 23,
        Parent = f,
    })
    Corner(box, UDim.new(0, 5))
    reg(f, "BackgroundColor3", "Sec")
    reg(lbl, "TextColor3", "Text")
    reg(box, "BackgroundColor3", "Bg")
    reg(box, "TextColor3", "Accent")

    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if not n then
            box.Text = tostring(lastValid)
            return
        end
        n = math.clamp(n, minV, maxV)
        lastValid = n
        box.Text = tostring(n)
        if cb then
            local ok, err = pcall(cb, n)
            if not ok then
                pushDiag("ERR", "Number cb: " .. tostring(err))
                warn(err)
            end
        end
        autoSaveTick()
    end)
    return f
end

local function Slider(txt, initial, minV, maxV, cb)
    local h = rowHeight(46, 40)
    local frame = Create("Frame", {
        Size = UDim2.new(1, 0, 0, h),
        BackgroundColor3 = T.Sec,
        ZIndex = 22,
        Parent = Content,
    })
    Corner(frame, UDim.new(0, 7))
    local lbl = Create("TextLabel", {
        Size = UDim2.new(0.6, -10, 0, 20),
        Position = UDim2.fromOffset(10, 2),
        BackgroundTransparency = 1,
        Text = txt,
        TextColor3 = T.Text,
        TextSize = S.CompactMode and 11 or 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 23,
        Parent = frame,
    })
    local valLbl = Create("TextLabel", {
        Size = UDim2.new(0.4, -10, 0, 20),
        Position = UDim2.new(0.6, 0, 0, 2),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = T.Accent,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 23,
        Parent = frame,
    })
    local trackY = S.CompactMode and 24 or 28
    local track = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 8),
        Position = UDim2.fromOffset(10, trackY),
        BackgroundColor3 = Color3.fromRGB(40, 44, 56),
        BorderSizePixel = 0,
        ZIndex = 23,
        Parent = frame,
    })
    Corner(track, UDim.new(1, 0))
    local fill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
        ZIndex = 24,
        Parent = track,
    })
    Corner(fill, UDim.new(1, 0))
    local knob = Create("Frame", {
        Size = UDim2.fromOffset(18, 18),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = Color3.fromRGB(242, 245, 255),
        BorderSizePixel = 0,
        ZIndex = 25,
        Parent = track,
    })
    Corner(knob, UDim.new(1, 0))
    local kStroke = Stroke(knob, T.Accent, 2, 0)
    local hit = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        Position = UDim2.fromOffset(0, -13),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 26,
        Parent = track,
    })

    reg(frame, "BackgroundColor3", "Sec")
    reg(lbl, "TextColor3", "Text")
    reg(valLbl, "TextColor3", "Accent")
    reg(fill, "BackgroundColor3", "Accent")
    reg(kStroke, "Color", "Accent")

    local value = math.clamp(initial, minV, maxV)
    local dragging = false
    local function fmt(v)
        return (math.abs(v % 1) < 1e-4) and string.format("%d", math.floor(v + 0.5)) or string.format("%.2f", v)
    end
    local function sync()
        local r = (value - minV) / math.max(maxV - minV, 1)
        fill.Size = UDim2.new(r, 0, 1, 0)
        knob.Position = UDim2.new(r, 0, 0.5, 0)
        valLbl.Text = fmt(value) .. "/" .. fmt(maxV)
    end
    local function setX(x)
        local w = track.AbsoluteSize.X
        if w <= 0 then return end
        value = minV + math.clamp((x - track.AbsolutePosition.X) / w, 0, 1) * (maxV - minV)
        sync()
        if cb then
            local ok, err = pcall(cb, value)
            if not ok then
                pushDiag("ERR", "Slider cb: " .. tostring(err))
                warn(err)
            end
        end
    end

    hit.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            playSound("click")
            knob.Size = UDim2.fromOffset(22, 22)
            setX(inp.Position.X)
        end
    end)
    bind(UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            setX(inp.Position.X)
        end
    end))
    bind(UIS.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            knob.Size = UDim2.fromOffset(18, 18)
            autoSaveTick()
        end
    end))
    sync()
    return frame
end

local function Segmented(txt, opts, initial, cb)
    local h = rowHeight(34, 28)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, h),
        BackgroundColor3 = T.Sec,
        ZIndex = 22,
        Parent = Content,
    })
    Corner(row, UDim.new(0, 7))
    local hasLbl = txt and #txt > 0
    local startX = hasLbl and 0.44 or 0.02
    local areaW = hasLbl and 0.54 or 0.96
    if hasLbl then
        local lbl = Create("TextLabel", {
            Size = UDim2.new(0.42, -10, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = txt,
            TextColor3 = T.Text,
            TextSize = S.CompactMode and 11 or 12,
            Font = Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 23,
            Parent = row,
        })
        reg(lbl, "TextColor3", "Text")
    end
    reg(row, "BackgroundColor3", "Sec")

    local cur, btns, n = initial, {}, #opts
    for i, opt in ipairs(opts) do
        local bw = (areaW - 0.02 * (n - 1)) / n
        local b = Create("TextButton", {
            Size = UDim2.new(bw, 0, 1, -6),
            Position = UDim2.new(startX + (i - 1) * (bw + 0.02), 0, 0, 3),
            BackgroundColor3 = (opt.value == cur) and T.Accent or Color3.fromRGB(36, 39, 48),
            Text = opt.label,
            TextColor3 = Color3.fromRGB(242, 244, 252),
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = false,
            ZIndex = 23,
            Parent = row,
        })
        Corner(b, UDim.new(0, 5))
        btns[opt.value] = b
        b.MouseButton1Click:Connect(function()
            playSound("click")
            cur = opt.value
            for v, btn in pairs(btns) do
                btn.BackgroundColor3 = (v == cur) and T.Accent or Color3.fromRGB(36, 39, 48)
            end
            if cb then
                local ok, err = pcall(cb, cur)
                if not ok then
                    pushDiag("ERR", "Segmented cb: " .. tostring(err))
                    warn(err)
                end
            end
            autoSaveTick()
        end)
    end
end

--// ---------------- FOV & TRACER ----------------
local FOV = Create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(200, 200),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 100,
    Active = false,
    Parent = GUI,
})
Corner(FOV, UDim.new(1, 0))
local FOVStroke = Stroke(FOV, T.Accent, 1.5, 0.15)
local FOVDot = Create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(4, 4),
    BackgroundColor3 = T.Accent,
    ZIndex = 101,
    Parent = FOV,
})
Corner(FOVDot, UDim.new(1, 0))
reg(FOVStroke, "Color", "Accent")
reg(FOVDot, "BackgroundColor3", "Accent")

UpdateFOV = function()
    FOV.Size = UDim2.fromOffset(S.AimFOV * 2, S.AimFOV * 2)
end

local TracerFrame = Create("Frame", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -60),
    Size = UDim2.fromOffset(2, 0),
    BackgroundColor3 = T.Accent,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 90,
    Parent = GUI,
})
reg(TracerFrame, "BackgroundColor3", "Accent")

--// ---------------- PLAYER & VISIBILITY CACHE ----------------
local CharCache, CachedPlayers, VisCache = {}, {}, {}

local function populateChar(plr, c)
    if not c or not c.Parent or not c:IsDescendantOf(workspace) then
        CharCache[plr] = nil
        return nil
    end
    local root = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso")
    local head = c:FindFirstChild("Head")
    local torso = c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or head
    local entry = {
        char = c,
        root = root,
        hum = c:FindFirstChildOfClass("Humanoid"),
        head = head,
        torso = torso,
        _t = os.clock(),
    }
    CharCache[plr] = entry
    return entry
end

local removeESP

local function watchPlayer(plr)
    if plr == LP then return end
    populateChar(plr, plr.Character)
    bind(plr.CharacterAdded:Connect(function(c)
        populateChar(plr, c)
        bindTask(task.delay(0.25, function()
            if scriptActive and plr and plr.Parent and plr.Character == c then
                populateChar(plr, c)
            end
        end))
    end))
    bind(plr.CharacterRemoving:Connect(function()
        CharCache[plr] = nil
    end))
end

for _, p in ipairs(Players:GetPlayers()) do
    watchPlayer(p)
    if p ~= LP then table.insert(CachedPlayers, p) end
end
bind(Players.PlayerAdded:Connect(function(p)
    watchPlayer(p)
    if p ~= LP then table.insert(CachedPlayers, p) end
end))
bind(Players.PlayerRemoving:Connect(function(p)
    CharCache[p] = nil
    VisCache[p] = nil
    for i, cp in ipairs(CachedPlayers) do
        if cp == p then table.remove(CachedPlayers, i) break end
    end
    if removeESP then removeESP(p) end
end))

local function getCharData(plr)
    local d = CharCache[plr]
    if not d or not d.char or not d.char.Parent then
        return (plr and plr.Character and plr.Character.Parent) and populateChar(plr, plr.Character) or nil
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

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local filterList = { Camera }
if LP.Character then table.insert(filterList, LP.Character) end
bind(LP.CharacterAdded:Connect(function(c)
    filterList = { Camera, c }
end))

local function isVisible(plr, char, part)
    if not S.WallCheck then return true end
    if not char or not Camera or not part then return false end
    local now, c = os.clock(), VisCache[plr]
    if c and (now - c.t) < 0.12 then return c.v end
    filterList[1] = Camera
    rayParams.FilterDescendantsInstances = filterList
    local camPos = Camera.CFrame.Position
    local hit = workspace:Raycast(camPos, part.Position - camPos, rayParams)
    local v = (not hit) or hit.Instance:IsDescendantOf(char)
    VisCache[plr] = { t = now, v = v }
    return v
end

--// ---------------- AIM ----------------
local LockedTarget, HoldActive, LastTargetSwitch = nil, false, 0
local lastCamDir, flickCount, lastFlickTime, unlockUntil = nil, 0, 0, 0
local autoShootTick, isShooting, lastFindTime = 0, false, 0

local function getAimPart(d)
    if not d then return nil end
    return S.TargetPart == "Torso" and (d.torso or d.head or d.root) or (d.head or d.torso or d.root)
end

local function shootCenter()
    if isShooting or not scriptActive or not Camera then return end
    isShooting = true
    local vp = Camera.ViewportSize
    local pos = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    bindTask(task.spawn(function()
        pcall(function()
            VirtualUser:Button1Down(pos)
            task.wait(0.01)
            VirtualUser:Button1Up(pos)
        end)
        isShooting = false
    end))
end

local function findTarget()
    if not Camera then return nil end
    local best, bestScore, camPos = nil, math.huge, Camera.CFrame.Position
    local vp = Camera.ViewportSize
    local cx, cy = vp.X * 0.5, vp.Y * 0.5
    local fovSq, rangeSq = S.AimFOV * S.AimFOV, S.AimRange * S.AimRange
    for _, plr in ipairs(CachedPlayers) do
        if isEnemy(plr) then
            local d = getCharData(plr)
            local part = isTargetable(plr, d) and getAimPart(d)
            if part then
                local off = part.Position - camPos
                if off:Dot(off) <= rangeSq and isVisible(plr, d.char, part) then
                    local sp, onScr = Camera:WorldToViewportPoint(part.Position)
                    if onScr and sp.Z > 0 then
                        local dx, dy = sp.X - cx, sp.Y - cy
                        local dSq = dx * dx + dy * dy
                        if dSq <= fovSq then
                            local sc = math.sqrt(dSq) + math.sqrt(off:Dot(off)) * 0.05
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
    local d = getCharData(plr)
    local part = isTargetable(plr, d) and getAimPart(d)
    if not part then return false end
    local off = part.Position - Camera.CFrame.Position
    return off:Dot(off) <= (S.AimRange * S.AimRange) and isVisible(plr, d.char, part)
end

local function updateFlick()
    if not S.FlickRelease or not Camera then return end
    local dir, now = Camera.CFrame.LookVector, os.clock()
    if lastCamDir and math.acos(math.clamp(lastCamDir:Dot(dir), -1, 1)) > math.rad(25) then
        if (now - lastFlickTime) > 1.0 then flickCount = 0 end
        flickCount += 1
        lastFlickTime = now
        if flickCount >= 2 then
            LockedTarget, unlockUntil, flickCount = nil, now + 1.0, 0
        end
    elseif (now - lastFlickTime) > 1.0 then
        flickCount = 0
    end
    lastCamDir = dir
end

local function aimApply(dt)
    local active = S.Aim and (not S.HoldToAim or HoldActive)
    FOV.Visible = active
    if not (active and Camera) then
        LockedTarget, lastCamDir = nil, nil
        return
    end
    if LockedTarget and not validTarget(LockedTarget) then
        LockedTarget = nil
    end
    updateFlick()
    local now = os.clock()
    if now < unlockUntil then return end

    if ((not S.StickyTarget) or (not LockedTarget) or (now - LastTargetSwitch) > 0.15) and (now - lastFindTime) >= 0.12 then
        lastFindTime = now
        local nt = findTarget()
        if nt and nt ~= LockedTarget and not (S.StickyTarget and LockedTarget and validTarget(LockedTarget)) then
            LockedTarget, LastTargetSwitch = nt, now
        end
    end

    if LockedTarget then
        local d = getCharData(LockedTarget)
        local part = isTargetable(LockedTarget, d) and getAimPart(d)
        if not part then LockedTarget = nil return end
        local camPos = Camera.CFrame.Position
        local aimPos = S.Prediction > 0
            and (part.Position + part.AssemblyLinearVelocity * (S.Prediction * ((part.Position - camPos).Magnitude / 500)))
            or part.Position
        local desiredCam = CFrame.lookAt(camPos, aimPos)
        if S.InstantSnap or S.AimSmooth >= 0.99 then
            Camera.CFrame = desiredCam
        else
            Camera.CFrame = Camera.CFrame:Lerp(desiredCam, math.clamp(1 - math.exp(-S.AimSmooth * 60 * dt), 0, 1))
        end

        if S.AutoShoot and (now - autoShootTick) >= 0.06 then
            autoShootTick = now
            shootCenter()
        end

        if S.RotateCharacter and LP.Character then
            local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local look = Vector3.new(aimPos.X, hrp.Position.Y, aimPos.Z)
                if (look - hrp.Position).Magnitude > 1e-4 then
                    local a = math.clamp(1 - math.exp(-S.CharSmooth * 60 * dt), 0, 1)
                    hrp.CFrame = CFrame.new(hrp.Position) * hrp.CFrame.Rotation:Lerp(CFrame.lookAt(hrp.Position, look).Rotation, a)
                end
            end
        end
    end
end

--// ---------------- ESP & VISUALS + MONITORING ----------------
local espFolder = Create("Folder", { Name = "AD_ESP_v70", Parent = PARENT })
local ESPData = {}
local BOX_COLOR, NAME_COLOR = Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 240, 240)
local HL_COLORS = {
    Color3.new(1, 1, 0.2),
    Color3.new(1, 0.7, 0.2),
    Color3.new(1, 0.4, 0.2),
    Color3.new(1, 0.2, 0.2),
    Color3.new(0.9, 0.1, 0.1),
}

removeESP = function(plr)
    local d = ESPData[plr]
    if not d then return end
    for _, obj in pairs(d) do
        if typeof(obj) == "Instance" then pcall(function() obj:Destroy() end) end
    end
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

local function updateTracer(target)
    if not S.Tracer or not S.ESP or not target or not Camera or not isEnemy(target) or not isTargetable(target) then
        TracerFrame.Visible = false
        return
    end
    local part = getAimPart(getCharData(target))
    if not part then TracerFrame.Visible = false return end
    local pos, onScr = Camera:WorldToViewportPoint(part.Position)
    if not onScr or pos.Z <= 0 then TracerFrame.Visible = false return end
    local vp = Camera.ViewportSize
    local ox, oy = vp.X * 0.5, vp.Y - 60
    local dx, dy = pos.X - ox, pos.Y - oy
    local len = math.sqrt(dx * dx + dy * dy)
    if len <= 1 then TracerFrame.Visible = false return end
    TracerFrame.Size = UDim2.fromOffset(2, len)
    TracerFrame.Position = UDim2.fromOffset(ox, oy)
    TracerFrame.Rotation = math.deg(math.atan2(dy, dx)) + 90
    TracerFrame.Visible = true
end

local fpsLabel = Create("TextLabel", { Size=UDim2.fromOffset(120,20), Position=UDim2.new(0,10,0,10), BackgroundTransparency=1, Text="FPS: --", TextColor3=Color3.fromRGB(0,255,120), TextSize=13, Font=Enum.Font.Code, TextXAlignment=Enum.TextXAlignment.Left, Visible=false, ZIndex=80, Parent=GUI })
local pingLabel = Create("TextLabel", { Size=UDim2.fromOffset(120,20), Position=UDim2.new(0,10,0,30), BackgroundTransparency=1, Text="Ping: -- ms", TextColor3=Color3.fromRGB(255,225,80), TextSize=13, Font=Enum.Font.Code, TextXAlignment=Enum.TextXAlignment.Left, Visible=false, ZIndex=80, Parent=GUI })
local watermarkLabel = Create("TextLabel", { Size=UDim2.fromOffset(200,20), Position=UDim2.new(1,-210,0,10), BackgroundTransparency=1, Text="AD v7.0", TextColor3=Color3.fromRGB(215,215,255), TextSize=13, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Right, Visible=false, ZIndex=80, Parent=GUI })

local monitorPanel = Create("Frame", {
    Name = "AD_MonitorPanel",
    Size = UDim2.fromOffset(220, 96),
    Position = UDim2.new(0, 10, 0, 56),
    BackgroundColor3 = T.Sec,
    BackgroundTransparency = 0.14,
    Visible = false,
    ZIndex = 78,
    Parent = GUI,
})
Corner(monitorPanel, UDim.new(0, 8))
local monStroke = Stroke(monitorPanel, T.Accent, 1, 0.4)
local monText = Create("TextLabel", {
    Size = UDim2.new(1, -12, 1, -8),
    Position = UDim2.fromOffset(6, 4),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = T.Text,
    TextSize = 11,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    ZIndex = 79,
    Parent = monitorPanel,
})
reg(monitorPanel, "BackgroundColor3", "Sec")
reg(monStroke, "Color", "Accent")
reg(monText, "TextColor3", "Text")

local currentFps = 0
local currentPingMs = 0

local function countAliveTemp()
    local alive = 0
    for _, o in ipairs(tempObjects) do
        if o and o.Parent then alive += 1 end
    end
    return alive
end

local function refreshMonitorText()
    if not S.ShowMonitor or not monitorPanel.Visible then return end
    local up = math.floor(os.clock() - startClock)
    local mm = math.floor(up / 60)
    local ss = up % 60
    local lastErr = diagLogs[#diagLogs] or "[OK] No errors"
    monText.Text = string.format(
        "FPS: %d | Ping: %d ms\nUp: %02d:%02d | GUI: %s\nUI elems: %d | Conns: %d\n%s",
        currentFps,
        currentPingMs,
        mm,
        ss,
        (GUI and GUI.Parent and Main.Visible) and "OPEN" or "MIN",
        countAliveTemp(),
        #conns,
        lastErr
    )
end

bindTask(task.spawn(function()
    while scriptActive and GUI and GUI.Parent do
        local frames, t0 = 0, os.clock()
        while scriptActive and (os.clock() - t0) < 1 do
            RunService.RenderStepped:Wait()
            frames += 1
        end
        currentFps = frames
        if scriptActive then
            if S.ShowFPS then fpsLabel.Text = "FPS: " .. currentFps end
            if S.ShowMonitor then refreshMonitorText() end
        end
    end
end))

bindTask(task.spawn(function()
    while scriptActive and GUI and GUI.Parent do
        if S.ShowPing or S.ShowMonitor then
            local ok, p = pcall(function() return LP:GetNetworkPing() end)
            if ok and type(p) == "number" then
                currentPingMs = math.floor(p * 1000)
                if S.ShowPing then
                    pingLabel.Text = string.format("Ping: %d ms", currentPingMs)
                end
            end
        end
        if S.ShowMonitor then refreshMonitorText() end
        task.wait(1)
    end
end))

--// ---------------- FLY, LIGHTING & STATS ----------------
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
    flyBV = Create("BodyVelocity", { MaxForce=Vector3.new(1e5,1e5,1e5), P=5000, Velocity=Vector3.zero, Parent=hrp })
    flyBG = Create("BodyGyro", { MaxTorque=Vector3.new(1e5,1e5,1e5), P=12000, D=200, Parent=hrp })
end
bind(LP.CharacterAdded:Connect(function()
    if S.FlyEnabled then
        bindTask(task.delay(0.3, function()
            if scriptActive and S.FlyEnabled then startFly() end
        end))
    end
end))
bind(LP.CharacterRemoving:Connect(stopFly))

local origLighting
local function captureLightingOnce()
    if not origLighting then
        origLighting = {
            Brightness = Lighting.Brightness,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
        }
    end
end
captureLightingOnce()

applyLighting = function()
    captureLightingOnce()
    if S.BrightBoost then
        local a = S.LevelValue / 255
        local c = Color3.new(a, a, a)
        Lighting.Brightness = S.BrightValue
        Lighting.Ambient = c
        Lighting.OutdoorAmbient = c
    else
        Lighting.Brightness = origLighting.Brightness
        Lighting.Ambient = origLighting.Ambient
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
    end
end

local noclipCache, noclipApplied = {}, false
local origWS, origJP, origUJP = nil, nil, nil
local speedApplied, jumpApplied = false, false

local function capSpeed(h)
    if h and origWS == nil and h.WalkSpeed > 0 then origWS = h.WalkSpeed end
end
local function capJump(h)
    if h then
        if origJP == nil then origJP = h.JumpPower end
        if origUJP == nil then origUJP = h.UseJumpPower end
    end
end
local function restoreStats(h)
    if not h then return end
    if speedApplied and origWS then h.WalkSpeed = origWS; speedApplied = false end
    if jumpApplied then
        if origUJP ~= nil then h.UseJumpPower = origUJP end
        if origJP ~= nil then h.JumpPower = origJP end
        jumpApplied = false
    end
end
local function setNoClip(st)
    local char = LP.Character
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            if st then
                if noclipCache[d] == nil then noclipCache[d] = d.CanCollide end
                d.CanCollide = false
            elseif noclipCache[d] ~= nil then
                d.CanCollide = noclipCache[d]
            end
        end
    end
    if not st then table.clear(noclipCache) end
end

bind(LP.CharacterRemoving:Connect(function()
    table.clear(noclipCache)
    noclipApplied, speedApplied, jumpApplied = false, false, false
    origWS, origJP, origUJP = nil, nil, nil
end))

bind(UIS.InputBegan:Connect(function(inp, proc)
    if not proc and S.HoldToAim and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) then
        HoldActive = true
    end
end))
bind(UIS.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        HoldActive = false
    end
end))

--// ---------------- REALTIME LOOPS ----------------
local accumText, accumHP, accumTracer = 0, 0, 0
local espIndex, tracerTarget = 1, nil
local HL_MAX_SQ = 250 * 250

bind(RunService.RenderStepped:Connect(function(dt)
    if not scriptActive then return end
    local cdt = math.min(dt, 0.05)
    aimApply(cdt)

    accumTracer += cdt
    if accumTracer >= (1 / 60) then
        accumTracer = 0
        if S.Tracer and S.ESP and tracerTarget then
            updateTracer(tracerTarget)
        else
            TracerFrame.Visible = false
        end
    end

    if S.ESP then
        if tracerTarget then
            local td = ESPData[tracerTarget]
            if not td or not td.Info.Enabled or not isEnemy(tracerTarget) or not isTargetable(tracerTarget) then
                tracerTarget = nil
            end
        end
        local total = #CachedPlayers
        if total > 0 and Camera then
            local camPos, maxSq = Camera.CFrame.Position, S.MaxDistance * S.MaxDistance
            for _ = 1, math.min(3, total) do
                if espIndex > total then espIndex = 1 end
                local plr = CachedPlayers[espIndex]
                espIndex += 1
                local d = plr and ESPData[plr]
                if d then
                    local cd = getCharData(plr)
                    local root, char = cd and cd.root, cd and cd.char
                    if not isEnemy(plr) or not isTargetable(plr, cd) or not root or not char then
                        d.Info.Enabled, d.Highlight.Enabled, d.Box.Visible = false, false, false
                        if tracerTarget == plr then tracerTarget = nil end
                    else
                        local off = root.Position - camPos
                        local dSq = off:Dot(off)
                        if dSq > maxSq then
                            d.Info.Enabled, d.Highlight.Enabled, d.Box.Visible = false, false, false
                            if tracerTarget == plr then tracerTarget = nil end
                        else
                            local dist = math.sqrt(dSq)
                            d._lastDist = dist
                            local useHL = S.Highlight and dSq <= HL_MAX_SQ
                            d.Highlight.Enabled, d.Highlight.Adornee = useHL, useHL and char or nil
                            d.Box.Visible, d.Box.Adornee = S.Box, S.Box and root or nil
                            d.Info.Enabled, d.Info.Adornee = true, cd.head or root
                            if S.Tracer and (not tracerTarget or not ESPData[tracerTarget] or not ESPData[tracerTarget].Info.Enabled or dist < (ESPData[tracerTarget]._lastDist or math.huge)) then
                                tracerTarget = plr
                            end
                        end
                    end
                end
            end
        end
    else
        for _, d in pairs(ESPData) do
            d.Info.Enabled, d.Highlight.Enabled, d.Box.Visible = false, false, false
        end
        tracerTarget = nil
    end

    accumText += cdt
    if accumText >= 0.1 and S.ESP then
        accumText = 0
        for plr, d in pairs(ESPData) do
            if d.Info.Enabled then
                d.Name.Visible = S.Name
                if S.Name then d.Name.Text = plr.Name end
                d.Dist.Visible = S.Distance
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
                local cd = getCharData(plr)
                local hum = cd and cd.hum
                if hum then
                    if S.Health then
                        d.HPBack.Visible = true
                        local r = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        d.HPFill.Size = UDim2.fromScale(r, 1)
                        d.HPFill.BackgroundColor3 = r > 0.5 and Color3.fromRGB(60, 255, 100)
                            or r > 0.25 and Color3.fromRGB(255, 200, 60)
                            or Color3.fromRGB(255, 60, 60)
                    else
                        d.HPBack.Visible = false
                    end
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
    if not scriptActive then return end
    local cdt = math.min(dt, 0.05)
    if S.FlyEnabled then
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hrp and hum and Camera then
            if not flyBV or not flyBG or flyBV.Parent ~= hrp then startFly() end
            if flyBV and flyBG and flyBV.Parent == hrp then
                local move, look = hum.MoveDirection, Camera.CFrame.LookVector
                local tv = Vector3.zero
                if move.Magnitude > 0.05 then
                    tv = move.Unit * S.FlySpeed
                    local flat = Vector3.new(look.X, 0, look.Z)
                    if flat.Magnitude > 0.01 then
                        local dot = move:Dot(flat.Unit)
                        if dot > 0.1 then tv += Vector3.new(0, look.Y * S.FlySpeed * dot, 0) end
                    end
                end
                flyVel = flyVel:Lerp(tv, math.clamp(cdt * 12, 0, 1))
                flyBV.Velocity, flyBG.CFrame = flyVel, Camera.CFrame
            end
        end
    elseif flyBV or flyBG then
        stopFly()
    end
end))

bind(RunService.Stepped:Connect(function()
    if not scriptActive then return end
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if S.SpeedBoost then
        capSpeed(hum); speedApplied = true
        if hum.WalkSpeed ~= S.SpeedValue then hum.WalkSpeed = S.SpeedValue end
    elseif speedApplied and origWS then
        if hum.WalkSpeed ~= origWS then hum.WalkSpeed = origWS end
        speedApplied = false
    end

    if S.JumpBoost then
        capJump(hum); jumpApplied = true
        if not hum.UseJumpPower then hum.UseJumpPower = true end
        if hum.JumpPower ~= S.JumpValue then hum.JumpPower = S.JumpValue end
    elseif jumpApplied then
        if origUJP ~= nil and hum.UseJumpPower ~= origUJP then hum.UseJumpPower = origUJP end
        if origJP ~= nil and hum.JumpPower ~= origJP then hum.JumpPower = origJP end
        jumpApplied = false
    end

    if S.NoClip and not noclipApplied then
        setNoClip(true); noclipApplied = true
    elseif not S.NoClip and noclipApplied then
        setNoClip(false); noclipApplied = false
    end
end))

--// ---------------- PAGES ----------------
local AimPage, ESPPage, VisualsPage, FlyPage, MiscPage, FriendPage, SettingsPage

local function enterTab()
    playSound("tab")
    Content.CanvasPosition = Vector2.zero
    Content.Position = UDim2.fromOffset(11, 46)
    Play(Content, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(5, 46),
    })
end

FriendPage = function()
    Clear(); Title.Text, Back.Visible = L("title_friends"), true
    Section(L("sec_friends"))
    Info(L("friends_add_hint"))
    Info(L("friends_saved") .. (StorageBackend or "memory"))
    local box = Create("TextBox", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = T.Sec,
        Text = "",
        PlaceholderText = "Nickname",
        TextColor3 = T.Text,
        PlaceholderColor3 = Color3.fromRGB(150, 150, 165),
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        ClearTextOnFocus = false,
        ZIndex = 22,
        Parent = Content,
    })
    Corner(box, UDim.new(0, 7))
    reg(box, "BackgroundColor3", "Sec"); reg(box, "TextColor3", "Text")

    Button(L("friends_add"), function()
        local name = box.Text
        if name and #name > 0 then
            local norm, exists = normName(name), false
            for fn in pairs(Friends) do
                if normName(fn) == norm then exists = true break end
            end
            if not exists then
                Friends[name] = true
                saveFriends()
                box.Text = ""
                notify(name, 1.5)
            else
                box.Text = L("friends_exists")
            end
            FriendPage()
        end
    end)

    Section(L("friends_list"))
    local any = false
    for name in pairs(Friends) do
        any = true
        local row = Create("Frame", { Size=UDim2.new(1,0,0,32), BackgroundColor3=T.Sec, ZIndex=22, Parent=Content })
        Corner(row, UDim.new(0, 7)); reg(row, "BackgroundColor3", "Sec")
        local nl = Create("TextLabel", { Size=UDim2.new(1,-52,1,0), Position=UDim2.fromOffset(10,0), BackgroundTransparency=1, Text=name, TextColor3=T.Text, TextSize=12, Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=23, Parent=row })
        reg(nl, "TextColor3", "Text")
        local rem = Create("TextButton", { Size=UDim2.fromOffset(38,22), Position=UDim2.new(1,-46,0.5,-11), BackgroundColor3=Color3.fromRGB(235,62,88), Text="×", TextColor3=Color3.fromRGB(255,255,255), TextSize=14, Font=Enum.Font.GothamBold, AutoButtonColor=false, ZIndex=23, Parent=row })
        Corner(rem, UDim.new(0, 5))
        rem.MouseButton1Click:Connect(function()
            playSound("click")
            Friends[name] = nil
            saveFriends()
            FriendPage()
        end)
    end
    if not any then
        Create("TextLabel", { Size=UDim2.new(1,0,0,22), BackgroundTransparency=1, Text=L("friends_empty"), TextColor3=Color3.fromRGB(150,150,165), TextSize=12, Font=Enum.Font.Gotham, ZIndex=22, Parent=Content })
    end
    enterTab()
end

MainPage = function()
    Clear(); Title.Text, Back.Visible = "AD v7.0", false
    Section(L("sec_main"))
    local pages = {
        { L("btn_aim"), AimPage },
        { L("btn_esp"), ESPPage },
        { L("btn_visuals"), VisualsPage },
        { L("btn_fly"), FlyPage },
        { L("btn_misc"), MiscPage },
        { L("btn_friends"), FriendPage },
        { L("btn_settings"), SettingsPage },
    }
    for _, item in ipairs(pages) do Button(item[1], item[2]) end
    enterTab()
end

AimPage = function()
    Clear(); Title.Text, Back.Visible = L("title_aim"), true
    Info(L("aim_info")); Section(L("sec_aim_main"))
    Toggle(L("aim_enable"), S.Aim, function(v) S.Aim = v; if not v then LockedTarget = nil end end)
    Toggle(L("aim_hold"), S.HoldToAim, function(v) S.HoldToAim = v end)
    Toggle(L("aim_sticky"), S.StickyTarget, function(v) S.StickyTarget = v end)
    Toggle(L("aim_wallcheck"), S.WallCheck, function(v) S.WallCheck = v; table.clear(VisCache) end)
    Toggle(L("aim_rotate_char"), S.RotateCharacter, function(v) S.RotateCharacter = v end)
    Toggle(L("aim_flick"), S.FlickRelease, function(v) S.FlickRelease = v end)
    Toggle(L("aim_auto"), S.AutoShoot, function(v) S.AutoShoot = v end)
    Toggle(L("aim_instant"), S.InstantSnap, function(v) S.InstantSnap = v end)
    Info(L("aim_flick_info")); Section(L("sec_aim_params"))
    Number(L("aim_range"), S.AimRange, 10, 5000, function(v) S.AimRange = v end)
    Number(L("aim_fov"), S.AimFOV, 20, 1000, function(v) S.AimFOV = v; UpdateFOV() end)
    Slider(L("aim_speed"), math.floor(S.AimSmooth * 100), 0, 100, function(v) S.AimSmooth = math.clamp(v / 100, 0.01, 1) end)
    Number(L("aim_body_smooth"), S.CharSmooth, 0.05, 1, function(v) S.CharSmooth = v end)
    Number(L("aim_prediction"), S.Prediction, 0, 0.5, function(v) S.Prediction = v end)
    Segmented(L("aim_part"), {
        { label = L("aim_part_head"), value = "Head" },
        { label = L("aim_part_torso"), value = "Torso" },
    }, S.TargetPart, function(v) S.TargetPart = v end)
    enterTab()
end

ESPPage = function()
    Clear(); Title.Text, Back.Visible = L("title_esp"), true
    Section(L("sec_esp_show"))
    Toggle(L("esp_enable"), S.ESP, function(v) S.ESP = v end)
    Toggle(L("esp_box"), S.Box, function(v) S.Box = v end)
    Toggle(L("esp_highlight"), S.Highlight, function(v) S.Highlight = v end)
    Toggle(L("esp_name"), S.Name, function(v) S.Name = v end)
    Toggle(L("esp_health"), S.Health, function(v) S.Health = v end)
    Toggle(L("esp_distance"), S.Distance, function(v) S.Distance = v end)
    Toggle(L("esp_tracer"), S.Tracer, function(v) S.Tracer = v end)
    Section(L("sec_esp_params"))
    Number(L("esp_max_dist"), S.MaxDistance, 50, 5000, function(v)
        S.MaxDistance = v
        for _, d in pairs(ESPData) do d.Info.MaxDistance = v end
    end)
    enterTab()
end

VisualsPage = function()
    Clear(); Title.Text, Back.Visible = L("title_visuals"), true
    Section(L("sec_visuals"))
    Toggle(L("visual_fps"), S.ShowFPS, function(v) S.ShowFPS = v; fpsLabel.Visible = v end)
    Toggle(L("visual_ping"), S.ShowPing, function(v) S.ShowPing = v; pingLabel.Visible = v end)
    Toggle(L("visual_watermark"), S.ShowWatermark, function(v) S.ShowWatermark = v; watermarkLabel.Visible = v end)
    Toggle(L("visual_monitor"), S.ShowMonitor, function(v)
        S.ShowMonitor = v
        monitorPanel.Visible = v
        if v then refreshMonitorText() end
    end)
    enterTab()
end

FlyPage = function()
    Clear(); Title.Text, Back.Visible = L("title_fly"), true
    Section(L("sec_fly"))
    Toggle(L("fly_enable"), S.FlyEnabled, function(v) S.FlyEnabled = v; if v then startFly() else stopFly() end end)
    Slider(L("fly_speed"), S.FlySpeed, 10, 300, function(v) S.FlySpeed = v end)
    Info(L("friends_fly_info"))
    enterTab()
end

MiscPage = function()
    Clear(); Title.Text, Back.Visible = L("title_misc"), true
    Section(L("sec_speed"))
    Toggle(L("misc_speed_boost"), S.SpeedBoost, function(v)
        S.SpeedBoost = v
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if v then capSpeed(h) elseif h and origWS then h.WalkSpeed = origWS; speedApplied = false end
    end)
    Number(L("misc_speed_value"), S.SpeedValue, 16, 500, function(v) S.SpeedValue = v end)
    Section(L("sec_jump"))
    Toggle(L("misc_jump_boost"), S.JumpBoost, function(v)
        S.JumpBoost = v
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if v then capJump(h) elseif h then
            if origUJP ~= nil then h.UseJumpPower = origUJP end
            if origJP ~= nil then h.JumpPower = origJP end
            jumpApplied = false
        end
    end)
    Number(L("misc_jump_value"), S.JumpValue, 50, 1000, function(v) S.JumpValue = v end)
    Section(L("sec_noclip"))
    Toggle(L("misc_noclip"), S.NoClip, function(v) S.NoClip = v end)
    Info(L("misc_noclip_info"))
    Section(L("sec_light"))
    Toggle(L("misc_bright"), S.BrightBoost, function(v) S.BrightBoost = v; applyLighting() end)
    Number(L("misc_bright_value"), S.BrightValue, 0, 5, function(v) S.BrightValue = v; if S.BrightBoost then applyLighting() end end)
    Number(L("misc_level_value"), S.LevelValue, 0, 255, function(v) S.LevelValue = v; if S.BrightBoost then applyLighting() end end)
    Info(L("misc_light_info"))
    enterTab()
end

SettingsPage = function()
    Clear(); Title.Text, Back.Visible = L("title_settings"), true

    Section(L("set_lang_label"))
    Segmented("", {
        { label = L("set_lang_en"), value = "EN" },
        { label = L("set_lang_ru"), value = "RU" },
    }, S.Lang, function(v)
        if S.Lang ~= v then S.Lang = v; SettingsPage() end
    end)

    Section(L("sec_ui_mode"))
    Toggle(L("ui_compact"), S.CompactMode, function(v)
        S.CompactMode = v
        applyLayoutMode()
        SettingsPage()
    end)

    Section(L("set_theme_label"))
    local row = Create("Frame", { Size=UDim2.new(1,0,0,46), BackgroundColor3=T.Sec, ZIndex=22, Parent=Content })
    Corner(row, UDim.new(0, 7)); reg(row, "BackgroundColor3", "Sec")
    local colorRow = Create("Frame", { Size=UDim2.new(1,-16,0,22), Position=UDim2.fromOffset(8,6), BackgroundTransparency=1, ZIndex=23, Parent=row })
    Create("UIListLayout", { FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder, Parent=colorRow })

    local previewLbl = Create("TextLabel", {
        Size = UDim2.new(1, -16, 0, 14),
        Position = UDim2.fromOffset(8, 30),
        BackgroundTransparency = 1,
        Text = "Theme: " .. CurrentTheme,
        TextColor3 = T.Accent2,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 23,
        Parent = row,
    })
    reg(previewLbl, "TextColor3", "Accent2")

    for i, name in ipairs(ThemeOrder) do
        local thData = Themes[name]
        local sw = Create("TextButton", {
            Size = UDim2.fromOffset(22, 22),
            BackgroundColor3 = thData.Accent,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = i,
            ZIndex = 24,
            Parent = colorRow,
        })
        Corner(sw, UDim.new(0, 6))
        if CurrentTheme == name then Stroke(sw, Color3.fromRGB(255, 255, 255), 2, 0) end
        sw.MouseEnter:Connect(function()
            previewLbl.Text = "Preview: " .. name
        end)
        sw.MouseLeave:Connect(function()
            previewLbl.Text = "Theme: " .. CurrentTheme
        end)
        sw.MouseButton1Click:Connect(function()
            playSound("click")
            CurrentTheme = name
            S.Theme = name
            applyTheme()
            autoSaveTick()
            SettingsPage()
        end)
    end

    Section(L("sec_custom_theme"))
    Number(L("custom_bg_r"), S.CustomBg[1], 0, 255, function(v) S.CustomBg[1] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)
    Number(L("custom_bg_g"), S.CustomBg[2], 0, 255, function(v) S.CustomBg[2] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)
    Number(L("custom_bg_b"), S.CustomBg[3], 0, 255, function(v) S.CustomBg[3] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)
    Number(L("custom_sec_r"), S.CustomSec[1], 0, 255, function(v) S.CustomSec[1] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)
    Number(L("custom_sec_g"), S.CustomSec[2], 0, 255, function(v) S.CustomSec[2] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)
    Number(L("custom_sec_b"), S.CustomSec[3], 0, 255, function(v) S.CustomSec[3] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)
    Number(L("custom_acc_r"), S.CustomAccent[1], 0, 255, function(v) S.CustomAccent[1] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)
    Number(L("custom_acc_g"), S.CustomAccent[2], 0, 255, function(v) S.CustomAccent[2] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)
    Number(L("custom_acc_b"), S.CustomAccent[3], 0, 255, function(v) S.CustomAccent[3] = v; if CurrentTheme == "Custom" then applyCustomColorsFromState(); applyTheme() end end)

    Section(L("sec_config"))
    Info(L("cfg_profile_hint"))
    local profBox = Create("TextBox", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = T.Sec,
        Text = S.ActiveProfile,
        TextColor3 = T.Accent,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        ClearTextOnFocus = false,
        ZIndex = 22,
        Parent = Content,
    })
    Corner(profBox, UDim.new(0, 7))
    reg(profBox, "BackgroundColor3", "Sec"); reg(profBox, "TextColor3", "Accent")
    profBox.FocusLost:Connect(function()
        S.ActiveProfile = sanitizeProfileName(profBox.Text)
        profBox.Text = S.ActiveProfile
    end)

    Toggle(L("cfg_autosave"), S.AutoSaveConfig, function(v) S.AutoSaveConfig = v end)
    Button(L("cfg_save"), function() saveConfig(profBox.Text, false) end)
    Button(L("cfg_load"), function()
        if loadConfig(profBox.Text, false) then SettingsPage() end
    end)
    Button(L("cfg_reset"), function()
        resetConfig(false)
        SettingsPage()
    end)

    Section(L("sec_sound"))
    Toggle(L("snd_enable"), S.SoundEnabled, function(v)
        S.SoundEnabled = v
        refreshSoundVolumes()
    end)
    Slider(L("snd_volume"), math.floor(S.SoundVolume * 100), 0, 100, function(v)
        S.SoundVolume = math.clamp(v / 100, 0, 1)
        refreshSoundVolumes()
    end)

    Section(L("sec_settings"))
    Info(L("set_info"))
    enterTab()
end

--// ---------------- DRAG & OPEN/CLOSE ----------------
local function makeDraggable(handle, target)
    local drag, dStart, sPos = false, nil, nil
    bind(handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            drag, dStart, sPos = true, inp.Position, target.Position
        end
    end))
    bind(handle.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end))
    bind(UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end))
    bind(UIS.InputChanged:Connect(function(inp)
        if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dStart
            target.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + delta.X, sPos.Y.Scale, sPos.Y.Offset + delta.Y)
            if target == Main then syncShadow() end
        end
    end))
end

makeDraggable(Header, Main)
makeDraggable(AD, AD)

local function setMenuOpen(openState)
    if openState then
        playSound("open")
        applyLayoutMode()
        Main.Visible = true
        shadowFrame.Visible = true
        MainScale.Scale = 0.92
        Play(MainScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 })
        MainPage()
    else
        playSound("close")
        Main.Visible = false
        shadowFrame.Visible = false
        MainScale.Scale = 1
    end
    if S.ShowMonitor then refreshMonitorText() end
end

Back.MouseButton1Click:Connect(function()
    playSound("click")
    MainPage()
end)
Close.MouseButton1Click:Connect(function()
    setMenuOpen(false)
end)
AD.MouseButton1Click:Connect(function()
    setMenuOpen(not Main.Visible)
end)

--// ---------------- INIT & CLEANUP ----------------
for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LP then createESP(plr) end
end
bind(Players.PlayerAdded:Connect(function(plr)
    if plr ~= LP then
        bindTask(task.delay(0.5, function()
            if scriptActive and plr and plr.Parent then createESP(plr) end
        end))
    end
end))

_G.__AD_CLEANUP = function()
    if cleanupRunning then return end
    cleanupRunning = true
    scriptActive = false

    pcall(function() VirtualUser:Button1Up(Vector2.zero) end)
    stopFly()
    setNoClip(false)
    table.clear(noclipCache)

    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() restoreStats(hum) end)
    end

    if origLighting then
        pcall(function()
            Lighting.Brightness = origLighting.Brightness
            Lighting.Ambient = origLighting.Ambient
            Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        end)
    end

    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(conns)

    for _, t in ipairs(tasks) do
        pcall(function() task.cancel(t) end)
    end
    table.clear(tasks)

    for plr in pairs(ESPData) do
        removeESP(plr)
    end
    table.clear(ESPData)
    table.clear(CharCache)
    table.clear(VisCache)
    table.clear(themedElements)

    for _, obj in ipairs(tempObjects) do
        if obj and obj.Parent then
            pcall(function() obj:Destroy() end)
        end
    end
    table.clear(tempObjects)

    pcall(function() if GUI and GUI.Parent then GUI:Destroy() end end)
    pcall(function() if espFolder and espFolder.Parent then espFolder:Destroy() end end)
    pcall(function() if soundFolder and soundFolder.Parent then soundFolder:Destroy() end end)

    _G.__AD_CLEANUP = nil
end

bind(GUI.Destroying:Connect(function()
    if not cleanupRunning and _G.__AD_CLEANUP then
        pcall(_G.__AD_CLEANUP)
    end
end))

UpdateFOV()
MainPage()
pushDiag("INFO", "AD v7.0 initialized")
print("[AD v7.0] loaded | storage:", StorageBackend or "memory")
