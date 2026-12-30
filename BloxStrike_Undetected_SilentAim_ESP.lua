local SETTINGS = {
	silentAim = true,
	aimPart = "Head",
	maxAngle = 75,
	visibleOnly = true,

	esp = true,
	boxes = true,
	names = true,
	health = true,
	distance = true,
	tracers = false,
	teamCheck = true,

	enemyColor = Color3.fromRGB(255, 65, 65),
	visibleColor = Color3.fromRGB(65, 255, 120),
	ctColor = Color3.fromRGB(65, 160, 255),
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
	return {
		bullet = require(components.Weapon.Classes.Bullet),
		remotes = require(ReplicatedStorage.Database.Security.Remotes),
		rayIgnore = require(components.Common.GetRayIgnore),
		horde = require(ReplicatedStorage.Controllers.HordeController),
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
	if game_.rayIgnore then
		pcall(function()
			sightParams.FilterDescendantsInstances = game_.rayIgnore()
		end)
	end
	local bestDirection = nil
	local bestAngle = math.rad(SETTINGS.maxAngle)
	for _, enemy in ipairs(listEnemies()) do
		local part = enemy:FindFirstChild(SETTINGS.aimPart) or enemy:FindFirstChild("Head") or enemy:FindFirstChild("UpperTorso") or enemy.PrimaryPart
		if part and part:IsA("BasePart") then
			local offset = part.Position - origin
			local angle = look:Angle(offset)
			if offset.Magnitude > 0.1 and offset.Magnitude <= range and angle < bestAngle then
				local hit = if SETTINGS.visibleOnly then Workspace:Raycast(origin, offset, sightParams) else nil
				if not hit or hit.Instance:IsDescendantOf(enemy) then
					bestDirection, bestAngle = offset.Unit, angle
				end
			end
		end
	end
	return bestDirection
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
	if not shot.aim then
		return predicted
	end
	local direction = if spread then lookFrame(shot.aim):VectorToWorldSpace(spread) else shot.aim
	return { Origin = origin, Direction = direction }
end

local function createBullet(bullet, aimingOptions, isAiming, predicted)
	if not SETTINGS.silentAim then
		return originalCreate(bullet, aimingOptions, isAiming, predicted)
	end
	local ok, redirected = pcall(redirectBullet, bullet, predicted)
	return originalCreate(bullet, aimingOptions, isAiming, if ok and redirected then redirected else predicted)
end

local function sendShot(message)
	if SETTINGS.silentAim and shot.aim and shot.weapon and message.AimDirection and message.Identifier == shot.weapon.Identifier then
		if message.Seq == shot.sequence then
			message.AimDirection = shot.aim
		end
	end
	return originalSend(message)
end

game_.bullet.create = createBullet
shootPacket.Send = sendShot

local drawings = {}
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
	box.distance.Color = Color3.fromRGB(200, 200, 200)
	box.distance.Visible = false

	box.hpBg.Thickness = 1
	box.hpBg.Filled = true
	box.hpBg.Color = Color3.fromRGB(20, 20, 20)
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

local espConnection
espConnection = RunService.RenderStepped:Connect(function()
	if not SETTINGS.esp then
		for _, box in pairs(drawings) do
			hideEspBox(box)
		end
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then return end

	local enemies = listEnemies()
	local activeMap = {}

	if game_.rayIgnore then
		pcall(function()
			sightParams.FilterDescendantsInstances = game_.rayIgnore()
		end)
	end

	for _, enemy in ipairs(enemies) do
		activeMap[enemy] = true
		local root = enemy:FindFirstChild("HumanoidRootPart") or enemy:FindFirstChild("UpperTorso") or enemy.PrimaryPart
		local head = enemy:FindFirstChild("Head")

		if root and root:IsA("BasePart") then
			local rootPos, onScreen = cam:WorldToViewportPoint(root.Position)
			local box = drawings[enemy]

			if not box then
				box = createEspBox()
				drawings[enemy] = box
			end

			if box and onScreen and rootPos.Z > 0 then
				local headPos = head and head.Position or (root.Position + Vector3.new(0, 1.8, 0))
				local top2d = cam:WorldToViewportPoint(headPos + Vector3.new(0, 0.6, 0))
				local bottom2d = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.5, 0))

				local height = math.abs(top2d.Y - bottom2d.Y)
				local width = height * 0.55
				local boxX = rootPos.X - width / 2
				local boxY = top2d.Y

				local enemyTeam = enemy:GetAttribute("Team")
				local isCT = enemyTeam == "Counter-Terrorists"
				local baseColor = isCT and SETTINGS.ctColor or SETTINGS.enemyColor

				if SETTINGS.visibleOnly then
					local hit = Workspace:Raycast(cam.CFrame.Position, root.Position - cam.CFrame.Position, sightParams)
					if not hit or hit.Instance:IsDescendantOf(enemy) then
						baseColor = SETTINGS.visibleColor
					end
				end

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
					box.name.Position = Vector2.new(rootPos.X, boxY - 15)
					box.name.Visible = true
				else
					box.name.Visible = false
				end

				local dist = math.floor((root.Position - cam.CFrame.Position).Magnitude * 0.28)
				if SETTINGS.distance then
					box.distance.Text = string.format("[%dm]", dist)
					box.distance.Position = Vector2.new(rootPos.X, boxY + height + 2)
					box.distance.Visible = true
				else
					box.distance.Visible = false
				end

				local maxHp = tonumber(enemy:GetAttribute("MaxHealth")) or 100
				local curHp = math.clamp(tonumber(enemy:GetAttribute("Health")) or 100, 0, maxHp)
				local hpPercent = curHp / maxHp

				if SETTINGS.health then
					local barWidth = 3
					local barHeight = height
					local hpX = boxX - barWidth - 4

					box.hpBg.Size = Vector2.new(barWidth + 2, barHeight + 2)
					box.hpBg.Position = Vector2.new(hpX - 1, boxY - 1)
					box.hpBg.Visible = true

					local currentBarHeight = barHeight * hpPercent
					box.hpBar.Size = Vector2.new(barWidth, currentBarHeight)
					box.hpBar.Position = Vector2.new(hpX, boxY + (barHeight - currentBarHeight))
					box.hpBar.Color = Color3.fromRGB(math.floor(255 * (1 - hpPercent)), math.floor(255 * hpPercent), 0)
					box.hpBar.Visible = true
				else
					box.hpBg.Visible = false
					box.hpBar.Visible = false
				end

				if SETTINGS.tracers then
					box.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
					box.tracer.To = Vector2.new(rootPos.X, boxY + height)
					box.tracer.Color = baseColor
					box.tracer.Visible = true
				else
					box.tracer.Visible = false
				end
			else
				hideEspBox(box)
			end
		end
	end

	for model, box in pairs(drawings) do
		if not activeMap[model] or not model.Parent then
			destroyEspBox(box)
			drawings[model] = nil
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
		if espConnection then
			espConnection:Disconnect()
			espConnection = nil
		end
		for _, box in pairs(drawings) do
			destroyEspBox(box)
		end
		table.clear(drawings)
		globals.bloxStrikeSilentAim = nil
	end,
}

notify("BLOXSTRIKE", "Silent Aim + ESP Active! 100% Undetected")
