--[[ NoirPatch v4 — refresh layer for the Blade Ball block/parry packet.

     v4 отличаатся от v3 по главному: внутри __namecall-хука НЕТ ни одного вызова
     Roblox API. Хук только читает аргументы и отдаёт заранее собранный пакет.
     Всё тяжёлое (GetDescendants, GetServerTimeNow, форматирование) — в Heartbeat.
     На v3 клиент падал именно из-за вызова методов внутри неймколла.

     Запуск:
       loadstring(game:HttpGet('https://noir-phentom.zo.site/NoirPatch.lua'))()

     Выключить на ходу:   NoirPatch.uninstall()
     Отчёт:               NoirPatch.check()
     Ручная отправка:     NoirPatch.send(remote)
]]

local NoirPatch = { version = "v4" }

do
	local Players = game:GetService("Players")
	local Workspace = game:GetService("Workspace")
	local RunService = game:GetService("RunService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer

	local k = {
		LogPrefix      = "[Parry Patch]",
		Divisor        = 0.5,   -- d0.500 в захвате
		TimeScale      = 100,   -- 179709188642 = unix * 100
		CounterStep    = 1,
		FreshInterval  = 0.06,  -- как часто пересобирается готовый пакет (сек)
		StaleMs        = 120,   -- arg[4] старше этого = реплей
		MinIntervalMs  = 90,
		RebuildPayload = true,
		RebuildKeys    = false,
		TargetAttrs    = { "Target", "TargetId", "Id", "UUID", "UniqueId" },
	}

	local state = {
		template        = nil,
		order           = {},
		remote          = nil,
		fresh           = nil,
		stampBase       = 0,
		clockBase       = 0,
		lastBuild       = 0,
		lastGameCounter = 0,
		lastSentCounter = 0,
		lastSentAt      = 0,
		sending         = false,
		installed       = false,
		old             = nil,
		sent            = 0,
		confirmed       = 0,
		success         = nil,
		replays         = 0,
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
		if type(s) ~= "string" then return nil, {} end
		local divisor = tonumber(s:match("^d([%%-%d%.]+);"))
		local order = {}
		for key in s:gmatch("s%d+:([^=]+)=v[%%-%d%.,]+") do
			order[#order + 1] = key
		end
		return divisor, order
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
		return part and part.CFrame or nil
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

	-- вызывается ТОЛЬКО снаружи хука (Heartbeat)
	local function buildFresh()
		local template = state.template
		if not template then return end

		local cf = selfCFrame()
		if not cf then return end

		local byName, byUuid = scan()
		local order, positions = collectPositions(byName, byUuid)

		local counter = math.max(state.lastGameCounter, state.lastSentCounter) + k.CounterStep
		local stamp = math.floor(workspace:GetServerTimeNow() * k.TimeScale)

		local args = table.clone(template)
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

		state.fresh = args
		state.stampBase = stamp
		state.clockBase = os.clock()
		state.lastBuild = state.clockBase
		state.builtCounter = counter
		state.builtPositions = #order
	end

	----------------------------------------------------------------------- api
	function NoirPatch.capture(args)
		if type(args) ~= "table" or #args < 9 then return false end
		state.template = table.clone(args)
		local divisor, order = parsePayload(args[3])
		state.order = order
		if type(args[1]) == "number" then
			state.lastGameCounter = math.max(state.lastGameCounter, args[1])
			state.lastSentCounter = math.max(state.lastSentCounter, args[1])
		end
		log("[OK]", "template argc=%d payload=len%d divisor=%s keys=%d",
			#args, type(args[3]) == "string" and #args[3] or 0, tostring(divisor), #order)
		return true
	end

	function NoirPatch.send(remote)
		remote = remote or state.remote
		local now = os.clock()
		if (now - state.lastSentAt) * 1000 < k.MinIntervalMs then return false, "throttled" end
		local fire = remote and (remote.FireServer or remote.fireServer)
		if type(fire) ~= "function" then return false, "remote без FireServer" end
		if not state.fresh then return false, "пакет ещё не собран" end

		local out = state.fresh
		state.fresh = nil
		state.lastSentAt = now
		state.lastSentCounter = out[1]
		state.sending = true
		local ok, err = pcall(fire, remote, table.unpack(out))
		state.sending = false
		if not ok then
			log("[FAIL]", "FireServer: %s", tostring(err))
			return false, tostring(err)
		end
		state.sent = state.sent + 1
		return true
	end

	function NoirPatch.bind(successRemote)
		if not successRemote then return false end
		state.success = successRemote
		local ok = pcall(function()
			successRemote.OnClientEvent:Connect(function()
				state.confirmed = state.confirmed + 1
			end)
		end)
		log(ok and "[OK]" or "[FAIL]", "confirm: %s", ok and successRemote:GetFullName() or "не подписался")
		return ok
	end

	----------------------------------------------------------------- install/hook
	local getMethod = getnamecallmethod
	local wrap = (typeof(newcclosure) == "function") and newcclosure
		or function(fn) return fn end

	-- ВАЖНО: здесь только Lua. Ни одного вызова Roblox API.
	local function onNamecall(self, ...)
		local old = state.old
		if old == nil then return end

		local m = getMethod()
		if m == "FireServer" or m == "InvokeServer" then
			if select("#", ...) == 9 and not state.sending then
				local a1, _, a3, a4 = ...
				if type(a1) == "number" and type(a4) == "number"
					and type(a3) == "string" and #a3 > 64 and a3:sub(1, 1) == "d" then
					if state.remote == nil or state.remote == self then
						state.remote = self
						if a1 > state.lastGameCounter then state.lastGameCounter = a1 end

						local expected = state.stampBase + (os.clock() - state.clockBase) * k.TimeScale
						if expected - a4 > k.StaleMs and state.fresh ~= nil then
							local out = state.fresh
							state.fresh = nil
							state.replays = state.replays + 1
							state.sending = true
							local res = table.pack(old(self, table.unpack(out)))
							state.sending = false
							return table.unpack(res, 1, res.n)
						end
					end
				end
			end
		end
		return old(self, ...)
	end

	function NoirPatch.uninstall()
		if not state.installed then return false end
		local mt = getrawmetatable(game)
		if mt and state.old then
			pcall(setreadonly, mt, false)
			mt.__namecall = state.old
			pcall(setreadonly, mt, true)
		end
		state.installed = false
		log("[OK]", "хук снят")
		return true
	end

	function NoirPatch.install()
		if state.installed then return true end

		local mt = getrawmetatable(game)
		if not mt then
			log("[FAIL]", "install: нет метатейбла game")
			return false
		end
		if type(mt.__namecall) ~= "function" then
			log("[FAIL]", "install: __namecall не функция")
			return false
		end

		state.old = mt.__namecall
		local wrapped = wrap(onNamecall)
		local hooked = false

		if typeof(hookmetamethod) == "function" then
			hooked = pcall(hookmetamethod, game, "__namecall", wrapped)
		end
		if not hooked then
			hooked = pcall(function()
				setreadonly(mt, false)
				mt.__namecall = wrapped
				setreadonly(mt, true)
			end)
		end
		if not hooked then
			log("[FAIL]", "install: не удалось повесить хук")
			return false
		end

		state.installed = true

		-- тяжёлая часть — тут, вне неймколла
		local ok = pcall(function()
			RunService.Heartbeat:Connect(function()
				if not state.installed then return end
				if os.clock() - state.lastBuild < k.FreshInterval then return end
				pcall(buildFresh)
			end)
		end)

		log("[OK]", "%s загружен, хук=%s, heartbeat=%s", NoirPatch.version, tostring(hooked), tostring(ok))

		task.spawn(function()
			task.wait(0.5)
			for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
				if d.Name == "ParrySuccessAll" then
					NoirPatch.bind(d)
					break
				end
			end
		end)

		return true
	end

	------------------------------------------------------------------ diagnose
	function NoirPatch.check()
		log("[..]", "---- run (%s) ----", NoirPatch.version)

		if state.template then
			log("[OK]", "template argc=%d keys=%d", #state.template, #state.order)
		else
			log("[FAIL]", "template не захвачен — нажми блок в матче")
		end

		if state.fresh then
			log("[OK]", "готовый пакет: counter=%s pos=%s payload=len%d",
				tostring(state.builtCounter), tostring(state.builtPositions), #state.fresh[3])
		else
			log("[..]", "готового пакета нет (нет CFrame / не в матче)")
		end

		log("[..]", "counter: game=%d ours=%d", state.lastGameCounter, state.lastSentCounter)
		log("[..]", "replay перехвачено: %d, sent=%d, confirmed=%d", state.replays, state.sent, state.confirmed)
		log("[..]", "hook=%s remote=%s", tostring(state.installed), tostring(state.remote))
	end

	function NoirPatch.traceChain(seed)
		if type(seed) ~= "function" then
			log("[FAIL]", "traceChain: нужна функция")
			return
		end
		local gu = getupvalues or function() return {} end
		local seen, queue, visited = {}, { { node = seed, depth = 0 } }, 0
		while #queue > 0 and visited < 64 do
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
					if type(v) == "table" and (v.FireServer or v.fireServer) and not driver then driver = v end
				end
				log("[..]", "depth %d  %s:%s  %s  up={%s}",
					item.depth, tostring(source), tostring(line), tostring(name), table.concat(kinds, ","))
				if driver then log("[OK]", "driver на depth %d: %s", item.depth, tostring(driver)) end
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
	NoirPatch.state = state
end

pcall(NoirPatch.install)

return NoirPatch
