-- MM2 coin bot v3
-- PathfindingService walking (no teleports/tweens), dodges murderer, stays off walls,
-- neon tracer line, draggable animated toggle button. Toggle: button or RightControl.

local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local lp = Players.LocalPlayer
local rng = Random.new()

-- config
local kToggleKey     = Enum.KeyCode.RightControl
local kContainerName = "CoinContainer" -- FILL: Dex -> Workspace -> <map model> -> CoinContainer
local kCoinName      = "Coin_Server"   -- FILL: Dex, name of the coin parts inside CoinContainer
local kBagSize       = 40              -- FILL: coin cap per round (elite = more)
local kFleeRadius    = 22              -- murderer closer than this -> run away
local kSafeRadius    = 30              -- never pick coins this close to murderer
local kReachDist     = 3.5
local kStuckSec      = 1.0
local kAgentRadius   = 3.5             -- bigger = path stays further from walls (falls back to 2 if no path)
local kWallProbe     = 7               -- how far to look for walls left/right of a waypoint
local kMaxNudge      = 4               -- max sideways shift of a waypoint away from a wall
local kDrawPath      = true            -- neon tracer line along the route
local kMurdHighlight = true            -- red highlight on the murderer
local kSnapEdge      = true            -- button snaps to the nearest screen edge after dragging
local kDebug         = true            -- prints murderer name to the console

