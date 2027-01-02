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
		-- hitbox groups that multipoints may use (the preferred bone is always tried)
		head = true, chest = true, stomach = true, arms = true, legs = true,
		circleColor = Color3.new(1, 1, 1),
	},
	autoshoot = { interval = 0.1, scanInterval = 0.03 },
	trigger = { delay = 0.08, interval = 0.1, maxRange = 500 },
	esp = { maxDistance = 1500, dangerDistance = 60, scanInterval = 0.2, defaultMaxHealth = 100,
		color = Color3.new(1, 1, 1) },
	reload = { minRounds = 1, cooldown = 0.8 }, -- minRounds 1 = reload on empty magazine
	world = { fov = 90, hour = 12 },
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
    autoscope = false, hitlog = false, antiaim = false, viewmodel = false, autostrafe = false, edgejump = false, knifebot = false, knifeheavy = false, zeusbot = false, slowwalk = false, hitmarker = false, hitsound = false, autoplant = false, autodefuse = false,
    norecoil = false, nospread = false, fovcircle = false, autobuy = false,
    fov = false, fullbright = false, nofog = false, time = false,
}
local NOIR_AA = { mode = "back", speed = 720, pitchDown = true } -- speed: deg/s for spin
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

    -- fake yaw for others, Move is rotated back so walking is unchanged (yaw in radians)
    local jitterSide = 1
    local function antiAim(input, move)
        local real = tonumber(input.LookYaw)
        if not real then return end
        local offset = math.pi
        if NOIR_AA.mode == "spin" then
            offset = (os.clock() * math.rad(NOIR_AA.speed)) % (2 * math.pi)
        elseif NOIR_AA.mode == "jitter" then
            jitterSide = -jitterSide
            offset = math.pi + jitterSide * math.rad(45)
        end
        local fake = (real + offset + math.pi) % (2 * math.pi) - math.pi
        local s, c = math.sin(real), math.cos(real)
        local world = Vector3.new(c, 0, -s) * move.X + Vector3.new(s, 0, c) * move.Y
        s, c = math.sin(fake), math.cos(fake)
        input.Move = Vector2.new(c * world.X - s * world.Z, s * world.X + c * world.Z)
        input.LookYaw = fake
        if NOIR_AA.pitchDown then input.VerticalLook = -0.98 end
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
        end
        if NOIR_FLAGS.slowwalk and walkBit then
            input.Buttons = bit32.bor(tonumber(input.Buttons) or 0, walkBit)
        end
        if NOIR_FLAGS.antiaim then
            antiAim(input, typeof(input.Move) == "Vector2" and input.Move or move) -- VERIFY: watch a second account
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

