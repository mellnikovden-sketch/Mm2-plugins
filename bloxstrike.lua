local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local CONFIG = {
    enabled = true,
    fov = 220,
    wallCheck = true,
    maxDistance = 300,
    originRadius = 3,
}

local state = {
    target = nil,
    redirected = false,
    savedView = nil,
    camera = nil,
    redirectAt = 0,
    installed = false,
    diag = { tgt = 0, red = 0, snd = 0, spr = 0, ray = 0, sel = 0, en = 0, models = 0, cre = 0, err = 0, rem = 0 },
    inst = "none",
    lastErr = "",
}

local hook = hookfunction or replaceclosure
local oldnamecall = nil
pcall(function()
    local mt = getrawmetatable(game)
    if mt then oldnamecall = mt.__namecall end
end)

local function cam() return Workspace.CurrentCamera end

local losParams = RaycastParams.new()
losParams.FilterType = Enum.RaycastFilterType.Exclude
local function refreshLosExclusions()
    local exclusions = { LP.Character, cam() }
    for _, name in ipairs({ "Characters", "Debris", "ThirdPersonWeaponStash" }) do
        local folder = Workspace:FindFirstChild(name)
        if folder then exclusions[#exclusions + 1] = folder end
    end
    losParams.FilterDescendantsInstances = exclusions
end
pcall(refreshLosExclusions)

local function teamOf(character)
    local owner = Players:FindFirstChild(character.Name)
    local team = owner and owner:GetAttribute("Team")
    if team ~= nil then return team end
    local appearance = character:GetAttribute("CharacterName")
    if appearance ~= nil then
        if appearance == Workspace:GetAttribute("CTCharacter") then return "CT" end
        if appearance == Workspace:GetAttribute("TCharacter") then return "T" end
    end
    return nil
end

local function isEnemy(character)
    if character.Name == LP.Name then return false end
    local own = LP.Character
    if own and character == own then return false end
    local owner = Players:FindFirstChild(character.Name)
    if not owner and character:GetAttribute("Health") == nil then return false end
    if tostring(character:GetAttribute("Dead")) == "true" then return false end
    local hp = tonumber(character:GetAttribute("Health"))
    if hp ~= nil and hp <= 0 then return false end
    local myTeam = own and teamOf(own) or nil
    local other = teamOf(character)
    if myTeam ~= nil and other ~= nil and myTeam == other then return false end
    return true
end

local history = setmetatable({}, { __mode = "k" })
local function updateMotion(part, now)
    local previous = history[part]
    local position = part.Position
    if previous then
        local dt = now - previous.time
        if dt > 0.005 and dt < 0.3 then
            local velocity = (position - previous.position) / dt
            if velocity.Magnitude <= 90 then
                previous.velocity = previous.velocity and (previous.velocity * 0.6 + velocity * 0.4) or velocity
            else
                previous.velocity = nil
            end
        else
            previous.velocity = nil
        end
        previous.position, previous.time = position, now
    else
        history[part] = { position = position, time = now }
    end
end

local function predictedPoint(part)
    local position = part.Position
    local sample = history[part]
    if not sample or not sample.velocity or os.clock() - sample.time > 0.3 then return position end
    local ok, ping = pcall(function() return LP:GetNetworkPing() end)
    local delay = math.clamp((ok and tonumber(ping) or 0.04) + 0.015, 0, 0.15)
    return position + sample.velocity * delay
end

local function collectModels()
    local list, seen = {}, {}
    local characters = Workspace:FindFirstChild("Characters")
    if characters then
        local ok, kids = pcall(function() return characters:GetChildren() end)
        if ok then
            for _, m in ipairs(kids) do
                if not seen[m] then seen[m] = true; list[#list + 1] = m end
            end
        end
    end
    for _, pl in ipairs(Players:GetPlayers()) do
        local ch = pl.Character
        if ch and not seen[ch] then seen[ch] = true; list[#list + 1] = ch end
    end
    local ok, kids = pcall(function() return Workspace:GetChildren() end)
    if ok then
        for _, m in ipairs(kids) do
            if not seen[m] then
                pcall(function()
                    if m:IsA("Model") and m:FindFirstChild("Head") then
                        seen[m] = true; list[#list + 1] = m
                    end
                end)
            end
        end
    end
    return list
end

local function selectTarget()
    local models = collectModels()
    local camera = cam()
    local origin = camera.CFrame.Position
    local vp = camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local now = os.clock()
    local best, bestD = nil, CONFIG.fov
    state.diag.models = #models
    local enemies = 0
    for _, character in ipairs(models) do
        if isEnemy(character) then
            enemies = enemies + 1
            local part = character:FindFirstChild("Head")
                or character:FindFirstChild("UpperTorso")
                or character:FindFirstChild("Torso")
            if part and part:IsA("BasePart") then
                updateMotion(part, now)
                local delta = part.Position - origin
                local distance = delta.Magnitude
                if distance > 0.01 and distance <= CONFIG.maxDistance then
                    local ok, sp, onScreen = pcall(function() return camera:WorldToScreenPoint(part.Position) end)
                    if ok and onScreen and sp.Z > 0 then
                        local d = math.sqrt((sp.X - cx) ^ 2 + (sp.Y - cy) ^ 2)
                        if d <= bestD then
                            local blocked = CONFIG.wallCheck
                                and Workspace:Raycast(origin, delta, losParams) or nil
                            if not blocked then
                                best, bestD = part, d
                            end
                        end
                    end
                end
            end
        end
    end
    state.diag.en = enemies
    if best then state.diag.tgt = state.diag.tgt + 1 end
    state.diag.sel = state.diag.sel + 1
    return best
end

RunService.Heartbeat:Connect(function()
    if not CONFIG.enabled or not state.installed then
        state.target = nil
        return
    end
    local ok, result = pcall(selectTarget)
    state.target = ok and result or nil
end)

local function restoreCamera()
    local camera, previous = state.camera, state.savedView
    state.camera, state.savedView, state.redirected = nil, nil, false
    if camera and previous then
        pcall(function() camera.CFrame = previous end)
    end
end

local function redirectCamera()
    local target, camera = state.target, cam()
    if not CONFIG.enabled or not target or not target.Parent or not camera then return end
    local ok, position = pcall(predictedPoint, target)
    if not ok then return end
    local origin = camera.CFrame.Position
    if (position - origin).Magnitude < 0.001 then return end
    if not state.savedView then
        state.camera = camera
        state.savedView = camera.CFrame
    end
    camera.CFrame = CFrame.lookAt(origin, position)
    state.redirected = true
    state.redirectAt = os.clock()
    state.diag.red = state.diag.red + 1
end

task.spawn(function()
    while true do
        task.wait(0.25)
        if state.redirected and os.clock() - state.redirectAt > 0.5 then
            restoreCamera()
        end
    end
end)

local function findShiftedOrigin(origin, target, camera, point)
    if CONFIG.originRadius <= 0 then return nil end
    point = point or target.Position
    local direction = point - origin
    if direction.Magnitude < 0.01 then return nil end
    local right = direction.Unit:Cross(Vector3.new(0, 1, 0))
    if right.Magnitude < 0.01 then right = camera.CFrame.RightVector else right = right.Unit end
    local up = right:Cross(direction.Unit).Unit
    local offsets = { right, -right, up, -up, (right + up).Unit, (-right + up).Unit,
        (right - up).Unit, (-right + up).Unit, direction.Unit, -direction.Unit }
    for _, radius in ipairs({ CONFIG.originRadius * 0.5, CONFIG.originRadius }) do
        for _, axis in ipairs(offsets) do
            local offset = axis * radius
            if not Workspace:Raycast(origin, offset, losParams) then
                local candidate = origin + offset
                if not Workspace:Raycast(candidate, point - candidate, losParams) then return candidate end
            end
        end
    end
    return nil
end

local function findBulletClasses()
    local list, seen = {}, {}
    local ok, objects = pcall(function() return getgc(true) end)
    if not ok or type(objects) ~= "table" then return list end
    for _, item in ipairs(objects) do
        if type(item) == "table" and not seen[item]
            and type(rawget(item, "create")) == "function"
            and type(rawget(item, "getTrueSpread")) == "function"
            and type(rawget(item, "getSpreadForConfig")) == "function"
        then
            seen[item] = true
            list[#list + 1] = item
            if #list >= 6 then break end
        end
    end
    return list
end

local function lookupNetworkSend()
    local database = ReplicatedStorage:FindFirstChild("Database")
    local security = database and database:FindFirstChild("Security")
    local module = security and security:FindFirstChild("Remotes")
    if not module or not module:IsA("ModuleScript") then return nil end
    local ok, net = pcall(function() return require(module) end)
    if not ok or type(net) ~= "table" then return nil end
    local packet = net.Inventory and net.Inventory.ShootWeapon
    return packet and type(packet.Send) == "function" and packet.Send or nil
end

local function installBullet(bullet)
    if type(hook) ~= "function" then return false end
    local previousCreate, previousRay
    local okC, resC = pcall(function()
        return hook(bullet.create, function(...)
            state.diag.cre = state.diag.cre + 1
            if CONFIG.enabled then
                local rok, rerr = pcall(redirectCamera)
                if not rok then
                    state.diag.err = state.diag.err + 1
                    state.lastErr = tostring(rerr)
                end
            end
            local pack = table.pack(pcall(previousCreate, ...))
            if not pack[1] then
                restoreCamera()
                error(pack[2], 0)
            end
            return table.unpack(pack, 2, pack.n)
        end)
    end)
    if not okC or type(resC) ~= "function" then return false end
    previousCreate = resC
    for _, name in ipairs({ "getTrueSpread", "getSpreadForConfig", "getMovementSpreadForConfig", "getBaseSpreadForConfig", "getBaseSpread" }) do
        local fn = rawget(bullet, name)
        if type(fn) == "function" then
            local previous
            local okH, origH = pcall(function()
                return hook(fn, function(...)
                    local pack = table.pack(previous(...))
                    if state.redirected and type(pack[1]) == "number" then
                        pack[1] = 0
                        state.diag.spr = state.diag.spr + 1
                    end
                    return table.unpack(pack, 1, pack.n)
                end)
            end)
            if okH and type(origH) == "function" then previous = origH end
        end
    end
    if type(rawget(bullet, "_performRaycast")) == "function" then
        local okR, resR = pcall(function()
            return hook(bullet._performRaycast, function(...)
                local camera, target = cam(), state.target
                if not (CONFIG.enabled and state.redirected and camera and target and target.Parent) then
                    return previousRay(...)
                end
                local oldView = camera.CFrame
                local okAim, aim = pcall(predictedPoint, target)
                if not okAim then return previousRay(...) end
                local blocked = Workspace:Raycast(oldView.Position, aim - oldView.Position, losParams)
                if not blocked then return previousRay(...) end
                local shifted = findShiftedOrigin(oldView.Position, target, camera, aim)
                if not shifted or (aim - shifted).Magnitude < 0.01 then return previousRay(...) end
                if Workspace:Raycast(shifted, aim - shifted, losParams) then return previousRay(...) end
                state.diag.ray = state.diag.ray + 1
                local moved = pcall(function() camera.CFrame = CFrame.lookAt(shifted, aim) end)
                if not moved then return previousRay(...) end
                local pack = table.pack(pcall(previousRay, ...))
                pcall(function() camera.CFrame = oldView end)
                if not pack[1] then error(pack[2], 0) end
                return table.unpack(pack, 2, pack.n)
            end)
        end)
        if okR and type(resR) == "function" then previousRay = resR end
    end
    return true
end

local function install(bullets, sendFunction)
    if type(hook) ~= "function" then return false, "executor без hookfunction" end
    local previousSend

    local okS, resS = pcall(function()
        return hook(sendFunction, function(...)
            restoreCamera()
            state.diag.snd = state.diag.snd + 1
            local pack = table.pack(previousSend(...))
            return table.unpack(pack, 1, pack.n)
        end)
    end)
    if not okS or type(resS) ~= "function" then return false, "не удалось перехватить Send" end
    previousSend = resS

    local hookedBullets = 0
    for _, bullet in ipairs(bullets) do
        if installBullet(bullet) then hookedBullets = hookedBullets + 1 end
    end
    if hookedBullets == 0 then return false, "не удалось перехватить create" end

    state.installed = true
    state.inst = "bullet+send"
    return true
end

task.spawn(function()
    local d = state.diag
    local rb, rr, rs, rp, ry, rsel = 0, 0, 0, 0, 0, 0
    local n = 0
    while true do
        task.wait(4)
        pcall(function()
            if not CONFIG.enabled then return end
            if n >= 8 then return end
            local dtgt, dred = d.tgt - rb, d.red - rr
            local dsnd, dspr = d.snd - rs, d.spr - rp
            local dray, dsel = d.ray - ry, d.sel - rsel
            rb, rr, rs, rp, ry, rsel = d.tgt, d.red, d.snd, d.spr, d.ray, d.sel
            if dsel == 0 and n > 0 then return end
            n = n + 1
            local dcre, derr, drem = d.cre - (state._rc or 0), d.err - (state._re or 0), d.rem - (state._rr2 or 0)
            state._rc, state._re, state._rr2 = d.cre, d.err, d.rem
            local line = "[BloxStrike SA] diag: inst=" .. state.inst
                .. " | sel+" .. dsel .. " models=" .. d.models .. " enemies=" .. d.en
                .. " | tgt+" .. dtgt .. " red+" .. dred .. " spr+" .. dspr .. " snd+" .. dsnd .. " ray+" .. dray
                .. " | cre+" .. dcre .. " rem+" .. drem .. " err+" .. derr
            if derr > 0 and state.lastErr ~= "" then line = line .. " lastErr=" .. string.sub(state.lastErr, 1, 60) end
            warn(line)
        end)
    end
end)

task.spawn(function()
    pcall(function()
        if type(hookmetamethod) ~= "function" then return end
        local rem = ReplicatedStorage:FindFirstChild("NetworkRemotes")
        rem = rem and rem:FindFirstChild("Inventory")
        rem = rem and rem:FindFirstChild("ShootWeapon")
        if not rem or type(oldnamecall) ~= "function" then return end
        hookmetamethod(game, "__namecall", function(self, ...)
            if self == rem then
                state.diag.rem = state.diag.rem + 1
            end
            return oldnamecall(self, ...)
        end)
    end)
    local warned = false
    for _ = 1, 600 do
        if state.installed then return end
        local okB, bullets = pcall(findBulletClasses)
        local okS, send = pcall(lookupNetworkSend)
        if okB and bullets and #bullets > 0 and okS and send then
            local installed, why = install(bullets, send)
            if installed then
                warn("[BloxStrike SA] silent aim v3 hooked (create/raycast/spread/send) | FOV " .. CONFIG.fov .. " px")
                return
            end
            if not warned then warned = true; warn("[BloxStrike SA] install: " .. tostring(why)) end
        end
        task.wait(1)
    end
    if not warned then warn("[BloxStrike SA] не найдены bullet.create или Remotes.Inventory.ShootWeapon.Send") end
end)

pcall(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "BloxStrikeSA"
    gui.ResetOnSpawn = false
    local btn = Instance.new("TextButton")
    btn.Name = "SAToggle"
    btn.Size = UDim2.new(0, 150, 0, 56)
    btn.Position = UDim2.new(0.5, -75, 0.85, 0)
    btn.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    btn.TextColor3 = Color3.fromRGB(120, 255, 160)
    btn.TextScaled = true
    btn.Text = "SA: ON"
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn
    local circle = Instance.new("Frame")
    circle.Name = "SAFovCircle"
    circle.AnchorPoint = Vector2.new(0.5, 0.5)
    circle.Position = UDim2.new(0.5, 0, 0.5, 0)
    circle.Size = UDim2.new(0, CONFIG.fov * 2, 0, CONFIG.fov * 2)
    circle.BackgroundTransparency = 1
    local ccorner = Instance.new("UICorner")
    ccorner.CornerRadius = UDim.new(1, 0)
    ccorner.Parent = circle
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1.5
    stroke.Parent = circle
    circle.Parent = gui
    local parentOk = pcall(function()
        local h = gethui and gethui() or game:GetService("CoreGui")
        gui.Parent = h
    end)
    if not parentOk then gui.Parent = LP:WaitForChild("PlayerGui") end
    btn.Parent = gui
    local function refresh()
        btn.Text = CONFIG.enabled and "SA: ON" or "SA: OFF"
        btn.TextColor3 = CONFIG.enabled and Color3.fromRGB(120, 255, 160) or Color3.fromRGB(255, 120, 120)
        circle.Visible = CONFIG.enabled
    end
    refresh()
    local UIS = game:GetService("UserInputService")
    local dragging, dragStart, posStart = false, nil, nil
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            posStart = btn.Position
        end
    end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            if dragging and dragStart and (input.Position - dragStart).Magnitude <= 7 then
                CONFIG.enabled = not CONFIG.enabled
                if not CONFIG.enabled then
                    state.target = nil
                    restoreCamera()
                end
                refresh()
            end
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local dx = input.Position.X - dragStart.X
            local dy = input.Position.Y - dragStart.Y
            btn.Position = UDim2.new(posStart.X.Scale, posStart.X.Offset + dx, posStart.Y.Scale, posStart.Y.Offset + dy)
        end
    end)
end)
