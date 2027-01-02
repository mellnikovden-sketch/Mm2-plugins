--[[
	YS HUB - BLOXSTRIKE [OPEN SOURCE]
	Silent Aim: wherever you shoot, it hits the enemy nearest your crosshair.

	If you enjoy the script, please consider liking the post.
	It helps motivate me to release more open-source scripts
	and keep existing ones updated.

	MADE BY: https://rscripts.net/@Yamis_Scripts
	Using this in your own script? Please keep this credit.
]]

-- every tunable in one place, the menu edits these live
local NOIR_CFG = {
	aim = {
		aimPart = "Head",   -- "Head" or "UpperTorso"
		maxAngle = 90,      -- degrees from your crosshair
		visibleOnly = true, -- skips enemies behind walls
		multipoint = false, -- also try other bones and part edges when the chosen bone is covered
		pointScale = 0.7,   -- 0 = part center only, 1 = part edge
		target = "crosshair", -- "crosshair", "distance" or "health"
		minDamage = 0,     -- 0 = off; a lethal hit always counts
		wallMinDamage = 0, -- same, for shots through walls
		-- hitbox groups that multipoints may use (the preferred bone is always tried)
		head = true, chest = true, stomach = true, arms = true, legs = true,
		circleColor = Color3.new(1, 1, 1),
	},
	autoshoot = { interval = 0.1, scanInterval = 0.06 }, -- scan: raise it if fps drops
	trigger = { delay = 0.08, interval = 0.1, maxRange = 500 },
	esp = { maxDistance = 1500, dangerDistance = 60, scanInterval = 0.2, defaultMaxHealth = 100,
		color = Color3.new(1, 1, 1) },
	reload = { minRounds = 1, cooldown = 0.8 }, -- minRounds 1 = reload on empty magazine
	world = { fov = 90, hour = 12, thirdDistance = 10 },
	visuals = { chamsFill = 0.7, tracerLife = 1.2, tracerColor = Color3.fromRGB(255, 220, 140),
		size = 6, gap = 4, crossColor = Color3.fromRGB(0, 255, 120), impactLife = 3,
		pathColor = Color3.fromRGB(120, 200, 255), saturation = 0.3, brightness = 0, contrast = 0.1,
		bloomPower = 0.6, bloomSize = 24 },
	buy = { primary = "AK-47", secondary = "none", zeus = false, he = true, flash = true, smoke = true, molotov = true },
}
local SETTINGS = NOIR_CFG.aim

-- ===== Noir Auto Wall: shared by silent aim and triggerbot =====
local NOIR_WALL = { nextShot = 0 } -- shared by trigger and auto shoot
-- switched from the menu, everything starts OFF
local NOIR_FLAGS = {
    silent = false, autoshoot = false, wall = false, trigger = false,
    esp = false, bomb = false, noflash = false, nosmoke = false,
    bhop = false, reload = false, skins = false,
    autoscope = false, killsound = false, killeffect = false, hitlog = false, antiaim = false, viewmodel = false, autostrafe = false, edgejump = false, knifebot = false, knifeheavy = false, zeusbot = false, slowwalk = false, hitmarker = false, hitsound = false, autoplant = false, autodefuse = false,
    norecoil = false, nospread = false, fovcircle = false, autobuy = false,
    fov = false, fullbright = false, nofog = false, time = false,
    jumpbug = false, edgebug = false, pixelsurf = false,
    skeleton = false, chams = false, espweapon = false, nadezones = false, tracers = false,
    crosshair = false, speed = false, spectators = false,
    thirdperson = false, impacts = false, penetration = false, colorfx = false, bloom = false, nadepath = false, nadesfly = false,
}
local NOIR_AA = { -- same options and defaults as shitaro
    yaw = "backward", jitter = 45, spinRate = 25, pitch = "off",
    airSpin = false, airRate = 30, airPitch = "off",
    manualLeft = false, manualRight = false, auto = false, angle = 90,
}
local NOIR_VM = { x = 0, y = 0, z = 0 }                          -- studs: right, up, toward camera
local NOIR_HOOKS = {} -- flag name -> function(value), runs on toggle

-- auto defuse asks the input hook to stand still and look at the bomb (command only, camera stays free)
local NOIR_ANCHOR = { hooked = false, on = false, target = nil, beat = 0 }
function NOIR_ANCHOR.release()
    NOIR_ANCHOR.on, NOIR_ANCHOR.target, NOIR_ANCHOR.broke = false, nil, false
    NOIR_ANCHOR.samples, NOIR_ANCHOR.still, NOIR_ANCHOR.ground = 0, 0, false
end
function NOIR_ANCHOR.engage(target)
    if not NOIR_ANCHOR.on then
        NOIR_ANCHOR.release()
        NOIR_ANCHOR.on, NOIR_ANCHOR.fresh = true, true
    end
    NOIR_ANCHOR.target, NOIR_ANCHOR.beat = target, os.clock()
end
NOIR_ANCHOR.inputAt = 0
NOIR_ANCHOR.release()

-- hookfunction with a module-field fallback; returns an undo function, or nil if nothing was hooked
local function noirHook(module, key, handler) -- handler(original, ...)
    local target = type(module) == "table" and rawget(module, key) or nil
    if type(target) ~= "function" then return nil end
    local original
    local function wrapped(...) return handler(original, ...) end
    local hook = hookfunction or replaceclosure
    if type(hook) == "function" then
        local good, old = pcall(hook, target, type(newcclosure) == "function" and newcclosure(wrapped) or wrapped)
        if good and type(old) == "function" then
            original = old
            return function()
                local revert = restorefunction or restorefunc
                if type(revert) ~= "function" or not pcall(revert, target) then pcall(hook, target, original) end
            end
        end
    end
    if table.isfrozen(module) then return nil end
    original = target
    module[key] = wrapped
    return function()
        if module[key] == wrapped then module[key] = target end
    end
end

-- extra studs per material on top of weapon Penetration (values taken from shitaro)
local WALL_BONUS = {
    [Enum.Material.Cardboard] = 10, [Enum.Material.Fabric] = 25, [Enum.Material.Glass] = 25,
    [Enum.Material.Plastic] = 10, [Enum.Material.SmoothPlastic] = 10,
    [Enum.Material.Wood] = 10, [Enum.Material.WoodPlanks] = 10,
}
local VARIANT_BONUS = { ["Sandy Brick"] = 0, ["IndoorWall"] = 0 }

-- parts bullets ignore
local function noirIgnored(part)
    local debris = workspace:FindFirstChild("Debris")
    local visualizers = debris and debris:FindFirstChild("RaycastVisualizers")
    return part.Name == "CollisionCapsule" or part.Name == "HumanoidRootPart"
        or part:HasTag("CharacterAccessory") or part:FindFirstAncestorWhichIsA("Accessory") ~= nil
        or (visualizers ~= nil and part:IsDescendantOf(visualizers))
end

-- Returns reached, target. Walks the ray through walls until isTarget(ancestor) is true.
local function noirPierce(origin, offset, params, isTarget, penetration)
    local direction = offset.Unit
    local finish = origin + offset
    local from, used = origin, {}

    local forward = RaycastParams.new() -- own copy: AddToFilter must not leak into the caller
    forward.FilterType = Enum.RaycastFilterType.Exclude
    forward.CollisionGroup = params.CollisionGroup
    forward.FilterDescendantsInstances = params.FilterDescendantsInstances

    for _ = 1, 40 do
        local left = (finish - from):Dot(direction)
        if left <= 0 then return true, nil, next(used) ~= nil end
        local hit = workspace:Raycast(from, direction * left, forward) -- OK
        if not hit then return true, nil, next(used) ~= nil end

        local part = hit.Instance
        forward:AddToFilter(part) -- OK
        if not noirIgnored(part) then
            local node = part
            while node and node ~= workspace do
                if isTarget(node) then return true, node, next(used) ~= nil end
                node = node.Parent
            end
            if not NOIR_FLAGS.wall or not penetration then return false end

            -- thickness: cast back at this part only to find the exit side
            local only = RaycastParams.new()
            only.FilterType = Enum.RaycastFilterType.Include
            only.FilterDescendantsInstances = { part }
            only.CollisionGroup = params.CollisionGroup
            local far = hit.Position + direction * 1000
            local exit = workspace:Raycast(far, hit.Position - far, only)
            if not exit then return false end

            local key, bonus = part.MaterialVariant, VARIANT_BONUS[part.MaterialVariant]
            if bonus == nil then
                local door = part.Parent and part.Parent:HasTag("BreakableDoor")
                key = door and Enum.Material.Metal or part.Material
                bonus = WALL_BONUS[key] or 0
            end
            if bonus == 0 and workspace:GetAttribute("Map") == "Reactor" then bonus = -1 end
            used[key] = (used[key] or 0) + (hit.Position - exit.Position).Magnitude
            if used[key] > bonus + penetration then return false end
            from = exit.Position
        else
            from = hit.Position
        end
    end
    return false
