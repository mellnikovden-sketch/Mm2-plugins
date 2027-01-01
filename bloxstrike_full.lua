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
    -- Stop: getgenv().NoirESP.unload()
    local CONFIG = {
        maxDistance = 1500,   -- studs
        dangerDistance = 60,  -- studs, box turns red
        scanInterval = 0.2,   -- seconds between enemy list rebuilds
        defaultMaxHealth = 100,
    }

    local Players = game:GetService("Players")       -- OK
    local RunService = game:GetService("RunService") -- OK
    local localPlayer = Players.LocalPlayer
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env.NoirESP then env.NoirESP.unload() end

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

    local gui = Instance.new("ScreenGui")
    gui.Name = "NoirESP"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    local ok = pcall(function()
        gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") -- VERIFY: gethui
    end)
    if not ok then gui.Parent = localPlayer:WaitForChild("PlayerGui") end

    local function make(class, parent, props)
        local obj = Instance.new(class)
        for key, value in props do obj[key] = value end
        obj.Parent = parent
        return obj
    end

    local function text(parent, props)
        local t = make("TextLabel", parent, {
            BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11,
            TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3,
        })
        for key, value in props do t[key] = value end
        return t
    end

    local cache = {}

    local function newEntry(title)
        local e = { title = title, ghost = 1, meters = -1, hpShown = -1 }
        e.box = make("Frame", gui, { BackgroundTransparency = 1, Visible = false })
        local stroke = make("UIStroke", e.box, { Thickness = 2, Color = Color3.new(1, 1, 1) })
        e.gradient = make("UIGradient", stroke, { Color = CALM })

        local back = make("Frame", e.box, {
            BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(15, 15, 20),
            Position = UDim2.new(0, -8, 0, 0), Size = UDim2.new(0, 4, 1, 0),
        })
        local function fill(color)
            return make("Frame", back, {
                BorderSizePixel = 0, BackgroundColor3 = color,
                AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
                Size = UDim2.fromScale(1, 1),
            })
        end
        e.trail = fill(Color3.fromRGB(110, 110, 110)) -- grey "damage ghost"
        e.bar = fill(Color3.new(1, 1, 1))

        e.name = text(e.box, {
            AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -3),
            Size = UDim2.fromOffset(200, 13),
        })
        e.hp = text(e.box, {
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 3),
            Size = UDim2.fromOffset(120, 13),
        })
        e.gem = make("Frame", e.box, {
            BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0, -23), Size = UDim2.fromOffset(7, 7),
        })
        e.arrow = text(gui, {
            Text = "▲", TextSize = 20, AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(24, 24), Visible = false,
        })
        return e
    end

    local function destroy(model)
        cache[model].box:Destroy()
        cache[model].arrow:Destroy()
        cache[model] = nil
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

    local function scan()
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
        for model in cache do
            if not list[model] then destroy(model) end
        end
        for model, title in list do
            cache[model] = cache[model] or newEntry(title)
        end
    end

    local function draw(e, model, camera, dt, now)
        local part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
        if not part or not model:IsDescendantOf(workspace) then
            e.box.Visible, e.arrow.Visible = false, false
            return
        end
        local pos = part.Position
        local distance = (camera.CFrame.Position - pos).Magnitude
        if distance > CONFIG.maxDistance then
            e.box.Visible, e.arrow.Visible = false, false
            return
        end

        local danger = distance < CONFIG.dangerDistance
        local view = camera.ViewportSize
        local center = camera:WorldToViewportPoint(pos) -- Z <= 0 is behind, Y grows downward

        if center.Z <= 0 or center.X < 0 or center.X > view.X or center.Y < 0 or center.Y > view.Y then
            -- off screen: arrow on a ring around the crosshair
            local rel = camera.CFrame:PointToObjectSpace(pos) -- +X right, +Y up
            local dir = Vector2.new(rel.X, -rel.Y)            -- flip to screen space
            dir = dir.Magnitude > 0.001 and dir.Unit or Vector2.new(0, 1)
            local point = view / 2 + dir * (math.min(view.X, view.Y) * 0.36)
            e.arrow.Position = UDim2.fromOffset(point.X, point.Y)
            e.arrow.Rotation = math.deg(math.atan2(dir.Y, dir.X)) + 90 -- glyph points up at 0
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
        e.gem.Rotation = (now * 180) % 360
        e.gem.BackgroundColor3 = Color3.new(1, 1, 1)

        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local health = tonumber(model:GetAttribute("Health")) or (humanoid and humanoid.Health) or 0
        local maxHealth = tonumber(model:GetAttribute("MaxHealth")) -- VERIFY: print(model:GetAttributes())
            or (humanoid and humanoid.MaxHealth) or CONFIG.defaultMaxHealth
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
        e.hp.TextTransparency = ratio <= 0.3 and math.abs(math.sin(now * 6)) * 0.6 or 0
    end

    local nextScan = 0
    local connection = RunService.RenderStepped:Connect(function(dt)
        local camera = workspace.CurrentCamera
        if not camera then return end
        local now = os.clock()
        if now >= nextScan then
            nextScan = now + CONFIG.scanInterval
            local good, err = pcall(scan)
            if not good then warn("[NoirESP]", err) end
        end
        for model, e in cache do
            local good, err = pcall(draw, e, model, camera, dt, now)
            if not good then
                e.box.Visible, e.arrow.Visible = false, false
                warn("[NoirESP]", err)
            end
        end
    end)

    env.NoirESP = {
        targets = cache,
        unload = function()
            connection:Disconnect()
            gui:Destroy()
            table.clear(cache)
            env.NoirESP = nil
        end,
    }
