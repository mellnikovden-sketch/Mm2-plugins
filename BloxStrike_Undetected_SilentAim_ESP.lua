local SETTINGS = {
	silentAim = true,
	aimPart = "Head",
	maxAngle = 35,
	visibleOnly = true,

	autoShoot = true,
	autoShootDelay = 0.15,
	sniperScopeOnly = true,
	antiFlashCheck = true,

	esp = true,
	boxes = true,
	names = true,
	health = true,
	distance = true,
	tracers = false,
	teamCheck = true,
	chams = false,

	enemyColor = Color3.fromRGB(255, 60, 60),
	visibleColor = Color3.fromRGB(60, 255, 120),
	ctColor = Color3.fromRGB(60, 160, 255),
	textColor = Color3.fromRGB(255, 255, 255),
}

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
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

local localPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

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
	notify("BLOXSTRIKE", "This script only works in BloxStrike.")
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
	notify("BLOXSTRIKE", "Your executor is missing required capabilities.")
	return
end

if not localPlayer:WaitForChild("PlayerGui"):WaitForChild("MainGui", 60) then
	notify("BLOXSTRIKE", "BloxStrike has not finished loading. Rejoin and execute again.")
	return
end

local loaded, game_ = pcall(function()
	local components = ReplicatedStorage.Components
	local controllers = ReplicatedStorage:FindFirstChild("Controllers")
	return {
		bullet = require(components.Weapon.Classes.Bullet),
		remotes = require(ReplicatedStorage.Database.Security.Remotes),
		rayIgnore = require(components.Common.GetRayIgnore),
		horde = require(ReplicatedStorage.Controllers.HordeController),
		inventory = controllers and controllers:FindFirstChild("InventoryController") and require(controllers.InventoryController),
		mobileAuto = controllers and controllers:FindFirstChild("MobileAutoShootController") and require(controllers.MobileAutoShootController),
	}
end)

local shootPacket = loaded and game_.remotes.Inventory and game_.remotes.Inventory.ShootWeapon
if not (loaded and type(game_.bullet.create) == "function" and shootPacket and type(shootPacket.Send) == "function") then
	notify("BLOXSTRIKE", "Game modules not accessible.")
	return
end

local globals = getgenv()
if globals.bloxStrikeSilentAim then
	globals.bloxStrikeSilentAim.stop()
end

local PLAYING_TEAMS = { ["Terrorists"] = true, ["Counter-Terrorists"] = true }

local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude
sightParams.CollisionGroup = "Bullet"

local function isEnemyTeam(team)
	local myTeam = localPlayer:GetAttribute("Team")
	if not PLAYING_TEAMS[myTeam] or not PLAYING_TEAMS[team] then
		return false
	end
	return Workspace:GetAttribute("Gamemode") == "Deathmatch" or team ~= myTeam
end

local function isAlive(character)
	return character:IsDescendantOf(Workspace)
		and character:GetAttribute("Dead") ~= true
		and character:GetAttribute("ClientCharacterPresentationVisible") ~= false
		and (tonumber(character:GetAttribute("Health")) or 1) > 0
end

local function isPlayerFlashed()
	if not SETTINGS.antiFlashCheck then return false end
	if localPlayer:GetAttribute("Flashed") == true or localPlayer:GetAttribute("IsFlashed") == true then
		return true
	end
	local alpha = tonumber(localPlayer:GetAttribute("FlashAlpha")) or tonumber(localPlayer:GetAttribute("FlashPower")) or 0
	if alpha > 0.45 then
		return true
	end
	local char = localPlayer.Character
	if char then
		if char:GetAttribute("Flashed") == true or (tonumber(char:GetAttribute("FlashAlpha")) or 0) > 0.45 then
			return true
		end
	end
	local pGui = localPlayer:FindFirstChild("PlayerGui")
	local mainGui = pGui and pGui:FindFirstChild("MainGui")
	if mainGui then
		for _, name in ipairs({"Flashbang", "Flash", "Blind", "FlashEffect"}) do
			local fGui = mainGui:FindFirstChild(name)
			if fGui then
				local frame = fGui:IsA("Frame") and fGui or fGui:FindFirstChildWhichIsA("Frame")
				if frame and frame.Visible and frame.BackgroundTransparency < 0.45 then
					return true
				end
			end
		end
	end
	return false
end

