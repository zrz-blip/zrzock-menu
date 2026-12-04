local lp = game:GetService("Players").LocalPlayer
local playersSvc = game:GetService("Players")
local httpSvc = game:GetService("HttpService")
local soundSvc = game:GetService("SoundService")
local pGui = lp:WaitForChild("PlayerGui")
local rep = game:GetService("ReplicatedStorage")
local vim = game:GetService("VirtualInputManager")
local uis = game:GetService("UserInputService")
local guiSvc = game:GetService("GuiService")
local runSvc = game:GetService("RunService")
local tweenSvc = game:GetService("TweenService")

local chessFolder = rep:WaitForChild("Chess")
local Engine = require(chessFolder:WaitForChild("Engine"))
local Bot = require(chessFolder:WaitForChild("Bot"))

local brainFile = "zrzock_brain.json"
local brainBackup = "zrzock_brain.bak"
local brain = {xp = 0, level = 1, games = 0, wins = 0, rages = 0, psychos = 0, rivals = {}}

local function tryLoadBrain(path)
	local ok, result = pcall(function()
		if isfile and readfile and isfile(path) then
			local decoded = httpSvc:JSONDecode(readfile(path))
			if type(decoded) == "table" then return decoded end
		end
		return nil
	end)
	if ok and result then return result end
	return nil
end

do
	local loaded = tryLoadBrain(brainFile) or tryLoadBrain(brainBackup)
	if loaded then
		for k, v in pairs(loaded) do brain[k] = v end
	end
end

local function saveBrain()
	pcall(function()
		if writefile then
			if isfile and readfile and isfile(brainFile) then
				pcall(function() writefile(brainBackup, readfile(brainFile)) end)
			end
			writefile(brainFile, httpSvc:JSONEncode(brain))
		end
	end)
end

local function addXp(amount)
	brain.xp = (brain.xp or 0) + amount
	brain.level = math.max(1, math.floor(brain.xp / 100) + 1)
	saveBrain()
end

local hudGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
hudGui.Name = "RoChessGMHUD"
hudGui.ResetOnSpawn = false

local sansTalkSfx = Instance.new("Sound", hudGui)
sansTalkSfx.Name = "SansTalkVoice"
sansTalkSfx.SoundId = "rbxassetid://5417004822"
sansTalkSfx.Volume = 0.45

-- Пул музыки для RAGE (выбирается случайно при каждом новом входе)
local rageMusicPool = {
	"rbxassetid://136014156906267", -- Stardust (original)
	"rbxassetid://81661305811049",   -- MINDLESS SOULLESS SANS THEME
	"rbxassetid://118325539349483",  -- consequences of your actions
	"rbxassetid://95794927794366"    -- actual final save
}

local rageMusic = Instance.new("Sound", soundSvc)
rageMusic.Name = "ZrzockRageMusic"
rageMusic.Looped = true
rageMusic.Volume = 0.55

local psychoMusic = Instance.new("Sound", soundSvc)
psychoMusic.Name = "ZrzockPsychomania"
psychoMusic.SoundId = "rbxassetid://112216561859180"
psychoMusic.Looped = true
psychoMusic.Volume = 0.65

-- tier: 0 = normal, 1 = rage, 2 = psycho
local aiTier = 0
local isRageActive = false
local isPsychoActive = false
local rageReason = "score"
local rageExitCounter = 0
local psychoExitCounter = 0

local PSYCHO_DEPTH = 16
local RAGE_DEPTH = 12
local CLOUD_ENABLED = true
local CLOUD_MIN_INTERVAL = 0.35
local BUG_LOG_FILE = "rochess_bugs.log"
local MAX_BUG_LINES = 300
local aiVsAiRunning = false
local autoTestRunning = false
local sbGeneration = 0
local sbPlyCount = 0
local sbRepetition = {}
local sbHalfmoveClock = 0
local sbBugLines = {}
local sbLastCloudSource = "LOCAL"
local sbDuelMood = {w = 0, b = 0}
local cloudCache = {}
local cloudLastRequest = 0
local reqFunc = (syn and syn.request) or (http and http.request) or http_request or request

local function stopAllBattleMusic()
	pcall(function() if rageMusic.IsPlaying then rageMusic:Stop() end end)
	pcall(function() if psychoMusic.IsPlaying then psychoMusic:Stop() end end)
end

