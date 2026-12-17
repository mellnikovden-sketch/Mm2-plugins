-- MM2 coin bot v7: v6 + real bag counter, jumping (obstacles/high coins/hop fallback), no periodic freezes.
-- Luau (executor): continue and += used, task library, no goto.
-- Math convention: Roblox right-handed, Y up, "flat" = XZ plane, angles in radians.
-- Toggle: button or RightControl.
-- v9: coin route planner. Tap the plate under the pill: route (instant, local) / model (LLM) / off.

local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local lp = Players.LocalPlayer
local rng = Random.new()

-- config
local kToggleKey     = Enum.KeyCode.RightControl
local kContainerName = "CoinContainer"  -- FILL: Dex -> Workspace -> <map model> -> CoinContainer
local kCoinName      = "Coin_Server"    -- FILL: Dex, name of the coin parts inside CoinContainer
local kBagSize       = 40               -- FILL: coin cap per round (elite = more)
local kEndTexts      = { "VICTORY!", "DEFEAT!", "VICTORY", "DEFEAT" } -- FILL: exact text of the end-of-round banner (Dex -> PlayerGui)
local kRoundGrace    = 4                -- seconds after a new round starts when the end banner is ignored
local kMurdLostSec   = 3                -- murderer dead or gone this long = round over
local kFleeRadius    = 22               -- murderer closer than this -> run away
local kFleeHyst      = 8                -- keep fleeing until this much farther than kFleeRadius
local kPathDanger    = 14               -- reject a route that passes this close to murderer
local kReachDist     = 5
local kCountDist     = 7                -- a vanished coin counts only if I was this close
local kStuckSec      = 1.0
local kAgentRadius   = 2                -- SMALL radius = shortest routes (big radius makes wide detours); falls back to 1
local kMaxDirect     = 60               -- walk straight at the coin when closer than this and the line is clear
local kWallProbe     = 7                -- how far to look for walls around a point
local kSameLevel     = 5                -- coin Y within this of my Y = same floor (straight walk allowed)
local kShortlist     = 6                -- how many nearest-looking coins get a real walking-cost check
local kPathChecks    = 2                -- max pathfinding calls per pick (the rest use a pessimistic estimate)
local kRetargetMax   = 22               -- while walking, look for a closer coin within this flat distance
local kRetargetRatio = 0.6              -- switch only if the new coin is this much closer than the rest of my route
local kJump          = true             -- jump over low obstacles / up to high coins
local kHopSec        = 3                -- last-resort "hop at the coin" time when no path / stuck
local kHLMax         = 24               -- max coin highlights at once (nearest first; Roblox caps ~31 anyway)
local kHLPerTick     = 6                -- max NEW highlights per refresh (no frame spikes)
local kHLEvery       = 0.7              -- coin highlight refresh interval
local kDrawPath      = true
local kMurdHighlight = true
local kCoinHighlight = true             -- green glow highlight on every live coin
local kFarmSpeed     = 17               -- walk speed while farming/fleeing (16 = normal)
local kSnapEdge      = false            -- button snaps to nearest screen edge after dragging
local kBrain         = true             -- utility "AI" coin picker (false = plain nearest-by-walking-cost)
local kWCost         = 1.0              -- weight: walking cost (studs)
local kWCluster      = 2.5              -- bonus per other coin within kClusterR of the candidate
local kClusterR      = 16
local kWLook         = 0.5              -- lookahead: penalty per stud to the NEXT nearest coin (avoids dead-end picks); 0 = off
local kWMomentum     = 6                -- bonus for coins in the direction I'm already moving (less zigzag)
local kWFail         = 30               -- penalty per remembered failure (stuck / no path) near the coin
local kFailCell      = 12               -- failure memory cell size, studs
local kWDanger       = 40               -- penalty scale for coins near the murderer's PREDICTED position
local kDangerR       = 45               -- murderer influence radius
local kPredictSec    = 1.2              -- murderer position is extrapolated this far ahead
local kDebug         = true

local AI = {
	mode    = "route", -- "route" = instant local planner, "model" = LLM, "off" = old picker
	key     = "sk-VfVoau53SN9Z7GVOfclfHJmH2aT3RiZdtbhx9shqKVFlq6Sq",
	url     = "https://api.tokenrouter.com/v1/chat/completions",
	model   = "deepseek/deepseek-v4.1-flash-1214-free",
	every   = 6,     -- min seconds between requests
	backoff = 30,    -- pause after an API error
	cands   = 12,    -- coins shown to the model
	maxDist = 90,    -- drop a planned coin that is now farther than this
	queue   = {},    -- planned coins, in order
	target  = nil,   -- planned coin I am walking to
	busy    = false,
	wait    = 0,
	http    = game:GetService("HttpService"),
}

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
local done, strikes, skip = {}, {}, {}
local roundOver = false
local roundStart = os.clock()
local sticky, lostSince = nil, nil
local murdCache = { t = 0, p = nil, r = nil }
local trace = nil -- { pts = {Vector3}, idx = number }
local failMap = {}
local murdTrack = { pos = nil, t = 0, vel = Vector3.zero }
local hl
local gui
local setStatus, refreshUI, toggle

-- helpers
local function me()
	local c = lp.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return c, h, r end
end

local function flat(v) return Vector3.new(v.X, 0, v.Z) end

-- brain memory: smoothed murderer velocity + cells where I got stuck this round
local function trackMurd(mr)
	if not mr then
		murdTrack.pos, murdTrack.vel = nil, Vector3.zero
		return
	end
	local now, p = os.clock(), mr.Position
	local dt = now - murdTrack.t
	if murdTrack.pos and dt <= 0.02 then return end
	if murdTrack.pos and dt < 1 then
		local v = flat(p - murdTrack.pos) / dt
		if v.Magnitude > 40 then v = v.Unit * 40 end -- teleport / respawn spike
		murdTrack.vel = murdTrack.vel:Lerp(v, 0.4)
	else
		murdTrack.vel = Vector3.zero
	end
	murdTrack.pos, murdTrack.t = p, now
end

local function murdAhead(sec, fallback)
	if not murdTrack.pos then return fallback end
	return murdTrack.pos + murdTrack.vel * sec
end

local function noteFail(p)
	local k = math.floor(p.X / kFailCell) .. ":" .. math.floor(p.Z / kFailCell)
	failMap[k] = (failMap[k] or 0) + 1
end

