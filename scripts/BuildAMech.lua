local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer

local CFG = {
	KeyFolder = "KeyFolder",
	CrateFolder = "CrateFolder",
	BellFolder = "BellFolder",
	ButtonFolder = "AllButtons",
	ZombieFolder = "ZombieFolder",
	CloneFolder = "CloneFolder",
	Zones = "Zones",
	AllModels = "AllModels",
	CashGiver = "CashGiver",
	KeyGenModel = "Key generator",
	DetectPart = "DetectPart",
	OwnClonePattern = "CLONE{a}",
	Green = Color3.fromRGB(0, 255, 0),
	Red = Color3.fromRGB(255, 0, 0),
	ColorTolerance = 0.06,
	ESPCap = 30,
	VoidY = -120,
	MaxJumpDist = 1500,
}

local S = {
	keyCollect = false,
	attract = false,
	bellTeleport = false,
	autoBuy = false,
	collector = false,
	autoKeys = false,
	autoWeapons = false,
	selectedWeapon = "Any",
	cashThreshold = 0,
	collectDelay = 0.15,
	attractPower = 140,
	safeMode = true,
	fakeWalk = true,
	fakeJump = true,
	fakeJumpEvery = 1.2,
	moveNoclip = true,

	killAura = false,
	kaRange = 30,
	kaDelay = 0.08,
	kaMax = 10,
	kaStretch = true,
	kaReach = 60,
	kaEquip = true,
	kaFace = false,
	kaRing = false,
	kaZombies = true,
	kaClones = true,
	kaPlayers = false,
	kaSkipFriends = true,
	kaSkipTeam = true,
	kaSkipFF = true,

	autoFarm = false,
	farmRange = 400,
	farmStand = 6,

	aimbot = false,
	aimAlways = false,
	aimHeld = false,
	aimPart = "Head",
	aimFov = 150,
	aimFovShow = true,
	aimSmooth = 0.3,
	aimPred = 0,
	aimMaxDist = 800,
	aimWall = false,
	aimPlayers = true,
	aimZombies = true,
	aimClones = true,

	triggerbot = false,
	trigDelay = 0.08,
	trigTouch = true,

	hitbox = false,
	hbSize = 10,
	hbPlayers = true,
	hbZombies = true,
	hbClones = true,

	espZombie = false,
	espClone = false,
	espPlayer = false,
	espLabels = true,
	espRange = 500,

	speedEnabled = false,
	speedValue = 100,
	jumpEnabled = false,
	jumpValue = 100,
	infJump = false,
	noclip = false,
	fly = false,
	flySpeed = 60,
	antiAFK = true,
	godMode = false,
	fullbright = false,
}

local STATS = {kills = 0, items = 0, built = 0, keys = 0, cash = 0, weapons = 0, inRange = 0, blocked = 0, status = "Idle"}

local ALIVE = true
local CONNS = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(CONNS, c)
	return c
end

local function getChar()
	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hrp and hum and hum.Health > 0 then return char, hrp, hum end
end

local function has(list, v)
	for _, x in ipairs(list or {}) do if x == v then return true end end
	return false
end

local function rootOf(m)
	return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
end

local function colorIs(p, t)
	local c, tol = p.Color, CFG.ColorTolerance
	return math.abs(c.R - t.R) <= tol and math.abs(c.G - t.G) <= tol and math.abs(c.B - t.B) <= tol
end

local function isGreen(p) return colorIs(p, CFG.Green) end

local function touch(hrp, part)
	if typeof(firetouchinterest) == "function" and part and hrp then
		pcall(firetouchinterest, hrp, part, 0)
		pcall(firetouchinterest, hrp, part, 1)
	end
end

local function fireFn(fn, ...)
	if typeof(fn) == "function" then pcall(fn, ...) end
end

local safeParams = RaycastParams.new()
safeParams.FilterType = Enum.RaycastFilterType.Exclude

local function posSafe(pos)
	if not S.safeMode then return true end
	local char, hrp = getChar()
	if not hrp then return false end
	if pos.Y < CFG.VoidY then
		STATS.blocked = STATS.blocked + 1
		return false
	end
	if (pos - hrp.Position).Magnitude > CFG.MaxJumpDist then
		STATS.blocked = STATS.blocked + 1
		return false
	end
	safeParams.FilterDescendantsInstances = {char}
	local down = workspace:Raycast(pos + Vector3.new(0, 8, 0), Vector3.new(0, -400, 0), safeParams)
	if not down then
		STATS.blocked = STATS.blocked + 1
		return false
	end
	return true
end

local SUF = {K = 1e3, M = 1e6, B = 1e9, T = 1e12, QA = 1e15, QI = 1e18, SX = 1e21, SP = 1e24, OC = 1e27, NO = 1e30, DC = 1e33}
local SUF_ORDER = {{"Dc",1e33},{"No",1e30},{"Oc",1e27},{"Sp",1e24},{"Sx",1e21},{"Qi",1e18},{"Qa",1e15},{"T",1e12},{"B",1e9},{"M",1e6},{"K",1e3}}

local function parseMoney(s)
	if type(s) ~= "string" then return nil end
	s = string.gsub(s, "[%$,%s]", "")
	local n, suf = string.match(s, "(%d[%d%.]*)%s*(%a*)")
	n = tonumber(n)
	if not n then return nil end
	local m = SUF[string.upper(suf or "")]
	return m and n * m or n
end

local function fmtMoney(n)
	if not n then return "-" end
	for _, s in ipairs(SUF_ORDER) do
		if n >= s[2] then
			return "$" .. string.gsub(string.format("%.2f", n / s[2]), "%.?0+$", "") .. s[1]
		end
	end
	return "$" .. string.gsub(string.format("%.2f", n), "%.?0+$", "")
end

local function getZone()
	local ok, sp = pcall(function() return player.RespawnLocation end)
	if ok and sp and sp.Parent then return sp.Parent end
	local zones = workspace:FindFirstChild(CFG.Zones)
	if zones then
		for _, z in ipairs(zones:GetChildren()) do
			local am = z:FindFirstChild(CFG.AllModels)
			if am and am:FindFirstChild(CFG.CashGiver) then return z end
		end
	end
	return nil
end

local function getModels()
	local z = getZone()
	return z and z:FindFirstChild(CFG.AllModels)
end

local function getCash()
	local am = getModels()
	local m = am and am:FindFirstChild(CFG.CashGiver)
	if not m then return nil end
	local lbl = m:FindFirstChild("ValueLabel", true)
	local part = m:FindFirstChild("TouchPart", true)
	if not part then
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d:FindFirstChild("TouchInterest") then part = d break end
		end
	end
	if not part then
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and not d.Name:lower():find("gui") then part = d break end
		end
	end
	return part, parseMoney(lbl and lbl.Text)
end

local function getKeyGen()
	local am = getModels()
	local m = am and am:FindFirstChild(CFG.KeyGenModel)
	return m and m:FindFirstChild(CFG.DetectPart, true)
end

local lastJump = 0
local function fakeMotion(hrp, hum)
	if S.fakeWalk then
		local a = os.clock() * 2
		local dir = Vector3.new(math.sin(a), 0, math.cos(a))
		pcall(function() hum:Move(dir, false) end)
		hrp.AssemblyLinearVelocity = dir * math.min(hum.WalkSpeed, 30)
	else
		hrp.AssemblyLinearVelocity = Vector3.zero
	end
	hrp.AssemblyAngularVelocity = Vector3.zero
	if S.fakeJump and os.clock() - lastJump >= S.fakeJumpEvery then
		lastJump = os.clock()
		hum.Jump = true
	end
end

local function teleport(cf)
	local _, hrp, hum = getChar()
	if not hrp then return false end
	if not posSafe(cf.Position) then return false end
	hrp.CFrame = cf
	hrp.AssemblyLinearVelocity = Vector3.zero
	fakeMotion(hrp, hum)
	return true
end

local function itemPart(item)
	if item:IsA("BasePart") then return item end
	return item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
end