-- re-exec cleanup (running the script twice replaces the old one)
local alive = true
local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	conns[#conns + 1] = c
	return c
end
local env = (getgenv and getgenv()) or _G
if env.__mm2bot_cleanup then pcall(env.__mm2bot_cleanup) end

-- state
local enabled = false
local collected = 0
local done = {}
local trace = nil -- { pts = {Vector3}, idx = number }
local hl
local gui
local setStatus, refreshUI, toggle

-- raycast filter (walls only: solid parts, no characters, no tracer)
local lineFolder = Instance.new("Folder")
lineFolder.Name = "mm2bot_lines"
lineFolder.Parent = workspace

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = true

local function refreshFilter()
	local list = { lineFolder }
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then list[#list + 1] = p.Character end
	end
	rp.FilterDescendantsInstances = list
end

-- tracer line: pool of neon segments from my feet through the remaining waypoints
local pool = {}
local endDot = Instance.new("Part")
endDot.Shape = Enum.PartType.Ball
endDot.Anchored = true
endDot.CanCollide = false
endDot.CanQuery = false
endDot.CanTouch = false
endDot.CastShadow = false
endDot.Material = Enum.Material.Neon
endDot.Color = Color3.fromRGB(0, 255, 150)

local function getSeg(i)
	local p = pool[i]
	if not p then
		p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		pool[i] = p
	end
	return p
end

local colA, colB = Color3.fromRGB(0, 255, 140), Color3.fromRGB(0, 190, 255)

bind(RunService.RenderStepped, function()
	local t = trace
	local _, _, r = me and me() or nil
	if not (kDrawPath and enabled and t and r and t.pts[t.idx]) then
		for _, p in ipairs(pool) do p.Parent = nil end
		endDot.Parent = nil
		return
	end

	local up = Vector3.new(0, 0.25, 0)
	local pts = { Vector3.new(r.Position.X, t.pts[t.idx].Y, r.Position.Z) + up }
	for i = t.idx, #t.pts do
		pts[#pts + 1] = t.pts[i] + up
	end

	local clk = os.clock()
	for k = 1, #pts - 1 do
		local a, b = pts[k], pts[k + 1]
		local len = (b - a).Magnitude
		local p = getSeg(k)
		if len > 0.05 then
			p.Size = Vector3.new(0.22, 0.22, len)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
			p.Color = colA:Lerp(colB, (math.sin(clk * 3 + k * 0.7) + 1) / 2)
			p.Parent = lineFolder
		else
			p.Parent = nil
		end
	end
	for k = #pts, #pool do
		pool[k].Parent = nil
	end

	local s = 0.9 + 0.35 * math.sin(clk * 5)
	endDot.Size = Vector3.new(s, s, s)
	endDot.Position = pts[#pts]
	endDot.Parent = lineFolder
end)

-- murderer highlight
local function markMurderer(p)
	if not kMurdHighlight then return end
	local ch = p and p.Character
	if hl and hl.Parent == ch and ch then return end
	if hl then hl:Destroy() hl = nil end
	if ch then
		hl = Instance.new("Highlight")
		hl.Name = "mm2bot_hl"
		hl.FillColor = Color3.fromRGB(255, 40, 40)
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.FillTransparency = 0.35
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = ch
	end
end

-- helpers
function me()
	local c = lp.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return c, h, r end
end

-- other players' Backpacks are not replicated, so also check the character:
-- equipped Knife and the KnifeDisplay model on the murderer's back
-- FILL: if the murderer is not detected, open his character in Dex and check what differs
local function isMurd(p)
	local ch = p.Character
	if ch and (ch:FindFirstChild("Knife") or ch:FindFirstChild("KnifeDisplay")) then return true end
	local bp = p:FindFirstChild("Backpack")
	return bp ~= nil and bp:FindFirstChild("Knife") ~= nil
end

-- returns murderer player + his root part (nil, nil if none)
local function findMurderer()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp and isMurd(p) then
			local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r then return p, r end
		end
	end
end

local function getContainer()
	for _, m in ipairs(workspace:GetChildren()) do
		local c = m:FindFirstChild(kContainerName)
		if c then return c end
	end
end

-- mPos is a Vector3 (murderer position) or nil
local function pickCoin(cont, myPos, mPos)
	local best, bestScore
	for _, c in ipairs(cont:GetChildren()) do
		if c.Name == kCoinName and c:IsA("BasePart") and not done[c] then
			local score = (c.Position - myPos).Magnitude
			if mPos then
				local md = (c.Position - mPos).Magnitude
				if md < kSafeRadius then continue end
				score -= md * 0.35 -- prefer coins away from murderer
			end
			score += rng:NextNumber(0, 6) -- human-ish imperfection
			if not bestScore or score < bestScore then
				best, bestScore = c, score
			end
		end
	end
	return best
end

local function flee(mr)
	local _, hum, r = me()
	if not hum then return end
	local away = (r.Position - mr.Position) * Vector3.new(1, 0, 1)
	if away.Magnitude < 0.1 then
		away = Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1))
	end
	hum:MoveTo(r.Position + away.Unit * 30)
	if rng:NextNumber() < 0.15 then hum.Jump = true end
	task.wait(0.25)
end

-- shift a waypoint sideways to the middle of the corridor (away from walls)
local function nudge(pos, dir)
	local flat = Vector3.new(dir.X, 0, dir.Z)
	if flat.Magnitude < 0.05 then return pos end
	local perp = Vector3.new(-flat.Z, 0, flat.X).Unit
	local o = pos + Vector3.new(0, 2.5, 0)
	local l = workspace:Raycast(o, -perp * kWallProbe, rp)
	local r = workspace:Raycast(o, perp * kWallProbe, rp)
	local ld = l and l.Distance or kWallProbe
	local rd = r and r.Distance or kWallProbe
	local shift = math.clamp((rd - ld) * 0.5, -kMaxNudge, kMaxNudge)
	local np = pos + perp * shift
	-- only keep the shift if there is still floor at the same height
	local g = workspace:Raycast(np + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0), rp)
	if not g or math.abs(g.Position.Y - pos.Y) > 1.5 then return pos end
	return np
end

local function computePath(from, to)
	for _, rad in ipairs({ kAgentRadius, 2 }) do
		local path = PathfindingService:CreatePath({ AgentRadius = rad, AgentHeight = 5, AgentCanJump = true })
		local ok = pcall(function() path:ComputeAsync(from, to) end)
		if ok and path.Status == Enum.PathStatus.Success then
			return path:GetWaypoints()
		end
	end
end

-- returns: "got" | "gone" | "flee" | "stuck" | "off"
local function walkTo(coin, iAmMurd)
	local _, hum, r = me()
	if not hum then return "off" end

	refreshFilter()
	local wps = computePath(r.Position, coin.Position)
	local pts, acts = {}, {}
	if wps then
		for i, wp in ipairs(wps) do
			local pos = wp.Position
			if i > 1 and i < #wps and wp.Action ~= Enum.PathWaypointAction.Jump then
				pos = nudge(pos, wps[i + 1].Position - wps[i - 1].Position)
			end
			pts[i], acts[i] = pos, wp.Action
		end
	else
		pts[1], acts[1] = coin.Position, Enum.PathWaypointAction.Walk
	end
	trace = { pts = pts, idx = 1 }

	for i, pos in ipairs(pts) do
		trace.idx = i
		if acts[i] == Enum.PathWaypointAction.Jump then hum.Jump = true end
		hum:MoveTo(pos)

		local lastPos, lastT = r.Position, os.clock()
		while true do
			task.wait(0.05)
			if not enabled or not alive then return "off" end
			local _, h2, r2 = me()
			if not h2 then return "off" end
			r = r2
			if not coin.Parent then return "gone" end

			if (r.Position - coin.Position).Magnitude < kReachDist then
				done[coin] = true
				collected += 1
				return "got"
			end

			if not iAmMurd then
				local _, mr = findMurderer()
				if mr and (mr.Position - r.Position).Magnitude < kFleeRadius then return "flee" end
			end

			local flat = (r.Position - pos) * Vector3.new(1, 0, 1)
			if flat.Magnitude < 3 then break end

			if os.clock() - lastT > kStuckSec then
				if (r.Position - lastPos).Magnitude < 0.5 then
					h2.Jump = true
					return "stuck"
				end
				lastPos, lastT = r.Position, os.clock()
			end
		end
	end
	return "got"
end

-- UI: draggable animated pill (tap = toggle, drag = move)
local COL_ON, COL_OFF = Color3.fromRGB(0, 255, 150), Color3.fromRGB(255, 70, 90)

local function corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = p
	return c
end

gui = Instance.new("ScreenGui")
gui.Name = "mm2bot_ui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = (gethui and gethui()) or lp:WaitForChild("PlayerGui")

local root = Instance.new("Frame")
root.Name = "root"
root.Size = UDim2.fromOffset(176, 52)
root.Position = UDim2.fromOffset(14, 160)
root.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
root.BackgroundTransparency = 0.08
root.Active = true
root.Parent = gui
corner(root, 26)

local scale = Instance.new("UIScale")
scale.Scale = 0
scale.Parent = root

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2.5
stroke.Color = Color3.new(1, 1, 1)
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = root

local grad = Instance.new("UIGradient")
grad.Parent = stroke

local halo = Instance.new("Frame")
halo.AnchorPoint = Vector2.new(0.5, 0.5)
halo.Position = UDim2.fromOffset(30, 26)
halo.Size = UDim2.fromOffset(14, 14)
halo.BackgroundColor3 = COL_OFF
halo.BackgroundTransparency = 1
halo.Parent = root
corner(halo, 999)

local dot = Instance.new("Frame")
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.Position = UDim2.fromOffset(30, 26)
dot.Size = UDim2.fromOffset(14, 14)
dot.BackgroundColor3 = COL_OFF
dot.Parent = root
corner(dot, 999)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(52, 8)
title.Size = UDim2.fromOffset(114, 18)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.new(1, 1, 1)
title.Text = "MM2 BOT"
title.Parent = root

local sub = Instance.new("TextLabel")
sub.BackgroundTransparency = 1
sub.Position = UDim2.fromOffset(52, 27)
sub.Size = UDim2.fromOffset(114, 16)
sub.Font = Enum.Font.Gotham
sub.TextSize = 12
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = COL_OFF
sub.Text = "off"
sub.Parent = root

local statusText = "off"
function setStatus(s)
	if s ~= statusText then
		statusText = s
		sub.Text = s
	end
end

function refreshUI()
	local c1 = enabled and COL_ON or COL_OFF
	local c2 = enabled and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(90, 30, 60)
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(0.5, c2),
		ColorSequenceKeypoint.new(1, c1),
	})
	halo.BackgroundColor3 = c1
	local ti = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	TweenService:Create(dot, ti, { BackgroundColor3 = c1 }):Play()
	TweenService:Create(sub, ti, { TextColor3 = c1 }):Play()
	stroke.Thickness = 5
	TweenService:Create(stroke, TweenInfo.new(0.4, Enum.EasingStyle.Quint), { Thickness = 2.5 }):Play()