local function failNear(p)
	local cx, cz = math.floor(p.X / kFailCell), math.floor(p.Z / kFailCell)
	local n = 0
	for dx = -1, 1 do
		for dz = -1, 1 do
			n = n + (failMap[(cx + dx) .. ":" .. (cz + dz)] or 0)
		end
	end
	return n
end

-- closest distance from point p to segment a-b on the XZ plane
local function segDist(a, b, p)
	a, b, p = flat(a), flat(b), flat(p)
	local ab = b - a
	local len2 = ab:Dot(ab)
	if len2 < 1e-4 then return (p - a).Magnitude end
	local t = math.clamp((p - a):Dot(ab) / len2, 0, 1)
	return (a + ab * t - p).Magnitude
end

-- raycast filter (walls only: solid parts, no characters, no tracer)
local lineFolder = Instance.new("Folder")
lineFolder.Name = "mm2bot_lines"
lineFolder.Parent = workspace

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = true

local function refreshFilter(cont)
	local list = { lineFolder }
	if cont then list[#list + 1] = cont end -- coins themselves must not count as walls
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
local frameN = 0

bind(RunService.RenderStepped, function()
	local t = trace
	local _, _, r = me()
	if not (kDrawPath and enabled and t and r and t.pts[t.idx]) then
		for _, p in ipairs(pool) do p.Parent = nil end
		endDot.Parent = nil
		return
	end

	frameN += 1
	if frameN % 2 == 0 then return end -- tracer at half rate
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

-- other players' Backpacks are not replicated, so also check the character:
-- equipped Knife and the KnifeDisplay model on the murderer's back
-- FILL: if the murderer is not detected, open his character in Dex and check what differs
local function isMurd(p)
	local ch = p.Character
	if ch and (ch:FindFirstChild("Knife") or ch:FindFirstChild("KnifeDisplay")) then return true end
	local bp = p:FindFirstChild("Backpack")
	return bp ~= nil and bp:FindFirstChild("Knife") ~= nil
end

-- sticky murderer: once seen he stays "the murderer" even if the knife is thrown.
-- lostSince is set while he is dead / left (used for round-over detection).
-- returns murderer player + his root part (nil, nil if not alive)
local function getMurd()
	local now = os.clock()
	if now - murdCache.t < 0.1 then return murdCache.p, murdCache.r end
	murdCache.t = now

	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp and isMurd(pl) then
			sticky = pl
			break
		end
	end

	local p, r
	if sticky and sticky.Parent == Players then
		local ch = sticky.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		local rr = ch and ch:FindFirstChild("HumanoidRootPart")
		if h and rr and h.Health > 0 then p, r = sticky, rr end
	end
	if sticky then
		if p then lostSince = nil else lostSince = lostSince or now end
	end
	murdCache.p, murdCache.r = p, r
	return p, r
end

local roundMod
local function getRoundData()
	if not roundMod then
		local ok, m = pcall(function()
			return require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("CurrentRoundClient"))
		end)
		if ok and type(m) == "table" then roundMod = m end
	end
	return roundMod and roundMod.PlayerData
end

-- returns murderer player, his root, and whether I am the murderer (nil-safe)
local murdRoundCache = { t = 0, p = nil, r = nil, iAm = nil }
local function murdFromRound()
	local now = os.clock()
	if now - murdRoundCache.t < 0.25 then return murdRoundCache.p, murdRoundCache.r, murdRoundCache.iAm end
	murdRoundCache.t = now
	local p, r, iAm = nil, nil, nil
	local d = getRoundData()
	if type(d) == "table" then
		local mine = d[lp.Name]
		iAm = type(mine) == "table" and mine.Role == "Murderer" or nil
		for name, info in pairs(d) do
			if type(info) == "table" and info.Role == "Murderer" and not info.Dead and name ~= lp.Name then
				local pl = Players:FindFirstChild(name)
				local char = pl and pl.Character
				local h = char and char:FindFirstChild("HumanoidRootPart")
				if h then p, r = pl, h break end
			end
		end
	end
	murdRoundCache.p, murdRoundCache.r, murdRoundCache.iAm = p, r, iAm
	return p, r, iAm
end

-- round over detection: end banner visible, or the murderer died / left
local function isShown(o)
	local cur = o
	while cur do
		if cur:IsA("GuiObject") and not cur.Visible then return false end
		if cur:IsA("ScreenGui") then return cur.Enabled end
		cur = cur.Parent
	end
	return true
end

-- every TextLabel of PlayerGui, kept in sync by events. The old code walked ALL PlayerGui
-- descendants (thousands in MM2) every 0.6s = a visible hitch.
local labelSet, labelPG = {}, nil
local function trackLabels()
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	if not pg or labelPG == pg then return pg end
	labelPG, labelSet = pg, {}
	for _, o in ipairs(pg:GetDescendants()) do
		if o:IsA("TextLabel") then labelSet[o] = true end
	end
	bind(pg.DescendantAdded, function(o)
		if o:IsA("TextLabel") then labelSet[o] = true end
	end)
	bind(pg.DescendantRemoving, function(o) labelSet[o] = nil end)
	return pg
end

local function bannerShown()
	if not trackLabels() then return false end
	for o in pairs(labelSet) do
		local t = o.Text
		if t ~= "" and #t < 12 then
			t = string.upper(t)
			for _, w in ipairs(kEndTexts) do
				if t == w and isShown(o) then return true end
			end
		end
	end
	return false
end

task.spawn(function()
	local bannerHits = 0
	while alive do
		task.wait(0.6)
		if enabled and not roundOver and os.clock() - roundStart > kRoundGrace then
			local ok, banner = pcall(bannerShown)
			if ok and banner then
				bannerHits += 1
				if bannerHits >= 2 then roundOver = true end
			else
				bannerHits = 0
				if lostSince and os.clock() - lostSince > kMurdLostSec then
					roundOver = true
				end
			end
			if roundOver and kDebug then print("[bot] round over") end
		end
	end
end)

local function scanBagsGUI()
	local pg = lp:FindFirstChild("PlayerGui")
	local main = pg and pg:FindFirstChild("MainGUI")
	local gg = main and main:FindFirstChild("Game")
	local bags = gg and gg:FindFirstChild("CoinBags")
	local container = bags and bags:FindFirstChild("Container")
	if not container then return false end
	local any = false
	for _, v in ipairs(container:GetChildren()) do
		if v:IsA("Frame") and v.Visible then
			any = true
			local full = v:FindFirstChild("Full")
			if not (full and full.Visible) then return false end
		end
	end
	return any
end

local bagCache = { t = 0, v = false }
local function bagsFullGUI()
	local now = os.clock()
	if now - bagCache.t < 2 then return bagCache.v end
	bagCache.t = now
	bagCache.v = scanBagsGUI()
	return bagCache.v
end

-- real coin count from the game HUD (the gold octagon). Falls back to my own counter if the
-- path differs: FILL: Dex -> PlayerGui.MainGUI.Game.CoinBags.Container.<bag>.CurrencyFrame.Icon.Coins
local realCache = { t = 0, v = nil }
local function realCoins()
	local now = os.clock()
	if now - realCache.t < 0.3 then return realCache.v end
	realCache.t = now
	local v
	local pg = lp:FindFirstChild("PlayerGui")
	local main = pg and pg:FindFirstChild("MainGUI")
	local gg = main and main:FindFirstChild("Game")
	local bags = gg and gg:FindFirstChild("CoinBags")
	local container = bags and bags:FindFirstChild("Container")
	if container then
		for _, f in ipairs(container:GetChildren()) do
			if f:IsA("Frame") and f.Visible then
				local cf = f:FindFirstChild("CurrencyFrame")
				local icon = cf and cf:FindFirstChild("Icon")
				local lbl = icon and icon:FindFirstChild("Coins")
				if lbl and lbl:IsA("TextLabel") then
					v = tonumber(string.match(lbl.Text, "%d+"))
					if v then break end
				end
			end
		end
	end
	realCache.v = v
	return v
end

local function resetRound()
	done, strikes, skip = {}, {}, {}
	AI.queue, AI.target = {}, nil
	failMap = {}
	murdTrack.pos, murdTrack.vel = nil, Vector3.zero
	collected = 0
	roundOver = false
	roundStart = os.clock()
	sticky, lostSince = nil, nil
	murdCache.t = 0
	murdCache.p, murdCache.r = nil, nil
end

task.spawn(function()
	local ok, remote = pcall(function()
		return ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Gameplay"):WaitForChild("CoinsStarted", 15)
	end)
	if ok and remote then
		remote.OnClientEvent:Connect(function()
			resetRound()
			if kDebug then print("[bot] CoinsStarted: progress reset") end
		end)
	end
end)

local function getContainer()
	for _, m in ipairs(workspace:GetChildren()) do
		local c = m:FindFirstChild(kContainerName)
		if c then return c end
	end
end

-- the game marks picked coins with attributes; the instance can stay in the container
local function coinAlive(c)
	return c.Parent ~= nil and not c:GetAttribute("Collected") and not c:GetAttribute("Delete")
end

-- force the pickup the way the hub autofarm does: fire touch on TouchTransmitter parts
local function fireTouch(coin)
	if type(firetouchinterest) ~= "function" then return end
	local _, _, r = me()
	if not r then return end
	local list, seen = {}, {}
	local function add(p)
		if p and not seen[p] and p:IsA("BasePart") and p:FindFirstChildOfClass("TouchTransmitter") then
			seen[p] = true
			list[#list + 1] = p
		end
	end
	add(coin)
	for _, v in ipairs(coin:GetChildren()) do add(v) end
	local par = coin.Parent
	if par then
		if par:IsA("BasePart") then add(par) end
		for _, v in ipairs(par:GetChildren()) do add(v) end
	end
	if #list == 0 then list[1] = coin end
	for _, p in ipairs(list) do
		pcall(firetouchinterest, r, p, 0)
		pcall(firetouchinterest, r, p, 1)
	end
end

-- event-driven coin tracking: containers are scanned ONCE, then kept in sync by
-- DescendantAdded/Removing. Repeated GetDescendants() scans were the periodic freezes.
local coinSet, nodeSet, coinArr = {}, {}, {}
local coinSetCont, coinDirty = nil, true
local coinConns = {}

local function noteNode(o)
	local isServer = o.Name == kCoinName and o:IsA("BasePart")
	if isServer or ((o:IsA("BasePart") or o:IsA("Model")) and string.find(string.lower(o.Name), "coin", 1, true)) then
		nodeSet[o] = true
		if isServer then
			coinSet[o] = true
			coinDirty = true
		end
	end
end

local function trackCoins(cont)
	if coinSetCont == cont then return end
	for _, cn in ipairs(coinConns) do cn:Disconnect() end
	coinConns = {}
	coinSetCont, coinSet, nodeSet, coinDirty = cont, {}, {}, true
	for _, o in ipairs(cont:GetDescendants()) do noteNode(o) end
	coinConns[1] = cont.DescendantAdded:Connect(noteNode)
	coinConns[2] = cont.DescendantRemoving:Connect(function(o)
		nodeSet[o] = nil
		if coinSet[o] then
			coinSet[o] = nil
			coinDirty = true
		end
	end)
end

-- all server coin parts (Coin_Server) at any depth; array is rebuilt only when it changed
local function getCoins(cont)
	trackCoins(cont)
	if coinDirty then
		coinArr = {}
		for c in pairs(coinSet) do coinArr[#coinArr + 1] = c end
		coinDirty = false
	end
	return coinArr
end

local coinHLs = {}
local function clearCoinHL()
	for _, h in pairs(coinHLs) do
		if h and h.Parent then pcall(function() h:Destroy() end) end
	end
	coinHLs = {}
end

-- green glow on the nearest live coins. Visual coin parts get the highlight when the map has
-- them (the paired server marker decides if the coin is still there); pairing is cached per coin.
local refOf = setmetatable({}, { __mode = "k" })
local function coinRef(c)
	local ref = refOf[c]
	if ref then return ref end
	ref = c
	if c.Name ~= kCoinName then
		local par = c.Parent
		if par and par.Name == kCoinName then
			ref = par
		else
			for _, o in ipairs(par and par:GetChildren() or {}) do
				if o ~= c and o.Name == kCoinName then
					ref = o
					break
				end
			end
		end
	end
	refOf[c] = ref
	return ref
end

local function refreshCoinHL(cont, myPos)
	trackCoins(cont)
	local hasVisual = false
	for c in pairs(nodeSet) do
		if c.Name ~= kCoinName then
			hasVisual = true
			break
		end
	end

	local want = {}
	for c in pairs(nodeSet) do
		if c.Parent and not (hasVisual and c.Name == kCoinName) then
			local ref = coinRef(c)
			if coinAlive(ref) and not done[ref] then
				local pos = c:IsA("BasePart") and c.Position or c:GetPivot().Position
				want[#want + 1] = { c = c, d = (pos - myPos).Magnitude }
			end
		end
	end
	table.sort(want, function(a, b) return a.d < b.d end)

	local keep = {}
	for k = 1, math.min(#want, kHLMax) do keep[want[k].c] = true end

	for c, h in pairs(coinHLs) do
		if not keep[c] then
			coinHLs[c] = nil
			if h and h.Parent then pcall(function() h:Destroy() end) end
		end
	end

	local created = 0
	for k = 1, math.min(#want, kHLMax) do
		local c = want[k].c
		local h = coinHLs[c]
		if not h or not h.Parent then
			if created >= kHLPerTick then break end
			created += 1
			if h then pcall(function() h:Destroy() end) end
			h = Instance.new("Highlight")
			h.Name = "mm2bot_coinhl"
			h.FillColor = Color3.fromRGB(60, 255, 120)
			h.OutlineColor = Color3.fromRGB(255, 255, 255)
			h.FillTransparency = 0.25
			h.OutlineTransparency = 0
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.Parent = c
			coinHLs[c] = h
		end
	end
end

local function computePath(from, to)
	for _, rad in ipairs({ kAgentRadius, 1 }) do
		local path = PathfindingService:CreatePath({ AgentRadius = rad, AgentHeight = 5, AgentCanJump = true })
		local ok = pcall(function() path:ComputeAsync(from, to) end)
		if ok and path.Status == Enum.PathStatus.Success then
			return path:GetWaypoints()
		end
	end
end

-- true when I can walk from a to b in a straight line: floor height is probed at
-- both ends, three horizontal rays at 1 / 2 / 3 studs ABOVE THE FLOOR find nothing
-- solid on the way (walls, railings, furniture), and there is still floor under
-- the middle of the segment (no pits or broken floors)
local function clearWalk(a, b)
	local d = flat(b - a).Magnitude
	if d < 0.1 then return true end
	if d > kMaxDirect then return false end
	local ga = workspace:Raycast(a + Vector3.new(0, 3, 0), Vector3.new(0, -10, 0), rp)
	local gb = workspace:Raycast(b + Vector3.new(0, 3, 0), Vector3.new(0, -10, 0), rp)
	if not ga or not gb then return false end
	local ya, yb = ga.Position.Y, gb.Position.Y
	if math.abs(ya - yb) > 6 then return false end -- different floors -> let pathfinding do it
	local ax, az, bx, bz = a.X, a.Z, b.X, b.Z
	for _, h in ipairs({ 1, 2, 3 }) do
		local o = Vector3.new(ax, ya + h, az)
		if workspace:Raycast(o, Vector3.new(bx - ax, yb - ya, bz - az), rp) then return false end
	end
	for i = 1, 3 do
		local t = i * 0.25
		local p = Vector3.new(ax + (bx - ax) * t, ya + (yb - ya) * t, az + (bz - az) * t)
		local g = workspace:Raycast(p + Vector3.new(0, 3, 0), Vector3.new(0, -10, 0), rp)
		if not g or math.abs(g.Position.Y - p.Y) > 3.5 then return false end
	end
	return true
end

local function pathLen(from, wps)
	local len, prev = 0, from
	for _, wp in ipairs(wps) do
		len += (wp.Position - prev).Magnitude
		prev = wp.Position
	end
	return len
end

-- remaining route length from `from` through pts[i..]
local function routeLeft(from, pts, i)
	local len, prev = 0, from
	for k = i, #pts do
		len += (pts[k] - prev).Magnitude
		prev = pts[k]
	end
	return len
end

function AI.say(text)
	if AI.label and AI.mode == "model" then AI.label.Text = "AI: " .. text end
	if kDebug then print("[bot] ai: " .. text) end
end

local function usable(c)
	return not done[c] and not (skip[c] and skip[c] > os.clock()) and coinAlive(c)
end

-- next coin from the model's plan that is still there and not far behind me
function AI.pop(myPos)
	while #AI.queue > 0 do
		local c = table.remove(AI.queue, 1)
		if usable(c) and flat(c.Position - myPos).Magnitude <= AI.maxDist then return c end
	end
end

-- async: never blocks walking or fleeing
function AI.ask(cont, myPos)
	if AI.busy or os.clock() < AI.wait then return end
	local send = request or http_request or (syn and syn.request)
	if not send then AI.say("no http") AI.wait = math.huge return end

	local list = {}
	for _, c in ipairs(getCoins(cont)) do
		if usable(c) then
			list[#list + 1] = { c = c, d = (c.Position - myPos).Magnitude }
		end
	end
	if #list < 2 then return end
	table.sort(list, function(a, b) return a.d < b.d end)
	while #list > AI.cands do table.remove(list) end

	local lines, mp = {}, murdTrack.pos
	for i, e in ipairs(list) do
		local rel = e.c.Position - myPos
		lines[i] = string.format("%d: x=%.0f y=%.0f z=%.0f", i, rel.X, rel.Y, rel.Z)
	end
	if mp then
		local rel = mp - myPos
		lines[#lines + 1] = string.format("murderer: x=%.0f y=%.0f z=%.0f", rel.X, rel.Y, rel.Z)
	end

	AI.busy, AI.wait = true, os.clock() + AI.every
	task.spawn(function()
		local ok, err = pcall(function()
			local res = send({
				Url = AI.url,
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json",
					["Authorization"] = "Bearer " .. AI.key,
				},
				Body = AI.http:JSONEncode({
					model = AI.model,
					max_tokens = 1500,
					thinking = { type = "disabled" },
					messages = {
						{ role = "system", content = "You plan a coin collecting route. I am at 0,0,0, y is height. "
							.. "Order up to 6 coins for the shortest route, take clusters first, stay away from "
							.. "the murderer. Reply only with coin numbers separated by spaces." },
						{ role = "user", content = table.concat(lines, "\n") },
					},
				}),
			})
			assert(res.StatusCode == 200, "http " .. tostring(res.StatusCode))
			local data = AI.http:JSONDecode(res.Body)
			local choice = data.choices and data.choices[1]
			local text = choice and choice.message and choice.message.content
			assert(type(text) == "string" and text ~= "", "empty reply")
			local plan, used = {}, {}
			for n in string.gmatch(text, "%d+") do
				local e = list[tonumber(n)]
				if e and not used[e.c] then
					used[e.c] = true
					plan[#plan + 1] = e.c
				end
			end
			assert(#plan > 0, "bad reply")
			AI.queue = plan
			AI.say("plan " .. #plan)
		end)
		if not ok then
			local msg = tostring(err):gsub("^.-:%d+: ", "")
			AI.wait = os.clock() + (msg == "http 0" and AI.every or AI.backoff)
			AI.say(msg:sub(1, 40))
		end
		AI.busy = false
	end)
end

-- instant planner: nearest-neighbour order over the closest coins, then 2-opt to remove
-- the back-and-forth. Returns the first coin of that route. Replanned on every pick.
function AI.route(cont, myPos)
	local mp = murdAhead(kPredictSec, nil)
	local list = {}
	for _, c in ipairs(getCoins(cont)) do
		if usable(c) and not (mp and flat(c.Position - mp).Magnitude < kFleeRadius + kFleeHyst) then
			local rel = c.Position - myPos
			list[#list + 1] = { c = c, d = flat(rel).Magnitude + math.abs(rel.Y) * 3 }
		end
	end
	if #list == 0 then return nil end
	table.sort(list, function(a, b) return a.d < b.d end)
	while #list > AI.cands do table.remove(list) end

	refreshFilter(cont)
	local first = {} -- cost from me: walls and remembered failures count here
	for _, e in ipairs(list) do
		local pos = e.c.Position
		local d = e.d
		if not clearWalk(myPos, pos) then d = d * 1.6 end
		first[e] = d + failNear(pos) * kWFail
	end
	local function cost(a, b)
		if not b then return 0 end
		if not a then return first[b] end
		local rel = b.c.Position - a.c.Position
		return flat(rel).Magnitude + math.abs(rel.Y) * 3
	end

	local order, last = {}, nil
	while #list > 0 do
		local bi = 1
		for i = 2, #list do
			if cost(last, list[i]) < cost(last, list[bi]) then bi = i end
		end
		last = table.remove(list, bi)
		order[#order + 1] = last
	end

	for _ = 1, 8 do
		local changed = false
		for i = 1, #order - 1 do
			for j = i + 1, #order do
				local a, b, c, d = order[i - 1], order[i], order[j], order[j + 1]
				local delta = cost(a, c) + (d and cost(b, d) or 0) - cost(a, b) - cost(c, d)
				if delta < -0.01 then
					local x, y = i, j
					while x < y do
						order[x], order[y] = order[y], order[x]
						x += 1
						y -= 1
					end
					changed = true
				end
			end
		end
		if not changed then break end
	end
	return order[1].c
end

-- NEAREST coin by real walking cost. 3D distance lies in buildings: a coin 6 studs up
-- (other floor) beats a coin 10 studs away on my floor, and then I run up the stairs.
-- 1) shortlist by flat distance + height penalty  2) cost = straight walk if the way is
-- clear on my floor, else the real pathfinding length  3) cheapest wins.
-- Murderer safety is handled ONLY by flee.
local function pickCoin(cont, myPos)
	AI.target = nil
	if AI.mode ~= "off" then
		local planned
		if AI.mode == "route" then
			planned = AI.route(cont, myPos)
		else
			planned = AI.pop(myPos)
			if not planned then AI.ask(cont, myPos) end -- old picker below farms meanwhile
		end
		if planned then
			AI.target = planned
			refreshFilter(cont)
			return planned
		end
	end
	local now = os.clock()
	local cands = {}
	for _, c in ipairs(getCoins(cont)) do
		if not done[c] and not (skip[c] and skip[c] > now) and coinAlive(c) then
			local d = flat(c.Position - myPos).Magnitude
			local dy = math.abs(c.Position.Y - myPos.Y)
			cands[#cands + 1] = { c = c, est = d + dy * 3 + rng:NextNumber(0, 1) }
		end
	end
	if #cands == 0 then return nil end
	table.sort(cands, function(a, b) return a.est < b.est end)

	refreshFilter(cont)
	local _, _, myR = me()
	local vel = myR and flat(myR.AssemblyLinearVelocity) or Vector3.zero
	local heading = vel.Magnitude > 2 and vel.Unit or nil
	local mp = kBrain and murdAhead(kPredictSec, nil) or nil

	local best, bestScore
	local budget = kPathChecks
	for k = 1, math.min(#cands, kShortlist) do
		local c = cands[k].c
		local cost
		if math.abs(c.Position.Y - myPos.Y) < kSameLevel and clearWalk(myPos, c.Position) then
			cost = flat(c.Position - myPos).Magnitude
		elseif budget > 0 then
			budget -= 1
			local wps = computePath(myPos, c.Position)
			cost = wps and pathLen(myPos, wps) or math.huge
		else
			cost = cands[k].est * 2 -- no budget left: pessimistic guess
		end

		-- utility score, LOWER wins: walking cost minus cluster/momentum bonuses plus danger/failure/dead-end penalties
		local score = cost * kWCost
		if kBrain then
			local cp = c.Position
			local near, nextD = 0, math.huge
			for _, o in ipairs(cands) do
				if o.c ~= c then
					local d = flat(o.c.Position - cp).Magnitude
					if d < kClusterR then near += 1 end
					if d < nextD then nextD = d end
				end
			end
			score -= near * kWCluster
			if nextD < math.huge then score += nextD * kWLook end
			score += failNear(cp) * kWFail
			if heading then
				local to = flat(cp - myPos)
				if to.Magnitude > 1 then score -= heading:Dot(to.Unit) * kWMomentum end
			end
			if mp then
				score += math.max(0, 1 - flat(cp - mp).Magnitude / kDangerR) * kWDanger
				if segDist(myPos, cp, mp) < kPathDanger then score += kWDanger end
			end
		end
		if not bestScore or score < bestScore then best, bestScore = c, score end
	end
	return best or cands[1].c
end

-- while walking: a clearly closer coin on my floor with a free straight line?
local function betterCoin(cont, myPos, cur, remain)
	local now = os.clock()
	local best, bestD
	for _, c in ipairs(getCoins(cont)) do
		if c ~= cur and not done[c] and not (skip[c] and skip[c] > now) and coinAlive(c) then
			local d = flat(c.Position - myPos).Magnitude
			if d < kRetargetMax and d < remain * kRetargetRatio
				and math.abs(c.Position.Y - myPos.Y) < kSameLevel
				and (not bestD or d < bestD) and clearWalk(myPos, c.Position) then
				best, bestD = c, d
			end
		end
	end
	return best
end

-- string-pulling: drop every waypoint I can skip by walking a straight line
-- instead. Jump waypoints are hard points: they are visited, never smoothed past.
local function smoothPts(from, pts, acts)
	local out, outA = {}, {}
	local cur = from
	local i = 1
	while i <= #pts do
		local j = i
		for k = i, #pts do
			if not clearWalk(cur, pts[k]) then break end
			j = k
			if acts[k] == Enum.PathWaypointAction.Jump then break end
		end
		out[#out + 1] = pts[j]
		outA[#outA + 1] = acts[j]
		cur = pts[j]
		i = j + 1
	end
	return out, outA
end

-- flee: pick a ground point around me that is clear of walls, farther from the murderer,
-- and not behind him. Falls back to pathfinding toward the coin farthest from him.
local probeDirs = { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }

local function groundAt(pos)
	local g = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -14, 0), rp)
	return g and g.Position
end

local function wallPenalty(p)
	local o = p + Vector3.new(0, 2.5, 0)
	local pen = 0
	for _, d in ipairs(probeDirs) do
		local h = workspace:Raycast(o, d * kWallProbe, rp)
		if h then pen += (kWallProbe - h.Distance) end
	end
	return pen
end

local function fleeStep(mr, cont)
	local _, hum, r = me()
	if not hum then return end
	refreshFilter(cont)
	local my, mpos = r.Position, murdAhead(0.5, mr.Position)
	local myD = flat(my - mpos).Magnitude

	local best, bestScore
	for k = 0, 11 do
		local ang = k * (math.pi / 6) -- 30 degree steps
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		for _, dist in ipairs({ 26, 14 }) do
			local g = groundAt(my + dir * dist)
			if g and math.abs(g.Y - my.Y) < 6 then
				-- straight line at waist height must be free of walls
				local blocked = workspace:Raycast(my + Vector3.new(0, 2, 0), (g + Vector3.new(0, 2, 0)) - (my + Vector3.new(0, 2, 0)), rp)
				if not blocked then
					local gain = flat(g - mpos).Magnitude - myD
					local near = segDist(my, g, mpos)
					if gain > 4 and near > 8 then
						local score = gain + near * 0.5 - wallPenalty(g) * 1.5
						if not bestScore or score > bestScore then
							best, bestScore = g, score
						end
					end
				end
			end
		end
	end

	if best then
		hum:MoveTo(best)
		if rng:NextNumber() < 0.1 then hum.Jump = true end
		task.wait(0.25)
		return
	end

	-- fallback: path toward the coin farthest from the murderer, only if the route avoids him
	local list = {}
	for _, c in ipairs(getCoins(cont)) do list[#list + 1] = c end
	table.sort(list, function(a, b)
		return flat(a.Position - mpos).Magnitude > flat(b.Position - mpos).Magnitude
	end)
	for n = 1, math.min(3, #list) do
		local wps = computePath(my, list[n].Position)
		if wps and #wps > 1 then
			local safe = true
			for i = 1, #wps - 1 do
				if segDist(wps[i].Position, wps[i + 1].Position, mpos) < kPathDanger * 0.6 then
					safe = false
					break
				end
			end
			if safe then
				local wp = wps[math.min(#wps, 3)]
				if wp.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
				hum:MoveTo(wp.Position)
				task.wait(0.25)
				return
			end
		end
	end

	-- cornered: sprint straight away and jump
	local away = flat(my - mpos)
	if away.Magnitude < 0.1 then away = Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)) end
	hum:MoveTo(my + away.Unit * 20)
	hum.Jump = true
	task.wait(0.25)
end

-- jump over low obstacles: something solid at knee height ahead, but free higher up
local function needJump(r, toward)
	local dir = flat(toward - r.Position)
	if dir.Magnitude < 0.5 then return false end
	dir = dir.Unit * 3.5
	local low = workspace:Raycast(r.Position + Vector3.new(0, -1.8, 0), dir, rp)
	if not low then return false end
	local high = workspace:Raycast(r.Position + Vector3.new(0, 3.2, 0), dir, rp)
	return high == nil
end

-- last resort when there is no path / I'm stuck: walk at the coin and hop (ledges, boxes, sofas)
local function hopApproach(coin, iAmMurd)
	local t0, lastJ = os.clock(), 0
	while os.clock() - t0 < kHopSec do
		task.wait(0.05)
		if not enabled or not alive or roundOver then return "off" end
		local _, hum, r = me()
		if not hum then return "off" end
		if not coin.Parent or coin:GetAttribute("Collected") or coin:GetAttribute("Delete") then
			if (r.Position - coin.Position).Magnitude <= kCountDist then
				collected += 1
				done[coin] = true
				return "got"
			end
			return "gone"
		end
		if (r.Position - coin.Position).Magnitude < kReachDist then
			fireTouch(coin)
			done[coin] = true
			collected += 1
			return "got"
		end
		if not iAmMurd then
			local _, mr = getMurd()
			if mr and (mr.Position - r.Position).Magnitude < kFleeRadius then return "flee" end
		end
		hum:MoveTo(coin.Position)
		if os.clock() - lastJ > 0.45 then
			lastJ = os.clock()
			hum.Jump = true
		end
	end
	return "stuck"
end

-- stand on the coin and wait for the server to remove it. Counts only a coin that really vanished.
-- returns: "got" | "gone" | "flee" | "stuck" | "nopath" | "retarget" | "off"
local function walkTo(coin, iAmMurd, cont)
	local _, hum, r = me()
	if not hum then return "off" end
	local lastFire = 0
	local retries = 0
	local lastRetarget = os.clock()
	local lastJumpChk = 0

	refreshFilter(cont)
	local function buildPts(from)
		-- straight shot: nothing between me and the coin -> walk there, no pathfinding
		local delta0 = coin.Position - from
		if flat(delta0).Magnitude <= kMaxDirect and clearWalk(from, coin.Position) then
			return { coin.Position }, { Enum.PathWaypointAction.Walk }
		end
		local wps = computePath(from, coin.Position)
		if not wps then return nil end
		local p, a = {}, {}
		for i, wp in ipairs(wps) do
			p[i], a[i] = wp.Position, wp.Action
		end
		local sp, sa = smoothPts(from, p, a)
		if #sp > 1 and (sp[1] - from).Magnitude < 3 then
			table.remove(sp, 1)
			table.remove(sa, 1)
		end
		return sp, sa
	end

	local pts, acts = buildPts(r.Position)
	if not pts then return hopApproach(coin, iAmMurd) end
	trace = { pts = pts, idx = 1 }

	local i = 1
	while i <= #pts do
		local pos, act = pts[i], acts[i]
		trace.idx = i
		if act == Enum.PathWaypointAction.Jump then hum.Jump = true end
		hum:MoveTo(pos)

		local lastPos, lastT = r.Position, os.clock()
		local repath = false
		while true do
			task.wait(0.05)
			if not enabled or not alive or roundOver then return "off" end
			local _, h2, r2 = me()
			if not h2 then return "off" end
			hum, r = h2, r2

			if not coin.Parent or coin:GetAttribute("Collected") or coin:GetAttribute("Delete") then
				if (r.Position - coin.Position).Magnitude <= kCountDist then
					collected += 1
					done[coin] = true
					return "got"
				end
				return "gone"
			end

			local lastDist = (r.Position - coin.Position).Magnitude
			if lastDist < 6 and os.clock() - lastFire > 0.25 then
				lastFire = os.clock()
				fireTouch(coin)
			end
			if lastDist < kReachDist then
				fireTouch(coin)
				done[coin] = true
				collected += 1
				return "got"
			end

			if not iAmMurd then
				local _, mr = getMurd()
				if mr and (mr.Position - r.Position).Magnitude < kFleeRadius then return "flee" end
			end

			-- a clearly closer coin appeared next to me: drop this route and take it
			if os.clock() - lastRetarget > 0.5 then
				lastRetarget = os.clock()
				if coin ~= AI.target and betterCoin(cont, r.Position, coin, routeLeft(r.Position, pts, i)) then
					if kDebug then print("[bot] retarget: closer coin") end
					return "retarget"
				end
			end

			-- jump when the next waypoint sits above me (stairs, ledges, sofas)
			if flat(r.Position - pos).Magnitude < 6 and (pos.Y - r.Position.Y > 1.5 or act == Enum.PathWaypointAction.Jump) then
				hum.Jump = true
			end

			-- obstacle ahead / coin sits above me: jump
			if kJump and os.clock() - lastJumpChk > 0.15 then
				lastJumpChk = os.clock()
				if needJump(r, pos) then
					hum.Jump = true
				elseif coin.Position.Y - r.Position.Y > 2.2 and flat(r.Position - coin.Position).Magnitude < 7 then
					hum.Jump = true
				end
			end

			if flat(r.Position - pos).Magnitude < 2.5 then break end

			if os.clock() - lastT > kStuckSec then
				if (r.Position - lastPos).Magnitude < 0.5 then
					retries += 1
					if retries > 3 then return hopApproach(coin, iAmMurd) end
					hum.Jump = true
					task.wait(0.1)
					local side = Vector3.new(-(pos.Z - r.Position.Z), 0, pos.X - r.Position.X)
					if side.Magnitude > 0.1 then
						hum:MoveTo(r.Position + side.Unit * 3)
						task.wait(0.25)
					end
					local np, na = buildPts(r.Position)
					if np and #np > 0 then
						pts, acts = np, na
						trace = { pts = pts, idx = 1 }
						repath = true
						break
					end
					lastPos, lastT = r.Position, os.clock()
				else
					lastPos, lastT = r.Position, os.clock()
				end
			end
		end
		if repath then
			i = 1 -- pts were rebuilt by the stuck handler
		elseif i < #pts then
			-- corner cut: re-smooth the remaining waypoints from where I stand now
			local tail, tailA = {}, {}
			for k = i + 1, #pts do
				tail[#tail + 1] = pts[k]
				tailA[#tailA + 1] = acts[k]
			end
			local sp, sa = smoothPts(r.Position, tail, tailA)
			pts, acts = sp, sa
			trace.pts, trace.idx = pts, 1
			i = 1
		else
			i += 1
		end
	end

	-- last waypoint reached: count if standing on it, else strike out unreachable coins
	if coin.Parent and not coin:GetAttribute("Collected") then
		local _, _, r2 = me()
		if r2 and (r2.Position - coin.Position).Magnitude < kReachDist + 1 then
			fireTouch(coin)
			done[coin] = true
			collected += 1
			return "got"
		end
		strikes[coin] = (strikes[coin] or 0) + 1
		if strikes[coin] >= 2 then done[coin] = true end
	end
	return "got"
end

-- UI: small draggable pill (tap = toggle, drag = move)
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
root.Size = UDim2.fromOffset(112, 30)
root.Position = UDim2.fromOffset(10, 120)
root.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
root.BackgroundTransparency = 0.1
root.Active = true
root.Parent = gui
corner(root, 15)

local scale = Instance.new("UIScale")
scale.Scale = 0
scale.Parent = root

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Color = Color3.new(1, 1, 1)
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = root

local grad = Instance.new("UIGradient")
grad.Parent = stroke

local halo = Instance.new("Frame")
halo.AnchorPoint = Vector2.new(0.5, 0.5)
halo.Position = UDim2.fromOffset(16, 15)
halo.Size = UDim2.fromOffset(9, 9)
halo.BackgroundColor3 = COL_OFF
halo.BackgroundTransparency = 1
halo.Parent = root
corner(halo, 999)

local dot = Instance.new("Frame")
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.Position = UDim2.fromOffset(16, 15)
dot.Size = UDim2.fromOffset(9, 9)
dot.BackgroundColor3 = COL_OFF
dot.Parent = root
corner(dot, 999)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(30, 3)
title.Size = UDim2.fromOffset(78, 13)
title.Font = Enum.Font.GothamBold
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.new(1, 1, 1)
title.Text = "MM2 BOT"
title.Parent = root

local sub = Instance.new("TextLabel")
sub.BackgroundTransparency = 1
sub.Position = UDim2.fromOffset(30, 15)
sub.Size = UDim2.fromOffset(78, 12)
sub.Font = Enum.Font.Gotham
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = COL_OFF
sub.Text = "off"
sub.Parent = root

AI.label = Instance.new("TextButton")
AI.label.Position = UDim2.fromOffset(0, 34)
AI.label.Size = UDim2.fromOffset(180, 22)
AI.label.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
AI.label.Font = Enum.Font.Gotham
AI.label.TextSize = 11
AI.label.TextColor3 = Color3.new(1, 1, 1)
AI.label.Text = "AI: " .. AI.mode
AI.label.Parent = root
corner(AI.label, 11)
AI.label.Activated:Connect(function()
	AI.mode = (AI.mode == "route" and "model") or (AI.mode == "model" and "off") or "route"
	AI.queue, AI.target, AI.wait = {}, nil, 0
	AI.label.Text = "AI: " .. AI.mode
end)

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
	stroke.Thickness = 3.5
	TweenService:Create(stroke, TweenInfo.new(0.4, Enum.EasingStyle.Quint), { Thickness = 2 }):Play()
end

function toggle()
	enabled = not enabled
	trace = nil
	if enabled then
		setStatus("starting")
	else
		setStatus("off")
		if hl then hl:Destroy() hl = nil end
		clearCoinHL()
		local _, hum, r = me()
		if hum then
			hum:MoveTo(r.Position) -- stop walking
			hum.WalkSpeed = 16
		end
	end
	refreshUI()
end

bind(RunService.RenderStepped, function()
	local clk = os.clock()
	grad.Rotation = (clk * (enabled and 140 or 25)) % 360
	if enabled then
		local t = (clk * 1.6) % 1
		local s = 9 + 10 * t
		halo.Size = UDim2.fromOffset(s, s)
		halo.BackgroundTransparency = 0.45 + 0.55 * t
	else
		halo.BackgroundTransparency = 1
	end
end)

-- drag + tap. Position is set directly from the pointer delta; a new press cancels any snap tween.
local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
local snapTween

local function isPointer(i)
	local t = i.UserInputType
	return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
end

root.InputBegan:Connect(function(i)
	if dragging or not isPointer(i) then return end
	if snapTween then snapTween:Cancel() snapTween = nil end
	dragging, dragInput, moved = true, i, false
	dragStart = Vector2.new(i.Position.X, i.Position.Y)
	startPos = Vector2.new(root.AbsolutePosition.X, root.AbsolutePosition.Y)
end)

bind(UIS.InputChanged, function(i)
	if not dragging then return end
	if i ~= dragInput and i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	local d = Vector2.new(i.Position.X, i.Position.Y) - dragStart
	if d.Magnitude > 6 then moved = true end
	if moved then
		local vp = gui.AbsoluteSize
		local sz = root.AbsoluteSize
		local nx = math.clamp(startPos.X + d.X, 0, math.max(0, vp.X - sz.X))
		local ny = math.clamp(startPos.Y + d.Y, 0, math.max(0, vp.Y - sz.Y))
		root.Position = UDim2.fromOffset(nx, ny)
	end
end)

bind(UIS.InputEnded, function(i)
	if not dragging then return end
	if i ~= dragInput and i.UserInputType ~= dragInput.UserInputType then return end
	dragging = false
	if not moved then
		toggle()
	elseif kSnapEdge then
		local vp = gui.AbsoluteSize
		local w = root.AbsoluteSize.X
		local cx = root.AbsolutePosition.X + w / 2
		local tx = (cx < vp.X / 2) and 10 or (vp.X - w - 10)
		snapTween = TweenService:Create(root, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(tx, root.AbsolutePosition.Y),
		})
		snapTween:Play()
	end
end)

bind(UIS.InputBegan, function(i, gp)
	if not gp and i.KeyCode == kToggleKey then toggle() end
end)

TweenService:Create(scale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
refreshUI()

-- main loop
task.spawn(function()
	local lastCont, lastMurd
	local lastHL = 0
	local stopped, fleeing = false, false
	while alive do
		task.wait(0.1)
		if not enabled then continue end

		local char, hum, r = me()
		local cont = getContainer()
		if cont ~= lastCont then
			lastCont = cont
			resetRound() -- new map = new round
			stopped, fleeing = false, false
		end
		if not (char and cont) then
			setStatus("waiting")
			continue
		end

		if roundOver then
			setStatus(string.format("over n=%d", collected))
			hum.WalkSpeed = 16
			trace = nil
			if not stopped then
				hum:MoveTo(r.Position)
				stopped = true
			end
			continue
		end

		local rmp, rmr, rIAm = murdFromRound()
		local iAmMurd = (rIAm == true) or isMurd(lp)
		local mp, mr
		if not iAmMurd then
			if rmp then
				mp, mr = rmp, rmr
			else
				mp, mr = getMurd()
			end
		end
		if mp then
			markMurderer(mp)
		elseif hl then
			hl:Destroy()
			hl = nil
		end
		trackMurd(mr)
		if mp ~= lastMurd then
			lastMurd = mp
			if kDebug and mp then print("[bot] murderer: " .. mp.Name) end
		end

		local nowHL = os.clock()
		if kCoinHighlight and cont and nowHL - lastHL > kHLEvery then
			lastHL = nowHL
			pcall(refreshCoinHL, cont, r.Position)
		end

		local have = realCoins() or collected -- real HUD count when readable (my own counter over-counts)
		local md = mr and (mr.Position - r.Position).Magnitude
		if mr and (md < kFleeRadius or (fleeing and md < kFleeRadius + kFleeHyst)) then
			fleeing = true
			hum.WalkSpeed = kFarmSpeed
			setStatus("dodging")
			trace = nil
			pcall(fleeStep, mr, cont)
		elseif have >= kBagSize or bagsFullGUI() then
			fleeing = false
			hum.WalkSpeed = 16
			setStatus(string.format("bag full n=%d", have))
			trace = nil
			hum:MoveTo(r.Position) -- idle till round ends
		else
			fleeing = false
			local coin = pickCoin(cont, r.Position)
			if not coin then
				-- alive coins exist but all on cooldown: wipe cooldowns and keep moving
				for _, c in ipairs(getCoins(cont)) do
					if coinAlive(c) and not done[c] then
						skip = {}
						coin = pickCoin(cont, r.Position)
						break
					end
				end
			end
			if coin then
				setStatus(string.format(AI.target == coin and "ai %d/%d" or "farming %d/%d", have, kBagSize))
				hum.WalkSpeed = kFarmSpeed
				task.wait(rng:NextNumber(0, 0.1))
				local ok, res = pcall(walkTo, coin, iAmMurd, cont)
				if not ok then
					done[coin] = true
				elseif res == "stuck" then
					noteFail(coin.Position)
					strikes[coin] = (strikes[coin] or 0) + 1
					skip[coin] = os.clock() + 2
					if strikes[coin] >= 2 then done[coin] = true end -- unreachable, skip
				elseif res == "nopath" then
					noteFail(coin.Position)
					skip[coin] = os.clock() + 2
					strikes[coin] = (strikes[coin] or 0) + 1
					if strikes[coin] >= 2 then done[coin] = true end -- truly unreachable this round
				end
				trace = nil
			else
				setStatus("no coins")
				hum.WalkSpeed = 16
				trace = nil
				hum:MoveTo(r.Position)
			end
		end
	end
end)

env.__mm2bot_cleanup = function()
	alive = false
	for _, cn in ipairs(coinConns) do cn:Disconnect() end
	enabled = false
	clearCoinHL()
	for _, c in ipairs(conns) do c:Disconnect() end
	if gui then gui:Destroy() end
	if lineFolder then lineFolder:Destroy() end
	if hl then hl:Destroy() end
	endDot:Destroy()
end