end
-- ===== end of Noir ESP =====

-- ===== Noir Bomb ESP + timer (always on) =====
task.spawn(function()
    -- Stop: getgenv().NoirBomb.unload()
    local CONFIG = {
        defuseKit = 5,    -- seconds, matches the script you sent
        defuseNoKit = 10,
    }

    local Players = game:GetService("Players")       -- OK
    local RunService = game:GetService("RunService") -- OK
    local localPlayer = Players.LocalPlayer
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env.NoirBomb then env.NoirBomb.unload() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "NoirBomb"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000
    local ok = pcall(function()
        gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") -- VERIFY: gethui
    end)
    if not ok then gui.Parent = localPlayer:WaitForChild("PlayerGui") end

    local function make(class, parent, props)
        local obj = Instance.new(class)
        for key, value in props do obj[key] = value end
        obj.Parent = parent
        return obj
    end

    local function style(obj)
        obj.Font = Enum.Font.GothamBold
        obj.TextSize = 14
        obj.TextColor3 = Color3.new(1, 1, 1)
        obj.TextStrokeTransparency = 0.3
        return obj
    end

    local status = style(make("TextLabel", gui, {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 60),
        Size = UDim2.fromOffset(320, 22), BackgroundTransparency = 1, Visible = false,
    }))
    local board = make("BillboardGui", gui, {
        AlwaysOnTop = true, Size = UDim2.fromOffset(160, 36),
        StudsOffset = Vector3.new(0, 2, 0), Enabled = false,
    })
    local tag = style(make("TextLabel", board, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }))
    local glow = make("Highlight", gui, {
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillColor = Color3.fromRGB(255, 60, 60),
        FillTransparency = 0.5, Enabled = false,
    })

    local CollectionService = game:GetService("CollectionService") -- OK
    local HttpService = game:GetService("HttpService")             -- OK

    local connections = {}

    local function inWorld(obj, tag)
        return CollectionService:HasTag(obj, tag) and obj:IsDescendantOf(workspace)
    end

    local function findPlanted()
        for _, obj in CollectionService:GetTagged("Bomb") do -- OK: tag used by the script you sent
            if inWorld(obj, "Bomb") and obj:GetAttribute("BombPlanted") ~= nil
                and obj:GetAttribute("Defused") ~= true
                and obj:GetAttribute("Exploded") ~= true
                and obj:GetAttribute("Exploding") ~= true then
                return obj
            end
        end
    end

    local function findDropped()
        for _, obj in CollectionService:GetTagged("WeaponDropped") do
            if inWorld(obj, "WeaponDropped") and obj:GetAttribute("Weapon") == "C4" then
                return obj
            end
        end
    end

    -- BombPlanted is a JSON string: { Time = server time of plant, TimeUntilExplode = seconds }
    local function timeLeft(bomb)
        local raw = bomb:GetAttribute("BombPlanted")
        if type(raw) ~= "string" then return nil end
        local good, data = pcall(HttpService.JSONDecode, HttpService, raw) -- VERIFY: print(raw)
        if not good or type(data) ~= "table" then return nil end
        if type(data.Time) ~= "number" or type(data.TimeUntilExplode) ~= "number" then return nil end
        return math.max(data.Time + data.TimeUntilExplode - workspace:GetServerTimeNow(), 0) -- OK
    end

    local function hide()
        board.Enabled, glow.Enabled, status.Visible = false, false, false
        board.Adornee, glow.Adornee = nil, nil
    end

    local function update()
        local planted = findPlanted()
        local bomb = planted or findDropped()
        if not bomb then
            hide()
            return
        end
        local part = bomb:IsA("BasePart") and bomb
            or (bomb:IsA("Model") and (bomb.PrimaryPart or bomb:FindFirstChildWhichIsA("BasePart", true)))
        if not part then
            hide()
            return
        end

        local distance = ""
        local camera = workspace.CurrentCamera
        if camera then
            distance = " · " .. math.floor((camera.CFrame.Position - part.Position).Magnitude * 0.28) .. "m"
        end
        board.Adornee, glow.Adornee = part, bomb
        board.Enabled, glow.Enabled, status.Visible = true, true, true
        tag.Text = (planted and "PLANTED" or "DROPPED") .. distance

        local left = planted and timeLeft(planted)
        if not left then
            status.Text = (planted and "BOMB PLANTED" or "BOMB DROPPED") .. distance
            status.TextColor3 = Color3.new(1, 1, 1)
            return
        end
        local kit = localPlayer:GetAttribute("HasDefuseKit") == true
        local need = kit and CONFIG.defuseKit or CONFIG.defuseNoKit
        local inTime = left > need
        status.Text = string.format("BOMB %.1fs · %s", left,
            inTime and ("defuse " .. need .. "s ok") or "TOO LATE")
        status.TextColor3 = inTime and Color3.fromRGB(90, 255, 120) or Color3.fromRGB(255, 70, 70)
    end

    table.insert(connections, RunService.Heartbeat:Connect(function()
        local good, err = pcall(update)
        if not good then
            hide()
            warn("[NoirBomb]", err)
        end
    end))

    env.NoirBomb = {
        unload = function()
            for _, connection in connections do connection:Disconnect() end
            gui:Destroy()
            env.NoirBomb = nil
        end,
    }
