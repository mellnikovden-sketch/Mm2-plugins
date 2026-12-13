--[[ NoirPatch v3 — zero-wire refresh layer for the Blade Ball block/parry packet.

     Что делает:
       - сам хукает __namecall у game и смотрит все FireServer/InvokeServer
       - первый пакет на 9 аргументов с payload 'd..;c..;{..}' запоминает как шаблон
       - любой пакет, у которого arg[4] отстал от живого времени больше чем k.StaleMs,
         считает реплеем и пересобирает: counter, время, payload, CFrame, карту позиций
       - подтверждение сервера слушает сам (Remotes.ParrySuccessAll)

     Запуск (после основного скрипта, порядок не важен — можно и до):
       loadstring(readfile('NoirPatch.lua'))()
     или просто вставить целиком в конец файла.

     Диагностика:
       NoirPatch.check()          -- отчёт в стиле Parry Check
       NoirPatch.traceChain(fn)   -- BFS по апвэлью, ищет родной драйвер
       NoirPatch.send(remote)     -- ручная отправка свежего пакета
]]

local NoirPatch = {}

do
	local Players = game:GetService("Players")
	local Workspace = game:GetService("Workspace")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer

	local k = {
		LogPrefix      = "[Parry Patch]",
		Divisor        = 0.5,   -- d0.500 в захвате; не accuracy и не divisor из конфига
		TimeScale      = 100,   -- 179709188642 = unix * 100
		CounterStep    = 1,
		StaleMs        = 120,   -- arg[4] старше этого = реплей, пересобираем
		MinIntervalMs  = 90,    -- троттл ручной отправки
		VerifyWindowMs = 400,
		TraceLimit     = 64,
		RebuildPayload = true,
		RebuildKeys    = false, -- true = ключи собираются заново из Workspace.Alive
		TargetAttrs    = { "Target", "TargetId", "Id", "UUID", "UniqueId" },
	}

	local state = {
		template        = nil,
		order           = {},
		remote          = nil,
		lastGameCounter = 0,
		lastSentCounter = 0,
		lastSentAt      = 0,
		sent            = 0,
		confirmed       = 0,
		pending         = 0,
		sending         = false,
		installed       = false,
		success         = nil,
	}

	local function log(tag, fmt, ...)
		local body = select("#", ...) > 0 and string.format(fmt, ...) or fmt
		print(k.LogPrefix .. " " .. tag .. " " .. body)
	end

	------------------------------------------------------------------ encoding
	local function f2(n) return string.format("%.2f", n) end
	local function f3(n) return string.format("%.3f", n) end

	local function encodeCFrame(cf)
		local p, look, up = cf.Position, cf.LookVector, cf.UpVector
		return table.concat({
			f2(p.X), f2(p.Y), f2(p.Z),
			f3(look.X), f3(look.Y), f3(look.Z),
			f3(up.X), f3(up.Y), f3(up.Z),
		}, ",")
	end

	local function encodeEntry(key, pos)
		return "s" .. #key .. ":" .. key .. "=v" .. f2(pos.X) .. "," .. f2(pos.Y) .. "," .. f2(pos.Z)
	end

	local function buildPayload(divisor, cf, order, positions)
		local out = {}
		for _, key in ipairs(order) do
			local pos = positions[key]
			if pos then out[#out + 1] = encodeEntry(key, pos) end
		end
		return "d" .. f3(divisor) .. ";c" .. encodeCFrame(cf) .. ";{" .. table.concat(out, ",") .. "}"
	end

	local function parsePayload(s)
		if type(s) ~= "string" then return nil, {}, {} end
		local divisor = tonumber(s:match("^d([%%-%d%.]+);"))
		local order, pos = {}, {}
		for key, x, y, z in s:gmatch("s%d+:([^=]+)=v([%%-%d%.]+),([%%-%d%.]+),([%%-%d%.]+)") do
			order[#order + 1] = key
			pos[key] = Vector3.new(tonumber(x), tonumber(y), tonumber(z))
		end
		return divisor, order, pos
	end

	local function looksLikePacket(args, n)
		return n == 9
			and type(args[3]) == "string"
			and args[3]:sub(1, 1) == "d"
			and args[3]:find(";c", 1, true) ~= nil
			and type(args[4]) == "number"
	end

	--------------------------------------------------------------------- state
	local function aliveFolder()
		return Workspace:FindFirstChild("Alive")
	end

	local function nodePosition(node)
		if not node then return nil end
		local part = node.PrimaryPart
			or node:FindFirstChild("HumanoidRootPart")
			or node:FindFirstChildWhichIsA("BasePart")
		return part and part.Position or nil
	end

	local function selfCFrame()
		local char = LocalPlayer and LocalPlayer.Character
		local part = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
		if part then return part.CFrame end
		local folder = aliveFolder()
		local node = folder and LocalPlayer and folder:FindFirstChild(LocalPlayer.Name)
		if node then
			local p = node.PrimaryPart or node:FindFirstChildWhichIsA("BasePart")
			if p then return p.CFrame end
		end
		return nil
	end

	local function scan()
		local byName, byUuid = {}, {}
		local folder = aliveFolder()
		if not folder then return byName, byUuid end
		for _, d in ipairs(folder:GetDescendants()) do
			if byName[d.Name] == nil then byName[d.Name] = d end
			for _, attr in ipairs(k.TargetAttrs) do
				local v = d:GetAttribute(attr)
				if type(v) == "string" and byUuid[v] == nil then byUuid[v] = d end
			end
		end
		return byName, byUuid
	end

	local function collectPositions(byName, byUuid)
		local order, positions = {}, {}

		if k.RebuildKeys then
			local folder = aliveFolder()
			for _, node in ipairs(folder and folder:GetChildren() or {}) do
				local key
				for _, attr in ipairs(k.TargetAttrs) do
					local v = node:GetAttribute(attr)
					if type(v) == "string" then key = "Target<" .. v .. ">" break end
				end
				key = key or node.Name
				local pos = nodePosition(node)
				if pos then order[#order + 1] = key; positions[key] = pos end
			end
			table.sort(order)
			return order, positions
		end

		for _, key in ipairs(state.order) do
			local uuid = key:match("^Target<(.+)>$")
			local pos = uuid and nodePosition(byUuid[uuid]) or nodePosition(byName[key])
			if pos then
				order[#order + 1] = key
				positions[key] = pos
			end
		end
		return order, positions
	end

	----------------------------------------------------------------------- api
	function NoirPatch.observe(args)
		if type(args) == "table" and type(args[1]) == "number" and not state.sending then
			if args[1] > state.lastGameCounter then state.lastGameCounter = args[1] end
		end
	end

	function NoirPatch.capture(args, quiet)
		if type(args) ~= "table" or #args < 9 then return false end
		state.template = table.clone(args)
		local divisor, order = parsePayload(args[3])
		state.order = order
		if type(args[1]) == "number" then
			state.lastGameCounter = math.max(state.lastGameCounter, args[1])
			state.lastSentCounter = math.max(state.lastSentCounter, args[1])
		end
		if not quiet then
			log("[OK]", "template argc=%d payload=len%d divisor=%s keys=%d nonce=%s",
				#args, type(args[3]) == "string" and #args[3] or 0, tostring(divisor), #order,
				type(args[2]) == "string" and ("len" .. #args[2]) or type(args[2]))
		end
		return true
	end

	function NoirPatch.refresh(base)
		base = base or state.template
		if not base then return nil, "template не захвачен" end

		local cf = selfCFrame()
		if not cf then return nil, "нет своей CFrame" end

		local byName, byUuid = scan()
		local order, positions = collectPositions(byName, byUuid)
		local resolved = 0
		for _ in pairs(positions) do resolved = resolved + 1 end

		local counter = math.max(state.lastGameCounter, state.lastSentCounter) + k.CounterStep
		local stamp = math.floor(workspace:GetServerTimeNow() * k.TimeScale)

		local args = table.clone(base)
		args[1] = counter
		args[4] = stamp
		args[5] = k.Divisor
		args[6] = cf
		if k.RebuildPayload then
			args[3] = buildPayload(k.Divisor, cf, order, positions)
		end
		local map = {}
		for key, pos in pairs(positions) do map[key] = pos end
		args[7] = map

		return args, nil, { counter = counter, stamp = stamp, resolved = resolved, total = #state.order }
	end

	function NoirPatch.send(remote)
		remote = remote or state.remote
		local now = os.clock()
		if (now - state.lastSentAt) * 1000 < k.MinIntervalMs then return false, "throttled" end

		local fire = remote and (remote.FireServer or remote.fireServer)
		if type(fire) ~= "function" then return false, "remote без FireServer" end

		local args, err, info = NoirPatch.refresh(state.template)
		if not args then return false, err end

		state.lastSentAt = now
		state.lastSentCounter = info.counter
		state.pending = state.pending + 1
		state.sending = true
		local ok, serr = pcall(fire, remote, table.unpack(args))
		state.sending = false
		if not ok then
			log("[FAIL]", "FireServer: %s", tostring(serr))
			return false, tostring(serr)
		end
		state.sent = state.sent + 1
		log("[..]", "sent counter=%d stamp=%d pos=%d/%d payload=len%d",
			info.counter, info.stamp, info.resolved, info.total, #args[3])
		return true
	end

	function NoirPatch.bind(successRemote)
		if not successRemote then return false end
		state.success = successRemote
		local ok, conn = pcall(function()
			return successRemote.OnClientEvent:Connect(function()
				state.confirmed = state.confirmed + 1
				state.pending = math.max(0, state.pending - 1)
			end)
		end)
		if not ok then
			log("[FAIL]", "bind: %s", tostring(conn))
			return false
		end
		log("[OK]", "confirm: %s", successRemote:GetFullName())
		return true
	end

	----------------------------------------------------------------- install/hook
	local function findSuccessRemote()
		for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
			if d.Name == "ParrySuccessAll" then return d end
		end
		return nil
	end

	function NoirPatch.install()
		if state.installed then return true end

		local mt = getrawmetatable(game)
		if not mt then
			log("[FAIL]", "install: нет метатейбла game")
			return false
		end

		local old = mt.__namecall
		if type(old) ~= "function" then
			log("[FAIL]", "install: __namecall не функция")
			return false
		end

		local wrap = (typeof(newcclosure) == "function") and newcclosure
			or function(fn) return fn end
		local getMethod = getnamecallmethod or function() return nil end

		local function onNamecall(self, ...)
			local m = getMethod()
			if m ~= "FireServer" and m ~= "InvokeServer" then
				return old(self, ...)
			end

			local n = select("#", ...)
			if n == 9 and not state.sending then
				local a = { ... }
				if looksLikePacket(a, n) then
					state.remote = self
					NoirPatch.observe(a)
					local lag = math.floor(workspace:GetServerTimeNow() * k.TimeScale) - a[4]
					if lag > k.StaleMs then
						if state.template == nil then NoirPatch.capture(a) end
						local fresh, err, info = NoirPatch.refresh(a)
						if fresh then
							log("[..]", "replay lag=%dms -> refresh counter=%d pos=%d/%d",
								lag, info.counter, info.resolved, info.total)
							state.lastSentCounter = math.max(state.lastSentCounter, info.counter)
							state.sending = true
							local res = table.pack(pcall(old, self, table.unpack(fresh)))
							state.sending = false
							if not res[1] then error(res[2], 0) end
							return table.unpack(res, 2, res.n)
						end
						log("[FAIL]", "refresh: %s", tostring(err))
					else
						NoirPatch.capture(a, state.template ~= nil)
					end
				end
			end
			return old(self, ...)
		end

		local hooked = false
		if typeof(hookmetamethod) == "function" then
			hooked = pcall(function()
				hookmetamethod(game, "__namecall", wrap(onNamecall))
			end)
		end

		if not hooked then
			setreadonly(mt, false)
			mt.__namecall = wrap(onNamecall)
			setreadonly(mt, true)
		end

		state.installed = true
		log("[OK]", "__namecall захукан (hookmetamethod=%s)", tostring(hooked))

		local success = findSuccessRemote()
		if success then NoirPatch.bind(success) end
		return true
	end

	------------------------------------------------------------------ diagnose
	function NoirPatch.check()
		log("[..]", "---- run ----")

		if state.template then
			log("[OK]", "template argc=%d", #state.template)
		else
			log("[FAIL]", "template не захвачен — нажми блок в матче")
		end

		if #state.order > 0 then
			log("[OK]", "payload разобран: %d ключей, первый=%s", #state.order, state.order[1])
		else
			log("[FAIL]", "payload не разобрался — формат изменился")
		end

		local args, err, info = NoirPatch.refresh(state.template)
		if not args then
			log("[FAIL]", "refresh: %s", tostring(err))
		else
			log("[..]", "counter: game=%d ours=%d next=%d",
				state.lastGameCounter, state.lastSentCounter, info.counter)
			log("[..]", "stamp: %d (scale=%d)", info.stamp, k.TimeScale)
			log("[OK]", "позиций разрешено %d/%d, payload=len%d", info.resolved, info.total, #args[3])
			log("[..]", "CFrame: %.2f, %.2f, %.2f", args[6].X, args[6].Y, args[6].Z)
		end

		if state.success then
			log("[OK]", "confirm: sent=%d ok=%d", state.sent, state.confirmed)
		else
			log("[FAIL]", "ParrySuccessAll не найден — подтверждения не увидим")
		end
		log("[..]", "hook=%s remote=%s", tostring(state.installed), tostring(state.remote))
	end

	function NoirPatch.traceChain(seed)
		if type(seed) ~= "function" then
			log("[FAIL]", "traceChain: нужна функция из __namecall-хука")
			return
		end
		local gu = getupvalues or function() return {} end
		local seen, queue, visited = {}, { { node = seed, depth = 0 } }, 0
		while #queue > 0 and visited < k.TraceLimit do
			local item = table.remove(queue, 1)
			local node = item.node
			if type(node) == "function" and not seen[node] and item.depth <= 5 then
				seen[node] = true
				visited = visited + 1
				local source, line, name = debug.info(node, "sln")
				local ups, kinds, driver = gu(node), {}, nil
				for i = 1, #ups do
					local v = ups[i]
					kinds[i] = type(v) == "table" and ("table#" .. tostring(#v)) or type(v)
					if type(v) == "table" and (v.FireServer or v.fireServer) and not driver then
						driver = v
					end
				end
				log("[..]", "depth %d  %s:%s  %s  up={%s}",
					item.depth, tostring(source), tostring(line), tostring(name), table.concat(kinds, ","))
				if driver then
					log("[OK]", "driver на depth %d: %s", item.depth, tostring(driver))
				end
				for i = 1, #ups do
					if type(ups[i]) == "function" then
						queue[#queue + 1] = { node = ups[i], depth = item.depth + 1 }
					end
				end
			end
		end
		log("[..]", "обойдено узлов: %d", visited)
	end

	NoirPatch.config = k
end

NoirPatch.install()

return NoirPatch