local function getEquippedWeapon()
	if game_.inventory and type(game_.inventory.peekCurrentEquippedForMovement) == "function" then
		local ok, w = pcall(game_.inventory.peekCurrentEquippedForMovement)
		if ok and type(w) == "table" and w.Player == localPlayer and not w.IsDestroyed and w.IsEquipped == true then
			return w
		end
	end
	return nil
end

local function isSniperWeapon(weapon)
	local props = weapon and weapon.Properties
	return type(props) == "table" and (props.HasScope == true or props.AimingOptions == "SniperScope")
end

local function canFireWeapon(weapon)
	if not weapon then return false end
	if weapon.IsDestroyed or weapon.IsEquipped == false or weapon.IsReloading == true then return false end

	local props = weapon.Properties
	if type(props) ~= "table" or props.Class ~= "Weapon" then return false end

	local rounds = tonumber(weapon.Rounds) or tonumber(weapon.Ammo) or 1
	if rounds <= 0 then return false end

	local char = localPlayer.Character
	if not char or char:GetAttribute("Dead") == true then return false end

	if isPlayerFlashed() then return false end

	return true
end

local function listEnemies()
	local enemies = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if player ~= localPlayer and character and player:GetAttribute("Dead") == false then
			if (not SETTINGS.teamCheck or isEnemyTeam(player:GetAttribute("Team"))) and isAlive(character) then
				table.insert(enemies, character)
			end
		end
	end
	local characters = Workspace:FindFirstChild("Characters")
	local bots = characters and characters:GetChildren() or {}
	for _, bot in ipairs(bots) do
		if bot:IsA("Model") and bot:GetAttribute("Bot") == true then
			if (not SETTINGS.teamCheck or isEnemyTeam(bot:GetAttribute("Team"))) and isAlive(bot) then
				table.insert(enemies, bot)
			end
		end
	end
	if game_.horde and game_.horde.GetLiveShells then
		pcall(function()
			for _, zombie in ipairs(game_.horde.GetLiveShells()) do
				table.insert(enemies, zombie)
			end
		end)
	end
	return enemies
end

local function directionToEnemy(origin, look, range)
	if isPlayerFlashed() then return nil, nil end

	if game_.rayIgnore then
		pcall(function()
			sightParams.FilterDescendantsInstances = game_.rayIgnore()
		end)
	end
	local bestDirection = nil
	local bestAngle = math.rad(SETTINGS.maxAngle)
	local bestTarget = nil

	for _, enemy in ipairs(listEnemies()) do
		local part = enemy:FindFirstChild(SETTINGS.aimPart) or enemy:FindFirstChild("Head") or enemy:FindFirstChild("UpperTorso") or enemy.PrimaryPart
		if part and part:IsA("BasePart") then
			local offset = part.Position - origin
			local angle = look:Angle(offset)
			if offset.Magnitude > 0.1 and offset.Magnitude <= range and angle < bestAngle then
				local hit = if SETTINGS.visibleOnly then Workspace:Raycast(origin, offset, sightParams) else nil
				if not hit or hit.Instance:IsDescendantOf(enemy) then
					bestDirection, bestAngle = offset.Unit, angle
					bestTarget = enemy
				end
			end
		end
	end
	return bestDirection, bestTarget
end

local function lookFrame(direction)
	local up = math.abs(direction.Y) > 0.9999 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)
	return CFrame.lookAlong(Vector3.new(0, 0, 0), direction, up)
end

local function aimThroughSpread(spread, wanted)
	local aim = wanted
	for _ = 1, 16 do
		local bulletDirection = lookFrame(aim):VectorToWorldSpace(spread)
		local axis = bulletDirection:Cross(wanted)
		if axis.Magnitude < 1e-6 then
			break
		end
		local correction = CFrame.fromAxisAngle(axis.Unit, bulletDirection:Angle(wanted))
		aim = correction:VectorToWorldSpace(aim).Unit
	end
	return aim
end

local originalCreate = game_.bullet.create
local originalSend = shootPacket.Send
local shot = { weapon = nil, sequence = nil, aim = nil }

