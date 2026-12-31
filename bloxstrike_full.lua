-- YS HUB - BLOXSTRIKE UNIFIED MENU (SAFE METHOD)
-- Based on YS HUB by Yamis_Scripts (rscripts.net)
-- Combined with interactive GUI; no __namecall/getgc/identity hooks.

local BLOXSTRIKE_PLACES = {
	[114234929420007] = true,
	[75364289796924] = true,
	[86299871106535] = true,
	[108194354348181] = true,
	[128037611684480] = true,
	[132331296438894] = true,
	[135434213652028] = true,
	[103953226898816] = true,
	[122102693569834] = true,
	[84731941097645] = true,
	[76687220566327] = true,
	[117218892712785] = true,
	[70595076397764] = true,
	[101836176558619] = true,
}

local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local localPlayer = Players.LocalPlayer

local function notify(title, text)
	local deadline = os.clock() + 5
	repeat
		local shown = pcall(function()
			StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 6 })
		end)
		if shown then return end
		task.wait(0.25)
	until os.clock() >= deadline
end

if not BLOXSTRIKE_PLACES[game.PlaceId] then
	notify("YS HUB - BLOXSTRIKE", "This script only works in BloxStrike.")
	return
end

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local function executorName()
	if type(identifyexecutor) == "function" then
		local ok, name = pcall(identifyexecutor)
		if ok and type(name) == "string" and name ~= "" then return name end
	end
	return "Unknown"
end

if type(getgenv) ~= "function" or type(require) ~= "function" then
	notify("[" .. executorName() .. "] is not supported.", "Missing required capabilities.")
	return
end

if not localPlayer:WaitForChild("PlayerGui"):WaitForChild("MainGui", 60) then
	notify("YS HUB - BLOXSTRIKE", "BloxStrike has not finished loading. Rejoin and run again.")
	return
end

local STATE = {
	silentEnabled = true,
	espEnabled = true,
	bhopEnabled = true,
	aimPart = "Head",
	maxAngle = 90,
	visibleOnly = true,
}

-- =========================================================================
-- 1. LOAD GAME MODULES
-- =========================================================================
local loaded, game_ = pcall(function()
	local components = ReplicatedStorage.Components
	return {
		bullet = require(components.Weapon.Classes.Bullet),
		remotes = require(ReplicatedStorage.Database.Security.Remotes),
		rayIgnore = require(components.Common.GetRayIgnore),
		horde = require(ReplicatedStorage.Controllers.HordeController),
		character = require(ReplicatedStorage.Controllers.CharacterController),
	}
end)

local shootPacket = loaded and game_.remotes.Inventory and game_.remotes.Inventory.ShootWeapon
if not (loaded and type(game_.bullet.create) == "function" and shootPacket and type(shootPacket.Send) == "function") then
	notify("YS HUB", "Failed to load game modules. Rejoin and try again.")
	return
end

-- =========================================================================
-- 2. SILENT AIM CORE (toggleable, no identity/namecall hooks)
-- =========================================================================
local PLAYING_TEAMS = { ["Terrorists"] = true, ["Counter-Terrorists"] = true }

local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude
sightParams.CollisionGroup = "Bullet"

local function isEnemyTeam(team)
	local myTeam = localPlayer:GetAttribute("Team")
	if not PLAYING_TEAMS[myTeam] or not PLAYING_TEAMS[team] then return false end
	return workspace:GetAttribute("Gamemode") == "Deathmatch" or team ~= myTeam
end

local function isAlive(character)
	return character:IsDescendantOf(workspace)
		and character:GetAttribute("Dead") ~= true
		and character:GetAttribute("ClientCharacterPresentationVisible") ~= false
		and (tonumber(character:GetAttribute("Health")) or 1) > 0
end

local function listEnemies()
	local enemies = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if player ~= localPlayer and character and player:GetAttribute("Dead") ~= true then
			if isEnemyTeam(player:GetAttribute("Team")) and isAlive(character) then
				table.insert(enemies, character)
			end
		end
	end
	local characters = workspace:FindFirstChild("Characters")
	if characters then
		for _, bot in characters:GetChildren() do
			if bot:IsA("Model") and bot:GetAttribute("Bot") == true then
				if isEnemyTeam(bot:GetAttribute("Team")) and isAlive(bot) then
					table.insert(enemies, bot)
				end
			end
		end
	end
	if game_.horde and type(game_.horde.GetLiveShells) == "function" then
		local ok, shells = pcall(game_.horde.GetLiveShells)
		if ok and type(shells) == "table" then
			for _, zombie in ipairs(shells) do
				table.insert(enemies, zombie)
			end
		end
	end
	return enemies
