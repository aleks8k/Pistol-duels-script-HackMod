local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

if getgenv().PD_MENU_UNLOAD then
	pcall(getgenv().PD_MENU_UNLOAD)
end

getgenv().PD_MENU_UNLOAD = nil
getgenv().PD_MACLIB = nil
getgenv().PD_WINDOW = nil
getgenv().PD_CFG = nil
getgenv().PD_MISC = nil

getgenv().PD_INSTANCE_ID = tostring(os.clock()) .. "_" .. tostring(math.random(100000, 999999))
local INSTANCE_ID = getgenv().PD_INSTANCE_ID

getgenv().PD_ACTIVE = INSTANCE_ID

local MacLib = loadstring(game:HttpGet("https://github.com/biggaboy212/Maclib/releases/latest/download/maclib.txt"))()


local CFG = {
	espPlayers = false,
	espBots = false,
	espBox = true,
	espName = true,
	espHealth = true,
	espDist = true,
	espTeammates = true,
	chams = false,
	stretch = false,
	stretchValue = 100,
	aimbot = false,
	fov = 150,
	speed = 8,
	aimPart = "Голова",
	multipoint = false,
	multipointCount = 20,
	multipointSpread = 100,
	wallCheck = true,
	teamCheck = true,
	aimPlayers = true,
	aimBots = true,
	aimSpawn = false,
	aimDelay = 0,
	aimMode = 3,
	fovAimView = true,
	fovTriggerView = true,
	fovRageView = true,
	aimKey = Enum.UserInputType.MouseButton2,
	triggerbot = false,
	triggerFov = 90,
	triggerDelay = 80,
	triggerWallCheck = true,
	triggerTeamCheck = true,
	menuKey = Enum.KeyCode.Insert,
	noSpread = false,
	autoSlide = false,
	rage = false,
	rageFov = 400,
	ragePart = "Голова",
	rageTarget = "Ближе к прицелу",
	rageSilent = true,
	rageFire = true,
	rageScan = "Высокий",
	speedHack = false,
	speedValue = 60,
	noclip = false,
	fly = false,
	flySpeed = 60,
	highJump = false,
	jumpPower = 120,
	infiniteJump = false,
	thirdPerson = false,
	tpMode = "Сзади",
	tpDist = 8,
	tpKey = Enum.KeyCode.Z,
	tpActivate = "Переключение",
	antiAim = false,
	antiHead = "Нет",
	antiHeadAngle = 0,
	antiBody = "Нет",
	antiBodyAngle = 0,
	antiJitterHz = 6,
	antiSpinSpeed = 540,
	antiBodyJitterAngle = 90,
	antiHeadJitterAngle = 40,
}

getgenv().PD_CFG = CFG

local aimKeyDown = false
local aimToggleState = false
local antiJitterPhase = 0
local antiSpinAngle = 0
local antiHeadJitterPhase = 0
local antiRandHead = nil
local antiRandHeadTimer = 0
local antiRandBody = nil
local antiRandBodyTimer = 0
local speedSaved = nil
local noclipSaved = nil
local flySaved = nil
local jumpSaved = nil
local jumpCooldown = 0

local stretchBaseFov = nil

local ENEMY_COLOR = Color3.fromRGB(255, 60, 60)
local TEAM_COLOR = Color3.fromRGB(60, 140, 255)
local BOT_COLOR = Color3.fromRGB(255, 60, 60)

local Window = MacLib:Window({
	Title = "HackMod",
	Subtitle = "Project Delta • v1.0",
	Size = UDim2.fromOffset(1140, 765),
	DragStyle = 1,
	DisabledWindowControls = {},
	ShowUserInfo = false,
	Keybind = CFG.menuKey,
	AcrylicBlur = false,
})

Window:SetKeybind(Enum.KeyCode.Pause)

getgenv().PD_WINDOW = Window
getgenv().PD_MACLIB = MacLib

local Group = Window:TabGroup()
local TabLegit = Group:Tab({ Name = "Легит", Image = "rbxassetid://18821914323" })
local TabRage = Group:Tab({ Name = "Rage", Image = "rbxassetid://6034684930" })
local TabVisual = Group:Tab({ Name = "Визуал", Image = "rbxassetid://10734950309" })
local TabAnti = Group:Tab({ Name = "Анти-аим", Image = "rbxassetid://10734950309" })
local TabSettings = Group:Tab({ Name = "Настройки", Image = "rbxassetid://10734950309" })
local TabMisc = Group:Tab({ Name = "Misc", Image = "rbxassetid://6034684930" })

local CurrentSection = nil

local function useSection(tab, side)
	CurrentSection = tab:Section({ Side = side })
end

useSection(TabLegit, "Left")

CurrentSection:Header({ Text = "Аимбот" })

CurrentSection:Toggle({
	Name = "Аимбот",
	Default = false,
	Callback = function(value)
		CFG.aimbot = value
		if not value then
			aimToggleState = false
		end
	end,
}, "AimbotToggle")

CurrentSection:Slider({
	Name = "мс",
	Default = 0,
	Minimum = 0,
	Maximum = 1000,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.aimDelay = value / 1000
	end,
}, "AimDelaySlider")

CurrentSection:SubLabel({ Text = "Отсчёт с момента, когда цель попала в ФОВ и прошла проверку" })

CurrentSection:Toggle({
	Name = "Аим на игроков",
	Default = true,
	Callback = function(value)
		CFG.aimPlayers = value
	end,
}, "AimPlayersToggle")

CurrentSection:Toggle({
	Name = "Аим на ботов",
	Default = true,
	Callback = function(value)
		CFG.aimBots = value
	end,
}, "AimBotsToggle")

CurrentSection:Slider({
	Name = "ФОВ",
	Default = 150,
	Minimum = 30,
	Maximum = 600,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.fov = value
	end,
}, "AimbotFov")

CurrentSection:Toggle({
	Name = "Круг ФОВ",
	Default = true,
	Callback = function(value)
		CFG.fovAimView = value
	end,
}, "AimbotFovView")

CurrentSection:Slider({
	Name = "Скорость аима",
	Default = 8,
	Minimum = 1,
	Maximum = 20,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.speed = value
	end,
}, "AimbotSpeed")

CurrentSection:Dropdown({
	Name = "Часть тела",
	Search = false,
	Multi = false,
	Required = true,
	Options = { "Голова", "Торс", "Ближайшая" },
	Default = 1,
	Callback = function(value)
		CFG.aimPart = value
	end,
}, "AimPartDropdown")

CurrentSection:Toggle({
	Name = "Проверка стен",
	Default = true,
	Callback = function(value)
		CFG.wallCheck = value
	end,
}, "WallCheckToggle")

CurrentSection:Toggle({
	Name = "Проверка тимейтов",
	Default = true,
	Callback = function(value)
		CFG.teamCheck = value
	end,
}, "TeamCheckToggle")

CurrentSection:Dropdown({
	Name = "Режим кнопки",
	Search = false,
	Multi = false,
	Required = true,
	Options = { "Всегда", "Переключение", "Удержание", "Инверсия" },
	Default = 3,
	Callback = function(value)
		local modes = { ["Всегда"] = 1, ["Переключение"] = 2, ["Удержание"] = 3, ["Инверсия"] = 4 }
		CFG.aimMode = modes[value] or 3
		aimToggleState = false
	end,
}, "AimModeDropdown")

local aimKeyEl = CurrentSection:Keybind({
	Name = "Клавиша аима",
	Default = Enum.UserInputType.MouseButton2,
	Callback = function() end,
	onBinded = function(bind)
		CFG.aimKey = bind
		aimKeyDown = false
		aimToggleState = false
	end,
}, "AimKeybind")

CurrentSection:Toggle({
	Name = "Аим на спавне",
	Default = false,
	Callback = function(value)
		CFG.aimSpawn = value
	end,
}, "AimSpawnToggle")

CurrentSection:SubLabel({ Text = "В лобби и до начала боя. Выкл — аим на спавне молчит" })

CurrentSection:Divider()

useSection(TabLegit, "Right")

CurrentSection:Header({ Text = "Триггер" })

CurrentSection:Toggle({
	Name = "Триггер",
	Default = false,
	Callback = function(value)
		CFG.triggerbot = value
	end,
}, "TriggerbotToggle")

CurrentSection:Slider({
	Name = "ФОВ",
	Default = 90,
	Minimum = 10,
	Maximum = 400,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.triggerFov = value
	end,
}, "TriggerFovSlider")

CurrentSection:Toggle({
	Name = "Круг ФОВ",
	Default = true,
	Callback = function(value)
		CFG.fovTriggerView = value
	end,
}, "TriggerFovView")

CurrentSection:Slider({
	Name = "мс",
	Default = 80,
	Minimum = 0,
	Maximum = 500,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.triggerDelay = value
	end,
}, "TriggerDelaySlider")

CurrentSection:Toggle({
	Name = "Проверка стен",
	Default = true,
	Callback = function(value)
		CFG.triggerWallCheck = value
	end,
}, "TriggerWallCheckToggle")

CurrentSection:Toggle({
	Name = "Проверка тимейтов",
	Default = true,
	Callback = function(value)
		CFG.triggerTeamCheck = value
	end,
}, "TriggerTeamCheckToggle")

CurrentSection:SubLabel({ Text = "Стреляет, когда враг в ФОВ. Только с пушки, только в катке" })

CurrentSection:Divider()

CurrentSection:SubLabel({ Text = "1 — всегда, 2 — вкл/выкл, 3 — держать, 4 — держишь = выкл" })
CurrentSection:Paragraph({
	Header = "Как это работает",
	Body = "Аимбот плавно подводит прицел к ближайшей цели в радиусе ФОВ. Меньше скорость — плавнее наведение.",
})

useSection(TabRage, "Left")

CurrentSection:Header({ Text = "Rage bot" })

CurrentSection:Toggle({
	Name = "Rage bot",
	Default = false,
	Callback = function(value)
		CFG.rage = value
	end,
}, "RageToggle")

CurrentSection:Dropdown({
	Name = "Скан рейджа",
	Search = false,
	Multi = false,
	Required = true,
	Options = { "Высокий", "Средний", "Минимальный" },
	Default = 1,
	Callback = function(value)
		CFG.rageScan = value
	end,
}, "RageScanDropdown")

CurrentSection:SubLabel({ Text = "Высокий — скан каждый кадр всеми точками, ловит лучше всего, но грузит. Средний — реже и меньше точек. Минимальный — почти не лагает, но рейдж заметно слабее" })

CurrentSection:Slider({
	Name = "ФОВ",
	Default = 400,
	Minimum = 30,
	Maximum = 2000,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.rageFov = value
	end,
}, "RageFov")

CurrentSection:Toggle({
	Name = "Круг ФОВ",
	Default = true,
	Callback = function(value)
		CFG.fovRageView = value
	end,
}, "RageFovView")

CurrentSection:Dropdown({
	Name = "Часть тела",
	Search = false,
	Multi = false,
	Required = true,
	Options = { "Голова", "Торс", "Ближайшая" },
	Default = 1,
	Callback = function(value)
		CFG.ragePart = value
	end,
}, "RagePartDropdown")

useSection(TabRage, "Right")

CurrentSection:Header({ Text = "Мультипоинт" })

CurrentSection:Toggle({
	Name = "Мультипоинт",
	Default = false,
	Callback = function(value)
		CFG.multipoint = value
	end,
}, "MultipointToggle")

CurrentSection:Slider({
	Name = "Точек",
	Default = 20,
	Minimum = 2,
	Maximum = 20,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.multipointCount = value
	end,
}, "MultipointCount")

CurrentSection:Slider({
	Name = "Разброс точек, %",
	Default = 100,
	Minimum = 0,
	Maximum = 100,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.multipointSpread = value
	end,
}, "MultipointSpread")

CurrentSection:SubLabel({ Text = "Точки идут по выбранной части тела: Голова — только голова, Торс — только торс, Ближайшая — все части. 0% — все в центре хитбокса, 100% — по краям, с промежуточными точками" })

CurrentSection:Dropdown({
	Name = "Цель",
	Search = false,
	Multi = false,
	Required = true,
	Options = { "Ближе к прицелу", "Минимальный HP", "Ближайший" },
	Default = 1,
	Callback = function(value)
		CFG.rageTarget = value
	end,
}, "RageTargetDropdown")

CurrentSection:Toggle({
	Name = "Silent aim",
	Default = true,
	Callback = function(value)
		CFG.rageSilent = value
	end,
}, "RageSilentToggle")

CurrentSection:Toggle({
	Name = "Автострельба",
	Default = true,
	Callback = function(value)
		CFG.rageFire = value
	end,
}, "RageFireToggle")



CurrentSection:SubLabel({ Text = "Silent aim не двигает прицел: выстрелы летят в цель в ФОВ" })

useSection(TabAnti, "Left")

CurrentSection:Header({ Text = "Анти-аим" })

CurrentSection:Toggle({
	Name = "Анти-аим",
	Default = false,
	Callback = function(value)
		CFG.antiAim = value
	end,
}, "AntiAimToggle")

local function antiAimVisibility()
	local function show(flag, state)
		local opt = MacLib.Options[flag]
		if opt and opt.SetVisibility then
			opt:SetVisibility(state)
		end
	end
	local function mode(flag, fallback)
		local opt = MacLib.Options[flag]
		local value = opt and opt.Value
		if type(value) ~= "string" then
			value = fallback
		end
		return value
	end
	local headMode = mode("AntiAimHead", CFG.antiHead)
	local bodyMode = mode("AntiAimBody", CFG.antiBody)
	show("AntiAimHeadAngle", headMode == "Кастом")
	show("AntiAimHeadJitterAngle", headMode == "Життер")
	show("AntiAimBodyAngle", bodyMode == "Кастом")
	show("AntiAimBodyJitterAngle", bodyMode == "Життер")
end

CurrentSection:Dropdown({
	Name = "Голова",
	Search = false,
	Multi = false,
	Required = true,
	Options = { "Нет", "Центр", "Вверх", "Вниз", "Життер", "Рандом", "Кастом" },
	Default = 1,
	Callback = function(value)
		CFG.antiHead = value
		antiAimVisibility()
	end,
}, "AntiAimHead")

CurrentSection:Slider({
	Name = "Угол головы",
	Default = 0,
	Minimum = -75,
	Maximum = 75,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.antiHeadAngle = value
	end,
}, "AntiAimHeadAngle")

CurrentSection:Slider({
	Name = "Размах головы",
	Default = 40,
	Minimum = 5,
	Maximum = 75,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.antiHeadJitterAngle = value
	end,
}, "AntiAimHeadJitterAngle")

CurrentSection:Dropdown({
	Name = "Тело",
	Search = false,
	Multi = false,
	Required = true,
	Options = { "Нет", "Вперёд", "Назад", "Влево", "Вправо", "Життер", "Спинбот", "Рандом", "Кастом" },
	Default = 1,
	Callback = function(value)
		CFG.antiBody = value
		antiAimVisibility()
	end,
}, "AntiAimBody")

CurrentSection:Slider({
	Name = "Угол тела",
	Default = 0,
	Minimum = -180,
	Maximum = 180,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.antiBodyAngle = value
	end,
}, "AntiAimBodyAngle")

