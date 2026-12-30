--[[
	YS HUB - BLOXSTRIKE [OPEN SOURCE]
	Silent Aim: wherever you shoot, it hits the enemy nearest your crosshair.

	If you enjoy the script, please consider liking the post.
	It helps motivate me to release more open-source scripts
	and keep existing ones updated.

	MADE BY: https://rscripts.net/@Yamis_Scripts
	Using this in your own script? Please keep this credit.
]]

local SETTINGS = {
	aimPart = "Head", -- "Head" or "UpperTorso"
	maxAngle = 90, -- degrees from your crosshair
	visibleOnly = true, -- skips enemies behind walls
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

local function notify(title: string, text: string)
	local deadline = os.clock() + 5
	repeat
		local shown = pcall(function()
			StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 8 })
		end)
		if shown then
			return
		end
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

-- ===== Noir ESP (independent from silent aim) =====
do
-- Noir ESP (mobile): starts on execute, no buttons.
-- Stop: getgenv().NoirESP.unload()
local CONFIG = {
    maxDistance = 1500, -- studs
    boxColor = Color3.fromRGB(255, 70, 90),
    defaultMaxHealth = 100,
}

local Players = game:GetService("Players")       -- OK
local RunService = game:GetService("RunService") -- OK
local localPlayer = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G -- VERIFY: getgenv

if env.NoirESP then env.NoirESP.unload() end

local TEAMS = { ["Terrorists"] = true, ["Counter-Terrorists"] = true }
local cache = {}

local gui = Instance.new("ScreenGui") -- render surface only, nothing clickable
gui.Name = "NoirESP"
gui.IgnoreGuiInset = true -- match WorldToViewportPoint coordinates
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
local ok = pcall(function()
    gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") -- VERIFY: gethui
end)
if not ok then gui.Parent = localPlayer:WaitForChild("PlayerGui") end

local function frame(parent, color)
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    f.BackgroundColor3 = color
    f.Parent = parent
    return f
end

local function outline(obj)
    local s = Instance.new("UIStroke")
    s.Color = Color3.new(0, 0, 0)
    s.Thickness = 1
    s.Parent = obj
end

local function label(parent)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold
    t.TextSize = 11
    t.TextColor3 = Color3.new(1, 1, 1)
    t.TextStrokeTransparency = 0.3
    t.Parent = parent
    return t
end

local function newEntry()
    local root = Instance.new("Folder")
    root.Parent = gui
    local e = { root = root, corners = {} }
    e.fill = frame(root, CONFIG.boxColor)
    e.fill.BackgroundTransparency = 0.9
    for i = 1, 8 do
        e.corners[i] = frame(root, CONFIG.boxColor)
        outline(e.corners[i])
    end
    e.barBack = frame(root, Color3.fromRGB(20, 20, 20))
    outline(e.barBack)
    e.bar = frame(e.barBack, Color3.new(0, 1, 0))
    e.bar.AnchorPoint = Vector2.new(0, 1)
    e.bar.Position = UDim2.fromScale(0, 1) -- fills bottom-up
    e.hp = label(root)
    e.hp.TextXAlignment = Enum.TextXAlignment.Right
    e.name = label(root)
    return e
end

local function place(obj, x, y, w, h)
    obj.Position = UDim2.fromOffset(x, y)
    obj.Size = UDim2.fromOffset(w, h)
end

local function setVisible(e, state)
    for _, child in e.root:GetChildren() do child.Visible = state end
end

local function isEnemy(team)
    local mine = localPlayer:GetAttribute("Team")
    if not TEAMS[mine] or not TEAMS[team] then return false end
    return workspace:GetAttribute("Gamemode") == "Deathmatch" or team ~= mine
end

local function isAlive(model)
    return model:IsDescendantOf(workspace)
        and model:GetAttribute("Dead") ~= true
        and model:GetAttribute("ClientCharacterPresentationVisible") ~= false
        and (tonumber(model:GetAttribute("Health")) or 1) > 0
end

local function listEnemies()
    local list = {}
    for _, player in Players:GetPlayers() do
        local char = player.Character
        if player ~= localPlayer and char and player:GetAttribute("Dead") ~= true
            and isEnemy(player:GetAttribute("Team")) and isAlive(char) then
            list[char] = player.DisplayName
        end
    end
    local bots = workspace:FindFirstChild("Characters")
    if bots then
        for _, bot in bots:GetChildren() do
            if bot:IsA("Model") and bot:GetAttribute("Bot") == true
                and isEnemy(bot:GetAttribute("Team")) and isAlive(bot) then
                list[bot] = bot.Name
            end
        end
    end
    return list