end

function toggle()
	enabled = not enabled
	trace = nil
	if enabled then
		setStatus("starting")
	else
		setStatus("off")
		if hl then hl:Destroy() hl = nil end
		local _, hum, r = me()
		if hum then hum:MoveTo(r.Position) end -- stop walking
	end
	refreshUI()
end

bind(RunService.RenderStepped, function()
	local clk = os.clock()
	grad.Rotation = (clk * (enabled and 140 or 25)) % 360
	if enabled then
		local t = (clk * 1.6) % 1
		local s = 14 + 14 * t
		halo.Size = UDim2.fromOffset(s, s)
		halo.BackgroundTransparency = 0.45 + 0.55 * t
	else
		halo.BackgroundTransparency = 1
	end
end)

-- drag + tap
local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
local springIn = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

root.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging, dragInput, dragStart, startPos, moved = true, i, i.Position, root.Position, false
		TweenService:Create(scale, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { Scale = 0.93 }):Play()
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				dragging = false
				TweenService:Create(scale, springIn, { Scale = 1 }):Play()
				if not moved then
					toggle()
				elseif kSnapEdge then
					local vp = gui.AbsoluteSize
					local w = root.AbsoluteSize.X
					local cx = root.AbsolutePosition.X + w / 2
					local tx = (cx < vp.X / 2) and 10 or (vp.X - w - 10)
					TweenService:Create(root, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
						Position = UDim2.fromOffset(tx, root.Position.Y.Offset),
					}):Play()
				end
			end
		end)
	end
