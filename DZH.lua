-- 128B!t Hub X | Drag Zombie Home | iWiseeHUB features on the 128Bit Library UI
local env = _G
if getgenv then env = getgenv() end
if env.IWISEE_UNLOAD then pcall(env.IWISEE_UNLOAD) end
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local LIBRARY_URL = "https://raw.githubusercontent.com/x2realize/128Bit.Libary/refs/heads/main/Library.lua"
local LOGO_ID = "rbxassetid://97177675697505"
local BACKGROUND_ID = "rbxassetid://109431613356049"

local running = true
local function alive() return running end

local Conns = {}
local function connect(signal, fn)
	local c = signal:Connect(fn)
	Conns[#Conns + 1] = c
	return c
end

local State = {
	Farm = false, Grab = false, Heavy = true, Swing = false, Smart = false, Skill = false, Boss = false,
	Drop = false, Pass = false, Ice = false, Buy = false,
	Zone = 1, PenMode = 1, Method = 1, BuyFor = 1,
}
local ZONE_PICKS = { { "Nearest" }, { "Misty Forest", "forest" }, { "Hollow Peaks", "peaks" },
	{ "Sky Islands", "isles" }, { "Blooming Hills", "hills" } }
local PEN_MODES = { "Instant TP", "Tween TP" }
local METHODS = { "Auto", "Remote", "Tap / Keys" }
local BUYS = { "Equipped Weapon", "All Weapons", "Knuckles", "Dagger", "Greatsword", "Katana", "Axe" }

local Act = {}
local notice, noticeAt = "", -100
local problem = nil
local Library = nil

local function notify(head, content, kind)
	if not Library then return end
	pcall(function()
		Library:Notify({ Title = head, Content = content, Type = kind or "Info", Duration = 2.5 })
	end)
end

local function toast(head, message, quiet)
	notice, noticeAt = head .. ": " .. message, os.clock()
	if not quiet then notify(head, message, "Info") end
end

local Labels, Shown = {}, {}

local function put(key, content)
	content = tostring(content)
	if Shown[key] == content then return end
	Shown[key] = content
	local label = Labels[key]
	if label then
		pcall(function() label:SetText(content) end)
	end
end

local function fit(content, limit)
	content = tostring(content)
	if #content > limit then return content:sub(1, limit - 2) .. ".." end
	return content
end

local function loadLibrary()
	local body = nil
	if type(request) == "function" then
		local ok, response = pcall(request, { Url = LIBRARY_URL, Method = "GET" })
		if ok and response and response.Success then body = response.Body end
	end
	if not body then
		local ok, result = pcall(function() return game:HttpGet(LIBRARY_URL) end)
		if ok then body = result end
	end
	assert(body, "Failed to download UI library.")
	local chunk, compileError = loadstring(body)
	assert(chunk, compileError)
	return chunk()
end

local loaded, result = pcall(loadLibrary)
if not loaded then
	warn("[iWiseeHUB] " .. tostring(result))
	return
end
Library = result

-- the library's own X button calls Library:Unload, so it has to run our teardown too
local libraryUnload = Library.Unload
local unloaded = false
local function unloadAll()
	if unloaded then return end
	unloaded = true
	running = false
	for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
	pcall(libraryUnload, Library)
end
env.IWISEE_UNLOAD = unloadAll
Library.Unload = function()
	if env.IWISEE_UNLOAD then env.IWISEE_UNLOAD() end
end

local Window = Library:Window({
	Name = "128B!t OFFICIAL",
	SubName = "Drag Zombie Home",
	Logo = LOGO_ID,
	UIMode = "Mobile",
	Background = BACKGROUND_ID,
	PanelTransparency = 0.5,
	ElementTransparency = 0.55,
})

Library:Watermark("128B!t Hub X", LOGO_ID)

local function addPage(name, icon)
	local success, page = pcall(function()
		return Window:Page({ Name = name, Icon = icon })
	end)
	if success and page then
		return page
	end
	return Window:Page({ Name = name })
end

local Tabs = {
	Farm = addPage("Farm", "home"),
	Fight = addPage("Fight", "swords"),
	Present = addPage("Present", "gift"),
	Shop = addPage("Shop", "shopping-cart"),
	Teleport = addPage("Teleport", "map-pin"),
	Info = addPage("Info", "info"),
}

local Descriptions = {
	-- Farm
	FarmToggle = "เดินไปหาซอมบี้ หันหน้าใส่ แล้วตีให้สลบ",
	GrabToggle = "แบกซอมบี้ที่สลบกลับคอกของคุณ",
	HeavyToggle = "ข้ามซอมบี้ตัวหนัก (Tank, Bruiser) ตอนฟาร์ม",
	ZoneDropdown = "เลือกโซนที่จะฟาร์ม",
	MoveModeDropdown = "วิธีเคลื่อนที่ตอนตามหลังซอมบี้และตอนพากลับคอก: วาร์ปทันที หรือ Tween ไป",
	-- Fight
	SwingToggle = "ฟาดอัตโนมัติเมื่อซอมบี้อยู่ในระยะ",
	SmartToggle = "ป้องกัน หลบ ออกจากโซนแดง และถอยเมื่อเลือดต่ำ",
	SkillToggle = "ใช้สกิลอาวุธทันทีที่พร้อม",
	BossToggle = "สู้ Zombie King เมื่อบอสออกมา",
	MethodDropdown = "วิธีโจมตี: อัตโนมัติ / Remote / จำลองการกดปุ่ม",
	-- Present
	DropToggle = "เดินไปเก็บของขวัญที่ตกอยู่บนพื้น",
	PassToggle = "รับรางวัล Present Pass ทุกขั้นที่ปลดล็อกแล้ว",
	IceToggle = "ทุบก้อนน้ำแข็งเพื่อเอาของขวัญข้างใน",
	-- Shop
	BuyToggle = "ลองซื้อสกิลถัดไปทุก 5 วินาที (เกมขายเฉพาะที่เงินพอ)",
	BuyForDropdown = "เลือกอาวุธที่จะซื้อสกิลให้",
	-- Info
	RecordToggle = "บันทึก remote ที่คุณยิงเอง ลองตีและใช้สกิลด้วยมือตอนเปิด",
}

local function addToggle(section, flag, name, default, callback)
	local silent = false
	local element = section:Toggle({
		Name = name,
		Flag = flag,
		Desc = Descriptions[flag] or "",
		Default = default or false,
		Callback = function(value)
			if silent then return end
			callback(value)
		end,
	})
	return {
		set = function(value)
			silent = true
			pcall(function() element:Set(value) end)
			task.defer(function()
				silent = false
			end)
		end,
	}
end

local function stateToggle(section, flag, name, key)
	return addToggle(section, flag, name, State[key], function(value)
		State[key] = value
		if Act[key] then Act[key](value) end
	end)
end

local function addPick(section, flag, name, items, key)
	return section:Dropdown({
		Name = name,
		Flag = flag,
		Desc = Descriptions[flag] or "",
		Items = items,
		Default = items[State[key]],
		Multi = false,
		Callback = function(value)
			local index = table.find(items, value)
			if index then State[key] = index end
		end,
	})
end

local function addLabel(section, key, initial)
	Labels[key] = section:Label(initial or "-")
	Shown[key] = initial or "-"
end

local zoneNames = {}
for i, zone in ipairs(ZONE_PICKS) do zoneNames[i] = zone[1] end

-- Farm
local farmSection = Tabs.Farm:Section({ Name = "Farm", Side = 1 })
stateToggle(farmSection, "FarmToggle", "Auto Farm Zombie", "Farm")
stateToggle(farmSection, "GrabToggle", "Auto Grab Zombie", "Grab")
stateToggle(farmSection, "HeavyToggle", "Skip Heavy Zombies", "Heavy")
addPick(farmSection, "ZoneDropdown", "Farm Zone", zoneNames, "Zone")
addPick(farmSection, "MoveModeDropdown", "Move Mode", PEN_MODES, "PenMode")

local farmStatusSection = Tabs.Farm:Section({ Name = "Status", Side = 2 })
addLabel(farmStatusSection, "status", "Starting...")
addLabel(farmStatusSection, "home", "Home: 0")

-- Fight
local combatSection = Tabs.Fight:Section({ Name = "Combat", Side = 1 })
stateToggle(combatSection, "SwingToggle", "Auto Swing", "Swing")
stateToggle(combatSection, "SmartToggle", "Auto Smart Fight", "Smart")
stateToggle(combatSection, "SkillToggle", "Auto Skill", "Skill")
stateToggle(combatSection, "BossToggle", "Auto Boss", "Boss")
addPick(combatSection, "MethodDropdown", "Attack Method", METHODS, "Method")

local fightInfoSection = Tabs.Fight:Section({ Name = "Fight Info", Side = 2 })
addLabel(fightInfoSection, "attack", "Attack: -")
addLabel(fightInfoSection, "skill", "Skill: -")
addLabel(fightInfoSection, "dodge", "Anti AFK is always on.")

-- Present
local presentSection = Tabs.Present:Section({ Name = "Presents", Side = 1 })
stateToggle(presentSection, "DropToggle", "Auto Collect Drops", "Drop")
stateToggle(presentSection, "PassToggle", "Auto Collect Pass", "Pass")
stateToggle(presentSection, "IceToggle", "Auto Hit Ice", "Ice")

local presentInfoSection = Tabs.Present:Section({ Name = "Counters", Side = 2 })
addLabel(presentInfoSection, "drops", "Drops: 0  Ice: 0")
addLabel(presentInfoSection, "presents", "Presents found: -")
addLabel(presentInfoSection, "presentLast", "-")
addLabel(presentInfoSection, "passLast", "-")

-- Shop
local shopSection = Tabs.Shop:Section({ Name = "Skills", Side = 1 })
stateToggle(shopSection, "BuyToggle", "Auto Buy Skill", "Buy")
addPick(shopSection, "BuyForDropdown", "Buy For", BUYS, "BuyFor")

local shopInfoSection = Tabs.Shop:Section({ Name = "Shop Info", Side = 2 })
addLabel(shopInfoSection, "weapon", "Weapon: -")
addLabel(shopInfoSection, "buyLast", "-")

-- Teleport
local locationSection = Tabs.Teleport:Section({ Name = "Locations", Side = 1 })
do
	local spots = {
		{ "Camp", "camp", "วาร์ปไปแคมป์" },
		{ "My Pen", "pen", "วาร์ปเข้าคอกของคุณ" },
		{ "Misty Forest", "forest", "วาร์ปไปโซน Misty Forest" },
		{ "Hollow Peaks", "peaks", "วาร์ปไปโซน Hollow Peaks" },
		{ "Sky Islands", "isles", "วาร์ปไปโซน Sky Islands" },
		{ "Blooming Hills", "hills", "วาร์ปไปโซน Blooming Hills" },
		{ "Boss Arena", "boss", "วาร์ปไปสนามบอส" },
	}
	for _, spot in ipairs(spots) do
		locationSection:Button({
			Name = spot[1],
			Desc = spot[3],
			Callback = function()
				if Act.Travel then Act.Travel(spot[2]) end
			end,
		})
	end
end

local penSection = Tabs.Teleport:Section({ Name = "Pen", Side = 2 })
penSection:Button({
	Name = "Save Pen Here",
	Desc = "ยืนในคอกของคุณแล้วกด เพื่อจำตำแหน่งคอก",
	Callback = function()
		if Act.Travel then Act.Travel("save") end
	end,
})
addLabel(penSection, "pen", "Pen: not found yet")

-- Info
local reportSection = Tabs.Info:Section({ Name = "Report", Side = 1 })

local recordOn = false
local recordToggle = nil
recordToggle = addToggle(reportSection, "RecordToggle", "Record Actions", false, function(value)
	if value == recordOn then return end
	local on = Act.Record and Act.Record() or false
	recordOn = on
	if on ~= value and recordToggle then recordToggle.set(on) end
end)

reportSection:Button({
	Name = "Copy Report",
	Desc = "คัดลอกรายงานสถานะทั้งหมดไปวางในแชท",
	Callback = function()
		local content = problem or "[iWiseeHUB] features are still loading"
		if Act.Report then
			local ok, value = pcall(Act.Report)
			content = ok and value or (content .. "\nreport failed: " .. tostring(value))
		end
		local copy = setclipboard or toclipboard
		if copy and pcall(copy, content) then
			toast("Report", "copied, paste it in the chat")
		else
			toast("Report", "clipboard is not supported")
			print(content)
		end
	end,
})

local infoSection = Tabs.Info:Section({ Name = "Info", Side = 2 })
addLabel(infoSection, "player", fit(LP.Name, 38))
addLabel(infoSection, "keys", "Keys: -")
addLabel(infoSection, "note", "Note: -")

-- screen rectangle of the hub, so synthetic taps never land on it
local function windowRect()
	local ok, position, size = pcall(function()
		local frame = Window.Items["MainFrame"].Instance
		if Window.IsOpen and frame.Visible then return frame.AbsolutePosition, frame.AbsoluteSize end
		return nil, nil
	end)
	if ok and position and size then return position, size end
	return nil, nil
end

local function features()
	local logs, res, recorded = {}, {}, {}
	local count = { home = 0, drops = 0, ice = 0 }
	local function addLog(line)
		line = tostring(line)
		if logs[#logs] == line then return end
		logs[#logs + 1] = line
		if #logs > 20 then table.remove(logs, 1) end
	end
	local function now() return os.clock() end
	local function serverNow()
		local ok, value = pcall(function() return workspace:GetServerTimeNow() end)
		return ok and value or os.time()
	end
	local function attr(o, name)
		local ok, value = pcall(function() return o:GetAttribute(name) end)
		if ok then return value end
		return nil
	end
	local function flat(v) return Vector3.new(v.X, 0, v.Z) end
	local function unit(v, fallback)
		if v.Magnitude > 0.05 then return v.Unit end
		return fallback or Vector3.new(0, 0, -1)
	end
	local function remoteFolder() return RS:FindFirstChild("Remotes") end
	local function remote(name)
		local folder = remoteFolder()
		local found = folder and folder:FindFirstChild(name)
		if not found then addLog("remote missing: " .. name) end
		return found
	end
	local function fire(name, ...)
		local found = remote(name)
		if not found then return false end
		local ok, message = pcall(found.FireServer, found, ...)
		if not ok then addLog(name .. ": " .. tostring(message)) end
		return ok
	end

	local Game = {}
	local function loadModules()
		local shared_ = RS:WaitForChild("Shared", 20)
		if not shared_ then
			addLog("ReplicatedStorage.Shared not found (wrong game?)")
			return
		end
		for _, name in ipairs({ "Config", "Trees", "LostPresents", "Pass", "CampPlan", "Economy" }) do
			task.spawn(function()
				local module = shared_:FindFirstChild(name)
				if not module then
					addLog(name .. " module not found")
					return
				end
				local ok, value = pcall(require, module)
				if ok and type(value) == "table" then
					Game[name] = value
				else
					addLog("require " .. name .. ": " .. tostring(value))
				end
			end)
		end
	end

	local function character() return LP.Character end
	local function root()
		local c = character()
		return c and c:FindFirstChild("HumanoidRootPart")
	end
	local function humanoid()
		local c = character()
		return c and c:FindFirstChildOfClass("Humanoid")
	end
	local function isDown()
		local h = humanoid()
		if h and h.Health <= 0 then return true end
		return attr(LP, "Knocked") ~= nil or attr(LP, "Down") == true
	end
	local function dragging() return attr(LP, "Dragging") == true end
	local function healthRatio()
		local h = humanoid()
		if not h or not h.MaxHealth or h.MaxHealth <= 0 then return 1 end
		return h.Health / h.MaxHealth
	end
	local function still(r)
		pcall(function() r.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
	end
	local function place(position, look)
		local r = root()
		if not r then return false end
		local ok = pcall(function()
			if look and flat(look - position).Magnitude > 0.2 then
				r.CFrame = CFrame.lookAt(position, Vector3.new(look.X, position.Y, look.Z))
			else
				r.CFrame = CFrame.new(position)
			end
		end)
		still(r)
		return ok
	end
	local function face(position)
		local r = root()
		if not r then return end
		pcall(function()
			if flat(position - r.Position).Magnitude > 0.2 then
				r.CFrame = CFrame.lookAt(r.Position, Vector3.new(position.X, r.Position.Y, position.Z))
			end
		end)
	end

	local rayParams = nil
	local function ray(from, direction)
		local ok, hit = pcall(function()
			if not rayParams then
				rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Exclude
				pcall(function() rayParams.RespectCanCollide = true end)
			end
			local ignore = {}
			if character() then ignore[#ignore + 1] = character() end
			local folder = workspace:FindFirstChild("Zombies")
			if folder then ignore[#ignore + 1] = folder end
			rayParams.FilterDescendantsInstances = ignore
			return workspace:Raycast(from, direction, rayParams)
		end)
		if ok then return hit end
		return nil
	end
	local function groundAt(x, z, fromY)
		local hit = ray(Vector3.new(x, fromY, z), Vector3.new(0, -600, 0))
		return hit and hit.Position.Y
	end

	local BUSY = { ko = true, dragged = true, carried = true, penned = true, digging = true, rising = true }
	local WINDUP = { Walker = 0.6, Runner = 0.45, Jumper = 0.45, Tank = 1, Bruiser = 0.6, Spewer = 0.6,
		SuperSense = 1, Trapper = 1.15, King = 1.2 }
	local REACH = { Walker = 6.5, Runner = 4.5, Jumper = 15, Tank = 7, Bruiser = 6.5, Spewer = 20,
		SuperSense = 5, Trapper = 5, King = 16 }
	local HEAVY = { Tank = true, Bruiser = true, King = true, Trapper = true }
	local skip = {}
	local function skipped(o) return (skip[o] or 0) > now() end
	local function kindOf(model)
		local kind = attr(model, "Kind")
		if type(kind) == "string" then return kind end
		return model.Name
	end
	local function zombies()
		local list = {}
		local folder = workspace:FindFirstChild("Zombies")
		local mine = root()
		if not folder then return list end
		for _, model in ipairs(folder:GetChildren()) do
			local part = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso")
			if part then
				local position = part.Position
				list[#list + 1] = {
					model = model, root = part, pos = position, kind = kindOf(model),
					state = attr(model, "State"),
					dist = mine and (position - mine.Position).Magnitude or 1e9,
				}
			end
		end
		return list
	end
	local function inZone(position, key)
		if not key then return position.Z < 24 end
		local config = Game.Config
		local zones = config and config.WORLD and config.WORLD.zones
		if zones then
			for _, zone in ipairs(zones) do
				if zone.key == key then return position.Z >= zone.zMin and position.Z <= zone.zMax end
			end
		end
		return position.Z < 24
	end
	local function nearest(list, accept)
		local best = nil
		for _, z in ipairs(list) do
			if not skipped(z.model) and accept(z) and (not best or z.dist < best.dist) then best = z end
		end
		return best
	end
	local function standing(z) return not BUSY[z.state] end
	local function isBoss(z) return z.kind == "King" end

	local function weaponId()
		local c = character()
		if not c then return nil end
		for _, child in ipairs(c:GetChildren()) do
			local id = attr(child, "WeaponId")
			if id then return tostring(id) end
		end
		return nil
	end
	local function equip()
		if weaponId() then return end
		pcall(function()
			for _, tool in ipairs(LP:FindFirstChildOfClass("Backpack"):GetChildren()) do
				if attr(tool, "WeaponId") then
					humanoid():EquipTool(tool)
					break
				end
			end
		end)
	end

	local VIM = nil
	pcall(function() VIM = game:GetService("VirtualInputManager") end)
	local vimOk = VIM ~= nil and pcall(function() VIM:SendMouseMoveEvent(0, 0, game) end)
	local function tapKey(name)
		if not vimOk then return false end
		local ok = pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode[name], false, game) end)
		task.delay(0.08, function()
			pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode[name], false, game) end)
		end)
		return ok
	end
	local function tapPoint()
		local x, y = 600, 250
		pcall(function()
			local view = workspace.CurrentCamera.ViewportSize
			x, y = view.X * 0.68, view.Y * 0.4
			local p, s = windowRect()
			if p and s and x > p.X - 24 and x < p.X + s.X + 24 and y > p.Y - 24 and y < p.Y + s.Y + 24 then
				y = math.max(20, p.Y - 28)
				if p.Y < 60 then y = math.min(view.Y - 40, p.Y + s.Y + 28) end
			end
		end)
		return math.floor(x), math.floor(y)
	end
	local function tapScreen()
		local x, y = tapPoint()
		if vimOk then
			local ok = pcall(function() VIM:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
			task.delay(0.05, function()
				pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end)
			end)
			return ok
		end
		return (pcall(function()
			local user = game:GetService("VirtualUser")
			user:CaptureController()
			user:Button1Down(Vector2.new(x, y))
			task.delay(0.05, function() user:Button1Up(Vector2.new(x, y)) end)
		end))
	end

	local Attack = { way = "remote", proven = false, tries = 0, combo = 0, nextAt = 0, target = nil,
		mark = nil, markOf = nil, skillAt = {}, skillTurn = 0, guardUntil = 0, dashAt = -100, nextSkill = 0 }
	local function wayNow()
		if State.Method == 2 then return "remote" end
		if State.Method == 3 then return "tap" end
		return Attack.way
	end
	local function hurtMark(model)
		local parts = {}
		local ok, all = pcall(function() return model:GetAttributes() end)
		if ok then
			for name, value in pairs(all) do
				local low = string.lower(tostring(name))
				if low:find("hp") or low:find("health") or low:find("posture") or low:find("tough")
					or low:find("hurt") or low:find("hit") then
					parts[#parts + 1] = low .. "=" .. tostring(value)
				end
			end
		end
		local h = model:FindFirstChildOfClass("Humanoid")
		if h then parts[#parts + 1] = "h=" .. tostring(h.Health) end
		table.sort(parts)
		return table.concat(parts, ";")
	end
	local function prove(target)
		if Attack.proven then return end
		if Attack.markOf == target.model then
			local state = target.state
			if state == "stagger" or state == "ko" or state == "down" or hurtMark(target.model) ~= Attack.mark then
				Attack.proven = true
				res.attack = "hits land with " .. wayNow()
				return
			end
		else
			Attack.markOf, Attack.mark, Attack.tries = target.model, hurtMark(target.model), 0
		end
		Attack.tries = Attack.tries + 1
		if State.Method == 1 and Attack.tries > 9 then
			Attack.way = Attack.way == "remote" and "tap" or "remote"
			Attack.tries = 0
			addLog("no hit seen, attack method now " .. Attack.way)
		end
	end
	local function inReach(list)
		local r = root()
		local hits = {}
		if not r then return hits end
		local look = flat(r.CFrame.LookVector)
		for _, z in ipairs(list) do
			if #hits < 3 and standing(z) and z.dist <= 10 then
				local way = flat(z.pos - r.Position)
				if way.Magnitude < 2 or unit(way):Dot(unit(look)) > 0.1 then hits[#hits + 1] = z end
			end
		end
		return hits
	end
	local function swing(models)
		Attack.combo = Attack.combo % 4 + 1
		if wayNow() == "tap" then
			tapScreen()
		else
			fire("Axe", "swing", Attack.combo, models, 0)
		end
	end

	local FALLBACK = {
		axe = { R = "buzzsaw", Z = "comeback", X = "berserk" },
		greatsword = { R = "cleaver", Z = "landsplitter", X = "macabre", T = "rubble" },
		dagger = { R = "frenzy", T = "trick", X = "barrage", Z = "sky" },
		knuckles = { R = "spinningkick" },
	}
	local function skillsOf(weapon)
		local found = {}
		local config = Game.Config and weapon and Game.Config[string.upper(weapon)]
		if config and type(config.skills) == "table" then
			for key_, skill in pairs(config.skills) do
				if type(skill) == "table" and skill.id then
					local letter = skill.key or key_
					if type(letter) == "string" then found[#found + 1] = { key = letter, id = skill.id } end
				end
			end
		end
		if #found == 0 then
			local known = FALLBACK[weapon or "knuckles"] or {}
			for _, letter in ipairs({ "R", "Z", "X", "T" }) do
				if known[letter] or vimOk then found[#found + 1] = { key = letter, id = known[letter] } end
			end
		end
		table.sort(found, function(a, b) return a.key < b.key end)
		return found, config
	end
	local function castSkill()
		if now() < Attack.nextSkill then return end
		local weapon = weaponId() or "knuckles"
		local list, config = skillsOf(weapon)
		if #list == 0 then return end
		local keys_ = vimOk and State.Method ~= 2
		for _ = 1, #list do
			Attack.skillTurn = Attack.skillTurn % #list + 1
			local skill = list[Attack.skillTurn]
			local id = skill.id or skill.key
			local data = config and skill.id and config[skill.id]
			local cooldown = data and tonumber(data.cooldown) or 8
			if now() >= (Attack.skillAt[id] or 0) then
				local done = false
				if keys_ then done = tapKey(skill.key) end
				if not done and skill.id then done = fire("Axe", "skill", skill.id) end
				if done then
					Attack.skillAt[id] = now() + cooldown + 0.2
					Attack.nextSkill = now() + 1.3
					res.skill = "last: " .. tostring(id)
					return
				end
			end
		end
	end
	local function attackStep()
		if not (State.Farm or State.Swing or State.Boss or State.Skill) then return end
		if isDown() or dragging() or now() < Attack.guardUntil then return end
		local r = root()
		if not r then return end
		if not Attack.proven and Attack.markOf then
			local state = attr(Attack.markOf, "State")
			if state == "ko" or state == "stagger" or state == "down" then
				Attack.proven = true
				res.attack = "hits land with " .. wayNow()
			end
		end
		local list = zombies()
		local models, target = {}, nil
		for _, z in ipairs(inReach(list)) do
			models[#models + 1] = z.model
			if not target or z.model == Attack.target then target = z end
		end
		if not target then
			local close = nearest(list, function(z) return standing(z) and z.dist <= 9 end)
			if close and (State.Swing or State.Farm or State.Boss) then
				face(close.pos)
				target, models = close, { close.model }
			end
		end
		if not target then return end
		if State.Skill then castSkill() end
		if (State.Swing or State.Farm or State.Boss) and now() >= Attack.nextAt then
			Attack.nextAt = now() + (Attack.combo == 3 and 0.78 or 0.64)
			equip()
			prove(target)
			swing(models)
		end
	end

	local reacted = {}
	local function escape(direction, distance)
		local r = root()
		if not r then return end
		local from = r.Position
		local way = unit(flat(direction))
		local wall = ray(from, way * (distance + 2))
		if wall then distance = math.max(2, (wall.Position - from).Magnitude - 2) end
		Attack.dashAt = now()
		fire("Dash", serverNow())
		local to = from + way * distance
		place(to, to - way)
	end
	local function guard(seconds)
		if now() < Attack.guardUntil then return end
		Attack.guardUntil = now() + seconds
		fire("Axe", "guard", true)
		task.delay(seconds, function() fire("Axe", "guard", false) end)
	end
	local function facingMe(z, r)
		local to = flat(r.Position - z.pos)
		if to.Magnitude < 3 then return true end
		local ok, look = pcall(function() return flat(z.root.CFrame.LookVector) end)
		return not ok or unit(look):Dot(unit(to)) > 0.25
	end
	local function dodgeZombies(r)
		for _, z in ipairs(zombies()) do
			local winding = z.state == "windup" or z.state == "charge"
			if not winding then
				reacted[z.model] = nil
			elseif not reacted[z.model] and z.dist <= (REACH[z.kind] or 7) + 3 and facingMe(z, r) then
				reacted[z.model] = true
				local data = Game.Config and Game.Config.KINDS and Game.Config.KINDS[z.kind]
				local windup = data and tonumber(data.windup) or WINDUP[z.kind] or 0.6
				local model = z.model
				local heavy = HEAVY[z.kind] or z.state == "charge"
				local dashNow = heavy and now() - Attack.dashAt > 2
				task.delay(math.max(0, windup - (dashNow and 0.28 or 0.17)), function()
					local mine = root()
					local part = model.Parent and model:FindFirstChild("HumanoidRootPart")
					if not (running and State.Smart and mine and part) or isDown() then return end
					if (part.Position - mine.Position).Magnitude > (REACH[z.kind] or 7) + 4 then return end
					if dashNow then
						escape(mine.Position - part.Position, 14)
						res.dodge = "dashed away from " .. z.kind
					else
						guard(0.5)
						res.dodge = "guarded " .. z.kind
					end
				end)
			end
		end
	end
	local function dodgeMarks(r)
		local ok, marks = pcall(function() return game:GetService("CollectionService"):GetTagged("ZombieMark") end)
		if not ok then return end
		local time_ = serverNow()
		for _, mark in ipairs(marks) do
			local hitAt = attr(mark, "HitAt")
			if type(hitAt) == "number" and not attr(mark, "Done") and hitAt - time_ < 0.55 and hitAt - time_ > -0.1
				and now() - Attack.dashAt > 0.5 then
				local inside, away, far = false, nil, 8
				pcall(function()
					local at = mark.CFrame.Position
					local size = mark.Size
					local half = math.max(size.X, size.Z) / 2
					local gap = flat(r.Position - at)
					inside = gap.Magnitude < half + 1.5 and math.abs(r.Position.Y - at.Y) < 14
					away = unit(gap, flat(r.CFrame.LookVector) * -1)
					far = half - gap.Magnitude + 5
				end)
				if inside then
					escape(away, math.min(far, 45))
					res.dodge = "left a red zone"
					return
				end
			end
		end
	end
	local function smartStep()
		if not State.Smart or isDown() or dragging() then return end
		local r = root()
		if not r then return end
		dodgeMarks(r)
		dodgeZombies(r)
	end

	local Pen = { saved = nil, note = "not found yet", glideOnly = false, tries = 0 }
	local function penSpot()
		if Pen.saved then
			Pen.note = "saved by you"
			return Pen.saved, nil
		end
		local plot = attr(LP, "Plot")
		local plan = Game.CampPlan
		if plan and type(plot) == "number" then
			local inside, outside = nil, nil
			pcall(function()
				local frame_ = plan.frame(plan.bases[plot], plot)
				local gate = plan.yard.gate
				local side = gate < 0 and -1 or 1
				inside = frame_ * Vector3.new(0, 3.5, gate * 0.45)
				outside = frame_ * Vector3.new(0, 3.5, gate + side * 9)
			end)
			if inside then
				Pen.note = "plot " .. plot
				return inside, outside
			end
		end
		local marker = workspace.Terrain and workspace.Terrain:FindFirstChild("BaseMarker")
		if marker then
			local at = marker.WorldPosition
			local r = root()
			local y = groundAt(at.X, at.Z, at.Y - 1) or (r and r.Position.Y - 3) or 0
			local gate = Vector3.new(at.X, y + 3.5, at.Z)
			local back = unit(flat(gate - Vector3.new(0, 0, 76)))
			Pen.note = "from the base marker"
			return gate + back * 9, gate - back * 9
		end
		Pen.note = "not found"
		return nil, nil
	end
	local function noclip()
		local c = character()
		if not c then return end
		for _, part in ipairs(c:GetChildren()) do
			pcall(function()
				if part:IsA("BasePart") then part.CanCollide = false end
			end)
		end
	end
	local function glide(to, speed, keepGoing)
		local r = root()
		if not r then return false end
		local limit = now() + (to - r.Position).Magnitude / speed + 6
		local last = now()
		while alive() and now() < limit do
			r = root()
			if not r or isDown() or (keepGoing and not keepGoing()) then return false end
			local gap = to - r.Position
			local step_ = speed * math.min(0.1, math.max(0.016, now() - last))
			last = now()
			noclip()
			if gap.Magnitude <= step_ then
				place(to)
				return true
			end
			place(r.Position + gap.Unit * step_, to)
			task.wait()
		end
		return false
	end
	local function glideHome(inside, outside, speed)
		local r = root()
		if not r then return end
		local function wanted() return State.Grab and dragging() end
		if r.Position.Z < 18 then
			local gateX = 0
			for _, x in ipairs({ -90, 90 }) do
				if math.abs(r.Position.X - x) < math.abs(r.Position.X - gateX) then gateX = x end
			end
			local y1 = groundAt(gateX, 4, 80)
			local y2 = groundAt(gateX, 34, 80)
			if not glide(Vector3.new(gateX, (y1 or r.Position.Y - 3) + 3.5, 4), speed, wanted) then return end
			if not glide(Vector3.new(gateX, (y2 or r.Position.Y - 3) + 3.5, 34), speed, wanted) then return end
		end
		if outside and not glide(outside, speed, wanted) then return end
		glide(inside, speed, wanted)
	end

	local Held = { model = nil }
	local function delivered()
		if Held.model and attr(Held.model, "State") == "penned" then
			count.home = count.home + 1
			Held.model = nil
			return true
		end
		return false
	end
	local function waitRelease(seconds)
		local limit = now() + seconds
		while now() < limit and alive() and dragging() do task.wait(0.1) end
		return not dragging()
	end
	local function deliver()
		local inside, outside = penSpot()
		if not inside then
			res.home = "PEN NOT FOUND: stand in your pen, Teleport tab, Save Pen Here"
			return
		end
		res.home = "bringing the zombie home"
		if State.PenMode == 1 and not Pen.glideOnly then
			local r = root()
			local farAway = r and (inside - r.Position).Magnitude > 30
			place(inside)
			task.wait(0.8)
			if not dragging() and farAway and Held.model and not delivered() then
				task.wait(0.8)
				local part = Held.model and Held.model.Parent and Held.model:FindFirstChild("HumanoidRootPart")
				if part and (part.Position - inside).Magnitude > 40 and attr(Held.model, "State") ~= "penned" then
					Pen.glideOnly = true
					addLog("instant TP drops the zombie, using Tween TP from now on")
					res.home = "instant TP dropped it, using Tween TP"
					return
				end
			end
		else
			glideHome(inside, outside, 34)
		end
		if dragging() then
			local r = root()
			if r and (inside - r.Position).Magnitude < 6 then
				if outside then glide(outside, 24) end
				glide(inside, 24)
				if not waitRelease(1.2) then
					fire("LetGo", "grab")
					waitRelease(1)
				end
			end
		end
		task.wait(0.4)
		if not dragging() then
			if not delivered() then
				task.wait(0.8)
				delivered()
			end
		end
	end
	local function grab(z)
		res.home = "grabbing " .. z.kind
		Held.model = z.model
		for _ = 1, 3 do
			local r = root()
			local part = z.model.Parent and z.model:FindFirstChild("HumanoidRootPart")
			if not (r and part) or isDown() then return end
			local side = unit(flat(r.Position - part.Position), Vector3.new(0, 0, 1))
			place(part.Position + side * 2.5 + Vector3.new(0, 1.5, 0), part.Position)
			task.wait(0.25)
			fire("LetGo", "grab")
			local limit = now() + 0.8
			while now() < limit and not dragging() do task.wait(0.05) end
			if dragging() then return end
		end
		Held.model = nil
		skip[z.model] = now() + 8
		res.home = "could not grab that one"
	end

	local Scan = { at = -100, drops = {}, ice = {} }
	local function scan()
		if now() - Scan.at < 6 then return end
		Scan.at = now()
		local drops, ice = {}, {}
		pcall(function()
			for _, o in ipairs(workspace:GetDescendants()) do
				if o:IsA("BasePart") and attr(o, "Id") then
					if attr(o, "Till") and attr(o, "Fly") then drops[#drops + 1] = o end
					if attr(o, "Hp") and attr(o, "Kind") and attr(o, "At") then ice[#ice + 1] = o end
				end
			end
		end)
		Scan.drops, Scan.ice = drops, ice
	end
	local function tagged(module, field, fallback)
		local tag = Game[module] and Game[module][field]
		if tag then
			local ok, list = pcall(function() return game:GetService("CollectionService"):GetTagged(tag) end)
			if ok and #list > 0 then return list end
		end
		scan()
		return Scan[fallback]
	end
	local function nextDrop()
		local r = root()
		if not r then return nil end
		local time_, best, bestDist = serverNow(), nil, 1e9
		for _, part in ipairs(tagged("LostPresents", "DROP", "drops")) do
			local at, fly, till = attr(part, "At"), attr(part, "Fly"), attr(part, "Till")
			if part.Parent and not skipped(part) and (not at or not fly or time_ >= at + fly)
				and (not till or till - time_ > 0.5) then
				local d = (part.Position - r.Position).Magnitude
				if d < bestDist then best, bestDist = part, d end
			end
		end
		return best, bestDist
	end
	local function takeDrop(part)
		res.present = "collecting a present"
		place(part.Position + Vector3.new(0, 2.5, 0))
		local limit = now() + 1.2
		while now() < limit and part.Parent do task.wait(0.1) end
		if part.Parent then
			skip[part] = now() + 10
		else
			count.drops = count.drops + 1
		end
	end
	local function iceData(part)
		local kinds = Game.Trees and Game.Trees.KINDS
		return kinds and kinds[attr(part, "Kind") or ""]
	end
	local function icePosition(part)
		local at = attr(part, "At")
		local ok, position = pcall(function() return at.Position end)
		if ok and position then return position end
		return part.Position
	end
	local function nextIce()
		local r = root()
		if not r then return nil end
		local best, bestDist = nil, 1e9
		for _, part in ipairs(tagged("Trees", "TAG", "ice")) do
			local data = iceData(part)
			if part.Parent and not skipped(part) and attr(part, "Id") and (attr(part, "Hp") or 0) > 0
				and not (data and data.wall) then
				local d = (icePosition(part) - r.Position).Magnitude
				if d < bestDist then best, bestDist = part, d end
			end
		end
		return best, bestDist
	end
	local Ice = { part = nil, hp = nil, tries = 0 }
	local function hitIce(part)
		local r = root()
		if not r then return end
		local at = icePosition(part)
		local radius = 3
		pcall(function()
			local data = iceData(part)
			if data and data.solid then
				radius = math.max(data.solid.X, data.solid.Z) / 2
			else
				radius = math.max(part.Size.X, part.Size.Z) / 2
			end
		end)
		radius = math.min(radius, 10)
		local side = unit(flat(r.Position - at), Vector3.new(0, 0, 1))
		local spot = at + side * (radius + 1.8)
		if flat(r.Position - spot).Magnitude > 3 or math.abs(r.Position.Y - at.Y) > 9 then
			local y = groundAt(spot.X, spot.Z, at.Y + 14)
			place(Vector3.new(spot.X, (y or at.Y) + 3.2, spot.Z), at)
			task.wait(0.25)
		end
		local hp = attr(part, "Hp")
		if Ice.part ~= part then
			Ice.part, Ice.hp, Ice.tries = part, hp, 0
		elseif hp ~= Ice.hp then
			Ice.hp, Ice.tries = hp, 0
		end
		Ice.tries = Ice.tries + 1
		if Ice.tries > 14 then
			skip[part] = now() + 25
			addLog("ice did not lose hp, trying another block")
			return
		end
		res.present = "hitting ice  hp " .. tostring(hp)
		equip()
		swing({})
		fire("Presents", "hit", { attr(part, "Id") })
		task.wait(0.6)
		if not part.Parent or (attr(part, "Hp") or 0) <= 0 then
			count.ice = count.ice + 1
			skip[part] = now() + 30
		end
	end

	local claimAt = {}
	local function claimStep()
		if not State.Pass then return end
		local pass = Game.Pass
		local claims = {}
		if pass and pass.read and pass.ready then
			local ok = pcall(function()
				local mine = pass.read(LP)
				for i = 1, pass.STEPS do
					for _, tier in ipairs({ "free", "paid" }) do
						if pass.ready(mine, i, tier) then claims[#claims + 1] = { i, tier } end
					end
				end
			end)
			if not ok then Game.Pass = nil end
		else
			local bits = tonumber(attr(LP, "PassFree")) or 0
			for i = 1, 15 do
				local taken = math.floor(bits / 2 ^ (i - 1)) % 2 == 1
				if not taken and now() >= (claimAt[i] or 0) then
					claimAt[i] = now() + 40
					claims[#claims + 1] = { i, "free" }
				end
			end
		end
		for _, claim in ipairs(claims) do
			if not (State.Pass and alive()) then return end
			fire("Pass", "claim", claim[1], claim[2])
			res.pass = "claimed step " .. claim[1] .. " " .. claim[2]
			task.wait(0.6)
		end
	end

	local function buyStep()
		if not State.Buy then return end
		local pick = BUYS[State.BuyFor]
		local list = {}
		if pick == "All Weapons" then
			list = { "knuckles", "dagger", "greatsword", "katana", "axe" }
		elseif pick == "Equipped Weapon" then
			list = { weaponId() or "knuckles" }
		else
			list = { string.lower(pick) }
		end
		for _, weapon in ipairs(list) do
			local shop = remote("Shop")
			if not (shop and State.Buy and alive()) then return end
			task.spawn(function()
				local ok, a, b = pcall(shop.InvokeServer, shop, "skill", weapon)
				res.buy = weapon .. ": " .. (ok and (tostring(a) .. (b and (" " .. tostring(b)) or "")) or "error")
			end)
			task.wait(0.8)
		end
	end

	local ZONE_Z = { forest = { -580, 20 }, peaks = { -1295, -580 }, isles = { -2095, -1295 }, hills = { -2615, -2095 } }
	local function zoneRange(key)
		local config = Game.Config
		local zones = config and config.WORLD and config.WORLD.zones
		if zones then
			for _, zone in ipairs(zones) do
				if zone.key == key then return zone.zMin, zone.zMax, true end
			end
		end
		local range = ZONE_Z[key]
		if range then return range[1], range[2], false end
		return nil
	end
	local function goZone(key)
		local zMin, zMax, sure = zoneRange(key)
		if not zMin then return false end
		local first = Vector3.new(0, 30, zMax - 40)
		pcall(function() LP:RequestStreamAroundAsync(first) end)
		for _, back in ipairs({ 40, 90, 160 }) do
			for _, x in ipairs({ 0, -60, 60, -120, 120 }) do
				local y = groundAt(x, zMax - back, 400)
				if y and y > -40 then
					place(Vector3.new(x, y + 4, zMax - back))
					return true, sure
				end
			end
		end
		local r = root()
		if not r then return false end
		place(first)
		pcall(function() r.Anchored = true end)
		task.wait(1.2)
		local y = groundAt(0, zMax - 40, 400)
		if y then place(Vector3.new(0, y + 4, zMax - 40)) end
		pcall(function() r.Anchored = false end)
		return true, sure
	end
	local function goCamp()
		local y = groundAt(0, 70, 100)
		place(Vector3.new(0, (y or 0) + 4, 70))
	end

	Act.Travel = function(where)
		if where == "save" then
			local r = root()
			if r then
				Pen.saved, Pen.glideOnly = r.Position, false
				Pen.note = "saved by you"
				toast("Pen", "saved this spot")
			end
			return
		end
		if dragging() and where ~= "pen" then
			toast("Travel", "you are dragging a zombie")
			return
		end
		task.spawn(function()
			if where == "camp" then
				goCamp()
			elseif where == "pen" then
				local inside = penSpot()
				if inside then place(inside) else toast("Pen", "not found, use Save Pen Here") end
			elseif where == "boss" then
				local y = groundAt(-150, -135, 200)
				place(Vector3.new(-150, (y or 0) + 4, -135))
			else
				local ok, sure = goZone(where)
				if ok and not sure then toast("Travel", "zone position is a guess") end
				if not ok then toast("Travel", "zone not available") end
			end
		end)
	end

	local Brain = { why = "IDLE", retreat = false, seekAt = -100, bossAt = -100 }
	-- every frame while farming: hold the spot directly behind the zombie's current facing
	local TWEEN_SPEED = 80
	local Follow = { z = nil, dist = 5.5, untilAt = 0 }
	local function aimedAt(r, at)
		local way = flat(at - r.Position)
		if way.Magnitude < 0.2 then return true end
		return unit(way):Dot(unit(flat(r.CFrame.LookVector))) > 0.995
	end
	local function followStep(dt)
		local z = Follow.z
		if not z then return end
		if not (State.Farm or State.Boss) or now() > Follow.untilAt then
			Follow.z = nil
			return
		end
		local r, part = root(), z.root
		if not r or not part or not part.Parent then return end
		if isDown() or dragging() then return end
		if now() < Attack.guardUntil or now() - Attack.dashAt < 0.6 then return end
		local at = part.Position
		local ok, look = pcall(function() return flat(part.CFrame.LookVector) end)
		if not ok or look.Magnitude < 0.05 then return end
		local spot = Vector3.new(at.X, at.Y + 0.5, at.Z) - unit(look) * Follow.dist
		local gap = spot - r.Position
		local gapLength = gap.Magnitude
		if State.PenMode == 1 then
			if gapLength > 0.8 then
				place(spot, at)
			elseif not aimedAt(r, at) then
				face(at)
			end
		else
			noclip()
			local step_ = TWEEN_SPEED * math.min(dt or 0.016, 0.1)
			if gapLength <= step_ then
				if gapLength > 0.3 or not aimedAt(r, at) then place(spot, at) end
			else
				place(r.Position + gap.Unit * step_, at)
			end
		end
	end
	connect(RunService.Heartbeat, function(dt)
		local ok, message = pcall(followStep, dt)
		if not ok then addLog("follow: " .. tostring(message)) end
	end)
	local function approach(z)
		Attack.target = z.model
		local dist = isBoss(z) and 9 or 5.5
		local ok, look = pcall(function() return flat(z.root.CFrame.LookVector) end)
		if ok and look.Magnitude > 0.05 then
			local wall = ray(z.pos, unit(look) * -(dist + 1))
			if wall then dist = math.max(2.5, (wall.Position - z.pos).Magnitude - 1.5) end
		end
		Follow.z, Follow.dist, Follow.untilAt = z, dist, now() + 0.5
	end
	local function working()
		return State.Farm or State.Grab or State.Boss or State.Drop or State.Ice or State.Smart
	end
	local function brainStep()
		Follow.z = nil
		if not working() then
			Brain.why = "IDLE"
			return
		end
		if not root() then return end
		if isDown() then
			Brain.why = "KNOCKED DOWN, waiting"
			return
		end
		if dragging() then
			if State.Grab then
				Brain.why = "BRINGING IT HOME"
				deliver()
				Brain.why = res.home or Brain.why
			else
				Brain.why = "DRAGGING (turn on Auto Grab to bring it home)"
			end
			return
		end
		if State.Smart and (State.Farm or State.Boss or State.Swing) then
			local hp = healthRatio()
			if hp < 0.3 then Brain.retreat = true end
			if Brain.retreat then
				if hp >= 0.85 then
					Brain.retreat = false
				else
					local r = root()
					if r.Position.Z < 20 then goCamp() end
					Brain.why = "LOW HP, healing at camp " .. math.floor(hp * 100) .. "%"
					return
				end
			end
		end
		local list = zombies()
		if State.Grab then
			local far = (State.Farm or State.Boss) and 120 or 30
			local down = nearest(list, function(z) return z.state == "ko" and not isBoss(z) and z.dist <= far end)
			if down then
				Brain.why = "GRABBING " .. down.kind
				grab(down)
				return
			end
		end
		if State.Drop then
			local part = nextDrop()
			if part then
				Brain.why = "COLLECTING PRESENT"
				takeDrop(part)
				return
			end
		end
		if State.Boss then
			local boss = nearest(list, function(z) return isBoss(z) and standing(z) end)
			if boss then
				Brain.why = "FIGHTING ZOMBIE KING"
				approach(boss)
				return
			end
			if not (State.Farm or State.Ice) and now() - Brain.bossAt > 25 then
				Brain.bossAt = now()
				local y = groundAt(-150, -135, 200)
				place(Vector3.new(-150, (y or 0) + 4, -135))
			end
			Brain.why = "BOSS IS NOT UP YET"
		end
		if State.Ice then
			local part, dist = nextIce()
			if part and (not State.Farm or dist < 70) then
				Brain.why = "BREAKING ICE"
				hitIce(part)
				return
			end
			if not part and not State.Farm then Brain.why = "NO ICE BLOCK NEARBY" end
		end
		if State.Farm then
			local key_ = ZONE_PICKS[State.Zone][2]
			local function wanted(z)
				if not standing(z) or isBoss(z) then return false end
				if State.Heavy and (z.kind == "Tank" or z.kind == "Bruiser" or attr(z.model, "Heavy")) then return false end
				return inZone(z.pos, key_)
			end
			local current = nil
			for _, z in ipairs(list) do
				if z.model == Attack.target and wanted(z) and not skipped(z.model) then current = z end
			end
			local target = current or nearest(list, wanted)
			if target then
				if target.model ~= Attack.target then Brain.since = now() end
				if now() - (Brain.since or now()) > 45 then
					skip[target.model] = now() + 30
					Brain.since = now()
					addLog("target took too long, switching")
					return
				end
				Brain.why = "FARMING " .. target.kind
				approach(target)
			else
				Brain.why = "NO ZOMBIE HERE, looking"
				if now() - Brain.seekAt > 6 then
					Brain.seekAt = now()
					goZone(key_ or "forest")
				end
			end
		end
	end

	local function show(value, depth)
		local kind = typeof(value)
		if kind == "string" then return '"' .. value:sub(1, 30) .. '"' end
		if kind == "Instance" then return "<" .. value.Name .. ">" end
		if kind ~= "table" then return tostring(value):sub(1, 40) end
		if (depth or 0) >= 2 then return "{..}" end
		local parts = {}
		for key_, item in pairs(value) do
			parts[#parts + 1] = tostring(key_) .. "=" .. show(item, (depth or 0) + 1)
			if #parts >= 6 then break end
		end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	local hooked, hookTried, recording = false, false, false
	local queue = {}
	local function ensureHook()
		if hookTried then return hooked end
		hookTried = true
		if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return false end
		local folder = remoteFolder()
		local old = nil
		local function handler(self, ...)
			if running and recording then
				local method = getnamecallmethod()
				if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance"
					and self.Parent == folder then
					local mine = type(checkcaller) == "function" and checkcaller()
					if not mine and #queue < 40 then queue[#queue + 1] = { self, ... } end
				end
			end
			return old(self, ...)
		end
		local ok = pcall(function()
			local wrapped = type(newcclosure) == "function" and newcclosure(handler) or handler
			old = hookmetamethod(game, "__namecall", wrapped)
		end)
		hooked = ok and old ~= nil
		return hooked
	end
	local function drainRecords()
		while #queue > 0 do
			local args = table.remove(queue, 1)
			local parts = {}
			for i = 2, math.min(#args, 7) do parts[#parts + 1] = show(args[i]) end
			local line = args[1].Name .. "(" .. table.concat(parts, ",") .. ")"
			if args[1].Name == "Dash" then line = "Dash(time)" end
			if recorded[#recorded] ~= line then
				recorded[#recorded + 1] = line
				if #recorded > 30 then table.remove(recorded, 1) end
				toast("Recorded", args[1].Name, true)
			end
		end
	end
	Act.Record = function()
		if not ensureHook() then
			toast("Record", "this executor cannot hook")
			return false
		end
		recording = not recording
		if recording then toast("Record", "now swing and use a skill by hand") end
		return recording
	end

	local executor = "Unknown"
	pcall(function() executor = tostring((identifyexecutor or getexecutorname)()) end)
	local function attributesOf(o)
		local parts = {}
		local ok, all = pcall(function() return o:GetAttributes() end)
		if ok then
			for name, value in pairs(all) do parts[#parts + 1] = tostring(name) .. "=" .. tostring(value):sub(1, 20) end
		end
		table.sort(parts)
		return table.concat(parts, ", ")
	end
	Act.Report = function()
		local lines = { "[128B!t DRAG ZOMBIE] executor " .. executor .. " | place " .. tostring(game.PlaceId),
			"tools: keys=" .. tostring(vimOk) .. " hook=" .. tostring(type(hookmetamethod) == "function")
				.. " remotes=" .. tostring(remoteFolder() ~= nil) }
		local function add(line) lines[#lines + 1] = line end
		local loadedModules = {}
		for name in pairs(Game) do loadedModules[#loadedModules + 1] = name end
		table.sort(loadedModules)
		add("MODULES: " .. table.concat(loadedModules, " "))
		add("weapon " .. tostring(weaponId()) .. " | attack " .. wayNow() .. (Attack.proven and " (hits seen)" or " (no hit seen)")
			.. " | " .. Brain.why)
		penSpot()
		add("pen: " .. Pen.note .. (Pen.glideOnly and " | tween only" or "") .. " | home " .. count.home
			.. " drops " .. count.drops .. " ice " .. count.ice)
		add("PLAYER: " .. attributesOf(LP))
		local list = zombies()
		table.sort(list, function(a, b) return a.dist < b.dist end)
		add("ZOMBIES: " .. #list)
		for i = 1, math.min(3, #list) do
			local z = list[i]
			add(" " .. z.model.Name .. " d=" .. math.floor(z.dist) .. " | " .. attributesOf(z.model))
		end
		for name, value in pairs(res) do add(" " .. name .. " = " .. tostring(value)) end
		add("RECORDED: " .. table.concat(recorded, "; "))
		for _, line in ipairs(logs) do add("log " .. line) end
		return table.concat(lines, "\n")
	end

	local function loop(interval, fn)
		task.spawn(function()
			while alive() do
				local ok, message = pcall(fn)
				if not ok then
					addLog(tostring(message))
					warn("[iWiseeHUB] " .. tostring(message))
					task.wait(2)
				end
				task.wait(interval)
			end
		end)
	end

	local ready = false
	local function start()
		if ready or not alive() then return end
		ready = true
		loop(0.12, brainStep)
		loop(0.08, attackStep)
		loop(0.05, smartStep)
		loop(2, claimStep)
		loop(5, buyStep)
	end

	loop(0.3, function()
		drainRecords()
		local line = "Ready. Pick what to automate."
		if not ready then
			line = "Connecting to the game..."
		elseif not remoteFolder() then
			line = "This is not Drag Zombie Home"
		elseif working() then
			line = Brain.why
		elseif State.Swing or State.Skill then
			line = "Waiting for a zombie in reach"
		end
		put("status", fit((now() - noticeAt < 4) and notice or line, 40))
		put("home", "Home: " .. count.home)
		put("attack", fit("Attack: " .. wayNow() .. (Attack.proven and " (working)" or ""), 40))
		put("skill", fit("Skill: " .. tostring(res.skill or "-"), 40))
		put("dodge", fit(tostring(res.dodge or "Anti AFK is always on."), 40))
		put("drops", "Drops: " .. count.drops .. "  Ice: " .. count.ice)
		put("presents", "Presents found: " .. tostring(attr(LP, "Presents") or "-"))
		put("presentLast", fit(tostring(res.present or "-"), 40))
		put("passLast", fit(tostring(res.pass or "-"), 40))
		put("weapon", "Weapon: " .. tostring(weaponId() or "-"))
		put("buyLast", fit(tostring(res.buy or "-"), 40))
		put("pen", fit("Pen: " .. Pen.note, 40))
		put("player", fit(LP.Name .. " | " .. executor, 40))
		put("keys", "Keys: " .. (vimOk and "yes" or "no"))
		put("note", fit("Note: " .. tostring(logs[#logs] or "-"), 40))
	end)

	local function nudge()
		pcall(function()
			local user = game:GetService("VirtualUser")
			user:CaptureController()
			user:ClickButton2(Vector2.new(0, 0))
		end)
	end
	connect(LP.Idled, nudge)
	loop(240, nudge)

	local cleanup = env.IWISEE_UNLOAD
	env.IWISEE_UNLOAD = function()
		for key_, value in pairs(State) do
			if value == true then State[key_] = false end
		end
		fire("Axe", "guard", false)
		local r = root()
		if r then pcall(function() r.Anchored = false end) end
		cleanup()
	end

	task.spawn(function()
		local ok, message = pcall(loadModules)
		if not ok then addLog("modules: " .. tostring(message)) end
		start()
	end)
	task.delay(20, start)
end

local ok, message = xpcall(features, function(err)
	local trace = ""
	pcall(function() trace = debug.traceback() end)
	return tostring(err) .. "\n" .. trace
end)
if not ok then
	problem = "[iWiseeHUB] features failed\n" .. tostring(message)
	warn(problem)
	put("status", "ERROR: open Info, tap Copy Report")
	put("note", fit(tostring(message):match("^[^\n]*") or "error", 40))
	notify("Error", "features failed, open Info and copy the report", "Error")
end
-- END iWiseeHUB