local function pickRandomRageTrack()
	return rageMusicPool[math.random(1, #rageMusicPool)]
end

local function setAiTier(tier, reason)
	tier = math.clamp(tier, 0, 2)
	if aiTier == tier then
		if tier == 1 and reason then rageReason = reason end
		return
	end
	local old = aiTier
	aiTier = tier
	isRageActive = (tier >= 1)
	isPsychoActive = (tier == 2)

	if tier == 0 then
		rageReason = "score"
		rageExitCounter = 0
		psychoExitCounter = 0
		stopAllBattleMusic()
	elseif tier == 1 then
		rageReason = reason or rageReason or "score"
		rageExitCounter = 0
		psychoExitCounter = 0
		pcall(function() if psychoMusic.IsPlaying then psychoMusic:Stop() end end)
		if old == 0 then
			brain.rages = (brain.rages or 0) + 1
			saveBrain()
			-- Выбираем НОВЫЙ случайный трек при каждом входе в rage
			rageMusic.SoundId = pickRandomRageTrack()
			rageMusic.TimePosition = 0
		end
		pcall(function()
			if not rageMusic.IsPlaying then rageMusic:Play() end
		end)
	elseif tier == 2 then
		psychoExitCounter = 0
		if old == 0 then
			brain.rages = (brain.rages or 0) + 1
		end
		brain.psychos = (brain.psychos or 0) + 1
		saveBrain()
		pcall(function() if rageMusic.IsPlaying then rageMusic:Stop() end end)
		pcall(function()
			psychoMusic.TimePosition = 0
			if not psychoMusic.IsPlaying then psychoMusic:Play() end
		end)
	end
end

local function setRageMode(active, reason)
	if active then
		if aiTier == 0 then setAiTier(1, reason) end
	else
		setAiTier(0)
	end
end

local coachBanner = Instance.new("Frame", hudGui)
coachBanner.Name = "AICoachBanner"
coachBanner.Size = UDim2.new(0, 570, 0, 70)
coachBanner.Position = UDim2.new(0.5, -285, 0, 44)
coachBanner.BackgroundColor3 = Color3.fromRGB(14, 17, 23)
coachBanner.BorderColor3 = Color3.fromRGB(0, 230, 130)
coachBanner.BorderSizePixel = 2
coachBanner.ZIndex = 60
Instance.new("UICorner", coachBanner).CornerRadius = UDim.new(0, 10)

local avatarFrame = Instance.new("Frame", coachBanner)
avatarFrame.Size = UDim2.new(0, 54, 0, 54)
avatarFrame.Position = UDim2.new(0, 8, 0, 8)
avatarFrame.BackgroundColor3 = Color3.fromRGB(26, 30, 40)
avatarFrame.BorderSizePixel = 0
avatarFrame.ZIndex = 61
Instance.new("UICorner", avatarFrame).CornerRadius = UDim.new(1, 0)
local avStroke = Instance.new("UIStroke", avatarFrame)
avStroke.Color = Color3.fromRGB(0, 240, 135)
avStroke.Thickness = 2

local vp = Instance.new("ViewportFrame", avatarFrame)
vp.Size = UDim2.new(1, 0, 1, 0)
vp.BackgroundTransparency = 1
vp.ZIndex = 62
Instance.new("UICorner", vp).CornerRadius = UDim.new(1, 0)

local fallbackBadge = Instance.new("TextLabel", avatarFrame)
fallbackBadge.Size = UDim2.new(1, 0, 1, 0)
fallbackBadge.BackgroundTransparency = 1
fallbackBadge.Text = "♚"
fallbackBadge.TextColor3 = Color3.fromRGB(0, 245, 140)
fallbackBadge.Font = Enum.Font.Code
fallbackBadge.TextSize = 26
fallbackBadge.ZIndex = 61

task.spawn(function()
	local okId, uid = pcall(function() return playersSvc:GetUserIdFromNameAsync("zrzock") end)
	if not okId or not uid then
		okId, uid = pcall(function() return playersSvc:GetUserIdFromNameAsync("zrzockspq") end)
	end
	if okId and uid then
		local okModel, rig = pcall(function()
			return playersSvc:CreateHumanoidModelFromUserId(uid)
		end)
		if okModel and rig then
			fallbackBadge.Visible = false
			local wm = Instance.new("WorldModel", vp)
			rig.Parent = wm
			local head = rig:FindFirstChild("Head") or rig:FindFirstChild("HumanoidRootPart")
			if head then
				local cam = Instance.new("Camera", vp)
				vp.CurrentCamera = cam
				cam.CFrame = CFrame.new(head.Position + head.CFrame.LookVector * 2.4 + Vector3.new(0, 0.15, 0), head.Position)
			end
		end
	end
end)

local coachTitle = Instance.new("TextLabel", coachBanner)
coachTitle.Size = UDim2.new(1, -76, 0, 20)
coachTitle.Position = UDim2.new(0, 70, 0, 6)
coachTitle.BackgroundTransparency = 1
coachTitle.TextXAlignment = Enum.TextXAlignment.Left
coachTitle.TextColor3 = Color3.fromRGB(0, 245, 140)
coachTitle.Font = Enum.Font.Code
coachTitle.TextSize = 12
coachTitle.ZIndex = 61
coachTitle.Text = string.format("zrzock [LVL %d] • На связи", brain.level)

local coachDesc = Instance.new("TextLabel", coachBanner)
coachDesc.Size = UDim2.new(1, -76, 0, 38)
coachDesc.Position = UDim2.new(0, 70, 0, 26)
coachDesc.BackgroundTransparency = 1
coachDesc.TextXAlignment = Enum.TextXAlignment.Left
coachDesc.TextWrapped = true
coachDesc.TextColor3 = Color3.fromRGB(232, 240, 236)
coachDesc.Font = Enum.Font.Code
coachDesc.TextSize = 11
coachDesc.ZIndex = 61
coachDesc.Text = "Жду начала партии или вызов 1 на 1 в лобби."

local moodColors = {
	normal = Color3.fromRGB(0, 235, 135),
	hype   = Color3.fromRGB(255, 205, 50),
	danger = Color3.fromRGB(255, 85, 65),
	rage   = Color3.fromRGB(255, 20, 45),
	psycho = Color3.fromRGB(190, 0, 255)
}

task.spawn(function()
	local t = 0
	while true do
		if isPsychoActive and coachBanner and coachBanner.Parent then
			t += 0.06
			local pulse = (math.sin(t * 6) + 1) / 2
			local col = moodColors.psycho:Lerp(moodColors.rage, pulse)
			coachBanner.BorderColor3 = col
			avStroke.Color = col
			coachTitle.TextColor3 = col
		end
		task.wait(0.06)
	end
end)

local typeThread = nil
local function sayLive(titleTxt, bodyTxt, mood)
	local m = isPsychoActive and "psycho" or (isRageActive and "rage" or (mood or "normal"))
	local col = moodColors[m] or moodColors.normal
	if not isPsychoActive then
		coachBanner.BorderColor3 = col
		avStroke.Color = col
		coachTitle.TextColor3 = col
	end
	coachTitle.Text = string.format("zrzock [LVL %d] • %s", brain.level, titleTxt)

	if typeThread then task.cancel(typeThread) end
	typeThread = task.spawn(function()
		coachDesc.Text = ""
		local step = 0
		local basePitch = (m == "psycho") and 0.72 or ((m == "rage") and 0.84 or ((m == "hype") and 1.05 or 0.97))
		local typeSpeed = (m == "psycho") and 0.022 or 0.015
		for i = 1, #bodyTxt do
			local ch = bodyTxt:sub(i, i)
			coachDesc.Text = bodyTxt:sub(1, i)
			if ch ~= " " and ch ~= "." and ch ~= "," then
				step += 1
				if step % 2 == 1 then
					pcall(function()
						sansTalkSfx.PlaybackSpeed = basePitch + (math.random(0, 7) / 100)
						sansTalkSfx:Play()
					end)
				end
			end
			task.wait(typeSpeed)
		end
	end)
end

local panel = Instance.new("Frame", hudGui)
panel.Size = UDim2.new(0, 235, 0, 284)
panel.Position = UDim2.new(0, 20, 0.5, -142)
panel.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
panel.BorderColor3 = Color3.fromRGB(0, 220, 120)
panel.BorderSizePixel = 2
panel.Active, panel.Draggable = true, true

local title = Instance.new("TextLabel", panel)
title.Size = UDim2.new(1, 0, 0, 28)
title.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
title.Text = "ROCHESS GM HUD [RShift]"
title.TextColor3 = Color3.fromRGB(0, 240, 130)
title.Font, title.TextSize = Enum.Font.Code, 13

local modes = {"ARROWS ONLY", "SEMI-AUTO [E]", "HUMANIZED AUTO"}
local depths = {6, 8, 10, 12}
local styles = {"NORMAL", "DEFENSIVE", "TOXIC"}
local mIdx, dIdx, sIdx = 1, 2, 1
local showFutureLines = true
local currentPlan = nil
local lastRecommendedSan = nil
local lastAnalyzedPly = -1
local lastPlayedPly = -1
local isAnalyzing = false

local function mkHudBtn(txt, y)
	local b = Instance.new("TextButton", panel)
	b.Size = UDim2.new(1, -12, 0, 30)
	b.Position = UDim2.new(0, 6, 0, y)
	b.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
	b.BorderColor3 = Color3.fromRGB(80, 80, 95)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font, b.TextSize, b.Text = Enum.Font.Code, 11, txt
	return b
end

local btnMode = mkHudBtn("MODE: ARROWS ONLY", 34)
local btnDepth = mkHudBtn("ENGINE DEPTH: 8 (ULTRA)", 70)
local btnStyle = mkHudBtn("AI STYLE: NORMAL", 106)
local btnFuture = mkHudBtn("FUTURE LINES: ON (4 ARROWS)", 142)
local btnForce = mkHudBtn("PLAY BEST MOVE NOW [E]", 178)
local btnLobbyGame = mkHudBtn("PLAY VS zrzock (LOBBY)", 214)
btnLobbyGame.BackgroundColor3 = Color3.fromRGB(24, 65, 48)
btnLobbyGame.BorderColor3 = Color3.fromRGB(0, 220, 120)

local statusLbl = Instance.new("TextLabel", panel)
statusLbl.Size = UDim2.new(1, -12, 0, 30)
statusLbl.Position = UDim2.new(0, 6, 0, 248)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(180, 220, 190)
statusLbl.Font, statusLbl.TextSize = Enum.Font.Code, 10
statusLbl.Text = "Plan: waiting..."

local unicodePieces = {
	["♘"] = "N", ["♞"] = "N", ["♗"] = "B", ["♝"] = "B",
	["♖"] = "R", ["♜"] = "R", ["♕"] = "Q", ["♛"] = "Q", ["♔"] = "K", ["♚"] = "K"
}

local function normalizeSan(raw)
	local s = raw:gsub("%s+", ""):gsub("[+#!?]", ""):gsub("O%-O%-O", "0-0-0"):gsub("O%-O", "0-0")
	for uni, letter in pairs(unicodePieces) do s = s:gsub(uni, letter) end
	return s
end

local function safeMoveToUci(eng, m)
	local ok, u = pcall(Engine.moveToUci, eng, m)
	if ok and type(u) == "string" then return u end
	local ok2, u2 = pcall(Engine.moveToUci, m)
	if ok2 and type(u2) == "string" then return u2 end
	return nil
end


local getCapturedPieceName
local function nowClock()
	return os.clock()
end

local function appendBugLine(line)
	table.insert(sbBugLines, line)
	if #sbBugLines > MAX_BUG_LINES then table.remove(sbBugLines, 1) end
	warn(line)
	pcall(function()
		if writefile then
			local old = ""
			if isfile and readfile and isfile(BUG_LOG_FILE) then
				old = readfile(BUG_LOG_FILE)
			end
			writefile(BUG_LOG_FILE, old .. line .. "\n")
		end
	end)
end

local function logBug(kind, fen, extra)
	local stamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
	local line = string.format("[%s] %s | FEN=%s | %s", stamp, tostring(kind), tostring(fen or "?"), tostring(extra or ""))
	appendBugLine(line)
end

local function safeEngineCall(label, fen, fn, ...)
	local ok, a, b, c = pcall(fn, ...)
	if not ok then
		logBug(label, fen, tostring(a))
		return nil
	end
	return a, b, c
end

local function getFenSide(fen)
	return fen:match("^%S+%s+([wb])") or "w"
end

local function countPiecesFromFen(fen)
	local board = fen:match("^([^%s]+)") or ""
	local n = 0
	for ch in board:gmatch("[pnbrqkPNBRQK]") do n += 1 end
	return n
end

local function getSmartDepth(fen, tier, requestedDepth)
	local pieces = countPiecesFromFen(fen)
	local base = requestedDepth or depths[dIdx] or 8
	if tier == 2 then
		if pieces <= 6 then return 16 end
		if pieces <= 10 then return 14 end
		if pieces <= 16 then return 13 end
		return 12
	elseif tier == 1 then
		if pieces <= 8 then return 14 end
		if pieces <= 14 then return 13 end
		return 12
	else
		if pieces <= 6 then return math.max(base, 14) end
		if pieces <= 10 then return math.max(base, 12) end
		return base
	end
end

local function normalizeCloudScore(pv, side)
	if not pv then return nil end
	local raw = nil
	if pv.mate ~= nil then
		local mate = tonumber(pv.mate)
		if mate then
			local sign = mate >= 0 and 1 or -1
			raw = sign * (100000 - math.min(math.abs(mate), 99) * 100)
		end
	elseif pv.cp ~= nil then
		raw = tonumber(pv.cp)
	end
	if raw == nil then return nil end
	return side == "b" and -raw or raw
end

local function queryLichessCloud(fen)
	if not CLOUD_ENABLED or not reqFunc then return nil end
	if cloudCache[fen] then return cloudCache[fen] end
	local elapsed = nowClock() - cloudLastRequest
	if elapsed < CLOUD_MIN_INTERVAL then task.wait(CLOUD_MIN_INTERVAL - elapsed) end
	cloudLastRequest = nowClock()

	local encoded = httpSvc:UrlEncode(fen)
	local info = {opening = nil, bestUci = nil, score = nil, source = "LOCAL", depth = nil, winPct = nil}
	local side = getFenSide(fen)

	pcall(function()
		local r = reqFunc({
			Url = "https://lichess.org/api/cloud-eval?fen=" .. encoded .. "&multiPv=3",
			Method = "GET",
			Headers = {["Accept"] = "application/json"}
		})
		if r and r.StatusCode == 200 and r.Body then
			local d = httpSvc:JSONDecode(r.Body)
			if d and d.pvs and d.pvs[1] and d.pvs[1].moves then
				info.bestUci = d.pvs[1].moves:match("^([a-h][1-8][a-h][1-8][qrbn]?)")
				info.score = normalizeCloudScore(d.pvs[1], side)
				info.depth = d.depth or d.knodes or nil
				info.source = "CLOUD"
			end
		end
	end)

	pcall(function()
		local r = reqFunc({
			Url = "https://lichess.ovh/masters?fen=" .. encoded .. "&topGames=0&moves=8",
			Method = "GET",
			Headers = {["Accept"] = "application/json"}
		})
		if r and r.StatusCode == 200 and r.Body then
			local d = httpSvc:JSONDecode(r.Body)
			if d then
				info.opening = d.opening and d.opening.name or nil
				if d.moves and d.moves[1] then
					local totalWhite, totalDraws, totalBlack = 0, 0, 0
					for _, m in ipairs(d.moves) do
						totalWhite += tonumber(m.white or 0)
						totalDraws += tonumber(m.draws or 0)
						totalBlack += tonumber(m.black or 0)
					end
					local total = totalWhite + totalDraws + totalBlack
					if total > 15 then
						info.winPct = math.floor(((side == "w" and totalWhite or totalBlack) / total) * 100)
					end
					if not info.bestUci then
						info.bestUci = d.moves[1].uci
						info.source = "MASTERS"
					end
				end
			end
		end
	end)

	cloudCache[fen] = info
	return info
end

local function analyseLocalAdaptive(fen, depth, tier)
	local smart = getSmartDepth(fen, tier or aiTier or 0, depth)
	local opts = {
		depth = smart,
		quiescence = true,
		extendChecks = true,
		multiPV = (tier == 2) and 4 or 2
	}
	local ok, res = pcall(Bot.analyse, fen, opts)
	if ok and type(res) == "table" and res.best then
		res.usedDepth = smart
		return res
	end
	local ok2, res2 = pcall(Bot.analyse, fen, {depth = smart})
	if ok2 and type(res2) == "table" and res2.best then
		res2.usedDepth = smart
		return res2
	end
	local fallbackDepth = math.max(4, math.min(smart, 8))
	local ok3, res3 = pcall(Bot.analyse, fen, {depth = fallbackDepth})
	if ok3 and type(res3) == "table" and res3.best then
		res3.usedDepth = fallbackDepth
		return res3
	end
	logBug("BOT_ANALYSE_FAILED", fen, "depth=" .. tostring(smart))
	return nil
end

local function analyseUltra(fen, requestedDepth, tier, allowCloud)
	tier = tier or aiTier or 0
	local cloud = nil
	if allowCloud ~= false and CLOUD_ENABLED then
		cloud = queryLichessCloud(fen)
	end
	local localRes = analyseLocalAdaptive(fen, requestedDepth, tier)
	if cloud and cloud.bestUci then
		local legalOk = false
		pcall(function()
			local eng = Engine.newFromFen and Engine.newFromFen(fen) or nil
			if eng then
				local m = Engine.moveFromUci(eng, cloud.bestUci)
				legalOk = m ~= nil
			else
				legalOk = true
			end
		end)
		if legalOk then
			localRes = localRes or {}
			localRes.best = cloud.bestUci
			localRes.score = cloud.score or localRes.score or 0
			localRes.nodes = localRes.nodes or 0
			localRes.usedDepth = cloud.depth or localRes.usedDepth or 30
			localRes.source = cloud.source
			localRes.opening = cloud.opening
			localRes.cloud = true
			return localRes
		end
	end
	if localRes then
		localRes.source = localRes.source or "LOCAL"
		localRes.cloud = false
	end
	return localRes
end

local function cloneEngineByFen(fen)
	local ok, eng = pcall(function()
		if Engine.newFromFen then return Engine.newFromFen(fen) end
		if Engine.fromFen then return Engine.fromFen(fen) end
		return nil
	end)
	if ok and eng then return eng end
	return nil
end

local function makeVirtualMove(eng, uci)
	if not (eng and uci) then return nil, nil end
	local fen = Engine.getFen(eng)
	local move = safeEngineCall("ENGINE_MOVE_FROM_UCI", fen, Engine.moveFromUci, eng, uci)
	if not move then return nil, nil end
	local san = safeEngineCall("ENGINE_MOVE_TO_SAN", fen, Engine.moveToSan, eng, move)
	local ok = pcall(Engine.makeMove, eng, move)
	if not ok then
		logBug("ENGINE_MAKE_MOVE_FAILED", fen, "uci=" .. tostring(uci))
		return nil, san
	end
	return move, san
end

local function getLegalUcis(eng)
	local out = {}
	local fen = Engine.getFen(eng)
	local legal = safeEngineCall("ENGINE_LEGAL_MOVES", fen, Engine.legalMoves, eng) or {}
	for _, m in ipairs(legal) do
		local uci = safeMoveToUci(eng, m)
		if uci then
			local san = safeEngineCall("ENGINE_MOVE_TO_SAN", fen, Engine.moveToSan, eng, m) or uci
			table.insert(out, {move = m, uci = uci, san = san})
		end
	end
	return out
end

local function scoreMoveHeuristic(eng, item, mode, cpForUs)
	local san = item.san or item.uci
	local sc = 0
	if san:find("#") then sc += 1000000 end
	if san:find("+") then sc += 1200 end
	if san:find("x") then
		sc += 900
		local victim = getCapturedPieceName(eng, item.uci)
		if victim == "ФЕРЗЬ" then sc += 3500
		elseif victim == "ладья" then sc += 1700
		elseif victim == "слон" or victim == "конь" then sc += 900
		else sc += 250 end
	end
	if san:find("=") then sc += 2600 end
	if san == "0-0" or san == "0-0-0" or san == "O-O" or san == "O-O-O" then sc += 700 end
	if mode == "CHAOS" then
		sc += math.random(-250, 250)
		if cpForUs and cpForUs <= -9000 then sc += math.random(0, 900) end
	elseif mode == "DEFENSIVE" then
		if san:find("x") then sc += 450 end
		if san == "0-0" or san == "0-0-0" or san == "O-O" or san == "O-O-O" then sc += 1600 end
	elseif mode == "TOXIC" then
		if san:find("x") then sc += 2500 end
		if san:find("+") then sc += 1200 end
	end
	return sc
end

local function chooseCyberChaosMove(baseEng, fallbackUci, cpForUs, forcedSideIsBlack)
	local fen = Engine.getFen(baseEng)
	local legal = getLegalUcis(baseEng)
	if #legal == 0 then return fallbackUci end
	local bestUci, bestScore = fallbackUci, -math.huge
	for _, item in ipairs(legal) do
		local sc = scoreMoveHeuristic(baseEng, item, "CHAOS", cpForUs)
		if item.san:find("#") then return item.uci end
		if sc > bestScore then
			bestScore = sc
			bestUci = item.uci
		end
	end
	return bestUci or fallbackUci
end

local pieceValues = {p = 100, n = 320, b = 330, r = 500, q = 900, k = 0}

local function parseBoardMaterial(fen)
	local boardPart = fen:match("^([^%s]+)") or ""
	local white = {p = 0, n = 0, b = 0, r = 0, q = 0, k = 0}
	local black = {p = 0, n = 0, b = 0, r = 0, q = 0, k = 0}
	for i = 1, #boardPart do
		local ch = boardPart:sub(i, i)
		local lower = ch:lower()
		if pieceValues[lower] then
			if ch:match("%u") then
				white[lower] = white[lower] + 1
			else
				black[lower] = black[lower] + 1
			end
		end
	end
	local whiteScore, blackScore = 0, 0
	for piece, val in pairs(pieceValues) do
		whiteScore += white[piece] * val
		blackScore += black[piece] * val
	end
	return white, black, whiteScore, blackScore
end

local function checkDisasterCondition(fen, isOurBlack, cpForUs)
	local white, black, whiteScore, blackScore = parseBoardMaterial(fen)
	local our = isOurBlack and black or white
	local enemy = isOurBlack and white or black
	local ourMat = isOurBlack and blackScore or whiteScore
	local enemyMat = isOurBlack and whiteScore or blackScore

	if our.q == 0 and enemy.q >= 1 then
		return true, "queen"
	end
	if (enemyMat - ourMat) >= 500 and enemyMat > 400 then
		return true, "material"
	end
	if (our.n + our.b + our.r + our.q) <= 1 and (enemy.q >= 1 or (enemy.r + enemy.q) >= 2) then
		return true, "material"
	end
	if cpForUs <= -380 then
		return true, "score"
	end
	return false, nil
end

local function checkPsychoCondition(fen, isOurBlack, cpForUs)
	local white, black, whiteScore, blackScore = parseBoardMaterial(fen)
	local our = isOurBlack and black or white
	local ourMat = isOurBlack and blackScore or whiteScore
	local enemyMat = isOurBlack and whiteScore or blackScore

	local nonPawn = our.n + our.b + our.r + our.q
	local totalPieces = nonPawn + our.p
	local deficit = enemyMat - ourMat

	local fewPieces = totalPieces <= 6
	local crushed = (deficit >= 400) or (nonPawn == 0)
	local enemyHasArmy = enemyMat > 400
	local evalBad = (cpForUs <= -200) or (nonPawn == 0 and totalPieces <= 2)

	return fewPieces and crushed and enemyHasArmy and evalBad
end

local function positionRecovered(fen, isOurBlack, cpForUs)
	local white, black, whiteScore, blackScore = parseBoardMaterial(fen)
	local our = isOurBlack and black or white
	local enemy = isOurBlack and white or black
	local ourMat = isOurBlack and blackScore or whiteScore
	local enemyMat = isOurBlack and whiteScore or blackScore

	local queenOk = (our.q >= 1) or (enemy.q == 0)
	local materialOk = (enemyMat - ourMat) < 250
	local evalOk = cpForUs >= -120
	return queenOk and materialOk and evalOk
end

local function psychoRecovered(fen, isOurBlack, cpForUs)
	local white, black, whiteScore, blackScore = parseBoardMaterial(fen)
	local ourMat = isOurBlack and blackScore or whiteScore
	local enemyMat = isOurBlack and whiteScore or blackScore
	return (enemyMat - ourMat) < 150 and cpForUs >= -80
end

local recentLines = {}
local function rememberLine(line)
	table.insert(recentLines, line)
	if #recentLines > 12 then table.remove(recentLines, 1) end
end

local function wasRecentlyUsed(line)
	for _, old in ipairs(recentLines) do
		if old == line then return true end
	end
	return false
end

local shuffleBags = {}
local function pickFromBag(bagName, pool)
	local bag = shuffleBags[bagName]
	if not bag or #bag == 0 then
		bag = {}
		for i = 1, #pool do bag[i] = i end
		for i = #bag, 2, -1 do
			local j = math.random(1, i)
			bag[i], bag[j] = bag[j], bag[i]
		end
		shuffleBags[bagName] = bag
	end
	for attempt = 1, #bag do
		local idx = bag[#bag]
		local candidate = pool[idx]
		table.remove(bag)
		if not wasRecentlyUsed(candidate) then
			return candidate
		end
		table.insert(bag, 1, idx)
	end
	return pool[math.random(1, #pool)]
end

rageIntroPool = {
	queen = {
		"You took my queen?! Oh, you are SO dead. Stardust ON, depth 10 ON. Say goodbye to your king — {SAN}!",
		"My queen... YOU TOOK MY QUEEN. Fine. No more mercy protocol. Watch this: {SAN}!",
		"Queen down?! That's it, kid. Gloves off, engine maxed. First comes {SAN}, then comes your funeral.",
		"So you grabbed my queen and thought it was over? Cute. The nightmare starts NOW: {SAN}!",
		"Heh. Heheh. You just made the biggest mistake of your life. Queen or not, I'll crush you with {SAN}!"
	},
	material = {
		"Down material? Doesn't matter. I've won from worse with my eyes closed. Depth 10 engaged — {SAN}!",
		"You're up pieces and STILL about to lose. Feel that? That's the engine waking up. {SAN}!",
		"Counting your extra pieces? Enjoy them while they last. I'm coming back with {SAN}!",
		"So I lost some wood. Big deal. Every piece I have left is about to become a problem for you: {SAN}!",
		"Material deficit detected. Rage protocol engaged. From here on, every move is a threat: {SAN}!"
	},
	score = {
		"The eval says I'm losing. The eval doesn't know who it's dealing with. DEPTH 10 — {SAN}!",
		"Bad position? Watch me turn this garbage into a masterpiece. Starting with {SAN}!",
		"You think this position scares me? I eat positions like this for breakfast. {SAN}!",
		"Alright, you got an edge. Time to take it away, piece by piece. First: {SAN}!",
		"Losing?! Not on my watch. Stardust playing, engine screaming, and here comes {SAN}!"
	}
}

rageBattlePool = {
	"Still breathing? Won't last long. {SAN}!",
	"Every move you make digs the hole deeper. {SAN}!",
	"You can feel it, right? The walls closing in. {SAN}!",
	"I've calculated 10 moves ahead. You're lost in ALL of them. {SAN}!",
	"Sweating yet? You should be. Here comes {SAN}!",
	"Your position is crumbling like a stale cookie. {SAN}!",
	"No breaks. No mercy. No escape. {SAN}!",
	"That last move of yours? Trash. This one of mine? Gold. {SAN}!",
	"I'm not even trying hard anymore and you're still collapsing. {SAN}!",
	"Keep watching the arrows, kid. They're pointing at your doom: {SAN}!",
	"You had ONE job: survive. And you're failing it. {SAN}!",
	"Depth 10 says you're finished. Who am I to argue? {SAN}!",
	"Run, king, run! There's nowhere to hide: {SAN}!",
	"This isn't a chess game anymore. It's an execution. {SAN}!",
	"Tick tock. Your position expires NOW: {SAN}!",
	"I hope you brought a resignation button, because you'll need it. {SAN}!",
	"Another move, another nail in your coffin: {SAN}!",
	"You're playing checkers. I'm playing 10-dimensional chess. {SAN}!",
	"Feel the Stardust rhythm? That's the sound of your defeat: {SAN}!",
	"Oops, did that hurt? Good. It gets worse: {SAN}!",
	"My engine is laughing at your last move. Literally. {SAN}!",
	"Come on, hit me back! Oh wait, you CAN'T. {SAN}!",
	"Every second you don't resign is a second wasted. {SAN}!",
	"I could mate you faster, but I want you to FEEL it: {SAN}!",
	"Look at your pieces. Scattered. Helpless. Like your hopes. {SAN}!",
	"You activated my trap card, genius. Now suffer: {SAN}!",
	"Was that your best move? Yikes. Anyway: {SAN}!",
	"The board is mine. The tempo is mine. YOUR KING is mine: {SAN}!",
	"Prediction: you cry in 3... 2... 1... {SAN}!",
	"I don't need luck. I have depth 10 and pure spite: {SAN}!",
	"Your defense has more holes than Swiss cheese. {SAN}!",
	"Fun fact: this move was invented specifically to ruin your day. {SAN}!",
	"Stop squirming and accept the inevitable: {SAN}!",
	"You know what's sad? I saw this coming 15 plies ago. {SAN}!",
	"Resistance detected. Deploying maximum punishment: {SAN}!",
	"One king, zero chances. Do the math: {SAN}!",
	"I'd say 'good game', but we both know it isn't. {SAN}!",
	"Your clock is ticking and so is your position. Boom: {SAN}!",
	"Did you really think THAT would stop me? {SAN}!",
	"New move, same result: you lose. {SAN}!"
}

rageEnemyTauntPool = {
	"Look at him, thinking his little attack matters. Try {SAN}, I DARE you.",
	"Go ahead, play {SAN}. It changes NOTHING. You're still finished.",
	"Your 'attack' is a joke. Even {SAN} won't save you now.",
	"Keep sweating, clown. Whatever you play, I'm ready. Maybe {SAN}? Pathetic.",
	"Ohhh, scary move incoming! What is it, {SAN}? My engine already crushed it.",
	"Play {SAN}, play anything — every road leads to your king falling.",
	"I've seen your best reply. It's {SAN}, and it's STILL losing. Sad!",
	"Take your time. The outcome won't change. {SAN} loses too, by the way.",
	"Thinking hard about {SAN}? Spoiler: it fails. Everything fails.",
	"Your move, your funeral. Even {SAN} just delays the inevitable."
}


psychoIntroPool = {
	"...Heh. Heheheh. AHAHAHAHA! Only a few pieces left and you STILL can't finish me? PSYCHOMANIA PROTOCOL: ONLINE.",
	"You broke my army. You broke my position. But you forgot to break ME. Psychomania is playing now. Depth 12. Let's dance.",
	"So this is what's left of me? Good. Fewer pieces means fewer things holding me back. PSYCHO MODE — {SAN}!",
	"The music changed. You hear it? That's not a soundtrack, kid. That's your death certificate. Depth 12 engaged.",
	"Rage was the warning. THIS is the sentence. Psychomania, maximum depth, zero sanity. First move: {SAN}.",
	"King and scraps versus your whole army? Perfect. I love impossible odds. They make the comeback sweeter. {SAN}!",
	"Something inside me just... snapped. In a GOOD way. Every neuron is overclocked now. Watch: {SAN}.",
	"You wanted a monster? Congratulations. You built one, move by move. Now face it: {SAN}."
}

psychoBattlePool = {
	"Heheheh... the voices in my engine all agree: {SAN}!",
	"I can see EVERY timeline now. You lose in all of them. {SAN}!",
	"Sanity is a handicap I no longer suffer from. {SAN}!",
	"Depth twelve. Twelve plies of pure madness, and they ALL end with your king: {SAN}!",
	"Do you hear the psychomania? It's singing YOUR name: {SAN}!",
	"My army is gone but my mind is INFINITE. {SAN}!",
	"Reality check: you're winning on the board and losing in every universe. {SAN}!",
	"The pieces don't matter anymore. Only the WILL matters. {SAN}!",
	"I'm not calculating moves. I'm calculating your FUNERAL arrangements: {SAN}!",
	"AHAHAHA! Oh, this move is BEAUTIFUL. You'll hate it: {SAN}!",
	"Every synapse firing at 200%. Your defeat rendered in 12-ply resolution: {SAN}!",
	"They said a king alone can't win. They never met ME: {SAN}!",
	"I found a line so evil the engine tried to refuse it. I insisted: {SAN}!",
	"Scraps? These aren't scraps. These are SCALPELS: {SAN}!",
	"The music is loud but your position is screaming louder: {SAN}!",
	"Somewhere in move 47 of this tree, you start crying. I've seen it: {SAN}!",
	"Normal engines play chess. I play PROPHECY: {SAN}!",
	"You can take my pieces but you can't take my DEPTH: {SAN}!",
	"Heheh... aha... AHAHAHA! Sorry, the madness tickles. Anyway: {SAN}!",
	"I overclocked past the safety limits for THIS move: {SAN}!",
	"Your extra material is just extra weight dragging you down: {SAN}!",
	"Watch closely. This is what desperation perfected looks like: {SAN}!",
	"The board is spinning. The lines are glowing. And you are LOSING: {SAN}!",
	"I don't need an army. I need one KNIFE and twelve plies: {SAN}!",
	"Fear not the man with many pieces. Fear the man with ONE plan: {SAN}!",
	"Psychomania loop 3 and I'm STILL finding new ways to hurt you: {SAN}!",
	"My king walks through fire and laughs. Follow me: {SAN}!",
	"You're not playing against an engine anymore. You're playing against a HAUNTING: {SAN}!",
	"Twelve moves deep and your king is already a ghost: {SAN}!",
	"This position is my masterpiece of suffering. YOURS: {SAN}!",
	"I burned the evaluation bar for warmth. Now nothing stops me: {SAN}!",
	"Logic died three moves ago. What remains is PURE THREAT: {SAN}!",
	"Heheheh. You should've resigned during the rage phase. Now it's too late: {SAN}!",
	"The fewer pieces I have, the LOUDER I think: {SAN}!",
	"Maximum overdrive. Maximum madness. Maximum punishment: {SAN}!"
}

psychoEnemyTauntPool = {
	"Go on. Play {SAN}. The psychomania already wrote the ending.",
	"Heheh... I've seen {SAN} in 12 timelines. It fails in 12 timelines.",
	"Your move {SAN}? Adorable. My madness ate stronger moves for breakfast.",
	"Think harder, kid. Even {SAN} can't patch a position this cursed.",
	"The voices whisper you'll play {SAN}. The voices also whisper you'll LOSE.",
	"Every reply you have is a door to a darker room. Try {SAN}. I dare you.",
	"AHAHA! Waiting for {SAN} like it matters. Nothing matters except my next move.",
	"You move, I laugh, you lose. The cycle continues. Maybe {SAN} this time?",
	"Twelve plies ahead of {SAN} and every branch ends in fireworks. YOUR fireworks.",
	"Take your sweet time. The psychomania loops forever. Your chances don't."
}

toxicIntroPool = {
	"МРАЗЬ-МОД активирован. Мат? Не-а. Сначала я съем ВСЁ, что у тебя есть, и буду гонять твоего голого короля по доске, пока ты сам не нажмёшь лив. {SAN}!",
	"Так, слушай сюда. Ставить мат быстро — это милосердие, а я сегодня добрый только с собой. Твоя армия будет уничтожена поштучно. Начнём: {SAN}.",
	"Включаю режим издевательства. План простой: минус фигура, ещё минус фигура, потом твой король бегает голый по доске как клоун. {SAN}!",
	"Знаешь, что лучше мата? Смотреть, как ты понимаешь, что лучше бы тебе уже ливнуть. Начинаю разбор твоей армии: {SAN}.",
	"Мат — это слишком быстро и слишком больно... ДЛЯ ТЕБЯ мало. Я хочу растянуть удовольствие. {SAN}!"
}

toxicCapturePool = {
	"Ха! Минус {PIECE}! Твоя армия тает быстрее, чем твои шансы. {SAN}!",
	"Съел {PIECE}! Даже не хрустнуло. Кто следующий? {SAN}!",
	"Опа, {PIECE} покинул чат! Твой рейтинг плачет где-то вдалеке. {SAN}!",
	"{PIECE}? Был {PIECE} — и нет {PIECE}. Магия исчезновения, фокусник хренов. {SAN}!",
	"Забираю {PIECE} в свою коллекцию трофеев. У меня уже целая полка из твоих фигур. {SAN}!",
	"Минус {PIECE}! Ты их вообще считаешь или уже сбился? Давай помогу: у тебя осталось ничего. {SAN}!",
	"Ням. {PIECE} был вкусный. Со вкусом твоего поражения. {SAN}!",
	"Твоя {PIECE} теперь работает на меня. Предательство? Нет, просто талант. {SAN}!",
	"Ещё один трофей: {PIECE}! Скоро твоя половина доски будет пустой, как твой череп. {SAN}!",
	"{PIECE} съеден под хруст твоей самооценки. {SAN}!",
	"Забрал {PIECE}. Не благодари, что не сразу мат — я просто смакую процесс. {SAN}!",
	"Минус {PIECE}! Знаешь, что смешно? Ты даже не заметил, как я это спланировал 5 ходов назад. {SAN}!",
	"Твой {PIECE} кричал 'помоги!', но ты смотрел ютубчик, да? Съеден. {SAN}!",
	"Изымаю {PIECE} в счёт компенсации за потраченное на тебя время. {SAN}!"
}

toxicCheckPool = {
	"Шах! Побегай, ваше величество, разомни ножки. {SAN}!",
	"Шах! Это не атака, это физкультура для твоего короля. Бегом марш! {SAN}!",
	"Выписываю шах purely ради издевательства. Мат мог бы быть, но пусть король намотает километраж. {SAN}!",
	"Шах! Твой король уже наматывает круги как хомяк в колесе. Продолжаем: {SAN}!",
	"Опять шах! Не для победы — для унижения. Танцуй, король, танцуй! {SAN}!",
	"Шах! Считаю шаги твоего короля: уже больше, чем твоих удачных ходов за партию. {SAN}!",
	"Шах-прогулка! Пусть весь сервер посмотрит, как твой король убегает в трусах. {SAN}!",
	"Держи шах. Матовать не буду — ты мне нужен уставший, а не мёртвый. {SAN}!"
}

toxicPromotionPool = {
	"ЕЩЁ ОДИН ФЕРЗЬ! Одного было мало для унижения такого масштаба. {SAN}!",
	"Превращение! Теперь у меня ДВА ферзя против твоего ничего. Чувствуй разницу. {SAN}!",
	"Новый ферзь на доске! Специально, чтобы ты видел, чего у тебя никогда не будет. {SAN}!",
	"Пешка стала ферзём. Твоя пешка могла бы тоже, но она сдохла три хода назад. {SAN}!",
	"Ферзь-дубль! Это уже не партия, это витрина моих возможностей и твоих ограничений. {SAN}!"
}

toxicAdvantagePool = {
	"У меня перевес, но я никуда не тороплюсь. Мат — для терпеливых, унижение — для артистов. {SAN}!",
	"Мог бы заматовать? Мог. Но я хочу, чтобы ты САМ понял и ливнул. Это важнее. {SAN}!",
	"Знаешь, почему я не ставлю мат? Потому что твой позор должен длиться дольше. {SAN}!",
	"Перевес такой, что движок зевает. Но я играю с тобой, как кошка с мышью. {SAN}!",
	"Ты ещё не ливнул? Уважаю упорство. Осуждаю интеллект. {SAN}!",
	"Каждый мой ход — не удар, а пощёчина. Пощёчины не убивают. Они унижают. {SAN}!",
	"Я мог бы закончить за 2 хода. Но тогда кто увидит твой полный разгром? Никто. А так — все. {SAN}!",
	"Смотри на eval bar. Смотри внимательно. Это график твоего падения. {SAN}!",
	"Твоя позиция — как домик из карт на ветру. А я — вентилятор. Медленный. {SAN}!",
	"Ливнуть — не стыдно. Стыдно продолжать то, что ты называешь игрой. {SAN}!",
	"Я не играю на победу. Я играю на то, чтобы ты закрыл Роблокс и задумался о жизни. {SAN}!",
	"Кнопка лива слева. Подсказка: она не кусается, в отличие от меня. {SAN}!"
}

toxicBareKingPool = {
	"Голый король! Всё, армия кончилась, остался один клоун в короне. Теперь начинается ЦИРК. {SAN}!",
	"У тебя остался ТОЛЬКО король! Идеально. Будем гонять его по доске, пока ты не взмолишься о пощаде. {SAN}!",
	"Армии нет, ферзей нет, надежды нет. Есть только ты, твой король и моё бесконечное веселье. {SAN}!",
	"Финальная стадия унижения: король-одиночка против моей орды. Беги, Форрест, беги! {SAN}!",
	"Только король? Отлично. Мат поставлю, когда насмотрюсь на твои побежки. {SAN}!",
	"Твой король теперь экспонат в музее унижения. Гоняю его по залам: {SAN}!",
	"Всё, официально: ты играешь в 'убеги от zrzock'. Спойлер: не убежишь, но попытка красивая. {SAN}!",
	"Голый король detected. Включаю режим кошки-мышки на максимум. Ливай, пока достоинство ещё цело. {SAN}!"
}

toxicFinishPool = {
	"Ладно, шоу окончено. Армия твоя уничтожена, зрители посмеялись, ты — легенда позора. Мат: {SAN}. Свободен!",
	"Ну всё, наигрался. От твоей армии остались воспоминания, от рейтинга — слёзы. Финальный мат: {SAN}. Ливай.",
	"Финалочка! Я съел всё, что двигалось, погонял твоего короля и теперь ставлю точку. {SAN}. GG, если это можно так назвать.",
	"Занавес! Твой голый король набегал марафон, мои ферзи станцевали на доске. Мат: {SAN}. Возвращайся, когда научишься играть.",
	"Шоу 'Уничтожь армию и унизь короля' завершено. Спасибо зрителям, тебе — соболезнования. {SAN}#!",
	"Всё, хватит с тебя страданий на сегодня. Мат: {SAN}. Иди потрогай траву.",
	"Финальный аккорд унижения: {SAN}. Твоя армия была вкусной, а король — быстрым. Почти.",
	"Приговор приведён в исполнение. Сначала истребление, потом казнь. {SAN}. Приходи ещё, мне понравилось."
}

toxicEnemyTauntPool = {
	"О, он ещё ходит! {SAN}? Мило. Продолжай изображать сопротивление.",
	"{SAN}? Серьёзно? Я такие ходы в туториале показываю. Как ПЛОХОЙ пример.",
	"Ходи-ходи, {SAN}. Каждая твоя фигура всё равно в моём меню.",
	"Ты пошёл {SAN}, надеясь на чудо? Чудо одно: кнопка лива. Она рабочая.",
	"{SAN} — это крик о помощи? Я слышу. Но помогать не буду.",
	"Смотри, он думает! Над ходом {SAN}! Как будто это что-то изменит.",
	"Твой {SAN} добавлен в список 'ходы, которые я ем на завтрак'.",
	"Пошёл {SAN}? А я пошёл дальше — по твоим фигурам. Катком.",
	"{SAN}... знаешь, я даже комментировать устал. Просто ливай.",
	"Каждый твой ход — подарок мне. {SAN}? Спасибо, оберни в бантик.",
	"Ты играешь {SAN}, я играю 'уничтожь всё живое'. Угадай, кто выигрывает.",
	"{SAN}? Мой движок предсказал это и уже зевнул от скуки."
}

defensiveIntroPool = {
	"Режим КРЕПОСТЬ активирован. Строю бетонную стену вокруг короля. Твой штурм разобьётся об неё, как волна о скалу. {SAN}.",
	"Оборона — лучшая атака? Нет. Оборона — это когда ты ломаешь зубы, а я зеваю. Начали: {SAN}.",
	"Включаю бетонного деда. Никаких рисков, никаких зевков, только холодная непробиваемая стена. {SAN}.",
	"Мой король теперь в бункере. Твои фигуры могут постучаться, но дверь не откроется. {SAN}.",
	"Активирую протокол 'СУШКА'. Буду разменивать всё активное, что у тебя есть, пока ты не уснёшь от безысходности. {SAN}."
}

defensiveCastlePool = {
	"Рокировка {SAN}! Король за стеной, ладья на воле. Крепость построена, можешь начинать ломать зубы.",
	"{SAN} — король эвакуирован в бункер. Теперь попробуй достань его там, штурмовик.",
	"Рокировка! {SAN}. Три пешки- bodyguard'а и ладья-вышибала. Проход закрыт.",
	"Прячу короля: {SAN}. Это не трусость, это архитектура. Ты в ней ничего не понимаешь.",
	"{SAN}! Бетон залит, арматура уложена, король внутри. Штурмуй, если смелый.",
	"Крепость готова: {SAN}. Вход воспрещён, выход для твоих надежд тоже.",
	"Рокировочка {SAN}. Пока ты искал атаку, я построил недвижимость. Классика.",
	"{SAN} — и мой король в домике. Как говорится, мой дом — моя крепость, а твоя атака — мой завтрак."
}

defensiveTradePool = {
	"Размен {SAN}. Минус твоя активная фигура — минус твоя атака. Сушим игру до бетона.",
	"{SAN}! Обменял твою лучшую фигуру на свою скучную. Математика обороны: я доволен.",
	"Размениваю {SAN}. Твой атакующий потенциал только что уменьшился вдвое. Не благодари.",
	"{SAN} — гашу твою инициативу в зародыше. Никакой романтики, только профилактика.",
	"Меняю фигуры: {SAN}. Чем меньше фигур на доске, тем меньше у тебя шансов на чудо.",
	"{SAN}! Выключил твою самую опасную фигуру из розетки. Пусть остынет.",
	"Размен {SAN}. Скучно? Тебе — да. Мне — безопасно. Значит, правильно.",
	"{SAN}. Твоя атака захлебнулась, не начавшись. Профилактика дороже лечения.",
	"Сушка продолжается: {SAN}. Ещё один размен — и от твоей инициативы останется пыль.",
	"{SAN}! Забираю твой темп и закапываю его в бетон. Оборона — это искусство терпения."
}

defensiveBlockPool = {
	"{SAN}. Закрываю линию. Твоя ладья/слон смотрит в стену и плачет.",
	"Блокада {SAN}. Эта клетка теперь частная собственность. Проезд запрещён.",
	"{SAN} — ставлю заслон. Твои фигуры могут смотреть, но не трогать.",
	"Перекрыл кислород твоей атаке: {SAN}. Дышать будешь, атаковать — нет.",
	"{SAN}. Заделал дырку в обороне раньше, чем ты её увидел. Вот это и называется класс.",
	"Стена растёт: {SAN}. Каждый мой ход — новый кирпич в твоём разочаровании.",
	"{SAN}! Латание дыр — скучная работа, но кто-то должен её делать. Я делаю её идеально.",
	"Блокирую {SAN}-линию наглухо. Твой план 'прорыв' переносится на никогда.",
	"{SAN}. Профилактика. Ты ещё не угрожал, а я уже защитился. Шахматы для взрослых.",
	"Закрываю диагональ/линию: {SAN}. Твои дальнобойные фигуры уволены с работы."
}

defensiveHoldPool = {
	"{SAN}. Держу позицию как дед держит очередь в поликлинике — намертво.",
	"Укрепляю {SAN}. Ни один твой конь сюда не проскочит. Проверено расчётом.",
	"{SAN} — стою на своём. Ты можешь давить, я могу стоять. У меня терпения больше.",
	"Держу центр железной хваткой: {SAN}. Отсюда меня не сдвинуть даже трактором.",
	"{SAN}. Каждый мой ход — гвоздь в крышку гроба твоей атаки.",
	"Позиция зацементирована: {SAN}. Ломай голову, не доску.",
	"{SAN}! Укрепил слабейшее звено. Теперь цепь обороны не рвётся нигде.",
	"Стою насмерть: {SAN}. Ты атакуешь, я считаю кирпичи. Кирпичей хватает.",
	"{SAN}. Моя оборона — как хороший пароль: длинная, скучная и непробиваемая.",
	"Держу рубеж {SAN}. На этой доске есть только одна константа — моя стена.",
	"{SAN}! Ещё немного цемента. Твоя атака скоро окончательно высохнет.",
	"Обороняюсь элегантно: {SAN}. Без паники, без риска, без единого шанса для тебя."
}

defensiveCounterPool = {
	"Ты перегнулся с атакой — наказываю контрударом {SAN}. Оборона не значит пассивность.",
	"{SAN}! Раскрылся слишком сильно? Получай в ответ. Стена умеет бить.",
	"Контратака {SAN}. Пока ты ломился в закрытую дверь, я вышел через чёрный ход.",
	"{SAN} — ты оставил дыру у себя, штурмуя мою стену. Спасибо за подарок.",
	"Защитился и укусил: {SAN}. Ёжик, а не позиция. Трогай дальше.",
	"{SAN}! Лучшая защита иногда — точный укол в твою раскрытую пятку.",
	"Контрвыпад {SAN}. Атаковал мою крепость и забыл про свою хибару. Бывает.",
	"{SAN}. Терпение кончилось ровно на один ход. Ровно на тот, который нужен."
}

defensiveEnemyTauntPool = {
	"Атакуй-атакуй, {SAN}. Моя стена даже не вспотеет.",
	"{SAN}? Этот штурм я видел в прошлой партии. И в позапрошлой. Стена помнит всё.",
	"Ломай голову, не доску: {SAN} тебе не поможет.",
	"О, {SAN}! Свежая попытка прорыва. Кладу её в папку 'отклонено'.",
	"{SAN} — мило. Но у меня тут бетон, арматура и вечность в запасе.",
	"Ты думаешь {SAN} создаёт угрозу? Я думаю, это создаёт мне лишнюю работу. Ерундовую.",
	"Штурмуй через {SAN}, если хочешь. Дверь заварена, окна забиты, ключ проглочен.",
	"{SAN}? Моя оборона рассчитала этот вариант ещё до того, как ты родился.",
	"Постучался {SAN}-ходом. Никто не открыл. Постучи ещё, может, соседи откроют.",
	"{SAN}. Записываю в журнал: 'попытка штурма №{N}. Результат: смех'.",
	"Твоя атака через {SAN} разбилась о стену. Убери за собой обломки.",
	"{SAN} — и снова мимо. Крепость стоит, дед доволен, ты — в раздумьях."
}

local function fillTemplate(tpl, san, replySan)
	local out = tpl:gsub("{SAN}", san or "?")
	out = out:gsub("{REPLY}", replySan or "...")
	return out
end

local pieceNamesRu = {
	P = "пешка", N = "конь", B = "слон", R = "ладья", Q = "ФЕРЗЬ", K = "король",
	p = "пешка", n = "конь", b = "слон", r = "ладья", q = "ФЕРЗЬ", k = "король"
}

getCapturedPieceName = function(eng, uci)
	if not (eng and uci and #uci >= 4) then return "фигура" end
	local ok, name = pcall(function()
		local fen = Engine.getFen(eng)
		local boardStr = fen:match("^([^%s]+)") or ""
		local ranks = {}
		for rStr in boardStr:gmatch("[^/]+") do table.insert(ranks, rStr) end
		local file = uci:sub(3, 3):byte() - 96
		local rank = tonumber(uci:sub(4, 4))
		local rowStr = ranks[9 - rank] or ""
		local fileIdx, pieceCh = 1, nil
		for i = 1, #rowStr do
			local ch = rowStr:sub(i, i)
			local n = tonumber(ch)
			if n then
				fileIdx += n
			else
				if fileIdx == file then pieceCh = ch break end
				fileIdx += 1
			end
		end
		if pieceCh then return pieceNamesRu[pieceCh] or "фигура" end
		return "пешка"
	end)
	if ok and name then return name end
	return "фигура"
end

local function getRageIntro(san)
	local pool = rageIntroPool[rageReason] or rageIntroPool.score
	local line = pickFromBag("rageIntro_" .. rageReason, pool)
	rememberLine(line)
	return fillTemplate(line, san)
end

local function getRageBattleLine(san, enemySan, followSan)
	local line = pickFromBag("rageBattle", rageBattlePool)
	rememberLine(line)
	local body = fillTemplate(line, san)
	if enemySan and math.random() < 0.45 then
		local tails = {
			" (Try " .. enemySan .. " — it won't help.)",
			" (Even " .. enemySan .. " fails to " .. (followSan or "your doom") .. ".)",
			" (Your best is " .. enemySan .. ". It's not enough.)",
			" (Go " .. enemySan .. ", I'll answer " .. (followSan or "with pain") .. ".)"
		}
		body = body .. tails[math.random(1, #tails)]
	end
	return body
end

local function getRageEnemyTaunt(san)
	local line = pickFromBag("rageEnemy", rageEnemyTauntPool)
	rememberLine(line)
	return fillTemplate(line, san)
end

local function getPsychoIntro(san)
	local line = pickFromBag("psychoIntro", psychoIntroPool)
	rememberLine(line)
	return fillTemplate(line, san)
end

local function getPsychoBattleLine(san, enemySan, followSan)
	local line = pickFromBag("psychoBattle", psychoBattlePool)
	rememberLine(line)
	local body = fillTemplate(line, san)
	if enemySan and math.random() < 0.5 then
		local tails = {
			" (I've read " .. enemySan .. ". Then comes " .. (followSan or "the end") .. ". Heheh.)",
			" (" .. enemySan .. "? Already crushed it 12 plies ago.)",
			" (Play " .. enemySan .. " and watch " .. (followSan or "the abyss") .. " swallow you.)"
		}
		body = body .. tails[math.random(1, #tails)]
	end
	return body
end

local function getPsychoEnemyTaunt(san)
	local line = pickFromBag("psychoEnemy", psychoEnemyTauntPool)
	rememberLine(line)
	return fillTemplate(line, san)
end

toxicIntroSaid = false
defensiveIntroSaid = false
enemyTauntCounter = 0

local function getToxicLine(kind, san, capturedName)
	local pools = {
		intro = toxicIntroPool,
		capture = toxicCapturePool,
		check = toxicCheckPool,
		promotion = toxicPromotionPool,
		advantage = toxicAdvantagePool,
		bareking = toxicBareKingPool,
		finish = toxicFinishPool
	}
	local pool = pools[kind] or toxicAdvantagePool
	local line = pickFromBag("toxic_" .. kind, pool)
	rememberLine(line)
	line = fillTemplate(line, san)
	line = line:gsub("{PIECE}", capturedName or "фигура")
	return line
end

local function getDefensiveLine(kind, san)
	local pools = {
		intro = defensiveIntroPool,
		castle = defensiveCastlePool,
		trade = defensiveTradePool,
		block = defensiveBlockPool,
		hold = defensiveHoldPool,
		counter = defensiveCounterPool
	}
	local pool = pools[kind] or defensiveHoldPool
	local line = pickFromBag("defensive_" .. kind, pool)
	rememberLine(line)
	return fillTemplate(line, san)
end

local function getToxicEnemyTaunt(san)
	enemyTauntCounter += 1
	local line = pickFromBag("toxic_enemy", toxicEnemyTauntPool)
	rememberLine(line)
	return fillTemplate(line, san)
end

local function getDefensiveEnemyTaunt(san)
	enemyTauntCounter += 1
	local line = pickFromBag("defensive_enemy", defensiveEnemyTauntPool)
	rememberLine(line)
	line = fillTemplate(line, san)
	line = line:gsub("{N}", tostring(enemyTauntCounter))
	return line
end

local function countEnemyArmy(fen, isOurBlack)
	local white, black = parseBoardMaterial(fen)
	local enemy = isOurBlack and white or black
	return enemy.n + enemy.b + enemy.r + enemy.q, enemy.p
end

local function chooseToxicMove(baseEng, resBest, cpForUs)
	if cpForUs < 250 then return resBest end

	local fenNow = Engine.getFen(baseEng)
	local legal = Engine.legalMoves(baseEng)

	local sideToMove = fenNow:match(" ([wb]) ")
	local enemyIsBlack = (sideToMove == "w")
	local white, black = parseBoardMaterial(fenNow)
	local enemy = enemyIsBlack and black or white
	local enemyNonPawn = enemy.n + enemy.b + enemy.r + enemy.q
	local enemyPawns = enemy.p
	local enemyTotal = enemyNonPawn + enemyPawns

	local bestUci, bestScore = nil, -math.huge
	local mateUci = nil

	for _, m in ipairs(legal) do
		local san = Engine.moveToSan(baseEng, m)
		local uci = safeMoveToUci(baseEng, m)
		if uci then
			local sc = 0
			local isMate = san:find("#") ~= nil
			local isCapture = san:find("x") ~= nil
			local isCheck = san:find("+") ~= nil
			local isPromo = san:find("=") ~= nil

			if isMate then
				mateUci = uci
				if enemyTotal == 0 or (enemyNonPawn == 0 and enemyPawns <= 1) then
					sc = 100000
				else
					sc = -50000
				end
			else
				if isCapture then
					sc += 5000
					local victim = getCapturedPieceName(baseEng, uci)
					if victim == "ФЕРЗЬ" then sc += 4000
					elseif victim == "ладья" then sc += 2000
					elseif victim == "слон" or victim == "конь" then sc += 1000
					else sc += 300 end
				end
				if isPromo then sc += 3500 end
				if isCheck then sc += 800 end
				if enemyTotal == 0 and isCheck then
					sc += 2500
				end
				if not (isCapture or isCheck or isPromo) then
					sc -= 200
				end
			end

			if sc > bestScore then
				bestScore = sc
				bestUci = uci
			end
		end
	end

	if bestUci and bestScore <= -50000 and mateUci then
		return mateUci
	end
	return bestUci or resBest
end

local function chooseDefensiveMove(baseEng, resBest, cpForUs)
	local legal = Engine.legalMoves(baseEng)

	for _, m in ipairs(legal) do
		local san = Engine.moveToSan(baseEng, m)
		if san == "0-0" or san == "0-0-0" or san == "O-O" or san == "O-O-O" then
			local uci = safeMoveToUci(baseEng, m)
			if uci then return uci end
		end
	end

	local bestUci, bestScore = nil, -math.huge
	for _, m in ipairs(legal) do
		local san = Engine.moveToSan(baseEng, m)
		local uci = safeMoveToUci(baseEng, m)
		if uci then
			local sc = 0
			if san:find("x") then sc += 600 end
			if san:find("+") then sc += 250 end
			if san:find("#") then sc += 100000 end
			if not san:find("x") and not san:find("+") then
				sc += 100
			end
			if san:match("^[a-h]") and not san:find("x") then
				local destRank = tonumber(uci:sub(4, 4))
				local fen = Engine.getFen(baseEng)
				local weAreWhite = (fen:match(" ([wb]) ") == "w")
				if (weAreWhite and destRank >= 6) or (not weAreWhite and destRank <= 3) then
					sc -= 400
				end
			end
			if sc > bestScore then
				bestScore = sc
				bestUci = uci
			end
		end
	end
	return bestUci or resBest
end

local function analyseDeep(fen, depth)
	return analyseUltra(fen, depth, 2, true)
end

local function predictFutureTree(baseEng, fen, baseDepth, isOurTurn, isOurBlack)
	local effectiveDepth = getSmartDepth(fen, aiTier, baseDepth)
	local allowCloud = CLOUD_ENABLED or aiTier == 2
	local res1 = analyseUltra(fen, effectiveDepth, aiTier, allowCloud)
	if not res1 then return nil end

	local rawScore = res1.score or 0
	local cpForUs = isOurTurn and rawScore or -rawScore

	if aiTier == 0 then
		local disaster, reason = checkDisasterCondition(fen, isOurBlack, cpForUs)
		if disaster then
			setAiTier(1, reason)
			local resRage = analyseUltra(fen, RAGE_DEPTH, 1, true)
			if resRage then
				res1 = resRage
				rawScore = res1.score or rawScore
				cpForUs = isOurTurn and rawScore or -rawScore
			end
			if checkPsychoCondition(fen, isOurBlack, cpForUs) or cpForUs <= -9000 then
				setAiTier(2)
				local resP = analyseDeep(fen, PSYCHO_DEPTH)
				if resP then
					res1 = resP
					rawScore = res1.score or rawScore
					cpForUs = isOurTurn and rawScore or -rawScore
				end
			end
		end
	elseif aiTier == 1 then
		if checkPsychoCondition(fen, isOurBlack, cpForUs) or cpForUs <= -9000 then
			setAiTier(2)
			local resP = analyseDeep(fen, PSYCHO_DEPTH)
			if resP then
				res1 = resP
				rawScore = res1.score or rawScore
				cpForUs = isOurTurn and rawScore or -rawScore
			end
		elseif positionRecovered(fen, isOurBlack, cpForUs) then
			rageExitCounter += 1
			if rageExitCounter >= 3 then setAiTier(0) end
		else
			rageExitCounter = 0
		end
	elseif aiTier == 2 then
		res1 = analyseDeep(fen, PSYCHO_DEPTH) or res1
		rawScore = res1.score or rawScore
		cpForUs = isOurTurn and rawScore or -rawScore
		if psychoRecovered(fen, isOurBlack, cpForUs) then
			psychoExitCounter += 1
			if psychoExitCounter >= 4 then setAiTier(1, "material") end
		else
			psychoExitCounter = 0
		end
	end

	if isOurTurn then
		if aiTier == 2 and cpForUs <= -600 then
			res1.best = chooseCyberChaosMove(baseEng, res1.best, cpForUs, isOurBlack)
			res1.cyberChaos = true
		elseif aiTier == 0 and styles[sIdx] == "TOXIC" then
			res1.best = chooseToxicMove(baseEng, res1.best, cpForUs)
		elseif aiTier == 0 and styles[sIdx] == "DEFENSIVE" then
			res1.best = chooseDefensiveMove(baseEng, res1.best, cpForUs)
		end
	end

	local enemyNonPawnReal, enemyPawnsReal = countEnemyArmy(fen, isOurBlack)
	local plan = {
		myBest = res1.best,
		score = rawScore,
		cpForUs = cpForUs,
		nodes = res1.nodes or 0,
		source = res1.source or "LOCAL",
		usedDepth = res1.usedDepth or effectiveDepth,
		opening = res1.opening,
		cyberChaos = res1.cyberChaos or false,
		enemyBest = nil,
		enemyAlt = nil,
		myFollowUp = nil,
		myBestSan = res1.best,
		enemyBestSan = nil,
		enemyAltSan = nil,
		myFollowUpSan = nil,
		capturedName = nil,
		enemyNonPawn = enemyNonPawnReal,
		enemyPawns = enemyPawnsReal
	}

	local sim = cloneEngineByFen(fen)
	if not sim then
		pcall(function()
			local m1 = Engine.moveFromUci(baseEng, plan.myBest)
			if m1 then plan.myBestSan = Engine.moveToSan(baseEng, m1) end
		end)
		return plan
	end

	pcall(function()
		local m1, san1 = makeVirtualMove(sim, plan.myBest)
		if not m1 then return end
		plan.myBestSan = san1 or plan.myBest
		if plan.myBestSan:find("x") then plan.capturedName = getCapturedPieceName(baseEng, plan.myBest) end

		local fenAfterMy = Engine.getFen(sim)
		local subTier = aiTier
		local subDepth = aiTier == 2 and math.max(8, PSYCHO_DEPTH - 2) or (aiTier == 1 and math.max(7, RAGE_DEPTH - 2) or math.max(4, baseDepth - 2))
		local res2 = analyseUltra(fenAfterMy, subDepth, subTier, aiTier == 2)
		if res2 then
			plan.enemyBest = res2.best
			local m2 = Engine.moveFromUci(sim, plan.enemyBest)
			if m2 then plan.enemyBestSan = Engine.moveToSan(sim, m2) end
		end

		for _, em in ipairs(Engine.legalMoves(sim)) do
			local uci = safeMoveToUci(sim, em)
			if uci and uci ~= plan.enemyBest then
				local san = Engine.moveToSan(sim, em)
				if san:find("x") or san:find("+") or not plan.enemyAlt then
					plan.enemyAlt = uci
					plan.enemyAltSan = san
					if san:find("x") or san:find("+") then break end
				end
			end
		end

		if plan.enemyBest then
			local m2 = makeVirtualMove(sim, plan.enemyBest)
			if m2 then
				local fenAfterEnemy = Engine.getFen(sim)
				local thirdDepth = aiTier == 2 and math.max(7, PSYCHO_DEPTH - 4) or (aiTier == 1 and math.max(6, RAGE_DEPTH - 3) or math.max(3, subDepth - 1))
				local res3 = analyseUltra(fenAfterEnemy, thirdDepth, subTier, aiTier == 2)
				if res3 then
					plan.myFollowUp = res3.best
					local m3 = Engine.moveFromUci(sim, plan.myFollowUp)
					if m3 then plan.myFollowUpSan = Engine.moveToSan(sim, m3) end
				end
			end
		end
	end)

	return plan
end

lastScore = 0
rageIntroSaid = false
psychoIntroSaid = false

local function buildFutureCommentary(plan, plyCount, userFollowed, isAutoBot, isOurBlack)
	local san = plan.myBestSan or plan.myBest
	local swing = plan.score - lastScore
	lastScore = plan.score

	if isPsychoActive then
		local body
		if not psychoIntroSaid then
			body = getPsychoIntro(san)
			psychoIntroSaid = true
		else
			body = getPsychoBattleLine(san, plan.enemyBestSan, plan.myFollowUpSan)
		end
		return san .. " [💀 PSYCHO • D" .. tostring(plan.usedDepth or PSYCHO_DEPTH) .. " ULTRA]", body, "psycho"
	elseif isRageActive then
		psychoIntroSaid = false
		local body
		if not rageIntroSaid then
			body = getRageIntro(san)
			rageIntroSaid = true
		else
			body = getRageBattleLine(san, plan.enemyBestSan, plan.myFollowUpSan)
		end
		local reasonTag = ({queen = "QUEEN LOST", material = "MATERIAL DOWN", score = "BAD EVAL"})[rageReason] or "RAGE"
		return san .. " [RAGE • " .. reasonTag .. " • D" .. tostring(plan.usedDepth or RAGE_DEPTH) .. "]", body, "rage"
	else
		rageIntroSaid = false
		psychoIntroSaid = false
	end


	if styles[sIdx] == "TOXIC" then
		if not toxicIntroSaid then
			toxicIntroSaid = true
			return san .. " [МРАЗЬ-МОД: ON]", getToxicLine("intro", san), "hype"
		end

		local enemyNonPawn = plan.enemyNonPawn or 0
		local enemyPawns = plan.enemyPawns or 0
		local enemyTotal = enemyNonPawn + enemyPawns

		if san:find("#") then
			return san .. " [ШОУ ОКОНЧЕНО]", getToxicLine("finish", san), "hype"
		elseif enemyTotal == 0 then
			return san .. " [ГОЛЫЙ КОРОЛЬ: ЦИРК]", getToxicLine("bareking", san), "hype"
		elseif san:find("=") then
			return san .. " [ЕЩЁ ОДИН ФЕРЗЬ]", getToxicLine("promotion", san), "hype"
		elseif san:find("x") then
			return san .. " [МИНУС " .. string.upper(plan.capturedName or "ФИГУРА") .. "]", getToxicLine("capture", san, plan.capturedName), "hype"
		elseif san:find("+") then
			return san .. " [ШАХ-ПРОГУЛКА]", getToxicLine("check", san), "hype"
		elseif plan.cpForUs >= 250 then
			return san .. " [КОШКА И МЫШЬ]", getToxicLine("advantage", san), "hype"
		else
			return san .. " [МРАЗЬ-МОД]", getToxicLine("advantage", san), "hype"
		end


	elseif styles[sIdx] == "DEFENSIVE" then
		if not defensiveIntroSaid then
			defensiveIntroSaid = true
			return san .. " [КРЕПОСТЬ: ON]", getDefensiveLine("intro", san), "normal"
		end

		if san:find("#") then
			return san .. " [СТЕНА УБИВАЕТ]", "Мат " .. san .. ". Видишь? Крепость не только стоит — она ещё и хоронит штурмовиков.", "hype"
		elseif san == "0-0" or san == "0-0-0" or san == "O-O" or san == "O-O-O" then
			return san .. " [КОРОЛЬ В БУНКЕРЕ]", getDefensiveLine("castle", san), "normal"
		elseif san:find("x") then
			return san .. " [СУШКА: РАЗМЕН]", getDefensiveLine("trade", san), "normal"
		elseif san:find("+") then
			return san .. " [КОНТРУДАР]", getDefensiveLine("counter", san), "danger"
		elseif plan.cpForUs <= -100 then
			return san .. " [ДЕРЖУ УДАР]", getDefensiveLine("hold", san), "danger"
		else
			if math.random() < 0.5 then
				return san .. " [БЕТОННЫЙ ДЕД]", getDefensiveLine("block", san), "normal"
			else
				return san .. " [КРЕПОСТЬ РАСТЁТ]", getDefensiveLine("hold", san), "normal"
			end
		end
	end

	
	local mood = "normal"
	local tag = isAutoBot and "Мой ход" or "План игры"
	if san:find("#") or plan.score >= 9000 then
		mood = "hype"
		tag = "МАТОВАЯ АТАКА!"
	elseif swing >= 170 and plyCount > 4 then
		mood = "hype"
		tag = "Поймал на ошибке!"
	elseif san:find("+") or san:find("x") then
		mood = (plan.cpForUs > 100) and "hype" or "normal"
		tag = san:find("+") and "Шах и давление" or "Тактический удар"
	end

	if isAutoBot then
		local reason = ""
		if san:find("#") then
			reason = "Ставлю финальный мат ходом " .. san .. " — победа за мной!"
		elseif swing >= 170 and plyCount > 4 then
			reason = "Соперник зевнул! Наказываю ходом " .. san .. " и забираю перевес."
		elseif san == "0-0" or san == "0-0-0" or san == "O-O" or san == "O-O-O" then
			reason = "Прячу своего короля в рокировку (" .. san .. ") и подключаю ладью."
		elseif san:find("+") then
			reason = "Даю шах (" .. san .. "), чтобы сбить темп сопернику и перехватить атаку."
		elseif san:find("x") then
			reason = "Забираю фигуру ходом " .. san .. " — упрощаю позицию в свою пользу."
		elseif plyCount < 10 then
			reason = "Развиваю позицию ходом " .. san .. " и беру центр под контроль."
		else
			reason = "Усиливаю давление ходом " .. san .. "."
		end
		local expect = plan.enemyBestSan and (" Жду от него ответ " .. plan.enemyBestSan .. ".") or ""
		return san .. " [" .. tag .. "]", reason .. expect, mood
	end

	local prefix = (userFollowed == true and plyCount > 2 and "Чётко! ") or (userFollowed == false and plyCount > 2 and "Свой ход, перестроил план: ") or ""
	local enemyPart = plan.enemyBestSan and (" Враг ответит " .. plan.enemyBestSan .. ((plan.enemyAltSan and plan.enemyAltSan ~= plan.enemyBestSan) and (" (или рискнёт " .. plan.enemyAltSan .. ")") or "") .. ".") or ""
	local followPart = plan.myFollowUpSan and (" Тогда добиваем ходом " .. plan.myFollowUpSan .. "!") or ""

	return san .. " [" .. tag .. "]", prefix .. "Идём " .. san .. "." .. enemyPart .. followPart, mood
end

sandboxWin = Instance.new("Frame", hudGui)
sandboxWin.Name = "LobbyChessSandbox"
sandboxWin.Size = UDim2.new(0, 430, 0, 535)
sandboxWin.Position = UDim2.new(0.5, -215, 0.5, -250)
sandboxWin.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
sandboxWin.BorderColor3 = Color3.fromRGB(0, 230, 130)
sandboxWin.BorderSizePixel = 2
sandboxWin.Active, sandboxWin.Draggable = true, true
sandboxWin.Visible = false
sandboxWin.ZIndex = 70

sbHeader = Instance.new("TextLabel", sandboxWin)
sbHeader.Size = UDim2.new(1, -34, 0, 30)
sbHeader.Position = UDim2.new(0, 8, 0, 0)
sbHeader.BackgroundTransparency = 1
sbHeader.TextXAlignment = Enum.TextXAlignment.Left
sbHeader.Text = "♟ ВЫМЫШЛЕННЫЕ ШАХМАТЫ / AI DUEL LAB"
sbHeader.TextColor3 = Color3.fromRGB(0, 245, 140)
sbHeader.Font, sbHeader.TextSize = Enum.Font.Code, 12
sbHeader.ZIndex = 71

sbClose = Instance.new("TextButton", sandboxWin)
sbClose.Size = UDim2.new(0, 26, 0, 26)
sbClose.Position = UDim2.new(1, -28, 0, 2)
sbClose.BackgroundColor3 = Color3.fromRGB(140, 35, 35)
sbClose.Text = "X"
sbClose.TextColor3 = Color3.new(1, 1, 1)
sbClose.Font, sbClose.TextSize = Enum.Font.Code, 13
sbClose.ZIndex = 71

sbBoard = Instance.new("Frame", sandboxWin)
sbBoard.Size = UDim2.new(0, 336, 0, 336)
sbBoard.Position = UDim2.new(0, 12, 0, 34)
sbBoard.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
sbBoard.ZIndex = 71

sbInfo = Instance.new("TextLabel", sandboxWin)
sbInfo.Size = UDim2.new(0, 70, 0, 336)
sbInfo.Position = UDim2.new(0, 354, 0, 34)
sbInfo.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
sbInfo.BorderColor3 = Color3.fromRGB(65, 70, 85)
sbInfo.TextWrapped = true
sbInfo.TextYAlignment = Enum.TextYAlignment.Top
sbInfo.TextXAlignment = Enum.TextXAlignment.Left
sbInfo.TextColor3 = Color3.fromRGB(210, 235, 220)
sbInfo.Font, sbInfo.TextSize = Enum.Font.Code, 10
sbInfo.Text = "WHITE:\nARCHITECT\n\nBLACK:\nzrzock\n\nCloud:\nwaiting"
sbInfo.ZIndex = 71

sbReset = Instance.new("TextButton", sandboxWin)
sbReset.Size = UDim2.new(0, 128, 0, 30)
sbReset.Position = UDim2.new(0, 12, 0, 378)
sbReset.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
sbReset.BorderColor3 = Color3.fromRGB(80, 80, 95)
sbReset.Text = "НОВАЯ ПАРТИЯ"
sbReset.TextColor3 = Color3.new(1, 1, 1)
sbReset.Font, sbReset.TextSize = Enum.Font.Code, 10
sbReset.ZIndex = 71

sbDuel = Instance.new("TextButton", sandboxWin)
sbDuel.Size = UDim2.new(0, 138, 0, 30)
sbDuel.Position = UDim2.new(0, 146, 0, 378)
sbDuel.BackgroundColor3 = Color3.fromRGB(60, 28, 85)
sbDuel.BorderColor3 = Color3.fromRGB(190, 0, 255)
sbDuel.Text = "ИИ vs ИИ: ВЫКЛ"
sbDuel.TextColor3 = Color3.new(1, 1, 1)
sbDuel.Font, sbDuel.TextSize = Enum.Font.Code, 10
sbDuel.ZIndex = 71

sbAuto = Instance.new("TextButton", sandboxWin)
sbAuto.Size = UDim2.new(0, 128, 0, 30)
sbAuto.Position = UDim2.new(0, 290, 0, 378)
sbAuto.BackgroundColor3 = Color3.fromRGB(35, 45, 60)
sbAuto.BorderColor3 = Color3.fromRGB(80, 160, 220)
sbAuto.Text = "АВТО-ТЕСТ: ВЫКЛ"
sbAuto.TextColor3 = Color3.new(1, 1, 1)
sbAuto.Font, sbAuto.TextSize = Enum.Font.Code, 10
sbAuto.ZIndex = 71

sbCloudBtn = Instance.new("TextButton", sandboxWin)
sbCloudBtn.Size = UDim2.new(0, 128, 0, 30)
sbCloudBtn.Position = UDim2.new(0, 12, 0, 414)
sbCloudBtn.BackgroundColor3 = Color3.fromRGB(25, 70, 55)
sbCloudBtn.BorderColor3 = Color3.fromRGB(0, 220, 130)
sbCloudBtn.Text = "CLOUD: ON"
sbCloudBtn.TextColor3 = Color3.new(1, 1, 1)
sbCloudBtn.Font, sbCloudBtn.TextSize = Enum.Font.Code, 10
sbCloudBtn.ZIndex = 71

sbDump = Instance.new("TextButton", sandboxWin)
sbDump.Size = UDim2.new(0, 138, 0, 30)
sbDump.Position = UDim2.new(0, 146, 0, 414)
sbDump.BackgroundColor3 = Color3.fromRGB(70, 50, 25)
sbDump.BorderColor3 = Color3.fromRGB(255, 180, 60)
sbDump.Text = "LOG BUGS"
sbDump.TextColor3 = Color3.new(1, 1, 1)
sbDump.Font, sbDump.TextSize = Enum.Font.Code, 10
sbDump.ZIndex = 71

sbStop = Instance.new("TextButton", sandboxWin)
sbStop.Size = UDim2.new(0, 128, 0, 30)
sbStop.Position = UDim2.new(0, 290, 0, 414)
sbStop.BackgroundColor3 = Color3.fromRGB(95, 30, 35)
sbStop.BorderColor3 = Color3.fromRGB(255, 70, 80)
sbStop.Text = "СТОП БОЙ"
sbStop.TextColor3 = Color3.new(1, 1, 1)
sbStop.Font, sbStop.TextSize = Enum.Font.Code, 10
sbStop.ZIndex = 71

sbStatus = Instance.new("TextLabel", sandboxWin)
sbStatus.Size = UDim2.new(1, -24, 0, 50)
sbStatus.Position = UDim2.new(0, 12, 0, 452)
sbStatus.BackgroundTransparency = 1
sbStatus.TextXAlignment = Enum.TextXAlignment.Left
sbStatus.TextYAlignment = Enum.TextYAlignment.Top
sbStatus.TextWrapped = true
sbStatus.Text = "Твой ход (Белые). Можно включить бой двух ИИ."
sbStatus.TextColor3 = Color3.fromRGB(200, 230, 210)
sbStatus.Font, sbStatus.TextSize = Enum.Font.Code, 11
sbStatus.ZIndex = 71

pieceSymbols = {
	P = "♙", N = "♘", B = "♗", R = "♖", Q = "♕", K = "♔",
	p = "♟", n = "♞", b = "♝", r = "♜", q = "♛", k = "♚"
}

sbEngine = Engine.new()
sbSelectedAlg = nil
sbThinking = false
sbGameOver = false
sbCells = {}
sbLastFrom, sbLastTo = nil, nil
sbMoveLog = {}
sbLastPlan = nil
sbGamesPlayed = 0
sbLastEndReason = nil

filesArr = {"a", "b", "c", "d", "e", "f", "g", "h"}
for row = 1, 8 do
	for col = 1, 8 do
		local rank = 9 - row
		local alg = filesArr[col] .. tostring(rank)
		local btn = Instance.new("TextButton", sbBoard)
		btn.Size = UDim2.new(0.125, 0, 0.125, 0)
		btn.Position = UDim2.new((col - 1) * 0.125, 0, (row - 1) * 0.125, 0)
		btn.BorderSizePixel = 0
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 26
		btn.Text = ""
		btn.ZIndex = 72
		sbCells[alg] = {btn = btn, isLight = ((row + col) % 2 == 0)}
	end
end

local function getPieceAtFen(fen, alg)
	local boardStr = fen:match("^([^%s]+)") or ""
	local f = alg:sub(1, 1):byte() - 96
	local r = tonumber(alg:sub(2, 2))
	local ranks = {}
	for rStr in boardStr:gmatch("[^/]+") do table.insert(ranks, rStr) end
	local rowStr = ranks[9 - r] or ""
	local fileIdx = 1
	for i = 1, #rowStr do
		local ch = rowStr:sub(i, i)
		local n = tonumber(ch)
		if n then
			fileIdx += n
		else
			if fileIdx == f then return ch end
			fileIdx += 1
		end
	end
	return nil
end

local function refreshSandboxBoard()
	local fen = Engine.getFen(sbEngine)
	local boardStr = fen:match("^([^%s]+)") or ""
	local ranks = {}
	for rStr in boardStr:gmatch("[^/]+") do table.insert(ranks, rStr) end

	for rIdx = 1, 8 do
		local rankNum = 9 - rIdx
		local str = ranks[rIdx] or "8"
		local fileIdx = 1
		for i = 1, #str do
			local ch = str:sub(i, i)
			local emptyCount = tonumber(ch)
			if emptyCount then
				for _ = 1, emptyCount do
					local alg = filesArr[fileIdx] .. tostring(rankNum)
					local cell = sbCells[alg]
					if cell then
						cell.btn.Text = ""
						cell.btn.BackgroundColor3 = cell.isLight and Color3.fromRGB(222, 227, 230) or Color3.fromRGB(115, 149, 178)
					end
					fileIdx += 1
				end
			else
				local alg = filesArr[fileIdx] .. tostring(rankNum)
				local cell = sbCells[alg]
				if cell then
					cell.btn.Text = pieceSymbols[ch] or ch
					cell.btn.TextColor3 = ch:match("%u") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(20, 22, 28)
					cell.btn.TextStrokeTransparency = ch:match("%u") and 0.35 or 0.85
					cell.btn.BackgroundColor3 = cell.isLight and Color3.fromRGB(222, 227, 230) or Color3.fromRGB(115, 149, 178)
				end
				fileIdx += 1
			end
		end
	end

	if sbLastFrom and sbCells[sbLastFrom] then sbCells[sbLastFrom].btn.BackgroundColor3 = Color3.fromRGB(185, 202, 105) end
	if sbLastTo and sbCells[sbLastTo] then sbCells[sbLastTo].btn.BackgroundColor3 = Color3.fromRGB(205, 210, 106) end
	if sbSelectedAlg and sbCells[sbSelectedAlg] then sbCells[sbSelectedAlg].btn.BackgroundColor3 = Color3.fromRGB(80, 215, 130) end

	local side = getFenSide(fen)
	local pieces = countPiecesFromFen(fen)
	local last = sbMoveLog[#sbMoveLog] or "-"
	sbInfo.Text = string.format("WHITE:\nARCHITECT\n%s\n\nBLACK:\nzrzock\n%s\n\nPLY: %d\nPCS: %d\nSRC: %s\nLAST:\n%s", sbDuelMood.w == 2 and "PSYCHO" or (sbDuelMood.w == 1 and "RAGE" or "CALM"), sbDuelMood.b == 2 and "PSYCHO" or (sbDuelMood.b == 1 and "RAGE" or "CALM"), sbPlyCount, pieces, sbLastCloudSource, last)
end

local function resetSandboxState(keepAuto)
	sbGeneration += 1
	setAiTier(0)
	sbEngine = Engine.new()
	sbSelectedAlg, sbLastFrom, sbLastTo, sbThinking, sbGameOver = nil, nil, nil, false, false
	sbPlyCount = 0
	sbRepetition = {}
	sbHalfmoveClock = 0
	sbMoveLog = {}
	sbLastPlan = nil
	sbLastEndReason = nil
	sbDuelMood = {w = 0, b = 0}
	rageIntroSaid = false
	psychoIntroSaid = false
	toxicIntroSaid = false
	defensiveIntroSaid = false
	if not keepAuto then
		aiVsAiRunning = false
		autoTestRunning = false
		sbDuel.Text = "ИИ vs ИИ: ВЫКЛ"
		sbAuto.Text = "АВТО-ТЕСТ: ВЫКЛ"
	end
	sbStatus.Text = aiVsAiRunning and "Новая автопартия. Белые думают..." or "Твой ход (Белые)."
	refreshSandboxBoard()
end

local function recordSandboxPosition()
	local fen = Engine.getFen(sbEngine)
	local key = fen:match("^(%S+%s+%S+%s+%S+%s+%S+)") or fen
	sbRepetition[key] = (sbRepetition[key] or 0) + 1
	local half = tonumber(fen:match("%S+%s+%S+%s+%S+%s+%S+%s+(%d+)")) or 0
	sbHalfmoveClock = half
	return sbRepetition[key], half
end

local startAiVsAiLoop

local function finishSandboxGame(reason, lastSan, winnerSide)
	if sbGameOver then return true end
	sbGameOver = true
	aiVsAiRunning = false
	sbDuel.Text = "ИИ vs ИИ: ВЫКЛ"
	sbLastEndReason = reason
	setAiTier(0)
	local fen = Engine.getFen(sbEngine)
	if reason == "MATE" then
		if winnerSide == "w" then
			sbStatus.Text = "МАТ! Победили белые / Архитектор."
			sayLive("AI DUEL • Мат белых", "Архитектор добил чёрного короля. FEN сохранён в статусе теста.", "hype")
		else
			sbStatus.Text = "МАТ! Победил zrzock / чёрные."
			sayLive("AI DUEL • Мат чёрных", "zrzock пережил давление и поставил мат. Вот это уже был киберпсихоз.", "psycho")
		end
	elseif reason == "STALEMATE" then
		sbStatus.Text = "ПАТ! Ничья. Авто-тест поймал мирный исход."
		sayLive("AI DUEL • Пат", "Оба ИИ довели позицию до пата. Для тестера это полезный кейс.", "normal")
	elseif reason == "REPETITION" then
		sbStatus.Text = "ТРОЕКРАТНОЕ ПОВТОРЕНИЕ! Ничья."
		sayLive("AI DUEL • Повторение", "Позиция повторилась три раза. Проверяем, что игра корректно фиксирует ничью.", "normal")
	elseif reason == "FIFTY_MOVE" then
		sbStatus.Text = "ПРАВИЛО 50 ХОДОВ! Ничья."
		sayLive("AI DUEL • 50 ходов", "Сработало правило 50 ходов. Отличный эндшпильный стресс-тест.", "normal")
	elseif reason == "INSUFFICIENT" then
		sbStatus.Text = "НЕДОСТАТОЧНО МАТЕРИАЛА! Ничья."
		sayLive("AI DUEL • Материал", "На доске недостаточно материала для мата. Фиксирую ничью.", "normal")
	else
		sbStatus.Text = "ПАРТИЯ ОСТАНОВЛЕНА: " .. tostring(reason)
	end
	logBug("SANDBOX_GAME_END", fen, "reason=" .. tostring(reason) .. ", lastSan=" .. tostring(lastSan))
	if autoTestRunning then
		local gen = sbGeneration
				task.delay(3, function()
			if autoTestRunning and sandboxWin.Visible and sbGeneration == gen then
				sbGamesPlayed += 1
				resetSandboxState(true)
				aiVsAiRunning = true
				sbDuel.Text = "ИИ vs ИИ: ВКЛ"
				startAiVsAiLoop()
			end
		end)
	end
	return true
end

local function hasInsufficientMaterial(fen)
	local white, black = parseBoardMaterial(fen)
	local wMinor = white.n + white.b
	local bMinor = black.n + black.b
	local wHeavy = white.p + white.r + white.q
	local bHeavy = black.p + black.r + black.q
	if wHeavy == 0 and bHeavy == 0 then
		if wMinor == 0 and bMinor == 0 then return true end
		if wMinor <= 1 and bMinor == 0 then return true end
		if bMinor <= 1 and wMinor == 0 then return true end
	end
	return false
end

local function checkSandboxEnd(lastSan)
	local fen = Engine.getFen(sbEngine)
	local legal = safeEngineCall("SANDBOX_LEGAL_MOVES", fen, Engine.legalMoves, sbEngine) or {}
	if #legal == 0 then
		local isMate = lastSan and lastSan:find("#") ~= nil
		if isMate then
			local moverIsWhite = (getFenSide(fen) == "b")
			return finishSandboxGame("MATE", lastSan, moverIsWhite and "w" or "b")
		end
		return finishSandboxGame("STALEMATE", lastSan, nil)
	end
	local repeats, half = recordSandboxPosition()
	if repeats >= 3 then return finishSandboxGame("REPETITION", lastSan, nil) end
	if half >= 100 then return finishSandboxGame("FIFTY_MOVE", lastSan, nil) end
	if hasInsufficientMaterial(fen) then return finishSandboxGame("INSUFFICIENT", lastSan, nil) end
	return false
end

local function applySandboxMove(uci, actorName)
	local fenBefore = Engine.getFen(sbEngine)
	local move, san = makeVirtualMove(sbEngine, uci)
	if not move then
		logBug("SANDBOX_ILLEGAL_OR_FAILED_MOVE", fenBefore, tostring(actorName) .. " uci=" .. tostring(uci))
		sbStatus.Text = "BUG: движок не принял ход " .. tostring(uci) .. ". FEN записан."
		return false
	end
	sbPlyCount += 1
	sbLastFrom, sbLastTo = uci:sub(1, 2), uci:sub(3, 4)
	table.insert(sbMoveLog, string.format("%d.%s %s", math.ceil(sbPlyCount / 2), getFenSide(fenBefore) == "w" and "W" or "B", san or uci))
	if #sbMoveLog > 12 then table.remove(sbMoveLog, 1) end
	refreshSandboxBoard()
	checkSandboxEnd(san)
	return true, san
end

local function duelSay(side, san, plan, mood)
	local name = side == "w" and "АРХИТЕКТОР" or "zrzock"
	local title = string.format("%s • %s", name, san or "?")
	local body
	if mood == 2 then
		body = side == "w" and ("Киберпсихоз белых: вариантов нет, значит считаю всё. " .. tostring(san) .. ".") or getPsychoBattleLine(san, plan and plan.enemyBestSan, plan and plan.myFollowUpSan)
	elseif mood == 1 then
		body = side == "w" and ("Позиция трещит. Перехожу на максимальную точность: " .. tostring(san) .. ".") or getRageBattleLine(san, plan and plan.enemyBestSan, plan and plan.myFollowUpSan)
	else
		local src = plan and plan.source or "LOCAL"
		body = string.format("Ход %s. Источник: %s. Ответ соперника: %s.", tostring(san), tostring(src), tostring(plan and plan.enemyBestSan or "..."))
	end
	sayLive(title, body, mood == 2 and "psycho" or (mood == 1 and "rage" or "normal"))
end

local function chooseDuelMove(side, fen)
	local isBlack = side == "b"
	local baseDepth = depths[dIdx] or 8
	local tier = sbDuelMood[side] or 0
	local res = analyseUltra(fen, baseDepth, tier, true)
	if not res then return nil end
	local cpForUs = res.score or 0
	local disaster = checkDisasterCondition(fen, isBlack, cpForUs)
	local psycho = checkPsychoCondition(fen, isBlack, cpForUs) or cpForUs <= -9000
	if psycho then
		sbDuelMood[side] = 2
		res = analyseDeep(fen, PSYCHO_DEPTH) or res
		cpForUs = res.score or cpForUs
		if cpForUs <= -600 then
			res.best = chooseCyberChaosMove(sbEngine, res.best, cpForUs, isBlack)
			res.cyberChaos = true
		end
	elseif disaster then
		sbDuelMood[side] = 1
		res = analyseUltra(fen, RAGE_DEPTH, 1, true) or res
	else
		sbDuelMood[side] = 0
		if side == "w" then
			res.best = res.best
		else
			if styles[sIdx] == "TOXIC" then res.best = chooseToxicMove(sbEngine, res.best, cpForUs)
			elseif styles[sIdx] == "DEFENSIVE" then res.best = chooseDefensiveMove(sbEngine, res.best, cpForUs) end
		end
	end
	sbLastCloudSource = res.source or "LOCAL"
	local plan = {myBest = res.best, myBestSan = res.best, score = res.score or 0, cpForUs = cpForUs, source = res.source, usedDepth = res.usedDepth, cyberChaos = res.cyberChaos}
	pcall(function()
		local m = Engine.moveFromUci(sbEngine, res.best)
		if m then plan.myBestSan = Engine.moveToSan(sbEngine, m) end
	end)
	return plan
end

startAiVsAiLoop = function()
	local gen = sbGeneration
	task.spawn(function()
		while aiVsAiRunning and sandboxWin.Visible and not sbGameOver and sbGeneration == gen do
			if sbThinking then task.wait(0.05) continue end
			sbThinking = true
			local fen = Engine.getFen(sbEngine)
			local side = getFenSide(fen)
			sbStatus.Text = (side == "w" and "Белые / Архитектор думают..." or "Чёрные / zrzock думает...")
			local plan = chooseDuelMove(side, fen)
			if plan and plan.myBest then
				sbLastPlan = plan
				local delay = (sbDuelMood[side] == 2) and 0.15 or (sbDuelMood[side] == 1 and 0.25 or 0.45)
				task.wait(delay)
				if aiVsAiRunning and not sbGameOver and sbGeneration == gen then
					local ok, san = applySandboxMove(plan.myBest, side == "w" and "WHITE_ARCHITECT" or "BLACK_ZRZOCK")
					if ok then duelSay(side, san, plan, sbDuelMood[side] or 0) end
				end
			else
				logBug("AI_DUEL_NO_MOVE", fen, "side=" .. side)
				sbStatus.Text = "BUG: ИИ не нашёл ход. FEN записан."
				aiVsAiRunning = false
			end
			sbThinking = false
			task.wait(0.05)
		end
		sbThinking = false
	end)
end

for alg, cell in pairs(sbCells) do
	cell.btn.MouseButton1Click:Connect(function()
		if aiVsAiRunning or sbThinking or sbGameOver then return end
		local fen = Engine.getFen(sbEngine)
		if getFenSide(fen) ~= "w" then return end
		if not sbSelectedAlg then
			local pieceCh = getPieceAtFen(fen, alg)
			if pieceCh and pieceCh:match("%u") then
				sbSelectedAlg = alg
				refreshSandboxBoard()
			end
		else
			if sbSelectedAlg == alg then
				sbSelectedAlg = nil
				refreshSandboxBoard()
				return
			end
			local tryUci = sbSelectedAlg .. alg
			local moved = nil
			for _, m in ipairs(Engine.legalMoves(sbEngine)) do
				local u = safeMoveToUci(sbEngine, m)
				if u and u:sub(1, 4) == tryUci then
					if #u >= 5 then
						if u:sub(5, 5) == "q" then moved = m break end
					else
						moved = m
						break
					end
				end
			end
			if moved then
				local uci = safeMoveToUci(sbEngine, moved)
				local san = Engine.moveToSan(sbEngine, moved)
				applySandboxMove(uci, "HUMAN_WHITE")
				sbSelectedAlg = nil
				if sbGameOver then return end
				sbThinking = true
				sbStatus.Text = "zrzock думает..."
				task.spawn(function()
					task.wait(math.random(4, 9) / 10)
					if sbGameOver or aiVsAiRunning then sbThinking = false return end
					local curFen = Engine.getFen(sbEngine)
					local plan = predictFutureTree(sbEngine, curFen, depths[dIdx], true, true)
					if plan and plan.myBest then
						local ok, bSan = applySandboxMove(plan.myBest, "BLACK_ZRZOCK")
						if ok then
							if isPsychoActive then
								sayLive("💀 PSYCHO • " .. bSan, getPsychoBattleLine(bSan, plan.enemyBestSan, plan.myFollowUpSan), "psycho")
							elseif isRageActive then
								sayLive("RAGE • " .. bSan, getRageBattleLine(bSan, plan.enemyBestSan, plan.myFollowUpSan), "rage")
							else
								sayLive("Мой ход: " .. bSan, "Ты пошёл " .. san .. ", а я отвечаю " .. bSan .. ". Твоя очередь.", "normal")
							end
						end
					end
					sbThinking = false
					if not sbGameOver then sbStatus.Text = "Твой ход (Белые)" end
				end)
			else
				sbSelectedAlg = nil
				refreshSandboxBoard()
			end
		end
	end)
end

sbReset.MouseButton1Click:Connect(function()
	resetSandboxState(false)
	sayLive("Новая партия 1 на 1!", "Доска сброшена. Делай первый ход белыми или включай AI DUEL.", "normal")
end)

sbDuel.MouseButton1Click:Connect(function()
	if aiVsAiRunning then
		aiVsAiRunning = false
		sbDuel.Text = "ИИ vs ИИ: ВЫКЛ"
		sbStatus.Text = "Бой остановлен. Можно продолжить руками за белых."
	else
		resetSandboxState(true)
		aiVsAiRunning = true
		sbDuel.Text = "ИИ vs ИИ: ВКЛ"
		sbStatus.Text = "БОЙ ИИ vs ИИ: Архитектор против zrzock."
		sayLive("AI DUEL START", "Белые считают холодно. Чёрные могут уйти в киберпсихоз. Логи багов пишутся автоматически.", "hype")
		startAiVsAiLoop()
	end
end)

sbAuto.MouseButton1Click:Connect(function()
	autoTestRunning = not autoTestRunning
	sbAuto.Text = autoTestRunning and "АВТО-ТЕСТ: ВКЛ" or "АВТО-ТЕСТ: ВЫКЛ"
	if autoTestRunning and not aiVsAiRunning then
		resetSandboxState(true)
		aiVsAiRunning = true
		sbDuel.Text = "ИИ vs ИИ: ВКЛ"
		startAiVsAiLoop()
	end
end)

sbCloudBtn.MouseButton1Click:Connect(function()
	CLOUD_ENABLED = not CLOUD_ENABLED
	sbCloudBtn.Text = CLOUD_ENABLED and "CLOUD: ON" or "CLOUD: OFF"
	sbCloudBtn.BackgroundColor3 = CLOUD_ENABLED and Color3.fromRGB(25, 70, 55) or Color3.fromRGB(55, 55, 60)
end)

sbDump.MouseButton1Click:Connect(function()
	local fen = Engine.getFen(sbEngine)
	logBug("MANUAL_FEN_DUMP", fen, "last=" .. tostring(sbMoveLog[#sbMoveLog]) .. ", bugs=" .. tostring(#sbBugLines))
	sbStatus.Text = "FEN и лог сохранены в " .. BUG_LOG_FILE .. " / warn console."
end)

sbStop.MouseButton1Click:Connect(function()
	aiVsAiRunning = false
	autoTestRunning = false
	sbThinking = false
	sbDuel.Text = "ИИ vs ИИ: ВЫКЛ"
	sbAuto.Text = "АВТО-ТЕСТ: ВЫКЛ"
	sbStatus.Text = "Бой и авто-тест остановлены."
end)

sbClose.MouseButton1Click:Connect(function()
	aiVsAiRunning = false
	autoTestRunning = false
	sbThinking = false
	setAiTier(0)
	sandboxWin.Visible = false
end)
btnLobbyGame.MouseButton1Click:Connect(function()
	sandboxWin.Visible = not sandboxWin.Visible
	if sandboxWin.Visible then
		refreshSandboxBoard()
		sayLive("Тренировка / AI DUEL", "Можно играть самому или смотреть бой двух ИИ на воображаемой доске.", "normal")
	else
		aiVsAiRunning = false
		autoTestRunning = false
		setAiTier(0)
	end
end)

boardHooksReady = false
boardGui, squaresFolder, moveList = nil, nil, nil
evalWhite, evalLbl = nil, nil
arrowMyBest, arrowEnemy1, arrowEnemyAlt, arrowMyNext = nil, nil, nil, nil

local function createArrowVisual(parent, color, thickness, zBase)
	local bFrom = Instance.new("Frame", parent)
	bFrom.BackgroundColor3 = color
	bFrom.BackgroundTransparency = 0.72
	bFrom.BorderSizePixel = 0
	bFrom.Size = UDim2.new(0.125, 0, 0.125, 0)
	bFrom.ZIndex = zBase
	bFrom.Visible = false

	local bTo = Instance.new("Frame", parent)
	bTo.BackgroundColor3 = color
	bTo.BackgroundTransparency = 0.62
	bTo.BorderSizePixel = 0
	bTo.Size = UDim2.new(0.125, 0, 0.125, 0)
	bTo.ZIndex = zBase
	bTo.Visible = false

	local line = Instance.new("Frame", parent)
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.BackgroundColor3 = color
	line.BackgroundTransparency = 0.25
	line.BorderSizePixel = 0
	line.ZIndex = zBase + 1
	line.Visible = false
	Instance.new("UICorner", line).CornerRadius = UDim.new(1, 0)

	local head = Instance.new("Frame", parent)
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	head.Size = UDim2.new(0, thickness + 9, 0, thickness + 9)
	head.BackgroundColor3 = color
	head.BackgroundTransparency = 0.12
	head.BorderSizePixel = 0
	head.ZIndex = zBase + 2
	head.Visible = false
	Instance.new("UICorner", head).CornerRadius = UDim.new(1, 0)

	return {from = bFrom, to = bTo, line = line, head = head, thick = thickness}
end

local function ensureMatchBoardAttached()
	if boardHooksReady and boardGui and boardGui.Parent then return true end
	local cUI = pGui:FindFirstChild("ChessUI")
	local root = cUI and cUI:FindFirstChild("Root")
	local brd = root and root:FindFirstChild("Board")
	local sqs = brd and brd:FindFirstChild("Squares")
	local rCard = root and root:FindFirstChild("RightCard")
	local mvs = rCard and rCard:FindFirstChild("Moves")
	local mList = mvs and mvs:FindFirstChild("MoveList")

	if not (brd and sqs and mList and sqs:FindFirstChild("S1")) then
		return false
	end

	boardGui, squaresFolder, moveList = brd, sqs, mList

	local oldOv = boardGui:FindFirstChild("AIOverlay")
	if oldOv then oldOv:Destroy() end
	local oldEb = boardGui:FindFirstChild("AIEvalBar")
	if oldEb then oldEb:Destroy() end

	local overlay = Instance.new("Frame", boardGui)
	overlay.Name = "AIOverlay"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundTransparency = 1
	overlay.ZIndex = 50

	arrowMyBest   = createArrowVisual(overlay, Color3.fromRGB(0, 240, 125), 8, 54)
	arrowEnemy1   = createArrowVisual(overlay, Color3.fromRGB(255, 65, 75), 6, 51)
	arrowEnemyAlt = createArrowVisual(overlay, Color3.fromRGB(255, 175, 40), 5, 50)
	arrowMyNext   = createArrowVisual(overlay, Color3.fromRGB(50, 195, 255), 5, 52)

	local evalBg = Instance.new("Frame", boardGui)
	evalBg.Name = "AIEvalBar"
	evalBg.Size = UDim2.new(0, 18, 1, 0)
	evalBg.Position = UDim2.new(0, -24, 0, 0)
	evalBg.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	evalBg.BorderColor3 = Color3.fromRGB(90, 90, 90)
	evalBg.BorderSizePixel = 1

	evalWhite = Instance.new("Frame", evalBg)
	evalWhite.Size = UDim2.new(1, 0, 0.5, 0)
	evalWhite.Position = UDim2.new(0, 0, 0.5, 0)
	evalWhite.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
	evalWhite.BorderSizePixel = 0

	evalLbl = Instance.new("TextLabel", evalBg)
	evalLbl.Size = UDim2.new(1, 14, 0, 20)
	evalLbl.Position = UDim2.new(0, -7, 0.5, -10)
	evalLbl.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	evalLbl.TextColor3 = Color3.new(1, 1, 1)
	evalLbl.Font = Enum.Font.Code
	evalLbl.TextSize = 10
	evalLbl.Text = "0.0"

	boardHooksReady = true
	return true
end

local function isBoardFlipped()
	local s1 = squaresFolder and squaresFolder:FindFirstChild("S1")
	return (s1 and s1.Position.Y.Scale < 0.5) or false
end

filesMap = {a = 1, b = 2, c = 3, d = 4, e = 5, f = 6, g = 7, h = 8}
local function getSquareInfo(alg)
	if not squaresFolder then return nil, nil end
	local f = filesMap[alg:sub(1, 1):lower()]
	local r = tonumber(alg:sub(2, 2))
	if not (f and r) then return nil, nil end

	local idx = (r - 1) * 8 + f
	local sqObj = squaresFolder:FindFirstChild("S" .. idx)
	local flipped = isBoardFlipped()
	local col = flipped and (8 - f) or (f - 1)
	local row = flipped and (r - 1) or (8 - r)
	return sqObj, Vector2.new(col * 0.125, row * 0.125)
end

local function setArrow(vis, uci, showBoxes)
	if not vis then return end
	if not uci or #uci < 4 then
		vis.from.Visible, vis.to.Visible, vis.line.Visible, vis.head.Visible = false, false, false, false
		return
	end
	local _, p1 = getSquareInfo(uci:sub(1, 2))
	local _, p2 = getSquareInfo(uci:sub(3, 4))
	if not (p1 and p2) then return end

	vis.from.Position = UDim2.new(p1.X, 0, p1.Y, 0)
	vis.to.Position = UDim2.new(p2.X, 0, p2.Y, 0)
	vis.from.Visible, vis.to.Visible = showBoxes, showBoxes

	local bSize = boardGui.AbsoluteSize
	local c1 = Vector2.new((p1.X + 0.0625) * bSize.X, (p1.Y + 0.0625) * bSize.Y)
	local c2 = Vector2.new((p2.X + 0.0625) * bSize.X, (p2.Y + 0.0625) * bSize.Y)
	local diff = c2 - c1
	local mid = (c1 + c2) / 2

	vis.line.Position = UDim2.new(0, mid.X, 0, mid.Y)
	vis.line.Size = UDim2.new(0, diff.Magnitude, 0, vis.thick)
	vis.line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
	vis.line.Visible = true
	vis.head.Position = UDim2.new(0, c2.X, 0, c2.Y)
	vis.head.Visible = true
end

local function updateEvalBar(cpScore, isBlackTurn)
	if not (evalWhite and evalLbl) then return end
	local whiteCp = isBlackTurn and -cpScore or cpScore
	local pct = math.clamp(0.5 + (whiteCp / 1200), 0.05, 0.95)
	evalWhite.Size = UDim2.new(1, 0, pct, 0)
	evalWhite.Position = UDim2.new(0, 0, 1 - pct, 0)
	evalLbl.Text = (math.abs(whiteCp) >= 9000) and (whiteCp > 0 and "+M" or "-M") or string.format("%+.1f", whiteCp / 100)
end

local function buildCurrentEngine()
	local eng = Engine.new()
	local plies = {}
	for _, row in ipairs(moveList:GetChildren()) do
		if row:IsA("GuiObject") then
			for _, lbl in ipairs(row:GetDescendants()) do
				if lbl:IsA("TextLabel") or lbl:IsA("TextButton") then
					local idx = tonumber(lbl.Name:match("^Ply(%d+)$"))
					local san = normalizeSan(lbl.Text)
					if idx and san ~= "" and san ~= "..." then
						local hasIcon = false
						for _, ch in ipairs(lbl.Parent:GetDescendants()) do
							if ch:IsA("ImageLabel") and ch.Visible and ch.Image ~= "" then hasIcon = true break end
						end
						table.insert(plies, {idx = idx, san = san, hasIcon = hasIcon})
					end
				end
			end
		end
	end
	table.sort(plies, function(a, b) return a.idx < b.idx end)

	for _, step in ipairs(plies) do
		local matched = nil
		for _, m in ipairs(Engine.legalMoves(eng)) do
			local mSan = Engine.moveToSan(eng, m):gsub("[+#!?]", ""):gsub("O%-O%-O", "0-0-0"):gsub("O%-O", "0-0")
			if not step.hasIcon and mSan == step.san then matched = m break
			elseif step.hasIcon and mSan:gsub("^[NBRQK]", "") == step.san and mSan:match("^[NBRQK]") then matched = m break end
		end
		if not matched then
			for _, m in ipairs(Engine.legalMoves(eng)) do
				local mSan = Engine.moveToSan(eng, m):gsub("[+#!?]", ""):gsub("O%-O%-O", "0-0-0"):gsub("O%-O", "0-0")
				if mSan == step.san or mSan:gsub("^[NBRQK]", "") == step.san then matched = m break end
			end
		end
		if matched then Engine.makeMove(eng, matched) end
	end
	return eng, #plies, plies[#plies]
end

lastCursorPos = Vector2.new(600, 500)
local function humanClickSquare(alg)
	local sqObj = getSquareInfo(alg)
	if not sqObj then return end
	local targetPos = sqObj.AbsolutePosition + (sqObj.AbsoluteSize / 2) + guiSvc:GetGuiInset() + Vector2.new(math.random(-6, 6), math.random(-6, 6))
	local steps = math.random(6, 10)
	local arcOffset = Vector2.new(math.random(-18, 18), math.random(-18, 18))
	for i = 1, steps do
		local t = i / steps
		local smoothT = t * t * (3 - 2 * t)
		local cur = lastCursorPos:Lerp(targetPos, smoothT) + math.sin(t * math.pi) * arcOffset
		vim:SendMouseMoveEvent(cur.X, cur.Y, game)
		task.wait(0.012)
	end
	lastCursorPos = targetPos
	vim:SendMouseButtonEvent(targetPos.X, targetPos.Y, 0, true, game, 1)
	task.wait(math.random(3, 6) / 100)
	vim:SendMouseButtonEvent(targetPos.X, targetPos.Y, 0, false, game, 1)
end

promotionPieceMap = {
	q = {"queen", "q", "ферзь"},
	r = {"rook", "r", "ладья"},
	b = {"bishop", "b", "слон"},
	n = {"knight", "n", "конь"}
}

local function clickPromotionButton(pieceChar)
	local pc = pieceChar:lower()
	local keywords = promotionPieceMap[pc]
	if not keywords then return end

	task.wait(0.15)

	-- Поиск кнопки промоции по всем возможным критериям
	local found = nil
	for _, obj in ipairs(boardGui:GetDescendants()) do
		if obj:IsA("GuiButton") and obj.Visible then
			local nameLow = obj.Name:lower()
			local textLow = ""
			if obj:IsA("TextButton") then textLow = (obj.Text or ""):lower() end

			for _, kw in ipairs(keywords) do
				if nameLow:find(kw) or textLow:find(kw) then
					found = obj
					break
				end
			end
			if found then break end

			-- Проверка по ImageLabel внутри кнопки (текстура фигуры)
			for _, child in ipairs(obj:GetDescendants()) do
				if child:IsA("ImageLabel") and child.Visible then
					local imgLow = (child.Image or ""):lower()
					for _, kw in ipairs(keywords) do
						if imgLow:find(kw) then
							found = obj
							break
						end
					end
					if found then break end
				end
			end
			if found then break end
		end
	end

	if found then
		local p = found.AbsolutePosition + (found.AbsoluteSize / 2) + guiSvc:GetGuiInset()
		vim:SendMouseMoveEvent(p.X, p.Y, game)
		task.wait(0.04)
		vim:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 1)
		task.wait(0.04)
		vim:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
	end
end

local function executeMoveUci(uci)
	if not uci or #uci < 4 then return end
	humanClickSquare(uci:sub(1, 2))
	task.wait(math.random(9, 16) / 100)
	humanClickSquare(uci:sub(3, 4))
	-- Промоция: если UCI содержит 5-й символ (q/r/b/n)
	if #uci >= 5 then
		clickPromotionButton(uci:sub(5, 5))
	end
end

local function renderPlanArrows(plan, isMyTurn)
	if not plan then
		setArrow(arrowMyBest, nil, false) setArrow(arrowEnemy1, nil, false)
		setArrow(arrowEnemyAlt, nil, false) setArrow(arrowMyNext, nil, false)
		return
	end
	if isMyTurn then
		setArrow(arrowMyBest, plan.myBest, true)
		setArrow(arrowEnemy1, showFutureLines and plan.enemyBest or nil, false)
		setArrow(arrowEnemyAlt, showFutureLines and plan.enemyAlt or nil, false)
		setArrow(arrowMyNext, showFutureLines and plan.myFollowUp or nil, false)
	else
		setArrow(arrowMyBest, nil, false)
		setArrow(arrowEnemy1, plan.myBest, true)
		setArrow(arrowEnemyAlt, showFutureLines and plan.enemyAlt or nil, false)
		setArrow(arrowMyNext, showFutureLines and plan.enemyBest or nil, false)
	end
end

btnMode.MouseButton1Click:Connect(function()
	mIdx = (mIdx % #modes) + 1
	btnMode.Text = "MODE: " .. modes[mIdx]
	btnMode.BackgroundColor3 = (mIdx == 3) and Color3.fromRGB(140, 30, 30) or Color3.fromRGB(32, 32, 40)
end)

btnDepth.MouseButton1Click:Connect(function()
	dIdx = (dIdx % #depths) + 1
	local d = depths[dIdx]
	btnDepth.Text = string.format("ENGINE DEPTH: %d (%s)", d, (d == 6 and "1900+") or (d == 8 and "2400+") or (d == 10 and "2800 GM") or "LOCAL MAX")
	lastAnalyzedPly = -1
end)

btnStyle.MouseButton1Click:Connect(function()
	sIdx = (sIdx % #styles) + 1
	btnStyle.Text = "AI STYLE: " .. styles[sIdx]
	btnStyle.BackgroundColor3 = (styles[sIdx] == "TOXIC") and Color3.fromRGB(130, 25, 95)
		or (styles[sIdx] == "DEFENSIVE" and Color3.fromRGB(25, 75, 130) or Color3.fromRGB(32, 32, 40))
	lastAnalyzedPly = -1
	toxicIntroSaid = false
	defensiveIntroSaid = false
end)

btnFuture.MouseButton1Click:Connect(function()
	showFutureLines = not showFutureLines
	btnFuture.Text = showFutureLines and "FUTURE LINES: ON (4 ARROWS)" or "FUTURE LINES: OFF (1 ARROW)"
	lastAnalyzedPly = -1
end)

btnForce.MouseButton1Click:Connect(function()
	if currentPlan and currentPlan.myBest then executeMoveUci(currentPlan.myBest) end
end)

uis.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift then
		panel.Visible = not panel.Visible
		coachBanner.Visible = panel.Visible
	elseif inp.KeyCode == Enum.KeyCode.E and currentPlan and currentPlan.myBest then
		executeMoveUci(currentPlan.myBest)
	end
end)

task.spawn(function()
	local lobbyAnnounced = false
	local matchXpGiven = false
	while task.wait(0.25) do
		if not ensureMatchBoardAttached() then
			if not lobbyAnnounced then
				lobbyAnnounced = true
				setAiTier(0)
				statusLbl.Text = string.format("Lobby | LVL %d (%d XP)", brain.level, brain.xp)
			end
			continue
		end
		if lobbyAnnounced then
			lobbyAnnounced = false
			sandboxWin.Visible = false
			lastAnalyzedPly = -1
			matchXpGiven = false
			rageIntroSaid = false
			psychoIntroSaid = false
			toxicIntroSaid = false
			defensiveIntroSaid = false
			setAiTier(0)
			brain.games = (brain.games or 0) + 1
			saveBrain()
		end

		if isAnalyzing then continue end

		local ok, eng, plyCount, lastPlyObj = pcall(buildCurrentEngine)
		if ok and eng then
			if plyCount == 0 and aiTier > 0 then
				setAiTier(0)
				matchXpGiven = false
				rageIntroSaid = false
				psychoIntroSaid = false
			end
			local fen = Engine.getFen(eng)
			local isBlackTurn = (fen:match(" ([wb]) ") == "b")
			local isOurBlack = isBoardFlipped()
			local myTurn = (isBlackTurn == isOurBlack)

			if plyCount ~= lastAnalyzedPly then
				local userFollowed = nil
				if not myTurn and lastPlyObj and lastRecommendedSan then
					userFollowed = (lastPlyObj.san == lastRecommendedSan)
					if userFollowed then addXp(5) end
				end
				lastAnalyzedPly = plyCount

				if isPsychoActive then
					statusLbl.Text = "💀 PSYCHO: CYBER OVERCLOCK D" .. PSYCHO_DEPTH .. " + CLOUD..."
					task.spawn(function()
						local thinkPhrases = {
							"Burning through millions of nodes...",
							"Overclocking every neuron...",
							"Reading every legal timeline into your soul...",
							"The psychomania whispers the answer...",
							"Cloud Stockfish + local chaos are arguing..."
						}
						coachTitle.Text = string.format("zrzock [LVL %d] • 💀 DEEP THINK", brain.level)
						coachDesc.Text = thinkPhrases[math.random(1, #thinkPhrases)]
					end)
				else
					statusLbl.Text = isRageActive and ("RAGE MODE: DEPTH " .. RAGE_DEPTH .. "!") or ("Calculating (d=" .. depths[dIdx] .. ")...")
				end

				isAnalyzing = true
				local planOk, plan = pcall(predictFutureTree, eng, fen, depths[dIdx], myTurn, isOurBlack)
				isAnalyzing = false

				if planOk and plan then
					currentPlan = plan
					updateEvalBar(plan.score, isBlackTurn)
					renderPlanArrows(plan, myTurn)
					local chainStr = plan.myBestSan .. (plan.enemyBestSan and (" -> " .. plan.enemyBestSan) or "") .. (plan.myFollowUpSan and (" -> " .. plan.myFollowUpSan) or "")
					statusLbl.Text = (isPsychoActive and "[💀PSYCHO] " or (isRageActive and "[RAGE] " or "Line: ")) .. chainStr
					if myTurn and not matchXpGiven and (plan.myBestSan:find("#") or plan.score >= 9000) then
						matchXpGiven = true
						brain.wins = (brain.wins or 0) + 1
						addXp(60)
					end
					if myTurn then
						lastRecommendedSan = plan.myBestSan:gsub("[+#!?]", ""):gsub("O%-O%-O", "0-0-0"):gsub("O%-O", "0-0")
						local tHead, tBody, mood = buildFutureCommentary(plan, plyCount, userFollowed, (mIdx == 3), isOurBlack)
						sayLive(tHead, tBody, mood)
					else
						if isPsychoActive then
							sayLive("💀 PSYCHO • Enemy Move", getPsychoEnemyTaunt(plan.myBestSan), "psycho")
						elseif isRageActive then
							sayLive("RAGE • Enemy Attacking", getRageEnemyTaunt(plan.myBestSan), "rage")
						elseif styles[sIdx] == "TOXIC" then
							sayLive("МРАЗЬ-МОД • Его ход", getToxicEnemyTaunt(plan.myBestSan), "hype")
						elseif styles[sIdx] == "DEFENSIVE" then
							sayLive("КРЕПОСТЬ • Штурм отбит", getDefensiveEnemyTaunt(plan.myBestSan), "normal")
						else
							local react = (userFollowed == true and "Чётко! ") or (userFollowed == false and "Свой ход! ") or ""
							local waitTxt = (mIdx == 3)
								and ("Смотрю, как он ответит на мой ход. Ожидаю " .. plan.myBestSan .. ".")
								or (react .. "Ждём: враг скорее всего пойдёт " .. plan.myBestSan .. (plan.enemyBestSan and (", тогда ответим " .. plan.enemyBestSan .. ".") or "."))
							coachTitle.Text = string.format("zrzock [LVL %d] • Ход соперника", brain.level)
							coachDesc.Text = waitTxt
						end
					end
				end
			end

			if mIdx == 3 and myTurn and currentPlan and currentPlan.myBest and lastPlayedPly ~= plyCount and not isAnalyzing then
				lastPlayedPly = plyCount
				local thinkDelay
				if isPsychoActive then
					thinkDelay = math.random(2, 4) / 10
				elseif isRageActive then
					thinkDelay = math.random(3, 6) / 10
				else
					thinkDelay = (plyCount < 6) and (math.random(4, 9) / 10) or (math.random(9, 24) / 10)
				end
				statusLbl.Text = string.format("Delay: %.1fs -> %s", thinkDelay, currentPlan.myBest)
				task.wait(thinkDelay)
				local _, curPly = buildCurrentEngine()
				if curPly == plyCount and mIdx == 3 then
					executeMoveUci(currentPlan.myBest)
				end
			end
		end
	end
end)