local function redirectBullet(bullet, predicted)
	local camera = Workspace.CurrentCamera
	local weapon = bullet and bullet.Weapon
	if not (camera and weapon) or isPlayerFlashed() then return predicted end

	local look = camera.CFrame.LookVector
	local origin = if predicted then predicted.Origin else camera.CFrame.Position
	local spread = if predicted then lookFrame(look):VectorToObjectSpace(predicted.Direction) else nil

	if shot.weapon ~= weapon or shot.sequence ~= weapon.ShotSeq then
		shot.weapon, shot.sequence = weapon, weapon.ShotSeq
		local range = (bullet.Properties and tonumber(bullet.Properties.Range)) or 500
		local wanted = directionToEnemy(origin, look, range)

		if wanted and spread and bullet.Properties and bullet.Properties.BulletsPerShot == 1 then
			local isSniper = isSniperWeapon(weapon)
			local isScoped = weapon.IsAiming == true
			if not isSniper or isScoped then
				wanted = aimThroughSpread(spread, wanted)
			end
		end
		shot.aim = wanted
	end

	if not shot.aim then
		return predicted
	end

	local direction = if spread then lookFrame(shot.aim):VectorToWorldSpace(spread) else shot.aim
	return { Origin = origin, Direction = direction }
end

local function createBullet(bullet, aimingOptions, isAiming, predicted)
	if not SETTINGS.silentAim or isPlayerFlashed() then
		return originalCreate(bullet, aimingOptions, isAiming, predicted)
	end
	local ok, redirected = pcall(redirectBullet, bullet, predicted)
	return originalCreate(bullet, aimingOptions, isAiming, if ok and redirected then redirected else predicted)
end

local function sendShot(message)
	if SETTINGS.silentAim and not isPlayerFlashed() and shot.aim and shot.weapon and message.AimDirection and message.Identifier == shot.weapon.Identifier then
		if message.Seq == shot.sequence then
			message.AimDirection = shot.aim
		end
	end
	return originalSend(message)
end

game_.bullet.create = createBullet
shootPacket.Send = sendShot

local lastAutoShot = 0
local autoShooting = false

local function triggerShot(weapon)
	if autoShooting or isPlayerFlashed() then return end
	autoShooting = true
	task.spawn(function()
		local fired = false
		if type(mouse1click) == "function" then
			pcall(mouse1click)
			fired = true
		elseif type(mouse1press) == "function" and type(mouse1release) == "function" then
			pcall(mouse1press)
			task.wait(0.04)
			pcall(mouse1release)
			fired = true
		end
		if not fired and VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
				task.wait(0.04)
				VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
			end)
			fired = true
		end
		if not fired and game_.mobileAuto and type(game_.mobileAuto.SetManualFireHeld) == "function" then
			pcall(function()
				game_.mobileAuto.SetManualFireHeld(true)
				task.wait(0.04)
				game_.mobileAuto.SetManualFireHeld(false)
			end)
		end
		task.wait(0.05)
		autoShooting = false
	end)
end

local drawings = {}
local highlights = {}

local function createEspBox()
	local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"
	if not hasDrawing then return nil end

	local box = {
		outline = Drawing.new("Square"),
		main = Drawing.new("Square"),
		name = Drawing.new("Text"),
		distance = Drawing.new("Text"),
		hpBg = Drawing.new("Square"),
		hpBar = Drawing.new("Square"),
		tracer = Drawing.new("Line"),
	}

	box.outline.Thickness = 3
	box.outline.Filled = false
	box.outline.Color = Color3.fromRGB(0, 0, 0)
	box.outline.Visible = false

	box.main.Thickness = 1
	box.main.Filled = false
	box.main.Color = SETTINGS.enemyColor
	box.main.Visible = false

	box.name.Size = 13
	box.name.Center = true
	box.name.Outline = true
	box.name.Color = SETTINGS.textColor
	box.name.Visible = false

	box.distance.Size = 11
	box.distance.Center = true
	box.distance.Outline = true
	box.distance.Color = Color3.fromRGB(220, 220, 220)
	box.distance.Visible = false

	box.hpBg.Thickness = 1
	box.hpBg.Filled = true
	box.hpBg.Color = Color3.fromRGB(10, 10, 10)
	box.hpBg.Visible = false

	box.hpBar.Thickness = 1
	box.hpBar.Filled = true
	box.hpBar.Color = Color3.fromRGB(80, 255, 80)
	box.hpBar.Visible = false

	box.tracer.Thickness = 1.2
	box.tracer.Color = SETTINGS.enemyColor
	box.tracer.Visible = false

	return box
end

local function hideEspBox(box)
	if not box then return end
	box.outline.Visible = false
	box.main.Visible = false
	box.name.Visible = false
	box.distance.Visible = false
	box.hpBg.Visible = false
	box.hpBar.Visible = false
	box.tracer.Visible = false