useSection(TabAnti, "Right")

CurrentSection:Header({ Text = "Джиттер и спинбот" })

CurrentSection:Slider({
	Name = "Життер Гц",
	Default = 6,
	Minimum = 0.5,
	Maximum = 20,
	DisplayMethod = "Value",
	Precision = 1,
	Callback = function(value)
		CFG.antiJitterHz = value
	end,
}, "AntiAimJitterHz")

CurrentSection:Slider({
	Name = "Спинбот °/с",
	Default = 540,
	Minimum = -10000,
	Maximum = 10000,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.antiSpinSpeed = value
	end,
}, "AntiAimSpinSpeed")

CurrentSection:Slider({
	Name = "Размах тела",
	Default = 90,
	Minimum = 10,
	Maximum = 180,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.antiBodyJitterAngle = value
	end,
}, "AntiAimBodyJitterAngle")

antiAimVisibility()
task.delay(0.4, antiAimVisibility)
task.delay(1.2, antiAimVisibility)
task.delay(2.5, antiAimVisibility)

CurrentSection:SubLabel({ Text = "Голова идёт через сетевой пакет прицела: для тебя и твоей камеры ничего не меняется, другие видят наклон. Тело поворачивает корпус. В лобби анти-аим молчит" })

useSection(TabVisual, "Left")

CurrentSection:Header({ Text = "Камера" })

CurrentSection:Toggle({
	Name = "Третье лицо",
	Default = false,
	Callback = function(value)
		CFG.thirdPerson = value
	end,
}, "ThirdPersonToggle")

CurrentSection:Slider({
	Name = "Дистанция",
	Default = 8,
	Minimum = 3,
	Maximum = 20,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.tpDist = value
	end,
}, "ThirdPersonDist")

CurrentSection:Dropdown({
	Name = "Режим кнопки",
	Search = false,
	Multi = false,
	Required = true,
	Options = { "Переключение", "Удержание", "Инверсия" },
	Default = 1,
	Callback = function(value)
		CFG.tpActivate = value
	end,
}, "ThirdPersonActivate")

local tpKeyEl = CurrentSection:Keybind({
	Name = "Клавиша",
	Default = Enum.KeyCode.Z,
	Callback = function() end,
	onBinded = function(bind)
		CFG.tpKey = bind
	end,
}, "ThirdPersonKey")

CurrentSection:SubLabel({ Text = "Переключение — по нажатию. Удержание — пока клавиша зажата. Инверсия — третье лицо обычно, клавиша возвращает обычный вид" })

CurrentSection:Divider()

CurrentSection:Header({ Text = "ФОВ" })

CurrentSection:Toggle({
	Name = "ФОВ",
	Default = false,
	Callback = function(value)
		CFG.stretch = value
	end,
}, "StretchToggle")

CurrentSection:Slider({
	Name = "ФОВ",
	Default = 100,
	Minimum = 70,
	Maximum = 120,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.stretchValue = value
	end,
}, "StretchSlider")

CurrentSection:SubLabel({ Text = "70 — близко (уже обзор), 100 — штатный ФОВ игры, 120 — далеко (шире обзор)" })

CurrentSection:Divider()

useSection(TabVisual, "Right")

CurrentSection:Header({ Text = "ВХ" })

CurrentSection:Toggle({
	Name = "Игроки",
	Default = false,
	Callback = function(value)
		CFG.espPlayers = value
	end,
}, "EspPlayersToggle")

CurrentSection:Toggle({
	Name = "Боты",
	Default = false,
	Callback = function(value)
		CFG.espBots = value
	end,
}, "EspBotsToggle")

CurrentSection:Toggle({
	Name = "ВХ на тимейтов",
	Default = true,
	Callback = function(value)
		CFG.espTeammates = value
	end,
}, "EspTeammatesToggle")

CurrentSection:Toggle({
	Name = "Чамсы",
	Default = false,
	Callback = function(value)
		CFG.chams = value
	end,
}, "ChamsToggle")

CurrentSection:SubLabel({ Text = "Подсветка всего тела и оружия, видна сквозь стены: враги красные, тимейты синие" })

CurrentSection:Divider()

CurrentSection:Toggle({
	Name = "Боксы",
	Default = true,
	Callback = function(value)
		CFG.espBox = value
	end,
}, "EspBoxToggle")

CurrentSection:Toggle({
	Name = "Ники",
	Default = true,
	Callback = function(value)
		CFG.espName = value
	end,
}, "EspNameToggle")

CurrentSection:Toggle({
	Name = "Здоровье",
	Default = true,
	Callback = function(value)
		CFG.espHealth = value
	end,
}, "EspHealthToggle")

CurrentSection:Toggle({
	Name = "Дистанция",
	Default = true,
	Callback = function(value)
		CFG.espDist = value
	end,
}, "EspDistToggle")

CurrentSection:Divider()

CurrentSection:SubLabel({ Text = "Игроки — голубой" })
CurrentSection:SubLabel({ Text = "Боты — красный" })

useSection(TabSettings, "Left")

CurrentSection:Header({ Text = "Интерфейс" })

local menuKeyEl = CurrentSection:Keybind({
	Name = "Кнопка меню",
	Default = Enum.KeyCode.Insert,
	Callback = function() end,
	onBinded = function(bind)
		CFG.menuKey = bind
		Window:Notify({
			Title = "HackMod",
			Description = "Меню открывается на " .. tostring(bind.Name),
			Lifetime = 3,
		})
	end,
}, "MenuKeybind")

CurrentSection:Divider()

CurrentSection:Button({
	Name = "Выгрузить скрипт",
	Callback = function()
		if getgenv().PD_MENU_UNLOAD then
			getgenv().PD_MENU_UNLOAD()
		end
	end,
})

CurrentSection:Divider()

CurrentSection:Label({ Text = "HackMod Menu v1.0" })
CurrentSection:SubLabel({ Text = "Легит / Rage / Визуал / Анти-аим / Misc / Настройки" })



local CONFIG_AUTOSAVE = "AutoSave"
local KEYS_FILE = "Maclib/keys.json"
local autoSaveAlive = true

for _, el in ipairs({ aimKeyEl, tpKeyEl, menuKeyEl }) do
	pcall(function()
		el.IgnoreConfig = true
	end)
end

local function enumItem(group, name)
	if type(name) ~= "string" then
		return nil
	end
	local ok, item = pcall(function()
		return group[name]
	end)
	if ok then
		return item
	end
	return nil
end

local function encodeKey(key)
	if typeof(key) ~= "EnumItem" then
		return nil
	end
	local isKeyCode = pcall(function()
		return Enum.KeyCode[key.Name]
	end)
	local isMouse = pcall(function()
		return Enum.UserInputType[key.Name]
	end)
	local kind = "KeyCode"
	if isMouse and not isKeyCode then
		kind = "UserInputType"
	end
	return { kind = kind, name = key.Name }
end

local function decodeKey(data)
	if type(data) ~= "table" then
		return nil
	end
	local group = Enum.UserInputType
	if data.kind == "KeyCode" then
		group = Enum.KeyCode
	end
	local item = enumItem(group, data.name)
	if not item and group ~= Enum.KeyCode then
		item = enumItem(Enum.KeyCode, data.name)
	end
	return item
end

local function saveKeybinds()
	if not writefile then
		return
	end
	local ok, encoded = pcall(function()
		return game:GetService("HttpService"):JSONEncode({
			aimKey = encodeKey(CFG.aimKey),
			tpKey = encodeKey(CFG.tpKey),
			menuKey = encodeKey(CFG.menuKey),
		})
	end)
	if ok then
		pcall(writefile, KEYS_FILE, encoded)
	end
end

local function loadKeybinds()
	if not (isfile and readfile) or not isfile(KEYS_FILE) then
		return
	end
	local ok, decoded = pcall(function()
		return game:GetService("HttpService"):JSONDecode(readfile(KEYS_FILE))
	end)
	if not ok or type(decoded) ~= "table" then
		return
	end
	local aim = decodeKey(decoded.aimKey)
	if aim then
		CFG.aimKey = aim
		pcall(function()
			aimKeyEl:Bind(aim)
		end)
	end
	local tp = decodeKey(decoded.tpKey)
	if tp then
		CFG.tpKey = tp
		pcall(function()
			tpKeyEl:Bind(tp)
		end)
	end
	local menu = decodeKey(decoded.menuKey)
	if menu then
		CFG.menuKey = menu
		pcall(function()
			menuKeyEl:Bind(menu)
		end)
	end
end

local function saveConfigNow()
	if not autoSaveAlive or getgenv().PD_ACTIVE ~= INSTANCE_ID then
		return
	end
	pcall(function()
		MacLib:SaveConfig(CONFIG_AUTOSAVE)
	end)
	pcall(saveKeybinds)
end

local function applySavedValues(configName)
	if not (isfile and readfile) then
		return
	end
	local path = MacLib.Folder .. "/settings/" .. (configName or CONFIG_AUTOSAVE) .. ".json"
	if not isfile(path) then
		return
	end
	local ok, decoded = pcall(function()
		return game:GetService("HttpService"):JSONDecode(readfile(path))
	end)
	if not ok or type(decoded) ~= "table" or type(decoded.objects) ~= "table" then
		return
	end
	for _, obj in ipairs(decoded.objects) do
		local el = obj.flag and MacLib.Options[obj.flag]
		if el and obj.type == "Toggle" then
			pcall(function()
				el:UpdateState(obj.state == true)
			end)
		elseif el and obj.type == "Slider" then
			local value = tonumber(obj.value)
			if value and el.Settings.Callback then
				pcall(el.Settings.Callback, value)
			end
		elseif el and obj.type == "Dropdown" then
			if obj.value and el.Settings.Callback then
				pcall(el.Settings.Callback, obj.value)
			end
		elseif el and obj.type == "Input" then
			if type(obj.text) == "string" and el.Settings.Callback then
				pcall(el.Settings.Callback, obj.text)
			end
		end
	end
end

local function loadConfigNow()
	local path = MacLib.Folder .. "/settings/" .. CONFIG_AUTOSAVE .. ".json"
	if isfile and isfile(path) then
		pcall(function()
			MacLib:LoadConfig(CONFIG_AUTOSAVE)
		end)
		pcall(applySavedValues)
		task.spawn(function()
			task.wait(1.5)
			applySavedValues()
		end)
	end
	pcall(loadKeybinds)
end

task.spawn(function()
	while autoSaveAlive do
		task.wait(5)
		if getgenv().PD_ACTIVE ~= INSTANCE_ID then
			break
		end
		saveConfigNow()
	end
end)

local cfgName = nil
local cfgSelected = nil

local cfgSection = TabSettings:Section({ Side = "Right" })
local cfgDropdown

cfgSection:Header({ Text = "Конфиг" })
cfgSection:SubLabel({ Text = "Все настройки сохраняются сами и подхватываются при перезапуске скрипта" })

cfgSection:Input({
	Name = "Имя конфига",
	Placeholder = "Имя",
	AcceptedCharacters = "All",
	Callback = function(text)
		cfgName = text
	end,
})