local function activate(item, part, hrp)
	touch(hrp, part)
	if item:IsA("Model") then
		local n = 0
		for _, d in ipairs(item:GetDescendants()) do
			if d:IsA("BasePart") and d ~= part and n < 5 then
				touch(hrp, d)
				n = n + 1
			end
		end
	end
	local list = item:IsA("BasePart") and item:GetChildren() or item:GetDescendants()
	for _, d in ipairs(list) do
		if d:IsA("ClickDetector") then
			fireFn(fireclickdetector, d)
		elseif d:IsA("ProximityPrompt") then
			fireFn(fireproximityprompt, d)
		end
	end
end

local tripBusy = false

local function hopTo(pos, offset, dwell, actFn)
	local target = pos + (offset or Vector3.new(0, 2, 0))
	if not teleport(CFrame.new(target)) then return false end
	tripBusy = true
	local t0 = os.clock()
	local wait = dwell or S.collectDelay
	repeat
		local _, hrp = getChar()
		if hrp then
			hrp.CFrame = CFrame.new(target)
			if actFn then pcall(actFn, hrp) end
			fakeMotion(hrp, select(3, getChar()))
		end
		RunService.Heartbeat:Wait()
	until os.clock() - t0 > wait or not ALIVE
	tripBusy = false
	return true
end

local noclipOrig = {}
local noclipOn = false
bind(RunService.Stepped, function()
	local want = S.noclip or (tripBusy and S.moveNoclip)
	local char = player.Character
	if want and char then
		noclipOn = true
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then
				if noclipOrig[p] == nil then noclipOrig[p] = p.CanCollide end
				p.CanCollide = false
			end
		end
	elseif noclipOn then
		noclipOn = false
		for p, o in pairs(noclipOrig) do
			if p.Parent then p.CanCollide = o end
			noclipOrig[p] = nil
		end
	end
end)

local groups = {
	Zombies = {folder = CFG.ZombieFolder, set = {}},
	Clones = {folder = CFG.CloneFolder, set = {}},
}
local ownClone = string.lower((string.gsub(CFG.OwnClonePattern, "{a}", player.Name)))

local function track(g, d)
	if not d:IsA("Humanoid") then return end
	local m = d.Parent
	if m and m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then g.set[m] = d end
end

local function refresh(g)
	local f = workspace:FindFirstChild(g.folder)
	if f == g.ref then return end
	if g.conn then g.conn:Disconnect() end
	g.conn, g.set, g.ref = nil, {}, f
	if f then
		for _, d in ipairs(f:GetDescendants()) do track(g, d) end
		g.conn = f.DescendantAdded:Connect(function(d) track(g, d) end)
	end
end

task.spawn(function()
	while ALIVE do
		for _, g in pairs(groups) do pcall(refresh, g) end
		task.wait(1)
	end
end)

local friendCache = {}
local function isFriend(p)
	local c = friendCache[p.UserId]
	if c == nil then
		local ok, r = pcall(player.IsFriendsWith, player, p.UserId)
		c = (ok and r) and true or false
		friendCache[p.UserId] = c
	end
	return c
end

local function skipPlr(p, model)
	local sameTeam = p.Team ~= nil and p.Team == player.Team
	return (S.kaSkipFriends and isFriend(p))
		or (S.kaSkipTeam and sameTeam)
		or (S.kaSkipFF and model:FindFirstChildOfClass("ForceField") ~= nil)
end

local function eachTarget(kinds, fn, filter)
	local myChar = player.Character
	for _, kind in ipairs({"Zombies", "Clones"}) do
		if has(kinds, kind) then
			local g = groups[kind]
			for m, h in pairs(g.set) do
				if not m:IsDescendantOf(workspace) then
					g.set[m] = nil
				elseif m ~= myChar and h.Health > 0 and string.lower(m.Name) ~= ownClone then
					local r = rootOf(m)
					if r then fn({model = m, hum = h, root = r, kind = kind}) end
				end
			end
		end
	end
	if has(kinds, "Players") then
		for _, p in ipairs(Players:GetPlayers()) do
			local m = p ~= player and p.Character
			if m then
				local h = m:FindFirstChildOfClass("Humanoid")
				local r = m:FindFirstChild("HumanoidRootPart")
				if h and r and h.Health > 0 and not (filter and skipPlr(p, m)) then
					fn({model = m, hum = h, root = r, kind = "Players", player = p})
				end
			end
		end
	end
end