end)

bind(UIS.InputChanged, function(i)
	if not dragging then return end
	if i == dragInput or i.UserInputType == Enum.UserInputType.MouseMovement then
		local d = i.Position - dragStart
		if d.Magnitude > 8 then moved = true end
		if moved then
			local vp = gui.AbsoluteSize
			local sz = root.AbsoluteSize
			local nx = math.clamp(startPos.X.Offset + d.X, 0, vp.X - sz.X)
			local ny = math.clamp(startPos.Y.Offset + d.Y, 0, vp.Y - sz.Y)
			root.Position = UDim2.fromOffset(nx, ny)
		end
	end
end)

bind(UIS.InputBegan, function(i, gp)
	if not gp and i.KeyCode == kToggleKey then toggle() end
end)

TweenService:Create(scale, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
refreshUI()

-- main loop
task.spawn(function()
	local lastCont, lastMurd
	while alive do
		task.wait(0.1)
		if not enabled then continue end

		local char, hum, r = me()
		local cont = getContainer()
		if cont ~= lastCont then
			lastCont, done, collected = cont, {}, 0 -- new round
		end
		if not (char and cont) then
			setStatus("waiting")
			continue
		end

		local iAmMurd = isMurd(lp)
		local mp, mr
		if not iAmMurd then
			mp, mr = findMurderer()
		end
		if mp then
			markMurderer(mp)
		elseif hl then
			hl:Destroy()
			hl = nil
		end
		if mp ~= lastMurd then
			lastMurd = mp
			if kDebug and mp then print("[bot] murderer: " .. mp.Name) end
		end

		if mr and (mr.Position - r.Position).Magnitude < kFleeRadius then
			setStatus("dodging")
			trace = nil
			flee(mr)
		elseif collected >= kBagSize then
			setStatus("bag full")
			trace = nil
			hum:MoveTo(r.Position) -- bag full, idle till round ends
		else
			local coin = pickCoin(cont, r.Position, mr and mr.Position)
			if coin then
				setStatus(string.format("farming %d/%d", collected, kBagSize))
				task.wait(rng:NextNumber(0.05, 0.3))
				local res = walkTo(coin, iAmMurd)
				if res == "stuck" then done[coin] = true end -- skip unreachable coin
				trace = nil
			else
				setStatus("no coins")
				trace = nil
				hum:MoveTo(r.Position)
			end
		end
	end
end)

env.__mm2bot_cleanup = function()
	alive = false
	enabled = false
	for _, c in ipairs(conns) do c:Disconnect() end
	if gui then gui:Destroy() end
	if lineFolder then lineFolder:Destroy() end
	if hl then hl:Destroy() end
end