local function configOptions()
	local list = {}
	for _, name in pairs(MacLib:RefreshConfigList()) do
		if type(name) == "string" and name ~= CONFIG_AUTOSAVE then
			list[#list + 1] = name
		end
	end
	table.sort(list)
	return list
end

cfgDropdown = cfgSection:Dropdown({
	Name = "Конфиги",
	Multi = false,
	Required = false,
	Options = configOptions(),
	Callback = function(value)
		cfgSelected = value
	end,
})

local function refreshConfigList()
	pcall(function()
		cfgDropdown:ClearOptions()
		cfgDropdown:InsertOptions(configOptions())
	end)
end

cfgSection:Button({
	Name = "Создать",
	Callback = function()
		local name = cfgName
		if not name or name:gsub("%s", "") == "" then
			Window:Notify({ Title = "Конфиг", Description = "Укажи имя конфига", Lifetime = 3 })
			return
		end
		if isfile and isfile(MacLib.Folder .. "/settings/" .. name .. ".json") then
			Window:Notify({ Title = "Конфиг", Description = "Такой конфиг уже есть", Lifetime = 3 })
			return
		end
		local ok, err = MacLib:SaveConfig(name)
		cfgSelected = ok and name or cfgSelected
		refreshConfigList()
	saveKeybinds()
		Window:Notify({ Title = "Конфиг", Description = ok and ("Создан: " .. name) or ("Ошибка: " .. tostring(err)), Lifetime = 3 })
	end,
})

cfgSection:Button({
	Name = "Сохранить",
	Callback = function()
		local name = cfgName
		if not name or name:gsub("%s", "") == "" then
			name = cfgSelected
		end
		if not name then
			Window:Notify({ Title = "Конфиг", Description = "Укажи имя или выбери конфиг", Lifetime = 3 })
			return
		end
		local ok, err = MacLib:SaveConfig(name)
		refreshConfigList()
		saveKeybinds()
		Window:Notify({ Title = "Конфиг", Description = ok and ("Сохранён: " .. name) or ("Ошибка: " .. tostring(err)), Lifetime = 3 })
	end,
})

cfgSection:Button({
	Name = "Загрузить",
	Callback = function()
		if not cfgSelected then
			Window:Notify({ Title = "Конфиг", Description = "Выбери конфиг в списке", Lifetime = 3 })
			return
		end
		local ok, err = MacLib:LoadConfig(cfgSelected)
		pcall(applySavedValues, cfgSelected)
		loadKeybinds()
		Window:Notify({ Title = "Конфиг", Description = ok and ("Загружен: " .. cfgSelected) or ("Ошибка: " .. tostring(err)), Lifetime = 3 })
	end,
})

cfgSection:Button({
	Name = "Удалить",
	Callback = function()
		if not cfgSelected then
			return
		end
		if typeof(delfile) == "function" then
			pcall(delfile, MacLib.Folder .. "/settings/" .. cfgSelected .. ".json")
			refreshConfigList()
		end
	end,
})

cfgSection:Button({
	Name = "Обновить список",
	Callback = refreshConfigList,
})

local slideAirAt = 0
local slideCooldown = 0

local moveProto = nil
local moveInstance = nil
local moveOldWalkSpeed = nil

local function ensureMoveHook()
	if moveInstance then
		return true
	end
	if not moveProto then
		local ok, m = pcall(require, LP.PlayerScripts.Client.Combat.MovementController)
		if not ok or type(m) ~= "table" then
			return false
		end
		moveProto = m
		local press = m.posturePress
		if type(press) == "function" then
			m.posturePress = function(self, ...)
				moveInstance = self
				return press(self, ...)
			end
		end
		local walk = m.walkSpeed
		if type(walk) == "function" then
			moveOldWalkSpeed = walk
			m.walkSpeed = function(self, ...)
				moveInstance = self
				if CFG.speedHack then
					return math.clamp(CFG.speedValue or 60, 16, 500)
				end
				return walk(self, ...)
			end
		end
	end
	return moveInstance ~= nil
end

pcall(ensureMoveHook)

local AIM_MAX_PITCH = 1.3089969389957472
local aimLastArgs = nil
local aimSpoofOn = false
local aimSpoofPitch = 0
local aimSendTimer = 0
local aimArgsAt = 0
local aimRealPitch = nil
local aimYieldToServer = false
local aimRemoteRef = nil
local AIM_STEP_RATE = 24
local AIM_SEND_PERIOD = 0.12

local function pushAim(pitch)
	local remote = aimRemoteRef
	if not remote or not aimLastArgs then
		return
	end
	if (os.clock() - aimArgsAt) >= 2 then
		return
	end
	aimSpoofPitch = pitch
	pcall(function()
		remote.FireServer(remote, aimLastArgs[1], aimLastArgs[2], pitch, workspace:GetServerTimeNow(), aimLastArgs[5] == true)
	end)
end

local rageTargetPart = nil
local rageAimPos = nil
local rageScanTimer = 0
local combatInstance = nil
local combatProto = nil
local combatOldAttack = nil
local combatOldRender = nil
local combatOldShoot = nil
local combatOldRefusal = nil
local antiShootAt = 0
local antiRefusalAt = 0
local antiRefusalWarned = false
local antiFlickAt = 0
local antiSnapBack = false

local function willShoot(self)
	local st = self.state
	if not st then
		return false
	end
	if st.reloading or self.melee then
		return false
	end
	if os.clock() < (self.nextShot or 0) then
		return false
	end
	if not st.knife and (st.ammo or 0) <= 0 then
		return false
	end
	if type(self.canAct) == "function" then
		local ok, can = pcall(self.canAct, self)
		if not ok or not can then
			return false
		end
	end
	return true
end

local function ensureCombatHook()
	if combatOldAttack then
		return true
	end
	local ok, cc = pcall(require, LP.PlayerScripts.Client.Combat.CombatController)
	if not ok or type(cc) ~= "table" or type(cc.attack) ~= "function" then
		return false
	end
	combatProto = cc
	combatOldAttack = cc.attack
	if type(cc.render) == "function" then
		combatOldRender = cc.render
		cc.render = function(self, ...)
			combatInstance = self
			return combatOldRender(self, ...)
		end
	end
	if type(cc.shoot) == "function" then
		combatOldShoot = cc.shoot
		cc.shoot = function(self, ...)
			antiShootAt = os.clock()
			local flicked = false
			if CFG.antiAim and (CFG.antiHead ~= "Нет" or CFG.antiBody ~= "Нет") and willShoot(self) then
				antiFlickAt = os.clock()
				if aimSpoofOn and aimRealPitch then
					pushAim(aimRealPitch)
					flicked = true
				end
			end
			local savedAimAmount = nil
			if CFG.noSpread and self.state and not self.state.knife then
				savedAimAmount = self.aimAmount
				self.aimAmount = 1
			end
			local r = table.pack(pcall(combatOldShoot, self, ...))
			if savedAimAmount ~= nil then
				self.aimAmount = savedAimAmount
			end
			if flicked then
				antiSnapBack = true
			end
			if not r[1] then
				error(r[2], 0)
			end
			return table.unpack(r, 2, r.n)
		end
	end


	if type(cc.noteRefusal) == "function" then
		combatOldRefusal = cc.noteRefusal
		cc.noteRefusal = function(self, a2)
			antiRefusalAt = os.clock()
			if CFG.antiAim
				and (CFG.antiHead ~= "Нет" or CFG.antiBody ~= "Нет")
				and not antiRefusalWarned then
				antiRefusalWarned = true
				warn("[PD] сервер отклонил выстрел при анти-аиме")
			end
			return combatOldRefusal(self, a2)
		end
	end

	cc.attack = function(self, a2, a3)
		combatInstance = self
		local cam = workspace.CurrentCamera
		if not cam then
			return combatOldAttack(self, a2, a3)
		end
		local saved = cam.CFrame
		local origin = saved.Position
		if CFG.thirdPerson then
			local head = LP.Character and LP.Character:FindFirstChild("Head")
			if head then
				origin = head.Position
			end
		end
		local aimAt = nil
		if CFG.rage and CFG.rageSilent and rageTargetPart and rageTargetPart.Parent then
			local to = rageAimPos or rageTargetPart.Position
			if (to - origin).Magnitude > 1 then
				aimAt = to
			end
		end
		if aimAt then
			cam.CFrame = CFrame.lookAt(origin, aimAt)
		elseif origin ~= saved.Position then
			cam.CFrame = CFrame.new(origin) * saved.Rotation
		else
			return combatOldAttack(self, a2, a3)
		end
		local ok, res = pcall(combatOldAttack, self, a2, a3)
		cam.CFrame = saved
		if not ok then
			error(res)
		end
		return res
	end
	return true
end

pcall(ensureCombatHook)

local spreadSaved = nil

local function setNoSpread(on)
	local ok, cfg = pcall(require, game.ReplicatedStorage.Combat.Config)
	if not ok or type(cfg) ~= "table" then
		return false
	end
	if on then
		if not spreadSaved and type(cfg.AirSpread) == "table" then
			spreadSaved = { Hip = cfg.AirSpread.Hip, Aim = cfg.AirSpread.Aim }
			cfg.AirSpread.Hip = 0
			cfg.AirSpread.Aim = 0
		end
		return true
	end
	if spreadSaved then
		if type(cfg.AirSpread) == "table" then
			cfg.AirSpread.Hip = spreadSaved.Hip
			cfg.AirSpread.Aim = spreadSaved.Aim
		end
		spreadSaved = nil
	end
	return true
end

getgenv().PD_MISC = {
	setNoSpread = setNoSpread,
	getMove = function()
		return moveInstance
	end,
	getCombat = function()
		return combatInstance
	end,
}

useSection(TabMisc, "Left")

CurrentSection:Header({ Text = "Стрельба" })

CurrentSection:Toggle({
	Name = "No Spread",
	Default = false,
	Callback = function(value)
		CFG.noSpread = value
		setNoSpread(value)
	end,
}, "NoSpreadToggle")

CurrentSection:SubLabel({ Text = "Стрельба считается как в полном прицеливании: спред оружия остаётся серверным (иначе сервер не засчитывает попадания), убирается только штраф на воздух" })



CurrentSection:Divider()

CurrentSection:Header({ Text = "Движение" })

CurrentSection:Toggle({
	Name = "Авто слайд",
	Default = false,
	Callback = function(value)
		CFG.autoSlide = value
	end,
}, "AutoSlideToggle")

CurrentSection:SubLabel({ Text = "Слайд при приземлении, пока зажата кнопка прыжка" })

CurrentSection:Divider()

CurrentSection:Toggle({
	Name = "Speed hack",
	Default = false,
	Callback = function(value)
		CFG.speedHack = value
	end,
}, "SpeedHackToggle")

CurrentSection:Slider({
	Name = "Скорость",
	Default = 60,
	Minimum = 16,
	Maximum = 500,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.speedValue = value
	end,
}, "SpeedHackValue")

CurrentSection:Toggle({
	Name = "Noclip",
	Default = false,
	Callback = function(value)
		CFG.noclip = value
	end,
}, "NoclipToggle")

useSection(TabMisc, "Right")

CurrentSection:Header({ Text = "Полёт и прыжки" })

CurrentSection:Toggle({
	Name = "Fly",
	Default = false,
	Callback = function(value)
		CFG.fly = value
	end,
}, "FlyToggle")

CurrentSection:Slider({
	Name = "Fly скорость",
	Default = 60,
	Minimum = 16,
	Maximum = 500,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.flySpeed = value
	end,
}, "FlySpeedValue")

CurrentSection:SubLabel({ Text = "Fly: WASD — движение, Space — вверх, LeftCtrl — вниз" })

CurrentSection:Divider()

CurrentSection:Toggle({
	Name = "Высокий прыжок",
	Default = false,
	Callback = function(value)
		CFG.highJump = value
	end,
}, "HighJumpToggle")

CurrentSection:Slider({
	Name = "Сила прыжка",
	Default = 120,
	Minimum = 50,
	Maximum = 500,
	DisplayMethod = "Value",
	Precision = 0,
	Callback = function(value)
		CFG.jumpPower = value
	end,
}, "JumpPowerValue")

CurrentSection:Toggle({
	Name = "Бесконечные прыжки",
	Default = false,
	Callback = function(value)
		CFG.infiniteJump = value
	end,
}, "InfiniteJumpToggle")

CurrentSection:SubLabel({ Text = "Высокий прыжок задаёт JumpPower каждый кадр; бесконечные прыжки работают по зажатию Space в воздухе" })

local pool = {}

local function makeEsp()
	local e = {
		box = Drawing.new("Square"),
		name = Drawing.new("Text"),
		dist = Drawing.new("Text"),
		hpb = Drawing.new("Square"),
		hpf = Drawing.new("Square"),
	}

	e.box.Filled = false
	e.box.Thickness = 1

	e.name.Center = true
	e.name.Outline = true
	e.name.OutlineColor = Color3.new(0, 0, 0)
	e.name.Font = 2
	e.name.Size = 14

	e.dist.Center = true
	e.dist.Outline = true
	e.dist.OutlineColor = Color3.new(0, 0, 0)
	e.dist.Font = 2
	e.dist.Size = 12

	e.hpb.Filled = true
	e.hpb.Color = Color3.fromRGB(25, 25, 25)

	e.hpf.Filled = true

	for _, d in pairs(e) do
		d.Visible = false
	end

	return e
end

local function getEsp(index)
	if not pool[index] then
		pool[index] = makeEsp()
	end
	return pool[index]
end

local function hideEsp(e)
	e.box.Visible = false
	e.name.Visible = false
	e.dist.Visible = false
	e.hpb.Visible = false
	e.hpf.Visible = false
end

local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1
fovCircle.Filled = false
fovCircle.Color = Color3.fromRGB(255, 255, 255)
fovCircle.Transparency = 0.35
fovCircle.Visible = false

local rageCircle = Drawing.new("Circle")
rageCircle.Thickness = 1
rageCircle.Filled = false
rageCircle.Color = Color3.fromRGB(255, 60, 60)
rageCircle.Transparency = 0.4
rageCircle.Visible = false

local triggerCircle = Drawing.new("Circle")
triggerCircle.Thickness = 1
triggerCircle.Filled = false
triggerCircle.Color = Color3.fromRGB(255, 196, 60)
triggerCircle.Transparency = 0.5
triggerCircle.Visible = false

local botModels = {}

local function inLobby(model)
	local p = model
	while p and p ~= workspace do
		if p.Name == "LobbyDesignVersions" then
			return true
		end
		p = p.Parent
	end
	return false
end

local function addBot(model)
	if not model or botModels[model] then
		return
	end
	if Players:GetPlayerFromCharacter(model) or model == LP.Character then
		return
	end
	if not model:FindFirstChildOfClass("Humanoid") then
		return
	end
	if model.Name:match("^Shopkeeper") or inLobby(model) then
		return
	end
	botModels[model] = true
end

for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") and d.Parent then
		addBot(d.Parent)
	end
end

local connections = {}

local function findBaseFrame()
	local function isBase(inst)
		return typeof(inst) == "Instance" and inst.Name == "Base" and inst:IsA("Frame")
			and inst:FindFirstChild("BaseUIScale") and inst:FindFirstChild("Sidebar")
	end

	local function scan(list)
		if type(list) ~= "table" then
			return nil
		end
		for _, inst in ipairs(list) do
			if isBase(inst) then
				return inst
			end
		end
		return nil
	end

	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			local ok2, found = pcall(function()
				return hui:FindFirstChild("Base", true)
			end)
			if ok2 and isBase(found) then
				return found
			end
		end
	end

	for _, serviceName in ipairs({ "CoreGui" }) do
		local ok, container = pcall(function()
			return game:GetService(serviceName)
		end)
		if ok and container then
			local ok2, found = pcall(function()
				return container:FindFirstChild("Base", true)
			end)
			if ok2 and isBase(found) then
				return found
			end
		end
	end

	if typeof(getinstancesbyclass) == "function" then
		local ok, list = pcall(getinstancesbyclass, "Frame")
		if ok then
			local found = scan(list)
			if found then
				return found
			end
		end
	end

	if typeof(getinstances) == "function" then
		local ok, list = pcall(getinstances)
		if ok then
			local found = scan(list)
			if found then
				return found
			end
		end
	end

	return nil
end

local resizeBase = findBaseFrame()

if resizeBase then
	local scaleObj = resizeBase:FindFirstChild("BaseUIScale")
	local content = resizeBase:FindFirstChild("Content")
	local sidebar = resizeBase:FindFirstChild("Sidebar")
	local dragging, startMouse, startW, startH

	local function scaleFactor()
		return (scaleObj and scaleObj.Scale) or 1
	end

	local function makeGrip(name, size, position, anchor)
		local g = Instance.new("TextButton")
		g.Name = name
		g.Text = ""
		g.AutoButtonColor = false
		g.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		g.BackgroundTransparency = 1
		g.BorderSizePixel = 0
		g.Size = size
		g.Position = position
		g.AnchorPoint = anchor
		g.ZIndex = 5000
		g.Parent = resizeBase

		g.MouseEnter:Connect(function()
			g.BackgroundTransparency = 0.85
		end)
		g.MouseLeave:Connect(function()
			if dragging ~= g then
				g.BackgroundTransparency = 1
			end
		end)
		g.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = g
				startMouse = UIS:GetMouseLocation()
				local s = scaleFactor()
				startW = resizeBase.AbsoluteSize.X / s
				startH = resizeBase.AbsoluteSize.Y / s
			end
		end)
	end

	makeGrip("PDResizeRight", UDim2.new(0, 7, 1, 0), UDim2.fromScale(1, 0), Vector2.new(1, 0))
	makeGrip("PDResizeBottom", UDim2.new(1, 0, 0, 7), UDim2.fromScale(0, 1), Vector2.new(0, 1))
	makeGrip("PDResizeCorner", UDim2.fromOffset(16, 16), UDim2.fromScale(1, 1), Vector2.new(1, 1))

	connections[#connections + 1] = UIS.InputChanged:Connect(function(input)
		if not dragging or input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		local d = UIS:GetMouseLocation() - startMouse
		local s = scaleFactor()
		local w, h = startW, startH
		if dragging.Name == "PDResizeRight" or dragging.Name == "PDResizeCorner" then
			w = w + d.X / s
		end
		if dragging.Name == "PDResizeBottom" or dragging.Name == "PDResizeCorner" then
			h = h + d.Y / s
		end
		w = math.clamp(w, 480, 1600)
		h = math.clamp(h, 380, 1200)
		resizeBase.Size = UDim2.fromOffset(math.floor(w), math.floor(h))
		if content and sidebar then
			local sz = sidebar.Size
			local sidebarW = sz.X.Scale * w + sz.X.Offset
			content.Size = UDim2.new(1, -math.floor(sidebarW), 1, 0)
		end
	end)

	connections[#connections + 1] = UIS.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging.BackgroundTransparency = 1
			dragging = nil
		end
	end)
end

local ACCENT = Color3.fromRGB(222, 32, 43)
local ACCENT_SOFT = Color3.fromRGB(255, 96, 104)
local ACCENT_DARK = Color3.fromRGB(116, 17, 23)
local THEME_BG = Color3.fromRGB(12, 7, 8)
local THEME_CARD = Color3.fromRGB(34, 21, 24)
local THEME_FIELD = Color3.fromRGB(15, 9, 10)
local THEME_TEXT = Color3.fromRGB(236, 232, 233)
local THEME_MUTED = Color3.fromRGB(152, 140, 142)
local THEME_LINE = Color3.fromRGB(76, 19, 23)
local THEME_GREEN = Color3.fromRGB(76, 214, 120)