end

local function directionToEnemy(origin, look, range)
	local okIgnore, ignore = pcall(game_.rayIgnore)
	sightParams.FilterDescendantsInstances = okIgnore and ignore or {}
	local bestDirection = nil
	local bestAngle = math.rad(STATE.maxAngle)
	local partName = STATE.aimPart
	for _, enemy in listEnemies() do
		local part = enemy:FindFirstChild(partName) or enemy:FindFirstChild("Head") or enemy.PrimaryPart
		if part and part:IsA("BasePart") then
			local offset = part.Position - origin
			local dist = offset.Magnitude
			if dist > 0.1 and dist <= range then
				local angle = look:Angle(offset)
				if angle < bestAngle then
					local hit = if STATE.visibleOnly then workspace:Raycast(origin, offset, sightParams) else nil
					if not hit or hit.Instance:IsDescendantOf(enemy) then
						bestDirection, bestAngle = offset.Unit, angle
					end
				end
			end
		end
	end
	return bestDirection
end

local function lookFrame(direction)
	local up = if math.abs(direction.Y) > 0.9999 then Vector3.xAxis else Vector3.yAxis
	return CFrame.lookAlong(Vector3.zero, direction, up)
end

local function aimThroughSpread(spread, wanted)
	local aim = wanted
	for _ = 1, 16 do
		local bulletDirection = lookFrame(aim):VectorToWorldSpace(spread)
		local axis = bulletDirection:Cross(wanted)
		if axis.Magnitude < 1e-6 then break end
		local correction = CFrame.fromAxisAngle(axis.Unit, bulletDirection:Angle(wanted))
		aim = correction:VectorToWorldSpace(aim).Unit
	end
	return aim
end

local originalCreate = game_.bullet.create
local originalSend = shootPacket.Send
local shot = { weapon = nil, sequence = nil, aim = nil }

local function redirectBullet(bullet, predicted)
	if not STATE.silentEnabled then return predicted end
	local camera = workspace.CurrentCamera
	if not camera then return predicted end
	local weapon = bullet.Weapon
	local look = camera.CFrame.LookVector
	local origin = if predicted then predicted.Origin else camera.CFrame.Position
	local spread = if predicted then lookFrame(look):VectorToObjectSpace(predicted.Direction) else nil

	if shot.weapon ~= weapon or shot.sequence ~= weapon.ShotSeq then
		shot.weapon, shot.sequence = weapon, weapon.ShotSeq
		local wanted = directionToEnemy(origin, look, bullet.Properties.Range or 500)
		if wanted and spread and bullet.Properties.BulletsPerShot == 1 then
			wanted = aimThroughSpread(spread, wanted)
		end
		shot.aim = wanted
	end
	if not shot.aim then return predicted end
	local direction = if spread then lookFrame(shot.aim):VectorToWorldSpace(spread) else shot.aim
	return { Origin = origin, Direction = direction }
end

local function createBullet(bullet, aimingOptions, isAiming, predicted)
	if not STATE.silentEnabled then
		return originalCreate(bullet, aimingOptions, isAiming, predicted)
	end
	local ok, redirected = pcall(redirectBullet, bullet, predicted)
	return originalCreate(bullet, aimingOptions, isAiming, if ok then redirected else predicted)
end

local function sendShot(message)
	local weapon = shot.weapon
	if STATE.silentEnabled and shot.aim and weapon and message.AimDirection and message.Identifier == weapon.Identifier then
		if message.Seq == shot.sequence then
			message.AimDirection = shot.aim
		end
	end
	return originalSend(message)
end

game_.bullet.create = createBullet
shootPacket.Send = sendShot

-- =========================================================================
-- 3. ESP CORE (toggleable GUI in gethui)
-- =========================================================================
local ESP = { cache = {}, connection = nil, gui = nil }
local CONFIG_ESP = {
	maxDistance = 1500,
	dangerDistance = 60,
	scanInterval = 0.2,
	defaultMaxHealth = 100,
}