end

local function destroyEspBox(box)
	if not box then return end
	pcall(function()
		box.outline:Remove()
		box.main:Remove()
		box.name:Remove()
		box.distance:Remove()
		box.hpBg:Remove()
		box.hpBar:Remove()
		box.tracer:Remove()
	end)
end

local function get2DBounds(model, cam)
	local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model.PrimaryPart
	if not root or not root:IsA("BasePart") then return nil end

	local head = model:FindFirstChild("Head")
	local rootPos = root.Position

	local minY = rootPos.Y - 2.8
	local maxY = (head and head:IsA("BasePart")) and (head.Position.Y + 0.7) or (rootPos.Y + 2.4)

	local legParts = {"LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg", "LeftUpperLeg", "RightUpperLeg", "LowerTorso"}
	for _, pName in ipairs(legParts) do
		local p = model:FindFirstChild(pName)
		if p and p:IsA("BasePart") then
			local py = p.Position.Y - (p.Size.Y / 2)
			if py < minY then minY = py end
		end
	end

	if head and head:IsA("BasePart") then
		local hy = head.Position.Y + (head.Size.Y / 2) + 0.25
		if hy > maxY then maxY = hy end
	end

	local top3D = Vector3.new(rootPos.X, maxY, rootPos.Z)
	local bottom3D = Vector3.new(rootPos.X, minY, rootPos.Z)

	local top2D, onTop = cam:WorldToViewportPoint(top3D)
	local bottom2D, onBottom = cam:WorldToViewportPoint(bottom3D)

	if top2D.Z <= 0 or bottom2D.Z <= 0 or (not onTop and not onBottom) then return nil end

	local height = math.abs(bottom2D.Y - top2D.Y)
	if height < 8 then return nil end

	local width = height * 0.58
	local centerX = (top2D.X + bottom2D.X) / 2
	local topY = math.min(top2D.Y, bottom2D.Y)
	local boxX = math.floor(centerX - width / 2)
	local boxY = math.floor(topY)

	return boxX, boxY, math.floor(width), math.floor(height), math.floor(centerX), rootPos
end

local function updateHighlight(enemy, color, enabled)
	local hl = highlights[enemy]
	if enabled then
		if not hl or not hl.Parent then
			hl = Instance.new("Highlight")
			hl.FillTransparency = 0.5
			hl.OutlineTransparency = 0
			hl.Adornee = enemy
			pcall(function()
				local parentTarget = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
				if typeof(parentTarget) == "Instance" then hl.Parent = parentTarget else hl.Parent = enemy end
			end)
			highlights[enemy] = hl
		end
		hl.FillColor = color
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.Enabled = true
	elseif hl then
		hl.Enabled = false
	end
end