local function targets(origin, range, kinds, filter)
	local out = {}
	eachTarget(kinds, function(t)
		t.dist = (t.root.Position - origin).Magnitude
		if t.dist <= range then out[#out + 1] = t end
	end, filter)
	table.sort(out, function(a, b) return a.dist < b.dist end)
	return out
end

local function combatKinds()
	local k = {}
	if S.kaZombies then k[#k + 1] = "Zombies" end
	if S.kaClones then k[#k + 1] = "Clones" end
	if S.kaPlayers then k[#k + 1] = "Players" end
	return k
end

local function aimKinds()
	local k = {}
	if S.aimPlayers then k[#k + 1] = "Players" end
	if S.aimZombies then k[#k + 1] = "Zombies" end
	if S.aimClones then k[#k + 1] = "Clones" end
	return k
end

local function hbKinds()
	local k = {}
	if S.hbPlayers then k[#k + 1] = "Players" end
	if S.hbZombies then k[#k + 1] = "Zombies" end
	if S.hbClones then k[#k + 1] = "Clones" end
	return k
end

local hooked = setmetatable({}, {__mode = "k"})
local function watchKill(h)
	if hooked[h] then return end
	hooked[h] = true
	h.Died:Connect(function() STATS.kills = STATS.kills + 1 end)
end

local function equipWeapon(char, hum)
	local tool = char:FindFirstChildOfClass("Tool")
	if tool then return tool end
	if S.kaEquip then
		local bp = player:FindFirstChildOfClass("Backpack")
		if bp then
			for _, t in ipairs(bp:GetChildren()) do
				if t:IsA("Tool") then
					pcall(function() hum:EquipTool(t) end)
					return t
				end
			end
		end
	end
	return nil
end

local stretched = setmetatable({}, {__mode = "k"})
local function stretch(tool)
	if not tool then return end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") then
			if not stretched[d] then
				stretched[d] = {s = d.Size, t = d.Transparency, c = d.CanCollide, m = d.Massless}
			end
			d.Size = Vector3.new(S.kaReach, S.kaReach, S.kaReach)
			d.Transparency = 1
			d.CanCollide = false
			d.Massless = true
		end
	end
end

local function unstretch()
	for p, d in pairs(stretched) do
		if p.Parent then
			p.Size = d.s
			p.Transparency = d.t
			p.CanCollide = d.c
			p.Massless = d.m
		end
		stretched[p] = nil
	end
end

local function hit(t, weapon)
	watchKill(t.hum)
	if not weapon then return end
	pcall(function() weapon:Activate() end)
	local handle = weapon:FindFirstChild("Handle") or weapon:FindFirstChildWhichIsA("BasePart")
	if not handle or typeof(firetouchinterest) ~= "function" then return end
	for _, d in ipairs(t.model:GetChildren()) do
		if d:IsA("BasePart") then
			pcall(firetouchinterest, d, handle, 0)
			pcall(firetouchinterest, d, handle, 1)
			pcall(firetouchinterest, handle, d, 0)
			pcall(firetouchinterest, handle, d, 1)
		end
	end
end

task.spawn(function()
	while ALIVE do
		if S.killAura then
			local ok = pcall(function()
				local char, hrp, hum = getChar()
				if not char then return end
				local list = targets(hrp.Position, S.kaRange, combatKinds(), true)
				STATS.inRange = #list
				if #list == 0 then return end
				local w = equipWeapon(char, hum)
				if not w then return end
				if S.kaStretch then stretch(w) end
				if S.kaFace then
					local p = list[1].root.Position
					hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(p.X, hrp.Position.Y, p.Z))
				end
				for i = 1, math.min(#list, S.kaMax) do hit(list[i], w) end
			end)
			if not ok then STATS.status = "Aura err" end
		else
			STATS.inRange = 0
			unstretch()
		end
		task.wait(S.kaDelay)
	end
end)

local ring
local function killRing()
	if ring then ring:Destroy() end
	ring = nil
end

bind(RunService.RenderStepped, function()
	local _, hrp = getChar()
	if S.kaRing and S.killAura and hrp then
		if not ring or not ring.Parent then
			ring = Instance.new("Part")
			ring.Shape = Enum.PartType.Cylinder
			ring.Anchored = true
			ring.CanCollide = false
			ring.CanTouch = false
			ring.CanQuery = false
			ring.CastShadow = false
			ring.Material = Enum.Material.Neon
			ring.Transparency = 0.8
			ring.Color = Color3.fromRGB(255, 170, 60)
			ring.Parent = workspace.CurrentCamera
		end
		ring.Size = Vector3.new(0.15, S.kaRange * 2, S.kaRange * 2)
		ring.CFrame = CFrame.new(hrp.Position - Vector3.new(0, 2.9, 0)) * CFrame.Angles(0, 0, math.rad(90))
	elseif ring then
		killRing()
	end
end)

task.spawn(function()
	while ALIVE do
		if S.autoFarm and not tripBusy then
			local _, hrp = getChar()
			if hrp then
				local list = targets(hrp.Position, S.farmRange, combatKinds(), true)
				local t = list[1]
				if t and t.dist > S.farmStand + 2 then
					STATS.status = "Farm"
					local back = t.root.Position - t.root.CFrame.LookVector * S.farmStand
					teleport(CFrame.lookAt(back + Vector3.new(0, 2, 0), t.root.Position))
				end
			end
		end
		task.wait(0.2)
	end
end)

local aimParams = RaycastParams.new()
aimParams.FilterType = Enum.RaycastFilterType.Exclude

local function aimPart(m)
	if S.aimPart == "Torso" then
		return m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or rootOf(m)
	end
	return m:FindFirstChild(S.aimPart) or rootOf(m)
end

local function pickTarget(cam)
	local center = UserInputService:GetMouseLocation()
	local best, bestScore, bestPos
	eachTarget(aimKinds(), function(t)
		local part = aimPart(t.model)
		if not part then return end
		local pos = part.Position + part.AssemblyLinearVelocity * S.aimPred
		local d3 = (cam.CFrame.Position - pos).Magnitude
		if d3 > S.aimMaxDist then return end
		local sp, on = cam:WorldToViewportPoint(pos)
		if not on then return end
		local d2 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
		if d2 > S.aimFov then return end
		if S.aimWall then
			aimParams.FilterDescendantsInstances = {t.model, player.Character}
			if workspace:Raycast(cam.CFrame.Position, pos - cam.CFrame.Position, aimParams) then return end
		end
		if not bestScore or d2 < bestScore then
			best, bestScore, bestPos = t, d2, pos
		end
	end, true)
	return best, bestPos
end

local fovGui, fovCircle
local function ensureFov()
	if fovGui and fovGui.Parent then return end
	fovGui = Instance.new("ScreenGui")
	fovGui.IgnoreGuiInset = true
	fovGui.ResetOnSpawn = false
	fovGui.DisplayOrder = 500
	local ok, h = pcall(gethui)
	fovGui.Parent = (ok and h) or player:FindFirstChild("PlayerGui") or game:GetService("CoreGui")
	fovCircle = Instance.new("Frame")
	fovCircle.BackgroundTransparency = 1
	fovCircle.BorderSizePixel = 0
	fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	fovCircle.Parent = fovGui
	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(255, 170, 60)
	st.Thickness = 1.5
	st.Transparency = 0.25
	st.Parent = fovCircle
	local cn = Instance.new("UICorner")
	cn.CornerRadius = UDim.new(1, 0)
	cn.Parent = fovCircle
end

local lastTrig = 0
local function trigger(t)
	if os.clock() - lastTrig < S.trigDelay then return end
	lastTrig = os.clock()
	local char, hrp, hum = getChar()
	if not char then return end
	local w = equipWeapon(char, hum)
	if not w then return end
	pcall(function() w:Activate() end)
	if S.trigTouch then
		local handle = w:FindFirstChild("Handle") or w:FindFirstChildWhichIsA("BasePart")
		if handle and typeof(firetouchinterest) == "function" then
			watchKill(t.hum)
			for _, d in ipairs(t.model:GetChildren()) do
				if d:IsA("BasePart") then
					pcall(firetouchinterest, d, handle, 0)
					pcall(firetouchinterest, d, handle, 1)
				end
			end
		end
	end
end

local AIM_BIND = "zrz_aim_" .. tostring(math.random(1e6, 9e6))

local function aimStep()
	local cam = workspace.CurrentCamera
	if not cam then return end

	if S.aimFovShow and (S.aimbot or S.triggerbot) then
		ensureFov()
		local c = UserInputService:GetMouseLocation()
		fovCircle.Visible = true
		fovCircle.Size = UDim2.fromOffset(S.aimFov * 2, S.aimFov * 2)
		fovCircle.Position = UDim2.fromOffset(c.X, c.Y)
	elseif fovCircle then
		fovCircle.Visible = false
	end

	local active = S.aimbot and (S.aimAlways or S.aimHeld)
	if active then
		local t, pos = pickTarget(cam)
		if t and pos then
			local goal = CFrame.lookAt(cam.CFrame.Position, pos)
			cam.CFrame = (S.aimSmooth <= 0) and goal or cam.CFrame:Lerp(goal, 1 - S.aimSmooth)
			if S.triggerbot then trigger(t) end
			return
		end
	end
	if S.triggerbot and not active then
		local t = pickTarget(cam)
		if t then trigger(t) end
	end
end

pcall(function()
	RunService:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Camera.Value + 1, aimStep)
end)

local hbOrig = setmetatable({}, {__mode = "k"})
local function unhitbox()
	for p, d in pairs(hbOrig) do
		if p.Parent then
			p.Size = d.s
			p.Transparency = d.t
			p.CanCollide = d.c
		end
		hbOrig[p] = nil
	end
end

task.spawn(function()
	while ALIVE do
		if S.hitbox then
			local want = {}
			eachTarget(hbKinds(), function(t)
				local p = t.model:FindFirstChild("HumanoidRootPart")
				if p then
					want[p] = true
					if not hbOrig[p] then hbOrig[p] = {s = p.Size, t = p.Transparency, c = p.CanCollide} end
					p.Size = Vector3.new(S.hbSize, S.hbSize, S.hbSize)
					p.Transparency = 0.75
					p.CanCollide = false
				end
			end, true)
			for p in pairs(hbOrig) do
				if not want[p] then
					local d = hbOrig[p]
					if p.Parent then
						p.Size = d.s
						p.Transparency = d.t
						p.CanCollide = d.c
					end
					hbOrig[p] = nil
				end
			end
		else
			unhitbox()
		end
		task.wait(0.5)
	end
end)

local stands = {}
local standNames = {"Any"}
local standVisited = setmetatable({}, {__mode = "k"})
local dropdownRefresh

local function scanStands()
	local am = getModels()
	stands = {}
	local names = {"Any"}
	if am then
		for _, child in ipairs(am:GetChildren()) do
			local dp = child:FindFirstChild(CFG.DetectPart, true)
			if dp and child.Name ~= CFG.KeyGenModel then
				stands[child.Name] = {model = child, part = dp}
				names[#names + 1] = child.Name
			end
		end
	end
	table.sort(names, function(a, b)
		if a == "Any" then return true end
		if b == "Any" then return false end
		return a < b
	end)
	standNames = names
	if dropdownRefresh then dropdownRefresh(names) end
end

task.spawn(function()
	while ALIVE do
		pcall(scanStands)
		task.wait(4)
	end
end)

local function grabWeapon()
	local sd = stands[S.selectedWeapon]
	if not sd then
		for _, v in pairs(stands) do sd = v break end
	end
	if not sd or not sd.part.Parent then return false end
	local seen = standVisited[sd.model]
	if seen and os.clock() - seen < 3 then return false end
	standVisited[sd.model] = os.clock()
	local ok = hopTo(sd.part.Position, Vector3.new(0, 1, 0), 0.4, function(hrp)
		touch(hrp, sd.part)
	end)
	if ok then STATS.weapons = STATS.weapons + 1 end
	return ok
end

local function grabGenKey()
	local p = getKeyGen()
	if not p or not isGreen(p) then return false end
	local ok = hopTo(p.Position, Vector3.new(0, 3, 0), 0.35, function(hrp) touch(hrp, p) end)
	if ok then STATS.keys = STATS.keys + 1 end
	return ok
end

local function grabCash()
	local p, stored = getCash()
	if not p then return false end
	if not stored or stored < S.cashThreshold then return false end
	local ok = hopTo(p.Position, Vector3.new(0, 1, 0), 0.35, function(hrp) touch(hrp, p) end)
	if ok then STATS.cash = STATS.cash + 1 end
	return ok
end

local btnCache = {t = 0, list = {}}
local btnVisited = setmetatable({}, {__mode = "k"})

local function btnList()
	local f = workspace:FindFirstChild(CFG.ButtonFolder)
	if not f then return {} end
	if os.clock() - btnCache.t > 1 then
		btnCache.t = os.clock()
		local l = {}
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("BasePart") then l[#l + 1] = d end
		end
		btnCache.list = l
	end
	return btnCache.list
end

local function buyNext(hrp)
	local best, bestD
	local now = os.clock()
	for _, p in ipairs(btnList()) do
		if p.Parent and isGreen(p) then
			local seen = btnVisited[p]
			if not seen or now - seen > 5 then
				local d = (p.Position - hrp.Position).Magnitude
				if not bestD or d < bestD then best, bestD = p, d end
			end
		end
	end
	if not best then return false end
	btnVisited[best] = now
	local ok = hopTo(best.Position, Vector3.new(0, 3, 0), 0.25, function(h) touch(h, best) end)
	if ok then STATS.built = STATS.built + 1 end
	return ok
end

local keyVisited = setmetatable({}, {__mode = "k"})

local function keyNext(hrp)
	local f = workspace:FindFirstChild(CFG.KeyFolder)
	if not f then return false end
	local best, bestPart, bestD
	local now = os.clock()
	for _, obj in ipairs(f:GetChildren()) do
		local part = itemPart(obj)
		if part and part.Parent then
			local seen = keyVisited[obj]
			if not seen or now - seen > 4 then
				local d = (part.Position - hrp.Position).Magnitude
				if not bestD or d < bestD then best, bestPart, bestD = obj, part, d end
			end
		end
	end
	if not best then return false end
	keyVisited[best] = now
	local ok = hopTo(bestPart.Position, Vector3.new(0, 2, 0), S.collectDelay, function(h)
		activate(best, bestPart, h)
	end)
	if ok then STATS.items = STATS.items + 1 end
	return ok
end

local bellVisited = setmetatable({}, {__mode = "k"})

local function bellNext(hrp)
	local f = workspace:FindFirstChild(CFG.BellFolder)
	if not f then return false end
	local best, bestPart, bestD
	local now = os.clock()
	for _, obj in ipairs(f:GetChildren()) do
		local part = itemPart(obj)
		if part and part.Parent then
			local seen = bellVisited[obj]
			if not seen or now - seen > 4 then
				local d = (part.Position - hrp.Position).Magnitude
				if not bestD or d < bestD then best, bestPart, bestD = obj, part, d end
			end
		end
	end
	if not best then return false end
	bellVisited[best] = now
	local ok = hopTo(bestPart.Position, Vector3.new(0, 2, 0), S.collectDelay, function(h)
		activate(best, bestPart, h)
	end)
	if ok then STATS.items = STATS.items + 1 end
	return ok
end

local chain = {
	{on = function() return S.autoWeapons end, run = function() return grabWeapon() end},
	{on = function() return S.collector end, run = function() return grabCash() end},
	{on = function() return S.autoKeys end, run = function() return grabGenKey() end},
	{on = function() return S.autoBuy end, run = function(hrp) return buyNext(hrp) end},
	{on = function() return S.keyCollect end, run = function(hrp) return keyNext(hrp) end},
	{on = function() return S.bellTeleport end, run = function(hrp) return bellNext(hrp) end},
}

task.spawn(function()
	while ALIVE do
		local _, hrp = getChar()
		local did = false
		if hrp then
			for _, step in ipairs(chain) do
				if step.on() then
					local ok, res = pcall(step.run, hrp)
					if ok and res then
						did = true
						break
					end
				end
			end
		end
		STATS.status = did and "Collect" or (S.killAura and "Combat" or "Idle")
		task.wait(did and 0.02 or 0.25)
	end
end)

task.spawn(function()
	while ALIVE do
		if S.attract then
			local _, hrp = getChar()
			if hrp then
				local f = workspace:FindFirstChild(CFG.CrateFolder)
				if f then
					for _, obj in ipairs(f:GetChildren()) do
						local part = itemPart(obj)
						if part and part.Parent then
							local d = (part.Position - hrp.Position).Magnitude
							if d > 2 and d < 1200 then
								pcall(function()
									part.AssemblyLinearVelocity = (hrp.Position - part.Position).Unit * S.attractPower
								end)
								if d > 45 then
									pcall(function()
										part.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 2, 0))
									end)
								end
							end
						end
					end
				end
			end
		end
		task.wait(0.1)
	end
end)

local espParent
do
	local ok, h = pcall(gethui)
	espParent = (ok and h) or player:FindFirstChild("PlayerGui") or game:GetService("CoreGui")
end
local espH, espB = {}, {}

local function setEsp(model, root, color, text)
	local h = espH[model]
	if not h or not h.Parent then
		h = Instance.new("Highlight")
		h.Adornee = model
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.FillTransparency = 0.65
		h.OutlineTransparency = 0
		h.Parent = espParent
		espH[model] = h
	end
	h.FillColor = color
	h.OutlineColor = color
	if text then
		local b = espB[model]
		if not b or not b.Parent then
			b = Instance.new("BillboardGui")
			b.Adornee = root
			b.AlwaysOnTop = true
			b.Size = UDim2.fromOffset(200, 20)
			b.StudsOffset = Vector3.new(0, 3.2, 0)
			local l = Instance.new("TextLabel")
			l.Name = "L"
			l.BackgroundTransparency = 1
			l.Size = UDim2.fromScale(1, 1)
			l.Font = Enum.Font.Code
			l.TextSize = 13
			l.TextStrokeTransparency = 0.4
			l.Parent = b
			b.Parent = espParent
			espB[model] = b
		end
		local l = b:FindFirstChild("L")
		if l then
			l.Text = text
			l.TextColor3 = color
		end
	end
end

task.spawn(function()
	while ALIVE do
		local want, count = {}, 0
		local _, hrp = getChar()
		local kinds = {}
		if S.espZombie then kinds[#kinds + 1] = "Zombies" end
		if S.espClone then kinds[#kinds + 1] = "Clones" end
		if S.espPlayer then kinds[#kinds + 1] = "Players" end
		if hrp and #kinds > 0 then
			local colors = {
				Zombies = Color3.fromRGB(120, 255, 120),
				Clones = Color3.fromRGB(255, 170, 60),
				Players = Color3.fromRGB(90, 200, 255),
			}
			eachTarget(kinds, function(t)
				if count >= CFG.ESPCap then return end
				local d = (t.root.Position - hrp.Position).Magnitude
				if d > S.espRange then return end
				count = count + 1
				want[t.model] = true
				local text
				if S.espLabels then
					local nm = t.player and t.player.DisplayName or t.model.Name
					text = string.format("%s [%d] %dm", nm, math.floor(t.hum.Health), math.floor(d))
				end
				setEsp(t.model, t.root, colors[t.kind], text)
			end, false)
		end
		for m, h in pairs(espH) do
			if not want[m] then h:Destroy() espH[m] = nil end
		end
		for m, b in pairs(espB) do
			if not want[m] or not S.espLabels then b:Destroy() espB[m] = nil end
		end
		task.wait(0.4)
	end
end)

local flyConn, flyIn = nil, {}
local flyCtl = {f = 0, b = 0, l = 0, r = 0}
local flyBG, flyBV

local function stopFly()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	for _, c in ipairs(flyIn) do pcall(function() c:Disconnect() end) end
	flyIn = {}
	flyCtl = {f = 0, b = 0, l = 0, r = 0}
	if flyBG then flyBG:Destroy() flyBG = nil end
	if flyBV then flyBV:Destroy() flyBV = nil end
	local char = player.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand = false end
		local an = char:FindFirstChild("Animate")
		if an then an.Disabled = false end
		for _, o in ipairs(char:GetDescendants()) do
			if o:IsA("BodyGyro") or o:IsA("BodyVelocity") then o:Destroy() end
		end
	end
end

local function startFly()
	if flyConn then return end
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
	if not hum or not torso then return end
	local an = char:FindFirstChild("Animate")
	if an then an.Disabled = true end
	flyBG = Instance.new("BodyGyro")
	flyBG.P = 9e4
	flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	flyBG.CFrame = torso.CFrame
	flyBG.Parent = torso
	flyBV = Instance.new("BodyVelocity")
	flyBV.Velocity = Vector3.new(0, 0.1, 0)
	flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	flyBV.Parent = torso
	hum.PlatformStand = true
	local spd = 0
	flyConn = RunService.Heartbeat:Connect(function()
		if not S.fly or not torso.Parent or not flyBV or not flyBV.Parent then return end
		local mx = S.flySpeed
		local moving = (flyCtl.l + flyCtl.r) ~= 0 or (flyCtl.f + flyCtl.b) ~= 0
		if moving then
			spd = math.min(spd + 0.5 + (spd / mx), mx)
		elseif spd > 0 then
			spd = math.max(spd - 1, 0)
		end
		local cam = workspace.CurrentCamera
		if moving then
			flyBV.Velocity = ((cam.CFrame.LookVector * (flyCtl.f + flyCtl.b))
				+ ((cam.CFrame * CFrame.new(flyCtl.l + flyCtl.r, (flyCtl.f + flyCtl.b) * 0.2, 0).Position) - cam.CFrame.Position)) * spd
		else
			flyBV.Velocity = Vector3.zero
		end
		flyBG.CFrame = cam.CFrame * CFrame.Angles(-math.rad((flyCtl.f + flyCtl.b) * 50 * spd / mx), 0, 0)
	end)
	local function began(i)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local k = i.KeyCode
		if k == Enum.KeyCode.W then flyCtl.f = 1
		elseif k == Enum.KeyCode.S then flyCtl.b = -1
		elseif k == Enum.KeyCode.A then flyCtl.l = -1
		elseif k == Enum.KeyCode.D then flyCtl.r = 1 end
	end
	local function ended(i)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local k = i.KeyCode
		if k == Enum.KeyCode.W then flyCtl.f = 0
		elseif k == Enum.KeyCode.S then flyCtl.b = 0
		elseif k == Enum.KeyCode.A then flyCtl.l = 0
		elseif k == Enum.KeyCode.D then flyCtl.r = 0 end
	end
	flyIn = {UserInputService.InputBegan:Connect(began), UserInputService.InputEnded:Connect(ended)}
end

local savedLight
local function fullbright(on)
	if on then
		if not savedLight then
			savedLight = {
				Brightness = Lighting.Brightness,
				ClockTime = Lighting.ClockTime,
				FogEnd = Lighting.FogEnd,
				FogStart = Lighting.FogStart,
				GlobalShadows = Lighting.GlobalShadows,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient,
				ExposureCompensation = Lighting.ExposureCompensation,
			}
		end
		Lighting.Brightness = 3
		Lighting.ClockTime = 14
		Lighting.FogEnd = 1e9
		Lighting.FogStart = 1e9
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(255, 255, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		Lighting.ExposureCompensation = 0.4
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") then v.Enabled = false end
		end
	elseif savedLight then
		for k, v in pairs(savedLight) do pcall(function() Lighting[k] = v end) end
		savedLight = nil
	end
end

task.spawn(function()
	while ALIVE do
		if S.fullbright then
			pcall(function()
				Lighting.Brightness = 3
				Lighting.ClockTime = 14
				Lighting.FogEnd = 1e9
				Lighting.GlobalShadows = false
				Lighting.Ambient = Color3.fromRGB(255, 255, 255)
				Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
			end)
		end
		task.wait(1.5)
	end
end)

bind(RunService.Heartbeat, function()
	local _, _, hum = getChar()
	if not hum then return end
	if S.speedEnabled then hum.WalkSpeed = S.speedValue end
	if S.jumpEnabled then
		hum.UseJumpPower = true
		hum.JumpPower = S.jumpValue
	end
	if S.godMode then
		pcall(function()
			hum.MaxHealth = 9e9
			hum.Health = 9e9
		end)
	end
end)

bind(UserInputService.JumpRequest, function()
	if S.infJump then
		local _, _, hum = getChar()
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

bind(player.Idled, function()
	if S.antiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new(500, 400))
		end)
	end
end)

local function serverHop()
	local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if not ok then return end
	local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok2 or not data or not data.data then return end
	local list = {}
	for _, s in ipairs(data.data) do
		if s.id ~= game.JobId and s.playing < s.maxPlayers then list[#list + 1] = s.id end
	end
	if #list > 0 then
		TeleportService:TeleportToPlaceInstance(game.PlaceId, list[math.random(#list)], player)
	end
end

bind(player.CharacterAdded, function(char)
	task.wait(1)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		if S.speedEnabled then hum.WalkSpeed = S.speedValue end
		if S.jumpEnabled then
			hum.UseJumpPower = true
			hum.JumpPower = S.jumpValue
		end
	end
	if S.fly then
		stopFly()
		task.wait(0.3)
		startFly()
	end
	tripBusy = false
	table.clear(stretched)
end)

local gui = Instance.new("ScreenGui")
gui.Name = "ZrzocksHub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
do
	local ok, h = pcall(gethui)
	gui.Parent = (ok and h) or game:GetService("CoreGui")
end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 570, 0, 450)
frame.Position = UDim2.new(0.5, -285, 0.5, -225)
frame.BackgroundColor3 = Color3.fromRGB(34, 22, 17)
frame.BackgroundTransparency = 0.04
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local side = Instance.new("Frame")
side.Size = UDim2.new(0, 132, 1, 0)
side.BackgroundColor3 = Color3.fromRGB(25, 16, 12)
side.BackgroundTransparency = 0.1
side.BorderSizePixel = 0
side.Parent = frame
Instance.new("UICorner", side).CornerRadius = UDim.new(0, 12)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(1, -20, 0, 22)
logo.Position = UDim2.new(0, 10, 0, 7)
logo.BackgroundTransparency = 1
logo.Text = "Zrzocks Hub"
logo.TextColor3 = Color3.fromRGB(235, 205, 175)
logo.TextSize = 16
logo.Font = Enum.Font.GothamBold
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = side

local tabs = {"Main", "Combat", "PvP", "Tycoon", "ESP", "Extras", "Credits"}
local tabBtn, page = {}, {}

for i, name in ipairs(tabs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -8, 0, 28)
	b.Position = UDim2.new(0, 4, 0, 40 + (i - 1) * 32)
	b.BackgroundColor3 = (i == 1) and Color3.fromRGB(62, 44, 33) or Color3.fromRGB(30, 20, 15)
	b.BackgroundTransparency = (i == 1) and 0.1 or 0.5
	b.BorderSizePixel = 0
	b.Text = "  " .. name
	b.TextColor3 = (i == 1) and Color3.fromRGB(255, 220, 180) or Color3.fromRGB(170, 150, 140)
	b.TextSize = 14
	b.Font = Enum.Font.GothamBold
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.AutoButtonColor = false
	b.Parent = side
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -148, 1, -34)
	sf.Position = UDim2.new(0, 140, 0, 10)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.ScrollBarThickness = 4
	sf.ScrollBarImageColor3 = Color3.fromRGB(255, 180, 80)
	sf.Visible = (i == 1)
	sf.Parent = frame

	tabBtn[name] = b
	page[name] = sf

	b.MouseButton1Click:Connect(function()
		for _, n in ipairs(tabs) do
			local sel = (n == name)
			tabBtn[n].BackgroundColor3 = sel and Color3.fromRGB(62, 44, 33) or Color3.fromRGB(30, 20, 15)
			tabBtn[n].BackgroundTransparency = sel and 0.1 or 0.5
			tabBtn[n].TextColor3 = sel and Color3.fromRGB(255, 220, 180) or Color3.fromRGB(170, 150, 140)
			page[n].Visible = sel
		end
	end)
end

local prof = Instance.new("Frame")
prof.Size = UDim2.new(1, -8, 0, 46)
prof.Position = UDim2.new(0, 4, 1, -50)
prof.BackgroundColor3 = Color3.fromRGB(20, 13, 10)
prof.BackgroundTransparency = 0.3
prof.BorderSizePixel = 0
prof.Parent = side
Instance.new("UICorner", prof).CornerRadius = UDim.new(0, 6)

local ava = Instance.new("ImageLabel")
ava.Size = UDim2.new(0, 32, 0, 32)
ava.Position = UDim2.new(0, 6, 0.5, -16)
ava.BackgroundColor3 = Color3.fromRGB(60, 40, 30)
ava.BorderSizePixel = 0
ava.Parent = prof
Instance.new("UICorner", ava).CornerRadius = UDim.new(1, 0)
pcall(function()
	ava.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)

local dn = Instance.new("TextLabel")
dn.Size = UDim2.new(1, -46, 0, 16)
dn.Position = UDim2.new(0, 44, 0, 8)
dn.BackgroundTransparency = 1
dn.Text = player.DisplayName
dn.TextColor3 = Color3.fromRGB(230, 210, 190)
dn.TextSize = 12
dn.Font = Enum.Font.GothamBold
dn.TextXAlignment = Enum.TextXAlignment.Left
dn.TextTruncate = Enum.TextTruncate.AtEnd
dn.Parent = prof

local un = Instance.new("TextLabel")
un.Size = UDim2.new(1, -46, 0, 12)
un.Position = UDim2.new(0, 44, 0, 24)
un.BackgroundTransparency = 1
un.Text = "@" .. player.Name
un.TextColor3 = Color3.fromRGB(150, 130, 120)
un.TextSize = 10
un.Font = Enum.Font.Gotham
un.TextXAlignment = Enum.TextXAlignment.Left
un.TextTruncate = Enum.TextTruncate.AtEnd
un.Parent = prof

local closeB = Instance.new("TextButton")
closeB.Size = UDim2.new(0, 24, 0, 24)
closeB.Position = UDim2.new(1, -30, 0, 6)
closeB.BackgroundTransparency = 1
closeB.Text = "X"
closeB.TextColor3 = Color3.fromRGB(255, 90, 90)
closeB.TextSize = 16
closeB.Font = Enum.Font.GothamBold
closeB.Parent = frame

local foldB = Instance.new("TextButton")
foldB.Size = UDim2.new(0, 24, 0, 24)
foldB.Position = UDim2.new(1, -56, 0, 6)
foldB.BackgroundTransparency = 1
foldB.Text = "-"
foldB.TextColor3 = Color3.fromRGB(190, 190, 190)
foldB.TextSize = 22
foldB.Font = Enum.Font.GothamBold
foldB.Parent = frame

local iconB = Instance.new("TextButton")
iconB.Size = UDim2.new(0, 44, 0, 44)
iconB.Position = UDim2.new(1, -64, 1, -64)
iconB.BackgroundColor3 = Color3.fromRGB(34, 22, 17)
iconB.BorderSizePixel = 0
iconB.Text = "Z"
iconB.TextColor3 = Color3.fromRGB(255, 190, 90)
iconB.TextSize = 24
iconB.Font = Enum.Font.GothamBold
iconB.Visible = false
iconB.Active = true
iconB.Draggable = true
iconB.Parent = gui
Instance.new("UICorner", iconB).CornerRadius = UDim.new(1, 0)

foldB.MouseButton1Click:Connect(function()
	frame.Visible = false
	iconB.Visible = true
end)
iconB.MouseButton1Click:Connect(function()
	frame.Visible = true
	iconB.Visible = false
end)

local function section(p, text, y)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -10, 0, 18)
	l.Position = UDim2.new(0, 5, 0, y)
	l.BackgroundTransparency = 1
	l.Text = "-- " .. text .. " --"
	l.TextColor3 = Color3.fromRGB(255, 190, 90)
	l.TextSize = 13
	l.Font = Enum.Font.GothamBold
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = p
	return y + 22
end

local function label(p, text, y, col)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -14, 0, 16)
	l.Position = UDim2.new(0, 7, 0, y)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = col or Color3.fromRGB(165, 145, 135)
	l.TextSize = 11
	l.Font = Enum.Font.Gotham
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = p
	return y + 18
end

local toggles = {}

local function toggle(p, text, key, y, cb)
	local state = S[key] and true or false
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -14, 0, 30)
	b.Position = UDim2.new(0, 7, 0, y)
	b.BackgroundColor3 = Color3.fromRGB(38, 26, 20)
	b.BackgroundTransparency = 0.2
	b.BorderSizePixel = 0
	b.Text = ""
	b.AutoButtonColor = false
	b.Parent = p
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

	local st = Instance.new("UIStroke")
	st.Color = state and Color3.fromRGB(255, 180, 80) or Color3.fromRGB(60, 45, 35)
	st.Thickness = 1
	st.Parent = b

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -60, 1, 0)
	l.Position = UDim2.new(0, 10, 0, 0)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = Color3.fromRGB(235, 220, 205)
	l.TextSize = 13
	l.Font = Enum.Font.Gotham
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = b

	local pill = Instance.new("Frame")
	pill.Size = UDim2.new(0, 38, 0, 18)
	pill.Position = UDim2.new(1, -48, 0.5, -9)
	pill.BackgroundColor3 = state and Color3.fromRGB(255, 170, 60) or Color3.fromRGB(55, 40, 32)
	pill.BorderSizePixel = 0
	pill.Parent = b
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
	knob.BackgroundColor3 = Color3.fromRGB(255, 245, 235)
	knob.BorderSizePixel = 0
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function paint()
		TweenService:Create(pill, TweenInfo.new(0.12), {BackgroundColor3 = state and Color3.fromRGB(255, 170, 60) or Color3.fromRGB(55, 40, 32)}):Play()
		TweenService:Create(knob, TweenInfo.new(0.12), {Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)}):Play()
		TweenService:Create(st, TweenInfo.new(0.12), {Color = state and Color3.fromRGB(255, 180, 80) or Color3.fromRGB(60, 45, 35)}):Play()
	end

	b.MouseButton1Click:Connect(function()
		state = not state
		S[key] = state
		paint()
		if cb then cb(state) end
	end)

	toggles[key] = function(v)
		state = v
		S[key] = v
		paint()
	end

	return y + 34
end

local function slider(p, text, min, max, def, key, y, cb)
	local val = def
	local h = Instance.new("Frame")
	h.Size = UDim2.new(1, -14, 0, 46)
	h.Position = UDim2.new(0, 7, 0, y)
	h.BackgroundColor3 = Color3.fromRGB(38, 26, 20)
	h.BackgroundTransparency = 0.2
	h.BorderSizePixel = 0
	h.Parent = p
	Instance.new("UICorner", h).CornerRadius = UDim.new(0, 6)

	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(60, 45, 35)
	st.Thickness = 1
	st.Parent = h

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -20, 0, 20)
	l.Position = UDim2.new(0, 10, 0, 4)
	l.BackgroundTransparency = 1
	l.Text = text .. ": " .. tostring(val)
	l.TextColor3 = Color3.fromRGB(235, 220, 205)
	l.TextSize = 12
	l.Font = Enum.Font.Gotham
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = h

	local bar = Instance.new("TextButton")
	bar.Size = UDim2.new(1, -20, 0, 8)
	bar.Position = UDim2.new(0, 10, 0, 28)
	bar.BackgroundColor3 = Color3.fromRGB(55, 40, 32)
	bar.BorderSizePixel = 0
	bar.Text = ""
	bar.AutoButtonColor = false
	bar.Parent = h
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(math.clamp((val - min) / (max - min), 0, 1), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 170, 60)
	fill.BorderSizePixel = 0
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local drag = false
	local function upd(i)
		local pct = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local raw = min + (max - min) * pct
		if max - min <= 2 then
			val = math.floor(raw * 100 + 0.5) / 100
		else
			val = math.floor(raw + 0.5)
		end
		fill.Size = UDim2.new(pct, 0, 1, 0)
		l.Text = text .. ": " .. tostring(val)
		if key then S[key] = val end
		if cb then cb(val) end
	end

	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = true
			upd(i)
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = false
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			upd(i)
		end
	end)

	return y + 50
end

local function button(p, text, y, cb, col)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -14, 0, 30)
	b.Position = UDim2.new(0, 7, 0, y)
	b.BackgroundColor3 = col or Color3.fromRGB(50, 34, 26)
	b.BackgroundTransparency = 0.1
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = Color3.fromRGB(255, 230, 200)
	b.TextSize = 13
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = false
	b.Parent = p
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(70, 50, 40)
	st.Thickness = 1
	st.Parent = b

	b.MouseEnter:Connect(function()
		TweenService:Create(st, TweenInfo.new(0.1), {Color = Color3.fromRGB(255, 170, 60)}):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(st, TweenInfo.new(0.1), {Color = Color3.fromRGB(70, 50, 40)}):Play()
	end)
	b.MouseButton1Click:Connect(function()
		if cb then cb(b) end
	end)
	return y + 34
end

local function dropdown(p, text, options, key, y, cb)
	local opts = options
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -14, 0, 30)
	holder.Position = UDim2.new(0, 7, 0, y)
	holder.BackgroundColor3 = Color3.fromRGB(38, 26, 20)
	holder.BackgroundTransparency = 0.2
	holder.BorderSizePixel = 0
	holder.Parent = p
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(60, 45, 35)
	st.Thickness = 1
	st.Parent = holder

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromScale(1, 1)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = holder

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(0, 110, 1, 0)
	l.Position = UDim2.new(0, 10, 0, 0)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = Color3.fromRGB(235, 220, 205)
	l.TextSize = 13
	l.Font = Enum.Font.Gotham
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = holder

	local val = Instance.new("TextLabel")
	val.Size = UDim2.new(1, -145, 1, 0)
	val.Position = UDim2.new(0, 122, 0, 0)
	val.BackgroundTransparency = 1
	val.Text = tostring(S[key])
	val.TextColor3 = Color3.fromRGB(255, 170, 60)
	val.TextSize = 12
	val.Font = Enum.Font.GothamBold
	val.TextXAlignment = Enum.TextXAlignment.Right
	val.TextTruncate = Enum.TextTruncate.AtEnd
	val.Parent = holder

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(0, 20, 1, 0)
	arrow.Position = UDim2.new(1, -22, 0, 0)
	arrow.BackgroundTransparency = 1
	arrow.Text = ">"
	arrow.TextColor3 = Color3.fromRGB(255, 170, 60)
	arrow.TextSize = 14
	arrow.Font = Enum.Font.GothamBold
	arrow.Parent = holder

	btn.MouseButton1Click:Connect(function()
		local idx = table.find(opts, S[key]) or 1
		idx = (idx % #opts) + 1
		S[key] = opts[idx]
		val.Text = tostring(S[key])
		if cb then cb(S[key]) end
	end)

	local api = {}
	function api.set(newOpts)
		opts = newOpts
		if not table.find(opts, S[key]) then S[key] = opts[1] end
		val.Text = tostring(S[key])
	end
	return y + 34, api
end

local m = page["Main"]
local y = 5
y = section(m, "COLLECTORS", y)
y = toggle(m, "KEY COLLECTOR (teleport)", "keyCollect", y)
y = toggle(m, "CRATE ATTRACTOR (pull to me)", "attract", y)
y = toggle(m, "BELL TELEPORT", "bellTeleport", y)
y = slider(m, "Attract Power", 40, 400, 140, "attractPower", y)
y = slider(m, "Collect Dwell", 0.05, 1, 0.15, "collectDelay", y)
y = section(m, "TYCOON", y)
y = toggle(m, "AUTO BUY (green buttons)", "autoBuy", y)
y = toggle(m, "AUTO COLLECT MONEY", "collector", y)
y = toggle(m, "AUTO GEN KEYS", "autoKeys", y)
y = slider(m, "Cash Threshold", 0, 100000, 0, "cashThreshold", y)
y = section(m, "WEAPONS", y)
y = toggle(m, "AUTO RECEIVE WEAPON", "autoWeapons", y)
local weaponDrop
y, weaponDrop = dropdown(m, "Weapon Stand", standNames, "selectedWeapon", y)
dropdownRefresh = function(names)
	if weaponDrop then weaponDrop.set(names) end
end
y = button(m, "RESCAN WEAPON STANDS", y, function(b)
	scanStands()
	b.Text = "FOUND: " .. tostring(#standNames - 1)
	task.delay(1.5, function()
		if b.Parent then b.Text = "RESCAN WEAPON STANDS" end
	end)
end)
m.CanvasSize = UDim2.new(0, 0, 0, y + 20)

local c = page["Combat"]
y = 5
y = section(c, "KILL AURA", y)
y = toggle(c, "ENABLE KILL AURA", "killAura", y)
y = toggle(c, "STRETCH WEAPON HITBOX", "kaStretch", y)
y = toggle(c, "AUTO EQUIP WEAPON", "kaEquip", y)
y = slider(c, "Weapon Reach", 10, 200, 60, "kaReach", y)
y = slider(c, "Range", 5, 200, 30, "kaRange", y)
y = slider(c, "Max Targets", 1, 30, 10, "kaMax", y)
y = slider(c, "Attack Delay", 0.03, 1, 0.08, "kaDelay", y)
y = toggle(c, "FACE TARGET", "kaFace", y)
y = toggle(c, "SHOW RANGE RING", "kaRing", y)
y = section(c, "TARGETS", y)
y = toggle(c, "ZOMBIES", "kaZombies", y)
y = toggle(c, "CLONES", "kaClones", y)
y = toggle(c, "PLAYERS", "kaPlayers", y)
y = toggle(c, "SKIP FRIENDS", "kaSkipFriends", y)
y = toggle(c, "SKIP TEAMMATES", "kaSkipTeam", y)
y = toggle(c, "SKIP FORCEFIELD", "kaSkipFF", y)
y = section(c, "AUTO FARM", y)
y = toggle(c, "TELEPORT TO NEAREST TARGET", "autoFarm", y)
y = slider(c, "Search Range", 50, 2000, 400, "farmRange", y)
y = slider(c, "Stand Distance", 2, 20, 6, "farmStand", y)
c.CanvasSize = UDim2.new(0, 0, 0, y + 20)

local pv = page["PvP"]
y = 5
y = section(pv, "AIMBOT", y)
y = toggle(pv, "AIMBOT (hold RMB)", "aimbot", y)
y = toggle(pv, "ALWAYS ON (no key)", "aimAlways", y)
y = toggle(pv, "SHOW FOV CIRCLE", "aimFovShow", y)
y = toggle(pv, "WALL CHECK", "aimWall", y)
y = slider(pv, "FOV", 20, 700, 150, "aimFov", y)
y = slider(pv, "Smoothness (0 = snap)", 0, 0.95, 0.3, "aimSmooth", y)
y = slider(pv, "Prediction", 0, 0.4, 0, "aimPred", y)
y = slider(pv, "Max Distance", 50, 2000, 800, "aimMaxDist", y)
y = section(pv, "TRIGGERBOT", y)
y = toggle(pv, "TRIGGERBOT", "triggerbot", y)
y = toggle(pv, "TOUCH DAMAGE (real hit)", "trigTouch", y)
y = slider(pv, "Trigger Delay", 0.03, 0.5, 0.08, "trigDelay", y)
y = section(pv, "AIM TARGETS", y)
y = toggle(pv, "PLAYERS", "aimPlayers", y)
y = toggle(pv, "ZOMBIES", "aimZombies", y)
y = toggle(pv, "CLONES", "aimClones", y)
y = section(pv, "HITBOX EXPANDER", y)
y = toggle(pv, "ENABLE HITBOX", "hitbox", y)
y = slider(pv, "Hitbox Size", 2, 40, 10, "hbSize", y)
y = toggle(pv, "HB PLAYERS", "hbPlayers", y)
y = toggle(pv, "HB ZOMBIES", "hbZombies", y)
y = toggle(pv, "HB CLONES", "hbClones", y)
pv.CanvasSize = UDim2.new(0, 0, 0, y + 20)

local ty = page["Tycoon"]
y = 5
y = section(ty, "PROTECTION", y)
y = toggle(ty, "SAFE MODE (no void teleports)", "safeMode", y)
y = toggle(ty, "FAKE WALKING", "fakeWalk", y)
y = toggle(ty, "FAKE JUMPING", "fakeJump", y)
y = slider(ty, "Jump Interval", 0.4, 5, 1.2, "fakeJumpEvery", y)
y = toggle(ty, "NOCLIP WHILE MOVING", "moveNoclip", y)
y = section(ty, "DIAGNOSTICS", y)
local diagLabel
diagLabel = label(ty, "Press CHECK to inspect game objects.", y)
y = y + 4
y = button(ty, "CHECK TYCOON", y, function()
	local zone = getZone()
	local _, stored = getCash()
	local kp = getKeyGen()
	local nw = 0
	for _ in pairs(stands) do nw = nw + 1 end
	btnCache.t = 0
	local list = btnList()
	local g = 0
	for _, p in ipairs(list) do if isGreen(p) then g = g + 1 end end
	diagLabel.Text = string.format("Zone:%s Cash:%s Key:%s Stands:%d Btn:%d/%d",
		zone and zone.Name or "NONE", fmtMoney(stored),
		kp and (isGreen(kp) and "READY" or "wait") or "NONE", nw, g, #list)
end)
y = button(ty, "CHECK FOLDERS", y, function()
	local out = {}
	for _, n in ipairs({CFG.KeyFolder, CFG.CrateFolder, CFG.BellFolder, CFG.ZombieFolder, CFG.CloneFolder}) do
		local f = workspace:FindFirstChild(n)
		out[#out + 1] = n:gsub("Folder", "") .. ":" .. (f and #f:GetChildren() or "X")
	end
	diagLabel.Text = table.concat(out, " ")
end)
y = button(ty, "LIST WEAPON STANDS", y, function()
	scanStands()
	diagLabel.Text = table.concat(standNames, ", "):sub(1, 90)
end)
ty.CanvasSize = UDim2.new(0, 0, 0, y + 20)

local e = page["ESP"]
y = 5
y = section(e, "HIGHLIGHTS (cap 30)", y)
y = toggle(e, "ZOMBIE ESP", "espZombie", y)
y = toggle(e, "CLONE ESP", "espClone", y)
y = toggle(e, "PLAYER ESP", "espPlayer", y)
y = toggle(e, "NAME / HP / DISTANCE", "espLabels", y)
y = slider(e, "ESP Range", 50, 3000, 500, "espRange", y)
e.CanvasSize = UDim2.new(0, 0, 0, y + 20)

local ex = page["Extras"]
y = 5
y = section(ex, "MOVEMENT", y)
y = slider(ex, "WalkSpeed", 16, 300, 100, "speedValue", y)
y = toggle(ex, "ENABLE SPEED", "speedEnabled", y)
y = slider(ex, "JumpPower", 50, 400, 100, "jumpValue", y)
y = toggle(ex, "ENABLE JUMP", "jumpEnabled", y)
y = toggle(ex, "INFINITE JUMP", "infJump", y)
y = toggle(ex, "NOCLIP", "noclip", y)
y = slider(ex, "Fly Speed", 10, 200, 60, "flySpeed", y)
y = toggle(ex, "FLY (WASD)", "fly", y, function(v)
	if v then startFly() else stopFly() end
end)
y = section(ex, "VISUALS", y)
y = toggle(ex, "FULLBRIGHT", "fullbright", y, function(v) fullbright(v) end)
y = section(ex, "UTILITY", y)
y = toggle(ex, "ANTI-AFK", "antiAFK", y)
y = toggle(ex, "GOD MODE (client visual)", "godMode", y)
y = button(ex, "REJOIN SERVER", y, function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
end)
y = button(ex, "SERVER HOP", y, function() task.spawn(serverHop) end)
y = button(ex, "COPY JOB ID", y, function(b)
	if setclipboard then
		setclipboard(game.JobId)
		b.Text = "COPIED"
		task.delay(1.2, function()
			if b.Parent then b.Text = "COPY JOB ID" end
		end)
	end
end)
y = button(ex, "RESET CHARACTER", y, function()
	local _, _, hum = getChar()
	if hum then hum.Health = 0 end
end)
y = section(ex, "PANIC", y)
y = button(ex, "STOP EVERYTHING", y, function()
	local keys = {"killAura","autoFarm","keyCollect","autoBuy","collector","autoKeys","autoWeapons",
		"attract","bellTeleport","aimbot","triggerbot","hitbox","espZombie","espClone","espPlayer",
		"fly","noclip","godMode"}
	for _, k in ipairs(keys) do
		S[k] = false
		if toggles[k] then toggles[k](false) end
	end
	stopFly()
	unhitbox()
	unstretch()
	killRing()
	fullbright(false)
	S.fullbright = false
	if toggles.fullbright then toggles.fullbright(false) end
	for _, h in pairs(espH) do h:Destroy() end
	for _, b in pairs(espB) do b:Destroy() end
	table.clear(espH)
	table.clear(espB)
	for p, o in pairs(noclipOrig) do
		if p.Parent then p.CanCollide = o end
		noclipOrig[p] = nil
	end
end, Color3.fromRGB(150, 40, 40))
ex.CanvasSize = UDim2.new(0, 0, 0, y + 20)

local cr = page["Credits"]
y = 10
y = section(cr, "ZRZOCKS HUB", y)
y = label(cr, "Creator: zrzock", y, Color3.fromRGB(255, 220, 180))
y = label(cr, "Crate Attractor - pulls crates to you", y)
y = label(cr, "Key / Bell - instant teleport to item", y)
y = label(cr, "Cash - teleport to giver, no pulling", y)
y = label(cr, "Weapon Stand selector from AllModels", y)
y = label(cr, "Kill Aura - weapon hitbox stretch + touch", y)
y = label(cr, "Aimbot via RenderStep / Triggerbot touch", y)
y = label(cr, "ESP / Fly / Fullbright / Server Hop", y)
y = y + 6
y = label(cr, "No external libraries. No console spam.", y, Color3.fromRGB(255, 190, 90))
cr.CanvasSize = UDim2.new(0, 0, 0, y + 20)

local statsBar = Instance.new("TextLabel")
statsBar.Size = UDim2.new(1, -148, 0, 16)
statsBar.Position = UDim2.new(0, 140, 1, -20)
statsBar.BackgroundTransparency = 1
statsBar.Text = ""
statsBar.TextColor3 = Color3.fromRGB(165, 145, 135)
statsBar.TextSize = 11
statsBar.Font = Enum.Font.Code
statsBar.TextXAlignment = Enum.TextXAlignment.Left
statsBar.TextTruncate = Enum.TextTruncate.AtEnd
statsBar.Parent = frame

local function cleanup()
	ALIVE = false
	pcall(function() RunService:UnbindFromRenderStep(AIM_BIND) end)
	stopFly()
	unhitbox()
	unstretch()
	killRing()
	fullbright(false)
	for _, h in pairs(espH) do h:Destroy() end
	for _, b in pairs(espB) do b:Destroy() end
	for p, o in pairs(noclipOrig) do
		if p.Parent then p.CanCollide = o end
	end
	for _, g in pairs(groups) do
		if g.conn then g.conn:Disconnect() end
	end
	for _, cn in ipairs(CONNS) do pcall(function() cn:Disconnect() end) end
	if fovGui then fovGui:Destroy() end
	gui:Destroy()
end

closeB.MouseButton1Click:Connect(cleanup)

bind(UserInputService.InputBegan, function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightAlt then
		gui.Enabled = not gui.Enabled
	end
	if i.UserInputType == Enum.UserInputType.MouseButton2 then
		S.aimHeld = true
	end
end)

bind(UserInputService.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton2 then
		S.aimHeld = false
	end
end)

task.spawn(function()
	while ALIVE do
		local _, stored = getCash()
		statsBar.Text = string.format("K:%d  R:%d  Items:%d  Built:%d  Keys:%d  Cash:%s  W:%d  Block:%d  [%s]",
			STATS.kills, STATS.inRange, STATS.items, STATS.built, STATS.keys,
			fmtMoney(stored), STATS.weapons, STATS.blocked, STATS.status)
		task.wait(0.5)
	end
end)

scanStands()