local function addCorner(inst, radius)
	local corner = inst:FindFirstChildOfClass("UICorner")
	if not corner then
		corner = Instance.new("UICorner")
		corner.Parent = inst
	end
	corner.CornerRadius = UDim.new(0, radius)
	return corner
end

local function addStroke(inst, color, transparency, thickness)
	local stroke = inst:FindFirstChildOfClass("UIStroke")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = inst
	end
	stroke.Color = color
	stroke.Transparency = transparency
	stroke.Thickness = thickness
	return stroke
end

local function styleControl(inst)
	local name = inst.Name
	if name == "HeaderText" then
		inst.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
		inst.TextSize = 16
		inst.TextColor3 = THEME_TEXT
		inst.TextTransparency = 0
		if inst:GetAttribute("PDTheme") ~= true then
			inst.Text = '<font color="#E0222D">▍</font>  ' .. inst.Text
			inst:SetAttribute("PDTheme", true)
		end
	elseif name == "SubLabelText" then
		inst.TextColor3 = THEME_MUTED
		inst.TextTransparency = 0.3
		inst.TextSize = 12
	elseif name == "ParagraphHeader" then
		inst.TextColor3 = THEME_TEXT
		inst.TextSize = 14
	elseif name == "ParagraphBody" then
		inst.TextColor3 = THEME_MUTED
		inst.TextTransparency = 0.2
	elseif name == "OptionName" then
		inst.TextColor3 = THEME_TEXT
	elseif name == "LabelText" or name == "ToggleName" or name == "SliderName" or name == "KeybindName" or name == "InputName" or name == "DropdownName" then
		inst.TextColor3 = THEME_TEXT
		inst.TextTransparency = 0.05
		inst.TextSize = 15
	elseif name == "SliderValue" then
		inst.TextColor3 = THEME_TEXT
		inst.TextTransparency = 0
		inst.BackgroundColor3 = THEME_FIELD
		inst.BackgroundTransparency = 0
		addCorner(inst, 5)
		addStroke(inst, ACCENT_DARK, 0.35, 1)
	elseif name == "Checkmark" then
		inst.TextColor3 = ACCENT_SOFT
	end

	if name == "Toggle" and inst:IsA("ImageButton") then
		inst.ImageColor3 = ACCENT
		inst.Size = UDim2.fromOffset(46, 24)
	elseif name == "TogglerHead" then
		inst.ImageColor3 = Color3.fromRGB(245, 241, 242)
		inst.Size = UDim2.fromOffset(16, 16)
	elseif name == "SliderBar" then
		inst.ImageColor3 = ACCENT
		inst.Size = UDim2.new(inst.Size.X.Scale, inst.Size.X.Offset, 0, 6)
	elseif name == "SliderHead" then
		inst.ImageColor3 = ACCENT_SOFT
		inst.Size = UDim2.fromOffset(14, 14)
	elseif name == "DropdownImage" or name == "ButtonImage" then
		inst.ImageColor3 = ACCENT_SOFT
	elseif name == "Line" then
		inst.BackgroundColor3 = THEME_LINE
		inst.BackgroundTransparency = 0.35
	end

	if name == "Dropdown" and inst:IsA("Frame") then
		inst.BackgroundColor3 = THEME_FIELD
		inst.BackgroundTransparency = 0.15
		addCorner(inst, 6)
		local ds = inst:FindFirstChild("DropdownUIStroke")
		if ds then
			ds.Color = ACCENT_DARK
			ds.Transparency = 0.3
			ds.Thickness = 1
		end
	elseif name == "DropdownFrame" then
		inst.BackgroundColor3 = THEME_FIELD
		inst.BackgroundTransparency = 0.02
	elseif name == "Search" then
		inst.BackgroundColor3 = THEME_FIELD
		inst.BackgroundTransparency = 0.05
	elseif name == "ButtonInteract" then
		inst.BackgroundColor3 = Color3.fromRGB(27, 15, 17)
		inst.BackgroundTransparency = 0.1
		inst.TextColor3 = THEME_TEXT
		inst.TextSize = 13
		addCorner(inst, 6)
		addStroke(inst, ACCENT_DARK, 0.45, 1)
		local bpad = inst:FindFirstChildOfClass("UIPadding")
		if not bpad then
			bpad = Instance.new("UIPadding")
			bpad.Parent = inst
		end
		bpad.PaddingLeft = UDim.new(0, 14)
		bpad.PaddingRight = UDim.new(0, 30)
	elseif name == "BinderBox" or name == "InputBox" or name == "SearchBox" then
		inst.BackgroundColor3 = THEME_FIELD
		inst.BackgroundTransparency = 0.1
		inst.TextColor3 = THEME_TEXT
		if name == "InputBox" then
			inst.TextXAlignment = Enum.TextXAlignment.Left
			local ipad = inst:FindFirstChildOfClass("UIPadding")
			if ipad then
				ipad.PaddingLeft = UDim.new(0, 13)
				ipad.PaddingRight = UDim.new(0, 10)
			end
		end
	end

	if inst:IsA("UIStroke") then
		if inst.Name == "DropdownUIStroke" or inst.Name == "SliderValueUIStroke" or inst.Name == "BinderBoxUIStroke" or inst.Name == "InputBoxUIStroke" then
			inst.Color = ACCENT_DARK
			inst.Transparency = 0.35
			inst.Thickness = 1
		end
	end
end

local dropdownCatchers = {}

local function clearDropdownCatchers()
	for _, part in ipairs(dropdownCatchers) do
		if part.Parent then
			part:Destroy()
		end
	end
	dropdownCatchers = {}
end

local function closeDropdown(dd)
	local interact = dd:FindFirstChild("Interact")
	if interact and type(firesignal) == "function" then
		pcall(firesignal, interact.MouseButton1Click)
	end
end