end
-- ===== end of Noir Auto Wall =====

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
    local CONFIG = NOIR_CFG.esp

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

    local tint = nil
    local function draw(e, model, camera, dt, now)
        if CONFIG.color ~= tint then
            tint = CONFIG.color
            CALM = ColorSequence.new({
                ColorSequenceKeypoint.new(0, tint),
                ColorSequenceKeypoint.new(0.5, tint:Lerp(Color3.new(0, 0, 0), 0.55)),
                ColorSequenceKeypoint.new(1, tint),
            })
        end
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
            e.arrow.TextColor3 = tint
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
        e.gem.BackgroundColor3 = tint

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
        gui.Enabled = NOIR_FLAGS.esp
        if not NOIR_FLAGS.esp then return end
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

    local WHITE, BLACK = Color3.new(1, 1, 1), Color3.fromRGB(12, 12, 14)
    local GREY = Color3.fromRGB(120, 120, 120)
    local SHINE = ColorSequence.new({
        ColorSequenceKeypoint.new(0, WHITE),
        ColorSequenceKeypoint.new(0.5, GREY),
        ColorSequenceKeypoint.new(1, WHITE),
    })

    local function outline(parent)
        local stroke = make("UIStroke", parent, {
            Thickness = 2, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        return make("UIGradient", stroke, { Color = SHINE })
    end

    local function label(parent, props)
        local t = style(make("TextLabel", parent, { BackgroundTransparency = 1 }))
        for key, value in props do t[key] = value end
        return t
    end

    -- top panel: state, big countdown, shrinking bar with a defuse mark
    local panel = make("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62),
        Size = UDim2.fromOffset(160, 40), BorderSizePixel = 0,
        BackgroundColor3 = BLACK, BackgroundTransparency = 0.2, Visible = false,
    })
    local panelShine = outline(panel)
    local title = label(panel, {
        Position = UDim2.fromOffset(8, 4), Size = UDim2.new(0.65, -8, 0, 13),
        TextXAlignment = Enum.TextXAlignment.Left, TextSize = 10,
    })
    local hint = label(panel, {
        Position = UDim2.fromOffset(8, 18), Size = UDim2.new(0.65, -8, 0, 12),
        TextXAlignment = Enum.TextXAlignment.Left, TextSize = 9, TextColor3 = GREY,
    })
    local clock = label(panel, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6),
        Size = UDim2.new(0.35, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 16,
    })
    local track = make("Frame", panel, {
        Position = UDim2.new(0, 8, 1, -7), Size = UDim2.new(1, -16, 0, 3),
        BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(45, 45, 50),
    })
    local bar = make("Frame", track, { BorderSizePixel = 0, BackgroundColor3 = WHITE })
    local mark = make("Frame", track, {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(2, 7),
        BorderSizePixel = 0, BackgroundColor3 = WHITE, ZIndex = 2,
    })

    -- world marker: spinning square with text under it
    local board = make("BillboardGui", gui, {
        AlwaysOnTop = true, Size = UDim2.fromOffset(120, 34),
        StudsOffset = Vector3.new(0, 2, 0), Enabled = false,
    })
    local gem = make("Frame", board, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 10),
        Size = UDim2.fromOffset(7, 7), BorderSizePixel = 0, BackgroundColor3 = WHITE,
    })
    local tag = label(board, {
        Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 13), TextSize = 10,
    })
    local glow = make("Highlight", gui, {
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillColor = WHITE,
        FillTransparency = 0.7, OutlineColor = WHITE, Enabled = false,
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
        local left = data.Time + data.TimeUntilExplode - workspace:GetServerTimeNow() -- OK
        return math.max(left, 0), math.max(data.TimeUntilExplode, 1)
    end

    local function hide()
        board.Enabled, glow.Enabled, panel.Visible = false, false, false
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
        board.Enabled, glow.Enabled, panel.Visible = true, true, true
        tag.Text = (planted and "C4" or "DROPPED") .. distance

        local now = os.clock()
        gem.Rotation = (now * 180) % 360
        panelShine.Rotation = (now * 140) % 360

        local left, total
        if planted then left, total = timeLeft(planted) end
        title.Text = (planted and "BOMB PLANTED" or "BOMB DROPPED") .. distance
        clock.Visible, track.Visible, hint.Visible = left ~= nil, left ~= nil, left ~= nil
        panel.BackgroundColor3 = BLACK
        title.TextColor3, clock.TextColor3 = WHITE, WHITE
        bar.BackgroundColor3, mark.BackgroundColor3 = WHITE, WHITE
        title.TextStrokeTransparency, clock.TextStrokeTransparency = 0.3, 0.3
        if not left then return end

        local kit = localPlayer:GetAttribute("HasDefuseKit") == true
        local need = kit and CONFIG.defuseKit or CONFIG.defuseNoKit
        local late = left <= need
        clock.Text = string.format("%.1f", left)
        hint.Text = late and "TOO LATE" or string.format("DEFUSE %ds%s", need, kit and " · KIT" or "")
        bar.Size = UDim2.fromScale(math.clamp(left / total, 0, 1), 1)
        mark.Position = UDim2.fromScale(math.clamp(need / total, 0, 1), 0.5)

        -- too late: blink inverted (black on white)
        if late and math.floor(now * 4) % 2 == 0 then
            panel.BackgroundColor3 = WHITE
            title.TextColor3, clock.TextColor3 = BLACK, BLACK
            bar.BackgroundColor3, mark.BackgroundColor3 = BLACK, BLACK
            title.TextStrokeTransparency, clock.TextStrokeTransparency = 1, 1
        end
    end

    table.insert(connections, RunService.Heartbeat:Connect(function()
        if not NOIR_FLAGS.bomb then
            hide()
            return
        end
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

-- ===== Noir Triggerbot: fires when the crosshair is on an enemy =====
task.spawn(function()
    -- Stop: getgenv().NoirTrigger.unload()
    local CONFIG = NOIR_CFG.trigger

    local Players = game:GetService("Players")                     -- OK
    local RunService = game:GetService("RunService")               -- OK
    local ReplicatedStorage = game:GetService("ReplicatedStorage") -- OK
    local localPlayer = Players.LocalPlayer
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env.NoirTrigger then env.NoirTrigger.unload() end

    local ok, inventory, rayIgnore = pcall(function()
        return require(ReplicatedStorage.Controllers.InventoryController), -- OK: used by the script you sent
            require(ReplicatedStorage.Components.Common.GetRayIgnore)     -- OK: used by the silent aim
    end)
    if not ok or type(inventory.peekCurrentEquippedForMovement) ~= "function" then
        warn("[NoirTrigger] inventory not found:", inventory)
        return
    end

    local TEAMS = { ["Terrorists"] = true, ["Counter-Terrorists"] = true }
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.CollisionGroup = "Bullet"

    local function isEnemy(model)
        local player = Players:GetPlayerFromCharacter(model)
        if player == localPlayer or (not player and model:GetAttribute("Bot") ~= true) then return false end
        local mine = localPlayer:GetAttribute("Team")
        local team = (player or model):GetAttribute("Team")
        if not TEAMS[mine] or not TEAMS[team] then return false end
        if model:GetAttribute("Dead") == true or (tonumber(model:GetAttribute("Health")) or 1) <= 0 then
            return false
        end
        return workspace:GetAttribute("Gamemode") == "Deathmatch" or team ~= mine
    end

    local function enemyUnderCrosshair(penetration)
        local camera = workspace.CurrentCamera
        if not camera then return false end
        params.FilterDescendantsInstances = rayIgnore()
        local _, target = noirPierce(camera.CFrame.Position, camera.CFrame.LookVector * CONFIG.maxRange, params,
            function(node) return node:IsA("Model") and isEnemy(node) end, penetration)
        return target ~= nil
    end

    local since, nextShot = nil, 0

    local function step()
        local weapon = inventory.peekCurrentEquippedForMovement()
        -- guns only: knife, grenades and C4 have no rounds
        if localPlayer:GetAttribute("Dead") == true or not weapon or weapon.IsDestroyed
            or type(weapon.shoot) ~= "function" or type(weapon.Rounds) ~= "number" or weapon.Rounds <= 0 then
            since = nil
            return
        end
        local penetration = weapon.Properties and tonumber(weapon.Properties.Penetration) or 0
        if not enemyUnderCrosshair(penetration) then
            since = nil
            return
        end
        local now = os.clock()
        since = since or now
        if now - since < CONFIG.delay or now < math.max(nextShot, NOIR_WALL.nextShot) then return end

        nextShot = now + CONFIG.interval
        NOIR_WALL.nextShot = nextShot
        weapon:shoot() -- VERIFY: watch your ammo counter drop
    end

    local connection = RunService.Heartbeat:Connect(function()
        if not NOIR_FLAGS.trigger then
            since = nil
            return
        end
        local good, err = pcall(step)
        if not good then
            since, nextShot = nil, os.clock() + 1
            warn("[NoirTrigger]", err)
        end
    end)

    env.NoirTrigger = {
        unload = function()
            connection:Disconnect()
            env.NoirTrigger = nil
        end,
    }
end)
-- ===== end of Noir Triggerbot =====

-- ===== Noir Input: bhop + defuse anchor, one SampleInput hook =====
task.spawn(function()
    -- Stop: getgenv().NoirBhop.unload()
    local ReplicatedStorage = game:GetService("ReplicatedStorage") -- OK
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env.NoirBhop then env.NoirBhop.unload() end

    local ok, character, jumpBit = pcall(function()
        return require(ReplicatedStorage.Classes.Character), -- OK: used by shitaro
            require(ReplicatedStorage.MovementV2.Buttons).Jump -- OK: used by shitaro
    end)
    if not ok or type(character) ~= "table" or type(character.SampleInput) ~= "function"
        or type(jumpBit) ~= "number" or table.isfrozen(character) then
        warn("[NoirInput] cannot hook SampleInput:", character)
        return
    end

    local function sign(v) return v > 0.1 and 1 or v < -0.1 and -1 or 0 end

    -- air strafe: wish direction perpendicular to velocity, on the side the player wants to go
    -- yaw is radians around +Y, yaw 0 looks at -Z; Move.X = right, Move.Y = back
    local strafeSide = 1
    local function strafe(state, input, move)
        local velocity = typeof(state.Velocity) == "Vector3" and state.Velocity or Vector3.zero
        local flat = Vector3.new(velocity.X, 0, velocity.Z)
        local yaw = tonumber(input.LookYaw)
        if not yaw or flat.Magnitude < 1 then return end
        local s, c = math.sin(yaw), math.cos(yaw)
        local keys = move.Magnitude > 0.1 and move.Unit or Vector2.new(0, -1)
        local wanted = Vector3.new(c, 0, -s) * keys.X + Vector3.new(s, 0, c) * keys.Y
        local side = Vector3.new(-flat.Z, 0, flat.X).Unit
        local towards = side:Dot(wanted)
        if math.abs(towards) > 0.1 then
            strafeSide = towards > 0 and 1 or -1
        else
            strafeSide = -strafeSide -- already on course: alternate every tick
        end
        local wish = side * strafeSide
        input.Move = Vector2.new(c * wish.X - s * wish.Z, s * wish.X + c * wish.Z)
    end

    -- anti aim, ported from shitaro. yaw in radians, atan2(x, z) of a target = facing away from it
    local Players = game:GetService("Players") -- OK
    local pose = nil
    pcall(function() pose = require(ReplicatedStorage.Components.Common.CharacterPose) end) -- OK: used by shitaro
    local spun, lastYaw, pausedUntil, paused = 0, nil, 0, false
    local side = { value = 0, nextCheck = 0, lockedUntil = 0 }
    local joints, jointsOwner = nil, nil

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local function clear(from, to)
        rayParams.FilterDescendantsInstances = { workspace:FindFirstChild("Characters"), workspace.CurrentCamera }
        return workspace:Raycast(from, to - from, rayParams) == nil -- OK
    end

    local function relax() -- give the body its normal pitch back
        if joints and pose then pcall(pose.applyVerticalLook, joints, 0, 0) end
    end
    local function applyPitch(character, value)
        if not pose or not character then return end
        if jointsOwner ~= character then
            relax()
            local good, result = pcall(pose.getJoints, character) -- OK: used by shitaro
            joints = good and type(result) == "table" and result or nil
            jointsOwner = joints and character or nil
        end
        if joints then pcall(pose.applyVerticalLook, joints, value, 0) end
    end

    -- nearest enemy, a visible one wins over a hidden one
    local function threat(from)
        local me = Players.LocalPlayer
        local myTeam = me:GetAttribute("Team")
        local deathmatch = workspace:GetAttribute("Gamemode") == "Deathmatch"
        local bestRoot, bestHead, bestSeen, bestDistance = nil, nil, false, math.huge
        local function consider(model, owner)
            if not model or owner == me or model:GetAttribute("Dead") == true then return end
            local team = owner:GetAttribute("Team")
            if not deathmatch and (not myTeam or not team or team == myTeam) then return end
            local root = model:FindFirstChild("HumanoidRootPart")
            if not root or not model:IsDescendantOf(workspace) then return end
            local head = model:FindFirstChild("Head")
            local headPosition = head and head.Position or root.Position + Vector3.new(0, 1.8, 0)
            local distance = (root.Position - from).Magnitude
            local seen = clear(from, headPosition)
            if (seen and not bestSeen) or (seen == bestSeen and distance < bestDistance) then
                bestRoot, bestHead, bestSeen, bestDistance = root.Position, headPosition, seen, distance
            end
        end
        for _, player in Players:GetPlayers() do consider(player.Character, player) end
        local characters = workspace:FindFirstChild("Characters")
        if characters then
            for _, model in characters:GetDescendants() do
                if model:IsA("Model") and model:GetAttribute("Bot") == true then consider(model, model) end
            end
        end
        return bestRoot, bestHead
    end

    -- auto manual: which side has cover (1 or -1), nil if neither
    local function probe(head, right, enemyHead)
        if enemyHead then
            for _, width in { 2, 4.5 } do
                local first = clear(enemyHead, head - right * width)
                if first ~= clear(enemyHead, head + right * width) then return first and 1 or -1 end
                if width == 2 and first then return 0 end
            end
        end
        local wallLeft = not clear(head, head - right * 3.5)
        if wallLeft ~= not clear(head, head + right * 3.5) then return wallLeft and -1 or 1 end
        return nil
    end
    local function autoSide(character, root, yaw, enemyHead)
        local now = os.clock()
        if now < side.nextCheck then return side.value end
        side.nextCheck = now + 0.05
        local head = character and character:FindFirstChild("Head")
        local position = Vector3.new(root.Position.X, head and head.Position.Y or root.Position.Y + 1.8, root.Position.Z)
        local found = probe(position, Vector3.new(-math.cos(yaw), 0, math.sin(yaw)), enemyHead)
        if found and found ~= side.value and (side.value == 0 or now >= side.lockedUntil) then
            side.value, side.lockedUntil = found, now + 0.25
        end
        return side.value
    end

    -- no fake angles while a grenade is thrown
    local unguard = {}
    pcall(function()
        local function guard(module, key, delay, onlyTrue)
            local original = type(module) == "table" and rawget(module, key)
            if type(original) ~= "function" or table.isfrozen(module) then return end
            module[key] = function(...)
                if not onlyTrue and NOIR_FLAGS.antiaim then pausedUntil = os.clock() + delay end
                local results = table.pack(original(...))
                if onlyTrue and results[1] == true and NOIR_FLAGS.antiaim then pausedUntil = os.clock() + delay end
                return table.unpack(results, 1, results.n)
            end
            local replacement = module[key]
            table.insert(unguard, function()
                if module[key] == replacement then module[key] = original end
            end)
        end
        guard(require(ReplicatedStorage.Components.Grenade), "Throw", 1.25, false)
        guard(require(ReplicatedStorage.Controllers.InventoryController), "PredictGrenadeThrow", 0.35, true)
    end)

    local function antiAim(self, input)
        local me = Players.LocalPlayer
        if os.clock() < pausedUntil or me:GetAttribute("IsDefusingBomb") == true
            or me:GetAttribute("IsLocallyDefusingBomb") == true then
            if not paused then
                paused = true
                relax()
            end
            return
        end
        paused = false

        local real, pitch = tonumber(input.LookYaw) or 0, tonumber(input.VerticalLook) or 0
        local state = self.MovementState
        local inAir = type(state) == "table" and state.OnGround == false and NOIR_AA.airSpin
        local pitchMode = inAir and NOIR_AA.airPitch or NOIR_AA.pitch
        local yaw
        if inAir then
            spun += math.rad(NOIR_AA.airRate)
            yaw = real + spun
        else
            if lastYaw ~= NOIR_AA.yaw then spun, lastYaw = 0, NOIR_AA.yaw end
            local mode = NOIR_AA.yaw
            local manual = NOIR_AA.manualLeft and -1 or NOIR_AA.manualRight and 1 or 0
            local away = real + math.pi
            local root = self.HumanoidRootPart
            if root and (manual ~= 0 or NOIR_AA.auto or mode == "backward" or mode == "jitter") then
                local enemy, enemyHead = threat(root.Position)
                if enemy then
                    local offset = enemy - root.Position
                    away = math.atan2(offset.X, offset.Z)
                end
                if manual == 0 and NOIR_AA.auto then
                    manual = autoSide(self.Character, root, away, enemyHead)
                end
            end
            if manual ~= 0 then
                yaw = away + math.rad(NOIR_AA.angle) * (pitchMode == "up" and -manual or manual)
            elseif mode == "spin" then
                spun += math.rad(NOIR_AA.spinRate)
                yaw = real + spun
            elseif mode == "backward" then
                yaw = away
            elseif mode == "jitter" then
                yaw = away + math.rad((math.random() * 2 - 1) * NOIR_AA.jitter)
            else
                yaw = real
            end
        end
        if pitchMode == "down" then pitch = -1
        elseif pitchMode == "up" then pitch = 1
        elseif pitchMode == "jitter" then pitch = math.random() * 2 - 1
        end
        pitch = math.clamp(pitch, -1, 1)

        input.LookYaw, input.VerticalLook = yaw, pitch
        -- rotate Move by the fake offset so walking stays where the camera points
        local delta = yaw - real
        if typeof(input.Move) == "Vector2" and math.abs(delta) > 1e-6 then
            local c, s, move = math.cos(delta), math.sin(delta), input.Move
            input.Move = Vector2.new(move.X * c - move.Y * s, move.X * s + move.Y * c)
        end
        if pitchMode ~= "off" then applyPitch(self.Character, pitch) end
    end

    -- true when the floor ends where the player will be a few ticks from now
    local edgeParams = RaycastParams.new()
    edgeParams.FilterType = Enum.RaycastFilterType.Exclude
    local function atEdge(self, state)
        local root = self.HumanoidRootPart
        local velocity = state.Velocity
        if typeof(root) ~= "Instance" or typeof(velocity) ~= "Vector3" then return false end
        local flat = Vector3.new(velocity.X, 0, velocity.Z)
        if flat.Magnitude < 5 then return false end
        local characters = workspace:FindFirstChild("Characters")
        edgeParams.FilterDescendantsInstances = { characters or root.Parent, workspace.CurrentCamera }
        return workspace:Raycast(root.Position + flat * 0.06, Vector3.new(0, -5, 0), edgeParams) == nil -- OK
    end

    local function eye(self)
        local part = self.CameraPart
        if typeof(part) == "Instance" and part:IsA("BasePart") and part.Parent then return part.Position end
        local root = self.HumanoidRootPart
        if typeof(root) == "Instance" and root:IsA("BasePart") and root.Parent then
            return root.Position + Vector3.new(0, 2, 0)
        end
        return nil
    end

    -- move/jump: what the player really pressed, before this hook touched anything
    local function anchor(self, state, input, move, jump)
        local a = NOIR_ANCHOR
        if not a.on then return end
        local now = os.clock()
        if now - a.beat > 0.5 then a.release() return end
        if move.Magnitude > 0.1 or jump then a.inputAt = now end
        if a.broke then return end

        -- a new key press cancels; keys already held on engage are ignored until released
        local x, y = sign(move.X), sign(move.Y)
        if a.fresh then
            a.fresh, a.bx, a.by, a.bj = false, x, y, jump
        elseif (x ~= 0 and x ~= a.bx) or (y ~= 0 and y ~= a.by) or (jump and not a.bj) then
            a.broke = true
            return
        end
        if x ~= a.bx then a.bx = 0 end
        if y ~= a.by then a.by = 0 end
        if not jump then a.bj = false end

        local origin = eye(self)
        if not origin or type(state) ~= "table" then return end
        local offset = a.target - origin
        if offset.Magnitude <= 0.05 then return end
        local dir = offset.Unit
        local yaw = math.atan2(-dir.X, -dir.Z)
        input.LookYaw = yaw
        input.VerticalLook = math.clamp(dir.Y, -0.98, 0.98)
        input.Buttons = bit32.band(tonumber(input.Buttons) or 0, bit32.bnot(jumpBit))
        a.samples += 1

        -- counter-strafe until slow enough for friction to finish the job
        local velocity = typeof(state.Velocity) == "Vector3" and state.Velocity or Vector3.zero
        local flat = Vector3.new(velocity.X, 0, velocity.Z)
        a.ground = state.OnGround == true
        if a.ground and flat.Magnitude > 2.5 then
            local back = -flat.Unit
            local s, c = math.sin(yaw), math.cos(yaw)
            input.Move = Vector2.new(c * back.X - s * back.Z, s * back.X + c * back.Z)
        else
            input.Move = Vector2.zero
        end
        a.still = (a.ground and flat.Magnitude <= 0.25) and a.still + 1 or 0
    end

    local walkBit = tonumber(require(ReplicatedStorage.MovementV2.Buttons).Walk) -- OK: used by shitaro
    local duckBit = tonumber(require(ReplicatedStorage.MovementV2.Buttons).Duck) -- OK: used by shitaro

    local floorParams = RaycastParams.new()
    floorParams.FilterType = Enum.RaycastFilterType.Exclude
    floorParams.IgnoreWater = true
    local landing, ducking = false, false
    local function landingTricks(self, state, input)
        local root = self.HumanoidRootPart
        local velocity = state.Velocity
        if NOIR_ANCHOR.on or typeof(root) ~= "Instance" or typeof(velocity) ~= "Vector3" then return end
        local ground = state.OnGround == true
        local buttons = tonumber(input.Buttons) or 0
        local flat = Vector3.new(velocity.X, 0, velocity.Z)
        floorParams.FilterDescendantsInstances = { root:FindFirstAncestorOfClass("Model") or root, workspace.CurrentCamera }

        -- jump bug: jump on the landing tick of a fall
        if NOIR_FLAGS.jumpbug then
            if ground then
                if landing then buttons, landing = bit32.bor(buttons, jumpBit), false end
            elseif velocity.Y < -1 then
                local reach = math.min(-velocity.Y * 0.05 + 2, 4)
                landing = workspace:Raycast(root.Position, Vector3.new(0, -reach, 0), floorParams) ~= nil
            end
        end

        -- edge bug: duck right before a fast landing so friction eats less speed
        if NOIR_FLAGS.edgebug and duckBit then
            if ground then
                if ducking then buttons, ducking = bit32.band(buttons, bit32.bnot(duckBit)), false end
            elseif velocity.Y < -4 and flat.Magnitude > 4
                and workspace:Raycast(root.Position, Vector3.new(0, -2.5, 0), floorParams) then
                buttons, ducking = bit32.bor(buttons, duckBit), true
            end
        end
        input.Buttons = buttons

        -- pixel surf: while falling, press into a steep wall ahead to slide along it
        local yaw = tonumber(input.LookYaw)
        if NOIR_FLAGS.pixelsurf and not ground and yaw and velocity.Y < -2 and flat.Magnitude > 3 then
            local wall = workspace:Raycast(root.Position, flat.Unit * 2.5, floorParams)
            if wall and wall.Normal.Y < 0.6 then
                local wish = Vector3.new(-wall.Normal.X, 0, -wall.Normal.Z)
                if wish.Magnitude > 0.001 then
                    local s, c = math.sin(yaw), math.cos(yaw)
                    input.Move = Vector2.new(c * wish.X - s * wish.Z, s * wish.X + c * wish.Z)
                end
            end
        end
    end
    local original = character.SampleInput
    local function sample(self, context, ...)
        local input = original(self, context, ...)
        if type(input) ~= "table" or not self then return input end
        local move = typeof(input.Move) == "Vector2" and input.Move or Vector2.zero
        local jump = self.JumpInputDown == true
        local state = (context and context.State) or self.MovementState
        if NOIR_FLAGS.bhop and jump and type(state) == "table" then
            local buttons = tonumber(input.Buttons) or 0
            -- press on the ground, release in the air: a fresh press every landing
            input.Buttons = state.OnGround == true and bit32.bor(buttons, jumpBit)
                or bit32.band(buttons, bit32.bnot(jumpBit))
        end
        if type(state) == "table" then
            if NOIR_FLAGS.autostrafe and jump and state.OnGround ~= true then
                strafe(state, input, move)
            end
            if NOIR_FLAGS.edgejump and not jump and state.OnGround == true and atEdge(self, state) then
                input.Buttons = bit32.bor(tonumber(input.Buttons) or 0, jumpBit)
            end
            landingTricks(self, state, input)
        end
        if NOIR_FLAGS.slowwalk and walkBit then
            input.Buttons = bit32.bor(tonumber(input.Buttons) or 0, walkBit)
        end
        -- knife and zeus swing: send the aim with the movement command (as shitaro does)
        local swing, swinging = NOIR_ANCHOR.swing, false
        if swing and swing.samples > 0 then
            if os.clock() <= swing.expires then
                local real = tonumber(input.LookYaw) or swing.yaw
                input.LookYaw, input.VerticalLook = swing.yaw, swing.pitch
                local delta = swing.yaw - real
                if typeof(input.Move) == "Vector2" and math.abs(delta) > 1e-6 then
                    local c, s, keys = math.cos(delta), math.sin(delta), input.Move
                    input.Move = Vector2.new(keys.X * c - keys.Y * s, keys.X * s + keys.Y * c)
                end
                swing.samples -= 1
                swinging = true
            else
                swing.samples = 0
            end
        end
        if NOIR_FLAGS.antiaim then
            if not swinging then antiAim(self, input) end -- VERIFY: watch a second account
        elseif jointsOwner then
            relax()
            joints, jointsOwner = nil, nil
        end
        anchor(self, state, input, move, jump)
        return input
    end
    character.SampleInput = sample
    NOIR_ANCHOR.hooked = true

    env.NoirBhop = {
        unload = function()
            if character.SampleInput == sample then character.SampleInput = original end
            for _, undo in unguard do undo() end
            relax()
            NOIR_ANCHOR.hooked = false
            NOIR_ANCHOR.release()
            env.NoirBhop = nil
        end,
    }
end)
-- ===== end of Noir Input =====

-- ===== Noir Vision: anti flash and anti smoke =====
task.spawn(function()
    -- Stop: getgenv().NoirVision.unload()
    local ReplicatedStorage = game:GetService("ReplicatedStorage") -- OK
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env.NoirVision then env.NoirVision.unload() end

    local restore = {}
    local function replace(moduleName, key, flag, blocked)
        local ok, module = pcall(function()
            return require(ReplicatedStorage.Components.Common.VFXLibary[moduleName]) -- OK: "VFXLibary" is the game's spelling
        end)
        if not ok or type(module) ~= "table" or type(module[key]) ~= "function" or table.isfrozen(module) then
            warn("[NoirVision] cannot patch", moduleName, module)
            return nil
        end
        local original = module[key]
        local function replacement(...)
            if NOIR_FLAGS[flag] then return blocked end
            return original(...)
        end
        module[key] = replacement
        table.insert(restore, function()
            if module[key] == replacement then module[key] = original end
        end)
        return module
    end

    replace("FlashEffect", "Flash", "noflash", false)

    -- anti smoke from shitaro: hooks Create itself, so references the game already holds are blocked too
    local found, smoke = pcall(function()
        return require(ReplicatedStorage.Components.Common.VFXLibary.CreateVoxelSmoke) -- OK: path used by shitaro
    end)
    local revert = found and noirHook(smoke, "Create", function(original, ...)
        if NOIR_FLAGS.nosmoke then return nil end
        return original(...)
    end)
    if not revert then
        warn("[NoirVision] cannot patch CreateVoxelSmoke:", smoke)
    else
        table.insert(restore, revert)
        NOIR_HOOKS.nosmoke = function(value)
            if value and type(smoke.DestroyAll) == "function" then
                pcall(smoke.DestroyAll) -- clear smokes that are already up
            end
        end
        table.insert(restore, function() NOIR_HOOKS.nosmoke = nil end)
    end

    env.NoirVision = {
        unload = function()
            for _, undo in restore do undo() end
            env.NoirVision = nil
        end,
    }
end)
-- ===== end of Noir Vision =====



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

local HITBOXES = {
	{ "head", { "Head" } },
	{ "chest", { "UpperTorso" } },
	{ "stomach", { "LowerTorso" } },
	{ "arms", { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" } },
	{ "legs", { "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" } },
}

-- DamagePerPart is keyed by these groups, not by part names
local DAMAGE_KEY = {
	Head = "Head", UpperTorso = "Torso", LowerTorso = "Torso", HumanoidRootPart = "Torso",
	LeftUpperArm = "Arms", RightUpperArm = "Arms", LeftLowerArm = "Arms", RightLowerArm = "Arms",
	LeftHand = "Arms", RightHand = "Arms",
	LeftUpperLeg = "Legs", RightUpperLeg = "Legs", LeftLowerLeg = "Legs", RightLowerLeg = "Legs",
	LeftFoot = "Legs", RightFoot = "Legs",
}

-- armor points and helmet; the "Armor" attribute is a number or a JSON string { Health, Type, Helmet }
local function armorOf(owner: any, enemy: any): (number, boolean)
	local raw = owner:GetAttribute("Armor")
	local helmet = (owner:GetAttribute("Helmet") or owner:GetAttribute("HasHelmet")) == true
	local points = tonumber(raw) or 0
	if type(raw) == "string" and not tonumber(raw) then
		local good, data = pcall(function() return game:GetService("HttpService"):JSONDecode(raw) end) -- OK
		if good and type(data) == "table" then
			points = tonumber(data.Health) or 0
			helmet = helmet or data.Helmet == true
				or string.find(string.lower(tostring(data.Type or "")), "helmet", 1, true) ~= nil
		end
	end
	if points <= 0 then
		points = tonumber(enemy:GetAttribute("Armor")) or 0
	end
	return points, helmet
end

-- estimated damage of one hit against the wanted minimum (formula as in shitaro)
local function dealsEnough(props: any, enemy: any, partName: string, distance: number, wallbang: boolean): boolean
	local wanted = wallbang and SETTINGS.wallMinDamage or SETTINGS.minDamage
	if wanted <= 0 then
		return true
	end
	local perPart = props and props.DamagePerPart -- VERIFY: print(weapon.Properties.DamagePerPart)
	local base = type(perPart) == "table" and tonumber(perPart[DAMAGE_KEY[partName] or partName])
	if not base then
		return true -- unknown weapon data: do not block the shot
	end
	local owner = game:GetService("Players"):GetPlayerFromCharacter(enemy) or enemy
	local damage = base * (tonumber(props.RangeModifier) or 1) ^ (distance / 100)
	if wallbang then
		damage *= tonumber(props.WallbangMultiplier) or 1
	end
	local armor, helmet = armorOf(owner, enemy)
	if armor > 0 and (partName ~= "Head" or helmet) then
		local reduced = damage * math.clamp(tonumber(props.ArmorPenetration) or 1, 0, 1)
		if (damage - reduced) * 0.5 > armor then
			reduced = damage - armor * 2
		end
		damage = reduced
	end
	local health = tonumber(owner:GetAttribute("Health")) or tonumber(enemy:GetAttribute("Health")) or 100
	return damage >= math.min(wanted, health)
end

-- first point of the enemy a bullet can reach: chosen bone first, then the rest
local function reachablePoint(enemy: any, main: BasePart, origin: Vector3, range: number, penetration: number, props: any): Vector3?
	local function isEnemyNode(node) return node == enemy end
	local function try(point: Vector3, part: BasePart): Vector3?
		local offset = point - origin
		if offset.Magnitude <= 0.1 or offset.Magnitude > range then
			return nil
		end
		local reached, wallbang = true, false
		if SETTINGS.visibleOnly then
			local _
			reached, _, wallbang = noirPierce(origin, offset, sightParams, isEnemyNode, penetration)
		end
		if reached and dealsEnough(props, enemy, part.Name, offset.Magnitude, wallbang == true) then
			return offset.Unit
		end
		return nil
	end

	local direction = try(main.Position, main)
	if direction or not SETTINGS.multipoint then
		return direction
	end
	local parts = { main }
	for _, group in HITBOXES do
		if SETTINGS[group[1]] then
			for _, name in group[2] do
				local part = enemy:FindFirstChild(name)
				if part and part ~= main and part:IsA("BasePart") then
					table.insert(parts, part)
				end
			end
		end
	end
	for _, part in parts do
		local center = part.Position
		if part ~= main then
			direction = try(center, part)
			if direction then return direction end
		end
		-- edges as seen from the shooter: left, right, top
		local side = (center - origin):Cross(Vector3.yAxis)
		if side.Magnitude > 1e-3 then
			side = side.Unit * (math.min(part.Size.X, part.Size.Z) / 2 * SETTINGS.pointScale)
			local top = Vector3.yAxis * (part.Size.Y / 2 * SETTINGS.pointScale)
			direction = try(center + side, part) or try(center - side, part) or try(center + top, part)
			if direction then return direction end
		end
	end
	return nil
end

local function directionToEnemy(origin: Vector3, look: Vector3, range: number, penetration: number, props: any): Vector3?
	sightParams.FilterDescendantsInstances = game_.rayIgnore()
	local maxAngle = math.rad(SETTINGS.maxAngle)
	local candidates = {}
	for _, enemy in listEnemies() do
		local part = enemy:FindFirstChild(SETTINGS.aimPart) or enemy.PrimaryPart
		if part and part:IsA("BasePart") then
			local offset = part.Position - origin
			local angle = look:Angle(offset)
			-- slack so an edge point of a far away part is not skipped
			if angle < maxAngle and offset.Magnitude <= range + 5 then
				local score = angle -- lower wins
				if SETTINGS.target == "distance" then
					score = offset.Magnitude
				elseif SETTINGS.target == "health" then
					score = tonumber(enemy:GetAttribute("Health")) or math.huge -- VERIFY: print(enemy:GetAttributes())
					score = math.min(score, 1e6) + angle * 0.01
				end
				table.insert(candidates, { enemy = enemy, part = part, score = score })
			end
		end
	end
	-- best first, stop at the first one a bullet reaches: no rays wasted on the rest
	table.sort(candidates, function(x, y) return x.score < y.score end)
	for _, item in candidates do
		local direction = reachablePoint(item.enemy, item.part, origin, range, penetration, props)
		if direction then
			return direction
		end
	end
	return nil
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
local shot = { weapon = nil :: any, sequence = nil :: number?, aim = nil :: Vector3?, offset = Vector3.zero }

local function redirectBullet(bullet: any, predicted: any): any
	if not NOIR_FLAGS.silent then
		shot.aim = nil
		return predicted
	end
	local camera = workspace.CurrentCamera
	local weapon = bullet.Weapon
	local look = camera.CFrame.LookVector
	local origin = if predicted then predicted.Origin else camera.CFrame.Position
	shot.offset = camera.CFrame:PointToObjectSpace(origin)
	local spread = if predicted then lookFrame(look):VectorToObjectSpace(predicted.Direction) else nil

	if shot.weapon ~= weapon or shot.sequence ~= weapon.ShotSeq then
		shot.weapon, shot.sequence = weapon, weapon.ShotSeq
		local wanted = directionToEnemy(origin, look, bullet.Properties.Range or 500,
			tonumber(bullet.Properties.Penetration) or 0, bullet.Properties)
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
	local packet = originalCreate(bullet, aimingOptions, isAiming, if ok then redirected else predicted)
	if globals.NoirThird then pcall(globals.NoirThird.shot, packet) end
	return packet
end

local function sendShot(message: any): any
	local weapon = shot.weapon
	if shot.aim and weapon and message.AimDirection and message.Identifier == weapon.Identifier then
		if message.Seq == shot.sequence then
			message.AimDirection = shot.aim
		end
	end
	if globals.NoirVisuals then pcall(globals.NoirVisuals.tracer, message.AimDirection) end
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
		if globals.NoirAutoShoot then
			globals.NoirAutoShoot.unload()
		end
		if globals.NoirObjective then globals.NoirObjective.unload() end
		if globals.NoirExtras then globals.NoirExtras.unload() end
		if globals.NoirVisuals then globals.NoirVisuals.unload() end
		if globals.NoirGrenades then globals.NoirGrenades.unload() end
		if globals.NoirThird then globals.NoirThird.unload() end
		globals.bloxStrikeSilentAim = nil
	end,
}

notify("YS HUB - BLOXSTRIKE", "Loaded. Insert (or the N button) opens the menu. Silent aim by Yamis_Scripts on rscripts.net")

-- ===== Noir Auto Shoot: fires as soon as silent aim has a target =====
do
    -- Stop: getgenv().NoirAutoShoot.unload()
    local CONFIG = NOIR_CFG.autoshoot

    if globals.NoirAutoShoot then globals.NoirAutoShoot.unload() end

    local RunService = game:GetService("RunService") -- OK
    local ok, inventory = pcall(require, ReplicatedStorage.Controllers.InventoryController) -- OK
    if ok and type(inventory.peekCurrentEquippedForMovement) == "function" then
        local nextScan = 0

        local function step()
            if not (NOIR_FLAGS.autoshoot and NOIR_FLAGS.silent) then return end
            local now = os.clock()
            if now < nextScan or now < NOIR_WALL.nextShot then return end
            nextScan = now + CONFIG.scanInterval

            local camera = workspace.CurrentCamera
            local weapon = inventory.peekCurrentEquippedForMovement()
            if not camera or localPlayer:GetAttribute("Dead") == true then return end
            if not weapon or weapon.IsDestroyed or type(weapon.shoot) ~= "function" then return end
            if weapon.IsReloading or weapon.IsAdjustingSuppressor then return end
            if type(weapon.Rounds) ~= "number" or weapon.Rounds <= 0 then return end

            local props = weapon.Properties or {}
            local target = directionToEnemy(camera.CFrame:PointToWorldSpace(shot.offset), camera.CFrame.LookVector,
                props.Range or 500, tonumber(props.Penetration) or 0, props)
            if not target then return end

            if NOIR_FLAGS.autoscope and props.HasScope and not weapon.IsAiming and type(weapon.scope) == "function" then
                NOIR_WALL.nextShot = now + 0.25 -- let the scope settle, then shoot
                weapon:scope(true) -- OK: used by shitaro
                return
            end

            NOIR_WALL.nextShot = now + CONFIG.interval
            weapon:shoot() -- VERIFY: watch your ammo counter drop
        end

        local connection = RunService.Heartbeat:Connect(function()
            local good, err = pcall(step)
            if not good then
                nextScan = os.clock() + 1
                warn("[NoirAutoShoot]", err)
            end
        end)

        globals.NoirAutoShoot = {
            unload = function()
                connection:Disconnect()
                globals.NoirAutoShoot = nil
            end,
        }
    else
        warn("[NoirAutoShoot] inventory not found:", inventory)
    end
end
-- ===== end of Noir Auto Shoot =====

-- ===== Noir Reload: auto reload =====
do
    -- Stop: getgenv().NoirReload.unload()
    local CONFIG = NOIR_CFG.reload

    if globals.NoirReload then globals.NoirReload.unload() end

    local RunService = game:GetService("RunService") -- OK
    local ok, inventory, Weapon = pcall(function()
        return require(ReplicatedStorage.Controllers.InventoryController), -- OK
            require(ReplicatedStorage.Components.Weapon)                   -- OK: used by shitaro
    end)

    if ok and type(Weapon.reload) == "function" then
        local nextReload = 0
        local connection = RunService.Heartbeat:Connect(function()
            local now = os.clock()
            if not NOIR_FLAGS.reload or now < nextReload then return end
            local good, err = pcall(function()
                local weapon = inventory.peekCurrentEquippedForMovement()
                if not weapon or weapon.IsDestroyed or weapon.IsReloading or type(weapon.reload) ~= "function" then return end
                local props = weapon.Properties
                if not props or props.Class ~= "Weapon" then return end
                if type(weapon.Rounds) ~= "number" or weapon.Rounds >= CONFIG.minRounds then return end
                if (tonumber(weapon.Capacity) or 0) <= 0 and workspace:GetAttribute("Gamemode") ~= "Deathmatch" then return end
                nextReload = now + CONFIG.cooldown
                weapon:reload()
            end)
            if not good then
                nextReload = now + 1
                warn("[NoirReload]", err)
            end
        end)

        globals.NoirReload = {
            unload = function()
                connection:Disconnect()
                globals.NoirReload = nil
            end,
        }
    else
        warn("[NoirReload] weapon module not found or frozen:", inventory)
    end
end
-- ===== end of Noir Reload =====

-- ===== Noir Objective: auto plant + auto defuse (logic from shitaro) =====
do
    -- Stop: getgenv().NoirObjective.unload()
    if globals.NoirObjective then globals.NoirObjective.unload() end

    local RunService = game:GetService("RunService")               -- OK
    local CollectionService = game:GetService("CollectionService") -- OK

    local function optional(getter)
        local ok, value = pcall(getter)
        return ok and value or nil
    end
    local inventory = optional(function() return require(ReplicatedStorage.Controllers.InventoryController) end)
    local kinematics = optional(function() return require(ReplicatedStorage.MovementV2.RuntimeKinematics) end)
    local defuseUi = optional(function()
        return require(ReplicatedStorage.Interface.Screens.Gameplay.Middle.DefuseBomb)
    end)
    local C4 = game_.remotes.C4
    local canDefuse = C4 and C4.StartDefuse and C4.CancelDefuse and C4.Defused
    if not canDefuse then warn("[NoirObjective] C4 remotes not found, auto defuse is off") end

    -- keep the session counter in step with the game's own defuse UI
    local getups = getupvalues or debug and debug.getupvalues
    local setup = setupvalue or debug and debug.setupvalue
    local startDefuse = type(defuseUi) == "table" and rawget(defuseUi, "StartDefuse") or nil
    local slot, session = nil, 0
    if type(startDefuse) == "function" and getups then
        local ok, values = pcall(getups, startDefuse)
        if ok and type(values) == "table" then
            local count = 0
            for index, value in values do
                if type(value) == "number" then slot, count = index, count + 1 end
            end
            if count ~= 1 then slot = nil end
        end
    end
    local function nextSession()
        if slot then
            local ok, values = pcall(getups, startDefuse)
            local value = ok and values[slot]
            if type(value) == "number" and value > session then session = math.floor(value) end
        end
        session = session % 4294967295 + 1
        if slot and setup then pcall(setup, startDefuse, slot, session) end
        return session
    end

    local function equipped()
        if not inventory or type(inventory.peekCurrentEquippedForMovement) ~= "function" then return nil end
        local weapon = inventory.peekCurrentEquippedForMovement()
        if weapon and not weapon.IsDestroyed then return weapon end
        return nil
    end

    local function myCharacter()
        local char = localPlayer.Character
        if char and char.PrimaryPart and isAlive(char) then return char end
        return nil
    end

    -- plant
    local floor = RaycastParams.new()
    floor.FilterType = Enum.RaycastFilterType.Exclude
    floor.IgnoreWater = true

    local function plant()
        local weapon = equipped()
        local props = weapon and weapon.Properties
        if not props or props.Class ~= "C4" or type(weapon.shoot) ~= "function" then return end
        local char = myCharacter()
        if not char or weapon.IsPlanting or tick() - (weapon.PlantStartedTick or 0) < 0.55 then return end
        if kinematics and type(kinematics.isOnGround) == "function" and not kinematics.isOnGround(char) then return end

        local ignore = { char, workspace.CurrentCamera, workspace:FindFirstChild("Debris"), workspace:FindFirstChild("Characters") }
        for _, player in Players:GetPlayers() do
            if player.Character then table.insert(ignore, player.Character) end
        end
        local list = {}
        for _, item in ignore do table.insert(list, item) end -- drops holes left by nil entries
        floor.FilterDescendantsInstances = list

        local hit = workspace:Raycast(char.PrimaryPart.Position, Vector3.new(0, -5, 0), floor)
        if hit and hit.Instance:HasTag("PlantArea") and hit.Instance:GetAttribute("Site") ~= nil then
            weapon:shoot()
        end
    end

    -- defuse: IDLE -> AIM (stop, look at bomb) -> SENT (wait for server) -> HELD (wait the timer)
    local IDLE, AIM, SENT, HELD = 0, 1, 2, 3
    local phase, bomb = IDLE, nil
    local since, sentAt, sentServer, heldAt, doneAt, total = 0, 0, 0, 0, 0, 10
    local retry, fails, failSpot, yielded = 0, 0, nil, false

    local function stop(cancel)
        if phase == IDLE and not NOIR_ANCHOR.on then return end
        local was = phase
        phase, bomb = IDLE, nil
        NOIR_ANCHOR.release()
        if was ~= SENT and was ~= HELD then return end
        localPlayer:SetAttribute("IsLocallyDefusingBomb", nil)
        if cancel then pcall(C4.CancelDefuse.Send, { SessionId = session }) end
    end

    local function fail(now, position)
        fails += 1
        failSpot = position
        retry = now + (fails >= 2 and 1.5 or 0.6)
    end

    local function send(now)
        phase, sentAt, sentServer = SENT, now, workspace:GetServerTimeNow()
        total = localPlayer:GetAttribute("HasDefuseKit") == true and 5 or 10
        localPlayer:SetAttribute("IsLocallyDefusingBomb", true)
        if not pcall(C4.StartDefuse.Send, { SessionId = nextSession() }) then
            stop(false)
            retry = now + 0.5
        end
    end

    local function findBomb()
        for _, obj in CollectionService:GetTagged("Bomb") do
            if obj:IsDescendantOf(workspace) and obj:GetAttribute("BombPlanted") ~= nil
                and obj:GetAttribute("Defused") ~= true
                and obj:GetAttribute("Exploded") ~= true
                and obj:GetAttribute("Exploding") ~= true then
                return obj
            end
        end
        return nil
    end

    local function otherDefuser()
        for _, player in Players:GetPlayers() do
            if player ~= localPlayer and player:GetAttribute("IsDefusingBomb") == true then return true end
        end
        return false
    end

    local function defuse()
        local now = os.clock()
        local char = myCharacter()
        local planted = findBomb()
        local part = planted and planted.PrimaryPart
        if not char or not part or localPlayer:GetAttribute("Team") ~= "Counter-Terrorists" then
            stop(part ~= nil)
            fails, failSpot, yielded = 0, nil, false
            return
        end
        if NOIR_ANCHOR.broke then -- you moved: let go
            stop(true)
            yielded = true
            return
        end
        if phase ~= IDLE and bomb ~= planted then stop(true) return end

        local position = char.PrimaryPart.Position
        local distance = (position - part.Position).Magnitude
        local defusing = localPlayer:GetAttribute("IsDefusingBomb") == true
        local taken = otherDefuser()
        if failSpot and (position - failSpot).Magnitude > 0.75 then fails, failSpot = 0, nil end

        if phase <= AIM then
            if defusing or taken or localPlayer:GetAttribute("IsLocallyDefusingBomb") == true
                or planted:GetAttribute("IsGettingDefused") == true then
                stop(false)
                retry = math.max(retry, now + 0.5)
                return
            end
        elseif taken and not defusing then
            stop(true)
            retry = now + 0.5
            return
        end

        if yielded then
            if distance <= 5.5 and now - NOIR_ANCHOR.inputAt < 0.5 then return end
            yielded = false
        end

        if phase == IDLE then
            if distance > 5 or now < retry or fails >= 3 then return end
            phase, since, bomb = AIM, now, planted
            NOIR_ANCHOR.engage(part.Position)
            if not NOIR_ANCHOR.hooked then send(now) end
            return
        end
        NOIR_ANCHOR.engage(part.Position)

        if phase == AIM then
            local stopped = NOIR_ANCHOR.still >= 6 or (NOIR_ANCHOR.ground and now - since > 0.75)
            if distance > 5.25 or (stopped and distance > 5) then stop(false) return end
            if now - since > 2 then
                stop(false)
                fail(now, position)
                return
            end
            if stopped and NOIR_ANCHOR.samples >= 10 then send(now) end
            return
        end

        if phase == SENT then
            if not defusing then
                local ping = math.clamp((tonumber(localPlayer:GetAttribute("Ping")) or 150) / 1000, 0, 1)
                if now - sentAt > 1 + ping * 2 then
                    stop(true)
                    fail(now, position)
                end
                return
            end
            phase, heldAt, doneAt = HELD, now, 0
        end

        if not defusing then
            stop(false)
            fail(now, position)
            return
        end
        local started = localPlayer:GetAttribute("DefuseStartTime")
        local server = workspace:GetServerTimeNow()
        local elapsed = now - heldAt
        if type(started) == "number" and started >= sentServer - 1 and started <= server then
            elapsed = server - started
        end
        if elapsed >= total + 0.05 and (doneAt == 0 or now - doneAt >= 0.5) then
            doneAt = now
            pcall(C4.Defused.Send)
        end
    end

    local nextWarn = 0
    local function guard(fn)
        local ok, err = pcall(fn)
        if not ok and os.clock() >= nextWarn then
            nextWarn = os.clock() + 2
            warn("[NoirObjective]", err)
        end
    end

    local heartbeat = RunService.Heartbeat:Connect(function()
        if NOIR_FLAGS.autoplant then guard(plant) end
        if not canDefuse then return end
        if NOIR_FLAGS.autodefuse then
            guard(defuse)
        else
            guard(function() stop(true) end)
        end
    end)
    local respawn = localPlayer.CharacterAdded:Connect(function()
        stop(true)
        retry, fails, failSpot, yielded = 0, 0, nil, false
    end)

    globals.NoirObjective = {
        unload = function()
            heartbeat:Disconnect()
            respawn:Disconnect()
            pcall(stop, true)
            globals.NoirObjective = nil
        end,
    }
end
-- ===== end of Noir Objective =====

-- ===== Noir Extras: no recoil, no spread, fov, world, fov circle, auto buy =====
do
    -- Stop: getgenv().NoirExtras.unload()
    if globals.NoirExtras then globals.NoirExtras.unload() end

    local RunService = game:GetService("RunService") -- OK
    local Lighting = game:GetService("Lighting")     -- OK

    local function optional(getter)
        local ok, value = pcall(getter)
        return ok and value or nil
    end
    local cameraController = optional(function() return require(ReplicatedStorage.Controllers.CameraController) end)
    local constants = optional(function() return require(ReplicatedStorage.Database.Custom.Constants) end)
    local inventory = optional(function() return require(ReplicatedStorage.Controllers.InventoryController) end)
    local buyMenu = optional(function()
        return require(ReplicatedStorage.Interface.Screens.Gameplay.Middle.BuyMenu)
    end)
    local inBuyArea = optional(function()
        return require(ReplicatedStorage.Database.Components.Common.IsInBuyArea)
    end)

    local undo = {}
    local function hook(module, key, handler)
        local revert = noirHook(module, key, handler)
        if revert then table.insert(undo, revert) else warn("[NoirExtras] cannot hook", key) end
    end

    -- weapon: recoil and spread (module names used by shitaro)
    local function muted(original, ...)
        if NOIR_FLAGS.norecoil then return nil end
        return original(...)
    end
    hook(cameraController, "setWeaponRecoil", muted)
    hook(cameraController, "weaponKick", muted)
    hook(game_.bullet, "getTrueSpread", function(original, ...)
        if NOIR_FLAGS.nospread then return 0 end
        return original(...)
    end)

    -- camera fov: only the normal view is replaced, scope zoom stays as is
    local DEFAULT_FOV = tonumber(type(constants) == "table" and constants.DEFAULT_CAMERA_FOV) or 70
    local appliedFov = nil
    hook(cameraController, "updateCameraFOV", function(original, fov, ...)
        if NOIR_FLAGS.fov and (tonumber(fov) or DEFAULT_FOV) >= DEFAULT_FOV then fov = NOIR_CFG.world.fov end
        return original(fov, ...)
    end)
    local function syncFov()
        local wanted = NOIR_FLAGS.fov and NOIR_CFG.world.fov or nil
        if wanted == appliedFov then return end
        appliedFov = wanted
        if cameraController and type(cameraController.updateCameraFOV) == "function" then
            pcall(cameraController.updateCameraFOV, wanted or DEFAULT_FOV)
        end
    end

    -- world: remember what we overwrite, put it back when the toggle goes off
    local saved = {} -- flag -> instance -> property -> original
    local function force(flag, object, property, value)
        local objects = saved[flag] or {}
        saved[flag] = objects
        local props = objects[object] or {}
        objects[object] = props
        if props[property] == nil then props[property] = object[property] end
        object[property] = value
    end
    local function release(flag)
        local objects = saved[flag]
        if not objects then return end
        saved[flag] = nil
        for object, props in objects do
            for property, value in props do
                pcall(function() object[property] = value end)
            end
        end
    end
    local function world()
        if NOIR_FLAGS.fullbright then
            force("fullbright", Lighting, "Ambient", Color3.new(1, 1, 1))
            force("fullbright", Lighting, "OutdoorAmbient", Color3.new(1, 1, 1))
            force("fullbright", Lighting, "Brightness", 2)
            force("fullbright", Lighting, "GlobalShadows", false)
        else
            release("fullbright")
        end
        if NOIR_FLAGS.nofog then
            force("nofog", Lighting, "FogEnd", 1e6)
            local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
            if atmosphere then force("nofog", atmosphere, "Density", 0) end
        else
            release("nofog")
        end
        if NOIR_FLAGS.time then
            force("time", Lighting, "ClockTime", NOIR_CFG.world.hour)
        else
            release("time")
        end
    end

    -- fov circle for silent aim
    local gui = Instance.new("ScreenGui")
    gui.Name = "NoirFov"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 998
    local parented = pcall(function()
        gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") -- VERIFY: gethui
    end)
    if not parented then gui.Parent = localPlayer:WaitForChild("PlayerGui") end
    local circle = Instance.new("Frame")
    circle.AnchorPoint = Vector2.new(0.5, 0.5)
    circle.Position = UDim2.fromScale(0.5, 0.5)
    circle.BackgroundTransparency = 1
    circle.Visible = false
    circle.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = circle
    local ring = Instance.new("UIStroke")
    ring.Thickness = 1
    ring.Parent = circle

    local function drawCircle()
        local camera = workspace.CurrentCamera
        local angle = SETTINGS.maxAngle
        local half = camera and math.rad(camera.FieldOfView / 2)
        -- past ~80 degrees the ring is bigger than any screen
        if not NOIR_FLAGS.fovcircle or not camera or angle >= 80 then
            circle.Visible = false
            return
        end
        local radius = math.tan(math.rad(angle)) / math.tan(half) * camera.ViewportSize.Y / 2
        circle.Size = UDim2.fromOffset(radius * 2, radius * 2)
        ring.Color = NOIR_CFG.aim.circleColor
        circle.Visible = true
    end

    -- auto buy (buy calls from shitaro)
    local GROUPS = { -- same slot for different teams
        { "AK-47", "M4A1-S", "M4A4" }, { "Galil AR", "FAMAS" }, { "SG 553", "AUG" }, { "MAC-10", "MP9" },
        { "Sawed-Off", "MAG-7" }, { "Glock-18", "USP-S", "P2000" }, { "Tec-9", "Five-SeveN" },
        { "Molotov", "Incendiary Grenade" },
    }
    local canBuy = buyMenu and type(buyMenu.purchase) == "function" and type(inBuyArea) == "function"
        and inventory and type(inventory.GetEquippedInventoryItem) == "function"

    local function alternatives(name)
        for _, group in GROUPS do
            if table.find(group, name) then return group end
        end
        return { name }
    end
    local function loadout()
        local found = {}
        local function add(path)
            local good, item = pcall(inventory.GetEquippedInventoryItem, localPlayer, path)
            if good and item and type(item.Name) == "string" then found[item.Name] = path end
        end
        for _, group in { "Pistols", "Mid Tier", "Rifles", "Grenades" } do
            for index = 1, 8 do add(string.format("Loadout.%s.Options.%d", group, index)) end
        end
        add("Equipped.Equipped Zeus x27")
        return found
    end
    local function owned()
        local have = {}
        if type(inventory.getCurrentInventory) ~= "function" then return have end
        local good, current = pcall(inventory.getCurrentInventory)
        if not good or type(current) ~= "table" then return have end
        for _, slot in current do
            local items = type(slot) == "table" and slot._items
            if type(items) == "table" then
                for _, item in items do
                    if type(item) == "table" and item.IsDestroyed ~= true and type(item.Name) == "string" then
                        have[item.Name] = true
                    end
                end
            end
        end
        return have
    end
    local function shoppingList()
        local buy, wanted = NOIR_CFG.buy, {}
        local function want(name) if name ~= "none" then table.insert(wanted, name) end end
        want(buy.primary)
        want(buy.secondary)
        if buy.zeus then want("Zeus x27") end
        if buy.he then want("HE Grenade") end
        if buy.flash then want("Flashbang") end
        if buy.smoke then want("Smoke Grenade") end
        if buy.molotov then want("Molotov") end

        local available, have, queue = loadout(), owned(), {}
        for _, name in wanted do
            local pick, already = nil, false
            for _, option in alternatives(name) do
                if have[option] then already = true end
                if available[option] and (not pick or option == name) then pick = option end
            end
            if pick and not already then table.insert(queue, { name = pick, path = available[pick] }) end
        end
        return queue
    end

    local queue, wasOpen, nextBuy = {}, false, 0
    local function buyWindow()
        local mode = workspace:GetAttribute("Gamemode")
        if mode ~= "Bomb Defusal" and mode ~= "Hostage Rescue" then return false end
        if not PLAYING_TEAMS[localPlayer:GetAttribute("Team")] or localPlayer:GetAttribute("Dead") == true then return false end
        if localPlayer:GetAttribute("BuyMenu") ~= true and workspace:GetAttribute("GameState") ~= "Buy Period" then
            return false
        end
        local good, inside = pcall(inBuyArea, localPlayer)
        return good and inside == true
    end
    local function autobuy()
        local isOpen = buyWindow()
        local now = os.clock()
        if isOpen and not wasOpen then
            queue, nextBuy = nil, now + 0.6 -- let the inventory arrive first
        end
        wasOpen = isOpen
        if not isOpen or now < nextBuy then return end
        nextBuy = now + 0.4
        queue = queue or shoppingList()
        local item = table.remove(queue, 1)
        if item then pcall(buyMenu.purchase, item.name, item.path, false) end
    end

    local nextWarn = 0
    local function guard(fn)
        local ok, err = pcall(fn)
        if not ok and os.clock() >= nextWarn then
            nextWarn = os.clock() + 2
            warn("[NoirExtras]", err)
        end
    end
    local render = RunService.RenderStepped:Connect(function()
        guard(syncFov)
        guard(world)
        guard(drawCircle)
    end)
    local heartbeat = RunService.Heartbeat:Connect(function()
        if not NOIR_FLAGS.autobuy then
            wasOpen = false
            return
        end
        if canBuy then guard(autobuy) end
    end)

    globals.NoirExtras = {
        unload = function()
            render:Disconnect()
            heartbeat:Disconnect()
            for _, name in { "fullbright", "nofog", "time" } do release(name) end
            for _, revert in undo do pcall(revert) end
            if appliedFov and cameraController then pcall(cameraController.updateCameraFOV, DEFAULT_FOV) end
            gui:Destroy()
            globals.NoirExtras = nil
        end,
    }
end
-- ===== end of Noir Extras =====

-- ===== Noir Skins: knife, gloves and gun skins per team, client side only =====
do
    -- Stop: getgenv().NoirSkins.unload()
    if globals.NoirSkins then globals.NoirSkins.unload() end

    local RunService = game:GetService("RunService") -- OK
    local function newSet()
        return {
            knife = { name = "Stock", skin = "Stock", wear = 0, stat = false, tag = "" },
            glove = { name = "Stock", skin = "Stock", wear = 0 },
            guns = {}, -- weapon name -> { skin, wear, stat, tag }
        }
    end
    local config = { t = newSet(), ct = newSet() }

    local SLOTS = { -- inventory id or stock name -> side, kind
        ["T Knife"] = { "t", "knife" }, ["CT Knife"] = { "ct", "knife" },
        ["T Glove"] = { "t", "glove" }, ["CT Glove"] = { "ct", "glove" },
    }
    local function mySide()
        return localPlayer:GetAttribute("Team") == "Terrorists" and "t" or "ct"
    end
    local function orKeep(value, fallback)
        return value ~= "Stock" and value or fallback
    end

    -- which model and skin should be drawn instead of (name, skin)
    local function pick(name, skin)
        local slot = SLOTS[name]
        if slot then
            local item = config[slot[1]][slot[2]]
            if item.name ~= "Stock" then return item.name, orKeep(item.skin, skin) end
            return name, skin
        end
        local set = config[mySide()]
        if name == set.knife.name then return name, orKeep(set.knife.skin, skin) end
        if name == set.glove.name then return name, orKeep(set.glove.skin, skin) end
        local gun = set.guns[name]
        if gun then return name, orKeep(gun.skin, skin) end
        return name, skin
    end

    local restore = {}
    local stats = { hooks = 0, calls = 0, swapped = "-", inventory = "waiting" }
    local ok, skins = pcall(require, ReplicatedStorage.Database.Components.Libraries.Skins) -- OK: used by shitaro
    if ok and type(skins) == "table" and not table.isfrozen(skins) then
        for _, key in { "GetCameraModel", "GetCharacterModel", "GetWorldModel", "GetBaseWeaponModel",
            "GetMagazine", "GetItemIconImage", "GetSkinInformation", "GetGloves" } do
            local original = skins[key]
            if type(original) == "function" then
                local function replacement(name, skin, ...)
                    stats.calls += 1
                    if NOIR_FLAGS.skins then
                        local newName, newSkin = pick(name, skin)
                        if newName ~= name or newSkin ~= skin then
                            stats.swapped = tostring(newName) .. " / " .. tostring(newSkin)
                        end
                        return original(newName, newSkin, ...)
                    end
                    return original(name, skin, ...)
                end
                skins[key] = replacement
                stats.hooks += 1
                table.insert(restore, function()
                    if skins[key] == replacement then skins[key] = original end
                end)
            end
        end
    else
        warn("[NoirSkins] skin library not found or frozen:", skins)
    end

    -- the three things shitaro patches besides the model getters
    local revision = 0 -- bumps on every apply so cached viewmodels are rebuilt
    local extra = { cache = "no", props = "no", info = "no" }

    local function hookModule(label, getModule, handler) -- module that returns a function
        local good, target = pcall(getModule)
        if not good or type(target) ~= "function" or type(hookfunction) ~= "function" then return end
        local original
        local function wrapped(...) return handler(original, ...) end
        local hooked, old = pcall(hookfunction, target,
            type(newcclosure) == "function" and newcclosure(wrapped) or wrapped) -- VERIFY: print(type(hookfunction))
        if not hooked or type(old) ~= "function" then return end
        original = old
        extra[label] = "ok"
        table.insert(restore, function()
            if type(restorefunction) == "function" then pcall(restorefunction, target)
            else pcall(hookfunction, target, original) end
        end)
    end

    -- a new knife model needs its own properties and animations
    hookModule("props", function()
        return require(ReplicatedStorage.Components.Common.GetWeaponProperties) -- OK: used by shitaro
    end, function(original, name, ...)
        local slot = SLOTS[name]
        if NOIR_FLAGS.skins and slot and slot[2] == "knife" then
            local item = config[slot[1]].knife
            if item.name ~= "Stock" then return original(item.name, ...) end
        end
        return original(name, ...)
    end)

    hookModule("info", function()
        return require(ReplicatedStorage.Components.Common.GetResolvedSkinInformation) -- OK: used by shitaro
    end, function(original, entry, ...)
        if NOIR_FLAGS.skins and type(entry) == "table" then
            local slot = SLOTS[(string.gsub(tostring(entry._id), "_Stock$", ""))]
            local item = slot and config[slot[1]][slot[2]]
            if item and item.name ~= "Stock" then
                local copy = table.clone(entry)
                copy.Name, copy.Skin, copy.Float = item.name, orKeep(item.skin, entry.Skin), item.wear
                return original(copy, ...)
            end
        end
        return original(entry, ...)
    end)

    -- the game reuses stashed viewmodels by a key: make the key include our skin
    local good, err = pcall(function()
        local viewmodel = require(ReplicatedStorage.Classes.WeaponComponent.Classes.Viewmodel) -- OK
        local getter = getupvalues or debug.getupvalues
        local setter = setupvalue or debug.setupvalue
        local wrapper, carry = nil, nil
        for _, method in { "claim", "new" } do
            local fn = rawget(viewmodel, method)
            if type(fn) ~= "function" then continue end
            for index, value in getter(fn) do
                if type(value) ~= "function" or debug.info(value, "n") ~= "getCarryOverKey" then continue end
                carry = carry or value
                wrapper = wrapper or function(first, second, ...)
                    local key = carry(first, second, ...)
                    if type(key) == "string" and NOIR_FLAGS.skins then
                        local weapon = type(first) == "table" and first.ViewmodelCameraWeapon or second
                        local name, skin = pick(weapon, "Stock")
                        return key .. "|noir" .. revision .. "/" .. tostring(name) .. "/" .. tostring(skin)
                    end
                    return key
                end
                setter(fn, index, wrapper)
                extra.cache = "ok"
                table.insert(restore, function() pcall(setter, fn, index, value) end)
            end
        end
    end)
    if not good then warn("[NoirSkins] viewmodel cache:", err) end

    -- wear, StatTrak and name tag live in the inventory entries
    local originals = setmetatable({}, { __mode = "k" })
    local function inventory()
        local data = require(ReplicatedStorage.Controllers.DataController) -- OK: used by shitaro
        local upvalues = getupvalues or debug.getupvalues -- VERIFY: print(type(upvalues))
        local store = upvalues(data.Get)[1]               -- VERIFY: print(store[game.Players.LocalPlayer])
        local mine = store and store[localPlayer]
        return mine and mine.Inventory
    end

    local function put(entry, values)
        if not originals[entry] then
            originals[entry] = { Name = entry.Name, Skin = entry.Skin, Float = entry.Float,
                StatTrack = entry.StatTrack, NameTag = entry.NameTag }
        end
        for key, value in values do entry[key] = value end
    end
    local function reset(entry)
        local old = originals[entry]
        if not old then return end
        for _, key in { "Name", "Skin", "Float", "StatTrack", "NameTag" } do entry[key] = old[key] end
        originals[entry] = nil
    end

    local function applyInventory()
        local list = inventory()
        if type(list) ~= "table" then return end
        for _, entry in list do
            local id = string.gsub(tostring(entry._id), "_Stock$", "")
            local slot = SLOTS[id]
            local item, model
            if slot then
                item = config[slot[1]][slot[2]]
                model = item.name ~= "Stock" and item.name or nil
                if not model then item = nil end
            else
                local base = originals[entry] and originals[entry].Name or entry.Name
                item = config[mySide()].guns[base]
            end
            if NOIR_FLAGS.skins and item then
                local base = originals[entry] or entry
                put(entry, {
                    Name = model or base.Name,
                    Skin = orKeep(item.skin, base.Skin),
                    Float = item.wear,
                    StatTrack = item.stat == true,
                    NameTag = (item.tag and item.tag ~= "") and item.tag or false,
                })
            else
                reset(entry)
            end
        end
    end

    local nextApply, warned = 0, false
    local connection = RunService.Heartbeat:Connect(function()
        if os.clock() < nextApply then return end
        nextApply = os.clock() + 0.5
        local good, err = pcall(applyInventory)
        stats.inventory = good and "ok" or "error"
        if not good and not warned then
            warned = true
            warn("[NoirSkins] wear/StatTrak/name tag unavailable:", err)
        end
    end)

    -- skin name -> preview image, per weapon
    local function read(weaponName)
        local names, images = { "Stock" }, {}
        if ok and type(skins) == "table" and type(skins.GetAllSkinsForWeapon) == "function" and weaponName ~= "Stock" then
            local good, all = pcall(skins.GetAllSkinsForWeapon, weaponName) -- OK
            if good and type(all) == "table" then
                for _, entry in all do
                    if type(entry) == "table" and type(entry.skin) == "string" then
                        local wear = type(entry.wearImages) == "table" and entry.wearImages[1]
                        images[entry.skin] = (wear and wear.assetId) or entry.imageAssetId
                        if entry.skin ~= "Stock" and entry.isEnabled then table.insert(names, entry.skin) end
                    end
                end
            end
        end
        table.sort(names, function(a, b)
            if a == "Stock" or b == "Stock" then return a == "Stock" and b ~= "Stock" end
            return a < b
        end)
        return names, images
    end

    local function held()
        local good, name = pcall(function()
            local controller = require(ReplicatedStorage.Controllers.InventoryController) -- OK
            return controller.peekCurrentEquippedForMovement().Name -- VERIFY: print the value
        end)
        return good and type(name) == "string" and name or nil
    end

    -- repaint the weapon already in hands, so a new skin shows without respawn
    local function refresh()
        local camera = workspace.CurrentCamera
        local name = held()
        if not camera or not name or not ok or type(skins.GetCameraModel) ~= "function" then return end
        local newName, skin = pick(name, "Stock")
        if newName ~= name then return end -- another knife model needs a respawn
        local set = config[mySide()]
        local item = (name == set.knife.name or SLOTS[name]) and set.knife or set.guns[name]
        local good, source = pcall(skins.GetCameraModel, name, skin, item and item.wear or 0)
        if not good or typeof(source) ~= "Instance" then
            warn("[NoirSkins] live refresh not supported, model is", typeof(source)) -- VERIFY
            return
        end
        local parts = {}
        for _, part in source:GetDescendants() do
            if part:IsA("BasePart") then parts[part.Name] = part end
        end
        for _, target in camera:GetDescendants() do
            local from = target:IsA("BasePart") and parts[target.Name]
            if from then
                for _, child in target:GetChildren() do
                    if child:IsA("SurfaceAppearance") then child:Destroy() end
                end
                for _, child in from:GetChildren() do
                    if child:IsA("SurfaceAppearance") then child:Clone().Parent = target end
                end
                if target:IsA("MeshPart") and from:IsA("MeshPart") then target.TextureID = from.TextureID end
            end
        end
    end

    print("[NoirSkins] v3 loaded, hooks:", stats.hooks, "cache:", extra.cache, "props:", extra.props, "info:", extra.info)

    globals.NoirSkins = {
        status = function()
            return string.format("v3 hooks %d, calls %d, inv %s\ncache %s, props %s, info %s\nlast: %s",
                stats.hooks, stats.calls, stats.inventory, extra.cache, extra.props, extra.info, stats.swapped)
        end,
        refresh = function()
            revision += 1
            local good, err = pcall(refresh)
            if not good then warn("[NoirSkins]", err) end
        end,
        config = config,
        newSet = newSet,
        read = read,
        held = held,
        unload = function()
            connection:Disconnect()
            for _, undo in restore do undo() end
            local good, list = pcall(inventory)
            if good and type(list) == "table" then
                for _, entry in list do reset(entry) end
            end
            globals.NoirSkins = nil
        end,
    }
end
-- ===== end of Noir Skins =====

-- ===== Noir Hits: marker and sound when an enemy loses health right after your shot =====
do
    -- Stop: getgenv().NoirHits.unload()
    if globals.NoirHits then globals.NoirHits.unload() end

    local Players = game:GetService("Players")       -- OK
    local RunService = game:GetService("RunService") -- OK
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "NoirHits", false, true
    local ok = pcall(function()
        gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") -- VERIFY: gethui
    end)
    if not ok then gui.Parent = localPlayer:WaitForChild("PlayerGui") end

    local marker = Instance.new("TextLabel")
    marker.AnchorPoint, marker.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    marker.Size, marker.BackgroundTransparency = UDim2.fromOffset(40, 40), 1
    marker.Font, marker.TextSize, marker.Text = Enum.Font.Code, 26, "×"
    marker.TextColor3, marker.Visible, marker.Parent = Color3.new(1, 1, 1), false, gui

    local sound = Instance.new("Sound")
    sound.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- VERIFY: sound:Play() in console
    sound.Volume, sound.Parent = 0.8, gui

    -- kill feedback: the same ping pitched down, and a short warm flash of the whole screen
    local killSound = sound:Clone()
    killSound.PlaybackSpeed, killSound.Volume, killSound.Parent = 0.55, 1, gui
    local flash = Instance.new("ColorCorrectionEffect")
    flash.Name, flash.Enabled, flash.Parent = "NoirKill", false, game:GetService("Lighting") -- OK
    local TweenService = game:GetService("TweenService") -- OK
    local fade = TweenService:Create(flash, TweenInfo.new(0.5, Enum.EasingStyle.Quad),
        { Brightness = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) })
    local function killFlash()
        fade:Cancel()
        flash.Brightness, flash.Saturation, flash.TintColor = 0.12, 0.3, Color3.fromRGB(255, 226, 170)
        flash.Enabled = true
        fade:Play()
    end

    local health = setmetatable({}, { __mode = "k" })
    local lastSequence, shotAt, hideAt = nil, -1, 0
    local inventory = nil
    pcall(function() inventory = require(ReplicatedStorage.Controllers.InventoryController) end) -- OK

    local feed = Instance.new("TextLabel")
    feed.Position, feed.Size = UDim2.new(0, 12, 0.62, 0), UDim2.fromOffset(240, 80)
    feed.BackgroundTransparency, feed.Font, feed.TextSize, feed.Text = 1, Enum.Font.Code, 12, ""
    feed.TextColor3, feed.TextStrokeTransparency = Color3.new(1, 1, 1), 0.4
    feed.TextXAlignment, feed.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
    feed.Parent = gui
    local lines = {}

    local function addLine(text)
        local entry = { text = text }
        table.insert(lines, entry)
        if #lines > 5 then table.remove(lines, 1) end
        local function redraw()
            local out = {}
            for _, line in lines do table.insert(out, line.text) end
            feed.Text = table.concat(out, "\n")
        end
        redraw()
        task.delay(4, function()
            local index = table.find(lines, entry)
            if index then table.remove(lines, index) redraw() end
        end)
    end

    local function check(model, owner, now)
        local value = tonumber(owner:GetAttribute("Health"))
        local before = health[model]
        health[model] = value
        if not value or not before or value >= before or now - shotAt > 0.5 then return end
        if owner:GetAttribute("Team") == localPlayer:GetAttribute("Team")
            and workspace:GetAttribute("Gamemode") ~= "Deathmatch" then return end
        if NOIR_FLAGS.hitlog then
            addLine(string.format("hit %s -%d (%d left)", model.Name, math.floor(before - value + 0.5), math.max(value, 0)))
        end
        local killed = value <= 0
        if killed and NOIR_FLAGS.killsound then killSound:Play() end
        if killed and NOIR_FLAGS.killeffect then killFlash() end
        if NOIR_FLAGS.hitsound then sound:Play() end
        if NOIR_FLAGS.hitmarker then
            marker.Visible, hideAt = true, now + 0.2
        end
    end

    local connection = RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if marker.Visible and now >= hideAt then marker.Visible = false end
        if not (NOIR_FLAGS.hitmarker or NOIR_FLAGS.hitsound or NOIR_FLAGS.hitlog
            or NOIR_FLAGS.killsound or NOIR_FLAGS.killeffect) then return end
        pcall(function()
            local weapon = inventory and inventory.peekCurrentEquippedForMovement()
            local sequence = weapon and weapon.ShotSeq
            if sequence ~= lastSequence then
                lastSequence, shotAt = sequence, now
            end
            for _, player in Players:GetPlayers() do
                if player ~= localPlayer then check(player, player, now) end
            end
            local characters = workspace:FindFirstChild("Characters")
            if characters then
                for _, model in characters:GetDescendants() do
                    if model:IsA("Model") and model:GetAttribute("Bot") == true then check(model, model, now) end
                end
            end
        end)
    end)

    globals.NoirHits = {
        unload = function()
            connection:Disconnect()
            flash:Destroy()
            gui:Destroy()
            globals.NoirHits = nil
        end,
    }
end
-- ===== end of Noir Hits =====

-- ===== Noir Melee: knife bot and zeus bot (ported from shitaro) =====
do
    -- Stop: getgenv().NoirMelee.unload()
    if globals.NoirMelee then globals.NoirMelee.unload() end

    local function install() -- own function: keeps the chunk under the local limit
        local Players = game:GetService("Players")       -- OK
        local RunService = game:GetService("RunService") -- OK
        local config = { knifeRange = 3.5, zeusRange = 12 } -- studs

        -- the server takes the aim of a swing from the movement command: Noir Input writes this in
        local swing = { samples = 0, expires = 0, yaw = 0, pitch = 0 }
        NOIR_ANCHOR.swing = swing

        local knifeParams = RaycastParams.new()
        knifeParams.FilterType = Enum.RaycastFilterType.Exclude
        knifeParams.IgnoreWater = true
        local zeusParams = RaycastParams.new()
        zeusParams.FilterType = Enum.RaycastFilterType.Exclude
        zeusParams.IgnoreWater = true
        zeusParams.CollisionGroup = "Bullet"

        local function optional(...)
            local node = ReplicatedStorage
            for _, part in { ... } do
                node = node:WaitForChild(part, 5)
                if not node then return nil end
            end
            local good, value = pcall(require, node)
            return good and value or nil
        end
        local inventory = optional("Controllers", "InventoryController")   -- OK
        local rayIgnore = optional("Components", "Common", "GetRayIgnore") -- OK
        local timings = optional("Components", "Common", "WeaponTimings")  -- OK: used by shitaro
        if not inventory then
            warn("[NoirMelee] InventoryController not found")
            return
        end

        -- weapon.shoot must run as a game thread (identity 2)
        local getIdentity = getthreadidentity or getidentity
        local setIdentity = setthreadidentity or setidentity
        local function plain(callback, ...)
            if type(setIdentity) ~= "function" then return pcall(callback, ...) end
            local previous = nil
            if type(getIdentity) == "function" then
                local good, value = pcall(getIdentity)
                if good and type(value) == "number" then previous = value end
            end
            pcall(setIdentity, 2)
            local result = table.pack(pcall(callback, ...))
            if previous then pcall(setIdentity, previous) end
            return table.unpack(result, 1, result.n)
        end

        -- fire rate limit
        local lastShot, lastAny = setmetatable({}, { __mode = "k" }), 0
        local function interval(properties)
            local least = 0.05
            if type(properties) ~= "table" then return least end
            if type(timings) == "table" and type(timings.MinShotInterval) == "function" then
                local good, value = pcall(timings.MinShotInterval, properties)
                if good and type(value) == "number" and value > least and value < math.huge then least = value end
            end
            local rate = tonumber(properties.FireRate)
            if rate and rate > least then least = rate end
            local modes = properties.FireModes
            if type(modes) == "table" then
                for _, name in { "Primary", "Secondary" } do
                    local mode = modes[name]
                    local value = type(mode) == "table" and tonumber(mode.FireRate)
                    if value and value > 0 and value < least then least = value end
                end
            end
            return math.max(least, 0.05)
        end
        local function ready(weapon)
            local last = math.max(lastShot[weapon] or 0, lastAny)
            return os.clock() - last >= interval(weapon.Properties)
        end

        -- alive character in the world, or nil
        local function living(character)
            if not character or not character:IsDescendantOf(workspace) then return nil end
            if character:GetAttribute("Dead") ~= false then return nil end
            local health = character:GetAttribute("Health")
            if type(health) ~= "number" or health <= 0 then return nil end
            return character
        end
        local function hostile(owner)
            if owner == localPlayer then return false end
            if workspace:GetAttribute("Gamemode") == "Deathmatch" then return true end
            local mine, theirs = localPlayer:GetAttribute("Team"), owner:GetAttribute("Team")
            if mine ~= "Counter-Terrorists" and mine ~= "Terrorists" then return false end
            if theirs ~= "Counter-Terrorists" and theirs ~= "Terrorists" then return false end
            return mine ~= theirs
        end
        local function enemies() -- players and bots
            local list = {}
            for _, player in Players:GetPlayers() do
                local character = hostile(player) and living(player.Character)
                if character then table.insert(list, character) end
            end
            local characters = workspace:FindFirstChild("Characters")
            if characters then
                for _, model in characters:GetDescendants() do
                    if model:IsA("Model") and model:GetAttribute("Bot") == true and hostile(model) and living(model) then
                        table.insert(list, model)
                    end
                end
            end
            return list
        end

        local function ignoreList(own, camera, target)
            local list = {}
            if own then table.insert(list, own) end
            if camera then table.insert(list, camera) end
            local debris = workspace:FindFirstChild("Debris")
            if debris then table.insert(list, debris) end
            for _, player in Players:GetPlayers() do
                local character = player.Character
                if character and character ~= target then table.insert(list, character) end
            end
            return list
        end

        -- where the shot starts: the head when the camera is away from it (third person)
        local function eye(camera)
            local size = camera.ViewportSize
            local center = camera:ViewportPointToRay(size.X * 0.5, size.Y * 0.5).Origin
            local character = localPlayer.Character
            if not character then return center end
            local part = character:FindFirstChild("CameraPart")
            if not (part and part:IsA("BasePart")) then part = character:FindFirstChild("Head") end
            local position = nil
            if part and part:IsA("BasePart") then
                position = part.Position
            else
                local root = character:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then position = root.Position + Vector3.new(0, 1.6, 0) end
            end
            if position and (position - center).Magnitude > 1 then return position end
            return center
        end

        -- look at the target, fire once, look back
        local function toward(weapon, origin, point, ...)
            local camera = workspace.CurrentCamera
            if not camera or (point - origin).Magnitude <= 1e-4 or not ready(weapon) then return end
            local old, aim = camera.CFrame, CFrame.lookAt(origin, point)
            local _, yaw = aim:ToEulerAnglesYXZ()
            swing.yaw, swing.pitch = yaw, math.clamp(aim.LookVector.Y, -1, 1)
            swing.expires, swing.samples = os.clock() + 0.12, 4
            camera.CFrame = aim
            local good, err = plain(weapon.shoot, weapon, ...)
            camera.CFrame = old
            if good then
                lastShot[weapon], lastAny = os.clock(), os.clock()
            else
                swing.expires, swing.samples = 0, 0
                error(err, 0)
            end
        end

        -- true when we are behind the target
        local function behind(own, target)
            local mine = own.PrimaryPart or own:FindFirstChild("HumanoidRootPart")
            local theirs = target.PrimaryPart or target:FindFirstChild("HumanoidRootPart")
            if not mine or not theirs then return false end
            local dot = theirs.CFrame.LookVector:Dot((mine.Position - theirs.Position).Unit)
            return math.deg(math.acos(math.clamp(dot, -1, 1))) > 100
        end

        local function knife(weapon)
            if weapon.Properties.Class ~= "Melee" or weapon.IsShooting then return end
            if weapon.WeaponEquippedTick and tick() - weapon.WeaponEquippedTick <= 1 then return end
            local own = living(localPlayer.Character)
            if not own or not own.PrimaryPart then return end
            local head = own:FindFirstChild("Head") or own.PrimaryPart

            local length = tonumber(weapon.Properties.Range) or 3
            local limit = math.clamp(tonumber(config.knifeRange) or 3.5, 2, 5)
            local good, ignored = false, nil
            if type(rayIgnore) == "function" then good, ignored = pcall(rayIgnore) end
            knifeParams.FilterDescendantsInstances = good and type(ignored) == "table" and ignored
                or ignoreList(own, workspace.CurrentCamera)

            local best, bestPart, bestDistance = nil, nil, nil
            for _, target in enemies() do
                local part = target:FindFirstChild("Head") or target:FindFirstChild("UpperTorso") or target.PrimaryPart
                if part then
                    local offset = part.Position - head.Position
                    local distance = offset.Magnitude
                    if distance > 0.05 and distance <= limit and (not bestDistance or distance < bestDistance) then
                        local reach = offset.Unit * length
                        local hit = workspace:Raycast(head.Position, reach, knifeParams)
                            or workspace:Spherecast(head.Position, 1.5, reach, knifeParams) -- OK: used by shitaro
                        if hit and hit.Instance and hit.Instance:IsDescendantOf(target) then
                            best, bestPart, bestDistance = target, part, distance
                        end
                    end
                end
            end
            if not best then return end
            toward(weapon, head.Position, bestPart.Position,
                NOIR_FLAGS.knifeheavy == true and behind(own, best)) -- true = heavy stab, only in the back
        end

        local function zeus(weapon)
            if weapon.Name ~= "Zeus x27" or weapon.IsShooting or weapon.IsReloading then return end
            if type(weapon.Rounds) == "number" and weapon.Rounds <= 0 then return end
            local own = living(localPlayer.Character)
            local camera = workspace.CurrentCamera
            if not own or not own.PrimaryPart or not camera then return end

            local range = math.clamp(tonumber(config.zeusRange) or 12, 5, 13.5)
            local origin = eye(camera)
            local best, bestDistance = nil, nil
            for _, target in enemies() do
                local root = target:FindFirstChild("HumanoidRootPart")
                if root then
                    local distance = (root.Position - origin).Magnitude
                    if distance <= range and (not bestDistance or distance < bestDistance) then
                        best, bestDistance = target, distance
                    end
                end
            end
            if not best then return end
            local part = best:FindFirstChild("Head") or best:FindFirstChild("UpperTorso") or best.PrimaryPart
            if not part then return end
            local offset = part.Position - origin
            if offset.Magnitude < 0.5 or offset.Magnitude > range then return end
            zeusParams.FilterDescendantsInstances = ignoreList(own, camera, best)
            local hit = workspace:Raycast(origin, offset, zeusParams) -- OK
            if hit and hit.Instance and not hit.Instance:IsDescendantOf(best) then return end
            toward(weapon, origin, part.Position)
        end

        local pausedUntil = 0
        local connection = RunService.Heartbeat:Connect(function()
            if not (NOIR_FLAGS.knifebot or NOIR_FLAGS.zeusbot) or os.clock() < pausedUntil then return end
            local good, err = pcall(function()
                local weapon = inventory.peekCurrentEquippedForMovement()
                if not weapon or weapon.IsDestroyed or not weapon.Properties or type(weapon.shoot) ~= "function" then return end
                if NOIR_FLAGS.knifebot then knife(weapon) end
                if NOIR_FLAGS.zeusbot then zeus(weapon) end
            end)
            if not good then
                pausedUntil = os.clock() + 1
                warn("[NoirMelee]", err)
            end
        end)

        globals.NoirMelee = {
            config = config,
            unload = function()
                connection:Disconnect()
                swing.samples = 0
                globals.NoirMelee = nil
            end,
        }
    end
    install()
    -- the menu reads config even when the game modules are missing
    globals.NoirMelee = globals.NoirMelee
        or { config = { knifeRange = 3.5, zeusRange = 12 }, unload = function() globals.NoirMelee = nil end }
end
-- ===== end of Noir Melee =====

-- ===== Noir Viewmodel: moves the gun and arms in view =====
do
    -- Stop: getgenv().NoirViewmodel.unload()
    if globals.NoirViewmodel then globals.NoirViewmodel.unload() end

    local RunService = game:GetService("RunService") -- OK
    local applied = setmetatable({}, { __mode = "k" }) -- model -> pivot we set last

    RunService:BindToRenderStep("NoirViewmodel", Enum.RenderPriority.Last.Value + 1, function() -- OK
        local camera = workspace.CurrentCamera
        if not camera or not NOIR_FLAGS.viewmodel then return end
        local offset = CFrame.new(NOIR_VM.x, NOIR_VM.y, NOIR_VM.z)
        for _, model in camera:GetChildren() do
            if model:IsA("Model") then
                local pivot = model:GetPivot()
                -- unchanged since our last write means the game did not move it: do not stack the offset
                if pivot ~= applied[model] then
                    local moved = camera.CFrame * offset * camera.CFrame:ToObjectSpace(pivot)
                    model:PivotTo(moved)
                    applied[model] = model:GetPivot()
                end
            end
        end
    end)

    globals.NoirViewmodel = {
        unload = function()
            RunService:UnbindFromRenderStep("NoirViewmodel")
            globals.NoirViewmodel = nil
        end,
    }
end
-- ===== end of Noir Viewmodel =====

-- ===== Noir Visuals: skeleton, chams, enemy weapon, grenade zones, tracers, crosshair, speed, spectators =====
do
    -- Stop: getgenv().NoirVisuals.unload()
    if globals.NoirVisuals then globals.NoirVisuals.unload() end

    local CONFIG = NOIR_CFG.visuals
    local RunService = game:GetService("RunService")   -- OK
    local HttpService = game:GetService("HttpService") -- OK
    local white = Color3.new(1, 1, 1)

    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "NoirVisuals", false, true, 997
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
    local function line(parent)
        return make("Frame", parent, {
            AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = white, Visible = false,
        })
    end
    local function place(frame, from, to, thickness)
        local delta = to - from
        frame.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
        frame.Size = UDim2.fromOffset(delta.Magnitude, thickness)
        frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
        frame.Visible = true
    end
    local function text(parent, props)
        local label = make("TextLabel", parent, {
            BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = white,
            TextStrokeTransparency = 0.3, Visible = false,
        })
        for key, value in props do label[key] = value end
        return label
    end

    -- ---------- per enemy: skeleton, chams, weapon ----------
    local BONES = {
        { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
        { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
        { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
        { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
    }
    local entries = {} -- enemy model -> drawings

    local function drop(model)
        local e = entries[model]
        if not e then return end
        e.folder:Destroy()
        if e.cham then e.cham:Destroy() end
        entries[model] = nil
    end
    local function entry(model)
        local e = entries[model]
        if e then return e end
        local folder = make("Folder", gui, {})
        e = { folder = folder, bones = {}, weapon = text(folder, { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(160, 14), TextSize = 11 }) }
        for index = 1, #BONES do e.bones[index] = line(folder) end
        entries[model] = e
        return e
    end

    local function weaponName(model)
        local owner = game:GetService("Players"):GetPlayerFromCharacter(model) or model
        local raw = owner:GetAttribute("CurrentEquipped") -- VERIFY: print(player:GetAttribute("CurrentEquipped"))
        if type(raw) ~= "string" or raw == "" then return nil end
        local good, data = pcall(HttpService.JSONDecode, HttpService, raw)
        if good and type(data) == "table" then return type(data.Name) == "string" and data.Name or nil end
        return string.sub(raw, 1, 1) ~= "{" and raw or nil
    end

    local function drawEnemy(model, camera)
        local e = entry(model)
        local root = model:FindFirstChild("HumanoidRootPart")
        local near = root and (root.Position - camera.CFrame.Position).Magnitude <= NOIR_CFG.esp.maxDistance

        if NOIR_FLAGS.chams and near then
            if not e.cham then
                e.cham = make("Highlight", gui, { Adornee = model, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop })
            end
            e.cham.FillColor, e.cham.OutlineColor = NOIR_CFG.esp.color, white
            e.cham.FillTransparency, e.cham.OutlineTransparency = CONFIG.chamsFill, 0.2
        elseif e.cham then
            e.cham:Destroy()
            e.cham = nil
        end

        for index, bone in BONES do
            local frame = e.bones[index]
            frame.Visible = false
            if not (NOIR_FLAGS.skeleton and near) then continue end
            local a, b = model:FindFirstChild(bone[1]), model:FindFirstChild(bone[2])
            if not a or not b then continue end
            local from, to = camera:WorldToViewportPoint(a.Position), camera:WorldToViewportPoint(b.Position)
            if from.Z <= 0 or to.Z <= 0 then continue end
            frame.BackgroundColor3 = NOIR_CFG.esp.color
            place(frame, Vector2.new(from.X, from.Y), Vector2.new(to.X, to.Y), 1)
        end

        e.weapon.Visible = false
        if NOIR_FLAGS.espweapon and near then
            local feet = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
            local name = feet.Z > 0 and weaponName(model)
            if name then
                e.weapon.Text = name
                e.weapon.Position = UDim2.fromOffset(feet.X, feet.Y + 18) -- under the hp line of the ESP
                e.weapon.Visible = true
            end
        end
    end

    -- ---------- grenade zones ----------
    local SEGMENTS = 28
    local ZONES = { -- folder prefix -> label, lifetime in seconds (nil = unknown)
        VoxelSmoke_ = { name = "SMOKE", color = Color3.fromRGB(190, 200, 215), life = 18 },
        VoxelFire_ = { name = "FIRE", color = Color3.fromRGB(255, 130, 50), life = 7 },
    }
    local zones = {} -- folder -> zone

    local function dropZone(folder)
        zones[folder].holder:Destroy()
        zones[folder] = nil
    end
    local function addZone(folder, kind)
        local holder = make("Folder", gui, {})
        local zone = { kind = kind, holder = holder, born = os.clock(), lines = {},
            label = text(holder, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(120, 16) }) }
        for index = 1, SEGMENTS do zone.lines[index] = line(holder) end
        zones[folder] = zone
    end

    local function measure(folder, zone)
        local sum, count, floor = Vector3.zero, 0, math.huge
        local parts = {}
        for _, part in folder:GetDescendants() do
            if part:IsA("BasePart") then
                table.insert(parts, part)
                sum, count = sum + part.Position, count + 1
                floor = math.min(floor, part.Position.Y - part.Size.Y / 2)
            end
        end
        if count == 0 then return end
        local middle = sum / count
        local radius = 0
        for _, part in parts do
            local offset = part.Position - middle
            radius = math.max(radius, Vector2.new(offset.X, offset.Z).Magnitude + math.max(part.Size.X, part.Size.Z) / 2)
        end
        zone.center, zone.radius = Vector3.new(middle.X, floor + 0.2, middle.Z), math.clamp(radius, 6, 24)
    end

    local function scanZones()
        for folder in zones do
            if not folder.Parent then dropZone(folder) end
        end
        if not NOIR_FLAGS.nadezones then return end
        for _, root in { workspace, workspace:FindFirstChild("Debris") } do
            for _, child in root:GetChildren() do
                for prefix, kind in ZONES do
                    if string.sub(child.Name, 1, #prefix) == prefix and not zones[child] then addZone(child, kind) end
                end
            end
        end
        for folder, zone in zones do measure(folder, zone) end -- the cloud grows for a moment
    end

    local function drawZones(camera, now)
        for _, zone in zones do
            local visible = NOIR_FLAGS.nadezones and zone.center ~= nil
            local previous, previousOk = nil, false
            for index = 0, SEGMENTS do
                local segment = zone.lines[index]
                if segment then segment.Visible = false end
                if not visible then continue end
                local angle = index / SEGMENTS * math.pi * 2
                local point = camera:WorldToViewportPoint(zone.center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * zone.radius)
                local at = Vector2.new(point.X, point.Y)
                if segment and point.Z > 0 and previousOk then
                    segment.BackgroundColor3 = zone.kind.color
                    place(segment, previous, at, 2)
                end
                previous, previousOk = at, point.Z > 0
            end
            zone.label.Visible = false
            if visible then
                local point = camera:WorldToViewportPoint(zone.center + Vector3.new(0, 3, 0))
                if point.Z > 0 then
                    local left = zone.kind.life - (now - zone.born)
                    zone.label.Text = left > 0 and string.format("%s %.0fs", zone.kind.name, left) or zone.kind.name
                    zone.label.TextColor3 = zone.kind.color
                    zone.label.Position = UDim2.fromOffset(point.X, point.Y)
                    zone.label.Visible = true
                end
            end
        end
    end

    -- ---------- tracers: called by the shot packet hook ----------
    local tracerParams = RaycastParams.new()
    tracerParams.FilterType = Enum.RaycastFilterType.Exclude
    local tracers = {}
    local function tracer(direction)
        local camera = workspace.CurrentCamera
        if not (NOIR_FLAGS.tracers or NOIR_FLAGS.impacts) or not camera or typeof(direction) ~= "Vector3"
            or #tracers > 60 then return end
        direction = direction.Unit
        local origin = camera.CFrame.Position
        tracerParams.FilterDescendantsInstances = { camera, localPlayer.Character }
        local hit = workspace:Raycast(origin, direction * 600, tracerParams)
        local finish = hit and hit.Position or origin + direction * 600
        local function neon(size, frame, life)
            local part = make("Part", camera, {
                Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
                Material = Enum.Material.Neon, Color = CONFIG.tracerColor, Size = size, CFrame = frame,
            })
            table.insert(tracers, { part = part, born = os.clock(), life = life })
        end
        if NOIR_FLAGS.impacts and hit then
            neon(Vector3.new(0.25, 0.25, 0.25), CFrame.new(hit.Position), CONFIG.impactLife)
        end
        local start = camera.CFrame:PointToWorldSpace(Vector3.new(0.6, -0.5, -2)) -- about where the muzzle is
        local body = NOIR_FLAGS.thirdperson and localPlayer.Character
        local root = body and body:FindFirstChild("HumanoidRootPart")
        local muzzlePart = globals.NoirThird and globals.NoirThird.muzzle()
        if muzzlePart then
            start = muzzlePart.Position
        elseif root then
            start = root.Position + Vector3.new(0, 1, 0) + direction * 2
        end
        local length = (finish - start).Magnitude
        if NOIR_FLAGS.tracers and length >= 1 then
            neon(Vector3.new(0.05, 0.05, length), CFrame.lookAt((start + finish) / 2, finish), CONFIG.tracerLife)
        end
    end
    local function fadeTracers(now)
        for index = #tracers, 1, -1 do
            local item = tracers[index]
            local age = (now - item.born) / item.life
            if age >= 1 or not item.part.Parent then
                item.part:Destroy()
                table.remove(tracers, index)
            else
                item.part.Transparency = age
            end
        end
    end

    -- ---------- screen widgets ----------
    local cross = {}
    for index = 1, 4 do
        cross[index] = line(gui)
        make("UIStroke", cross[index], { Color = Color3.new(0, 0, 0), Thickness = 1 })
    end
    local speed = text(gui, {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.78, 0), Size = UDim2.fromOffset(160, 22), TextSize = 18,
    })
    local spectators = text(gui, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0.3, 0), Size = UDim2.fromOffset(220, 160),
        TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top,
    })

    local function drawCross(camera)
        local center = camera.ViewportSize / 2
        local dirs = { Vector2.new(1, 0), Vector2.new(-1, 0), Vector2.new(0, 1), Vector2.new(0, -1) }
        for index, dir in dirs do
            if NOIR_FLAGS.crosshair and CONFIG.size > 0 then
                cross[index].BackgroundColor3 = CONFIG.crossColor
                place(cross[index], center + dir * CONFIG.gap, center + dir * (CONFIG.gap + CONFIG.size), 2)
            else
                cross[index].Visible = false
            end
        end
    end

    -- from position deltas: the game moves the character itself, physics velocity is not reliable
    local lastAt, lastTime, shown = nil, 0, 0
    local function drawSpeed(now)
        local character = localPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        speed.Visible = NOIR_FLAGS.speed and root ~= nil
        if not speed.Visible then
            lastAt = nil
            return
        end
        if lastAt and now - lastTime < 0.08 then return end
        if lastAt then
            local delta = root.Position - lastAt
            shown = Vector2.new(delta.X, delta.Z).Magnitude / (now - lastTime)
        end
        lastAt, lastTime = root.Position, now
        speed.Text = tostring(math.floor(shown + 0.5))
    end

    -- same rule as shitaro: the server says how many watch, IsSpectating says who could be them
    local function listSpectators()
        local count = tonumber(localPlayer:GetAttribute("Spectators")) or 0
        spectators.Visible = NOIR_FLAGS.spectators and count > 0
        if not spectators.Visible then return end
        local team = localPlayer:GetAttribute("Team")
        local competitive = workspace:GetAttribute("ServerGamemode") == "Competitive"
        local names = {}
        for _, player in game:GetService("Players"):GetPlayers() do
            if #names >= count then break end
            if player ~= localPlayer and player:GetAttribute("IsSpectating") == true then
                local theirs = player:GetAttribute("Team")
                if not competitive or theirs == "Spectators" or theirs == team then
                    table.insert(names, player.DisplayName)
                end
            end
        end
        spectators.Text = "spectators: " .. count .. "\n" .. table.concat(names, "\n")
    end

    -- dot under the crosshair: green = the gun in hands goes through the wall you look at
    local pierce = make("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BorderSizePixel = 0, Visible = false,
    })
    local inventory = nil
    pcall(function() inventory = require(ReplicatedStorage.Controllers.InventoryController) end) -- OK
    local wallParams = RaycastParams.new()
    wallParams.FilterType = Enum.RaycastFilterType.Exclude
    wallParams.CollisionGroup = "Bullet"
    local function never() return false end

    local function checkWall(camera)
        pierce.Visible = false
        if not NOIR_FLAGS.penetration or not inventory then return end
        local weapon = inventory.peekCurrentEquippedForMovement()
        local props = weapon and weapon.Properties
        local power = props and tonumber(props.Penetration)
        if not power or power <= 0 then return end
        wallParams.FilterDescendantsInstances = game_.rayIgnore()
        local look = camera.CFrame.LookVector
        local hit = workspace:Raycast(camera.CFrame.Position, look * (tonumber(props.Range) or 500), wallParams)
        if not hit or noirIgnored(hit.Instance) then return end
        local model = hit.Instance:FindFirstAncestorOfClass("Model")
        if model and model:FindFirstChildOfClass("Humanoid") then return end
        -- noirPierce only walks walls while auto wall is on; nothing yields in between
        local wallFlag = NOIR_FLAGS.wall
        NOIR_FLAGS.wall = true
        local good, through = pcall(noirPierce, camera.CFrame.Position, look * (hit.Distance + 0.05), wallParams, never, power)
        NOIR_FLAGS.wall = wallFlag
        if not good then return end
        local center = camera.ViewportSize / 2
        pierce.Position = UDim2.fromOffset(center.X, center.Y + 14)
        pierce.BackgroundColor3 = through and Color3.fromRGB(80, 230, 110) or Color3.fromRGB(235, 70, 70)
        pierce.Visible = true
    end

    -- our own lighting effects, the game's ones stay untouched
    local Lighting = game:GetService("Lighting") -- OK
    local grade = make("ColorCorrectionEffect", Lighting, { Name = "NoirGrade", Enabled = false })
    local bloom = make("BloomEffect", Lighting, { Name = "NoirBloom", Enabled = false, Threshold = 1 })
    local function effects()
        grade.Enabled, bloom.Enabled = NOIR_FLAGS.colorfx, NOIR_FLAGS.bloom
        grade.Saturation, grade.Brightness, grade.Contrast = CONFIG.saturation, CONFIG.brightness, CONFIG.contrast
        bloom.Intensity, bloom.Size = CONFIG.bloomPower, CONFIG.bloomSize
    end

    local nextScan, warned = 0, false
    local connection = RunService.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local now = os.clock()
        local good, err = pcall(function()
            local wanted = NOIR_FLAGS.skeleton or NOIR_FLAGS.chams or NOIR_FLAGS.espweapon
            local seen = {}
            if wanted then
                for _, model in listEnemies() do
                    seen[model] = true
                    drawEnemy(model, camera)
                end
            end
            for model in entries do
                if not seen[model] then drop(model) end
            end
            if now >= nextScan then
                nextScan = now + 0.25
                scanZones()
                listSpectators()
            end
            drawZones(camera, now)
            fadeTracers(now)
            drawCross(camera)
            checkWall(camera)
            effects()
            drawSpeed(now)
        end)
        if not good and not warned then
            warned = true
            warn("[NoirVisuals]", err)
        end
    end)

    globals.NoirVisuals = {
        tracer = tracer,
        unload = function()
            connection:Disconnect()
            for _, item in tracers do item.part:Destroy() end
            grade:Destroy()
            bloom:Destroy()
            gui:Destroy()
            globals.NoirVisuals = nil
        end,
    }
end
-- ===== end of Noir Visuals =====

-- ===== Noir Grenades: throw prediction and markers on flying grenades =====
do
    -- Stop: getgenv().NoirGrenades.unload()
    if globals.NoirGrenades then globals.NoirGrenades.unload() end

    local CONFIG = NOIR_CFG.visuals
    local RunService = game:GetService("RunService")               -- OK
    local UserInputService = game:GetService("UserInputService")   -- OK
    local CollectionService = game:GetService("CollectionService") -- OK

    -- defaults of the game's grenade physics (values taken from shitaro)
    local PHYSICS = {
        ["HE Grenade"] = { radius = 0.4975, fuse = 1.6 },
        Flashbang = { radius = 0.614, fuse = 1.5 },
        ["Smoke Grenade"] = { radius = 0.5661, fuse = 0 },
        ["Decoy Grenade"] = { radius = 0.614, fuse = 1.5 },
        ["Incendiary Grenade"] = { radius = 0.5661, fuse = 2.4 },
        Molotov = { radius = 0.921, fuse = 2.4 },
    }

    local function library(...)
        local node = ReplicatedStorage
        for _, part in { ... } do
            node = node:WaitForChild(part, 5)
            if not node then return nil end
        end
        local good, value = pcall(require, node)
        return good and value or nil
    end
    local simulator = library("Shared", "GrenadeSimulator")                    -- OK: used by shitaro
    local velocityOf = library("Components", "Common", "GetCharacterVelocity") -- OK: used by shitaro
    local inventory = library("Controllers", "InventoryController")            -- OK
    if type(simulator) ~= "table" or type(simulator.step) ~= "function" then
        warn("[NoirGrenades] simulator not found, no trajectory")
    end

    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "NoirGrenades", false, true, 996
    local ok = pcall(function()
        gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") -- VERIFY: gethui
    end)
    if not ok then gui.Parent = localPlayer:WaitForChild("PlayerGui") end

    local function make(class, props)
        local obj = Instance.new(class)
        for key, value in props do obj[key] = value end
        obj.Parent = gui
        return obj
    end
    local function newLine()
        return make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false })
    end
    local function newDot(size)
        return make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), BorderSizePixel = 0,
            Rotation = 45, Visible = false,
        })
    end
    local function newText()
        return make("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(140, 14), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1),
            TextStrokeTransparency = 0.3, Visible = false,
        })
    end
    -- reuse pools: the path changes every frame, instances do not
    local function take(pool, index, create)
        pool[index] = pool[index] or create()
        return pool[index]
    end
    local function hideFrom(pool, index)
        for i = index, #pool do pool[i].Visible = false end
    end

    local segments, bounces, flying = {}, {}, {}
    local finishDot, finishText = newDot(9), newText()

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.RespectCanCollide = false
    params.IgnoreWater = true

    local function heldGrenade()
        local weapon = inventory and inventory.peekCurrentEquippedForMovement()
        if not weapon or weapon.IsDestroyed or weapon.IsEquipped == false then return nil end
        local props = weapon.Properties
        if not props or props.Class ~= "Grenade" or not PHYSICS[weapon.Name] then return nil end
        return weapon
    end

    local function simulate()
        if type(simulator) ~= "table" then return nil end
        local weapon = heldGrenade()
        local camera, character = workspace.CurrentCamera, localPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not weapon or not camera or not root or localPlayer:GetAttribute("Dead") == true then return nil end

        -- right button = short throw
        local mode = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) and "Near" or "Far"
        local scale = math.max(0.01, (tonumber(weapon.Properties.Range) or 60) / 40)
        if localPlayer:GetAttribute("IsCrouching") == true then scale *= 0.8 end
        local first, second = simulator.calculateThrowParameters(root.Position, camera.CFrame.LookVector, mode, scale)
        if typeof(first) ~= "Vector3" or typeof(second) ~= "Vector3" then return nil end

        local velocity = root.AssemblyLinearVelocity
        if velocityOf then
            local good, value = pcall(velocityOf, character)
            if good and typeof(value) == "Vector3" then velocity = value end
        end
        local data = PHYSICS[weapon.Name]
        local fire = weapon.Name == "Molotov" or weapon.Name == "Incendiary Grenade"
        local fuse = data.fuse > 0 and data.fuse or nil
        local state = simulator.createInitialState(first, second, mode, velocity, scale, workspace:GetServerTimeNow())
        local config = simulator.createConfig(data.radius, scale, mode == "Near", fuse, fire and 0.1 or nil, fire or nil)
        config.restitution, config.maxBounces = 0.4, 20

        local ignore = { camera, character }
        local debris = workspace:FindFirstChild("Debris")
        if debris then table.insert(ignore, debris) end
        params.FilterDescendantsInstances = ignore
        local team = localPlayer:GetAttribute("Team")
        pcall(function()
            params.CollisionGroup = team == "Terrorists" and "TGrenade"
                or team == "Counter-Terrorists" and "CTGrenade" or "Default"
        end)

        local constants = simulator.Constants or {}
        local step = tonumber(constants.FIXED_TIMESTEP) or 1 / 128
        local limit = math.floor((tonumber(constants.MAX_SIMULATION_TIME) or 10) / step)
        local every = math.max(1, math.floor(0.0625 / step + 0.5))
        local path = { points = { state.position }, bounces = {}, time = 0 }
        for tick = 1, limit do
            local newState, event = simulator.step(state, config, params, fuse)
            state, path.time = newState, tick * step
            local bounced = event and event.type == "bounce"
            if bounced then table.insert(path.bounces, event.position) end
            if bounced or tick % every == 0 then table.insert(path.points, state.position) end
            if (event and not bounced) or state.isAtRest then break end
        end
        table.insert(path.points, state.position)
        return path
    end

    local function project(camera, world)
        local point = camera:WorldToViewportPoint(world)
        return Vector2.new(point.X, point.Y), point.Z > 0
    end

    local function drawPath(camera, path)
        local used, dots = 0, 0
        finishDot.Visible, finishText.Visible = false, false
        if path then
            local previous, visible = project(camera, path.points[1])
            for index = 2, #path.points do
                local at, front = project(camera, path.points[index])
                if visible and front then
                    used += 1
                    local segment = take(segments, used, newLine)
                    local delta = at - previous
                    segment.Position = UDim2.fromOffset((at.X + previous.X) / 2, (at.Y + previous.Y) / 2)
                    segment.Size = UDim2.fromOffset(delta.Magnitude + 1, 2)
                    segment.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                    segment.BackgroundColor3, segment.Visible = CONFIG.pathColor, true
                end
                previous, visible = at, front
            end
            for _, position in path.bounces do
                local at, front = project(camera, position)
                if front then
                    dots += 1
                    local dot = take(bounces, dots, function() return newDot(5) end)
                    dot.Position = UDim2.fromOffset(at.X, at.Y)
                    dot.BackgroundColor3, dot.Visible = Color3.new(1, 1, 1), true
                end
            end
            local at, front = project(camera, path.points[#path.points])
            if front then
                finishDot.Position, finishText.Position = UDim2.fromOffset(at.X, at.Y), UDim2.fromOffset(at.X, at.Y - 8)
                finishDot.BackgroundColor3, finishDot.Visible = CONFIG.pathColor, true
                finishText.Text = string.format("%.1fs", path.time)
                finishText.Visible = true
            end
        end
        hideFrom(segments, used + 1)
        hideFrom(bounces, dots + 1)
    end

    local function drawFlying(camera)
        local used = 0
        if NOIR_FLAGS.nadesfly then
            for _, nade in CollectionService:GetTagged("Grenade") do -- OK: tag used by shitaro
                if not nade:IsDescendantOf(workspace) then continue end
                local position = nade:IsA("BasePart") and nade.Position or nade:IsA("Model") and nade:GetPivot().Position
                if not position then continue end
                local at, front = project(camera, position)
                if not front then continue end
                used += 1
                local label = take(flying, used, newText)
                label.Position = UDim2.fromOffset(at.X, at.Y - 6)
                label.TextColor3 = CONFIG.pathColor
                label.Text = string.format("◆ NADE %dm", math.floor((position - camera.CFrame.Position).Magnitude * 0.28))
                label.Visible = true
            end
        end
        hideFrom(flying, used + 1)
    end

    local path, nextSimulation, warned = nil, 0, false
    local connection = RunService.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local good, err = pcall(function()
            local now = os.clock()
            if not NOIR_FLAGS.nadepath then
                path = nil
            elseif now >= nextSimulation then
                nextSimulation = now + 0.05
                path = simulate()
            end
            drawPath(camera, path)
            drawFlying(camera)
        end)
        if not good then
            path, nextSimulation = nil, os.clock() + 1
            if not warned then
                warned = true
                warn("[NoirGrenades]", err)
            end
        end
    end)

    globals.NoirGrenades = {
        unload = function()
            connection:Disconnect()
            gui:Destroy()
            globals.NoirGrenades = nil
        end,
    }
end
-- ===== end of Noir Grenades =====

-- ===== Noir Third Person: shitaro's third person, copied line for line =====
-- The blocks marked "shitaro" are its own code; the rest only gives them the names they expect.
do
    -- Stop: getgenv().NoirThird.unload()
    if globals.NoirThird then globals.NoirThird.unload() end

    local function install() -- own function: keeps the chunk under the local limit
        local RunService = game:GetService("RunService")   -- OK
        local HttpService = game:GetService("HttpService") -- OK

        local function library(...)
            local node = ReplicatedStorage
            for _, part in { ... } do
                node = node:WaitForChild(part, 5)
                if not node then return nil end
            end
            local good, value = pcall(require, node)
            return good and value or nil
        end

        local modules = {
            weapon = library("Components", "Weapon"),
            camera = library("Controllers", "CameraController"),
            inventory = library("Controllers", "InventoryController"),
            char_resolver = library("Components", "Common", "CharacterResolver"),
            remotes = library("Database", "Security", "Remotes"),
            tracer_fx = library("Components", "Common", "VFXLibary", "CreateTracer"),
            vm_flash = library("Components", "Common", "VFXLibary", "CreateMuzzleFlash", "Camera"),
            emit_fx = library("Components", "Common", "VFXLibary", "CreateMuzzleFlash", "EmitParticles"),
            tp_model = library("Controllers", "Observers", "Players", "Components", "CreateWeaponModel"),
        }

        -- game modules must run as a game thread (identity 2), not as the executor
        local getIdentity = getthreadidentity or getidentity
        local setIdentity = setthreadidentity or setidentity
        local ownIdentity = nil
        if type(getIdentity) == "function" then
            local good, value = pcall(getIdentity)
            if good and type(value) == "number" then ownIdentity = value end
        end
        local function plain(callback, ...)
            if type(setIdentity) ~= "function" then return pcall(callback, ...) end
            local previous = ownIdentity
            if type(getIdentity) == "function" then
                local good, value = pcall(getIdentity)
                if good and type(value) == "number" then previous = value end
            end
            pcall(setIdentity, 2)
            local result = table.pack(pcall(callback, ...))
            if previous then pcall(setIdentity, previous) end
            return table.unpack(result, 1, result.n)
        end

        local services = {
            lp = localPlayer,
            http = HttpService,
            workspace = workspace,
            getups = getupvalues or debug and debug.getupvalues,
            plain = plain,
        }

        local settings = setmetatable({}, { __index = function(_, key)
            if key == "third" then return NOIR_FLAGS.thirdperson == true end
            if key == "third_dist" then return NOIR_CFG.world.thirdDistance end
            return nil
        end })

        -- hooks and their undo, as shitaro keeps them
        local undo, adopted = {}, {}
        local supervisor = { shared = { fields = {} } }
        function supervisor.adopt(item)
            if item then table.insert(adopted, item) end
            return item
        end
        function supervisor.teardown(callback)
            table.insert(undo, callback)
            return callback
        end
        function supervisor.upvalue(target, index, value)
            local getter = getupvalues or debug and debug.getupvalues
            local setter = setupvalue or debug and debug.setupvalue
            if type(getter) ~= "function" or type(setter) ~= "function" then return false end
            local good, list = pcall(getter, target)
            if not good or type(list) ~= "table" then return false end
            local previous = list[index]
            if not pcall(setter, target, index, value) then return false end
            table.insert(undo, function()
                local again, current = pcall(getter, target)
                if again and type(current) == "table" and current[index] == value then
                    pcall(setter, target, index, previous)
                end
            end)
            return true
        end
        function supervisor.field(target, key, make)
            local original = target[key]
            if original == nil then return nil end
            local replacement = make(original)
            local function write(value)
                local unlocked = false
                if type(setreadonly) == "function" and type(isreadonly) == "function" then
                    local good, locked = pcall(isreadonly, target)
                    if good and locked then unlocked = pcall(setreadonly, target, false) end
                end
                local good = pcall(function() target[key] = value end)
                if unlocked then pcall(setreadonly, target, true) end
                return good
            end
            if type(replacement) == "function" and write(replacement) then
                table.insert(undo, function()
                    if target[key] == replacement then write(original) end
                end)
            end
            return original
        end

        -- ---------- shitaro: third person module ----------
        local third = (function()
            local j, h, b, K = services, { world = settings }, supervisor, modules
local S=h.world;
local o=j.lp;
local t=j.http;
local G=j.workspace;
local i=K.tp_model;
local Y=K.char_resolver;
local O=K.inventory;
local T,x=K.remotes,K.vm_flash;
local p=K.emit_fx;
local A=Enum.CameraMode.LockFirstPerson;
local M=Enum.CameraMode.Classic;
local a=Enum.CameraType.Custom;
local B=table.concat;
local N=math.max;
local I,R,n,E,d,w=type(i)=="table"and type(rawget(i,"ClearPlayerCache"))=="function",{},false,false,false;
local P={};
local function r(L)if type(L)~="string"then return nil;
elseif  L==""then return nil;
end;
local Z,X=pcall(t.JSONDecode,t,L);
if Z then
    if type(X)=="table"then return X;
end;
end;
return nil;
end;
local function t(L)if type(L)~="table"then return"";
end;
local Z={};
for X,q in L,nil,nil do
    local L=type(q)=="table"and q.Position or nil;
    if type(L)=="table"then Z[X]=tostring(q.Sticker).."@"..tostring(L.Rotation)..","..tostring(L.X)..","..tostring(L.Y);
else
    Z[X]=tostring(type(q)=="table"and q.Sticker or q);
end;
end;
return B(Z,";");
end;
local function L(Z)return B({tostring(Z.Identifier),tostring(Z.Name),tostring(Z.Skin),tostring(Z.Float),tostring(Z.StatTrack),tostring(Z.NameTag),t(Z.Stickers)},"|");
end;
local function t()local B={};
for Z=1,3,1 do
    local X=r(o:GetAttribute("Slot"..Z));
    if X then
        B[Z]=X;
    end;
end;
return B;
end;
local function B()local Z;
if type(Y)=="table"then if type(Y.getPlayerCharacter)=="function"then local X,q=pcall(Y.getPlayerCharacter,o);
Z=if X then
    if typeof(q)=="Instance"then q
else
    Z
else
    Z;
else
end;
else
end;
Z=Z or o.Character;
if Z then
    if Z.Parent then
        if Z:GetAttribute("Dead")~=true then
            return Z;
        end;
    end;
end;
return nil;
end;
local Y=j.plain;
local function Z(X,...)task.spawn(Y,X,...);
end;
local function X()if n then
    n=false;
    Y(i.ClearPlayerCache,o);
end;
table.clear(R);
end;
local function q(U)local z,J,y,f,k,g,Q=o:GetAttribute("CurrentEquipped"),o:GetAttribute("Slot1"),o:GetAttribute("Slot2"),o:GetAttribute("Slot3"),o:GetAttribute("Slot5"),o:GetAttribute("HasDefuseKit")==true or o:GetAttribute("HasRescueKit")==true,o:GetAttribute("Team");
local c=U==R.char and J==R.s1 and y==R.s2 and f==R.s3 and k==R.s5 and g==R.kit and Q==R.team;
if c then
    if z==R.raw then
        return;
    end;
end;
R.char=U;
R.raw=z;
R.s1=J;
R.s2=y;
R.s3=f;
R.s5=k;
R.kit=g;
R.team=Q;
f=r(z);
k,g=f and L(f)or nil,f~=nil and f.IsSuppressed==true;
if c then
    if n then
        if k==R.sig then
            if g==R.sup then
                return;
            end;
            R.sup=g;
            J,Q=Y(i.RefreshSuppressorState,o,f);
            if J then
                if Q then
                    return;
                end;
            end;
        end;
    end;
end;
R.sig=k;
R.sup=g;
R.name=f and f.Name or nil;
n=true;
if f then
    Z(i,o,f,t());
else
    Z(i.ClearPlayerCache,o);
    Z(i.RefreshObjectiveKitHolster,o);
    Z(i.RefreshBombHolster,o);
end;
end;
local function t(i)local Y,r=o.Character,G.CurrentCamera;
if Y then
    if r then
        if Y:GetAttribute("Dead")==true then
            return;
        elseif  o:GetAttribute("IsSpectating")==true then
            return;
        end;
    else
        return;
    end;
else
    return;
end;
local G=r.CameraSubject;
if r.CameraType~=a then
    return;
elseif  typeof(G)~="Instance"then return;
elseif  not(G:IsDescendantOf(Y))then
    return;
end;
G=i and N(tonumber(S.third_dist)or 10,0.5)or 0.5;
if o.CameraMaxZoomDistance~=G then
    o.CameraMaxZoomDistance=G;
    o.CameraMinZoomDistance=G;
elseif  o.CameraMinZoomDistance~=G then
    o.CameraMaxZoomDistance=G;
    o.CameraMinZoomDistance=G;
end;
G=i and M or A;
if o.CameraMode~=G then
    o.CameraMode=G;
end;
end;
local function G()local i=type(O)=="table"and rawget(O,"peekCurrentEquippedForMovement")or nil;
if type(i)~="function"then return"MuzzlePart";
end;
local Y,O=pcall(i);
i=Y and type(O)=="table"and O.Properties or nil;
if type(i)=="table"then if i.ShootingOptions=="Dual"then return O.ShootingHand=="Left"and"MuzzlePartL"or"MuzzlePartR";
end;
end;
return"MuzzlePart";
end;
P.on=function()local i=n and S.third==true;
return i;
end;
P.name=function()if n then
    if S.third then
        return R.name;
    end;
end;
return nil;
end;
P.model=function()if n then
    if not(S.third)then
        return nil;
    end;
else
    return nil;
end;
local i=R.char;
local Y=i and(i:FindFirstChild("WeaponModel"));
i=Y and(Y:FindFirstChild("Equipped"));
if i then
    if i:IsA("Model")then
        return i;
    end;
end;
return nil;
end;
P.muzzle=function(i)local Y=P.model();
local O=Y and(Y:FindFirstChild("Interactables"));
if not(O)then
    return nil;
end;
Y=O:FindFirstChild(i or G());
if Y then
    if Y:IsA("BasePart")then
        return Y;
    end;
end;
Y=O:FindFirstChild("MuzzlePart");
if Y then
    if Y:IsA("BasePart")then
        return Y;
    end;
end;
return nil;
end;
P.step=function()local G=S.third==true;
local i=G~=d or G and S.third_dist~=w;
if i then
    local Y;
    Y,d=S.third_dist,G;
    w=Y;
    t(G);
end;
if not(I)then
    return;
end;
i=G and B()or nil;
if not i then
    if n then
        X();
    elseif  next(R)~=nil then
        X();
    end;
    return;
end;
q(i);
end;
h=K.weapon;
K=type(h)=="table"and b.shared.fields[h]or nil;
local G,i=K and K.shoot or(type(h)=="table"and rawget(h,"shoot")or nil),j.getups;
if type(x)=="function"and type(p)=="function"and type(G)=="function"and type(i)=="function"then K,j=pcall(i,G);
if K and type(j)=="table"then for h,Y in j,nil,nil do
    if Y==x then
        b.upvalue(G,h,function(j,h,...)if not(E)then
            if n then
                if S.third then
                    if typeof(j)=="Instance"then if type(h)=="string"then local S=P.muzzle(j.Name);
                    local Y=S and(S:FindFirstChild(h));
                    if Y then
                        pcall(p,Y);
                    end;
                end;
            end;
        end;
    end;
end;
return x(j,h,...);
end);
break;
end;
end;
end;
end;
i=type(T)=="table"and T.VFX or nil;
G=type(i)=="table"and i.CreateCharacterMuzzleFlash or nil;
if type(G)=="table"then if type(G.Listen)=="function"then K,T=pcall(G.Listen,function(j)if type(j)=="table"then if j.UserId==o.UserId then
    E=true;
end;
end;
end);
if K then
    if type(T)=="function"then b.adopt(T);
end;
end;
end;
end;
b.teardown(function()if I then
    X();
end;
if d then
    d=false;
    t(false);
end;
end);
return P;
        end)()

        -- ---------- shitaro: the game switches perspective itself, keep it in third person ----------
        do
            local b, K, S, h = supervisor, modules, settings, nil
h=K.camera;
if type(h)=="table"then if type(h.setPerspective)=="function"then b.field(h,"setPerspective",function(K)return function(X,q,U)if S.third then
    return K(false,q,S.third_dist);
end;
return K(X,q,U);
end;
end);
end;
end;
        end

        -- ---------- shitaro: hide the first person arms and gun while in third person ----------
        local syncViewmodel, restoreViewmodel = (function()
            local b = table.clear
            local i = workspace
            local function trim(list, count)
                for index = #list, count + 1, -1 do list[index] = nil end
                return list
            end
            local function weak() return setmetatable({}, { __mode = "k" }) end
            local h, a, B, N = { HumanoidRootPart = true, Camera = true, ViewmodelLight = true, MuzzlePart = true },
                { SurfaceGui = 1, BillboardGui = 1, Beam = 1, Trail = 1, Highlight = 1, PointLight = 1, SpotLight = 1,
                    SurfaceLight = 1, Smoke = 1, Fire = 1, Sparkles = 1, ParticleEmitter = 2, Decal = 3 },
                { Shirt = "ShirtTemplate", Pants = "PantsTemplate" }, { WeaponModel = true, WeaponAttachments = true }
            local I = NumberSequence.new(1)
            local E, d, w = weak(), weak(), weak()
            local r, Z, X, q = weak(), {}, {}, nil
            local U, z = true, 0
            local S = trim
local function j(T,J)local f=T.Name;
if f=="Left Arm"then return true;
elseif  f=="Right Arm"then return true;
elseif  f=="Glove"then return true;
elseif  f=="Sleeve"then return true;
end;
local k=T.Parent;
while k and k~=J do
    f=k.Name;
    if f=="Left Arm"then return true;
elseif  f=="Right Arm"then return true;
elseif  f=="Arms"then return true;
end;
k=k.Parent;
end;
return false;
end;
local function T(J,f)local k=J.Parent;
while k and k~=f do
    if N[k.Name]then
        if k.Parent==f then
            return true;
        end;
    end;
    k=k.Parent;
end;
return false;
end;
local function N()local J=i.CurrentCamera;
if J~=q then
    for i=#X,1,-1 do
        X[i]:Disconnect();
        X[i]=nil;
    end;
    q,U=J,true;
    if J then
        local function i()U=true;
    end;
    X[1]=J.ChildAdded:Connect(i);
    X[2]=J.ChildRemoved:Connect(i);
end;
end;
if U then
    U=false;
    local i=0;
    if J then
        local f=J:GetChildren();
        for J=1,#f,1 do
            local k=f[J];
            if k:IsA("Model")then
                i+=1;
                Z[i]=k;
            else
            end;
        end;
    else
    end;
    S(Z,i);
end;
return Z;
end;
local function i(J,f)local k,g=r[J];
if k then
    g=k;
else
    g={parts={},texs={},arms={},vis={},cloth={},dirty=true};
    r[J]=g;
    local function k()g.dirty=true;
end;
g.added=J.DescendantAdded:Connect(k);
g.gone=J.DescendantRemoving:Connect(k);
end;
if g.dirty then
    g.dirty=false;
    g.arm_tops=nil;
    g.tool_tops=nil;
    local k,Q,c,H,_=g.parts,g.texs,g.arms,g.vis,g.cloth;
    b(c);
    local b,s,F,v,u=J:GetDescendants(),0,0,0,0;
    for V=1,#b,1 do
        local e=b[V];
        if not(f)then
            if T(e,J)then
                continue;
            end;
        end;
        if e:IsA("BasePart")then
            V=e.Name;
            if f then
                if h[V]then
                else
                    s+=1;
                    k[s]=e;
                    c[e]=j(e,J);
                end;
            else
                if V~="HumanoidRootPart"then if V~="CameraPart"then local j=s+1;
                k[j]=e;
                s=j;
            else
            end;
        else
        end;
    end;
else
    if e:IsA("Texture")then
        F+=1;
        Q[F]=e;
    else
        if f then
            if a[e.ClassName]then
                v+=1;
                H[v]=e;
            else
            end;
        else
            if e.ClassName=="Decal"then v+=1;
            H[v]=e;
        else
            if B[e.ClassName]then
                u+=1;
                _[u]=e;
            else
            end;
        end;
    end;
end;
end;
end;
S(k,s);
S(Q,F);
S(H,v);
S(_,u);
end;
return g;
end;
local function j()for h,b in r,nil,nil do
    if not(h.Parent)then
        if b.added then
            b.added:Disconnect();
        end;
        if b.gone then
            b.gone:Disconnect();
        end;
        r[h]=nil;
    end;
end;
end;
local function T(J,f)local k=E[J];
if k then
    k.gen=f;
else
    E[J]={t=J.Transparency,gen=f};
end;
if J.Transparency~=1 then
    J.Transparency=1;
end;
end;
local function J(f)local k=E[f];
if not(k)then
    return;
end;
E[f]=nil;
if f.Parent then
    f.Transparency=k.t;
end;
end;
local function f(k,g)local Q=d[k];
if Q then
    Q.gen=g;
else
    d[k]={t=k.Transparency,gen=g};
end;
if k.Transparency<1 then
    k.Transparency=1;
end;
end;
local function k(g)local Q=d[g];
if not(Q)then
    return;
end;
d[g]=nil;
if g.Parent then
    g.Transparency=Q.t;
end;
end;
local function g(Q,c)local H=a[Q.ClassName];
if not(H)then
    return;
end;
local a=w[Q];
if a then
    a.gen=c;
else
    a={k=H,gen=c};
    if H==3 then
        a.t=Q.Transparency;
    else
        a.e=Q.Enabled;
        if H==2 then
            a.t=Q.Transparency;
        end;
    end;
    w[Q]=a;
end;
if H==3 then
    if Q.Transparency<1 then
        Q.Transparency=1;
    end;
else
    if Q.Enabled then
        Q.Enabled=false;
    end;
    if H==2 then
        if Q.Transparency~=I then
            Q.Transparency=I;
        end;
    end;
end;
end;
local function a(I)local Q=w[I];
if not(Q)then
    return;
end;
w[I]=nil;
if not(I.Parent)then
    return;
end;
if Q.k==3 then
    I.Transparency=Q.t;
else
    if Q.k==2 then
        I.Transparency=Q.t;
    end;
    I.Enabled=Q.e;
end;
end;

            local function sync() -- the third person branch of shitaro's chams sync
                local on = settings.third
                if not on and next(E) == nil and next(d) == nil and next(w) == nil then return end
                local list = N()
                z += 1
                local generation = z
                if on then
                    for _, model in list do
                        local scanned = i(model, true)
                        for _, part in scanned.parts do T(part, generation) end
                        for _, texture in scanned.texs do f(texture, generation) end
                        for _, effect in scanned.vis do g(effect, generation) end
                    end
                end
                for part, saved in E do if saved.gen ~= generation then J(part) end end
                for texture, saved in d do if saved.gen ~= generation then k(texture) end end
                for effect, saved in w do if saved.gen ~= generation then a(effect) end end
                j()
            end
            local function restore()
                for part in E do J(part) end
                for texture in d do k(texture) end
                for effect in w do a(effect) end
                for index = #X, 1, -1 do X[index]:Disconnect(); X[index] = nil end
                for model, saved in r do
                    if saved.added then saved.added:Disconnect() end
                    if saved.gone then saved.gone:Disconnect() end
                    r[model] = nil
                end
                q, U = nil, true
            end
            return sync, restore
        end)()

        -- ---------- shitaro: bullet tracers start at the third person muzzle and end at the real hit ----------
        local shot = (function()
            local S, K, j = modules, supervisor, services
            local t, G, M, a = third, { tracers = false }, math.abs, nil
            local i = { items = {}, head = 1, tail = 0 }
            function i:count() return self.tail - self.head + 1 end
            function i:peek() return self.items[self.head] end
            function i:push(item)
                self.tail += 1
                self.items[self.tail] = item
            end
            function i:shift()
                if self.head > self.tail then return end
                self:remove(self.head)
            end
            function i:remove(index)
                table.remove(self.items, index)
                self.tail -= 1
            end
            local T, E, o, d
local function O(p)while true do
    local A=i:peek();
    if A then
        if p-A.time<=0.75 then
            break;
        end;
    else
        break;
    end;
    i:shift();
end;
while i:count()>64 do
    i:shift();
end;
end;
local function p(A,a)O((os.clock()));
local B=i.items;
for I=i.head,i.tail,1 do
    local P=B[I].packet;
    if type(P)=="table"then if type(P.Distance)=="number"then if typeof(P.Direction)=="Vector3"then if M(P.Distance-A)<=0.001 then
        if(P.Direction-a).Magnitude<=1.0E-5 then
            i:remove(I);
            return P;
        end;
    end;
end;
end;
end;
end;
return nil;
end;
local function Y(x,N)local I=x.Hits;
if type(I)~="table"then return nil,nil;
end;
local P;
for r=#I,1,-1 do
    local L=I[r];
    if L and typeof(L.Position)=="Vector3"then P=L.Position;
    break;
end;
end;
P=P or(if typeof(x.Origin)=="Vector3"then if typeof(x.Direction)=="Vector3"then if type(x.Distance)=="number"then if x.Distance>0 then
    x.Origin+x.Direction*x.Distance
else
    P
else
    P
else
    P
else
    P);
    if not(P)then
        return nil,nil;
    end;
    I=P-N;
    N=I.Magnitude;
    if N<0.05 then
        return nil,nil;
    end;
    return N,I/N;
end;
local x;
do
    local N=S.tracer_fx;
    if type(N)=="function"then local function I(P,r,L,...)if t.on()then
        local X=t.muzzle();
        r=if X then
            X.Position
        else
            r;
        else
        end;
        if typeof(P)=="number"then if P>0 then
            if typeof(r)=="Vector3"then if typeof(L)=="Vector3"then if M(L.Magnitude-1)<=0.02 then
                local M=p(P,L);
                if M then
                    if G.tracers then
                        pcall(a,r,M);
                    end;
                    local p,a=Y(M,r);
                    if p then
                        if a then
                            return N(p,r,a,...);
                        end;
                    end;
                end;
            end;
        end;
    end;
end;
end;
return N(P,r,L,...);
end;
T=S.weapon;
E=type(T)=="table"and rawget(T,"shoot")or nil;
if type(E)=="function"and type(j.getups)=="function"then o,d=pcall(j.getups,E);
if o and type(d)=="table"then for o,Y in d,nil,nil do
    if Y==N then
        if K.upvalue(E,o,I)then
            x=E;
        else
        end;
        break;
    end;
end;
else
end;
else
end;
else
end;
end;

            return function(packet) -- called with every bullet packet the game creates
                if x and t.on() then
                    O(os.clock())
                    if type(packet) == "table" and typeof(packet.Origin) == "Vector3" and typeof(packet.Direction) == "Vector3"
                        and type(packet.Distance) == "number" and packet.Distance > 0 then
                        i:push({ packet = packet, time = os.clock() })
                    end
                end
            end
        end)()

        local heartbeat = RunService.Heartbeat:Connect(function()
            local good, err = pcall(third.step)
            if not good then warn("[NoirThird]", err) end
        end)
        local binding = "NoirThirdHands"
        RunService:BindToRenderStep(binding, Enum.RenderPriority.Last.Value + 1, syncViewmodel)

        globals.NoirThird = {
            shot = shot,
            muzzle = function(name) return third.muzzle(name) end,
            unload = function()
                heartbeat:Disconnect()
                RunService:UnbindFromRenderStep(binding)
                restoreViewmodel()
                for index = #undo, 1, -1 do pcall(undo[index]) end
                for _, item in adopted do
                    if type(item) == "function" then pcall(item) end
                end
                globals.NoirThird = nil
            end,
        }
    end
    install()
end
-- ===== end of Noir Third Person =====

-- ===== Noir Menu: Insert (or the N button) opens it; window, button, bar and key list are draggable =====
do
    -- Stop: getgenv().NoirMenu.unload()
    if globals.NoirMenu then globals.NoirMenu.unload() end
    local UserInputService = game:GetService("UserInputService") -- OK
    local HttpService = game:GetService("HttpService")           -- OK
    local RunService = game:GetService("RunService")             -- OK
    local TweenService = game:GetService("TweenService")         -- OK
    local Stats = game:GetService("Stats")                       -- OK

    local FOLDER = "noir_bloxstrike"
    local HINTS = {
        silent = "bullets go to the enemy nearest your crosshair",
        autoshoot = "fires by itself while silent aim has a target",
        wall = "also targets through walls your gun can pierce",
        norecoil = "camera does not kick when you shoot",
        nospread = "no bullet spread on your side",
        fovcircle = "shows the silent aim fov (hidden from 80 deg)",
        trigger = "shoots when the crosshair is on an enemy",
        esp = "boxes, health and off-screen arrows",
        bomb = "C4 marker and defuse timer",
        noflash = "flashbangs do nothing", nosmoke = "smokes never spawn for you",
        bhop = "hold jump to hop", reload = "reloads when the magazine runs low",
        autoplant = "hold C4 on a site", autodefuse = "stand within 5 studs as CT",
        autobuy = "buys your list when the buy window opens",
        fov = "camera field of view, scope zoom untouched",
        fullbright = "flat bright lighting, no shadows", nofog = "removes fog and haze", time = "local time of day",
    }
    local THEME = {
        bg = Color3.fromRGB(20, 19, 22), side = Color3.fromRGB(14, 13, 16), card = Color3.fromRGB(29, 28, 32),
        field = Color3.fromRGB(45, 43, 49), hover = Color3.fromRGB(60, 57, 65), line = Color3.fromRGB(52, 49, 57),
        text = Color3.fromRGB(238, 232, 218), dim = Color3.fromRGB(142, 136, 148),
    }
    local ui = { key = Enum.KeyCode.Insert, accent = Color3.fromRGB(232, 176, 75), watermark = true, scale = "auto",
        keylist = true, toasts = true }

    local connections, painters = {}, {}
    local controls = {} -- id -> { get, set }, everything here goes into configs
    local binds = {}    -- flag -> { key = KeyCode?, hold = boolean }
    local listening, sliding, drag = nil, nil, nil
    local entries, sectionTab, tabOrder = {}, {}, {} -- for search
    local building = nil
    local featureNames, featureOrder = {}, {}

    local function painter(fn) table.insert(painters, fn) fn() end
    local function cap(text) return (string.gsub(text, "^%l", string.upper)) end
    local function repaint() for _, fn in painters do fn() end end
    local function onAccent() -- readable color on top of the accent
        local c = ui.accent
        return (c.R * 0.3 + c.G * 0.59 + c.B * 0.11) > 0.65 and THEME.bg or Color3.new(1, 1, 1)
    end

    -- ---------- primitives ----------
    local function make(class, parent, props)
        local obj = Instance.new(class)
        for key, value in props do obj[key] = value end
        obj.Parent = parent
        return obj
    end
    local order = 0
    local function row(class, parent, props)
        order += 1
        props.LayoutOrder = order
        return make(class, parent, props)
    end
    local function round(parent, radius)
        make("UICorner", parent, { CornerRadius = UDim.new(0, radius or 8) })
        return parent
    end
    local function outline(parent, color, transparency)
        return make("UIStroke", parent, {
            Color = color or THEME.line, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end
    local function pad(parent, x, top, bottom)
        make("UIPadding", parent, {
            PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x),
            PaddingTop = UDim.new(0, top), PaddingBottom = UDim.new(0, bottom or top),
        })
    end
    local function list(parent, padding)
        make("UIListLayout", parent, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, padding) })
    end
    local function frame(parent, props, class)
        local f = (class or make)("Frame", parent, { BorderSizePixel = 0, BackgroundColor3 = THEME.card })
        for key, value in props do f[key] = value end
        return f
    end
    local function label(parent, props, class)
        local t = (class or make)("TextLabel", parent, {
            BackgroundTransparency = 1, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
            TextColor3 = THEME.text, TextXAlignment = Enum.TextXAlignment.Left,
        })
        for key, value in props do t[key] = value end
        return t
    end
    local function button(parent, props, class)
        local b = (class or make)("TextButton", parent, {
            BorderSizePixel = 0, AutoButtonColor = false, BackgroundColor3 = THEME.field,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.text, Text = "",
        })
        for key, value in props do b[key] = value end
        return b
    end
    local function tween(obj, props, time)
        TweenService:Create(obj, TweenInfo.new(time or 0.16, Enum.EasingStyle.Quad), props):Play()
    end
    local function hover(b, base, over)
        b.MouseEnter:Connect(function() tween(b, { BackgroundColor3 = over }) end)
        b.MouseLeave:Connect(function() tween(b, { BackgroundColor3 = base }) end)
    end
    local function pressed(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
    end

    -- ---------- screen ----------
    local gui = Instance.new("ScreenGui")
    gui.Name = "NoirMenu"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1100
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local ok = pcall(function()
        gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") -- VERIFY: gethui
    end)
    if not ok then gui.Parent = localPlayer:WaitForChild("PlayerGui") end

    -- full screen layer (top bar and notch included) for the things you drag around
    local float = Instance.new("ScreenGui")
    float.Name = "NoirFloat"
    float.ResetOnSpawn = false
    float.DisplayOrder = 1101
    float.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    float.IgnoreGuiInset = true
    pcall(function() float.ScreenInsets = Enum.ScreenInsets.None end) -- OK
    float.Parent = gui.Parent

    -- keep a dragged element on screen, top-left wins if it does not fit
    local function clampToScreen(target)
        local layer = target:FindFirstAncestorOfClass("ScreenGui") or gui
        local screen, size = layer.AbsoluteSize, target.AbsoluteSize
        local at = target.AbsolutePosition - layer.AbsolutePosition -- position inside its own layer
        local dx = math.max(math.min(0, screen.X - (at.X + size.X)), -at.X)
        local dy = math.max(math.min(0, screen.Y - (at.Y + size.Y)), -at.Y)
        if dx ~= 0 or dy ~= 0 then
            local p = target.Position
            target.Position = UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset + dy)
        end
    end

    local movable = {} -- config id -> { object, default position }
    -- drag "target" by "handle"; a press without movement counts as a click
    local function draggable(id, handle, target, click)
        movable[id] = { target = target, home = target.Position }
        if handle == target then
            local grow = make("UIScale", target, { Scale = 1 })
            handle.InputBegan:Connect(function(input)
                if pressed(input) then tween(grow, { Scale = 1.12 }, 0.08) end
            end)
            handle.InputEnded:Connect(function(input)
                if pressed(input) then tween(grow, { Scale = 1 }, 0.12) end
            end)
        end
        handle.InputBegan:Connect(function(input)
            if pressed(input) then
                drag = { input = input, target = target, start = input.Position, origin = target.Position,
                    moved = false, click = click }
            end
        end)
        controls["pos." .. id] = {
            get = function()
                local p = target.Position
                return { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
            end,
            set = function(v)
                if type(v) ~= "table" then return end
                for index = 1, 4 do
                    if type(v[index]) ~= "number" then return end
                end
                target.Position = UDim2.new(v[1], v[2], v[3], v[4])
                task.defer(clampToScreen, target)
            end,
        }
    end

    -- floating N button
    local open = button(float, {
        Position = UDim2.new(0, 12, 0.3, 0), Size = UDim2.fromOffset(46, 46), Text = "N",
        Font = Enum.Font.Garamond, TextSize = 26, BackgroundColor3 = THEME.bg,
    })
    round(open, 23)
    local openStroke = outline(open, ui.accent, 0.35)
    local ring = round(frame(open, {
        Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1,
    }), 19)
    local ringStroke = outline(ring, ui.accent, 0.75)
    painter(function() ringStroke.Color = ui.accent end)
    painter(function() open.TextColor3, openStroke.Color = ui.accent, ui.accent end)

    -- status bar
    local mark = round(button(float, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -70, 0, 10), Size = UDim2.fromOffset(250, 34),
        BackgroundColor3 = THEME.bg, BackgroundTransparency = 0.05,
    }), 17)
    local markStroke = outline(mark, ui.accent, 0.6)
    local brand = label(mark, {
        Position = UDim2.fromOffset(14, 0), Size = UDim2.new(0, 40, 1, 0), Text = "Noir",
        Font = Enum.Font.Garamond, TextSize = 20,
    })
    local divider = frame(mark, { Position = UDim2.fromOffset(58, 9), Size = UDim2.fromOffset(1, 16), BackgroundColor3 = THEME.line })
    local function stat(x, width)
        return label(mark, {
            Position = UDim2.fromOffset(x, 0), Size = UDim2.new(0, width, 1, 0), RichText = true,
            Font = Enum.Font.GothamBold, TextSize = 14, Text = "",
        })
    end
    local fpsText, pingText = stat(68, 52), stat(182, 60)
    local graph = {}
    for index = 1, 12 do
        graph[index] = frame(mark, {
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(122 + (index - 1) * 4, 25),
            Size = UDim2.fromOffset(2, 2),
        })
    end
    painter(function()
        brand.TextColor3, markStroke.Color = ui.accent, ui.accent
        for index, bar in graph do
            bar.BackgroundColor3 = ui.accent
            bar.BackgroundTransparency = 0.7 - index * 0.055 -- older samples fade out
        end
    end)

    local history = {}
    local function showStats(fps, ping)
        local unit = '<font size="9" color="#8e8894"> %s</font>'
        fpsText.Text = fps .. string.format(unit, "fps")
        local color = ping < 90 and "#7fd48a" or ping < 170 and "#e8b04b" or "#e8685b"
        pingText.Text = string.format('<font color="%s">%d</font>', color, ping) .. string.format(unit, "ms")
        table.insert(history, fps)
        if #history > #graph then table.remove(history, 1) end
        for index, bar in graph do
            local sample = history[#history - #graph + index]
            bar.Size = UDim2.fromOffset(2, sample and math.clamp(sample / 60, 0.1, 1) * 16 or 2)
        end
    end

    -- keybind list
    local keys = label(float, {
        Position = UDim2.new(0, 12, 0.3, 48), Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = THEME.bg, BackgroundTransparency = 0.08, Visible = false, Active = true,
        RichText = true, TextSize = 11, TextYAlignment = Enum.TextYAlignment.Top,
    })
    round(keys, 8)
    outline(keys)
    pad(keys, 10, 7, 8)

    local toasts = make("Frame", gui, {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(210, 220),
        BackgroundTransparency = 1,
    })
    make("UIListLayout", toasts, {
        SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5), VerticalAlignment = Enum.VerticalAlignment.Bottom,
    })

    -- ---------- window ----------
    local window = frame(gui, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(580, 410), BackgroundColor3 = THEME.bg, Visible = false, Active = true,
    })
    round(window, 12)
    outline(window, THEME.line)
    -- fit the area the gui really gets (the top bar inset makes it shorter than the viewport)
    local function fitScale()
        local area = gui.AbsoluteSize
        if area.X <= 0 or area.Y <= 0 then return 1 end
        return math.clamp(math.min(area.X / 600, area.Y / 425), 0.4, 1)
    end
    local autoScale = fitScale()
    local scale = make("UIScale", window, { Scale = autoScale })
    local function targetScale()
        return ui.scale == "auto" and autoScale or tonumber((string.sub(ui.scale, 1, -2))) or 1
    end
    table.insert(connections, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() -- OK
        autoScale = fitScale()
        scale.Scale = targetScale()
    end))
    -- Modal button frees the mouse in first person while the menu is open
    make("TextButton", window, { Modal = true, Size = UDim2.fromOffset(0, 0), Text = "", BackgroundTransparency = 1 })

    local sidebar = round(frame(window, { Size = UDim2.new(0, 118, 1, 0), BackgroundColor3 = THEME.side }), 14)
    frame(window, { Position = UDim2.fromOffset(104, 0), Size = UDim2.new(0, 14, 1, 0), BackgroundColor3 = THEME.side })

    local header = make("Frame", window, { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Active = true })
    label(header, {
        Position = UDim2.fromOffset(16, 10), Size = UDim2.fromOffset(90, 28), Text = "Noir",
        Font = Enum.Font.Garamond, TextSize = 30,
    })
    local lamp = round(frame(header, { Position = UDim2.fromOffset(17, 40), Size = UDim2.fromOffset(26, 2) }), 1)
    painter(function() lamp.BackgroundColor3 = ui.accent end)

    -- venetian blinds: light through slats, the one decoration
    for index = 0, 5 do
        local slat = frame(header, {
            Position = UDim2.fromOffset(126, 8 + index * 6), Size = UDim2.new(1, -140, 0, 2),
            BackgroundTransparency = 0.72 + index * 0.045,
        })
        make("UIGradient", slat, {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.85), NumberSequenceKeypoint.new(1, 1),
            }),
        })
        painter(function() slat.BackgroundColor3 = ui.accent end)
    end
    local title = label(header, {
        Position = UDim2.fromOffset(130, 10), Size = UDim2.fromOffset(150, 28), Text = "",
        Font = Enum.Font.Garamond, TextSize = 24, ZIndex = 2,
    })

    local searchBox = round(make("TextBox", window, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -46, 0, 10), Size = UDim2.fromOffset(150, 28),
        BackgroundColor3 = THEME.card, BorderSizePixel = 0, TextColor3 = THEME.text, PlaceholderColor3 = THEME.dim,
        Font = Enum.Font.GothamMedium, TextSize = 12, Text = "", PlaceholderText = "Search", ClearTextOnFocus = false,
    }), 14)
    local close = round(button(window, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(28, 28),
        Text = "×", TextSize = 18, TextColor3 = THEME.dim, BackgroundColor3 = THEME.card,
    }), 14)
    hover(close, THEME.card, THEME.hover)

    local side = make("Frame", window, {
        Position = UDim2.fromOffset(8, 56), Size = UDim2.new(0, 102, 1, -96), BackgroundTransparency = 1,
    })
    list(side, 2)
    round(make("ImageLabel", window, {
        Position = UDim2.new(0, 10, 1, -34), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = THEME.field,
        BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. localPlayer.UserId .. "&w=48&h=48",
    }), 13)
    label(window, {
        Position = UDim2.new(0, 41, 1, -29), Size = UDim2.fromOffset(70, 16), Text = localPlayer.DisplayName,
        TextSize = 10, TextColor3 = THEME.dim, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local footer = label(window, {
        Position = UDim2.new(0, 128, 1, -20), Size = UDim2.new(1, -136, 0, 16), Text = "", TextColor3 = THEME.dim, TextSize = 10,
    })

    -- ---------- widgets ----------
    local pages, current = {}, nil
    local function select(name)
        if current == name then return end
        current = name
        repaint()
    end
    local function tab(name)
        building = name
        table.insert(tabOrder, name)
        local tabButton = round(button(side, {
            Size = UDim2.new(1, 0, 0, 32), Text = "     " .. cap(name), BackgroundColor3 = THEME.card,
            TextXAlignment = Enum.TextXAlignment.Left, TextSize = 13,
        }, row), 8)
        local edge = round(frame(tabButton, { Position = UDim2.new(0, 7, 0.5, -3), Size = UDim2.fromOffset(6, 6) }), 3)
        local page = make("ScrollingFrame", window, {
            Position = UDim2.fromOffset(126, 52), Size = UDim2.new(1, -134, 1, -74), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = THEME.dim, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
        })
        local columns = {}
        for index = 1, 2 do
            columns[index] = make("Frame", page, {
                Position = UDim2.new((index - 1) * 0.5, index == 1 and 1 or 3, 0, 1),
                Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
            })
            list(columns[index], 8)
        end
        pages[name] = page
        painter(function()
            local active = current == name
            page.Visible, edge.Visible = active, active
            if active then title.Text = cap(name) end
            edge.BackgroundColor3 = ui.accent
            tabButton.TextColor3 = active and THEME.text or THEME.dim
            tabButton.BackgroundTransparency = active and 0 or 1
        end)
        tabButton.Activated:Connect(function() select(name) end)
        return columns[1], columns[2]
    end

    local function section(column, name)
        local box = round(frame(column, {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, row), 10)
        sectionTab[box] = building
        pad(box, 10, 8, 10)
        list(box, 5)
        label(box, {
            Size = UDim2.new(1, 0, 0, 20), Text = cap(string.lower(name)),
            Font = Enum.Font.Garamond, TextSize = 18,
        }, row)
        return box
    end

    local function register(holder, name, box)
        if sectionTab[box] then table.insert(entries, { frame = holder, text = string.lower(name), box = box }) end
    end

    local function blank(parent, height) -- transparent row; height 0 = grows with its content
        return make("Frame", parent, {
            Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, LayoutOrder = (function() order += 1 return order end)(),
            AutomaticSize = height == 0 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
        })
    end

    -- labelled switch
    local function check(parent, id, name, get, set, reserve)
        local line = blank(parent, 26)
        local hit = button(line, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
        local text = label(hit, { Size = UDim2.new(1, -(36 + (reserve or 0)), 1, 0), Text = cap(name), TextTruncate = Enum.TextTruncate.AtEnd })
        local pill = round(frame(hit, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(30, 16),
        }), 8)
        local knob = round(frame(pill, { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(12, 12) }), 6)
        local shown = nil
        painter(function()
            local on = get() == true
            local state = tostring(on) .. ui.accent:ToHex()
            if state == shown then return end
            shown = state
            text.TextColor3 = on and THEME.text or THEME.dim
            tween(pill, { BackgroundColor3 = on and ui.accent or THEME.field })
            tween(knob, {
                Position = UDim2.fromOffset(on and 16 or 2, 2),
                BackgroundColor3 = on and THEME.bg or THEME.dim,
            })
        end)
        hit.Activated:Connect(function() set(not get()) end)
        controls[id] = { get = get, set = function(v) if type(v) == "boolean" then set(v) end end }
        register(line, name, parent)
        return line
    end

    local function setFlag(flag, value)
        if NOIR_FLAGS[flag] == value then return end
        NOIR_FLAGS[flag] = value
        repaint()
        if NOIR_HOOKS[flag] then pcall(NOIR_HOOKS[flag], value) end
    end

    local toastOrder = 0
    local function toast(message)
        if not ui.toasts then return end
        toastOrder += 1
        local slot = make("Frame", toasts, { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = toastOrder })
        local card = round(frame(slot, { Position = UDim2.fromScale(1.1, 0), Size = UDim2.fromScale(1, 1), BackgroundColor3 = THEME.bg }), 8)
        outline(card)
        round(frame(card, { Position = UDim2.new(0, 8, 0.5, -7), Size = UDim2.fromOffset(3, 14), BackgroundColor3 = ui.accent }), 2)
        label(card, { Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -24, 1, 0), Text = message, TextSize = 11 })
        tween(card, { Position = UDim2.fromScale(0, 0) }, 0.2)
        task.delay(1.7, function()
            if not card.Parent then return end
            tween(card, { Position = UDim2.fromScale(1.1, 0) }, 0.25)
            task.wait(0.25)
            slot:Destroy()
        end)
    end
    local function keyToggle(flag, value)
        if NOIR_FLAGS[flag] == value then return end
        setFlag(flag, value)
        toast((featureNames[flag] or flag) .. (value and ": on" or ": off"))
    end

    -- feature switch with a key: click the chip to bind (Backspace clears), right click switches toggle/hold
    local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled -- OK
    local function feature(parent, flag, name)
        local line = check(parent, flag, name, function() return NOIR_FLAGS[flag] end,
            function(v) setFlag(flag, v) end, not touchOnly and 46 or 0)
        featureNames[flag] = name
        table.insert(featureOrder, flag)
        line.MouseEnter:Connect(function() footer.Text = HINTS[flag] or "" end)
        line.MouseLeave:Connect(function() footer.Text = "" end)
        local bind = { key = nil, hold = false }
        binds[flag] = bind
        local chip = round(button(line, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -36, 0.5, 0), Size = UDim2.fromOffset(40, 18),
            TextSize = 9, TextTruncate = Enum.TextTruncate.AtEnd,
        }), 4)
        chip.Visible = not touchOnly
        local waiting = false
        painter(function()
            chip.Text = waiting and "..." or bind.key and ((bind.hold and "H " or "") .. bind.key.Name) or "-"
            chip.TextColor3 = (waiting or bind.key) and THEME.text or THEME.dim
        end)
        chip.Activated:Connect(function()
            if listening then listening(nil, true) end
            waiting = true
            listening = function(key, aborted)
                waiting = false
                if not aborted then bind.key = key end
                repaint()
            end
            repaint()
        end)
        chip.MouseButton2Click:Connect(function() bind.hold = not bind.hold repaint() end)
        controls["bind:" .. flag] = {
            get = function() return { key = bind.key and bind.key.Name, hold = bind.hold } end,
            set = function(v)
                if type(v) ~= "table" then return end
                local good, key = pcall(function() return Enum.KeyCode[v.key] end)
                bind.key, bind.hold = good and key or nil, v.hold == true
                repaint()
            end,
        }
    end

    -- gradient: optional function returning a ColorSequence painted on the track (color picker)
    local function slider(parent, id, name, target, field, min, max, decimals, suffix, changed, gradient)
        local line = blank(parent, 36)
        label(line, { Size = UDim2.new(0.65, 0, 0, 16), Text = cap(name) })
        local value = label(line, {
            Position = UDim2.fromScale(0.65, 0), Size = UDim2.new(0.35, 0, 0, 16),
            TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.dim, TextSize = 11,
        })
        local hit = button(line, { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1 })
        local track = round(frame(hit, {
            Position = UDim2.new(0, 5, 0.5, -2), Size = UDim2.new(1, -10, 0, 5),
            BackgroundColor3 = gradient and Color3.new(1, 1, 1) or THEME.field,
        }), 3)
        local fill = round(frame(track, { BackgroundTransparency = gradient and 1 or 0 }), 3)
        round(frame(fill, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(14, 14),
            BackgroundColor3 = THEME.text,
        }), 6)
        local colors = gradient and make("UIGradient", track, {})
        local format = "%." .. decimals .. "f" -- suffix goes after the number: a raw "%" inside the format string is a conversion specifier and throws "missing argument #3"
        painter(function()
            fill.Size = UDim2.fromScale(math.clamp((target[field] - min) / (max - min), 0, 1), 1)
            fill.BackgroundColor3 = ui.accent
            value.Text = string.format(format, target[field]) .. (suffix or "")
            if colors then colors.Color = gradient() end
        end)
        local function set(v)
            if type(v) ~= "number" then return end
            local step = 10 ^ decimals
            target[field] = math.clamp(math.floor(v * step + 0.5) / step, min, max)
            if changed then changed() end
            repaint()
        end
        hit.InputBegan:Connect(function(input)
            if not pressed(input) then return end
            sliding = function(x)
                set(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1))
            end
            sliding(input.Position.X)
        end)
        if id then controls[id] = { get = function() return target[field] end, set = set } end
        register(line, name, parent)
    end

    local function fieldHead(holder, text)
        local head = round(button(holder, { Size = UDim2.new(1, 0, 0, 24) }, row), 6)
        local caption = label(head, { Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -40, 1, 0), Text = cap(text), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd })
        hover(head, THEME.field, THEME.hover)
        return head, caption
    end

    -- dropdown that unfolds inside its section; refresh(options) swaps the list
    local function segmented(parent, id, name, target, field, options)
        local line = blank(parent, 40)
        label(line, { Size = UDim2.new(1, 0, 0, 14), Text = cap(name) })
        local strip = round(frame(line, {
            Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = THEME.field,
        }), 11)
        local items = {}
        for index, option in options do
            local item = round(button(strip, {
                Position = UDim2.new((index - 1) / #options, 2, 0, 2), Size = UDim2.new(1 / #options, -4, 1, -4),
                Text = #option <= 2 and string.upper(option) or cap(option), TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd,
            }), 9)
            item.Activated:Connect(function() target[field] = option repaint() end)
            items[option] = item
        end
        painter(function()
            for option, item in items do
                local on = option == target[field]
                item.BackgroundColor3 = ui.accent
                item.BackgroundTransparency = on and 0 or 1
                item.TextColor3 = on and onAccent() or THEME.dim
            end
        end)
        if id then
            controls[id] = {
                get = function() return target[field] end,
                set = function(v)
                    if table.find(options, v) then target[field] = v repaint() end
                end,
            }
        end
        register(line, name, parent)
    end

    local function choice(parent, id, name, target, field, options)
        if #options >= 2 and #options <= 3 then
            return segmented(parent, id, name, target, field, options)
        end
        local holder = blank(parent, 0)
        list(holder, 3)
        local head, caption = fieldHead(holder, name)
        local arrow = label(head, {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0, 14, 1, 0),
            Text = "▼", TextSize = 8, TextColor3 = THEME.dim, TextXAlignment = Enum.TextXAlignment.Right,
        })
        local drop = blank(holder, 0)
        drop.Visible = false
        list(drop, 2)
        local items = {}
        painter(function()
            caption.Text = cap(name) .. ":  " .. tostring(target[field] or "-")
            arrow.Text = drop.Visible and "▲" or "▼"
            for option, item in items do
                item.TextColor3 = option == target[field] and ui.accent or THEME.dim
            end
        end)
        local function set(v)
            if not table.find(options, v) then return end
            target[field] = v
            drop.Visible = false
            repaint()
        end
        local function refresh(new)
            options = new
            for _, item in items do item:Destroy() end
            table.clear(items)
            for _, option in options do
                local item = round(button(drop, {
                    Size = UDim2.new(1, 0, 0, 20), Text = option, BackgroundColor3 = THEME.bg, TextSize = 11,
                    TextColor3 = option == target[field] and ui.accent or THEME.dim,
                }, row), 5)
                hover(item, THEME.bg, THEME.hover)
                item.Activated:Connect(function() set(option) end)
                items[option] = item
            end
        end
        refresh(options)
        head.Activated:Connect(function() drop.Visible = not drop.Visible repaint() end)
        if id then controls[id] = { get = function() return target[field] end, set = set } end
        register(holder, name, parent)
        return refresh
    end

    local function colorPicker(parent, id, name, target, field)
        local holder = blank(parent, 0)
        list(holder, 4)
        local head = fieldHead(holder, name)
        local swatch = round(frame(head, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0), Size = UDim2.fromOffset(28, 12),
        }), 4)
        outline(swatch)
        local panel = blank(holder, 0)
        panel.Visible = false
        list(panel, 4)
        local hsv = {}
        local function read()
            local h, s, v = target[field]:ToHSV()
            hsv.h, hsv.s, hsv.v = math.floor(h * 360 + 0.5), math.floor(s * 100 + 0.5), math.floor(v * 100 + 0.5)
        end
        read()
        local function write() target[field] = Color3.fromHSV(hsv.h / 360, hsv.s / 100, hsv.v / 100) end
        painter(function() swatch.BackgroundColor3 = target[field] end)
        slider(panel, nil, "hue", hsv, "h", 0, 360, 0, nil, write, function()
            local points = {}
            for index = 0, 6 do
                table.insert(points, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV(index / 6, 1, 1)))
            end
            return ColorSequence.new(points)
        end)
        slider(panel, nil, "saturation", hsv, "s", 0, 100, 0, "%", write, function()
            return ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(hsv.h / 360, 1, 1))
        end)
        slider(panel, nil, "brightness", hsv, "v", 0, 100, 0, "%", write, function()
            return ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(hsv.h / 360, hsv.s / 100, 1))
        end)
        head.Activated:Connect(function() panel.Visible = not panel.Visible end)
        controls[id] = {
            get = function() return target[field]:ToHex() end,
            set = function(hex)
                local good, color = pcall(Color3.fromHex, hex)
                if not good then return end
                target[field] = color
                read()
                repaint()
            end,
        }
        register(holder, name, parent)
    end

    local function action(parent, name, fn)
        local b = round(button(parent, { Size = UDim2.new(1, 0, 0, 28), Text = cap(name), TextSize = 12 }, row), 8)
        hover(b, THEME.field, THEME.hover)
        b.Activated:Connect(fn)
        return b
    end

    -- ---------- layout ----------
    local left, right = tab("aim")
    local box = section(left, "SILENT AIM")
    feature(box, "silent", "silent aim")
    feature(box, "autoshoot", "auto shoot")
    feature(box, "wall", "auto wall")
    choice(box, "aim.target", "target", SETTINGS, "target", { "crosshair", "distance", "health" })
    slider(box, "aim.fov", "fov", SETTINGS, "maxAngle", 1, 180, 0, " deg")
    check(box, "aim.visible", "visible only", function() return SETTINGS.visibleOnly end,
        function(v) SETTINGS.visibleOnly = v repaint() end)
    feature(box, "fovcircle", "fov circle")
    colorPicker(box, "aim.circlecolor", "circle color", SETTINGS, "circleColor")

    box = section(right, "HITBOXES")
    choice(box, "aim.part", "prefer", SETTINGS, "aimPart", { "Head", "UpperTorso", "LowerTorso" })
    for _, name in { "head", "chest", "stomach", "arms", "legs" } do
        check(box, "aim." .. name, name, function() return SETTINGS[name] end,
            function(v) SETTINGS[name] = v repaint() end)
    end
    check(box, "aim.multi", "multipoints", function() return SETTINGS.multipoint end,
        function(v) SETTINGS.multipoint = v repaint() end)
    slider(box, "aim.scale", "point scale", SETTINGS, "pointScale", 0, 1, 2, "")

    box = section(left, "ACCURACY")
    feature(box, "norecoil", "no recoil")
    feature(box, "nospread", "no spread")
    feature(box, "autoscope", "auto scope")
    slider(box, "aim.mindmg", "min damage", SETTINGS, "minDamage", 0, 100, 0, " hp")
    slider(box, "aim.wallmindmg", "wall min damage", SETTINGS, "wallMinDamage", 0, 100, 0, " hp")

    box = section(right, "WEAPON")
    slider(box, "aim.interval", "shot interval", NOIR_CFG.autoshoot, "interval", 0.05, 0.5, 2, "s")

    box = section(right, "ANTI AIM")
    feature(box, "antiaim", "anti aim")
    local pitches = { "off", "down", "up", "jitter" }
    local function aaCheck(id, name, key, other)
        check(box, id, name, function() return NOIR_AA[key] end, function(v)
            NOIR_AA[key] = v
            if v and other then NOIR_AA[other] = false end
            repaint()
        end)
    end
    choice(box, "aa.yaw", "yaw", NOIR_AA, "yaw", { "backward", "spin", "jitter", "off" })
    slider(box, "aa.jitter", "jitter", NOIR_AA, "jitter", 0, 180, 0, " deg")
    slider(box, "aa.spinrate", "spin speed", NOIR_AA, "spinRate", 1, 90, 0, "")
    choice(box, "aa.pitchmode", "pitch", NOIR_AA, "pitch", pitches)
    aaCheck("aa.airspin", "spin in air", "airSpin")
    slider(box, "aa.airrate", "air spin speed", NOIR_AA, "airRate", 0, 90, 0, "")
    choice(box, "aa.airpitch", "air pitch", NOIR_AA, "airPitch", pitches)
    aaCheck("aa.manleft", "manual left", "manualLeft", "manualRight")
    aaCheck("aa.manright", "manual right", "manualRight", "manualLeft")
    aaCheck("aa.auto", "auto manual", "auto")
    slider(box, "aa.angle", "manual angle", NOIR_AA, "angle", 0, 180, 0, " deg")

    left, right = tab("trigger")
    box = section(left, "TRIGGER BOT")
    feature(box, "trigger", "trigger bot")
    box = section(right, "TIMING")
    slider(box, "trigger.delay", "delay", NOIR_CFG.trigger, "delay", 0, 0.5, 2, "s")
    slider(box, "trigger.interval", "interval", NOIR_CFG.trigger, "interval", 0.05, 0.5, 2, "s")
    slider(box, "trigger.range", "range", NOIR_CFG.trigger, "maxRange", 50, 1000, 0, " st")

    left, right = tab("visuals")
    box = section(left, "PLAYERS")
    feature(box, "esp", "player esp")
    slider(box, "esp.distance", "max distance", NOIR_CFG.esp, "maxDistance", 100, 3000, 0, " st")
    slider(box, "esp.danger", "danger distance", NOIR_CFG.esp, "dangerDistance", 0, 200, 0, " st")
    colorPicker(box, "esp.color", "esp color", NOIR_CFG.esp, "color")
    box = section(left, "ENEMY MODEL")
    feature(box, "skeleton", "skeleton")
    feature(box, "chams", "chams")
    slider(box, "vis.chamsfill", "chams transparency", NOIR_CFG.visuals, "chamsFill", 0, 1, 2, "")
    feature(box, "espweapon", "weapon name")

    box = section(left, "SCREEN")
    feature(box, "crosshair", "crosshair")
    slider(box, "vis.size", "length", NOIR_CFG.visuals, "size", 1, 20, 0, " px")
    slider(box, "vis.gap", "gap", NOIR_CFG.visuals, "gap", 0, 20, 0, " px")
    colorPicker(box, "vis.crosscolor", "crosshair color", NOIR_CFG.visuals, "crossColor")
    feature(box, "speed", "speed meter")
    feature(box, "spectators", "spectator list")
    feature(box, "penetration", "wallbang indicator")

    box = section(right, "WORLD")
    feature(box, "nadezones", "grenade zones")
    feature(box, "tracers", "bullet tracers")
    colorPicker(box, "vis.tracercolor", "tracer color", NOIR_CFG.visuals, "tracerColor")
    slider(box, "vis.tracerlife", "tracer life", NOIR_CFG.visuals, "tracerLife", 0.2, 4, 1, "s")
    feature(box, "impacts", "bullet impacts")
    slider(box, "vis.impactlife", "impact life", NOIR_CFG.visuals, "impactLife", 0.5, 10, 1, "s")
    feature(box, "nadepath", "grenade trajectory")
    feature(box, "nadesfly", "flying grenades")
    colorPicker(box, "vis.pathcolor", "grenade color", NOIR_CFG.visuals, "pathColor")
    feature(box, "bomb", "bomb esp")
    feature(box, "noflash", "anti flash")
    feature(box, "nosmoke", "anti smoke")

    box = section(right, "VIEWMODEL")
    feature(box, "viewmodel", "offset")
    slider(box, "vm.x", "x", NOIR_VM, "x", -2, 2, 1, " st")
    slider(box, "vm.y", "y", NOIR_VM, "y", -2, 2, 1, " st")
    slider(box, "vm.z", "z", NOIR_VM, "z", -2, 2, 1, " st")

    left, right = tab("world")
    box = section(left, "CAMERA")
    feature(box, "fov", "custom fov")
    slider(box, "world.fov", "fov", NOIR_CFG.world, "fov", 70, 120, 0, " deg")
    feature(box, "thirdperson", "third person")
    slider(box, "world.third", "distance", NOIR_CFG.world, "thirdDistance", 5, 30, 0, " st")
    box = section(right, "LIGHTING")
    feature(box, "fullbright", "fullbright")
    feature(box, "nofog", "no fog")
    feature(box, "time", "time of day")
    slider(box, "world.hour", "hour", NOIR_CFG.world, "hour", 0, 24, 1, "h")

    box = section(left, "EFFECTS")
    feature(box, "colorfx", "color correction")
    slider(box, "fx.saturation", "saturation", NOIR_CFG.visuals, "saturation", -1, 2, 2, "")
    slider(box, "fx.brightness", "brightness", NOIR_CFG.visuals, "brightness", -0.5, 0.5, 2, "")
    slider(box, "fx.contrast", "contrast", NOIR_CFG.visuals, "contrast", -0.5, 1, 2, "")
    feature(box, "bloom", "bloom")
    slider(box, "fx.bloom", "intensity", NOIR_CFG.visuals, "bloomPower", 0, 2, 2, "")
    slider(box, "fx.bloomsize", "size", NOIR_CFG.visuals, "bloomSize", 0, 56, 0, "")

    left, right = tab("misc")
    box = section(left, "MOVEMENT")
    feature(box, "bhop", "bhop")
    feature(box, "autostrafe", "auto strafe")
    feature(box, "edgejump", "edge jump")
    feature(box, "jumpbug", "jump bug")
    feature(box, "edgebug", "edge bug")
    feature(box, "pixelsurf", "pixel surf")
    box = section(left, "WEAPON")
    feature(box, "reload", "auto reload")
    slider(box, "reload.min", "reload below", NOIR_CFG.reload, "minRounds", 1, 10, 0)
    box = section(left, "BOMB")
    feature(box, "autoplant", "auto plant")
    feature(box, "autodefuse", "auto defuse")
    box = section(right, "BUY")
    feature(box, "autobuy", "auto buy")
    local buy = NOIR_CFG.buy
    choice(box, "buy.primary", "primary", buy, "primary", {
        "none", "AK-47", "M4A4", "M4A1-S", "AWP", "SSG 08", "SG 553", "AUG", "Galil AR", "FAMAS",
        "MAC-10", "MP9", "MP7", "P90", "UMP-45", "Nova", "XM1014", "MAG-7", "Negev",
    })
    choice(box, "buy.secondary", "pistol", buy, "secondary", {
        "none", "Glock-18", "USP-S", "P2000", "P250", "Five-SeveN", "Tec-9", "CZ75-Auto", "Desert Eagle", "R8 Revolver",
    })
    for _, item in { { "he", "HE grenade" }, { "flash", "flashbang" }, { "smoke", "smoke grenade" }, { "molotov", "molotov" }, { "zeus", "zeus" } } do
        local key = item[1]
        check(box, "buy." .. key, item[2], function() return buy[key] end, function(v) buy[key] = v repaint() end)
    end

    box = section(right, "EXTRA")
    feature(box, "slowwalk", "slow walk")
    feature(box, "hitmarker", "hit marker")
    feature(box, "hitsound", "hit sound")
    feature(box, "hitlog", "hit log")
    feature(box, "killsound", "kill sound")
    feature(box, "killeffect", "kill effect")

    box = section(right, "MELEE")
    feature(box, "knifebot", "knife bot")
    feature(box, "knifeheavy", "heavy swing")
    slider(box, "melee.knife", "knife range", globals.NoirMelee.config, "knifeRange", 2, 5, 1, " st")
    feature(box, "zeusbot", "zeus bot")
    slider(box, "melee.zeus", "zeus range", globals.NoirMelee.config, "zeusRange", 5, 13.5, 1, " st")

    left, right = tab("skins")
    do
        local api = globals.NoirSkins
        local cfg = api.config
        local draft = { team = "both", filter = "",
            knife = "Stock", knifeSkin = "Stock", knifeWear = 0, knifeStat = false, knifeTag = "",
            glove = "Stock", gloveSkin = "Stock", gloveWear = 0,
            gun = nil, gunSkin = "Stock", gunWear = 0, gunStat = false, gunTag = "" }
        local lists = {} -- draft skin field -> { refresh, names, images, weapon }

        local function textbox(parent, placeholder, changed)
            local box = row("TextBox", parent, {
                Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = THEME.field, BorderSizePixel = 0,
                TextColor3 = THEME.text, PlaceholderColor3 = THEME.dim, Font = Enum.Font.GothamMedium, TextSize = 11,
                Text = "", PlaceholderText = placeholder, ClearTextOnFocus = false,
            })
            round(box, 8)
            box:GetPropertyChangedSignal("Text"):Connect(function() changed(box.Text) end)
            return box
        end

        local function showList(field)
            local item = lists[field]
            local shown, query = {}, string.lower(draft.filter)
            for _, name in item.names do
                if name == "Stock" or query == "" or string.find(string.lower(name), query, 1, true) then
                    table.insert(shown, name)
                end
            end
            item.refresh(shown)
        end
        local function setWeapon(field, weapon)
            local item = lists[field]
            item.weapon = weapon
            item.names, item.images = api.read(weapon)
            showList(field)
            repaint()
        end

        -- dropdown with a preview image under it
        local function skinPicker(parent, field, weapon)
            local refresh = choice(parent, nil, "skin", draft, field, {})
            lists[field] = { refresh = refresh, names = { "Stock" }, images = {}, weapon = weapon }
            local preview = row("ImageLabel", parent, {
                Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = THEME.bg, BorderSizePixel = 0,
                ScaleType = Enum.ScaleType.Fit,
            })
            painter(function()
                local image = lists[field].images[draft[field]]
                preview.Image = image or ""
                preview.Visible = image ~= nil
            end)
        end
        local function toggle(parent, field, name)
            check(parent, "skins.draft." .. field, name, function() return draft[field] end,
                function(v) draft[field] = v repaint() end)
        end

        -- write a section of the draft to the chosen team(s)
        local function apply(write)
            if draft.team ~= "ct" then write(cfg.t) end
            if draft.team ~= "t" then write(cfg.ct) end
            NOIR_FLAGS.skins = true
            repaint()
            task.delay(0.1, api.refresh)
        end

        local box = section(left, "SKIN CHANGER")
        feature(box, "skins", "enable")
        local info = label(box, {
            Size = UDim2.new(1, 0, 0, 40), Text = "", TextColor3 = THEME.dim, TextSize = 10,
        }, row)
        task.spawn(function()
            while info.Parent do
                info.Text = api.status()
                task.wait(0.5)
            end
        end)
        choice(box, nil, "apply to", draft, "team", { "both", "t", "ct" })
        textbox(box, "Filter skins...", function(text)
            draft.filter = text
            for field in lists do showList(field) end
        end)
        action(box, "reset all", function()
            for _, side in { "t", "ct" } do
                local fresh = api.newSet()
                cfg[side].knife, cfg[side].glove = fresh.knife, fresh.glove
                table.clear(cfg[side].guns)
            end
            task.delay(0.1, api.refresh)
        end)

        box = section(left, "KNIFE")
        choice(box, nil, "model", draft, "knife", { "Stock", "Butterfly Knife", "Karambit", "M9 Bayonet",
            "Flip Knife", "Gut Knife", "Skeleton Knife", "Stiletto Knife", "LightSaber" })
        skinPicker(box, "knifeSkin", "Stock")
        slider(box, nil, "wear", draft, "knifeWear", 0, 1, 3, "")
        toggle(box, "knifeStat", "stattrak")
        textbox(box, "name tag", function(text) draft.knifeTag = text end)
        action(box, "apply knife", function()
            apply(function(set)
                set.knife = { name = draft.knife, skin = draft.knifeSkin, wear = draft.knifeWear,
                    stat = draft.knifeStat, tag = draft.knifeTag }
            end)
        end)

        box = section(right, "GLOVES")
        choice(box, nil, "type", draft, "glove",
            { "Stock", "Sports Gloves", "Driver Gloves", "Operator Gloves", "Hand Wraps" })
        skinPicker(box, "gloveSkin", "Stock")
        slider(box, nil, "wear", draft, "gloveWear", 0, 1, 3, "")
        action(box, "apply gloves", function()
            apply(function(set)
                set.glove = { name = draft.glove, skin = draft.gloveSkin, wear = draft.gloveWear }
            end)
        end)

        box = section(right, "GUN")
        local caption
        action(box, "take held gun", function()
            local name = api.held()
            if not name then return end
            draft.gun, draft.gunSkin = name, "Stock"
            setWeapon("gunSkin", name)
        end)
        caption = label(box, { Size = UDim2.new(1, 0, 0, 14), Text = "", TextColor3 = THEME.dim, TextSize = 10 }, row)
        painter(function() caption.Text = draft.gun or "Hold a gun, then tap the button" end)
        skinPicker(box, "gunSkin", "Stock")
        slider(box, nil, "wear", draft, "gunWear", 0, 1, 3, "")
        toggle(box, "gunStat", "stattrak")
        textbox(box, "name tag", function(text) draft.gunTag = text end)
        action(box, "apply gun", function()
            if not draft.gun then return end
            apply(function(set)
                set.guns[draft.gun] = { skin = draft.gunSkin, wear = draft.gunWear,
                    stat = draft.gunStat, tag = draft.gunTag }
            end)
        end)

        -- reload the skin list when the model changes
        painter(function()
            for field, model in { knifeSkin = draft.knife, gloveSkin = draft.glove } do
                if lists[field] and lists[field].weapon ~= model then
                    draft[field] = "Stock"
                    lists[field].weapon = model
                    task.defer(setWeapon, field, model)
                end
            end
        end)

        controls["skins.data"] = {
            get = function() return cfg end,
            set = function(v)
                if type(v) ~= "table" then return end
                for _, side in { "t", "ct" } do
                    local saved, set = v[side], api.newSet()
                    if type(saved) == "table" then
                        for _, kind in { "knife", "glove" } do
                            if type(saved[kind]) == "table" then
                                for key, value in saved[kind] do
                                    if type(value) == type(set[kind][key]) then set[kind][key] = value end
                                end
                            end
                        end
                        if type(saved.guns) == "table" then
                            for name, gun in saved.guns do
                                if type(gun) == "table" and type(gun.skin) == "string" then
                                    set.guns[name] = { skin = gun.skin, wear = tonumber(gun.wear) or 0,
                                        stat = gun.stat == true, tag = type(gun.tag) == "string" and gun.tag or "" }
                                end
                            end
                        end
                    end
                    cfg[side].knife, cfg[side].glove = set.knife, set.glove
                    table.clear(cfg[side].guns)
                    for name, gun in set.guns do cfg[side].guns[name] = gun end
                end
            end,
        }
    end

    left, right = tab("settings")
    box = section(left, "MENU")
    local keyButton
    keyButton = action(box, "", function()
        if listening then listening(nil, true) end
        keyButton.Text = "press a key..."
        listening = function(key, aborted)
            if key and not aborted then ui.key = key end
            repaint()
        end
    end)
    painter(function() keyButton.Text = "menu key: " .. ui.key.Name end)
    controls["ui.key"] = {
        get = function() return ui.key.Name end,
        set = function(v)
            local good, key = pcall(function() return Enum.KeyCode[v] end)
            if good then ui.key = key repaint() end
        end,
    }
    colorPicker(box, "ui.accent2", "accent", ui, "accent")
    check(box, "ui.watermark", "status bar", function() return ui.watermark end,
        function(v) ui.watermark = v mark.Visible = v repaint() end)
    check(box, "ui.keylist", "keybind list", function() return ui.keylist end,
        function(v) ui.keylist = v repaint() end)
    check(box, "ui.toasts", "notifications", function() return ui.toasts end,
        function(v) ui.toasts = v repaint() end)
    choice(box, "ui.scale", "scale", ui, "scale", { "auto", "0.7x", "0.85x", "1x", "1.2x", "1.4x" })
    local shownScale = nil
    painter(function()
        if ui.scale ~= shownScale then
            shownScale = ui.scale
            scale.Scale = targetScale()
        end
    end)
    action(box, "reset positions", function()
        for _, item in movable do item.target.Position = item.home end
    end)

    local function unloadAll()
        for _, name in { "NoirMenu", "NoirExtras", "NoirESP", "NoirBomb", "NoirTrigger", "NoirBhop", "NoirVision", "NoirReload", "NoirSkins", "NoirHits", "NoirMelee", "NoirViewmodel", "NoirVisuals", "NoirGrenades", "NoirThird" } do
            if globals[name] then pcall(globals[name].unload) end
        end
        if globals.bloxStrikeSilentAim then pcall(globals.bloxStrikeSilentAim.stop) end
    end
    action(box, "unload script", unloadAll)

    -- ---------- configs ----------
    box = section(right, "CONFIGS")
    local hasFiles = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
        and type(isfolder) == "function" and type(makefolder) == "function"
    local nameBox = round(row("TextBox", box, {
        Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = THEME.bg, BorderSizePixel = 0, TextColor3 = THEME.text,
        Font = Enum.Font.GothamMedium, TextSize = 11, Text = "default", PlaceholderText = "config name",
        ClearTextOnFocus = false,
    }), 6)
    outline(nameBox)
    local picked = { name = nil }
    local status

    local function clean(name) return (string.gsub(name, "[^%w_%-]", "")) end
    local function path(name) return FOLDER .. "/" .. name .. ".json" end
    local function savedNames()
        local names = {}
        if hasFiles and type(listfiles) == "function" and isfolder(FOLDER) then
            for _, file in listfiles(FOLDER) do
                local name = string.match(file, "([^/\\]+)%.json$")
                if name then table.insert(names, name) end
            end
        end
        table.sort(names)
        return names
    end
    local function save(name)
        local data = {}
        for id, control in controls do data[id] = control.get() end
        if not isfolder(FOLDER) then makefolder(FOLDER) end
        writefile(path(name), HttpService:JSONEncode(data))
    end
    local function load(name)
        assert(isfile(path(name)), "no such config")
        local data = HttpService:JSONDecode(readfile(path(name)))
        for id, value in data do
            if controls[id] then pcall(controls[id].set, value) end
        end
    end

    local refreshList = choice(box, nil, "saved", picked, "name", {})
    local lastPicked = nil
    painter(function() -- picking from the list fills the name box
        if picked.name and picked.name ~= lastPicked then
            lastPicked = picked.name
            nameBox.Text = picked.name
        end
    end)
    local function run(what, fn)
        if not hasFiles then status.Text = "executor has no file functions" return end
        local name = clean(nameBox.Text)
        if name == "" then status.Text = "enter a name" return end
        local good, err = pcall(fn, name)
        status.Text = good and (what .. " " .. name) or "failed, see console"
        if not good then warn("[NoirMenu]", err) end
        pcall(function() refreshList(savedNames()) end)
    end
    action(box, "save", function() run("saved", save) end)
    local quickSave = round(button(window, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -204, 0, 10), Size = UDim2.fromOffset(60, 28),
        Text = "Save", Font = Enum.Font.GothamMedium, TextSize = 11,
    }), 7)
    painter(function() quickSave.BackgroundColor3, quickSave.TextColor3 = ui.accent, onAccent() end)
    quickSave.Activated:Connect(function()
        run("saved", save)
        quickSave.Text = (hasFiles and clean(nameBox.Text) ~= "") and "Saved" or "Failed"
        task.delay(1.2, function() quickSave.Text = "Save" end)
    end)
    action(box, "load", function() run("loaded", load) end)
    action(box, "autoload this", function()
        run("autoload:", function(name)
            assert(isfile(path(name)), "save it first")
            writefile(FOLDER .. "/autoload.txt", name)
        end)
    end)
    status = label(box, { Size = UDim2.new(1, 0, 0, 14), Text = "", TextColor3 = THEME.dim, TextSize = 10 }, row)

    -- keybind list contents
    painter(function()
        local lines = {}
        for _, flag in featureOrder do
            local bind = binds[flag]
            if bind.key then
                local color = NOIR_FLAGS[flag] and ui.accent or THEME.dim
                table.insert(lines, string.format('<font color="#%s">%s   [%s]</font>', color:ToHex(), featureNames[flag], bind.key.Name))
            end
        end
        keys.Text = "<b>KEYBINDS</b>\n" .. table.concat(lines, "\n")
        keys.Visible = ui.keylist and #lines > 0
    end)

    -- search: hide rows that do not match, jump to the first tab that has one
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local query = string.lower(searchBox.Text)
        local shown, hits = {}, {}
        for _, entry in entries do
            local match = query == "" or string.find(entry.text, query, 1, true) ~= nil
            entry.frame.Visible = match
            if match then
                shown[entry.box] = true
                hits[sectionTab[entry.box]] = true
            end
        end
        for box in sectionTab do box.Visible = query == "" or shown[box] == true end
        if query ~= "" and not hits[current] then
            for _, name in tabOrder do
                if hits[name] then select(name) break end
            end
        end
    end)

    current = "aim"
    repaint()

    -- ---------- input ----------
    local function toggleWindow()
        window.Visible = not window.Visible
        if window.Visible then
            local goal = targetScale()
            scale.Scale = goal * 0.94
            tween(scale, { Scale = goal }, 0.18)
        end
    end
    draggable("open", open, open, toggleWindow)
    draggable("bar", mark, mark)
    draggable("keys", keys, keys)
    draggable("window", header, window)
    close.Activated:Connect(toggleWindow)

    table.insert(connections, UserInputService.InputChanged:Connect(function(input)
        local touch = input.UserInputType == Enum.UserInputType.Touch
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and not touch then return end
        if sliding then
            sliding(input.Position.X)
        elseif drag and (not touch or input == drag.input) then
            local delta = input.Position - drag.start
            if delta.Magnitude > 5 then drag.moved = true end
            if drag.moved then
                local p = drag.origin
                drag.target.Position = UDim2.new(p.X.Scale, p.X.Offset + delta.X, p.Y.Scale, p.Y.Offset + delta.Y)
                clampToScreen(drag.target)
            end
        end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(input)
        if pressed(input) then
            local released = drag
            drag, sliding = nil, nil
            if released and not released.moved and released.click then released.click() end
            return
        end
        for flag, bind in binds do
            if bind.hold and bind.key == input.KeyCode then keyToggle(flag, false) end
        end
    end))
    table.insert(connections, UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then return end
        local key = input.KeyCode
        if listening then
            local done = listening
            listening = nil
            local clear = key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Escape
            done(not clear and key or nil)
            return
        end
        if key == ui.key then toggleWindow() return end
        for flag, bind in binds do
            if bind.key == key then keyToggle(flag, bind.hold or not NOIR_FLAGS[flag]) end
        end
    end))

    local frames, last = 0, os.clock()
    table.insert(connections, RunService.RenderStepped:Connect(function()
        frames += 1
        local now = os.clock()
        if now - last < 0.5 then return end
        local good, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        showStats(math.floor(frames / (now - last) + 0.5), good and math.floor(ping) or 0)
        frames, last = 0, now
    end))

    globals.NoirMenu = {
        unload = function()
            for _, connection in connections do connection:Disconnect() end
            float:Destroy()
            gui:Destroy()
            for flag in NOIR_FLAGS do NOIR_FLAGS[flag] = false end
            globals.NoirMenu = nil
        end,
    }

    if hasFiles then
        local good, err = pcall(function()
            refreshList(savedNames())
            if isfile(FOLDER .. "/autoload.txt") then
                local name = clean(readfile(FOLDER .. "/autoload.txt"))
                nameBox.Text = name
                load(name)
                status.Text = "autoloaded " .. name
            end
        end)
        if not good then warn("[NoirMenu] autoload:", err) end
    end
end
-- ===== end of Noir Menu =====