end)
-- ===== end of Noir Bomb ESP =====

-- ===== Noir Bhop: hold the jump button =====
task.spawn(function()
    -- Stop: getgenv().NoirBhop.unload()
    local ReplicatedStorage = game:GetService("ReplicatedStorage") -- OK
    local RunService = game:GetService("RunService")               -- OK
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env.NoirBhop then env.NoirBhop.unload() end

    local ok, controller = pcall(function()
        return require(ReplicatedStorage.Controllers.CharacterController) -- OK: path from decompiled Jump action
    end)
    if not ok or type(controller) ~= "table" or type(controller.jump) ~= "function" then
        warn("[NoirBhop] CharacterController.jump not found:", controller)
        return
    end

    local alive, holding, seen = true, false, false
    local original = controller.jump

    -- A held button keeps JumpInputDown true, so the sim sees only one press.
    -- Swallow the hold and feed pulses instead: the sampler alternates press/release per tick.
    local function hooked(forward, state, ...)
        if not alive then return forward(state, ...) end
        if not seen then
            seen = true
            print("[NoirBhop] jump button captured")
        end
        if state == true then
            holding = true
            return forward() -- one pulse instead of hold
        end
        if state == false then holding = false end
        return forward(state, ...)
    end

    local wrapped = false
    if not table.isfrozen(controller) then
        controller.jump = function(state, ...)
            return hooked(original, state, ...)
        end
        wrapped = true
    elseif type(hookfunction) == "function" then -- VERIFY: print(type(hookfunction))
        local old
        old = hookfunction(controller.jump, function(state, ...)
            return hooked(old, state, ...)
        end)
        original = old
    else
        warn("[NoirBhop] module is frozen and hookfunction is missing")
        return
    end

    local connection = RunService.Heartbeat:Connect(function()
        if holding then
            local good, err = pcall(original) -- no argument = pulse, same as mouse wheel
            if not good then
                holding = false
                warn("[NoirBhop]", err)
            end
        end
    end)

    env.NoirBhop = {
        unload = function()
            alive, holding = false, false
            connection:Disconnect()
            if wrapped then controller.jump = original end
            env.NoirBhop = nil
        end,
    }
end)
-- ===== end of Noir Bhop =====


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