local HITBOXES = {
	{ "head", { "Head" } },
	{ "chest", { "UpperTorso" } },
	{ "stomach", { "LowerTorso" } },
	{ "arms", { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" } },
	{ "legs", { "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" } },
}

-- DamagePerPart is keyed by body group, not by part name (map as in shitaro)
local DAMAGE_KEY = {
	Head = "Head", UpperTorso = "Torso", LowerTorso = "Torso", Torso = "Torso",
	LeftUpperArm = "Arms", RightUpperArm = "Arms", LeftLowerArm = "Arms", RightLowerArm = "Arms",
	LeftHand = "Arms", RightHand = "Arms",
	LeftUpperLeg = "Legs", RightUpperLeg = "Legs", LeftLowerLeg = "Legs", RightLowerLeg = "Legs",
	LeftFoot = "Legs", RightFoot = "Legs",
}

-- estimated damage of one hit against the wanted minimum (formula as in shitaro)
local function dealsEnough(props: any, enemy: any, partName: string, distance: number, wallbang: boolean): boolean
	if SETTINGS.minDamage <= 0 then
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
	local armor = tonumber(owner:GetAttribute("Armor")) or tonumber(enemy:GetAttribute("Armor")) or 0
	local helmet = owner:GetAttribute("Helmet") or owner:GetAttribute("HasHelmet")
	if armor > 0 and (partName ~= "Head" or helmet) then
		local reduced = damage * math.clamp(tonumber(props.ArmorPenetration) or 1, 0, 1)
		if (damage - reduced) * 0.5 > armor then
			reduced = damage - armor * 2
		end
		damage = reduced
	end
	local health = tonumber(owner:GetAttribute("Health")) or tonumber(enemy:GetAttribute("Health")) or 100
	return damage >= math.min(SETTINGS.minDamage, health)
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
	local bestDirection: Vector3? = nil
	local maxAngle, bestScore = math.rad(SETTINGS.maxAngle), math.huge
	for _, enemy in listEnemies() do
		local part = enemy:FindFirstChild(SETTINGS.aimPart) or enemy.PrimaryPart
		if part and part:IsA("BasePart") then
			local angle = look:Angle(part.Position - origin)
			local score = angle -- lower wins
			if SETTINGS.target == "distance" then
				score = (part.Position - origin).Magnitude
			elseif SETTINGS.target == "health" then
				score = tonumber(enemy:GetAttribute("Health")) or math.huge -- VERIFY: print(enemy:GetAttributes())
				score = math.min(score, 1e6) + angle * 0.01
			end
			if angle < maxAngle and score < bestScore then
				local direction = reachablePoint(enemy, part, origin, range, penetration, props)
				if direction then
					bestDirection, bestScore = direction, score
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
            local target = directionToEnemy(camera.CFrame:PointToWorldSpace(shot.offset), camera.CFrame.LookVector,
                props.Range or 500, tonumber(props.Penetration) or 0, props)
            if not target then return end

            if NOIR_FLAGS.autoscope and props.HasScope and not weapon.IsAiming and type(weapon.scope) == "function" then
                NOIR_WALL.nextShot = now + 0.25 -- let the scope settle, then shoot
                weapon:scope() -- OK: used by shitaro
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

-- ===== Noir Skin Engine: the full skinchanger from BloxStrike.lua (schema, hooks, paint, inventory) =====
do
    local RunService = game:GetService("RunService")\n    -- Stop: getgenv().NoirSkins.unload()
    if globals.NoirSkins then pcall(globals.NoirSkins.unload) end

    -- safe require by child path
    local function getModule(...)
        local path = { ... }
        local node = ReplicatedStorage
        for _, name in ipairs(path) do
            node = node and node:FindFirstChild(name)
            if not node then break end
        end
        if node and node:IsA("ModuleScript") then
            local ok, result = pcall(require, node)
            if ok then return result end
        end
        return nil
    end

    local function buildSkinChanger()

        local kNormalizeInventory=false
        local kSelectionTick=0.2
        local kInventoryTick=0.25
        local kRetryFast,kRetrySlow=1,10

        local q={Enabled=false,KnifeModel="Stock",GloveModel="Stock",KnifeSkin="Stock",GloveSkin="Stock",
                 KnifeWear=0,KnifeStat=false,Ready=false,SchemaVersion=0,Status="off",SchemaStatus="fallback list",
                 WeaponName="None",WeaponSkins={},DebugSel="",DebugHits="",DebugSeen=""}
        globals.NoirSkinEngine=q

        local baseModels={
            knife={"Butterfly Knife","Karambit","M9 Bayonet","Flip Knife","Gut Knife","Skeleton Knife","Stiletto Knife","LightSaber"},
            glove={"Sports Gloves","Driver Gloves","Operator Gloves","Hand Wraps"}}
        local modelType={knife="Melee",glove="Glove"}
        local nameKind={["T Knife"]="knife",["CT Knife"]="knife",["T Glove"]="glove",["CT Glove"]="glove"}
        local slotKind={["T Knife_Stock"]="knife",["CT Knife_Stock"]="knife",["T Glove_Stock"]="glove",["CT Glove_Stock"]="glove"}

        local skinMethods={"GetCameraModel","GetBaseWeaponModel","GetMagazine","GetSkinInformation"}
        local inventoryKeys={"Name","Skin","Float","StatTrack","NameTag","Charm","Stickers"}

        local sel={knife={model="Stock",skin="Stock",wear=0,stat=false},glove={model="Stock",skin="Stock",wear=0,stat=false}}
        local active,alive=false,true
        local weaponSkin={}
        local hits={cam=0,weapon=0,props=0,info=0,key=0,other=0}
        local mine=setmetatable({},{__mode="k"})
        local seen,seenList={},{}
        local function note(item)
            if type(item)=="string" and not seen[item] and #seenList<10 then seen[item]=true;seenList[#seenList+1]=item end
        end
        local hooks={fields={},detours={},upvalues={}}
        local done={}
        local store
        local snapshot=setmetatable({},{__mode="k"})

        local schema,schemaModule,schemaStop,pendingSchema
        local schemaActive,schemaSerial=false,0
        local nonremovable=setmetatable({},{__mode="k"})
        local lists,sets={knife={"Stock"},glove={"Stock"}},{knife={Stock=true},glove={Stock=true}}
        local weaponList={"None"}
        local lastModelSig

        local function buildModels()
            local newLists,newSets={},{}
            for kind,base in pairs(baseModels) do
                local want=modelType[kind]
                local found,seen={},{}
                if type(schema)=="table" then
                    local examined,rows=0,0
                    for name,entries in pairs(schema) do
                        examined=examined+1;if examined>1500 then break end
                        if type(name)=="string" and name~="" and name~="Stock" and nameKind[name]==nil and #name<=80
                            and not name:find("[%c<>]") and type(entries)=="table" and not seen[name] then
                            for _,entry in pairs(entries) do
                                rows=rows+1;if rows>8000 then break end
                                if type(entry)=="table" and entry.type==want and entry.isEnabled==true
                                    and type(entry.skin)=="string" and entry.skin~="" and entry.skin~="Stock" then
                                    seen[name]=true;found[#found+1]=name;break
                                end
                            end
                            if rows>8000 then break end
                        end
                    end
                end
                local list
                if #found==0 then
                    list=table.clone(base)
                else
                    local order={};for i,n in ipairs(base) do order[n]=i end
                    table.sort(found,function(a,b)
                        local x,y=order[a] or math.huge,order[b] or math.huge
                        if x~=y then return x<y end
                        return a<b
                    end)
                    list=found
                end
                table.insert(list,1,"Stock")
                local set={};for _,n in ipairs(list) do set[n]=true end
                newLists[kind]=list;newSets[kind]=set
            end
            lists,sets=newLists,newSets

            local weapons,seenWeapon={},{}
            if type(schema)=="table" then
                local examined,rows=0,0
                for name,entries in pairs(schema) do
                    examined=examined+1;if examined>1500 then break end
                    if type(name)=="string" and name~="" and name~="Stock" and nameKind[name]==nil and #name<=80
                        and not name:find("[%c<>]") and type(entries)=="table" and not seenWeapon[name] then
                        for _,entry in pairs(entries) do
                            rows=rows+1;if rows>8000 then break end
                            if type(entry)=="table" and entry.type~="Melee" and entry.type~="Glove" and entry.isEnabled==true
                                and type(entry.skin)=="string" and entry.skin~="" and entry.skin~="Stock" then
                                seenWeapon[name]=true;weapons[#weapons+1]=name;break
                            end
                        end
                        if rows>8000 then break end
                    end
                end
            end
            table.sort(weapons,function(a,b)local x,y=a:lower(),b:lower();if x==y then return a<b end;return x<y end)
            if #weapons>300 then for i=#weapons,301,-1 do weapons[i]=nil end end
            table.insert(weapons,1,"None")
            weaponList=weapons
            local sig=table.concat(lists.knife,"\0").."|"..table.concat(lists.glove,"\0").."|"..table.concat(weaponList,"\0")
            if sig~=lastModelSig then lastModelSig=sig;q.SchemaVersion=q.SchemaVersion+1 end
        end
        buildModels()

        function q.GetModels(kind)return table.clone(lists[kind] or {"Stock"})end
        function q.GetWeapons()return table.clone(weaponList)end

        local function applySchema(data)
            if type(data)~="table" or data==schema then return end
            schema=data;buildModels()
            q.SchemaStatus="schema received · "..tostring(#lists.knife-1).." knife / "..tostring(#lists.glove-1).." glove model(s)"
        end
        function q.StopSchema()
            schemaActive=false;schemaSerial=schemaSerial+1;pendingSchema=nil
            local previous,stop=schemaModule,schemaStop;schemaStop=nil
            local ok=true
            if type(stop)=="function" then ok=pcall(stop)
            elseif stop~=nil then ok=pcall(function()stop:Disconnect()end) end
            if not ok and previous then nonremovable[previous]=true end
            schemaModule=nil
        end
        function q.SyncSchema()
            local target=getModule("Database","Components","Libraries","Skins")
            if target~=schemaModule then
                q.StopSchema();schemaModule=target
                schema=nil;buildModels();q.SchemaStatus="fallback list"
            end
            if type(target)=="table" and type(target.ObserveItemStockSchemas)=="function" and not schemaActive and not nonremovable[target] then
                schemaSerial=schemaSerial+1;local serial=schemaSerial;schemaActive=true
                local function received(value)
                    if schemaActive and schemaSerial==serial and type(value)=="table" then pendingSchema=value end
                end
                nonremovable[target]=true
                local ok,result=pcall(target.ObserveItemStockSchemas,received)
                if ok then
                    if type(result)=="function" or typeof(result)=="RBXScriptConnection" or (type(result)=="table" and type(result.Disconnect)=="function") then
                        schemaStop=result;nonremovable[target]=nil
                    end
                    q.SchemaStatus="schema listener connected; waiting for data"
                else
                    schemaActive=false;schemaSerial=schemaSerial+1;pendingSchema=nil;q.SchemaStatus="schema unavailable · fallback list"
                end
            end
            local data=pendingSchema;pendingSchema=nil
            if data then
                local ok=pcall(applySchema,data)
                if not ok then schema=nil;buildModels();q.SchemaStatus="schema invalid · fallback list" end
            end
        end

        local function chosenSkin(inputValue,model)
            local skinName=type(inputValue)=="string" and inputValue:match("^%s*(.-)%s*$") or "Stock"
            if #skinName>80 then return "Stock" end
            if skinName=="Stock" or skinName=="" then return "Stock" end
            local known=q.ValidSkins and q.ValidSkins[model]
            if type(known)=="table" and not known[skinName] then return "Stock" end
            return skinName
        end
        q.ResolveSkin=chosenSkin

        local function refreshSelection()
            local k,g=sel.knife,sel.glove
            local km=sets.knife[q.KnifeModel] and q.KnifeModel or "Stock"
            local gm=sets.glove[q.GloveModel] and q.GloveModel or "Stock"
            k.model=km;k.skin=km=="Stock" and "Stock" or chosenSkin(q.KnifeSkin,km)
            k.wear=math.max(0,math.min(1,tonumber(q.KnifeWear) or 0));k.stat=q.KnifeStat==true
            g.model=gm;g.skin=gm=="Stock" and "Stock" or chosenSkin(q.GloveSkin,gm)
            for name in pairs(weaponSkin) do weaponSkin[name]=nil end
            local anyWeapon=false
            if type(q.WeaponSkins)=="table" then
                for name,skin in pairs(q.WeaponSkins) do
                    if type(name)=="string" and name~="None" and type(skin)=="string" and skin~="" and skin~="Stock" then
                        weaponSkin[name]=skin;anyWeapon=true
                    end
                end
            end
            active=alive and q.Enabled==true and (km~="Stock" or gm~="Stock" or anyWeapon)
        end
        q.Apply=refreshSelection

        local function requireAny(...)
            local node=ReplicatedStorage
            for _,name in ipairs({...}) do
                node=node and node:FindFirstChild(name)
                if not node then return nil end
            end
            if not node:IsA("ModuleScript") then return nil end
            local ok,result=pcall(require,node)
            if ok then return result end
            return nil
        end
        local function setField(tbl,key,value)
            local unlocked=false
            if type(isreadonly)=="function" and type(setreadonly)=="function" then
                local ok,locked=pcall(isreadonly,tbl)
                if ok and locked then unlocked=pcall(setreadonly,tbl,false) end
            end
            local ok=pcall(function()tbl[key]=value end)
            if unlocked then pcall(setreadonly,tbl,true) end
            return ok and tbl[key]==value
        end
        local function hookField(tbl,name,make)
            local original=tbl[name]
            if type(original)~="function" then return false end
            local wrapper=make(original)
            if type(wrapper)~="function" or not setField(tbl,name,wrapper) then return false end
            hooks.fields[#hooks.fields+1]={tbl=tbl,name=name,original=original,wrapper=wrapper}
            return true
        end
        local wrapc=newcclosure or function(f)return f end
        local rawHook=hookfunction or replaceclosure
        local function detour(target,make)
            if type(rawHook)~="function" or type(target)~="function" then return false end
            local original
            local replacement=wrapc(make(function()return original end))
            local ok,old=pcall(rawHook,target,replacement)
            if not ok or type(old)~="function" then return false end
            original=old;hooks.detours[#hooks.detours+1]=target
            return true
        end

        local ownSource
        do
            local ok,src=pcall(function()local s=debug.info(1,"s");return s end)
            ownSource=ok and src or nil
        end
        local sourceRank={}
        local function callerRank()
            if not (debug and type(debug.info)=="function") then return 0 end
            local best=0
            for level=1,8 do
                local ok,src=pcall(debug.info,level,"s")
                if not ok or src==nil then break end
                if src~=ownSource and type(src)=="string" then
                    local rank=sourceRank[src]
                    if rank==nil then
                        rank=0
                        if #src<512 then
                            if src:find("Viewmodel",1,true) then rank=2
                            elseif src:find("WeaponComponent",1,true) or src:find("InventoryController",1,true) then rank=1 end
                        end
                        sourceRank[src]=rank
                    end
                    if rank==2 then return 2 end
                    if rank>best then best=rank end
                end
            end
            return best
        end
        local function fromViewmodel()return callerRank()==2 end

        local function carryKey(weaponName)
            local k,g=sel.knife,sel.glove
            local parts={}
            if nameKind[weaponName]=="knife" and k.model~="Stock" then
                parts[#parts+1]=k.model.."/"..tostring(k.skin).."/"..tostring(k.wear).."/"..tostring(k.stat)
            end
            if g.model~="Stock" then parts[#parts+1]=g.model.."/"..tostring(g.skin) end
            local ws=weaponSkin[weaponName]
            if ws then parts[#parts+1]="w:"..ws end
            if #parts==0 then return nil end
            return table.concat(parts,"/")
        end

        local function installSkins()
            if done.skins then return true end
            local skins=getModule("Database","Components","Libraries","Skins")
            if type(skins)~="table" then return false end
            local count=0
            for _,name in ipairs(skinMethods) do
                local ok=hookField(skins,name,function(orig)
                    return function(item,skin,...)
                        if active and (nameKind[item] or weaponSkin[item]) and not fromViewmodel() then
                            hits.other=hits.other+1
                        elseif active then
                            local kind=nameKind[item]
                            if kind then
                                local s=sel[kind]
                                if s.model~="Stock" then
                                    hits.cam=hits.cam+1
                                    return orig(s.model,s.skin~="Stock" and s.skin or skin,...)
                                end
                            else
                                local ws=weaponSkin[item]
                                if ws then
                                    hits.weapon=hits.weapon+1
                                    return orig(item,ws,...)
                                end
                                note(item)
                            end
                        end
                        return orig(item,skin,...)
                    end
                end)
                if ok then count=count+1 end
            end

            local gloves=hookField(skins,"GetGloves",function(orig)
                return function(item,skin,...)
                    if active then
                        local kind=nameKind[item]
                        if kind then
                            local s=sel[kind]
                            if s.model~="Stock" and fromViewmodel() then return orig(s.model,s.skin~="Stock" and s.skin or skin,...) end
                        end
                    end
                    return orig(item,skin,...)
                end
            end)
            if gloves then count=count+1 end
            if count==0 then return false end
            done.skins=true;return true
        end
        local function installProps()
            if done.props then return true end
            local fn=requireAny("Components","Common","GetWeaponProperties")
            if type(fn)~="function" then return false end
            local ok=detour(fn,function(get)
                return function(name,...)
                    local original=get()
                    if active and nameKind[name] and callerRank()>0 then
                        local kind=nameKind[name]
                        if kind then
                            local s=sel[kind]
                            if s.model~="Stock" then hits.props=hits.props+1;return original(s.model,...) end
                        end
                    end
                    return original(name,...)
                end
            end)
            if ok then done.props=true end
            return ok
        end
        local function installInfo()
            if done.info then return true end
            local fn=requireAny("Components","Common","GetResolvedSkinInformation")
            if type(fn)~="function" then return false end
            local ok=detour(fn,function(get)
                return function(item,...)
                    local original=get()

                    if active and type(item)=="table" and (mine[item] or callerRank()>0) then
                        local kind=slotKind[item._id]
                        local ws=not kind and weaponSkin[item.Name] or nil
                        if ws then
                            local copy=table.clone(item)
                            copy.Skin=ws
                            hits.info=hits.info+1
                            return original(copy,...)
                        end
                        if kind then
                            local s=sel[kind]
                            if s.model~="Stock" then
                                local copy=table.clone(item)
                                copy.Name=s.model
                                copy.Skin=s.skin~="Stock" and s.skin or item.Skin
                                copy.Float=tonumber(s.wear) or item.Float
                                if kind=="knife" then copy.StatTrack=s.stat==true end
                                hits.info=hits.info+1
                                return original(copy,...)
                            end
                        end
                    end
                    return original(item,...)
                end
            end)
            if ok then done.info=true end
            return ok
        end
        local function installKey()
            if done.key then return true end
            local getups=getupvalues or (debug and debug.getupvalues)
            local setup=setupvalue or (debug and debug.setupvalue)
            if type(getups)~="function" or type(setup)~="function" or not (debug and type(debug.info)=="function") then return false end
            local vm=requireAny("Classes","WeaponComponent","Classes","Viewmodel")
            if type(vm)~="table" then return false end
            local shared,patched
            patched=0
            for _,fname in ipairs({"claim","new"}) do
                local fn=rawget(vm,fname)
                if type(fn)=="function" then
                    local ok,ups=pcall(getups,fn)
                    if ok and type(ups)=="table" then
                        for index,up in pairs(ups) do
                            if type(up)=="function" then
                                local okName,fname2=pcall(debug.info,up,"n")
                                if okName and fname2=="getCarryOverKey" then
                                    local replacement=shared
                                    if not replacement then
                                        local orig=up
                                        replacement=function(a,b,c,...)
                                            local key=orig(a,b,c,...)
                                            if active and type(key)=="string" then
                                                local extra=carryKey(type(a)=="table" and a.ViewmodelCameraWeapon or b)
                                                if extra then hits.key=hits.key+1;key=key.."|"..extra end
                                            end
                                            return key
                                        end
                                        shared=replacement
                                    end
                                    if pcall(setup,fn,index,replacement) then
                                        hooks.upvalues[#hooks.upvalues+1]={fn=fn,index=index,original=up,replacement=replacement}
                                        patched=patched+1
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if patched>0 then done.key=true;return true end
            return false
        end
        local function resolveStore()
            local data=getModule("Controllers","DataController")
            local getups=getupvalues or (debug and debug.getupvalues)
            if type(data)~="table" or type(data.Get)~="function" or type(getups)~="function" then return nil end
            local ok,ups=pcall(getups,data.Get)
            if ok and type(ups)=="table" and type(ups[1])=="table" then return ups[1] end
            return nil
        end
        local function install()
            pcall(installSkins);pcall(installProps);pcall(installInfo);pcall(installKey)
            if not store then store=resolveStore() end
            q.Ready=done.skins==true
            return done.skins==true and done.props==true and done.info==true and done.key==true and store~=nil
        end

        local function inventoryTable()
            local entry=store and store[localPlayer]
            local inv=type(entry)=="table" and entry.Inventory
            if type(inv)=="table" then return inv end
            local data=getModule("Controllers","DataController")
            if type(data)=="table" and type(data.Get)=="function" then
                local ok,value=pcall(data.Get,localPlayer,"Inventory")
                if ok and type(value)=="table" then return value end
            end
            return nil
        end

        local function snapshotItem(item)
            if not snapshot[item] then
                local saved={};for _,key in ipairs(inventoryKeys) do saved[key]=item[key] end
                snapshot[item]=saved
            end
        end
        local function restoreItem(item)
            local saved=snapshot[item]
            if not saved then return end
            snapshot[item]=nil
            pcall(function()for _,key in ipairs(inventoryKeys) do if item[key]~=saved[key] then item[key]=saved[key] end end end)
        end
        local function applyInventory()
            local inv=inventoryTable()
            if not inv then return end
            local anyWeapon=next(weaponSkin)~=nil
            for i=1,#inv do
                local item=inv[i]
                if type(item)=="table" then
                    mine[item]=true
                    local kind=slotKind[item._id]
                    if kind then
                        local s=sel[kind]
                        if s.model~="Stock" then
                            snapshotItem(item)
                            local skin=s.skin~="Stock" and s.skin or "Stock"
                            local float=tonumber(s.wear) or 0
                            local stat=kind=="knife" and s.stat==true

                            if item.Name~=s.model then item.Name=s.model end
                            if item.Skin~=skin then item.Skin=skin end
                            if item.Float~=float then item.Float=float end
                            if item.StatTrack~=stat then item.StatTrack=stat end
                            if item.NameTag~=false then item.NameTag=false end
                            if item.Charm~=false then item.Charm=false end
                            local stickers=item.Stickers
                            if type(stickers)~="table" or next(stickers)~=nil then item.Stickers={} end
                        elseif snapshot[item] then
                            restoreItem(item)
                        end
                    else
                        local ws=anyWeapon and weaponSkin[item.Name] or nil
                        if ws then
                            snapshotItem(item)
                            if item.Skin~=ws then item.Skin=ws end
                        elseif snapshot[item] then
                            restoreItem(item)
                        end
                    end
                end
            end
        end
        local function restoreInventory()
            for item,saved in pairs(snapshot) do
                pcall(function()for _,key in ipairs(inventoryKeys) do item[key]=saved[key] end end)
            end
            table.clear(snapshot)
        end

        local applied=setmetatable({},{__mode="k"})
        local originals=setmetatable({},{__mode="k"})
        local wears={"Factory New","Minimal Wear","Field-Tested","Well-Worn","Battle-Scarred"}
        local wearLimits={0.07,0.15,0.38,0.45,1}
        local armParts={["Left Arm"]=true,["Right Arm"]=true}
        local function skinFolder()
            local assets=ReplicatedStorage:FindFirstChild("Assets")
            return assets and assets:FindFirstChild("Skins")
        end
        local function paintSource(folder,weapon,skin,view,float)
            local node=folder:FindFirstChild(weapon)
            node=node and node:FindFirstChild(skin)
            node=node and node:FindFirstChild(view)
            if not node then return nil end
            for i,limit in ipairs(wearLimits) do
                if float<=limit then
                    local exact=node:FindFirstChild(wears[i])
                    if exact then return exact end
                    break
                end
            end
            for _,name in ipairs(wears) do
                local found=node:FindFirstChild(name)
                if found then return found end
            end
            return node:FindFirstChildOfClass("Folder")
        end
        local function paint(model,source)
            local whole=source:FindFirstChild("SurfaceAppearance")
            for _,part in ipairs(model:GetDescendants()) do
                if part:IsA("BasePart") then
                    local old=part:FindFirstChildOfClass("SurfaceAppearance")
                    local look=source:FindFirstChild(part.Name)
                    if not look and whole and old and not armParts[part.Name] then look=whole end
                    if look and look:IsA("SurfaceAppearance") then
                        if originals[part]==nil then originals[part]=old and old:Clone() or false end
                        if old then old:Destroy() end
                        look:Clone().Parent=part
                    end
                end
            end
        end
        local function unpaint(model)
            for _,part in ipairs(model:GetDescendants()) do
                local saved=originals[part]
                if saved~=nil then
                    local current=part:FindFirstChildOfClass("SurfaceAppearance")
                    if current then current:Destroy() end
                    if saved then saved:Clone().Parent=part end
                    originals[part]=nil
                end
            end
            applied[model]=nil
        end
        local function equippedName()
            local inventory=getModule("Controllers","InventoryController")
            local getter=type(inventory)=="table" and inventory.peekCurrentEquippedForMovement
            if type(getter)~="function" then return nil end
            local ok,weapon=pcall(getter)
            if ok and type(weapon)=="table" and weapon.Player==localPlayer then return weapon.Name end
            return nil
        end
        local function finishFor(name)
            if nameKind[name] then
                if sel[nameKind[name]].model~="Stock" then return nil end
                return weaponSkin[name]
            end
            if name==sel.knife.model then return sel.knife.skin~="Stock" and sel.knife.skin or nil,sel.knife.wear end
            return weaponSkin[name]
        end
        local function paintModel(folder,model,view,name)
            local skin,float
            if active and name then skin,float=finishFor(name) end
            local g=sel.glove
            local glove=active and view=="Camera" and g.model~="Stock" and g.skin~="Stock" and g.skin or nil
            local key=(skin or glove) and table.concat({tostring(name),tostring(skin),tostring(float),tostring(glove),tostring(g.model),#model:GetChildren()},"|") or nil
            if applied[model]==key then return end
            if applied[model] then unpaint(model) end
            if skin then
                local source=paintSource(folder,name,skin,view,float or 0)
                if source then paint(model,source) end
            end
            if glove then
                local source=paintSource(folder,g.model,glove,view,0)
                if source then paint(model,source) end
            end
            applied[model]=key
        end
        local function paintStep()
            local folder=skinFolder()
            if not folder then return end
            local camera=Workspace.CurrentCamera
            if camera then
                for _,child in ipairs(camera:GetChildren()) do
                    if child:IsA("Model") then
                        local name=child.Name
                        if not folder:FindFirstChild(name) then name=equippedName() end
                        paintModel(folder,child,"Camera",name)
                    end
                end
            end
            local character=localPlayer.Character
            if character then
                for _,child in ipairs(character:GetChildren()) do
                    if child:IsA("Model") and folder:FindFirstChild(child.Name) then paintModel(folder,child,"Character",child.Name) end
                end
            end
        end
        local function unpaintAll()
            for model in pairs(applied) do pcall(unpaint,model) end
        end

        local function uninstall()
            for i=#hooks.fields,1,-1 do
                local h=hooks.fields[i]
                pcall(function()if h.tbl[h.name]==h.wrapper then setField(h.tbl,h.name,h.original) end end)
                hooks.fields[i]=nil
            end
            for i=#hooks.detours,1,-1 do
                if type(restorefunction)=="function" then pcall(restorefunction,hooks.detours[i]) end
                hooks.detours[i]=nil
            end
            local getups=getupvalues or (debug and debug.getupvalues)
            local setup=setupvalue or (debug and debug.setupvalue)
            for i=#hooks.upvalues,1,-1 do
                local h=hooks.upvalues[i]
                pcall(function()
                    local ups=getups(h.fn)
                    if type(ups)=="table" and ups[h.index]==h.replacement then setup(h.fn,h.index,h.original) end
                end)
                hooks.upvalues[i]=nil
            end
            table.clear(done)
        end
        local function shutdown()
            alive=false;active=false;q.Enabled=false
            pcall(unpaintAll);pcall(restoreInventory);pcall(uninstall);pcall(q.StopSchema)
            q.Ready=false;q.Status="off"
        end
        q.Shutdown=shutdown
        local function updateStatus()
            if not q.Enabled then q.Status="off";q.DebugSel="";q.DebugHits="";q.DebugSeen="";return end
            local ok=(done.skins and 1 or 0)+(done.props and 1 or 0)+(done.info and 1 or 0)+(done.key and 1 or 0)
            q.Status=string.format("%s · hooks %d/4 · inventory %s",active and "active" or "pick a model / skin",ok,store and "ok" or "wait")
            local k,g=sel.knife,sel.glove
            local count=0;for _ in pairs(weaponSkin) do count=count+1 end
            q.DebugSel=string.format("knife %s/%s %d%% · gloves %s/%s · weapons %d",k.model,k.skin,math.floor(k.wear*100+0.5),g.model,g.skin,count)
            q.DebugHits=string.format("hits cam %d · weap %d · props %d · info %d · key %d · skipped %d",hits.cam,hits.weapon,hits.props,hits.info,hits.key,hits.other)
            q.DebugSeen="seen: "..(#seenList>0 and table.concat(seenList,", ") or "-")
        end

        local lastSel,lastStatus,lastInv,lastPaint,lastTry,tries,complete,wasActive=0,0,0,0,0,0,false,false
        function q.Flush()
            pcall(refreshSelection)
            if active then pcall(applyInventory);wasActive=true end
            pcall(paintStep)
        end
        local connection
        connection=RunService.Heartbeat:Connect(function()
            local now=os.clock()
            if now-lastSel>=kSelectionTick then
                lastSel=now
                if not pcall(refreshSelection) then active=false end
            end
            if now-lastStatus>=0.5 then lastStatus=now;pcall(updateStatus) end
            if q.Enabled and not complete and now-lastTry>=(tries<10 and kRetryFast or kRetrySlow) then
                lastTry=now;tries=tries+1
                local ok,full=pcall(install)
                complete=ok and full==true
            end
            if (active or next(applied)) and now-lastPaint>=0.15 then lastPaint=now;pcall(paintStep) end
            if active then
                wasActive=true
                if now-lastInv>=kInventoryTick then lastInv=now;pcall(applyInventory) end
            elseif wasActive then
                wasActive=false
                pcall(restoreInventory)
            end
        end)
        pcall(q.SyncSchema)
    end
    buildSkinChanger()

    globals.NoirSkins = {
        engine = globals.NoirSkinEngine,
        unload = function()
            local engine = globals.NoirSkinEngine
            if engine and engine.Shutdown then pcall(engine.Shutdown) end
            globals.NoirSkinEngine = nil
            globals.NoirSkins = nil
        end,
    }
end
-- ===== end of Noir Skin Engine =====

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
    marker.Font, marker.TextSize, marker.Text = Enum.Font.GothamBold, 26, "×"
    marker.TextColor3, marker.Visible, marker.Parent = Color3.new(1, 1, 1), false, gui

    local sound = Instance.new("Sound")
    sound.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- VERIFY: sound:Play() in console
    sound.Volume, sound.Parent = 0.8, gui

    local health = setmetatable({}, { __mode = "k" })
    local lastSequence, shotAt, hideAt = nil, -1, 0
    local inventory = nil
    pcall(function() inventory = require(ReplicatedStorage.Controllers.InventoryController) end) -- OK

    local feed = Instance.new("TextLabel")
    feed.Position, feed.Size = UDim2.new(0, 12, 0.62, 0), UDim2.fromOffset(240, 80)
    feed.BackgroundTransparency, feed.Font, feed.TextSize, feed.Text = 1, Enum.Font.GothamMedium, 12, ""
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
        if NOIR_FLAGS.hitsound then sound:Play() end
        if NOIR_FLAGS.hitmarker then
            marker.Visible, hideAt = true, now + 0.2
        end
    end

    local connection = RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if marker.Visible and now >= hideAt then marker.Visible = false end
        if not (NOIR_FLAGS.hitmarker or NOIR_FLAGS.hitsound or NOIR_FLAGS.hitlog) then return end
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
            gui:Destroy()
            globals.NoirHits = nil
        end,
    }
end
-- ===== end of Noir Hits =====

-- ===== Noir Melee: knife bot and zeus bot =====
do
    -- Stop: getgenv().NoirMelee.unload()
    if globals.NoirMelee then globals.NoirMelee.unload() end

    local Players = game:GetService("Players")       -- OK
    local RunService = game:GetService("RunService") -- OK
    local config = { knifeRange = 3.5, zeusRange = 12 } -- studs
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.CollisionGroup = "Bullet"

    local function nearest(origin, range)
        local myTeam = localPlayer:GetAttribute("Team")
        local deathmatch = workspace:GetAttribute("Gamemode") == "Deathmatch"
        local best, bestDistance = nil, range
        local function consider(model, owner)
            if not model or owner == localPlayer then return end
            if owner:GetAttribute("Team") == myTeam and not deathmatch then return end
            if model:GetAttribute("Dead") == true or (tonumber(owner:GetAttribute("Health")) or 1) <= 0 then return end
            local part = model:FindFirstChild("UpperTorso") or model.PrimaryPart
            if not part then return end
            local distance = (part.Position - origin).Magnitude
            if distance <= bestDistance then best, bestDistance = part, distance end
        end
        for _, player in Players:GetPlayers() do consider(player.Character, player) end
        local characters = workspace:FindFirstChild("Characters")
        if characters then
            for _, model in characters:GetDescendants() do
                if model:IsA("Model") and model:GetAttribute("Bot") == true then consider(model, model) end
            end
        end
        return best
    end

    local ok, inventory, rayIgnore = pcall(function()
        return require(ReplicatedStorage.Controllers.InventoryController), -- OK
            require(ReplicatedStorage.Components.Common.GetRayIgnore)     -- OK
    end)
    local nextSwing = 0

    local function step()
        local now = os.clock()
        if now < nextSwing or localPlayer:GetAttribute("Dead") == true then return end
        local weapon = inventory.peekCurrentEquippedForMovement()
        local props = weapon and weapon.Properties
        if not props or weapon.IsDestroyed or weapon.IsShooting or type(weapon.shoot) ~= "function" then return end

        local knife = NOIR_FLAGS.knifebot and props.Class == "Melee"
        local zeus = NOIR_FLAGS.zeusbot and weapon.Name == "Zeus x27" and (tonumber(weapon.Rounds) or 1) > 0
        if not knife and not zeus then return end

        local camera = workspace.CurrentCamera
        if not camera then return end
        local origin = camera.CFrame.Position
        local target = nearest(origin, knife and config.knifeRange + 1.5 or config.zeusRange)
        if not target then return end

        params.FilterDescendantsInstances = rayIgnore()
        local hit = workspace:Raycast(origin, target.Position - origin, params) -- OK
        if hit and not hit.Instance:IsDescendantOf(target.Parent) then return end

        nextSwing = now + (knife and NOIR_FLAGS.knifeheavy and 1.1 or 0.5)
        -- turn the camera for the swing only, then put it back
        local old = camera.CFrame
        camera.CFrame = CFrame.lookAt(origin, target.Position)
        local good, err
        if knife and NOIR_FLAGS.knifeheavy then
            good, err = pcall(weapon.shoot, weapon, "Secondary") -- OK: used by shitaro
        else
            good, err = pcall(weapon.shoot, weapon)
        end
        camera.CFrame = old
        if not good then error(err) end
    end

    local connection = nil
    if ok then
        connection = RunService.Heartbeat:Connect(function()
            if not (NOIR_FLAGS.knifebot or NOIR_FLAGS.zeusbot) then return end
            local good, err = pcall(step)
            if not good then
                nextSwing = os.clock() + 1
                warn("[NoirMelee]", err)
            end
        end)
    else
        warn("[NoirMelee] modules not found:", inventory)
    end

    globals.NoirMelee = {
        config = config,
        unload = function()
            if connection then connection:Disconnect() end
            globals.NoirMelee = nil
        end,
    }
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
        autoscope = "scopes before auto shoot fires",
        skins = "knife, glove and gun skins, client side only",
        antiaim = "fake yaw for other players, walking stays normal",
        viewmodel = "moves the gun and arms in view",
        autostrafe = "air strafes toward your keys while holding jump",
        edgejump = "jumps at ledges instead of falling",
        slowwalk = "uses the walk key for quiet movement",
        hitmarker = "cross flash on hit", hitsound = "sound on hit", hitlog = "hit feed on the left",
        knifebot = "swings the knife at the nearest enemy", knifeheavy = "uses the heavy swing",
        zeusbot = "fires the zeus at the nearest enemy",
    }
    local THEME = {
        bg = Color3.fromRGB(10, 10, 12), side = Color3.fromRGB(13, 13, 16), card = Color3.fromRGB(17, 17, 21),
        field = Color3.fromRGB(26, 26, 31), hover = Color3.fromRGB(38, 38, 45), line = Color3.fromRGB(34, 34, 40),
        text = Color3.fromRGB(235, 235, 240), dim = Color3.fromRGB(130, 130, 142),
    }
    local ui = { key = Enum.KeyCode.Insert, accent = Color3.fromRGB(255, 59, 78), watermark = true, scale = "auto",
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
        Size = UDim2.fromOffset(640, 432), BackgroundColor3 = THEME.bg, Visible = false, Active = true,
    })
    round(window, 12)
    outline(window)
    -- fit the area the gui really gets (the top bar inset makes it shorter than the viewport)
    local function fitScale()
        local area = gui.AbsoluteSize
        if area.X <= 0 or area.Y <= 0 then return 1 end
        return math.clamp(math.min(area.X / 660, area.Y / 450), 0.4, 1)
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
        Font = Enum.Font.GothamMedium, TextSize = 11, Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false,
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

    -- vertical tab sidebar (blisshub style)
    local side = make("Frame", window, {
        Position = UDim2.fromOffset(8, 52), Size = UDim2.new(0, 128, 1, -98), BackgroundColor3 = THEME.side,
    })
    round(side, 10)
    outline(side, THEME.line)
    pad(side, 6, 6, 6)
    list(side, 3)
    label(side, {
        Size = UDim2.new(1, 0, 0, 12), Text = "TABS", TextColor3 = THEME.dim,
        Font = Enum.Font.GothamBold, TextSize = 9,
    }, row)
    round(make("ImageLabel", window, {
        Position = UDim2.new(0, 10, 1, -28), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = THEME.field,
        BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. localPlayer.UserId .. "&w=48&h=48",
    }), 11)
    label(window, {
        Position = UDim2.new(0, 38, 1, -25), Size = UDim2.fromOffset(82, 16), Text = localPlayer.DisplayName,
        TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local footer = label(window, {
        Position = UDim2.new(0, 126, 1, -23), Size = UDim2.new(1, -136, 0, 16), Text = "", TextColor3 = THEME.dim, TextSize = 10,
    })

    -- ---------- widgets ----------
    local pages, current = {}, nil
    local function showTab(name)
        if current == name then return end
        current = name
        repaint()
    end
    local function tab(name)
        building = name
        table.insert(tabOrder, name)
        local tabButton = round(button(side, {
            Size = UDim2.new(1, 0, 0, 30), Text = "      " .. name, BackgroundColor3 = THEME.card,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row), 8)
        local edge = round(frame(tabButton, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -3, 0.5, 0),
            Size = UDim2.fromOffset(3, 14) }), 2)
        painter(function() edge.BackgroundColor3 = ui.accent end)
        local page = make("ScrollingFrame", window, {
            Position = UDim2.fromOffset(144, 52), Size = UDim2.new(1, -152, 1, -84), BackgroundTransparency = 1,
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
            tabButton.TextColor3 = active and ui.accent or THEME.dim
            tabButton.BackgroundColor3 = active and THEME.card or THEME.side
        end)
        tabButton.Activated:Connect(function() showTab(name) end)
        return columns[1], columns[2]
    end

    local function section(column, name)
        local box = round(frame(column, {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, row), 10)
        outline(box)
        sectionTab[box] = building
        pad(box, 10, 8, 10)
        list(box, 5)
        local head = row("Frame", box, { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1 })
        local gem = round(frame(head, { Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(5, 5) }), 2)
        painter(function() gem.BackgroundColor3 = ui.accent end)
        label(head, {
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -12, 1, 0), Text = string.upper(name),
            TextColor3 = THEME.dim, Font = Enum.Font.GothamBold, TextSize = 10,
        })
        row("Frame", box, { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = THEME.line })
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

    -- labelled switch (ios style pill)
    local function check(parent, id, name, get, set, reserve)
        local line = blank(parent, 20)
        local hit = button(line, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
        local text = label(hit, { Size = UDim2.new(1, -(44 + (reserve or 0)), 1, 0), Text = name, TextTruncate = Enum.TextTruncate.AtEnd })
        local pill = round(frame(hit, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -1, 0.5, 0), Size = UDim2.fromOffset(34, 18),
            BackgroundColor3 = THEME.field,
        }), 9)
        local knob = round(frame(pill, {
            Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = THEME.dim,
        }), 7)
        local shown = nil
        painter(function()
            local on = get() == true
            local state = tostring(on) .. ui.accent:ToHex()
            if state == shown then return end
            shown = state
            text.TextColor3 = on and THEME.text or THEME.dim
            tween(pill, { BackgroundColor3 = on and ui.accent or THEME.field })
            tween(knob, { Position = UDim2.fromOffset(on and 18 or 2, 2), BackgroundColor3 = on and onAccent() or THEME.dim })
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
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -42, 0.5, 0), Size = UDim2.fromOffset(40, 16),
            TextSize = 9, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = THEME.field,
        }), 5)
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
        local line = blank(parent, 28)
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
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(4, 11),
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
    local function segmented(parent, id, name, target, field, options)
        local line = blank(parent, 40)
        label(line, { Size = UDim2.new(1, 0, 0, 14), Text = name })
        local strip = round(frame(line, {
            Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = THEME.field,
        }), 11)
        local items = {}
        for index, option in options do
            local item = round(button(strip, {
                Position = UDim2.new((index - 1) / #options, 2, 0, 2), Size = UDim2.new(1 / #options, -4, 1, -4),
                Text = option, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd,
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

    box = section(right, "WEAPON")
    slider(box, "aim.interval", "shot interval", NOIR_CFG.autoshoot, "interval", 0.05, 0.5, 2, "s")

    box = section(right, "ANTI AIM")
    feature(box, "antiaim", "anti aim")
    choice(box, "aa.mode", "yaw", NOIR_AA, "mode", { "back", "spin", "jitter" })
    slider(box, "aa.speed", "spin speed", NOIR_AA, "speed", 90, 1440, 0, " deg/s")
    check(box, "aa.pitch", "pitch down", function() return NOIR_AA.pitchDown end,
        function(v) NOIR_AA.pitchDown = v repaint() end)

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
    box = section(right, "WORLD")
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
    box = section(right, "LIGHTING")
    feature(box, "fullbright", "fullbright")
    feature(box, "nofog", "no fog")
    feature(box, "time", "time of day")
    slider(box, "world.hour", "hour", NOIR_CFG.world, "hour", 0, 24, 1, "h")

    left, right = tab("misc")
    box = section(left, "MOVEMENT")
    feature(box, "bhop", "bhop")
    feature(box, "autostrafe", "auto strafe")
    feature(box, "edgejump", "edge jump")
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

    box = section(right, "MELEE")
    feature(box, "knifebot", "knife bot")
    feature(box, "knifeheavy", "heavy swing")
    slider(box, "melee.knife", "knife range", globals.NoirMelee.config, "knifeRange", 2, 5, 1, " st")
    feature(box, "zeusbot", "zeus bot")
    slider(box, "melee.zeus", "zeus range", globals.NoirMelee.config, "zeusRange", 5, 13.5, 1, " st")

    left, right = tab("skins")
    do
        local engine = globals.NoirSkinEngine
        local http = game:GetService("HttpService")
        local skinsLib = nil
        pcall(function() skinsLib = require(ReplicatedStorage.Database.Components.Libraries.Skins) end)

        -- per-model skin catalog from the game library, with validity check (as in BloxStrike.lua)
        local optionsCache, catalog = {}, {}
        local function skinSortKey(name)
            return (tostring(name):gsub("%d+", function(n)
                if #n > 12 then return n end
                return string.format("%012d", tonumber(n) or 0)
            end):lower())
        end
        local function prettySkin(name)
            return (tostring(name):gsub("_PATTERN_(%d+)", " #%1"):gsub("_", " "))
        end
        local function skinOptions(model)
            if model == "Stock" or model == nil then return { "Stock" } end
            local cached = optionsCache[model]
            if cached then return cached end
            engine.ValidSkins = engine.ValidSkins or {} -- ResolveSkin validates against this (as in BloxStrike.lua)
            engine.ValidSkins[model] = nil; catalog[model] = nil
            local result = { "Stock" }
            if type(skinsLib) == "table" and type(skinsLib.GetAllSkinsForWeapon) == "function" then
                local ok, items = pcall(skinsLib.GetAllSkinsForWeapon, model)
                if ok and type(items) == "table" then
                    local seen = { Stock = true }
                    local cat = {}
                    engine.ValidSkins[model] = seen; catalog[model] = cat
                    for index, item in ipairs(items) do
                        if index > 1000 then break end
                        if type(item) == "table" and type(item.skin) == "string" and item.skin ~= "" then
                            if item.skin == "Stock" and not cat.Stock then cat.Stock = item end
                            if item.isEnabled == true and item.skin ~= "Stock" and not seen[item.skin] then
                                seen[item.skin] = true; cat[item.skin] = item
                                table.insert(result, item.skin)
                                if #result >= 500 then break end
                            end
                        end
                    end
                end
            end
            table.sort(result, function(a, b)
                if a == "Stock" or b == "Stock" then return a == "Stock" and b ~= "Stock" end
                return skinSortKey(a) < skinSortKey(b)
            end)
            optionsCache[model] = result
            return result
        end

        -- json persistence, same file as BloxStrike.lua
        local kSkinFile = "Noir_BloxStrike_skins.json"
        local saved = { enabled = false, knifeModel = "Stock", gloveModel = "Stock", wear = 0, knife = {}, glove = {}, weapons = {} }
        pcall(function()
            if type(isfile) ~= "function" or not isfile(kSkinFile) then return end
            local data = http:JSONDecode(readfile(kSkinFile))
            if type(data) ~= "table" then return end
            for key, value in pairs(saved) do
                if type(data[key]) == type(value) then saved[key] = data[key] end
            end
        end)
        engine.Enabled = saved.enabled == true
        engine.KnifeModel = type(saved.knifeModel) == "string" and saved.knifeModel or "Stock"
        engine.GloveModel = type(saved.gloveModel) == "string" and saved.gloveModel or "Stock"
        engine.KnifeWear = math.clamp(tonumber(saved.wear) or 0, 0, 1)
        engine.KnifeSkin = type(saved.knife) == "table" and (saved.knife[engine.KnifeModel] or "Stock") or "Stock"
        engine.GloveSkin = type(saved.glove) == "table" and (saved.glove[engine.GloveModel] or "Stock") or "Stock"
        engine.WeaponSkins = type(saved.weapons) == "table" and saved.weapons or {}
        local saveSerial = 0
        local function saveSkins()
            saved.enabled = engine.Enabled == true
            saved.knifeModel = engine.KnifeModel
            saved.gloveModel = engine.GloveModel
            saved.wear = engine.KnifeWear
            saved.knife = saved.knife or {}; saved.knife[engine.KnifeModel] = engine.KnifeSkin
            saved.glove = saved.glove or {}; saved.glove[engine.GloveModel] = engine.GloveSkin
            saved.weapons = engine.WeaponSkins
            saveSerial += 1
            local serial = saveSerial
            task.delay(0.3, function()
                if serial ~= saveSerial or type(writefile) ~= "function" then return end
                local ok, err = pcall(function() writefile(kSkinFile, http:JSONEncode(saved)) end)
                if not ok then warn("[NoirSkins] save:", err) end
            end)
        end

        local draft = { category = "Knives" }
        local CATEGORIES = { Knives = "knife", Gloves = "glove", Weapons = "gun" }
        local function kind() return CATEGORIES[draft.category] or "knife" end
        local function currentModel()
            local k = kind()
            if k == "glove" then return engine.GloveModel end
            if k == "gun" then return engine.WeaponName end
            return engine.KnifeModel
        end
        local function currentSkin()
            local k = kind()
            if k == "glove" then return engine.GloveSkin end
            if k == "gun" then return engine.WeaponSkins[engine.WeaponName] or "Stock" end
            return engine.KnifeSkin
        end
        local skinProxy = setmetatable({}, {
            __index = function(_, key)
                if key == "skin" then return currentSkin() end
                return nil
            end,
            __newindex = function(_, key, value)
                if key == "skin" then
                    local k = kind()
                    if k == "glove" then
                        engine.GloveSkin = value
                    elseif k == "gun" then
                        if engine.WeaponName and engine.WeaponName ~= "None" then
                            engine.WeaponSkins[engine.WeaponName] = value ~= "Stock" and value or nil
                        end
                    else
                        engine.KnifeSkin = value
                    end
                    applyEngine()
                end
            end,
        })

        local function applyEngine()
            if engine.Apply then pcall(engine.Apply) end
            repaint()
            task.delay(0.05, function() if engine.Flush then pcall(engine.Flush) end end)
            saveSkins()
        end

        -- ---------- left column: setup + catalog ----------
        local box = section(left, "SKIN CHANGER")
        feature(box, "skins", "enable")
        NOIR_HOOKS.skins = function(value)
            engine.Enabled = value == true
            if value then applyEngine() end
        end
        if engine.Enabled then NOIR_FLAGS.skins = true end
        -- Screenshot-matched category segmented control.
        local categoryBar = round(frame(box, {
            Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = THEME.field,
        }, row), 14)
        local categoryButtons = {}
        local categoryNames = { "Weapons", "Knives", "Gloves" }
        local function setCategory(value)
            draft.category = value
            repaint()
        end
        for index, categoryName in ipairs(categoryNames) do
            local categoryButton = round(button(categoryBar, {
                Position = UDim2.new((index - 1) / 3, 2, 0, 2),
                Size = UDim2.new(1 / 3, -4, 1, -4),
                Text = categoryName, TextSize = 10,
            }), 12)
            categoryButton.Activated:Connect(function() setCategory(categoryName) end)
            categoryButtons[categoryName] = categoryButton
        end
        painter(function()
            for categoryName, categoryButton in pairs(categoryButtons) do
                local selected = draft.category == categoryName
                categoryButton.BackgroundColor3 = selected and ui.accent or THEME.field
                categoryButton.BackgroundTransparency = selected and 0 or 1
                categoryButton.TextColor3 = selected and onAccent() or THEME.dim
            end
        end)
        local statusLine = label(box, { Size = UDim2.new(1, 0, 0, 14), Text = "", TextColor3 = THEME.dim, TextSize = 10 }, row)
        painter(function()
            statusLine.Text = tostring(engine.Status or "off") .. " · " .. tostring(engine.SchemaStatus or "")
        end)
        action(box, "detect held gun", function()
            local ok, controller = pcall(require, ReplicatedStorage.Controllers.InventoryController)
            local weapon = ok and type(controller) == "table" and controller.peekCurrentEquippedForMovement()
            if weapon and type(weapon.Name) == "string" then
                engine.WeaponName = weapon.Name
                draft.category = "Weapons"
                applyEngine()
            end
        end)
        action(box, "refresh now", function()
            if engine.Flush then pcall(engine.Flush) end
        end)

        -- item model dropdown, addresses the active category through the proxy
        local modelProxy = setmetatable({}, {
            __index = function(_, key)
                if key == "item" then return currentModel() end
                return nil
            end,
            __newindex = function(_, key, value)
                if key == "item" then
                    local k = kind()
                    if k == "glove" then
                        engine.GloveModel = value; engine.GloveSkin = "Stock"
                    elseif k == "gun" then
                        engine.WeaponName = value
                    else
                        engine.KnifeModel = value; engine.KnifeSkin = "Stock"
                    end
                    applyEngine()
                end
            end,
        })
        local modelLists = { knife = { "Stock" }, glove = { "Stock" }, gun = { "None" } }
        local refreshModel = choice(box, nil, "item", modelProxy, "item", modelLists.knife)
        local modelList = nil
        painter(function()
            local k = kind()
            local want = modelLists[k]
            if want ~= modelList then
                modelList = want
                refreshModel(want)
            end
        end)
        local lastSchema = nil
        painter(function()
            if engine.SchemaVersion ~= lastSchema then
                lastSchema = engine.SchemaVersion
                if engine.GetModels then
                    modelLists.knife = engine.GetModels("knife") or modelLists.knife
                    modelLists.glove = engine.GetModels("glove") or modelLists.glove
                end
                if engine.GetWeapons then
                    modelLists.gun = engine.GetWeapons() or modelLists.gun
                end
            end
        end)

        box = section(left, "SKIN CATALOG")
        local catalogCard = round(frame(box, { Size = UDim2.new(1, 0, 0, 188), BackgroundColor3 = THEME.bg }, row), 8)
        outline(catalogCard)
        pad(catalogCard, 6, 6, 6)
        local catalogSearch = round(row("TextBox", catalogCard, {
            Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = THEME.field, BorderSizePixel = 0,
            TextColor3 = THEME.text, PlaceholderColor3 = THEME.dim, Font = Enum.Font.GothamMedium, TextSize = 11,
            Text = "", PlaceholderText = "search...", ClearTextOnFocus = false,
        }), 7)
        local catalogScroll = make("ScrollingFrame", catalogCard, {
            Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 1, -28), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = THEME.dim,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        })
        list(catalogScroll, 2)
        local catalogItems = {}
        local function redrawCatalog()
            for _, item in catalogItems do item:Destroy() end
            table.clear(catalogItems)
            local model = currentModel()
            local names = skinOptions(model)
            local query = string.lower(catalogSearch.Text)
            for _, name in names do
                if name == "Stock" or query == "" or string.find(string.lower(name), query, 1, true) then
                    local item = round(button(catalogScroll, {
                        Size = UDim2.new(1, 0, 0, 24), Text = prettySkin(name == "Stock" and "Default (Original)" or name),
                        TextXAlignment = Enum.TextXAlignment.Left, TextSize = 11, BackgroundColor3 = THEME.field,
                    }, row), 6)
                    hover(item, THEME.field, THEME.hover)
                    item.Activated:Connect(function()
                        skinProxy.skin = name
                    end)
                    catalogItems[name] = item
                end
            end
            repaint()
        end
        catalogSearch:GetPropertyChangedSignal("Text"):Connect(redrawCatalog)
        local lastCatalogKey = nil
        painter(function()
            local key = draft.category .. "|" .. tostring(currentModel())
            if key ~= lastCatalogKey then
                lastCatalogKey = key
                redrawCatalog()
            end
        end)
        painter(function()
            local picked = currentSkin()
            for name, item in catalogItems do
                local on = name == picked
                item.BackgroundColor3 = on and ui.accent or THEME.field
                item.BackgroundTransparency = on and 0.72 or 0
                item.TextColor3 = on and ui.accent or THEME.dim
            end
        end)

        -- ---------- right column: preview + finish ----------
        box = section(right, "PREVIEW")
        local previewImage = round(row("ImageLabel", box, {
            Size = UDim2.new(1, 0, 0, 120), BackgroundColor3 = THEME.bg, BorderSizePixel = 0,
            ScaleType = Enum.ScaleType.Fit,
        }, row), 8)
        local previewTitle = label(box, { Size = UDim2.new(1, 0, 0, 16), Text = "-", TextSize = 11 }, row)
        local previewInfo = label(box, {
            Size = UDim2.new(1, 0, 0, 56), Text = "", TextColor3 = THEME.dim, TextSize = 10,
            TextYAlignment = Enum.TextYAlignment.Top,
        }, row)
        painter(function()
            local model = currentModel()
            local skin = currentSkin()
            local entry = catalog[model] and catalog[model][skin]
            local image = entry and (entry.imageAssetId
                or (type(entry.wearImages) == "table" and entry.wearImages[1] and entry.wearImages[1].assetId)) or nil
            previewImage.Image = image or ""
            previewImage.Visible = image ~= nil
            local niceSkin = skin == "Stock" and "Default (Original)" or prettySkin(skin)
            local niceName = model == "Stock" and (kind() == "gun" and "no gun held" or "Default") or prettySkin(model)
            previewTitle.Text = tostring(niceName) .. " | " .. niceSkin
            previewInfo.Text = "schema v" .. tostring(engine.SchemaVersion or 0) .. "\n"
                .. tostring(engine.DebugSel ~= "" and engine.DebugSel or "nothing applied yet")
        end)

        box = section(right, "FINISH & ACCESSORIES")
        local finishHolder = blank(box, 0)
        list(finishHolder, 5)
        painter(function() finishHolder.Visible = kind() == "knife" end)
        label(finishHolder, { Size = UDim2.new(1, 0, 0, 14), Text = "wear preset", TextColor3 = THEME.dim, TextSize = 10 }, row)
        local PRESETS = { { "FN", 0.001 }, { "MW", 0.10 }, { "FT", 0.25 }, { "WW", 0.41 }, { "BS", 0.70 } }
        local strip = round(frame(finishHolder, { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = THEME.field }, row), 11)
        local pills = {}
        for index, preset in PRESETS do
            local pill = round(button(strip, {
                Position = UDim2.new((index - 1) / #PRESETS, 2, 0, 2), Size = UDim2.new(1 / #PRESETS, -4, 1, -4),
                Text = preset[1], TextSize = 10,
            }), 9)
            pill.Activated:Connect(function()
                engine.KnifeWear = preset[2]
                applyEngine()
            end)
            pills[preset[1]] = pill
        end
        painter(function()
            local value = engine.KnifeWear or 0
            for _, preset in PRESETS do
                local near = math.abs(value - preset[2]) <= 0.09
                pills[preset[1]].BackgroundColor3 = near and ui.accent or THEME.field
                pills[preset[1]].BackgroundTransparency = near and 0 or 1
                pills[preset[1]].TextColor3 = near and onAccent() or THEME.dim
            end
        end)
        local wearProxy = setmetatable({}, {
            __index = function(_, key)
                if key == "wear" then return engine.KnifeWear end
                return nil
            end,
            __newindex = function(_, key, value)
                if key == "wear" then
                    engine.KnifeWear = value
                    applyEngine()
                end
            end,
        })
        slider(finishHolder, nil, "float", wearProxy, "wear", 0, 1, 3, "")
        check(finishHolder, "skins.stattrak", "stattrak", function() return engine.KnifeStat == true end,
            function(v)
                engine.KnifeStat = v
                applyEngine()
            end)
        local resetRow = row("Frame", finishHolder, { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 })
        local resetItem = round(button(resetRow, {
            Size = UDim2.new(0.5, -3, 1, 0), Text = "reset item", TextSize = 11,
        }), 7)
        local resetAll = round(button(resetRow, {
            Position = UDim2.new(0.5, 3, 0, 0), Size = UDim2.new(0.5, -3, 1, 0), Text = "reset all", TextSize = 11,
        }), 7)
        hover(resetItem, THEME.field, THEME.hover)
        hover(resetAll, THEME.field, THEME.hover)
        resetItem.Activated:Connect(function()
            engine.KnifeModel, engine.KnifeSkin, engine.KnifeWear, engine.KnifeStat = "Stock", "Stock", 0, false
            applyEngine()
        end)
        resetAll.Activated:Connect(function()
            engine.KnifeModel, engine.KnifeSkin, engine.KnifeWear, engine.KnifeStat = "Stock", "Stock", 0, false
            engine.GloveModel, engine.GloveSkin = "Stock", "Stock"
            engine.WeaponName, engine.WeaponSkins = "None", {}
            applyEngine()
        end)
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
    action(box, "reset positions", function()
        for _, item in movable do item.target.Position = item.home end
    end)

    local function unloadAll()
        for _, name in { "NoirMenu", "NoirExtras", "NoirESP", "NoirBomb", "NoirTrigger", "NoirBhop", "NoirVision", "NoirReload", "NoirSkins", "NoirHits", "NoirMelee", "NoirViewmodel" } do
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
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -230, 0, 10), Size = UDim2.fromOffset(64, 24),
        Text = "Save", Font = Enum.Font.GothamBold, TextSize = 11,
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
                if hits[name] then showTab(name) break end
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