local mainConnection
mainConnection = RunService.RenderStepped:Connect(function()
	local cam = Workspace.CurrentCamera
	if not cam then return end

	local origin = cam.CFrame.Position
	local look = cam.CFrame.LookVector

	if SETTINGS.autoShoot and SETTINGS.silentAim and not isPlayerFlashed() then
		local weapon = getEquippedWeapon()
		if canFireWeapon(weapon) then
			local isSniper = isSniperWeapon(weapon)
			if not (isSniper and SETTINGS.sniperScopeOnly and weapon.IsAiming ~= true) then
				local now = os.clock()
				local props = weapon.Properties
				local fireRate = (type(props) == "table" and tonumber(props.FireRate)) or 8
				local minDelay = math.max(1 / fireRate, tonumber(SETTINGS.autoShootDelay) or 0.15)

				if now - lastAutoShot >= minDelay then
					local range = (props and tonumber(props.Range)) or 500
					local aimDir, targetEnemy = directionToEnemy(origin, look, range)
					if aimDir and targetEnemy then
						lastAutoShot = now
						triggerShot(weapon)
					end
				end
			end
		end
	end

	if not SETTINGS.esp then
		for _, box in pairs(drawings) do
			hideEspBox(box)
		end
		for _, hl in pairs(highlights) do
			hl.Enabled = false
		end
		return
	end

	local enemies = listEnemies()
	local activeMap = {}

	if game_.rayIgnore then
		pcall(function()
			sightParams.FilterDescendantsInstances = game_.rayIgnore()
		end)
	end

	for _, enemy in ipairs(enemies) do
		activeMap[enemy] = true
		local boxX, boxY, width, height, centerX, rootPos = get2DBounds(enemy, cam)
		local box = drawings[enemy]

		if not box then
			box = createEspBox()
			drawings[enemy] = box
		end

		if box and boxX and boxY and width and height then
			local enemyTeam = enemy:GetAttribute("Team")
			local isCT = enemyTeam == "Counter-Terrorists"
			local baseColor = isCT and SETTINGS.ctColor or SETTINGS.enemyColor

			if SETTINGS.visibleOnly then
				local hit = Workspace:Raycast(cam.CFrame.Position, rootPos - cam.CFrame.Position, sightParams)
				if not hit or hit.Instance:IsDescendantOf(enemy) then
					baseColor = SETTINGS.visibleColor
				end
			end

			updateHighlight(enemy, baseColor, SETTINGS.chams)

			if SETTINGS.boxes then
				box.outline.Size = Vector2.new(width, height)
				box.outline.Position = Vector2.new(boxX, boxY)
				box.outline.Visible = true

				box.main.Size = Vector2.new(width, height)
				box.main.Position = Vector2.new(boxX, boxY)
				box.main.Color = baseColor
				box.main.Visible = true
			else
				box.outline.Visible = false
				box.main.Visible = false
			end

			if SETTINGS.names then
				local eName = enemy.Name
				if enemy:GetAttribute("Bot") == true then eName = "[BOT] " .. eName end
				box.name.Text = eName
				box.name.Position = Vector2.new(centerX, boxY - 14)
				box.name.Visible = true
			else
				box.name.Visible = false
			end

			local dist = math.floor((rootPos - cam.CFrame.Position).Magnitude * 0.28)
			if SETTINGS.distance then
				box.distance.Text = string.format("[%dm]", dist)
				box.distance.Position = Vector2.new(centerX, boxY + height + 2)
				box.distance.Visible = true
			else
				box.distance.Visible = false
			end

			local maxHp = tonumber(enemy:GetAttribute("MaxHealth")) or 100
			local curHp = math.clamp(tonumber(enemy:GetAttribute("Health")) or 100, 0, maxHp)
			local hpPercent = curHp / maxHp

			if SETTINGS.health then
				local barWidth = 3
				local hpX = boxX - barWidth - 4

				box.hpBg.Size = Vector2.new(barWidth + 2, height + 2)
				box.hpBg.Position = Vector2.new(hpX - 1, boxY - 1)
				box.hpBg.Visible = true

				local currentBarHeight = math.floor(height * hpPercent)
				box.hpBar.Size = Vector2.new(barWidth, currentBarHeight)
				box.hpBar.Position = Vector2.new(hpX, boxY + (height - currentBarHeight))
				box.hpBar.Color = Color3.fromRGB(math.floor(255 * (1 - hpPercent)), math.floor(255 * hpPercent), 0)
				box.hpBar.Visible = true
			else
				box.hpBg.Visible = false
				box.hpBar.Visible = false
			end

			if SETTINGS.tracers then
				box.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
				box.tracer.To = Vector2.new(centerX, boxY + height)
				box.tracer.Color = baseColor
				box.tracer.Visible = true
			else
				box.tracer.Visible = false
			end
		else
			hideEspBox(box)
			updateHighlight(enemy, Color3.new(), false)
		end
	end

	for model, box in pairs(drawings) do
		if not activeMap[model] or not model.Parent then
			destroyEspBox(box)
			drawings[model] = nil
			if highlights[model] then
				pcall(function() highlights[model]:Destroy() end)
				highlights[model] = nil
			end
		end
	end
end)

globals.bloxStrikeSilentAim = {
	stop = function()
		if game_.bullet.create == createBullet then
			game_.bullet.create = originalCreate
		end
		if shootPacket.Send == sendShot then
			shootPacket.Send = originalSend
		end
		if mainConnection then
			mainConnection:Disconnect()
			mainConnection = nil
		end
		for _, box in pairs(drawings) do
			destroyEspBox(box)
		end
		table.clear(drawings)
		for _, hl in pairs(highlights) do
			pcall(function() hl:Destroy() end)
		end
		table.clear(highlights)
		globals.bloxStrikeSilentAim = nil
	end,
}

notify("BLOXSTRIKE", "Silent Aim + Auto Shoot + ESP Active!")
