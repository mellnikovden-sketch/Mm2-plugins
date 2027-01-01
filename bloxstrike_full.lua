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
		prefer = "head",    -- hitbox group tried first: head chest stomach arms legs
		maxAngle = 90,      -- degrees from your crosshair
		visibleOnly = true, -- skips enemies behind walls
		multipoint = false, -- also tries points on the hitbox edges
		hitbox = { head = true, chest = true, stomach = false, arms = false, legs = false },
		size = { head = 65, chest = 60, stomach = 60, arms = 55, legs = 55 }, -- % of the hitbox, shitaro values
		circleColor = Color3.new(1, 1, 1),
	},
	autoshoot = { interval = 0.1, scanInterval = 0.03 },
	trigger = { delay = 0.08, interval = 0.1, maxRange = 500,
		hitbox = { head = true, chest = true, stomach = true, arms = true, legs = false } },
	esp = { maxDistance = 1500, dangerDistance = 60, scanInterval = 0.2, defaultMaxHealth = 100,
		color = Color3.new(1, 1, 1), boxes = true, names = true, distance = true, health = true, arrows = true, gem = true },
	reload = { minRounds = 1, cooldown = 0.8 }, -- minRounds 1 = reload on empty magazine
	world = { fov = 90, hour = 12, thirdDistance = 10, crossSize = 10, crossGap = 6,
        crossThickness = 2, crossColor = Color3.new(1, 1, 1), exposure = 0,
        bloomIntensity = 1, bloomSize = 24, bloomThreshold = 2,
        ccBrightness = 0, ccContrast = 0, ccSaturation = 0, ccTint = Color3.new(1, 1, 1) },
	buy = { primary = "AK-47", secondary = "none", zeus = false, he = true, flash = true, smoke = true, molotov = true },
}
local SETTINGS = NOIR_CFG.aim

-- multipoint hitbox groups: prefer first, then this order (structure from shitaro)
local MP_ORDER = { "head", "chest", "stomach", "arms", "legs" }
local MP_GROUPS = {
	head = { "Head" },
	chest = { "UpperTorso" },
	stomach = { "LowerTorso" },
	arms = { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand" },
	legs = { "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" },
}
local MP_OF = {} -- body part name -> hitbox group
for group, parts in MP_GROUPS do
	for _, name in parts do MP_OF[name] = group end
end

-- ===== Noir Auto Wall: shared by silent aim and triggerbot =====
local NOIR_WALL = { nextShot = 0 } -- shared by trigger and auto shoot
-- switched from the menu, everything starts OFF
local NOIR_FLAGS = {
    silent = false, autoshoot = false, wall = false, trigger = false,
    esp = false, bomb = false, noflash = false, nosmoke = false,
    bhop = false, strafe = false, edgejump = false, jumpbug = false,
    reload = false, autoplant = false, autodefuse = false,
    norecoil = false, nospread = false, fovcircle = false, autobuy = false,
    fov = false, fullbright = false, nofog = false, time = false, thirdperson = false, crosshair = false, exposure = false, bloom = false, colorcorrection = false,
}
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
        if left <= 0 then return true, nil end
        local hit = workspace:Raycast(from, direction * left, forward) -- OK
        if not hit then return true, nil end

        local part = hit.Instance
        forward:AddToFilter(part) -- OK
        if not noirIgnored(part) then
            local node = part
            while node and node ~= workspace do
                if isTarget(node) then return true, node end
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
        e.stroke = stroke
        e.gradient = make("UIGradient", stroke, { Color = CALM })

        local back = make("Frame", e.box, {
            BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(15, 15, 20),
            Position = UDim2.new(0, -8, 0, 0), Size = UDim2.new(0, 4, 1, 0),
        })
        e.healthBack = back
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
            e.box.Visible, e.arrow.Visible = false, CONFIG.arrows
            return
        end

        local top = camera:WorldToViewportPoint(pos + Vector3.new(0, 2.8, 0))
        local bottom = camera:WorldToViewportPoint(pos - Vector3.new(0, 3, 0))
        local h = math.max(math.abs(bottom.Y - top.Y), 8)
        local w = h * 0.55
        e.box.Position = UDim2.fromOffset(center.X - w / 2, top.Y)
        e.box.Size = UDim2.fromOffset(w, h)
        e.box.Visible, e.arrow.Visible = true, false
        e.stroke.Enabled = CONFIG.boxes
        e.healthBack.Visible = CONFIG.health
        e.hp.Visible = CONFIG.health
        e.name.Visible = CONFIG.names or CONFIG.distance
        e.gem.Visible = CONFIG.gem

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
        e.meters = meters
        local title = CONFIG.names and e.title or ""
        local range = CONFIG.distance and (tostring(meters) .. "m") or ""
        e.name.Text = title .. (title ~= "" and range ~= "" and " · " or "") .. range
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
            function(node)
                if node:IsA("BasePart") then
                    local group = MP_OF[node.Name]
                    if not group or CONFIG.hitbox[group] ~= true then return false end
                    local model = node:FindFirstAncestorOfClass("Model")
                    return model ~= nil and isEnemy(model)
                end
                return node:IsA("Model") and isEnemy(node)
            end, penetration)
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