local TEAMS = { ["Terrorists"] = true, ["Counter-Terrorists"] = true }
local CALM = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 120, 120)),
	ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
})
local DANGER = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 0, 0)),
	ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
})

local function espParent()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	return CoreGui
end

local espGui = Instance.new("ScreenGui")
espGui.Name = "NoirESP"
espGui.IgnoreGuiInset = true
espGui.ResetOnSpawn = false
espGui.DisplayOrder = 999
espGui.Parent = espParent()
ESP.gui = espGui

local function make(class, parent, props)
	local obj = Instance.new(class)
	for k, v in props do obj[k] = v end
	obj.Parent = parent
	return obj
end

local function textLabel(parent, props)
	local t = make("TextLabel", parent, {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.3,
	})
	for k, v in props do t[k] = v end
	return t
end

local function newEntry(title)
	local e = { title = title, ghost = 1, meters = -1, hpShown = -1 }
	e.box = make("Frame", espGui, { BackgroundTransparency = 1, Visible = false })
	local stroke = make("UIStroke", e.box, { Thickness = 2, Color = Color3.new(1, 1, 1) })
	e.gradient = make("UIGradient", stroke, { Color = CALM })
	local back = make("Frame", e.box, {
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(15, 15, 20),
		Position = UDim2.new(0, -8, 0, 0),
		Size = UDim2.new(0, 4, 1, 0),
	})
	local function fill(color)
		return make("Frame", back, {
			BorderSizePixel = 0,
			BackgroundColor3 = color,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 1),
		})
	end
	e.trail = fill(Color3.fromRGB(110, 110, 110))
	e.bar = fill(Color3.new(1, 1, 1))
	e.name = textLabel(e.box, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -3),
		Size = UDim2.fromOffset(200, 13),
	})
	e.hp = textLabel(e.box, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 3),
		Size = UDim2.fromOffset(120, 13),
	})
	e.arrow = textLabel(espGui, {
		Text = "▲",
		TextSize = 20,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(24, 24),
		Visible = false,
	})
	return e
end

local function espIsEnemy(team)
	local mine = localPlayer:GetAttribute("Team")
	if not TEAMS[mine] or not TEAMS[team] then return false end
	return workspace:GetAttribute("Gamemode") == "Deathmatch" or team ~= mine
end

local function espScan()
	local list = {}
	for _, player in Players:GetPlayers() do
		local char = player.Character
		if player ~= localPlayer and char and player:GetAttribute("Dead") ~= true
			and espIsEnemy(player:GetAttribute("Team")) and isAlive(char) then
			list[char] = player.DisplayName
		end
	end
	local chars = workspace:FindFirstChild("Characters")
	if chars then
		for _, bot in chars:GetChildren() do
			if bot:IsA("Model") and bot:GetAttribute("Bot") == true
				and espIsEnemy(bot:GetAttribute("Team")) and isAlive(bot) then
				list[bot] = bot.Name
			end
		end
	end
	for model, e in ESP.cache do
		if not list[model] then
			e.box:Destroy()
			e.arrow:Destroy()
			ESP.cache[model] = nil
		end
	end
	for model, title in list do
		ESP.cache[model] = ESP.cache[model] or newEntry(title)
	end
end