end

local function draw(e, model, title, camera)
    local part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not part then return setVisible(e, false) end

    local pos = part.Position
    local center = camera:WorldToViewportPoint(pos) -- Z <= 0 means behind; Y grows downward
    local distance = (camera.CFrame.Position - pos).Magnitude
    if center.Z <= 0 or distance > CONFIG.maxDistance then return setVisible(e, false) end

    local top = camera:WorldToViewportPoint(pos + Vector3.new(0, 2.8, 0))
    local bottom = camera:WorldToViewportPoint(pos - Vector3.new(0, 3, 0))
    local h = math.max(math.abs(bottom.Y - top.Y), 8)
    local w = h * 0.55
    local x, y = center.X - w / 2, top.Y
    local lw, lh, t = math.max(w * 0.28, 3), math.max(h * 0.2, 3), 1.5

    setVisible(e, true)
    place(e.fill, x, y, w, h)
    local c = e.corners
    place(c[1], x, y, lw, t)
    place(c[2], x, y, t, lh)
    place(c[3], x + w - lw, y, lw, t)
    place(c[4], x + w - t, y, t, lh)
    place(c[5], x, y + h - t, lw, t)
    place(c[6], x, y + h - lh, t, lh)
    place(c[7], x + w - lw, y + h - t, lw, t)
    place(c[8], x + w - t, y + h - lh, t, lh)

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local health = tonumber(model:GetAttribute("Health")) or (humanoid and humanoid.Health) or 0
    local maxHealth = tonumber(model:GetAttribute("MaxHealth")) -- VERIFY: print(model:GetAttributes())
        or (humanoid and humanoid.MaxHealth) or CONFIG.defaultMaxHealth
    local ratio = math.clamp(health / math.max(maxHealth, 1), 0, 1)

    place(e.barBack, x - 6, y, 2, h)
    e.bar.Size = UDim2.fromScale(1, ratio)
    e.bar.BackgroundColor3 = Color3.fromHSV(ratio * 0.33, 0.85, 1) -- red to green
    e.hp.Text = tostring(math.floor(health + 0.5))
    e.hp.TextColor3 = e.bar.BackgroundColor3
    place(e.hp, x - 39, y + h * (1 - ratio) - 6, 30, 12)

    e.name.Text = string.format("%s [%dm]", title, math.floor(distance * 0.28))
    place(e.name, center.X - 100, y - 15, 200, 13)
end

local function render()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local enemies = listEnemies()
    for model, e in cache do
        if not enemies[model] then
            e.root:Destroy()
            cache[model] = nil
        end
    end
    for model, title in enemies do
        cache[model] = cache[model] or newEntry()
        local good, err = pcall(draw, cache[model], model, title, camera)
        if not good then
            setVisible(cache[model], false)
            warn("[NoirESP]", err)
        end
    end
end

local function unload()
    RunService:UnbindFromRenderStep("NoirESP")
    gui:Destroy()
    table.clear(cache)
    env.NoirESP = nil
end

RunService:BindToRenderStep("NoirESP", Enum.RenderPriority.Camera.Value + 1, render)
env.NoirESP = { unload = unload }
end
-- ===== end of Noir ESP =====

local function executorName(): string
	if type(identifyexecutor) == "function" then
		local ok, name = pcall(identifyexecutor)
		if ok and type(name) == "string" and name ~= "" then
			return name
		end
	end
	return "Unknown"
end

local function stopUnsupported()
	notify("[" .. executorName() .. "] is not supported.", "Your executor is missing required capabilities.")
end

if type(getgenv) ~= "function" or type(require) ~= "function" then
	stopUnsupported()
	return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local localPlayer = Players.LocalPlayer

if not localPlayer:WaitForChild("PlayerGui"):WaitForChild("MainGui", 60) then
	notify("YS HUB - BLOXSTRIKE", "BloxStrike has not finished loading. Rejoin, then run the script again.")
	return
end