local function buildDropdownCatchers(dd, frame)
	clearDropdownCatchers()
	if not frame.Visible or not frame.Parent then
		return
	end
	local root = dd:FindFirstAncestorOfClass("ScreenGui")
	if not root then
		return
	end
	local probe = Instance.new("Frame")
	probe.Size = UDim2.fromOffset(0, 0)
	probe.Position = UDim2.fromOffset(0, 0)
	probe.Visible = false
	probe.Parent = root
	local origin = probe.AbsolutePosition
	probe:Destroy()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
	local left = math.clamp(math.min(dd.AbsolutePosition.X, frame.AbsolutePosition.X), origin.X, origin.X + vp.X)
	local top = math.clamp(math.min(dd.AbsolutePosition.Y, frame.AbsolutePosition.Y), origin.Y, origin.Y + vp.Y)
	local right = math.clamp(math.max(dd.AbsolutePosition.X + dd.AbsoluteSize.X, frame.AbsolutePosition.X + frame.AbsoluteSize.X), origin.X, origin.X + vp.X)
	local bottom = math.clamp(math.max(dd.AbsolutePosition.Y + dd.AbsoluteSize.Y, frame.AbsolutePosition.Y + frame.AbsoluteSize.Y), origin.Y, origin.Y + vp.Y)
	local rects = {
		{ origin.X, origin.Y, vp.X, top - origin.Y },
		{ origin.X, bottom, vp.X, origin.Y + vp.Y - bottom },
		{ origin.X, top, left - origin.X, bottom - top },
		{ right, top, origin.X + vp.X - right, bottom - top },
	}
	for _, rect in ipairs(rects) do
		if rect[3] > 0 and rect[4] > 0 then
			local catcher = Instance.new("TextButton")
			catcher.Name = "PDDropdownCatcher"
			catcher.Text = ""
			catcher.AutoButtonColor = false
			catcher.BackgroundTransparency = 1
			catcher.BorderSizePixel = 0
			catcher.Position = UDim2.fromOffset(rect[1] - origin.X, rect[2] - origin.Y)
			catcher.Size = UDim2.fromOffset(rect[3], rect[4])
			catcher.ZIndex = 50
			catcher.Parent = root
			catcher.MouseButton1Click:Connect(function()
				clearDropdownCatchers()
				closeDropdown(dd)
			end)
			dropdownCatchers[#dropdownCatchers + 1] = catcher
		end
	end
end

local catcherMonitorRunning = false

local function startCatcherMonitor()
	if catcherMonitorRunning then
		return
	end
	catcherMonitorRunning = true
	task.spawn(function()
		local lastKey = nil
		while true do
			task.wait(0.12)
			local openDD = nil
			local openFrame = nil
			local base = findBaseFrame()
			local elements = base and base.Content and base.Content:FindFirstChild("Elements")
			if elements then
				for _, d in ipairs(elements:GetDescendants()) do
					if d.Name == "Dropdown" and d:IsA("Frame") then
						local f = d:FindFirstChild("DropdownFrame")
						if f and f.Visible then
							openDD = d
							openFrame = f
							break
						end
					end
				end
			end
			if not openFrame then
				clearDropdownCatchers()
				catcherMonitorRunning = false
				return
			end
			if not base.Visible then
				closeDropdown(openDD)
				clearDropdownCatchers()
				catcherMonitorRunning = false
				return
			end
			local key = string.format("%.0f,%.0f,%.0fx%.0f|%.0f,%.0f,%.0fx%.0f", openDD.AbsolutePosition.X, openDD.AbsolutePosition.Y, openDD.AbsoluteSize.X, openDD.AbsoluteSize.Y, openFrame.AbsolutePosition.X, openFrame.AbsolutePosition.Y, openFrame.AbsoluteSize.X, openFrame.AbsoluteSize.Y)
			if key ~= lastKey then
				lastKey = key
				buildDropdownCatchers(openDD, openFrame)
			end
		end
	end)
end

local function installDropdownCatchers(dd)
	local frame = dd:FindFirstChild("DropdownFrame")
	if not frame then
		return
	end
	frame:GetPropertyChangedSignal("Visible"):Connect(function()
		if frame.Visible then
			startCatcherMonitor()
		else
			clearDropdownCatchers()
		end
	end)
end

local function styleSection(sec)
	if not sec:IsA("Frame") or sec.Name ~= "Section" then
		return
	end
	sec.BackgroundColor3 = THEME_CARD
	sec.BackgroundTransparency = 0.02
	addCorner(sec, 11)
	addStroke(sec, ACCENT_DARK, 0.45, 1)
	local pad = sec:FindFirstChildOfClass("UIPadding")
	if pad then
		pad.PaddingTop = UDim.new(0, 13)
		pad.PaddingBottom = UDim.new(0, 16)
		pad.PaddingLeft = UDim.new(0, 18)
		pad.PaddingRight = UDim.new(0, 16)
	end
	local hdr = sec:FindFirstChild("Header")
	if hdr and not hdr:FindFirstChild("PDLine") then
		local line = Instance.new("Frame")
		line.Name = "PDLine"
		line.AnchorPoint = Vector2.new(0, 1)
		line.Position = UDim2.new(0, 0, 1, 7)
		line.Size = UDim2.new(1, 0, 0, 1)
		line.BackgroundColor3 = THEME_LINE
		line.BackgroundTransparency = 0.35
		line.BorderSizePixel = 0
		line.ZIndex = 2
		line.Parent = hdr
	end
	for _, d in ipairs(sec:GetDescendants()) do
		styleControl(d)
	end
	for _, d in ipairs(sec:GetDescendants()) do
		if d.Name == "Interact" and d:IsA("TextButton") then
			d.ZIndex = 3
		end
		if d.Name == "DropdownName" or d.Name == "DropdownImage" then
			d.ZIndex = 3
		end
		if d.Name == "Dropdown" and d:IsA("Frame") then
			installDropdownCatchers(d)
		end
	end
end

local function styleTabContent(root)
	if not root then
		return
	end
	clearDropdownCatchers()
	local scroll = root:FindFirstChild("ElementsScrolling")
	if not scroll then
		return
	end
	local pad = scroll:FindFirstChildOfClass("UIPadding")
	if pad then
		pad.PaddingTop = UDim.new(0, 14)
		pad.PaddingBottom = UDim.new(0, 14)
		pad.PaddingLeft = UDim.new(0, 12)
		pad.PaddingRight = UDim.new(0, 12)
	end
	local grid = scroll:FindFirstChildOfClass("UIListLayout")
	if grid then
		grid.Padding = UDim.new(0, 20)
	end
	for _, sideName in ipairs({ "Left", "Right" }) do
		local side = scroll:FindFirstChild(sideName)
		if side then
			side.Size = UDim2.new(0.5, -14, 0, 0)
			local layout = side:FindFirstChildOfClass("UIListLayout")
			if layout then
				layout.Padding = UDim.new(0, 14)
			end
			for _, sec in ipairs(side:GetChildren()) do
				if sec.Name == "Section" then
					styleSection(sec)
				end
			end
		end
	end
end

local TweenService = game:GetService("TweenService")

local function collectFadeItems(root)
	local items = {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("GuiObject") then
			if d.BackgroundTransparency < 0.99 then
				items[#items + 1] = { d, "BackgroundTransparency", d.BackgroundTransparency }
			end
			if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.TextTransparency < 0.99 then
				items[#items + 1] = { d, "TextTransparency", d.TextTransparency }
			end
			if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.ImageTransparency < 0.99 then
				items[#items + 1] = { d, "ImageTransparency", d.ImageTransparency }
			end
			local stroke = d:FindFirstChildOfClass("UIStroke")
			if stroke and stroke.Transparency < 0.99 then
				items[#items + 1] = { stroke, "Transparency", stroke.Transparency }
			end
		end
	end
	return items
end

local function animateTabSwitch(root)
	if not root or not root:IsA("GuiObject") then
		return
	end
	local items = collectFadeItems(root)
	for _, item in ipairs(items) do
		item[1][item[2]] = 1
	end
	local info = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local target = root.Position
	root.Position = target + UDim2.fromOffset(26, 0)
	TweenService:Create(root, info, { Position = target }):Play()
	for _, item in ipairs(items) do
		TweenService:Create(item[1], info, { [item[2]] = item[3] }):Play()
	end
end

local lastActiveTab = nil
local TAB_GLOW_INFO = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local tabGlowTweens = {}

local function refreshTabGlow(tabsRoot, activeName, animate)
	if not tabsRoot then
		return
	end
	for _, t in ipairs(tabsRoot:GetDescendants()) do
		if t.Name == "TabSwitcher" then
			local glow = t:FindFirstChild("PDGlow")
			if glow then
				glow:Destroy()
			end
			local tn = t:FindFirstChild("TabSwitcherName")
			local active = activeName ~= nil and tn ~= nil and tn.Text == activeName
			if active then
				lastActiveTab = t
			end
			local ts = t:FindFirstChild("TabSwitcherUIStroke")
			local ti = t:FindFirstChild("TabImage")
			local items = {
				{ t, "BackgroundTransparency", active and 0.2 or 1 },
				{ ts, "Transparency", active and 0.15 or 1 },
				{ tn, "TextTransparency", active and 0.05 or 0.35 },
				{ ti, "ImageTransparency", active and 0.05 or 0.4 },
			}
			for _, item in ipairs(items) do
				local obj = item[1]
				local prop = item[2]
				local value = item[3]
				if obj then
					local running = tabGlowTweens[obj]
					if running then
						running:Cancel()
						tabGlowTweens[obj] = nil
					end
					if animate and math.abs(obj[prop] - value) > 0.005 then
						local tw = TweenService:Create(obj, TAB_GLOW_INFO, { [prop] = value })
						tabGlowTweens[obj] = tw
						tw:Play()
					else
						obj[prop] = value
					end
				end
			end
		end
	end
end

local function styleSidebar(base)
	local sidebar = base:FindFirstChild("Sidebar")
	if not sidebar then
		return
	end
	sidebar.Size = UDim2.new(0, 280, 1, 0)
	sidebar.BackgroundColor3 = Color3.fromRGB(11, 6, 7)
	sidebar.BackgroundTransparency = 0
	addCorner(sidebar, 12)
	local content = base:FindFirstChild("Content")
	if content then
		content.Size = UDim2.new(1, -280, 1, 0)
	end
	local sgrad = sidebar:FindFirstChildOfClass("UIGradient")
	if not sgrad then
		sgrad = Instance.new("UIGradient")
		sgrad.Parent = sidebar
	end
	sgrad.Color = ColorSequence.new(Color3.fromRGB(40, 11, 14), Color3.fromRGB(8, 5, 6))
	sgrad.Rotation = 90

	local divider = sidebar:FindFirstChild("Divider")
	if divider then
		divider.BackgroundColor3 = ACCENT_DARK
		divider.BackgroundTransparency = 0.55
	end

	local tabOrder = { Rage = 1, ["Анти-аим"] = 2, ["Легит"] = 3, ["Визуал"] = 4, Misc = 5, ["Настройки"] = 6 }
	local tabList = sidebar:FindFirstChild("SectionTabSwitchers", true)
	if tabList then
		local flat = false
		for _, t in ipairs(tabList:GetChildren()) do
			if t.Name == "TabSwitcher" then
				local tn = t:FindFirstChild("TabSwitcherName")
				local order = tn and tabOrder[tn.Text]
				if order ~= t.LayoutOrder then
					t.LayoutOrder = order or 99
					flat = true
				end
			end
		end
		if flat then
			local layout = tabList:FindFirstChildOfClass("UIListLayout")
			if layout and layout.SortOrder ~= Enum.SortOrder.LayoutOrder then
				layout.SortOrder = Enum.SortOrder.LayoutOrder
			end
		end
	end

	local controls = sidebar:FindFirstChild("WindowControls")
	local dots = controls and controls:FindFirstChild("Controls")
	if dots then
		for _, b in ipairs(dots:GetChildren()) do
			if b:IsA("TextButton") then
				b.Size = UDim2.fromOffset(9, 9)
				if b.Name == "Exit" then
					b.BackgroundColor3 = ACCENT
				elseif b.Name == "Minimize" then
					b.BackgroundColor3 = Color3.fromRGB(126, 28, 34)
				else
					b.BackgroundColor3 = Color3.fromRGB(72, 18, 22)
				end
			end
		end
	end

	local info = sidebar:FindFirstChild("Information")
	if info then
		local idiv = info:FindFirstChild("Divider")
		if idiv then
			idiv.BackgroundColor3 = ACCENT_DARK
			idiv.BackgroundTransparency = 0.45
		end
	end
	local holder = info and info:FindFirstChild("InformationHolder")
	if holder then
		local titleFrame = holder:FindFirstChild("TitleFrame")
		local title = titleFrame and titleFrame:FindFirstChild("Title")
		local subtitle = titleFrame and titleFrame:FindFirstChild("Subtitle")
		if title then
			title.TextSize = 20
			title.TextColor3 = THEME_TEXT
			title.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
		end
		if subtitle then
			subtitle.TextSize = 11
			subtitle.TextColor3 = THEME_MUTED
		end
		if not holder:FindFirstChild("PDLogo") then
			local logo = Instance.new("Frame")
			logo.Name = "PDLogo"
			logo.AnchorPoint = Vector2.new(0, 0.5)
			logo.Position = UDim2.new(0, 0, 0.5, 0)
			logo.Size = UDim2.fromOffset(38, 38)
			logo.BackgroundColor3 = ACCENT
			logo.BorderSizePixel = 0
			logo.Parent = holder
			addCorner(logo, 9)
			addStroke(logo, ACCENT_SOFT, 0.55, 1)
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(244, 62, 72), Color3.fromRGB(154, 18, 26))
			grad.Rotation = 90
			grad.Parent = logo
			local mark = Instance.new("TextLabel")
			mark.Name = "Mark"
			mark.BackgroundTransparency = 1
			mark.Size = UDim2.fromScale(1, 1)
			mark.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
			mark.Text = "H"
			mark.TextSize = 20
			mark.TextColor3 = Color3.fromRGB(255, 245, 245)
			mark.Parent = logo
			if titleFrame then
				titleFrame.Position = UDim2.fromOffset(48, 0)
				titleFrame.Size = UDim2.new(1, -48, 1, 0)
			end
		end
	end

	local group = sidebar:FindFirstChild("SidebarGroup")
	if group then
		local userInfo = group:FindFirstChild("UserInfo")
		if userInfo then
			userInfo.Visible = false
		end
		local tabsFrame = group:FindFirstChild("TabSwitchers")
		if tabsFrame then
			tabsFrame.Position = UDim2.new(0, 0, 0, 0)
			tabsFrame.Size = UDim2.new(1, 0, 1, -76)
		end
	end

	local scroll = group and group:FindFirstChild("TabSwitchers") and group.TabSwitchers:FindFirstChild("TabSwitchersScrollingFrame")
	if scroll then
		local tabGroup = scroll:FindFirstChild("Section")
		local holder = tabGroup and tabGroup:FindFirstChild("SectionTabSwitchers")
		if holder then
			local layout = holder:FindFirstChildOfClass("UIListLayout")
			if layout then
				layout.Padding = UDim.new(0, 6)
			end
			local tpad = holder:FindFirstChildOfClass("UIPadding")
			if tpad then
				tpad.PaddingTop = UDim.new(0, 2)
				tpad.PaddingBottom = UDim.new(0, 8)
			end
			local topbar = base.Content and base.Content:FindFirstChild("Topbar")
			local current = topbar and topbar:FindFirstChild("Elements") and topbar.Elements:FindFirstChild("CurrentTab")
			local function glow(animate)
				refreshTabGlow(holder, current and current.Text, animate)
			end
			for _, t in ipairs(holder:GetChildren()) do
				if t.Name == "TabSwitcher" then
					t.Size = UDim2.new(1, -18, 0, 50)
					t.BackgroundColor3 = ACCENT
					addCorner(t, 8)
					local ts = t:FindFirstChild("TabSwitcherUIStroke")
					if ts then
						ts.Color = ACCENT_SOFT
						ts.Thickness = 1.2
					end
					local tn = t:FindFirstChild("TabSwitcherName")
					if tn then
						tn.TextSize = 15
						tn.TextColor3 = THEME_TEXT
						tn.ZIndex = 2
					end
					local ti = t:FindFirstChild("TabImage")
					if ti then
						ti.ImageColor3 = Color3.fromRGB(255, 240, 240)
						ti.ZIndex = 2
					end
					local tpad2 = t:FindFirstChildOfClass("UIPadding")
					if not tpad2 then
						tpad2 = Instance.new("UIPadding")
						tpad2.Parent = t
					end
					tpad2.PaddingLeft = UDim.new(0, 14)
					refreshTabGlow(t, current and current.Text)
					t.MouseLeave:Connect(function()
						task.delay(0.05, function()
							glow(false)
						end)
					end)
					t.MouseButton1Click:Connect(function()
						local name = tn and tn.Text
						if not name then
							return
						end
						local prev = lastActiveTab
						if prev and prev ~= t and prev.Parent then
							task.defer(function()
								if not prev.Parent then
									return
								end
								prev.BackgroundTransparency = 0.2
								local pstroke = prev:FindFirstChild("TabSwitcherUIStroke")
								if pstroke then
									pstroke.Transparency = 0.15
								end
								local pname = prev:FindFirstChild("TabSwitcherName")
								if pname then
									pname.TextTransparency = 0.05
								end
								local pimage = prev:FindFirstChild("TabImage")
								if pimage then
									pimage.ImageTransparency = 0.05
								end
								refreshTabGlow(holder, name, true)
							end)
						elseif current and current.Text == name then
							glow(false)
							local watchList = {
								{ t, "BackgroundTransparency", 0.2 },
								{ t:FindFirstChild("TabSwitcherUIStroke"), "Transparency", 0.15 },
								{ tn, "TextTransparency", 0.05 },
								{ t:FindFirstChild("TabImage"), "ImageTransparency", 0.05 },
							}
							local conns = {}
							for _, w in ipairs(watchList) do
								local obj = w[1]
								local prop = w[2]
								local want = w[3]
								if obj then
									conns[#conns + 1] = obj:GetPropertyChangedSignal(prop):Connect(function()
										if not current.Parent or current.Text ~= name then
											return
									end
										if obj.Parent and math.abs(obj[prop] - want) > 0.01 then
											obj[prop] = want
										end
									end)
								end
							end
							task.delay(0.6, function()
								for _, c in ipairs(conns) do
									c:Disconnect()
								end
							end)
						else
							refreshTabGlow(holder, name, true)
						end
						task.delay(0.25, function()
							glow(false)
						end)
						task.delay(0.55, function()
							glow(false)
						end)
					end)
				end
			end
			glow()
			task.spawn(function()
				for _ = 1, 25 do
					if not holder.Parent then
						return
					end
					task.wait(0.1)
					glow()
				end
			end)
			if current then
				connections[#connections + 1] = current:GetPropertyChangedSignal("Text"):Connect(function()
					task.delay(0.05, function()
						glow(true)
					end)
				end)
			end
		end
	end

	if not sidebar:FindFirstChild("PDStatus") then
		local status = Instance.new("Frame")
		status.Name = "PDStatus"
		status.AnchorPoint = Vector2.new(0, 1)
		status.Position = UDim2.new(0, 12, 1, -10)
		status.Size = UDim2.new(1, -24, 0, 56)
		status.BackgroundColor3 = THEME_CARD
		status.BackgroundTransparency = 0.05
		status.BorderSizePixel = 0
		status.ZIndex = 8
		status.Parent = sidebar
		addCorner(status, 8)
		addStroke(status, ACCENT_DARK, 0.5, 1)
		local dot = Instance.new("Frame")
		dot.Name = "Dot"
		dot.Position = UDim2.fromOffset(12, 14)
		dot.Size = UDim2.fromOffset(7, 7)
		dot.BackgroundColor3 = THEME_GREEN
		dot.BorderSizePixel = 0
		dot.ZIndex = 9
		dot.Parent = status
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = dot
		local glow = Instance.new("UIStroke")
		glow.Color = THEME_GREEN
		glow.Transparency = 0.55
		glow.Thickness = 3
		glow.Parent = dot
		local caption = Instance.new("TextLabel")
		caption.Name = "Caption"
		caption.BackgroundTransparency = 1
		caption.Position = UDim2.fromOffset(25, 11)
		caption.Size = UDim2.new(1, -30, 0, 12)
		caption.FontFace = Font.new("rbxassetid://12187365364")
		caption.Text = "Статус"
		caption.TextSize = 11
		caption.TextColor3 = THEME_MUTED
		caption.TextXAlignment = Enum.TextXAlignment.Left
		caption.ZIndex = 9
		caption.Parent = status
		local value = Instance.new("TextLabel")
		value.Name = "Value"
		value.BackgroundTransparency = 1
		value.Position = UDim2.fromOffset(25, 25)
		value.Size = UDim2.new(1, -30, 0, 16)
		value.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Medium)
		value.Text = "Готов к работе"
		value.TextSize = 13
		value.TextColor3 = THEME_GREEN
		value.TextXAlignment = Enum.TextXAlignment.Left
		value.ZIndex = 9
		value.Parent = status
	end
end

local function styleWindow(base)
	base.BackgroundColor3 = THEME_BG
	addCorner(base, 12)
	base.ClipsDescendants = true
	addStroke(base, ACCENT_DARK, 0.25, 2)
	local grad = base:FindFirstChildOfClass("UIGradient")
	if not grad then
		grad = Instance.new("UIGradient")
		grad.Parent = base
	end
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 12, 15)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(11, 7, 8)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(27, 9, 12)),
	})
	grad.Rotation = 90

	local content = base:FindFirstChild("Content")
	if content then
		content.BackgroundTransparency = 1
		local topbar = content:FindFirstChild("Topbar")
		if topbar then
			topbar.BackgroundColor3 = Color3.fromRGB(12, 7, 8)
			topbar.BackgroundTransparency = 0.15
			addCorner(topbar, 12)
			local td = topbar:FindFirstChild("Divider")
			if td then
				td.BackgroundColor3 = ACCENT_DARK
				td.BackgroundTransparency = 0.5
			end
			local cur = topbar:FindFirstChild("Elements") and topbar.Elements:FindFirstChild("CurrentTab")
			if cur then
				cur.TextSize = 16
				cur.TextColor3 = THEME_TEXT
				cur.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
				cur.TextTransparency = 0.1
			end
		end
	end

	local settings = base:FindFirstChild("GlobalSettings")
	if settings then
		settings.BackgroundColor3 = THEME_CARD
		addCorner(settings, 8)
		addStroke(settings, ACCENT_DARK, 0.5, 1)
	end

	for _, d in ipairs(base:GetDescendants()) do
		if d.Name == "Notification" then
			d.BackgroundColor3 = THEME_CARD
		elseif d.Name == "Blue" then
			d.BackgroundColor3 = ACCENT
		end
	end
end

local themeBase = findBaseFrame()
if themeBase then
	styleWindow(themeBase)
	styleSidebar(themeBase)
	styleTabContent(themeBase.Content:FindFirstChild("Elements"))
	connections[#connections + 1] = themeBase.Content.ChildAdded:Connect(function(child)
		task.defer(function()
			styleTabContent(child)
			animateTabSwitch(child)
		end)
	end)
else
	task.spawn(function()
		for _ = 1, 20 do
			task.wait(0.2)
			local base = findBaseFrame()
			if base then
				styleWindow(base)
				styleSidebar(base)
				styleTabContent(base.Content:FindFirstChild("Elements"))
				connections[#connections + 1] = base.Content.ChildAdded:Connect(function(child)
					task.defer(function()
						styleTabContent(child)
						animateTabSwitch(child)
					end)
				end)
				break
			end
		end
	end)
end