local function espDraw(e, model, camera, dt, now)
	local part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if not part or not model:IsDescendantOf(workspace) then
		e.box.Visible, e.arrow.Visible = false, false
		return
	end
	local pos = part.Position
	local distance = (camera.CFrame.Position - pos).Magnitude
	if distance > CONFIG_ESP.maxDistance then
		e.box.Visible, e.arrow.Visible = false, false
		return
	end
	local danger = distance < CONFIG_ESP.dangerDistance
	local view = camera.ViewportSize
	local center = camera:WorldToViewportPoint(pos)

	if center.Z <= 0 or center.X < 0 or center.X > view.X or center.Y < 0 or center.Y > view.Y then
		local rel = camera.CFrame:PointToObjectSpace(pos)
		local dir = Vector2.new(rel.X, -rel.Y)
		dir = dir.Magnitude > 0.001 and dir.Unit or Vector2.new(0, 1)
		local point = view / 2 + dir * (math.min(view.X, view.Y) * 0.36)
		e.arrow.Position = UDim2.fromOffset(point.X, point.Y)
		e.arrow.Rotation = math.deg(math.atan2(dir.Y, dir.X)) + 90
		e.arrow.TextColor3 = Color3.new(1, 1, 1)
		e.box.Visible, e.arrow.Visible = false, true
		return
	end

	local top = camera:WorldToViewportPoint(pos + Vector3.new(0, 2.8, 0))
	local bottom = camera:WorldToViewportPoint(pos - Vector3.new(0, 3, 0))
	local h = math.max(math.abs(bottom.Y - top.Y), 8)
	local w = h * 0.55
	e.box.Position = UDim2.fromOffset(center.X - w / 2, top.Y)
	e.box.Size = UDim2.fromOffset(w, h)
	e.box.Visible, e.arrow.Visible = true, false

	e.gradient.Color = danger and DANGER or CALM
	e.gradient.Rotation = (now * 140) % 360

	local health = tonumber(model:GetAttribute("Health")) or 0
	local maxHealth = tonumber(model:GetAttribute("MaxHealth")) or CONFIG_ESP.defaultMaxHealth
	local ratio = math.clamp(health / math.max(maxHealth, 1), 0, 1)

	e.ghost = ratio > e.ghost and ratio or e.ghost + (ratio - e.ghost) * math.min(dt * 3, 1)
	e.trail.Size = UDim2.fromScale(1, e.ghost)
	e.bar.Size = UDim2.fromScale(1, ratio)

	local meters = math.floor(distance * 0.28)
	if meters ~= e.meters then
		e.meters = meters
		e.name.Text = e.title .. " · " .. meters .. "m"
	end
	local hp = math.floor(health + 0.5)
	if hp ~= e.hpShown then
		e.hpShown = hp
		e.hp.Text = "♥ " .. hp
	end
end

local nextScan = 0
ESP.connection = RunService.RenderStepped:Connect(function(dt)
	if not STATE.espEnabled then return end
	local camera = workspace.CurrentCamera
	if not camera then return end
	local now = os.clock()
	if now >= nextScan then
		nextScan = now + CONFIG_ESP.scanInterval
		pcall(espScan)
	end
	for model, e in ESP.cache do
		pcall(espDraw, e, model, camera, dt, now)
	end
end)

-- =========================================================================
-- 4. BHOP CORE (toggleable)
-- =========================================================================
local BHOP = { alive = true, holding = false, seen = false, controller = nil, original = nil }
do
	local ok, controller = pcall(function() return game_.character end)
	if ok and type(controller) == "table" and type(controller.jump) == "function" then
		BHOP.controller = controller
		BHOP.original = controller.jump

		local function hooked(forward, state, ...)
			if not BHOP.alive then return forward(state, ...) end
			if not STATE.bhopEnabled then
				if state == true then BHOP.holding = false end
				return forward(state, ...)
			end
			if not BHOP.seen then BHOP.seen = true end
			if state == true then
				BHOP.holding = true
				return forward()
			end
			if state == false then BHOP.holding = false end
			return forward(state, ...)
		end

		if not table.isfrozen(controller) then
			controller.jump = function(state, ...)
				return hooked(BHOP.original, state, ...)
			end
		elseif type(hookfunction) == "function" then
			local old
			old = hookfunction(controller.jump, function(state, ...)
				return hooked(old, state, ...)
			end)
			BHOP.original = old
		end

		RunService.Heartbeat:Connect(function()
			if STATE.bhopEnabled and BHOP.holding and BHOP.original then
				pcall(BHOP.original)
			end
		end)
	end
end

-- =========================================================================
-- 5. INTERACTIVE MENU IN GETHUI
-- =========================================================================
local menuGui = Instance.new("ScreenGui")
menuGui.Name = "YS_Control"
menuGui.ResetOnSpawn = false
menuGui.IgnoreGuiInset = true
menuGui.DisplayOrder = 1000
menuGui.Parent = espParent()

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(250, 280)
panel.Position = UDim2.fromOffset(18, 95)
panel.BackgroundColor3 = Color3.fromRGB(13, 18, 15)
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = menuGui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
local pStroke = Instance.new("UIStroke", panel)
pStroke.Color = Color3.fromRGB(100, 220, 135)
pStroke.Thickness = 1.5

