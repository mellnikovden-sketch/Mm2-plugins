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
	},
	autoshoot = { interval = 0.1, scanInterval = 0.03 },
	trigger = { delay = 0.08, interval = 0.1, maxRange = 500 },
	esp = { maxDistance = 1500, dangerDistance = 60, scanInterval = 0.2, defaultMaxHealth = 100 },
	reload = { minRounds = 1, cooldown = 0.8 }, -- minRounds 1 = reload on empty magazine
}
local SETTINGS = NOIR_CFG.aim

-- ===== Noir Auto Wall: shared by silent aim and triggerbot =====
local NOIR_WALL = { nextShot = 0 } -- shared by trigger and auto shoot
-- switched from the menu, everything starts OFF
local NOIR_FLAGS = {
    silent = false, autoshoot = false, wall = false, trigger = false,
    esp = false, bomb = false, noflash = false, nosmoke = false,
    bhop = false, reload = false, autoplant = false, autodefuse = false,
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
    local create = found and type(smoke) == "table" and rawget(smoke, "Create") or nil

    if type(create) ~= "function" then
        warn("[NoirVision] cannot patch CreateVoxelSmoke:", smoke)
    else
        local original
        local function blocked(...)
            if NOIR_FLAGS.nosmoke then return nil end
            return original(...)
        end

        local hook = hookfunction or replaceclosure
        if type(hook) == "function" then
            local good, old = pcall(hook, create, type(newcclosure) == "function" and newcclosure(blocked) or blocked)
            if good and type(old) == "function" then original = old end
        end

        if original then
            table.insert(restore, function()
                local revert = restorefunction or restorefunc
                if type(revert) ~= "function" or not pcall(revert, create) then
                    pcall(hook, create, original)
                end
            end)
        elseif not table.isfrozen(smoke) then -- no hookfunction: swap the module field
            original = create
            smoke.Create = blocked
            table.insert(restore, function()
                if smoke.Create == blocked then smoke.Create = create end
            end)
        else
            warn("[NoirVision] cannot patch CreateVoxelSmoke: no hookfunction and module is frozen")
        end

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

local function directionToEnemy(origin: Vector3, look: Vector3, range: number, penetration: number): Vector3?
	sightParams.FilterDescendantsInstances = game_.rayIgnore()
	local bestDirection: Vector3? = nil
	local bestAngle = math.rad(SETTINGS.maxAngle)
	for _, enemy in listEnemies() do
		local part = enemy:FindFirstChild(SETTINGS.aimPart) or enemy.PrimaryPart
		if part and part:IsA("BasePart") then
			local offset = part.Position - origin
			local angle = look:Angle(offset)
			if offset.Magnitude > 0.1 and offset.Magnitude <= range and angle < bestAngle then
				local reached = not SETTINGS.visibleOnly
					or noirPierce(origin, offset, sightParams, function(node) return node == enemy end, penetration)
				if reached then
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
            local target = directionToEnemy(camera.CFrame.Position, camera.CFrame.LookVector,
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

-- ===== Noir Menu: Insert (or the N button) opens it, drag the title bar =====
do
    -- Stop: getgenv().NoirMenu.unload()
    if globals.NoirMenu then globals.NoirMenu.unload() end
    local UserInputService = game:GetService("UserInputService") -- OK
    local HttpService = game:GetService("HttpService")           -- OK
    local RunService = game:GetService("RunService")             -- OK
    local Stats = game:GetService("Stats")                       -- OK

    local FOLDER = "noir_bloxstrike"
    local ACCENT_NAMES = { "white", "red", "violet", "blue", "green", "gold" }
    local ACCENTS = {
        white = Color3.new(1, 1, 1), red = Color3.fromRGB(235, 70, 80), violet = Color3.fromRGB(160, 120, 255),
        blue = Color3.fromRGB(80, 160, 255), green = Color3.fromRGB(90, 215, 130), gold = Color3.fromRGB(240, 190, 80),
    }
    local TEXT, DIM = Color3.fromRGB(230, 230, 235), Color3.fromRGB(125, 125, 132)
    local BG, SIDE, PANEL = Color3.fromRGB(12, 12, 14), Color3.fromRGB(16, 16, 19), Color3.fromRGB(22, 22, 26)
    local LINE = Color3.fromRGB(48, 48, 55)
    local ui = { key = Enum.KeyCode.Insert, accent = "white", watermark = true, scale = "auto" }

    local connections, painters = {}, {}
    local controls = {} -- id -> { get, set }, everything here goes into configs
    local binds = {}    -- flag -> { key = KeyCode?, hold = boolean }
    local listening, sliding = nil, nil

    local function painter(fn) table.insert(painters, fn) fn() end
    local function repaint() for _, fn in painters do fn() end end
    local function accent() return ACCENTS[ui.accent] end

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
    local function label(parent, props)
        local t = make("TextLabel", parent, {
            BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11,
            TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left,
        })
        for key, value in props do t[key] = value end
        return t
    end
    local function button(parent, props, class)
        local b = (class or make)("TextButton", parent, {
            BorderSizePixel = 0, AutoButtonColor = false, BackgroundColor3 = PANEL,
            Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = TEXT, Text = "",
        })
        for key, value in props do b[key] = value end
        return b
    end
    local function outline(parent)
        make("UIStroke", parent, { Color = LINE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    end
    local function list(parent, padding, horizontal)
        make("UIListLayout", parent, {
            SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, padding),
            FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
        })
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "NoirMenu"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1100
    local ok = pcall(function()
        gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") -- VERIFY: gethui
    end)
    if not ok then gui.Parent = localPlayer:WaitForChild("PlayerGui") end

    local open = button(gui, { Position = UDim2.new(0, 10, 0.3, 0), Size = UDim2.fromOffset(30, 30), Text = "N" })
    outline(open)
    local mark = label(gui, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(170, 22),
        BackgroundTransparency = 0.15, BackgroundColor3 = BG, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Center, Text = "NOIR",
    })
    outline(mark)

    local window = make("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(540, 360), BackgroundColor3 = BG, BorderSizePixel = 0,
        Visible = false, Active = true,
    })
    outline(window)
    local view = workspace.CurrentCamera.ViewportSize
    local scale = make("UIScale", window, { Scale = math.clamp(math.min(view.X / 580, view.Y / 400), 0.5, 1) })
    -- Modal button frees the mouse in first person while the menu is open
    make("TextButton", window, { Modal = true, Size = UDim2.fromOffset(0, 0), Text = "", BackgroundTransparency = 1 })

    local title = button(window, { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SIDE })
    label(title, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 50, 1, 0), Text = "NOIR", Font = Enum.Font.GothamBold, TextSize = 13 })
    label(title, { Position = UDim2.fromOffset(62, 0), Size = UDim2.new(0, 120, 1, 0), Text = "bloxstrike", TextColor3 = DIM })
    local stripe = make("Frame", window, { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0 })
    painter(function() stripe.BackgroundColor3 = accent() end)

    local side = make("Frame", window, {
        Position = UDim2.fromOffset(0, 29), Size = UDim2.new(0, 96, 1, -29), BackgroundColor3 = SIDE, BorderSizePixel = 0,
    })
    list(side, 2)

    local pages, current = {}, nil
    local function tab(name)
        local tabButton = button(side, { Size = UDim2.new(1, 0, 0, 30), Text = name, BackgroundColor3 = SIDE }, row)
        local edge = make("Frame", tabButton, { Size = UDim2.new(0, 2, 1, 0), BorderSizePixel = 0 })
        local page = make("ScrollingFrame", window, {
            Position = UDim2.fromOffset(104, 37), Size = UDim2.new(1, -112, 1, -45), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(),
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
            edge.BackgroundColor3 = accent()
            tabButton.TextColor3 = active and TEXT or DIM
            tabButton.BackgroundColor3 = active and PANEL or SIDE
        end)
        tabButton.Activated:Connect(function() current = name repaint() end)
        return columns[1], columns[2]
    end

    local function section(column, name)
        local box = row("Frame", column, {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = PANEL, BorderSizePixel = 0,
        })
        outline(box)
        make("UIPadding", box, {
            PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
        })
        list(box, 5)
        row("TextLabel", box, {
            Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Text = name, TextColor3 = DIM,
            Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
        })
        return box
    end

    local function check(parent, id, name, get, set, reserve)
        local line = row("Frame", parent, { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1 })
        local hit = button(line, { Size = UDim2.new(1, -(reserve or 0), 1, 0), BackgroundTransparency = 1 })
        local box = make("Frame", hit, { Position = UDim2.new(0, 1, 0.5, -5), Size = UDim2.fromOffset(10, 10), BorderSizePixel = 0 })
        outline(box)
        local text = label(hit, { Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -18, 1, 0), Text = name })
        painter(function()
            box.BackgroundColor3 = get() and accent() or BG
            text.TextColor3 = get() and TEXT or DIM
        end)
        hit.Activated:Connect(function() set(not get()) end)
        controls[id] = { get = get, set = function(v) if type(v) == "boolean" then set(v) end end }
        return line
    end

    local function setFlag(flag, value)
        if NOIR_FLAGS[flag] == value then return end
        NOIR_FLAGS[flag] = value
        repaint()
        if NOIR_HOOKS[flag] then pcall(NOIR_HOOKS[flag], value) end
    end

    -- feature checkbox with a key: click to bind (Backspace clears), right click switches toggle/hold
    local function feature(parent, flag, name)
        local line = check(parent, flag, name, function() return NOIR_FLAGS[flag] end,
            function(v) setFlag(flag, v) end, 52)
        local bind = { key = nil, hold = false }
        binds[flag] = bind
        local keyButton = button(line, {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(50, 18),
            BackgroundColor3 = BG, TextSize = 9,
        })
        local waiting = false
        painter(function()
            keyButton.Text = waiting and "..." or bind.key and ((bind.hold and "H " or "") .. bind.key.Name) or "-"
            keyButton.TextColor3 = bind.key and TEXT or DIM
        end)
        keyButton.Activated:Connect(function()
            if listening then listening(nil, true) end
            waiting = true
            listening = function(key, aborted)
                waiting = false
                if not aborted then bind.key = key end
                repaint()
            end
            repaint()
        end)
        keyButton.MouseButton2Click:Connect(function() bind.hold = not bind.hold repaint() end)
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

    local function slider(parent, id, name, target, field, min, max, decimals, suffix)
        local line = row("Frame", parent, { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 })
        label(line, { Size = UDim2.new(0.65, 0, 0, 14), Text = name })
        local value = label(line, {
            Position = UDim2.fromScale(0.65, 0), Size = UDim2.new(0.35, 0, 0, 14),
            TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = DIM,
        })
        local track = button(line, { Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = BG })
        local fill = make("Frame", track, { BorderSizePixel = 0 })
        local format = "%." .. decimals .. "f" .. (suffix or "")
        painter(function()
            fill.Size = UDim2.fromScale(math.clamp((target[field] - min) / (max - min), 0, 1), 1)
            fill.BackgroundColor3 = accent()
            value.Text = string.format(format, target[field])
        end)
        local function set(v)
            if type(v) ~= "number" then return end
            local step = 10 ^ decimals
            target[field] = math.clamp(math.floor(v * step + 0.5) / step, min, max)
            repaint()
        end
        track.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            sliding = function(x)
                set(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1))
            end
            sliding(input.Position.X)
        end)
        controls[id] = { get = function() return target[field] end, set = set }
    end

    -- dropdown that unfolds inside its section; refresh(options) swaps the list
    local function choice(parent, id, name, target, field, options)
        local holder = row("Frame", parent, {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        })
        list(holder, 2)
        local head = button(holder, { Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = BG }, row)
        local drop = row("Frame", holder, {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false,
        })
        list(drop, 1)
        painter(function() head.Text = name .. ": " .. tostring(target[field] or "-") end)
        local function set(v)
            if not table.find(options, v) then return end
            target[field] = v
            drop.Visible = false
            repaint()
        end
        local function refresh(new)
            options = new
            for _, child in drop:GetChildren() do
                if child:IsA("TextButton") then child:Destroy() end
            end
            for _, option in options do
                local item = button(drop, { Size = UDim2.new(1, 0, 0, 18), Text = option, BackgroundColor3 = BG, TextColor3 = DIM }, row)
                item.Activated:Connect(function() set(option) end)
            end
        end
        refresh(options)
        head.Activated:Connect(function() drop.Visible = not drop.Visible end)
        if id then controls[id] = { get = function() return target[field] end, set = set } end
        return refresh
    end

    local function action(parent, name, fn)
        local b = button(parent, { Size = UDim2.new(1, 0, 0, 20), Text = name, BackgroundColor3 = BG }, row)
        b.Activated:Connect(fn)
        return b
    end

    -- ---------- layout ----------
    local left, right = tab("aim")
    local box = section(left, "SILENT AIM")
    feature(box, "silent", "silent aim")
    feature(box, "autoshoot", "auto shoot")
    feature(box, "wall", "auto wall")
    box = section(right, "TARGETING")
    choice(box, "aim.part", "bone", SETTINGS, "aimPart", { "Head", "UpperTorso" })
    check(box, "aim.visible", "visible only", function() return SETTINGS.visibleOnly end,
        function(v) SETTINGS.visibleOnly = v repaint() end)
    slider(box, "aim.fov", "fov", SETTINGS, "maxAngle", 1, 180, 0, " deg")
    slider(box, "aim.interval", "shot interval", NOIR_CFG.autoshoot, "interval", 0.05, 0.5, 2, "s")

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
    box = section(right, "WORLD")
    feature(box, "bomb", "bomb esp")
    feature(box, "noflash", "anti flash")
    feature(box, "nosmoke", "anti smoke")

    left, right = tab("misc")
    box = section(left, "MOVEMENT")
    feature(box, "bhop", "bhop")
    box = section(left, "WEAPON")
    feature(box, "reload", "auto reload")
    slider(box, "reload.min", "reload below", NOIR_CFG.reload, "minRounds", 1, 10, 0)
    box = section(right, "BOMB")
    feature(box, "autoplant", "auto plant")
    feature(box, "autodefuse", "auto defuse")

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
    choice(box, "ui.accent", "accent", ui, "accent", ACCENT_NAMES)
    check(box, "ui.watermark", "watermark", function() return ui.watermark end,
        function(v) ui.watermark = v mark.Visible = v repaint() end)
    choice(box, "ui.scale", "scale", ui, "scale", { "auto", "0.7x", "0.85x", "1x", "1.2x", "1.4x" })
    local autoScale = scale.Scale
    painter(function()
        scale.Scale = ui.scale == "auto" and autoScale or tonumber((string.sub(ui.scale, 1, -2))) or 1
    end)

    local function unloadAll()
        for _, name in { "NoirMenu", "NoirESP", "NoirBomb", "NoirTrigger", "NoirBhop", "NoirVision", "NoirReload" } do
            if globals[name] then pcall(globals[name].unload) end
        end
        if globals.bloxStrikeSilentAim then pcall(globals.bloxStrikeSilentAim.stop) end
    end
    action(box, "unload script", unloadAll)

    -- ---------- configs ----------
    box = section(right, "CONFIGS")
    local hasFiles = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
        and type(isfolder) == "function" and type(makefolder) == "function"
    local nameBox = row("TextBox", box, {
        Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = BG, BorderSizePixel = 0, TextColor3 = TEXT,
        Font = Enum.Font.GothamMedium, TextSize = 11, Text = "default", PlaceholderText = "config name",
        ClearTextOnFocus = false,
    })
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
    status = row("TextLabel", box, {
        Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Text = "", TextColor3 = DIM,
        Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    })

    current = "aim"
    repaint()

    -- ---------- input ----------
    local function toggleWindow() window.Visible = not window.Visible end
    open.Activated:Connect(toggleWindow)

    local dragging, start, origin = nil, nil, nil
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, start, origin = input, input.Position, window.Position
        end
    end)
    table.insert(connections, UserInputService.InputChanged:Connect(function(input)
        local pointer = input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
        if not pointer then return end
        if sliding then
            sliding(input.Position.X)
        elseif dragging then
            local delta = input.Position - start
            window.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
        end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, sliding = nil, nil
            return
        end
        for flag, bind in binds do
            if bind.hold and bind.key == input.KeyCode then setFlag(flag, false) end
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
            if bind.key == key then setFlag(flag, bind.hold or not NOIR_FLAGS[flag]) end
        end
    end))

    local frames, last = 0, os.clock()
    table.insert(connections, RunService.RenderStepped:Connect(function()
        frames += 1
        local now = os.clock()
        if now - last < 0.5 then return end
        local good, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        mark.Text = string.format("NOIR  |  %d fps  |  %d ms", math.floor(frames / (now - last) + 0.5), good and math.floor(ping) or 0)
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