-- ===== Noir Input: bhop, auto strafe, edge jump, jump bug + defuse anchor, one SampleInput hook =====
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

    local original = character.SampleInput
    local lastYaw, landing = nil, false
    local edge = RaycastParams.new()
    edge.FilterType = Enum.RaycastFilterType.Exclude
    edge.IgnoreWater = true

    local function sample(self, context, ...)
        local input = original(self, context, ...)
        if type(input) ~= "table" or not self then return input end
        local move = typeof(input.Move) == "Vector2" and input.Move or Vector2.zero
        local jump = self.JumpInputDown == true
        local state = (context and context.State) or self.MovementState
        if type(state) == "table" then
            local ground = state.OnGround == true
            local velocity = typeof(state.Velocity) == "Vector3" and state.Velocity or Vector3.zero
            local buttons = tonumber(input.Buttons) or 0
            local changed = false
            local root = typeof(self.HumanoidRootPart) == "Instance"
                and self.HumanoidRootPart:IsA("BasePart") and self.HumanoidRootPart or nil

            -- auto strafe: wish sideways into the mouse turn while airborne
            local yaw = tonumber(input.LookYaw)
            if yaw then
                local delta = if lastYaw then yaw - lastYaw else 0
                if delta > math.pi then delta -= 2 * math.pi elseif delta < -math.pi then delta += 2 * math.pi end
                lastYaw = yaw
                if NOIR_FLAGS.strafe and not ground and not NOIR_ANCHOR.on and math.abs(delta) > 0.0005 then
                    input.Move = Vector2.new(delta < 0 and 1 or -1, 0) -- mouse right = yaw down = wish right
                end
            end

            -- edge jump: leave a ledge with a jump instead of a fall
            if NOIR_FLAGS.edgejump and ground and root and not NOIR_ANCHOR.on
                and bit32.band(buttons, jumpBit) == 0 then
                local flat = Vector3.new(velocity.X, 0, velocity.Z)
                if flat.Magnitude > 4 then
                    edge.FilterDescendantsInstances = { root:FindFirstAncestorOfClass("Model") or root }
                    local ahead = root.Position + flat.Unit * math.clamp(flat.Magnitude * 0.025, 1.2, 3)
                    if not workspace:Raycast(ahead + Vector3.new(0, 2, 0), Vector3.new(0, -6, 0), edge) then
                        buttons, changed = bit32.bor(buttons, jumpBit), true
                    end
                end
            end

            -- jump bug: jump on the landing tick of a fall
            if NOIR_FLAGS.jumpbug and root and not NOIR_ANCHOR.on then
                if ground then
                    if landing then
                        buttons, changed = bit32.bor(buttons, jumpBit), true
                        landing = false
                    end
                elseif velocity.Y < -1 then
                    edge.FilterDescendantsInstances = { root:FindFirstAncestorOfClass("Model") or root }
                    landing = workspace:Raycast(root.Position,
                        Vector3.new(0, math.min(-velocity.Y * 0.05 + 2, 4), 0), edge) ~= nil
                end
            end

            -- bhop: press on the ground, release in the air: a fresh press every landing
            if NOIR_FLAGS.bhop and jump then
                buttons = ground and bit32.bor(buttons, jumpBit) or bit32.band(buttons, bit32.bnot(jumpBit))
                changed = true
            end
            if changed then input.Buttons = buttons end
        end
        anchor(self, state, input, move, jump)
        return input
    end
    character.SampleInput = sample
    NOIR_ANCHOR.hooked = true

    env.NoirBhop = {
        unload = function()
            if character.SampleInput == sample then character.SampleInput = original end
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

-- points on the hitbox edges: +-X/+-Y for head and torso, +-longest axis for limbs (math from shitaro)
local function edgePoints(part: BasePart, group: string): { Vector3 }
	local scale = math.clamp(tonumber(SETTINGS.size[group]) or 0, 0, 100) / 100
	if scale <= 0 then return {} end
	local size = part.Size
	local hx = math.max(size.X * 0.5 - 0.05, 0) * scale
	local hy = math.max(size.Y * 0.5 - 0.05, 0) * scale
	local hz = math.max(size.Z * 0.5 - 0.05, 0) * scale
	local cf = part.CFrame
	local points = {}
	if group == "arms" or group == "legs" then
		local axis = if hy >= hx and hy >= hz then Vector3.new(0, hy, 0)
			elseif hx >= hz then Vector3.new(hx, 0, 0)
			else Vector3.new(0, 0, hz)
		if axis.Magnitude > 0.001 then
			points[1] = cf:PointToWorldSpace(axis)
			points[2] = cf:PointToWorldSpace(-axis)
		end
	else
		if hx > 0.001 then
			points[1] = cf:PointToWorldSpace(Vector3.new(hx, 0, 0))
			points[2] = cf:PointToWorldSpace(Vector3.new(-hx, 0, 0))
		end
		if hy > 0.001 then
			points[3] = cf:PointToWorldSpace(Vector3.new(0, hy, 0))
			points[4] = cf:PointToWorldSpace(Vector3.new(0, -hy, 0))
		end
	end
	return points
end

local function directionToEnemy(origin: Vector3, look: Vector3, range: number, penetration: number): Vector3?
	sightParams.FilterDescendantsInstances = game_.rayIgnore()
	local bestDirection: Vector3? = nil
	local bestAngle = math.rad(SETTINGS.maxAngle)
	local budget = 40 -- raycasts per scan, same cap shitaro uses

	local function tryPoint(enemy: Model, position: Vector3): boolean
		local offset = position - origin
		local distance = offset.Magnitude
		if distance <= 0.1 or distance > range then return false end
		local angle = look:Angle(offset)
		if angle >= bestAngle then return false end
		if SETTINGS.visibleOnly then
			if budget <= 0 then return false end
			budget -= 1
			local reached = noirPierce(origin, offset, sightParams,
				function(node) return node == enemy end, penetration)
			if not reached then return false end
		end
		bestDirection, bestAngle = offset.Unit, angle
		return true
	end

	-- prefer group first, then the enabled hitboxes in MP_ORDER; empty list falls back to prefer
	local groups = {}
	local prefer = if MP_GROUPS[SETTINGS.prefer] then SETTINGS.prefer else "head"
	if SETTINGS.hitbox[prefer] == true then groups[1] = prefer end
	for _, group in MP_ORDER do
		if group ~= prefer and SETTINGS.hitbox[group] == true then
			groups[#groups + 1] = group
		end
	end
	if #groups == 0 then groups[1] = prefer end

	for _, enemy in listEnemies() do
		local done = false
		for _, group in groups do
			for _, name in MP_GROUPS[group] do
				local part = enemy:FindFirstChild(name)
				if part and part:IsA("BasePart") then
					if tryPoint(enemy, part.Position) then done = true break end
					if SETTINGS.multipoint then
						for _, point in edgePoints(part, group) do
							if tryPoint(enemy, point) then done = true break end
						end
						if done then break end
					end
				end
			end
			if done then break end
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
local shot = { weapon = nil :: any, sequence = nil :: number?, aim = nil :: Vector3?,
	muzzle = nil :: Vector3?, muzzleAt = 0, muzzleWeapon = nil :: any }

local function redirectBullet(bullet: any, predicted: any): any
	-- remember where the game spawns the bullet; auto shoot checks visibility from the same point
	if predicted and typeof(predicted.Origin) == "Vector3" then
		shot.muzzle, shot.muzzleAt = predicted.Origin, os.clock()
		shot.muzzleWeapon = bullet and bullet.Weapon or nil
	end
	if not NOIR_FLAGS.silent then
		shot.aim = nil
		return predicted
	end
	local camera = workspace.CurrentCamera
	local weapon = bullet.Weapon
	local look = camera.CFrame.LookVector
	local origin = if predicted then predicted.Origin else camera.CFrame.Position
	local spread = if predicted then lookFrame(look):VectorToObjectSpace(predicted.Direction) else nil

	if shot.weapon ~= weapon or shot.sequence ~= weapon.ShotSeq then
		shot.weapon, shot.sequence = weapon, weapon.ShotSeq
		local wanted = directionToEnemy(origin, look, bullet.Properties.Range or 500,
			tonumber(bullet.Properties.Penetration) or 0)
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
		if globals.NoirAutoShoot then
			globals.NoirAutoShoot.unload()
		end
		if globals.NoirObjective then globals.NoirObjective.unload() end
		if globals.NoirExtras then globals.NoirExtras.unload() end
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
            -- aim from where the bullet will spawn: the last muzzle the game reported, camera otherwise
            local origin = if typeof(shot.muzzle) == "Vector3" and shot.muzzleWeapon == weapon
                and os.clock() - shot.muzzleAt < 1 then shot.muzzle else camera.CFrame.Position
            local target = directionToEnemy(origin, camera.CFrame.LookVector,
                props.Range or 500, tonumber(props.Penetration) or 0)
            if not target then return end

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
    local bloomEffect, colorEffect
    local function world()
        if NOIR_FLAGS.exposure then
            force("exposure", Lighting, "ExposureCompensation", NOIR_CFG.world.exposure)
        else
            release("exposure")
        end
        if NOIR_FLAGS.bloom then
            if not bloomEffect or not bloomEffect.Parent then
                bloomEffect = Instance.new("BloomEffect")
                bloomEffect.Name = "NoirBloom"
                bloomEffect.Parent = Lighting
            end
            bloomEffect.Intensity = NOIR_CFG.world.bloomIntensity
            bloomEffect.Size = NOIR_CFG.world.bloomSize
            bloomEffect.Threshold = NOIR_CFG.world.bloomThreshold
        elseif bloomEffect then
            bloomEffect:Destroy()
            bloomEffect = nil
        end
        if NOIR_FLAGS.colorcorrection then
            if not colorEffect or not colorEffect.Parent then
                colorEffect = Instance.new("ColorCorrectionEffect")
                colorEffect.Name = "NoirColorCorrection"
                colorEffect.Parent = Lighting
            end
            colorEffect.Brightness = NOIR_CFG.world.ccBrightness
            colorEffect.Contrast = NOIR_CFG.world.ccContrast
            colorEffect.Saturation = NOIR_CFG.world.ccSaturation
            colorEffect.TintColor = NOIR_CFG.world.ccTint
        elseif colorEffect then
            colorEffect:Destroy()
            colorEffect = nil
        end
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

    -- Shitaro-inspired forced crosshair; pure local UI, independently configurable.
    local crossLines = {}
    for i = 1, 4 do
        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.BorderSizePixel = 0
        line.Visible = false
        line.Parent = gui
        crossLines[i] = line
    end
    local function drawCrosshair()
        local cfg = NOIR_CFG.world
        local length, gap, thickness = cfg.crossSize, cfg.crossGap, cfg.crossThickness
        for i, line in ipairs(crossLines) do
            line.Visible = NOIR_FLAGS.crosshair
            if NOIR_FLAGS.crosshair then
                local horizontal = i <= 2
                local sign = (i == 1 or i == 3) and -1 or 1
                local offset = sign * (gap + length / 2)
                line.Size = UDim2.fromOffset(horizontal and length or thickness, horizontal and thickness or length)
                line.Position = UDim2.new(0.5, horizontal and offset or 0, 0.5, horizontal and 0 or offset)
                line.BackgroundColor3 = cfg.crossColor
            end
        end
    end

    -- Third person uses BloxStrike's perspective controller and Roblox zoom, as in Shitaro.
    -- The camera system handles collisions; never offset CFrame every frame.
    local HttpService = game:GetService("HttpService")
    local weaponModels = optional(function()
        return require(ReplicatedStorage.Controllers.Observers.Players.Components.CreateWeaponModel)
    end)
    local characterResolver = optional(function()
        return require(ReplicatedStorage.Components.Common.CharacterResolver)
    end)
    local cameraBinding = "NoirThirdPerson_" .. tostring(math.random(1, 1000000000))
    local savedCamera = nil

    local function restoreCamera()
        if not savedCamera then return end
        local previous = savedCamera
        savedCamera = nil
        pcall(function()
            -- Widen first, then restore the original range and mode.
            localPlayer.CameraMaxZoomDistance = math.max(previous.max, previous.min, localPlayer.CameraMaxZoomDistance)
            localPlayer.CameraMinZoomDistance = previous.min
            localPlayer.CameraMaxZoomDistance = previous.max
            localPlayer.CameraMode = previous.mode
        end)
    end
    -- The original Shitaro third-person module follows verbatim. The adapter only
    -- supplies its services, module dependencies and cleanup registry.
    local thirdCleanup = {}
    local thirdWorld = { third = false, third_dist = NOIR_CFG.world.thirdDistance }
    local getups = getupvalues or (debug and debug.getupvalues)
    local setup = setupvalue or (debug and debug.setupvalue)
    local identityGet = getthreadidentity or getidentity
    local identitySet = setthreadidentity or setidentity
    local function plain(fn, ...)
        if type(identitySet) ~= "function" then return pcall(fn, ...) end
        local old
        if type(identityGet) == "function" then
            local ok, value = pcall(identityGet)
            if ok and type(value) == "number" then old = value end
        end
        pcall(identitySet, 2)
        local result = table.pack(pcall(fn, ...))
        if old then pcall(identitySet, old) end
        return table.unpack(result, 1, result.n)
    end
    local thirdLifetime = { shared = { fields = {} } }
    thirdLifetime.teardown = function(fn) table.insert(thirdCleanup, fn) end
    thirdLifetime.adopt = function(fn) table.insert(thirdCleanup, fn) end
    thirdLifetime.upvalue = function(fn, index, replacement)
        if type(getups) ~= "function" or type(setup) ~= "function" then return false end
        local ok, values = pcall(getups, fn)
        if not ok or type(values) ~= "table" then return false end
        local original = values[index]
        if not pcall(setup, fn, index, replacement) then return false end
        table.insert(thirdCleanup, function()
            local good, current = pcall(getups, fn)
            if good and type(current) == "table" and current[index] == replacement then
                pcall(setup, fn, index, original)
            end
        end)
        return true
    end
    local thirdModules = {
        tp_model = weaponModels,
        char_resolver = characterResolver,
        inventory = inventory,
        weapon = optional(function() return require(ReplicatedStorage.Components.Weapon) end),
        remotes = game_.remotes,
        local_char = optional(function() return require(ReplicatedStorage.Controllers.CharacterController.LocalCharacter) end),
        weapon_props = optional(function() return require(ReplicatedStorage.Components.Common.GetWeaponProperties) end),
        vm_flash = optional(function()
            return require(ReplicatedStorage.Components.Common.VFXLibary.CreateMuzzleFlash.Camera)
        end),
        emit_fx = optional(function()
            return require(ReplicatedStorage.Components.Common.VFXLibary.CreateMuzzleFlash.EmitParticles)
        end),
    }
    local D = {}
    local thirdDependencies = {
        b = { lp = localPlayer, http = HttpService, workspace = workspace, plain = plain, getups = getups,
            host = gui.Parent, storage = ReplicatedStorage,
            weak = function() return setmetatable({}, { __mode = "k" }) end,
            module = function(root, ...)
                local object = root
                for _, name in ipairs({ ... }) do
                    object = object and object:FindFirstChild(name)
                end
                if not object then return nil end
                local ok, result = pcall(require, object)
                return ok and result or nil
            end,
            reclaim = function() end },
        q = { world = thirdWorld, misc = { hands = false }, white = Color3.new(1, 1, 1) },
        f = { trim = function(list, count) for index = #list, count + 1, -1 do list[index] = nil end end },
        a = thirdLifetime, j = thirdModules,
    }
    D.load = function(name) return thirdDependencies[name] end

D.H=function()local j,h,b,K=D.load("b"),D.load("q"),D.load("a"),D.load("j");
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
end;
D.I=function()local j=D.load("b");
local h,b,K,S,o=D.load("q"),D.load("f"),D.load("a"),D.load("j"),D.load("H");
local t=h.world;
local G=h.misc;
local i=j.workspace;
local Y=j.host;
local O=S.local_char;
local T=S.weapon_props;
local S=b.trim;
local b=table.clear;
local x=Enum.Material.ForceField;
local p=Enum.HighlightDepthMode.Occluded;
local A,M=h.white,{forcefield=x};
M.neon=Enum.Material.Neon;
M.metal=Enum.Material.Metal;
M.chrome=Enum.Material.Glass;
local h,a,B,N={HumanoidRootPart=true,Camera=true,ViewmodelLight=true,MuzzlePart=true},{SurfaceGui=1,BillboardGui=1,Beam=1,Trail=1,Highlight=1,PointLight=1,SpotLight=1,SurfaceLight=1,Smoke=1,Fire=1,Sparkles=1,ParticleEmitter=2,Decal=3},{Shirt="ShirtTemplate",Pants="PantsTemplate"},{WeaponModel=true,WeaponAttachments=true};
local I=NumberSequence.new(1);
local R=j.weak();
local n=j.weak();
local E=j.weak();
local d=j.weak();
local w=j.weak();
local P=j.weak();
local r,L,Z,X,q=j.weak(),{},{},{};
local U,z,J=true,0,{};
local function y(f)local k=J[f];
if k then
    return k;
end;
k=nil;
if type(T)=="function"then local g,Q=pcall(T,f);
k=if g then
    if type(Q)=="table"then Q
else
    k
else
    k;
else
end;
if k then
else
    local T=j.module(j.storage,"Database","Custom","Weapons",f);
    k=if type(T)=="table"then T
else
    k;
end;
j.reclaim();
local j="other";
if k then
    local T,g,Q=k.Class,k.MuzzleType,k.Type;
    j=if T=="Melee"then"knife"else if T=="Grenade"then"grenades"else if T=="C4"then"bomb"else if T=="Weapon"then if g=="Sniper"then"snipers"else if g=="ShotGun"then"shotguns"else if g=="MachineGun"then"machine guns"else if Q=="Pistol"and g~="Zeus x27"then"pistols"else if Q=="Rifle"then"rifles"else if Q=="SMG"then"smgs"else j
else
    j;
else
end;
if k then
    J[f]=j;
end;
return j;
end;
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
local function h(b,T,J,f,k)local g,Q=J or x,R[b];
if Q then
else
    Q={mat=b.Material,col=b.Color,refl=b.Reflectance};
    if b:IsA("MeshPart")then
        Q.tex=b.TextureID;
    end;
    R[b]=Q;
    J=b:GetChildren();
    for c=1,#J,1 do
        local H=J[c];
        if H:IsA("SurfaceAppearance")then
            if n[H]==nil then
                n[H]=b;
                c=Q.sa;
                if c then
                else
                    c={};
                    Q.sa=c;
                end;
                c[#c+1]=H;
                H.Parent=nil;
            end;
        end;
    end;
end;
Q.gen=k;
if b.Material~=g then
    b.Material=g;
end;
if b.Color~=T then
    b.Color=T;
end;
if f then
    if b.Reflectance~=f then
        b.Reflectance=f;
    end;
    Q.lit=true;
elseif  Q.lit then
    Q.lit=nil;
    b.Reflectance=Q.refl;
end;
if Q.tex then
    if b.TextureID~=""then b.TextureID="";
end;
end;
end;
local function b(T,J,f,k,g)if not(k)then
    h(T,J,f,nil,g);
    return false;
end;
if T.Transparency<1 then
    if T.LocalTransparencyModifier<1 then
        h(T,J,f,1,g);
        return true;
    end;
end;
return false;
end;
local function h(T)local J=R[T];
if not(J)then
    return;
end;
R[T]=nil;
local f=T.Parent~=nil;
if f then
    T.Material=J.mat;
    T.Color=J.col;
    if J.lit then
        T.Reflectance=J.refl;
    end;
    if J.tex then
        T.TextureID=J.tex;
    end;
end;
local k=J.sa;
if k then
    for g=1,#k,1 do
        J=k[g];
        n[J]=nil;
        if f then
            J.Parent=T;
        end;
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
local function I(Q,c)local H=P[Q];
local _=H and H.k or B[Q.ClassName];
local B=Q[_];
if H then
    if B~=""then H.t=B;
end;
else
    H={k=_,t=B};
    P[Q]=H;
end;
H.gen=c;
if B~=""then Q[_]="";
end;
end;
local function B(Q)local c=P[Q];
if not(c)then
    return;
end;
P[Q]=nil;
if Q.Parent then
    Q[c.k]=c.t;
end;
end;
local function Q(c,H,_)local s=_ and"arm_tops"or"tool_tops";
local F=c[s];
if F~=nil then
    return F;
end;
local v,u,V=c.parts,c.arms,{};
for e=1,#v,1 do
    local l=v[e];
    if u[l]~=_ then
        while l and l~=H and not V[l]do
            V[l]=true;
            l=l.Parent;
        end;
    end;
end;
local e,l={},0;
F={};
for C=1,#v,1 do
    local W=v[C];
    if u[W]==_ then
        local _,v=W.Parent,W;
        while _ and _~=H and not V[_]do
            v=if _:IsA("Model")then
                _
            else
                v;
                _=_.Parent;
            end;
            if e[v]then
            else
                e[v]=true;
                l+=1;
                C=F;
                if l>8 then
                    F=false;
                    break;
                end;
                C[l]=v;
            end;
        else
        end;
    end;
    c[s]=F;
    return F;
end;
local function c(H,_,s)local F=L[H];
if F then
else
    local v=Instance.new("Highlight");
    v.FillTransparency=1;
    v.OutlineTransparency=0.2;
    v.DepthMode=p;
    v.Adornee=H;
    v.Parent=Y;
    F={inst=v};
    L[H]=F;
end;
F.gen=s;
if F.col~=_ then
    F.col=_;
    F.inst.OutlineColor=_:Lerp(A,0.6);
end;
end;
local function Y()for p,A in L,nil,nil do
    L[p]=nil;
    pcall(A.inst.Destroy,A.inst);
end;
end;
local p={restore_all=function()for A in R,nil,nil do
    h(A);
end;
for A,H in n,nil,nil do
    n[A]=nil;
    if H then
        if H.Parent then
            A.Parent=H;
        end;
    end;
end;
end,show_all=function()for A in E,nil,nil do
    J(A);
end;
for A in d,nil,nil do
    k(A);
end;
for A in w,nil,nil do
    a(A);
end;
for A in P,nil,nil do
    B(A);
end;
end,drop_cache=function()for A,n in r,nil,nil do
    if n.added then
        n.added:Disconnect();
    end;
    if n.gone then
        n.gone:Disconnect();
    end;
    r[A]=nil;
end;
for A=#X,1,-1 do
    X[A]:Disconnect();
    X[A]=nil;
end;
S(Z,0);
q,U=nil,true;
end,sync=function()local S,A,n,r=t.body_chams,t.tool_chams,t.third,t.hand_chams;
if S then
elseif  A then
elseif  n then
elseif  r then
elseif  next(R)==nil then
    if next(E)==nil then
        if next(d)==nil then
            if next(w)==nil then
                if next(P)==nil then
                    if next(L)==nil then
                        return;
                    end;
                end;
            end;
        end;
    end;
end;
local Z=O and O.getCurrentCharacter()or nil;
local O,X=Z and not Z.IsDestroyed and Z.Character or nil,N();
z+=1;
Z=z;
if O and S then
    local N=i(O,false);
    local q,U,z=N.parts,t.body_chams_col,t.body_chams_mat;
    local H,_,s=M[z]or x,z=="chrome",false;
    for z=1,#q,1 do
        s=if b(q[z],U,H,_,Z)then
            true
        else
            s;
        end;
        if s then
            H,_,q=N.texs,N.vis,N.cloth;
            for N=1,#H,1 do
                f(H[N],Z);
            end;
            for N=1,#_,1 do
                g(_[N],Z);
            end;
            for N=1,#q,1 do
                I(q[N],Z);
            end;
            c(O,U,Z);
        end;
    end;
    S,O=t.hand_chams_mat,t.tool_chams_mat;
    local N,I,q,U,z,H,_=M[S]or x,M[O]or x,S=="chrome",O=="chrome",t.hand_chams_col,t.tool_chams_col,G.hands;
    S,O=_ or r and(q or N==x),t.tool_chams_kinds;
    for t=1,#X,1 do
        local G=X[t];
        t=i(G,true);
        local M,s,F,v,u=t.parts,t.texs,t.arms,t.vis,A and(O==nil or O[y(G.Name)]==true);
        local V,e,l=u and(U or I==x),false,false;
        for x=1,#M,1 do
            local C=M[x];
            x=F[C];
            if n or _ and x then
                T(C,Z);
            else
                if x then
                    e=if r then
                        if b(C,z,N,q,Z)then
                            true
                        else
                            e
                        else
                            e;
                        else
                            l=if u then
                                if b(C,H,I,U,Z)then
                                    true
                                else
                                    l
                                else
                                    l;
                                end;
                            end;
                        end;
                        if n then
                            for T=1,#s,1 do
                                f(s[T],Z);
                            end;
                            for T=1,#v,1 do
                                g(v[T],Z);
                            end;
                        elseif  e or l then
                            if S and V then
                                c(G,l and H or z,Z);
                            else
                                F=Q(t,G,e);
                                if F then
                                    M=e and z or H;
                                    for t=1,#F,1 do
                                        c(F[t],M,Z);
                                    end;
                                end;
                            end;
                        end;
                    end;
                    if n and A then
                        S=o.model();
                        if S and(O==nil or O[y(o.name()or"")]==true)then
                            z,X=i(S,true).parts,false;
                            for o=1,#z,1 do
                                X=if b(z[o],H,I,U,Z)then
                                    true
                                else
                                    X;
                                end;
                                if X then
                                    c(S,H,Z);
                                end;
                            end;
                        end;
                        for b,S in R,nil,nil do
                            if S.gen~=Z then
                                h(b);
                            end;
                        end;
                        for h,b in E,nil,nil do
                            if b.gen~=Z then
                                J(h);
                            end;
                        end;
                        for h,b in d,nil,nil do
                            if b.gen~=Z then
                                k(h);
                            end;
                        end;
                        for h,b in w,nil,nil do
                            if b.gen~=Z then
                                a(h);
                            end;
                        end;
                        for h,b in P,nil,nil do
                            if b.gen~=Z then
                                B(h);
                            end;
                        end;
                        for h,b in L,nil,nil do
                            if b.gen~=Z then
                                L[h]=nil;
                                b.inst:Destroy();
                            end;
                        end;
                        j();
                    end
                };
                p.unload=function()Y();
                p.restore_all();
                p.show_all();
                p.drop_cache();
            end;
            K.teardown(p.unload);
            return p;
        end;
        
    local thirdPerson = D.H()
    thirdDependencies.H = thirdPerson
    local thirdVisuals = D.I()
    local perspectiveUndo = noirHook(cameraController, "setPerspective", function(original, firstPerson, arg, distance, ...)
        if thirdWorld.third then return original(false, arg, thirdWorld.third_dist, ...) end
        return original(firstPerson, arg, distance, ...)
    end)
    if perspectiveUndo then table.insert(undo, perspectiveUndo) end
    local thirdWasOn = false
    RunService:BindToRenderStep(cameraBinding, Enum.RenderPriority.Camera.Value - 1, function()
        local enabled = NOIR_FLAGS.thirdperson == true
        if enabled and not thirdWasOn then
            savedCamera = { mode = localPlayer.CameraMode, min = localPlayer.CameraMinZoomDistance,
                max = localPlayer.CameraMaxZoomDistance }
        end
        thirdWorld.third, thirdWorld.third_dist = enabled, NOIR_CFG.world.thirdDistance
        thirdPerson.step()
        if thirdWasOn and not enabled then restoreCamera() end
        thirdWasOn = enabled
    end)
    local viewmodelBinding = cameraBinding .. "_Viewmodel"
    RunService:BindToRenderStep(viewmodelBinding, Enum.RenderPriority.Camera.Value + 1, function()
        local camera = workspace.CurrentCamera
        thirdVisuals.sync()
    end)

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
        guard(drawCrosshair)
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
            RunService:UnbindFromRenderStep(cameraBinding)
            RunService:UnbindFromRenderStep(viewmodelBinding)
            thirdWorld.third = false
            for index = #thirdCleanup, 1, -1 do pcall(thirdCleanup[index]) end
            restoreCamera()
            for _, name in { "fullbright", "nofog", "time", "exposure" } do release(name) end
            if bloomEffect then bloomEffect:Destroy() end
            if colorEffect then colorEffect:Destroy() end
            for _, revert in undo do pcall(revert) end
            if appliedFov and cameraController then pcall(cameraController.updateCameraFOV, DEFAULT_FOV) end
            gui:Destroy()
            globals.NoirExtras = nil
        end,
    }
end
-- ===== end of Noir Extras =====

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
        bhop = "hold jump to hop", strafe = "air strafes into the direction you turn",
        edgejump = "jumps at ledges instead of falling", jumpbug = "jumps on the landing tick to keep speed",
        reload = "reloads when the magazine runs low",
        autoplant = "hold C4 on a site", autodefuse = "stand within 5 studs as CT",
        autobuy = "buys your list when the buy window opens",
        thirdperson = "moves the camera behind you; collision limited",
        crosshair = "draws a configurable crosshair at screen center",
        exposure = "overrides local exposure", bloom = "adds a local bloom effect",
        colorcorrection = "adds local color correction",
        fov = "camera field of view, scope zoom untouched",
        fullbright = "flat bright lighting, no shadows", nofog = "removes fog and haze", time = "local time of day",
    }
    local THEME = {
        bg = Color3.fromRGB(13, 13, 17), side = Color3.fromRGB(17, 17, 22), card = Color3.fromRGB(22, 22, 28),
        field = Color3.fromRGB(31, 31, 39), hover = Color3.fromRGB(40, 40, 50), line = Color3.fromRGB(44, 44, 55),
        text = Color3.fromRGB(232, 232, 240), dim = Color3.fromRGB(132, 132, 148),
    }
    local ui = { key = Enum.KeyCode.Insert, accent = Color3.new(1, 1, 1), watermark = true, scale = "auto",
        keylist = true, toasts = true }

    local connections, painters = {}, {}
    local controls = {} -- id -> { get, set }, everything here goes into configs
    local binds = {}    -- flag -> { key = KeyCode?, hold = boolean }
    local listening, sliding, drag = nil, nil, nil
    local entries, sectionTab, tabOrder = {}, {}, {} -- for search
    local building = nil
    local featureNames, featureOrder = {}, {}

    local function painter(fn) table.insert(painters, fn) fn() end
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
        make("UICorner", parent, { CornerRadius = UDim.new(0, radius or 6) })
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

    -- keep a dragged element on screen, top-left wins if it does not fit
    local function clampToScreen(target)
        local screen, at, size = gui.AbsoluteSize, target.AbsolutePosition, target.AbsoluteSize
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
    local open = button(gui, {
        Position = UDim2.new(0, 12, 0.3, 0), Size = UDim2.fromOffset(38, 38), Text = "N",
        Font = Enum.Font.GothamBlack, TextSize = 17, BackgroundColor3 = THEME.bg,
    })
    round(open, 10)
    local openStroke = outline(open, ui.accent, 0.35)
    painter(function() open.TextColor3, openStroke.Color = ui.accent, ui.accent end)

    -- status bar
    local mark = frame(gui, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = UDim2.fromOffset(190, 28),
        BackgroundColor3 = THEME.bg, BackgroundTransparency = 0.08, Active = true,
    })
    round(mark, 8)
    outline(mark)
    local dot = round(frame(mark, { Position = UDim2.new(0, 10, 0.5, -3), Size = UDim2.fromOffset(6, 6) }), 3)
    painter(function() dot.BackgroundColor3 = ui.accent end)
    local markText = label(mark, {
        Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -30, 1, 0), Text = "NOIR", TextSize = 11,
    })

    -- keybind list
    local keys = label(gui, {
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
    outline(window)
    local view = workspace.CurrentCamera.ViewportSize
    local autoScale = math.clamp(math.min(view.X / 620, view.Y / 450), 0.5, 1)
    local scale = make("UIScale", window, { Scale = autoScale })
    local function targetScale()
        return ui.scale == "auto" and autoScale or tonumber((string.sub(ui.scale, 1, -2))) or 1
    end
    -- Modal button frees the mouse in first person while the menu is open
    make("TextButton", window, { Modal = true, Size = UDim2.fromOffset(0, 0), Text = "", BackgroundTransparency = 1 })

    local header = make("Frame", window, { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Active = true })
    local logo = round(label(header, {
        Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(26, 26), Text = "N", BackgroundTransparency = 0,
        Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center,
    }), 7)
    painter(function() logo.BackgroundColor3, logo.TextColor3 = ui.accent, onAccent() end)
    label(header, { Position = UDim2.fromOffset(47, 8), Size = UDim2.fromOffset(100, 15), Text = "NOIR", Font = Enum.Font.GothamBlack, TextSize = 14 })
    label(header, { Position = UDim2.fromOffset(47, 24), Size = UDim2.fromOffset(100, 12), Text = "bloxstrike", TextColor3 = THEME.dim, TextSize = 10 })

    local searchBox = round(make("TextBox", window, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -44, 0, 10), Size = UDim2.fromOffset(180, 24),
        BackgroundColor3 = THEME.card, BorderSizePixel = 0, TextColor3 = THEME.text, PlaceholderColor3 = THEME.dim,
        Font = Enum.Font.GothamMedium, TextSize = 11, Text = "", PlaceholderText = "search...", ClearTextOnFocus = false,
    }), 7)
    outline(searchBox)
    local close = round(button(window, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(28, 24),
        Text = "×", TextSize = 17, TextColor3 = THEME.dim, BackgroundColor3 = THEME.card,
    }), 7)
    hover(close, THEME.card, THEME.hover)

    local stripe = frame(window, { Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1) })
    local stripeFade = make("UIGradient", stripe, {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 0.9),
        }),
    })
    painter(function() stripeFade.Color = ColorSequence.new(ui.accent) end)

    local side = make("Frame", window, {
        Position = UDim2.fromOffset(8, 53), Size = UDim2.new(0, 108, 1, -85), BackgroundTransparency = 1,
    })
    list(side, 4)
    label(window, {
        Position = UDim2.new(0, 14, 1, -24), Size = UDim2.fromOffset(104, 16), Text = localPlayer.DisplayName,
        TextColor3 = THEME.dim, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local footer = label(window, {
        Position = UDim2.new(0, 126, 1, -24), Size = UDim2.new(1, -136, 0, 16), Text = "", TextColor3 = THEME.dim, TextSize = 10,
    })

    -- ---------- widgets ----------
    local pages, current = {}, nil
    local function select(name)
        if current == name then return end
        current = name
        repaint()
        local page = pages[name]
        if page then
            page.Position = UDim2.fromOffset(134, 53)
            tween(page, { Position = UDim2.fromOffset(124, 53) })
        end
    end
    local function tab(name)
        building = name
        table.insert(tabOrder, name)
        local tabButton = round(button(side, {
            Size = UDim2.new(1, 0, 0, 32), Text = "      " .. name, BackgroundColor3 = THEME.card,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row), 8)
        local edge = round(frame(tabButton, { Position = UDim2.new(0, 7, 0.5, -7), Size = UDim2.fromOffset(3, 14) }), 2)
        local page = make("ScrollingFrame", window, {
            Position = UDim2.fromOffset(124, 53), Size = UDim2.new(1, -132, 1, -83), BackgroundTransparency = 1,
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
        }, row), 9)
        outline(box)
        sectionTab[box] = building
        pad(box, 10, 9, 10)
        list(box, 6)
        label(box, {
            Size = UDim2.new(1, 0, 0, 14), Text = name, TextColor3 = THEME.dim, Font = Enum.Font.GothamBold, TextSize = 10,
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
        local line = blank(parent, 22)
        local hit = button(line, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
        local text = label(hit, { Size = UDim2.new(1, -(36 + (reserve or 0)), 1, 0), Text = name, TextTruncate = Enum.TextTruncate.AtEnd })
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
                BackgroundColor3 = on and onAccent() or THEME.dim,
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
    local function feature(parent, flag, name)
        local line = check(parent, flag, name, function() return NOIR_FLAGS[flag] end,
            function(v) setFlag(flag, v) end, 46)
        featureNames[flag] = name
        table.insert(featureOrder, flag)
        line.MouseEnter:Connect(function() footer.Text = HINTS[flag] or "" end)
        line.MouseLeave:Connect(function() footer.Text = "" end)
        local bind = { key = nil, hold = false }
        binds[flag] = bind
        local chip = round(button(line, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -36, 0.5, 0), Size = UDim2.fromOffset(42, 16),
            TextSize = 9, TextTruncate = Enum.TextTruncate.AtEnd,
        }), 4)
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
        local line = blank(parent, 32)
        label(line, { Size = UDim2.new(0.65, 0, 0, 16), Text = name })
        local value = label(line, {
            Position = UDim2.fromScale(0.65, 0), Size = UDim2.new(0.35, 0, 0, 16),
            TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.dim, TextSize = 11,
        })
        local hit = button(line, { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1 })
        local track = round(frame(hit, {
            Position = UDim2.new(0, 5, 0.5, -2), Size = UDim2.new(1, -10, 0, 5),
            BackgroundColor3 = gradient and Color3.new(1, 1, 1) or THEME.field,
        }), 3)
        local fill = round(frame(track, { BackgroundTransparency = gradient and 1 or 0 }), 3)
        round(frame(fill, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(11, 11),
            BackgroundColor3 = Color3.new(1, 1, 1),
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
        local caption = label(head, { Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -40, 1, 0), Text = text, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd })
        hover(head, THEME.field, THEME.hover)
        return head, caption
    end

    -- dropdown that unfolds inside its section; refresh(options) swaps the list
    local function choice(parent, id, name, target, field, options)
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
            caption.Text = name .. ":  " .. tostring(target[field] or "-")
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

    -- dropdown of booleans in one table: every option toggles a key (hitbox lists)
    local function multiChoice(parent, id, name, target, options)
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
            local picked = {}
            for _, option in options do
                if target[option] == true then table.insert(picked, option) end
            end
            caption.Text = name .. ":  " .. (#picked > 0 and table.concat(picked, ", ") or "-")
            arrow.Text = drop.Visible and "▲" or "▼"
            for option, item in items do
                item.TextColor3 = target[option] == true and ui.accent or THEME.dim
            end
        end)
        for _, option in options do
            local item = round(button(drop, {
                Size = UDim2.new(1, 0, 0, 20), Text = option, BackgroundColor3 = THEME.bg, TextSize = 11,
                TextColor3 = THEME.dim,
            }, row), 5)
            hover(item, THEME.bg, THEME.hover)
            item.Activated:Connect(function()
                target[option] = not target[option]
                repaint()
            end)
            items[option] = item
        end
        head.Activated:Connect(function() drop.Visible = not drop.Visible repaint() end)
        if id then
            controls[id] = {
                get = function()
                    local picked = {}
                    for _, option in options do
                        if target[option] == true then table.insert(picked, option) end
                    end
                    return picked
                end,
                set = function(v)
                    if type(v) ~= "table" then return end
                    local allow = {}
                    for _, option in v do allow[option] = true end
                    for _, option in options do target[option] = allow[option] == true end
                    repaint()
                end,
            }
        end
        register(holder, name, parent)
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
        local b = round(button(parent, { Size = UDim2.new(1, 0, 0, 26), Text = name, TextSize = 11 }, row), 6)
        hover(b, THEME.field, THEME.hover)
        b.Activated:Connect(fn)
        return b
    end

    -- ---------- layout ----------
    local left, right = tab("aim")
    local box = section(left, "SILENT AIM")
    feature(box, "silent", "silent aim")
    feature(box, "autoshoot", "auto shoot")
    slider(box, "aim.interval", "shot interval", NOIR_CFG.autoshoot, "interval", 0.05, 0.5, 2, "s")
    feature(box, "wall", "auto wall")
    check(box, "aim.visible", "visible only", function() return SETTINGS.visibleOnly end,
        function(v) SETTINGS.visibleOnly = v repaint() end)
    box = section(left, "WEAPON")
    feature(box, "norecoil", "no recoil")
    feature(box, "nospread", "no spread")
    box = section(right, "TARGETING")
    choice(box, "aim.prefer", "prefer", SETTINGS, "prefer", { "head", "chest", "stomach", "arms", "legs" })
    slider(box, "aim.fov", "fov", SETTINGS, "maxAngle", 1, 180, 0, " deg")
    feature(box, "fovcircle", "fov circle")
    colorPicker(box, "aim.circlecolor", "circle color", SETTINGS, "circleColor")
    box = section(right, "MULTIPOINT")
    check(box, "aim.multipoint", "multipoints", function() return SETTINGS.multipoint end,
        function(v) SETTINGS.multipoint = v repaint() end)
    multiChoice(box, "aim.hitbox", "hitboxes", SETTINGS.hitbox, MP_ORDER)
    slider(box, "aim.size.head", "head size", SETTINGS.size, "head", 0, 100, 0, "%")
    slider(box, "aim.size.chest", "chest size", SETTINGS.size, "chest", 0, 100, 0, "%")
    slider(box, "aim.size.stomach", "stomach size", SETTINGS.size, "stomach", 0, 100, 0, "%")
    slider(box, "aim.size.arms", "arms size", SETTINGS.size, "arms", 0, 100, 0, "%")
    slider(box, "aim.size.legs", "legs size", SETTINGS.size, "legs", 0, 100, 0, "%")

    left, right = tab("trigger")
    box = section(left, "TRIGGER BOT")
    feature(box, "trigger", "trigger bot")
    box = section(right, "TIMING")
    slider(box, "trigger.delay", "delay", NOIR_CFG.trigger, "delay", 0, 0.5, 2, "s")
    slider(box, "trigger.interval", "interval", NOIR_CFG.trigger, "interval", 0.05, 0.5, 2, "s")
    slider(box, "trigger.range", "range", NOIR_CFG.trigger, "maxRange", 50, 1000, 0, " st")
    multiChoice(box, "trigger.hitbox", "hitboxes", NOIR_CFG.trigger.hitbox, MP_ORDER)

    left, right = tab("visuals")
    box = section(left, "PLAYERS")
    feature(box, "esp", "player esp")
    slider(box, "esp.distance", "max distance", NOIR_CFG.esp, "maxDistance", 100, 3000, 0, " st")
    slider(box, "esp.danger", "danger distance", NOIR_CFG.esp, "dangerDistance", 0, 200, 0, " st")
    colorPicker(box, "esp.color", "esp color", NOIR_CFG.esp, "color")
    box = section(left, "ESP ELEMENTS")
    for _, item in { { "boxes", "boxes" }, { "names", "names" }, { "distance", "distance" },
        { "health", "health bar and value" }, { "arrows", "off-screen arrows" }, { "gem", "marker" } } do
        local key = item[1]
        check(box, "esp." .. key, item[2], function() return NOIR_CFG.esp[key] end,
            function(value) NOIR_CFG.esp[key] = value repaint() end)
    end
    box = section(right, "WORLD")
    feature(box, "bomb", "bomb esp")
    feature(box, "noflash", "anti flash")
    feature(box, "nosmoke", "anti smoke")

    left, right = tab("world")
    box = section(left, "CAMERA")
    feature(box, "fov", "custom fov")
    slider(box, "world.fov", "fov", NOIR_CFG.world, "fov", 70, 120, 0, " deg")
    feature(box, "thirdperson", "third person")
    slider(box, "world.thirdDistance", "distance", NOIR_CFG.world, "thirdDistance", 1, 30, 0, " st")
    box = section(left, "CROSSHAIR")
    feature(box, "crosshair", "force crosshair")
    slider(box, "world.crossSize", "size", NOIR_CFG.world, "crossSize", 2, 40, 0, " px")
    slider(box, "world.crossGap", "gap", NOIR_CFG.world, "crossGap", 0, 40, 0, " px")
    slider(box, "world.crossThickness", "thickness", NOIR_CFG.world, "crossThickness", 1, 8, 0, " px")
    colorPicker(box, "world.crossColor", "color", NOIR_CFG.world, "crossColor")
    box = section(right, "LIGHTING")
    feature(box, "fullbright", "fullbright")
    feature(box, "nofog", "no fog")
    feature(box, "time", "time of day")
    slider(box, "world.hour", "hour", NOIR_CFG.world, "hour", 0, 24, 1, "h")
    feature(box, "exposure", "exposure")
    slider(box, "world.exposure", "exposure value", NOIR_CFG.world, "exposure", -3, 3, 1)
    box = section(right, "BLOOM")
    feature(box, "bloom", "bloom")
    slider(box, "world.bloomIntensity", "intensity", NOIR_CFG.world, "bloomIntensity", 0, 4, 1)
    slider(box, "world.bloomSize", "size", NOIR_CFG.world, "bloomSize", 1, 56, 0)
    slider(box, "world.bloomThreshold", "threshold", NOIR_CFG.world, "bloomThreshold", 0, 5, 1)
    box = section(right, "COLOR CORRECTION")
    feature(box, "colorcorrection", "color correction")
    slider(box, "world.ccBrightness", "brightness", NOIR_CFG.world, "ccBrightness", -1, 1, 2)
    slider(box, "world.ccContrast", "contrast", NOIR_CFG.world, "ccContrast", -1, 2, 2)
    slider(box, "world.ccSaturation", "saturation", NOIR_CFG.world, "ccSaturation", -1, 2, 2)
    colorPicker(box, "world.ccTint", "tint", NOIR_CFG.world, "ccTint")

    left, right = tab("misc")
    box = section(left, "MOVEMENT")
    feature(box, "bhop", "bhop")
    feature(box, "strafe", "auto strafe")
    feature(box, "edgejump", "edge jump")
    feature(box, "jumpbug", "jump bug")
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
    colorPicker(box, "ui.accent", "accent", ui, "accent")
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
    label(box, { Size = UDim2.new(1, 0, 0, 28), Text = "bind: click chip  /  right click: hold or toggle",
        TextColor3 = THEME.dim, TextSize = 10, TextWrapped = true }, row)
    action(box, "reset positions", function()
        for _, item in movable do item.target.Position = item.home end
    end)

    local function unloadAll()
        for _, name in { "NoirMenu", "NoirExtras", "NoirESP", "NoirBomb", "NoirTrigger", "NoirBhop", "NoirVision", "NoirReload", "NoirObjective" } do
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
        markText.Text = string.format("NOIR   %d fps   %d ms", math.floor(frames / (now - last) + 0.5), good and math.floor(ping) or 0)
        frames, last = 0, now
    end))

    globals.NoirMenu = {
        unload = function()
            for _, connection in connections do connection:Disconnect() end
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