local header = Instance.new("TextLabel", panel)
header.Size = UDim2.new(1, -16, 0, 28)
header.Position = UDim2.fromOffset(10, 4)
header.BackgroundTransparency = 1
header.Text = "YS HUB / BLOXSTRIKE"
header.TextColor3 = Color3.fromRGB(215, 245, 225)
header.Font = Enum.Font.GothamBold
header.TextSize = 13
header.TextXAlignment = Enum.TextXAlignment.Left
header.Active = true
header.Parent = panel

local uiButtons = {}
local function addButton(key, y, text, onClick)
	local btn = Instance.new("TextButton", panel)
	btn.Size = UDim2.new(1, -16, 0, 32)
	btn.Position = UDim2.fromOffset(8, y)
	btn.BackgroundColor3 = Color3.fromRGB(25, 42, 30)
	btn.BorderSizePixel = 0
	btn.TextColor3 = Color3.fromRGB(228, 248, 232)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Text = text
	btn.AutoButtonColor = false
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	btn.MouseButton1Click:Connect(onClick)
	uiButtons[key] = btn
	return btn
end

local function setButtonColor(btn, active)
	btn.BackgroundColor3 = active and Color3.fromRGB(34, 108, 57) or Color3.fromRGB(25, 42, 30)
	btn.TextColor3 = active and Color3.fromRGB(240, 255, 244) or Color3.fromRGB(155, 180, 162)
end

local function refreshUI()
	setButtonColor(uiButtons.silent, STATE.silentEnabled)
	uiButtons.silent.Text = "Silent Aim: " .. (STATE.silentEnabled and "ON" or "OFF")

	uiButtons.part.Text = "Aim Part: " .. STATE.aimPart
	setButtonColor(uiButtons.part, true)

	uiButtons.angle.Text = "Max Angle: " .. tostring(STATE.maxAngle) .. "°"
	setButtonColor(uiButtons.angle, true)

	setButtonColor(uiButtons.visible, STATE.visibleOnly)
	uiButtons.visible.Text = "Visible Only: " .. (STATE.visibleOnly and "ON" or "OFF")

	setButtonColor(uiButtons.esp, STATE.espEnabled)
	uiButtons.esp.Text = "ESP: " .. (STATE.espEnabled and "ON" or "OFF")

	setButtonColor(uiButtons.bhop, STATE.bhopEnabled)
	uiButtons.bhop.Text = "Bhop: " .. (STATE.bhopEnabled and "ON" or "OFF")
end

addButton("silent", 34, "", function()
	STATE.silentEnabled = not STATE.silentEnabled
	refreshUI()
end)

addButton("part", 70, "", function()
	STATE.aimPart = STATE.aimPart == "Head" and "UpperTorso" or "Head"
	refreshUI()
end)

addButton("angle", 106, "", function()
	local angles = { 30, 60, 90, 180 }
	local idx = 1
	for i, v in ipairs(angles) do
		if v == STATE.maxAngle then idx = i break end
	end
	STATE.maxAngle = angles[(idx % #angles) + 1]
	refreshUI()
end)

addButton("visible", 142, "", function()
	STATE.visibleOnly = not STATE.visibleOnly
	refreshUI()
end)

addButton("esp", 178, "", function()
	STATE.espEnabled = not STATE.espEnabled
	if not STATE.espEnabled then
		for _, e in ESP.cache do
			e.box.Visible = false
			e.arrow.Visible = false
		end
	end
	refreshUI()
end)

addButton("bhop", 214, "", function()
	STATE.bhopEnabled = not STATE.bhopEnabled
	if not STATE.bhopEnabled then BHOP.holding = false end
	refreshUI()
end)

local footer = Instance.new("TextLabel", panel)
footer.Size = UDim2.new(1, -16, 0, 18)
footer.Position = UDim2.fromOffset(8, 252)
footer.BackgroundTransparency = 1
footer.Text = "Drag header · Safe method"
footer.TextColor3 = Color3.fromRGB(130, 155, 138)
footer.Font = Enum.Font.Gotham
footer.TextSize = 10
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.Parent = panel

-- Drag logic (mouse + touch)
local dragging, dragInput, dragStart, startPos
header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = panel.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)
header.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		panel.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

refreshUI()
notify("YS HUB - BLOXSTRIKE", "Loaded. Menu is on the left.")