local loaded, game_ = pcall(function()
	local components = ReplicatedStorage.Components
	return {
		bullet = (require :: any)(components.Weapon.Classes.Bullet),
		remotes = (require :: any)(ReplicatedStorage.Database.Security.Remotes),
		rayIgnore = (require :: any)(components.Common.GetRayIgnore),
		horde = (require :: any)(ReplicatedStorage.Controllers.HordeController),
	}
end)
local shootPacket = loaded and game_.remotes.Inventory and game_.remotes.Inventory.ShootWeapon
if not (loaded and type(game_.bullet.create) == "function" and shootPacket and type(shootPacket.Send) == "function") then
	stopUnsupported()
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

local function isEnemyTeam(team: any): boolean
	local myTeam = localPlayer:GetAttribute("Team")
	if not PLAYING_TEAMS[myTeam] or not PLAYING_TEAMS[team] then
		return false
	end
	return workspace:GetAttribute("Gamemode") == "Deathmatch" or team ~= myTeam
end

local function isAlive(character: Model): boolean
	return character:IsDescendantOf(workspace)
		and character:GetAttribute("Dead") ~= true
		and character:GetAttribute("ClientCharacterPresentationVisible") ~= false
		and (tonumber(character:GetAttribute("Health")) or 1) > 0
end

local function listEnemies(): { Model }
	local enemies: { Model } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if player ~= localPlayer and character and player:GetAttribute("Dead") == false then
			if isEnemyTeam(player:GetAttribute("Team")) and isAlive(character) then
				table.insert(enemies, character)
			end
		end
	end
	local characters = workspace:FindFirstChild("Characters")
	local bots: { Instance } = if characters then characters:GetChildren() else {}
	for _, bot in bots do
		if bot:IsA("Model") and bot:GetAttribute("Bot") == true then
			if isEnemyTeam(bot:GetAttribute("Team")) and isAlive(bot) then
				table.insert(enemies, bot)
			end
		end
	end
	for _, zombie in game_.horde.GetLiveShells() do
		table.insert(enemies, zombie)
	end
	return enemies
end

local function directionToEnemy(origin: Vector3, look: Vector3, range: number): Vector3?
	sightParams.FilterDescendantsInstances = game_.rayIgnore()
	local bestDirection: Vector3? = nil
	local bestAngle = math.rad(SETTINGS.maxAngle)
	for _, enemy in listEnemies() do
		local part = enemy:FindFirstChild(SETTINGS.aimPart) or enemy.PrimaryPart
		if part and part:IsA("BasePart") then
			local offset = part.Position - origin
			local angle = look:Angle(offset)
			if offset.Magnitude > 0.1 and offset.Magnitude <= range and angle < bestAngle then
				local hit = if SETTINGS.visibleOnly then workspace:Raycast(origin, offset, sightParams) else nil
				if not hit or hit.Instance:IsDescendantOf(enemy) then
					bestDirection, bestAngle = offset.Unit, angle
				end
			end
		end
	end
	return bestDirection
end

local function lookFrame(direction: Vector3): CFrame
	local up = if math.abs(direction.Y) > 0.9999 then Vector3.xAxis else Vector3.yAxis
	return CFrame.lookAlong(Vector3.zero, direction, up)
end

local function aimThroughSpread(spread: Vector3, wanted: Vector3): Vector3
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
local shot = { weapon = nil :: any, sequence = nil :: number?, aim = nil :: Vector3? }

local function redirectBullet(bullet: any, predicted: any): any
	local camera = workspace.CurrentCamera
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

local function createBullet(bullet: any, aimingOptions: any, isAiming: any, predicted: any): any
	local ok, redirected = pcall(redirectBullet, bullet, predicted)
	return originalCreate(bullet, aimingOptions, isAiming, if ok then redirected else predicted)
end

local function sendShot(message: any): any
	local weapon = shot.weapon
	if shot.aim and weapon and message.AimDirection and message.Identifier == weapon.Identifier then
		if message.Seq == shot.sequence then
			message.AimDirection = shot.aim
		end
	end
	return originalSend(message)
end

game_.bullet.create = createBullet
shootPacket.Send = sendShot

globals.bloxStrikeSilentAim = {
	stop = function()
		if game_.bullet.create == createBullet then
			game_.bullet.create = originalCreate
		end
		if shootPacket.Send == sendShot then
			shootPacket.Send = originalSend
		end
		globals.bloxStrikeSilentAim = nil
	end,
}

notify("YS HUB - BLOXSTRIKE", "Silent Aim is on. Made by Yamis_Scripts on rscripts.net")