local function closeOpenDropdowns(pos)
	if type(firesignal) ~= "function" or #dropdownCatchers > 0 then
		return
	end
	local base = findBaseFrame()
	if not base then
		return
	end
	local elements = base.Content and base.Content:FindFirstChild("Elements")
	if not elements then
		return
	end
	for _, dd in ipairs(elements:GetDescendants()) do
		if dd.Name == "Dropdown" and dd:IsA("Frame") then
			local frame = dd:FindFirstChild("DropdownFrame")
			if frame and frame.Visible then
				local left = dd.AbsolutePosition.X
				local top = dd.AbsolutePosition.Y
				local right = math.max(left + dd.AbsoluteSize.X, frame.AbsolutePosition.X + frame.AbsoluteSize.X)
				local bottom = math.max(top + dd.AbsoluteSize.Y, frame.AbsolutePosition.Y + frame.AbsoluteSize.Y)
				local inside = pos.X >= left and pos.X <= right and pos.Y >= top and pos.Y <= bottom
				if not inside then
					local interact = dd:FindFirstChild("Interact")
					if interact then
						pcall(firesignal, interact.MouseButton1Click)
					end
				end
			end
		end
	end
end

connections[#connections + 1] = UIS.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	closeOpenDropdowns(input.Position)
end)

connections[#connections + 1] = workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Humanoid") then
		addBot(d.Parent)
	end
end)

local function tpKeyBlocked()
	local ok, state = pcall(function()
		return Window:GetState()
	end)
	return ok and state == true
end

connections[#connections + 1] = UIS.InputBegan:Connect(function(input, gpe)
	if gpe or UIS:GetFocusedTextBox() then
		return
	end
	if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == CFG.menuKey then
		Window:SetState(not Window:GetState())
	end
	if input.UserInputType == Enum.UserInputType.Keyboard and CFG.tpKey and input.KeyCode == CFG.tpKey and not tpKeyBlocked() then
		if CFG.tpActivate == "Удержание" then
			CFG.thirdPerson = true
		elseif CFG.tpActivate == "Инверсия" then
			CFG.thirdPerson = false
		else
			CFG.thirdPerson = not CFG.thirdPerson
		end
	end
end)

connections[#connections + 1] = UIS.InputEnded:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Keyboard or not CFG.tpKey or input.KeyCode ~= CFG.tpKey then
		return
	end
	if CFG.tpActivate == "Удержание" then
		CFG.thirdPerson = false
	elseif CFG.tpActivate == "Инверсия" then
		CFG.thirdPerson = true
	end
end)

local function isAimKey(input)
	local k = CFG.aimKey
	if not k then
		return false
	end
	if k.EnumType == Enum.KeyCode then
		return input.KeyCode == k
	elseif k.EnumType == Enum.UserInputType then
		return input.UserInputType == k
	end
	return false
end

connections[#connections + 1] = UIS.InputBegan:Connect(function(input, gpe)
	if UIS:GetFocusedTextBox() then
		return
	end
	if input.UserInputType == Enum.UserInputType.Keyboard and gpe then
		return
	end
	if isAimKey(input) then
		aimKeyDown = true
		if CFG.aimMode == 2 then
			aimToggleState = not aimToggleState
		end
	end
end)

connections[#connections + 1] = UIS.InputEnded:Connect(function(input)
	if isAimKey(input) then
		aimKeyDown = false
	end
end)

local function validChar(char)
	if not char or not char.Parent then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	if hum and hum.Health > 0 and root and head then
		return hum, root, head
	end
	return nil
end

local function collectTargets()
	local list = {}

	if CFG.espPlayers or CFG.chams or CFG.aimbot or CFG.triggerbot then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local hum, root, head = validChar(plr.Character)
				if hum then
					list[#list + 1] = {
						hum = hum,
						root = root,
						head = head,
						char = plr.Character,
						plr = plr,
						kind = "player",
						label = plr.DisplayName,
					}
				end
			end
		end
	end

	if CFG.espBots or CFG.chams or CFG.aimbot or CFG.triggerbot then
		for model in pairs(botModels) do
			if model.Parent and not Players:GetPlayerFromCharacter(model) and model ~= LP.Character then
				local hum, root, head = validChar(model)
				if hum then
					list[#list + 1] = {
						hum = hum,
						root = root,
						head = head,
						char = model,
						kind = "bot",
						label = model.Name,
					}
				else
					botModels[model] = nil
				end
			else
				botModels[model] = nil
			end
		end
	end

	return list
end

local isTeammate

local function isAtSpawn()
	local mode = LP:GetAttribute("PDMode")
	if mode == "Lobby" then
		return true
	end
	return LP:GetAttribute("PDCanFight") == false
end

local function updateEsp(cam, targets)
	local used = 0
	local camPos = cam.CFrame.Position

	for _, tgt in ipairs(targets) do
		local show = (tgt.kind == "player" and CFG.espPlayers and (CFG.espTeammates or not isTeammate(tgt.plr)))
			or (tgt.kind == "bot" and CFG.espBots)
		if show then
			local dist = (camPos - tgt.root.Position).Magnitude
			if dist < 3000 then
				local topW = tgt.head.Position + Vector3.new(0, 0.6, 0)
				local botW = tgt.root.Position - Vector3.new(0, 2.9, 0)
				local sTop, onTop = cam:WorldToViewportPoint(topW)
				local sBot, onBot = cam:WorldToViewportPoint(botW)

				if onTop and onBot and sTop.Z > 0 and sBot.Z > 0 then
					local h = sBot.Y - sTop.Y
					if h > 2 then
						used = used + 1
						local e = getEsp(used)
						local w = h * 0.5
						local x = sTop.X - w / 2
						local y = sTop.Y
						local color
						if tgt.kind == "player" then
							color = isTeammate(tgt.plr) and TEAM_COLOR or ENEMY_COLOR
						else
							color = BOT_COLOR
						end

						e.box.Visible = CFG.espBox
						e.box.Color = color
						e.box.Position = Vector2.new(x, y)
						e.box.Size = Vector2.new(w, h)

						e.name.Visible = CFG.espName
						e.name.Color = color
						e.name.Text = tostring(tgt.label)
						e.name.Position = Vector2.new(sTop.X, y - 16)

						e.dist.Visible = CFG.espDist
						e.dist.Color = Color3.new(1, 1, 1)
						e.dist.Text = tostring(math.floor(dist)) .. "m"
						e.dist.Position = Vector2.new(sTop.X, y + h + 3)

						local ratio = math.clamp(tgt.hum.Health / math.max(tgt.hum.MaxHealth, 1), 0, 1)
						local barH = h * ratio
						e.hpb.Visible = CFG.espHealth
						e.hpb.Color = Color3.fromRGB(20, 20, 20)
						e.hpb.Position = Vector2.new(x - 6, y)
						e.hpb.Size = Vector2.new(2, h)
						e.hpf.Visible = CFG.espHealth
						e.hpf.Color = Color3.fromRGB(80, 255, 80):Lerp(Color3.fromRGB(255, 60, 60), 1 - ratio)
						e.hpf.Position = Vector2.new(x - 6, y + (h - barH))
						e.hpf.Size = Vector2.new(2, barH)
					end
				end
			end
		end
	end

	for i = used + 1, #pool do
		hideEsp(pool[i])
	end
end

local chamsByChar = {}

local function clearChams()
	for char, hl in pairs(chamsByChar) do
		pcall(function()
			hl:Destroy()
		end)
		chamsByChar[char] = nil
	end
end

local function updateChams(targets)
	if not CFG.chams then
		if next(chamsByChar) ~= nil then
			clearChams()
		end
		return
	end
	local seen = {}
	for _, tgt in ipairs(targets) do
		local char = tgt.char
		if char and char.Parent and tgt.root and tgt.root.Parent then
			local enemy = tgt.kind == "bot" or not isTeammate(tgt.plr)
			if enemy or CFG.espTeammates then
				seen[char] = true
				local hl = chamsByChar[char]
				if hl == nil or hl.Parent == nil or hl.Adornee ~= char then
					if hl then
						pcall(function()
							hl:Destroy()
						end)
					end
					hl = Instance.new("Highlight")
					hl.Name = "PDChams"
					hl.Adornee = char
					hl.FillTransparency = 0.55
					hl.OutlineTransparency = 0
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.Parent = char
					chamsByChar[char] = hl
				end
				local c = enemy and ENEMY_COLOR or TEAM_COLOR
				hl.FillColor = c
					hl.OutlineColor = c:Lerp(Color3.new(1, 1, 1), 0.45)
				hl.Enabled = true
			end
		end
	end
	for char, hl in pairs(chamsByChar) do
		if not seen[char] then
			pcall(function()
				hl:Destroy()
			end)
			chamsByChar[char] = nil
		end
	end
end

local function crosshairPoint(cam)
	local vs = cam.ViewportSize
	return Vector2.new(vs.X / 2, vs.Y / 2)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

function isTeammate(plr)
	if not plr then
		return false
	end
	local mine = LP:GetAttribute("PDTeam")
	local theirs = plr:GetAttribute("PDTeam")
	if mine ~= nil and theirs ~= nil then
		return mine == theirs
	end
	if LP.Team ~= nil and plr.Team ~= nil then
		return LP.Team == plr.Team
	end
	return false
end

local function isVisible(fromPos, toPos, char)
	local filter = {}
	if LP.Character then
		filter[#filter + 1] = LP.Character
	end
	if char then
		filter[#filter + 1] = char
	end
	rayParams.FilterDescendantsInstances = filter
	local result = workspace:Raycast(fromPos, toPos - fromPos, rayParams)
	return result == nil
end

local RAGE_SCAN_PRESETS = {
	["Высокий"] = { interval = 0, points = 1, tries = 10, cands = 64 },
	["Средний"] = { interval = 0.05, points = 0.5, tries = 4, cands = 12 },
	["Минимальный"] = { interval = 0.12, points = 0.25, tries = 1, cands = 5 },
}

local MULTIPOINT_PARTS = {
	{ "Head", 4 },
	{ "UpperTorso", 4 },
	{ "LowerTorso", 3 },
	{ "LeftUpperArm", 2 },
	{ "RightUpperArm", 2 },
	{ "LeftLowerArm", 1 },
	{ "RightLowerArm", 1 },
	{ "LeftUpperLeg", 2 },
	{ "RightUpperLeg", 1 },
	{ "LeftFoot", 1 },
	{ "RightFoot", 1 },
}

local MULTIPOINT_OFFSETS = {
	{ 0, 0, 0, 0 },
	{ 0, 1, 0, 0.5 },
	{ 0, -1, 0, 0.5 },
	{ 1, 0, 0, 0.5 },
	{ -1, 0, 0, 0.5 },
	{ 0, 0, 1, 0.5 },
	{ 0, 0, -1, 0.5 },
	{ 1, 1, 0, 1 },
	{ -1, 1, 0, 1 },
	{ 1, -1, 0, 1 },
	{ -1, -1, 0, 1 },
	{ 1, 0, 1, 1 },
	{ -1, 0, 1, 1 },
	{ 1, 0, -1, 1 },
	{ -1, 0, -1, 1 },
	{ 1, 1, 1, 1 },
	{ -1, 1, 1, 1 },
	{ 1, -1, 1, 1 },
	{ 0, 1, 1, 0.65 },
	{ 0.5, 0.5, 0.5, 0.75 },
}

local function multipointParts(tgt, part, quality)
	local list = {}
	if not tgt or not tgt.char then
		return list
	end
	local limit = math.clamp(math.floor((CFG.multipointCount or 20) * (quality or 1) + 0.5), 2, 20)
	local spread = math.clamp((CFG.multipointSpread or 100) / 100, 0, 1)
	local entries = MULTIPOINT_PARTS
	if part == "Голова" then
		entries = { { "Head", 20 } }
	elseif part == "Торс" then
		entries = { { "UpperTorso", 10 }, { "LowerTorso", 10 } }
	end
	for _, entry in ipairs(entries) do
		local part = tgt.char:FindFirstChild(entry[1])
		if part and part:IsA("BasePart") then
			for i = 1, entry[2] do
				if #list >= limit then
					return list
				end
				local o = MULTIPOINT_OFFSETS[i]
				if o then
					local reach = o[4] * spread
					local offs = Vector3.new(
						o[1] * part.Size.X * 0.5 * reach,
						o[2] * part.Size.Y * 0.5 * reach,
						o[3] * part.Size.Z * 0.5 * reach
					)
					list[#list + 1] = { part = part, pos = part.Position + part.CFrame:VectorToWorldSpace(offs), core = (o[1] == 0 and o[2] == 0 and o[3] == 0) }
				end
			end
		end
	end
	if #list == 0 and tgt.head then
		list[1] = { part = tgt.head, pos = tgt.head.Position, core = true }
	end
	return list
end

local function shotOrigin(cam)
	if CFG.thirdPerson then
		local char = LP.Character
		local head = char and char:FindFirstChild("Head")
		if head and head:IsA("BasePart") then
			return head.Position
		end
	end
	return cam.CFrame.Position
end

local function combatHitTarget(cam, origin, pos, char)
	local cc = combatInstance
	if not cc or type(cc.aimHit) ~= "function" or not char then
		return nil
	end
	local dir = pos - origin
	if dir.Magnitude < 0.05 then
		return nil
	end
	local saved = cam.CFrame
	local moved = (saved.Position - origin).Magnitude > 0.1
	if moved then
		cam.CFrame = CFrame.lookAt(origin, pos)
	end
	local ok, hit = pcall(cc.aimHit, cc, 2000, 0, dir.Unit)
	if moved then
		cam.CFrame = saved
	end
	if not ok then
		return nil
	end
	if not hit or not hit.Instance then
		return false
	end
	return hit.Instance:IsDescendantOf(char)
end

local function aimParts(tgt, part, multipoint, quality)
	part = part or CFG.aimPart
	if multipoint then
		return multipointParts(tgt, part, quality)
	end
	local torso = tgt.char:FindFirstChild("UpperTorso") or tgt.root
	if part == "Голова" then
		return { { part = tgt.head, pos = tgt.head.Position } }
	elseif part == "Торс" then
		return { { part = torso, pos = torso.Position } }
	end
	return {
		{ part = tgt.head, pos = tgt.head.Position },
		{ part = torso, pos = torso.Position },
	}
end

local function holdingGun()
	local char = LP.Character
	if not char or char:GetAttribute("PDHoldWeapon") ~= true then
		return false
	end
	local held = char:FindFirstChild("PDHeldWeapon")
	if not held or held:GetAttribute("PDClassicSword") then
		return false
	end
	local preset = held:GetAttribute("PDPreset")
	return type(preset) == "string" and preset ~= "" and preset ~= "Knife"
end

local function findAimTarget(cam, targets, radius, checks, part)
	local center = crosshairPoint(cam)
	local c = Vector2.new(center.X, center.Y)
	local camPos = shotOrigin(cam)
	local maxDist = radius or CFG.fov
	local wallCheck = CFG.wallCheck
	local teamCheck = CFG.teamCheck
	local useMultipoint = checks and checks.multipoint or false
	if checks then
		if checks.wallCheck ~= nil then
			wallCheck = checks.wallCheck
		end
		if checks.teamCheck ~= nil then
			teamCheck = checks.teamCheck
		end
	end
	local quality = 1
	local oracleLimit = 10
	local candLimit = nil
	if checks and checks.rageScan then
		local preset = RAGE_SCAN_PRESETS[checks.rageScan] or RAGE_SCAN_PRESETS["Высокий"]
		quality = preset.points
		oracleLimit = preset.tries
		candLimit = preset.cands
	end
	local cands = {}

	for _, tgt in ipairs(targets) do
		local dist = (camPos - tgt.root.Position).Magnitude
		local skip = (tgt.kind == "player" and not CFG.aimPlayers)
			or (tgt.kind == "bot" and not CFG.aimBots)
			or (teamCheck and tgt.kind == "player" and isTeammate(tgt.plr))
			or dist > 1000
		if not skip then
			for _, p in ipairs(aimParts(tgt, part, useMultipoint, quality)) do
				local sp, onScreen = cam:WorldToViewportPoint(p.pos)
				if onScreen and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
					if d <= maxDist then
						local aimPos = p.pos
						if p.part then
							aimPos = p.pos + (p.part.Position - p.pos) * 0.3
						end
						cands[#cands + 1] = {
							x = sp.X,
							y = sp.Y,
							d = d,
							world = (camPos - p.pos).Magnitude,
							hp = tgt.hum and tgt.hum.Health or math.huge,
							pos = p.pos,
							aim = aimPos,
							tgt = tgt,
							part = p.part,
							core = p.core,
						}
					end
				end
			end
		end
	end

	local targetMode = checks and checks.target or nil
	if targetMode == "Минимальный HP" then
		table.sort(cands, function(a, b)
			if a.hp ~= b.hp then
				return a.hp < b.hp
			end
			return a.d < b.d
		end)
	elseif targetMode == "Ближайший" then
		table.sort(cands, function(a, b)
			return a.world < b.world
		end)
	else
		table.sort(cands, function(a, b)
			return a.d < b.d
		end)
	end

	if candLimit and #cands > candLimit then
		local cores, edges = {}, {}
		for _, cand in ipairs(cands) do
			if cand.core then
				cores[#cores + 1] = cand
			else
				edges[#edges + 1] = cand
			end
		end
		local kept = {}
		for _, cand in ipairs(cores) do
			if #kept >= candLimit then
				break
			end
			kept[#kept + 1] = cand
		end
		for _, cand in ipairs(edges) do
			if #kept >= candLimit then
				break
			end
			kept[#kept + 1] = cand
		end
		cands = kept
	end

	local oracleTries = 0
	local function canHit(pos, char)
		if not wallCheck then
			return true
		end
		if oracleTries < oracleLimit then
			oracleTries = oracleTries + 1
			local verdict = combatHitTarget(cam, camPos, pos, char)
			if verdict ~= nil then
				return verdict
			end
		end
		return isVisible(camPos, pos, char)
	end

	local function tryCands(onlyCore)
		for _, cand in ipairs(cands) do
			if not onlyCore or cand.core then
				if canHit(cand.aim, cand.tgt.char) then
					local sp = cam:WorldToViewportPoint(cand.aim)
					return Vector2.new(sp.X, sp.Y), c, cand.aim, cand.tgt.char, cand.part
				end
				if not onlyCore and canHit(cand.pos, cand.tgt.char) then
					return Vector2.new(cand.x, cand.y), c, cand.pos, cand.tgt.char, cand.part
				end
			end
		end
	end

	local rx, ry, rp, rc, rpart = tryCands(true)
	if rp then
		return rx, ry, rp, rc, rpart
	end
	rx, ry, rp, rc, rpart = tryCands(false)
	if rp then
		return rx, ry, rp, rc, rpart
	end

	return nil, c
end

local aimWait = 0
local aimTargetChar = nil
local triggerCooldown = 0

local menuCursor = false
local menuSavedMouse = nil

local autoRotateSaved = nil
local aimHookTable = nil
local aimOldFire = nil

local function aimFire(self, lifeId, weaponId, pitch, stamp, aiming)
	aimRealPitch = pitch
	aimArgsAt = os.clock()
	if aimSpoofOn and not aimYieldToServer then
		pitch = aimSpoofPitch
	end
	aimLastArgs = { lifeId, weaponId, pitch, stamp, aiming }
	return aimOldFire(self, lifeId, weaponId, pitch, stamp, aiming)
end

local function ensureAimHook()
	local cc = combatInstance
	if not cc or type(cc.remotes) ~= "table" then
		return nil
	end
	local aim = cc.remotes.Aim
	if type(aim) ~= "table" or type(aim.FireServer) ~= "function" then
		return nil
	end
	if aimHookTable ~= aim then
		if aimHookTable and aimOldFire then
			aimHookTable.FireServer = aimOldFire
		end
		aimOldFire = aim.FireServer
		aimHookTable = aim
		aim.FireServer = aimFire
	end
	return aim
end

local function restoreAimHook()
	if aimHookTable and aimOldFire then
		aimHookTable.FireServer = aimOldFire
	end
	aimHookTable = nil
	aimOldFire = nil
	aimLastArgs = nil
end

local actionHookTable = nil
local actionOldFire = nil

local function actionFire(self, action, payload, ...)
	if CFG.noSpread and action == "Fire" and type(payload) == "table" then
		payload.aim = 255
		payload.airborne = false
	end
	return actionOldFire(self, action, payload, ...)
end

local function ensureActionHook()
	local cc = combatInstance
	if not cc or type(cc.remotes) ~= "table" then
		return nil
	end
	local act = cc.remotes.Action
	if type(act) ~= "table" or type(act.FireServer) ~= "function" then
		return nil
	end
	if actionHookTable ~= act then
		if actionHookTable and actionOldFire then
			actionHookTable.FireServer = actionOldFire
		end
		actionOldFire = act.FireServer
		actionHookTable = act
		act.FireServer = actionFire
	end
	return act
end

local function restoreActionHook()
	if actionHookTable and actionOldFire then
		actionHookTable.FireServer = actionOldFire
	end
	actionHookTable = nil
	actionOldFire = nil
end

local heldAimInstance = nil
local heldAimTable = nil
local heldAimOldSet = nil
local heldAimWeapon = nil

local function ensureHeldAimHook()
	local rs = game:GetService("ReplicatedStorage")
	local combat = rs:FindFirstChild("Combat")
	local mod = combat and combat:FindFirstChild("HeldAim")
	if not mod then
		return nil
	end
	if heldAimInstance and heldAimInstance ~= mod then
		pcall(function()
			heldAimTable.setLocal = heldAimOldSet
		end)
		heldAimInstance = nil
		heldAimTable = nil
		heldAimOldSet = nil
	end
	if not heldAimTable then
		local ok, modTable = pcall(require, mod)
		if not ok or type(modTable) ~= "table" or type(modTable.setLocal) ~= "function" then
			return nil
		end
		heldAimInstance = mod
		heldAimTable = modTable
		heldAimOldSet = modTable.setLocal
		local oldSet = heldAimOldSet
		modTable.setLocal = function(char, weapon, pitch)
			if char ~= nil and char == LP.Character then
				if weapon ~= nil then
					heldAimWeapon = weapon
				end
				if aimSpoofOn and type(aimSpoofPitch) == "number" then
					if weapon == nil then
						weapon = heldAimWeapon
					end
					if weapon ~= nil then
						pitch = aimSpoofPitch
					end
				end
			end
			return oldSet(char, weapon, pitch)
		end
	end
	return heldAimTable
end

local function restoreHeldAimHook()
	if heldAimTable and heldAimOldSet then
		pcall(function()
			heldAimTable.setLocal = heldAimOldSet
		end)
	end
	heldAimInstance = nil
	heldAimTable = nil
	heldAimOldSet = nil
	heldAimWeapon = nil
end


connections[#connections + 1] = RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end

	if CFG.stretch then
		if not stretchBaseFov then
			stretchBaseFov = cam.FieldOfView
		end
		local v = math.clamp(CFG.stretchValue or 100, 70, 120)
		cam.FieldOfView = math.clamp(stretchBaseFov * (v / 100), 20, 120)
	elseif stretchBaseFov then
		cam.FieldOfView = stretchBaseFov
		stretchBaseFov = nil
	end

	if Window:GetState() then
		if not menuCursor then
			menuCursor = true
			menuSavedMouse = { behavior = UIS.MouseBehavior, icon = UIS.MouseIconEnabled }
		end
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = true
	elseif menuCursor then
		menuCursor = false
		local saved = menuSavedMouse
		menuSavedMouse = nil
		if saved and isAtSpawn() then
			UIS.MouseBehavior = Enum.MouseBehavior.Default
			UIS.MouseIconEnabled = true
		elseif saved then
			UIS.MouseBehavior = saved.behavior
			UIS.MouseIconEnabled = saved.icon or saved.behavior == Enum.MouseBehavior.Default
		else
			UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
			UIS.MouseIconEnabled = false
		end
	end

	local targets = collectTargets()
	updateEsp(cam, targets)
	updateChams(targets)

	local meChar = LP.Character
	local meHum = meChar and meChar:FindFirstChildOfClass("Humanoid")
	local meRoot = meChar and meChar:FindFirstChild("HumanoidRootPart")
	if meHum and meRoot then
		if CFG.speedHack then
			if speedSaved == nil then
				speedSaved = meHum.WalkSpeed
			end
			local speedTarget = math.clamp(CFG.speedValue or 60, 16, 500)
			if meHum.WalkSpeed ~= speedTarget then
				meHum.WalkSpeed = speedTarget
			end
		elseif speedSaved ~= nil then
			meHum.WalkSpeed = speedSaved
			speedSaved = nil
		end
		if CFG.noclip then
			noclipSaved = noclipSaved or {}
			for _, p in ipairs(meChar:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then
					noclipSaved[p] = true
					p.CanCollide = false
				end
			end
		elseif noclipSaved then
			for p in pairs(noclipSaved) do
				if p.Parent then
					p.CanCollide = true
				end
			end
			noclipSaved = nil
		end
		if CFG.fly then
			if flySaved == nil then
				flySaved = { stand = meHum.PlatformStand }
			end
			if not meHum.PlatformStand then
				meHum.PlatformStand = true
			end
			local move = Vector3.new(0, 0, 0)
			local look = cam.CFrame.LookVector
			local right = cam.CFrame.RightVector
			if UIS:IsKeyDown(Enum.KeyCode.W) then
				move = move + look
			end
			if UIS:IsKeyDown(Enum.KeyCode.S) then
				move = move - look
			end
			if UIS:IsKeyDown(Enum.KeyCode.D) then
				move = move + right
			end
			if UIS:IsKeyDown(Enum.KeyCode.A) then
				move = move - right
			end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then
				move = move + Vector3.new(0, 1, 0)
			end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
				move = move - Vector3.new(0, 1, 0)
			end
			local flySpeed = math.clamp(CFG.flySpeed or 60, 16, 500)
			if move.Magnitude > 0 then
				move = move.Unit * flySpeed
			end
			meRoot.AssemblyLinearVelocity = move
		elseif flySaved then
			meHum.PlatformStand = flySaved.stand
			meRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			flySaved = nil
		end
		if CFG.highJump or jumpSaved then
			if jumpSaved == nil then
				jumpSaved = {
					power = meHum.JumpPower,
					use = meHum.UseJumpPower,
					height = meHum.JumpHeight,
				}
			end
			if CFG.highJump then
				local power = math.clamp(CFG.jumpPower or 120, 50, 500)
				if not meHum.UseJumpPower then
					meHum.UseJumpPower = true
				end
				if meHum.JumpPower ~= power then
					meHum.JumpPower = power
				end
			else
				meHum.JumpPower = jumpSaved.power
				meHum.UseJumpPower = jumpSaved.use
				meHum.JumpHeight = jumpSaved.height
				jumpSaved = nil
			end
		end
		if CFG.infiniteJump then
			jumpCooldown = math.max(0, jumpCooldown - (dt or 0))
			if jumpCooldown <= 0
				and UIS:IsKeyDown(Enum.KeyCode.Space)
				and meHum.FloorMaterial == Enum.Material.Air then
				local power = meHum.JumpPower
				if not meHum.UseJumpPower then
					power = math.sqrt(2 * workspace.Gravity * (meHum.JumpHeight or 7.2))
				end
				local velocity = meRoot.AssemblyLinearVelocity
				meRoot.AssemblyLinearVelocity = Vector3.new(velocity.X, power, velocity.Z)
				meHum:ChangeState(Enum.HumanoidStateType.Jumping)
				jumpCooldown = 0.2
			end
		else
			jumpCooldown = 0
		end
	end

	local center = crosshairPoint(cam)
	local me = LP.Character
	local myHum = me and me:FindFirstChildOfClass("Humanoid")
	local freeCursor = UIS.MouseBehavior == Enum.MouseBehavior.Default
	local atSpawn = isAtSpawn()
	local spawnAllowed = CFG.aimSpawn or not atSpawn
	local aiming = CFG.aimbot
		and myHum ~= nil
		and myHum.Health > 0
		and not Window:GetState()
		and not UIS:GetFocusedTextBox()
		and spawnAllowed
		and (not isrbxactive or isrbxactive())

	if aiming then
		if CFG.aimMode == 1 then
			aiming = true
		elseif CFG.aimMode == 2 then
			aiming = aimToggleState
		elseif CFG.aimMode == 3 then
			aiming = aimKeyDown
		else
			aiming = not aimKeyDown
		end
	end

	if aiming then
		local target, c, worldPos, targetChar = findAimTarget(cam, targets)
		if target and worldPos and targetChar then
			if targetChar ~= aimTargetChar then
				aimTargetChar = targetChar
				aimWait = 0
			end
			aimWait = aimWait + (dt or 0)
			if aimWait >= (CFG.aimDelay or 0) then
				local alpha = math.clamp(CFG.speed / 20, 0.05, 1)
				if freeCursor then
					if (worldPos - cam.CFrame.Position).Magnitude > 0.1 then
						local goal = CFrame.lookAt(cam.CFrame.Position, worldPos)
						local frameAlpha = 1 - (1 - alpha) ^ math.max((dt or 0.016) * 60, 0.1)
						cam.CFrame = cam.CFrame:Lerp(goal, frameAlpha)
					end
				elseif c then
					local dx = (target.X - c.X) * alpha
					local dy = (target.Y - c.Y) * alpha
					local mag = math.sqrt(dx * dx + dy * dy)
					local cap = 60
					if mag > cap then
						dx = dx / mag * cap
						dy = dy / mag * cap
					end
					if mag > 0.5 then
						mousemoverel(dx, dy)
					end
				end
			end
		else
			aimTargetChar = nil
			aimWait = 0
		end
	else
		aimTargetChar = nil
		aimWait = 0
	end

	local rageOn = CFG.rage
		and myHum ~= nil
		and myHum.Health > 0
		and not Window:GetState()
		and not UIS:GetFocusedTextBox()
		and spawnAllowed
		and (not isrbxactive or isrbxactive())

	local ragePreset = RAGE_SCAN_PRESETS[CFG.rageScan] or RAGE_SCAN_PRESETS["Высокий"]

	if not rageOn then
		rageTargetPart = nil
		rageAimPos = nil
		rageScanTimer = 0
	elseif rageTargetPart and not rageTargetPart.Parent then
		rageTargetPart = nil
		rageAimPos = nil
	end

	if rageOn then
		rageScanTimer = rageScanTimer + (dt or 0)
		if rageScanTimer >= ragePreset.interval then
			rageScanTimer = 0
			rageTargetPart = nil
			rageAimPos = nil
			local rPos, rCenter, rWorld, rChar, rPart = findAimTarget(cam, targets, CFG.rageFov, { target = CFG.rageTarget, multipoint = CFG.multipoint, rageScan = CFG.rageScan }, CFG.ragePart)
			if rWorld and rPart then
				rageTargetPart = rPart
				rageAimPos = rWorld
			end
		end
		if rageTargetPart and rageTargetPart.Parent and rageAimPos then
			if not CFG.rageSilent then
				local sp, onScreen = cam:WorldToViewportPoint(rageAimPos)
				if onScreen then
					if freeCursor then
						cam.CFrame = CFrame.lookAt(cam.CFrame.Position, rageAimPos)
					else
						local dx = sp.X - center.X
						local dy = sp.Y - center.Y
						if math.abs(dx) + math.abs(dy) > 0.5 then
							mousemoverel(dx, dy)
						end
					end
				end
			end
			if CFG.rageFire and holdingGun() and combatInstance then
				local modeAttr = LP:GetAttribute("PDMode")
				local canFight = LP:GetAttribute("PDCanFight")
				local fighting = (modeAttr == "Duel" and canFight == true) or (modeAttr == "Practice" and canFight ~= false)
				if fighting then
					pcall(function()
						combatInstance:shoot()
					end)
				end
			end
		end
	end

	local antiOn = CFG.antiAim and me ~= nil and myHum ~= nil and myHum.Health > 0 and not atSpawn
	local antiRoot = me and me:FindFirstChild("HumanoidRootPart")
	local bodyYaw = 0
	if CFG.antiBody == "Назад" then
		bodyYaw = math.pi
	elseif CFG.antiBody == "Влево" then
		bodyYaw = math.pi / 2
	elseif CFG.antiBody == "Вправо" then
		bodyYaw = -math.pi / 2
	elseif CFG.antiBody == "Життер" then
		antiJitterPhase = (antiJitterPhase + (dt or 0) * math.pi * 2 * (CFG.antiJitterHz or 6)) % (math.pi * 2)
		bodyYaw = math.rad(CFG.antiBodyJitterAngle or 90) * (math.sin(antiJitterPhase) >= 0 and 1 or -1)
	elseif CFG.antiBody == "Рандом" then
		antiRandBodyTimer = antiRandBodyTimer - (dt or 0)
		if antiRandBody == nil or antiRandBodyTimer <= 0 then
			antiRandBodyTimer = 1 / math.max(CFG.antiJitterHz or 6, 0.1)
			antiRandBody = (math.random() * 2 - 1) * math.pi
		end
		bodyYaw = antiRandBody
	elseif CFG.antiBody == "Спинбот" then
		antiSpinAngle = (antiSpinAngle + (dt or 0) * math.rad(CFG.antiSpinSpeed or 540)) % (math.pi * 2)
		bodyYaw = antiSpinAngle
	elseif CFG.antiBody == "Кастом" then
		bodyYaw = math.rad(CFG.antiBodyAngle)
	end

	local antiFlick = (os.clock() - antiFlickAt) < 0.05

	if antiRoot and antiOn and CFG.antiBody ~= "Нет" and not antiFlick then
		if autoRotateSaved == nil then
			autoRotateSaved = myHum ~= nil and myHum.AutoRotate or false
		end
		if myHum then
			myHum.AutoRotate = false
		end
		local look = cam.CFrame.LookVector
		antiRoot.CFrame = CFrame.new(antiRoot.Position) * CFrame.Angles(0, math.atan2(-look.X, -look.Z) + bodyYaw, 0)
	elseif autoRotateSaved ~= nil then
		if myHum then
			myHum.AutoRotate = autoRotateSaved
		end
		autoRotateSaved = nil
		if antiRoot then
			local look = cam.CFrame.LookVector
			antiRoot.CFrame = CFrame.new(antiRoot.Position) * CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
		end
	end

	local aimRemote = ensureAimHook()
	aimRemoteRef = aimRemote
	if CFG.noSpread then
		ensureActionHook()
	end
	if antiOn then
		ensureHeldAimHook()
	end
	local headTarget = nil
	if antiOn then
		if CFG.antiHead == "Центр" then
			headTarget = 0
		elseif CFG.antiHead == "Вверх" then
			headTarget = AIM_MAX_PITCH
		elseif CFG.antiHead == "Вниз" then
			headTarget = -AIM_MAX_PITCH
		elseif CFG.antiHead == "Життер" then
			local amp = math.clamp(math.rad(CFG.antiHeadJitterAngle or 40), 0, AIM_MAX_PITCH)
			antiHeadJitterPhase = (antiHeadJitterPhase + (dt or 0) * math.pi * 2 * (CFG.antiJitterHz or 6)) % (math.pi * 2)
			headTarget = math.sin(antiHeadJitterPhase) * amp
		elseif CFG.antiHead == "Рандом" then
			antiRandHeadTimer = antiRandHeadTimer - (dt or 0)
			if antiRandHead == nil or antiRandHeadTimer <= 0 then
				antiRandHeadTimer = 1 / math.max(CFG.antiJitterHz or 6, 0.1)
				antiRandHead = (math.random() * 2 - 1) * (AIM_MAX_PITCH - 0.01)
			end
			headTarget = antiRandHead
		elseif CFG.antiHead == "Кастом" then
			headTarget = math.clamp(math.rad(CFG.antiHeadAngle), -AIM_MAX_PITCH, AIM_MAX_PITCH)
		end
	end

	aimSpoofOn = headTarget ~= nil
	aimYieldToServer = antiFlick
	local aimWireSpoof = aimSpoofOn and not antiFlick

	if aimSpoofOn then
		local target = math.clamp(headTarget, -AIM_MAX_PITCH + 0.0087, AIM_MAX_PITCH - 0.0087)
		local headRate = AIM_STEP_RATE
		if CFG.antiHead == "Життер" or CFG.antiHead == "Рандом" then
			headRate = 30
		end
		local step = math.max(dt or 0, 0) * headRate
		local delta = target - aimSpoofPitch
		local moving = math.abs(delta) > 0.0005
		if antiSnapBack then
			antiSnapBack = false
			aimSpoofPitch = target
			moving = true
			aimSendTimer = 0
		elseif math.abs(delta) <= step then
			aimSpoofPitch = target
		else
			aimSpoofPitch = aimSpoofPitch + (delta > 0 and step or -step)
		end
		aimSendTimer = aimSendTimer - (dt or 0)
		if aimRemote
			and aimLastArgs
			and myHum ~= nil
			and myHum.Health > 0
			and aimSendTimer <= 0
			and (os.clock() - aimArgsAt) < 2 then
			if aimWireSpoof and moving then
				aimSendTimer = AIM_SEND_PERIOD
				pcall(function()
					aimRemote.FireServer(aimRemote, aimLastArgs[1], aimLastArgs[2], aimSpoofPitch, workspace:GetServerTimeNow(), aimLastArgs[5] == true)
				end)
			elseif antiFlick and aimRealPitch then
				aimSendTimer = AIM_SEND_PERIOD
				pcall(function()
					aimRemote.FireServer(aimRemote, aimLastArgs[1], aimLastArgs[2], aimRealPitch, workspace:GetServerTimeNow(), aimLastArgs[5] == true)
				end)
			end
		end
	else
		aimSpoofPitch = 0
		aimSendTimer = 0
	end

	if slideCooldown > 0 then
		slideCooldown = math.max(0, slideCooldown - (dt or 0))
	end

	local slideReady = CFG.autoSlide
		and me ~= nil
		and myHum ~= nil
		and myHum.Health > 0
		and moveInstance ~= nil
		and not Window:GetState()
		and not UIS:GetFocusedTextBox()

	if slideReady then
		if myHum.FloorMaterial == Enum.Material.Air then
			slideAirAt = os.clock()
		elseif slideCooldown <= 0
			and os.clock() - slideAirAt <= 0.6
			and UIS:IsKeyDown(Enum.KeyCode.Space) then
			local ok, slid = pcall(function()
				return moveInstance:trySlide(true)
			end)
			if ok and slid then
				slideAirAt = 0
				slideCooldown = 0.3
			end
		end
	else
		slideAirAt = 0
	end

	fovCircle.Visible = CFG.fovAimView and CFG.aimbot and spawnAllowed
	fovCircle.Position = Vector2.new(center.X, center.Y)
	fovCircle.Radius = CFG.fov

	rageCircle.Visible = CFG.fovRageView and CFG.rage and spawnAllowed
	rageCircle.Position = Vector2.new(center.X, center.Y)
	rageCircle.Radius = CFG.rageFov

	local mode = LP:GetAttribute("PDMode")
	local canFight = LP:GetAttribute("PDCanFight")
	local inMatch = (mode == "Duel" and canFight == true) or (mode == "Practice" and canFight ~= false)
	local triggerReady = CFG.triggerbot
		and inMatch
		and myHum ~= nil
		and myHum.Health > 0
		and not Window:GetState()
		and not UIS:GetFocusedTextBox()
		and UIS.MouseBehavior ~= Enum.MouseBehavior.Default
		and (not isrbxactive or isrbxactive())

	triggerCircle.Visible = CFG.fovTriggerView and CFG.triggerbot and spawnAllowed
	triggerCircle.Position = Vector2.new(center.X, center.Y)
	triggerCircle.Radius = CFG.triggerFov

	if triggerCooldown > 0 then
		triggerCooldown = math.max(0, triggerCooldown - (dt or 0))
	end

	if triggerReady and triggerCooldown <= 0 and holdingGun() then
		local tTarget, _, tWorld, tChar = findAimTarget(cam, targets, CFG.triggerFov, {
			wallCheck = CFG.triggerWallCheck,
			teamCheck = CFG.triggerTeamCheck,
		})
		if tTarget and tWorld and tChar then
			if typeof(mouse1click) == "function" then
				mouse1click()
			end
			triggerCooldown = (CFG.triggerDelay or 0) / 1000
		end
	end
end)

local tpVisible = false

local function setThirdPersonVisible(on)
	local char = LP.Character
	local cam = workspace.CurrentCamera
	if on then
		if char then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") and p.LocalTransparencyModifier ~= 0 then
					p.LocalTransparencyModifier = 0
				end
			end
		end
		if cam then
			for _, child in ipairs(cam:GetChildren()) do
				local parts
				if child:IsA("BasePart") then
					parts = { child }
				elseif child:IsA("Model") then
					parts = child:GetDescendants()
				end
				if parts then
					for _, p in ipairs(parts) do
						if p:IsA("BasePart") and p.LocalTransparencyModifier ~= 1 then
							p.LocalTransparencyModifier = 1
						end
					end
				end
			end
		end
		return
	end
	if cam then
		for _, child in ipairs(cam:GetChildren()) do
			local parts
			if child:IsA("BasePart") then
				parts = { child }
			elseif child:IsA("Model") then
				parts = child:GetDescendants()
			end
			if parts then
				for _, p in ipairs(parts) do
					if p:IsA("BasePart") and p.LocalTransparencyModifier ~= 0 then
						p.LocalTransparencyModifier = 0
					end
				end
			end
		end
	end
end

local function thirdPersonStep()
	if not CFG.thirdPerson then
		if tpVisible then
			tpVisible = false
			setThirdPersonVisible(false)
		end
		return
	end
	local cam = workspace.CurrentCamera
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not cam or not root then
		return
	end
	tpVisible = true
	setThirdPersonVisible(true)
	local side = 0
	local height = 0.6
	local dist = CFG.tpDist
	if CFG.tpMode == "Слева" then
		side = -1.8
	elseif CFG.tpMode == "Справа" then
		side = 1.8
	elseif CFG.tpMode == "Сверху" then
		height = 5.5
		dist = CFG.tpDist + 2
	end
	local view = cam.CFrame
	local pos = root.Position + Vector3.new(0, 1.5 + height, 0) - view.LookVector * dist + view.RightVector * side
	cam.CFrame = CFrame.new(pos) * view.Rotation
end

RunService:BindToRenderStep("PD_THIRD_PERSON", Enum.RenderPriority.Camera.Value + 1, thirdPersonStep)

local unloading = false

local function unload()
	if unloading then
		return
	end
	unloading = true

	for _, c in ipairs(connections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	connections = {}

	for _, e in ipairs(pool) do
		pcall(hideEsp, e)
		for _, d in pairs(e) do
			pcall(function()
				d:Remove()
			end)
		end
	end
	pool = {}

	pcall(function()
		pcall(clearChams)
		if stretchBaseFov and workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = stretchBaseFov
			stretchBaseFov = nil
		end
		fovCircle:Remove()
	end)
	pcall(function()
		triggerCircle:Remove()
	end)
	pcall(function()
		rageCircle:Remove()
	end)

	if combatProto and combatOldAttack then
		pcall(function()
			combatProto.attack = combatOldAttack
		end)
	end
	if combatProto and combatOldRender then
		pcall(function()
			combatProto.render = combatOldRender
		end)
	end
	if combatProto and combatOldShoot then
		pcall(function()
			combatProto.shoot = combatOldShoot
		end)
	end
	if combatProto and combatOldRefusal then
		pcall(function()
			combatProto.noteRefusal = combatOldRefusal
		end)
	end
	combatOldAttack = nil
	combatOldRender = nil
	combatOldShoot = nil
	combatOldRefusal = nil

	pcall(setNoSpread, false)

	pcall(function()
		RunService:UnbindFromRenderStep("PD_THIRD_PERSON")
	end)

	pcall(function()
		setThirdPersonVisible(false)
	end)

	if moveProto and moveOldWalkSpeed then
		pcall(function()
			moveProto.walkSpeed = moveOldWalkSpeed
		end)
	end
	moveOldWalkSpeed = nil

	pcall(restoreAimHook)
	pcall(restoreActionHook)
	pcall(restoreHeldAimHook)

	if autoRotateSaved ~= nil then
		local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.AutoRotate = autoRotateSaved
		end
		autoRotateSaved = nil
		local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		local cam = workspace.CurrentCamera
		if root and cam then
			local look = cam.CFrame.LookVector
			root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
		end
	end


	if getgenv().PD_ACTIVE == INSTANCE_ID then
		getgenv().PD_ACTIVE = nil
	end

	if autoSaveAlive then
		autoSaveAlive = false
		pcall(function()
			MacLib:SaveConfig(CONFIG_AUTOSAVE)
		end)
		pcall(saveKeybinds)
	end

	pcall(function()
		Window:Unload()
	end)

	if getgenv().PD_CFG == CFG then
		getgenv().PD_CFG = nil
	end
	if getgenv().PD_WINDOW == Window then
		getgenv().PD_WINDOW = nil
	end
	if getgenv().PD_MACLIB == MacLib then
		getgenv().PD_MACLIB = nil
	end
	if getgenv().PD_MENU_UNLOAD == unload then
		getgenv().PD_MENU_UNLOAD = nil
	end
	if getgenv().PD_MISC then
		getgenv().PD_MISC = nil
	end
end

getgenv().PD_MENU_UNLOAD = unload

Window.onUnloaded(function()
	unload()
end)

if typeof(STATE) == "table" and STATE.onCleanup then
	STATE.onCleanup(unload)
end

pcall(loadConfigNow)
pcall(saveConfigNow)

TabVisual:Select()

Window:Notify({
	Title = "HackMod",
	Description = "Меню загружено. Открыть — Insert",
	Lifetime = 4,
})
