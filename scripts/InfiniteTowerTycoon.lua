-- ============================================
-- ZRZOCKS // INFINITE TOWER TYCOON
-- Full rewrite: Kill Aura, Auto Farm, Safe Move, Smart Collect, PvP, Stats
-- ============================================

local UI_URL = "https://raw.githubusercontent.com/zrz-blip/zrzock-menu/refs/heads/main/ZrzocksUI.lua"
local okUI, ZrzocksUI = pcall(function()
    return loadstring(game:HttpGet(UI_URL), "@ZrzocksUI")()
end)
if not okUI then
    error("[zrzocks] UI failed to load: " .. tostring(ZrzocksUI))
end

-- ============================================
-- SERVICES
-- ============================================
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local VirtualUser       = game:GetService("VirtualUser")
local TeleportService   = game:GetService("TeleportService")
local HttpService       = game:GetService("HttpService")
local Lighting          = game:GetService("Lighting")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ============================================
-- CONFIG
-- ============================================
local CFG = {
    KeyFolder       = "KeyFolder",
    CrateFolder     = "CrateFolder",
    BoneFolder      = "BoneFolder",
    ButtonFolder    = "AllButtons",
    ZombieFolder    = "ZombieFolder",
    CloneFolder     = "CloneFolder",
    AllModels       = "AllModels",
    CashGiver       = "CashGiver",
    CashGui         = "SurfaceGui",
    CashLabel       = "ValueLabel",
    CashPart        = "TouchPart",
    KeyGenModel     = "Key generator",
    DetectPart      = "DetectPart",
    OwnClonePattern = "CLONE{a}",

    MoveSpeed       = 140,
    Dwell           = 0.15,
    RetryAfter      = 6,
    StandOffset     = Vector3.new(0, 3, 0),

    Green           = Color3.fromRGB(0, 255, 0),
    Red             = Color3.fromRGB(255, 0, 0),
    ColorTolerance  = 0.03,

    ESPCap          = 30,
}

-- ============================================
-- STATE
-- ============================================
local S = {
    -- collect / tycoon
    keyCollect      = false,
    attract         = false,
    autoBuy         = false,
    collector       = false,
    leafTeleport    = false,
    autoKeys        = false,
    autoWeapons     = false,
    collectorDelay  = 5,
    cashThreshold   = 0,
    moveMethod      = "Tween",
    moveSpeed       = CFG.MoveSpeed,
    dwell           = CFG.Dwell,
    retryAfter      = CFG.RetryAfter,
    maxDistance     = 0,
    returnHome      = true,
    moveNoclip      = true,
    buildBlacklist  = {},

    -- combat
    killAura        = false,
    kaRange         = 25,
    kaDelay         = 0.1,
    kaMax           = 3,
    kaMethod        = "Tool + Touch",
    kaEquip         = true,
    kaWeapon        = "",
    kaFace          = false,
    kaRing          = false,
    kaZombies       = true,
    kaClones        = true,
    kaPlayers       = false,
    kaWhitelist     = {},
    kaSkipFriends   = true,
    kaSkipTeam      = true,
    kaSkipFF        = true,
    kaNpcIgnore     = {},

    -- auto farm
    autoFarm        = false,
    farmRange       = 400,
    farmSpeed       = 120,
    farmStand       = 6,

    -- legit
    fakeWalk        = true,
    fakeJump        = true,
    fakeJumpEvery   = 1.2,

    -- pvp
    aimbot          = false,
    aimAlways       = false,
    aimHeld         = false,
    aimPart         = "Head",
    aimPriority     = "Closest To Crosshair",
    aimFov          = 150,
    aimFovShow      = true,
    aimCenter       = "Mouse",
    aimSmooth       = 0.25,
    aimPred         = 0,
    aimMaxDist      = 500,
    aimWall         = true,
    aimPlayers      = true,
    aimZombies      = false,
    aimClones       = false,

    triggerbot      = false,
    trigDelay       = 0.1,

    hitbox          = false,
    hbSize          = 8,
    hbPlayers       = true,
    hbZombies       = false,
    hbClones        = false,

    -- esp
    espZombie       = false,
    espClone        = false,
    espPlayer       = false,
    espLabels       = true,
    espHideTeam     = false,
    espRange        = 400,
    espZombieColor  = Color3.fromRGB(120, 255, 120),
    espCloneColor   = Color3.fromRGB(255, 170, 60),
    espPlayerColor  = Color3.fromRGB(90, 200, 255),

    -- player
    speedEnabled    = false,
    speedValue      = 100,
    jumpEnabled     = false,
    jumpValue       = 100,
    infJump         = false,
    noclip          = false,
    fly             = false,
    flySpeed        = 50,
    antiAFK         = false,
    godMode         = false,
    fullbright      = false,
}

local STATS = {
    kills = 0, collected = 0, built = 0,
    keyTrips = 0, cashTrips = 0, weaponTrips = 0,
    inRange = 0, pending = 0, cashStored = nil,
    status = "Idle",
}

local ALIVE = true
local CONNECTIONS = {}

local function bind(signal, fn)
    local c = signal:Connect(fn)
    table.insert(CONNECTIONS, c)
    return c
end

-- ============================================
-- HELPERS
-- ============================================
local function getChar()
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hrp and hum and hum.Health > 0 then
        return char, hrp, hum
    end
end

local function has(list, value)
    for _, v in ipairs(list or {}) do
        if v == value then return true end
    end
    return false
end

local function nameMatches(name, list)
    local lname = string.lower(name)
    for _, n in ipairs(list or {}) do
        if n ~= "" and string.find(lname, string.lower(n), 1, true) then
            return true
        end
    end
    return false
end

local function rootOf(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart")
end

local function colorIs(part, target)
    local c, tol = part.Color, CFG.ColorTolerance
    return math.abs(c.R - target.R) <= tol
        and math.abs(c.G - target.G) <= tol
        and math.abs(c.B - target.B) <= tol
end

local function isGreen(part) return colorIs(part, CFG.Green) end

local function touchPart(hrp, part)
    if typeof(firetouchinterest) == "function" and part then
        pcall(firetouchinterest, hrp, part, 0)
        pcall(firetouchinterest, hrp, part, 1)
    end
end

local function safeFire(fn, ...)
    if typeof(fn) == "function" then
        pcall(fn, ...)
    end
end

-- ============================================
-- MONEY PARSING
-- ============================================
local SUFFIX_MULT = {
    K = 1e3, M = 1e6, B = 1e9, T = 1e12,
    QA = 1e15, QI = 1e18, SX = 1e21, SP = 1e24,
    OC = 1e27, NO = 1e30, DC = 1e33,
}
local SUFFIX_ORDER = {
    {"Dc",1e33},{"No",1e30},{"Oc",1e27},{"Sp",1e24},{"Sx",1e21},
    {"Qi",1e18},{"Qa",1e15},{"T",1e12},{"B",1e9},{"M",1e6},{"K",1e3},
}

local function parseMoney(s)
    if type(s) ~= "string" then return nil end
    s = string.gsub(s, "[%$,%s]", "")
    local num, suf = string.match(s, "(%d[%d%.]*)%s*(%a*)")
    num = tonumber(num)
    if not num then return nil end
    local mult = SUFFIX_MULT[string.upper(suf or "")]
    return mult and (num * mult) or num
end

local function formatMoney(n)
    if not n then return "?" end
    for _, s in ipairs(SUFFIX_ORDER) do
        if n >= s[2] then
            local v = string.gsub(string.format("%.2f", n / s[2]), "%.?0+$", "")
            return "$" .. v .. s[1]
        end
    end
    return "$" .. string.gsub(string.format("%.2f", n), "%.?0+$", "")
end

-- ============================================
-- ZONE (твоя зона, а не перебор всех)
-- ============================================
local function getMyZone()
    local ok, sp = pcall(function() return player.RespawnLocation end)
    if ok and sp and sp.Parent then return sp.Parent end
    -- fallback: ищем зону с CashGiver, если спавн не выбран
    local zones = workspace:FindFirstChild("Zones")
    if zones then
        for _, z in ipairs(zones:GetChildren()) do
            local am = z:FindFirstChild(CFG.AllModels)
            if am and am:FindFirstChild(CFG.CashGiver) then
                return z
            end
        end
    end
    return nil
end

local function getAllModels()
    local z = getMyZone()
    return z and z:FindFirstChild(CFG.AllModels)
end

local function getCashInfo()
    local am = getAllModels()
    local m = am and am:FindFirstChild(CFG.CashGiver)
    if not m then return nil end
    local gui = m:FindFirstChild(CFG.CashGui, true)
    local lbl = gui and gui:FindFirstChild(CFG.CashLabel, true)
    local part = m:FindFirstChild(CFG.CashPart, true)
    if not part then
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") and d:FindFirstChild("TouchInterest") then
                part = d
                break
            end
        end
    end
    if not part then
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") and not d.Name:lower():find("gui") then
                part = d
                break
            end
        end
    end
    return part, parseMoney(lbl and lbl.Text), lbl and lbl.Text
end

local function getKeyGenPart()
    local am = getAllModels()
    local m = am and am:FindFirstChild(CFG.KeyGenModel)
    return m and m:FindFirstChild(CFG.DetectPart, true)
end

-- ============================================
-- FAKE MOTION + SAFE MOVE
-- ============================================
local moveToken = 0
local activeTween = nil
local lastJump = 0
local wander = 0

local function fakeMotion(hrp, hum, dir)
    local flat = Vector3.new(dir.X, 0, dir.Z)
    if S.fakeWalk and flat.Magnitude > 0.01 then
        flat = flat.Unit
        pcall(function() hum:Move(flat, false) end)
        hrp.AssemblyLinearVelocity = flat * hum.WalkSpeed
    else
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
    hrp.AssemblyAngularVelocity = Vector3.zero
    if S.fakeJump then
        local now = os.clock()
        if now - lastJump >= S.fakeJumpEvery then
            lastJump = now
            hum.Jump = true
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
        end
    end
end

local function moveTo(cf, speed, instant)
    local _, hrp, hum = getChar()
    if not hrp then return false end

    moveToken = moveToken + 1
    local mine = moveToken

    if instant or S.moveMethod == "Teleport" then
        hrp.CFrame = cf
        hrp.AssemblyLinearVelocity = Vector3.zero
        fakeMotion(hrp, hum, Vector3.new(math.sin(os.clock()), 0, math.cos(os.clock())))
        return true
    end

    local dist = (hrp.Position - cf.Position).Magnitude
    local dur = math.max(dist / math.max(speed or S.moveSpeed, 1), 0.03)
    local tw = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), {CFrame = cf})
    activeTween = tw
    local done = false
    local conn = tw.Completed:Connect(function() done = true end)
    tw:Play()

    local t0 = os.clock()
    while not done and ALIVE and hrp.Parent and mine == moveToken and os.clock() - t0 < dur + 1.5 do
        local _, _, h = getChar()
        if h then
            fakeMotion(hrp, h, cf.Position - hrp.Position)
        end
        RunService.Heartbeat:Wait()
    end

    conn:Disconnect()
    if not done then tw:Cancel() end
    if activeTween == tw then activeTween = nil end
    return done
end

local function holdAt(pinCF)
    local _, hrp, hum = getChar()
    if not hrp then return false end
    wander = wander + 0.12
    fakeMotion(hrp, hum, Vector3.new(math.sin(wander), 0, math.cos(wander)))
    if pinCF then hrp.CFrame = pinCF end
    RunService.Heartbeat:Wait()
    return true
end

-- универсальный "поездка": доехать → постоять → активировать → вернуться
local tripOrigin = nil
local tripBusy = false

local function visit(opts)
    local _, hrp = getChar()
    if not hrp then return false end
    if not tripOrigin then
        tripOrigin = hrp.CFrame
    end
    tripBusy = true

    local target = CFrame.new(opts.pos)
    local instant = (opts.mode == "Teleport")
    moveTo(target, opts.speed or S.moveSpeed, instant)

    local t0 = os.clock()
    local minWait = opts.minWait or S.dwell
    local maxWait = opts.maxWait or (minWait + 1.2)
    repeat
        if opts.activate then
            local _, h = getChar()
            if h then pcall(opts.activate, h) end
        end
        holdAt(target)
        if opts.done and opts.done() then break end
    until os.clock() - t0 > maxWait or not ALIVE

    if opts.back and tripOrigin then
        moveTo(tripOrigin, opts.speed or S.moveSpeed, instant)
    end
    tripBusy = false
    return true
end

local function endTrip()
    if tripBusy and tripOrigin and S.returnHome then
        pcall(function() moveTo(tripOrigin, S.moveSpeed, S.moveMethod == "Teleport") end)
    end
    tripBusy = false
    tripOrigin = nil
end

-- ============================================
-- NOCLIP (с восстановлением оригиналов)
-- ============================================
local noclipOrig = {}
local noclipActive = false

bind(RunService.Stepped, function()
    local want = S.noclip or ((tripBusy or S.autoFarm) and S.moveNoclip)
    local char = player.Character
    if want and char then
        noclipActive = true
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                if noclipOrig[p] == nil then noclipOrig[p] = p.CanCollide end
                p.CanCollide = false
            end
        end
    elseif noclipActive then
        noclipActive = false
        for p, orig in pairs(noclipOrig) do
            if p.Parent then p.CanCollide = orig end
            noclipOrig[p] = nil
        end
    end
end)

-- ============================================
-- NPC TRACKING
-- ============================================
local npcGroups = {
    Zombies = { folderName = CFG.ZombieFolder, set = {} },
    Clones  = { folderName = CFG.CloneFolder,  set = {} },
}
local ownCloneName = string.lower((string.gsub(CFG.OwnClonePattern, "{a}", player.Name)))

local function trackHumanoid(g, d)
    if not d:IsA("Humanoid") then return end
    local model = d.Parent
    if model and model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
        g.set[model] = d
    end
end

local function refreshGroup(g)
    local folder = workspace:FindFirstChild(g.folderName)
    if folder == g.folder then return end
    if g.conn then g.conn:Disconnect() end
    g.conn, g.set, g.folder = nil, {}, folder
    if folder then
        for _, d in ipairs(folder:GetDescendants()) do trackHumanoid(g, d) end
        g.conn = folder.DescendantAdded:Connect(function(d) trackHumanoid(g, d) end)
    end
end

task.spawn(function()
    while ALIVE do
        for _, g in pairs(npcGroups) do pcall(refreshGroup, g) end
        task.wait(1)
    end
end)

-- ============================================
-- TARGETING
-- ============================================
local friendCache = {}
local function isFriend(plr)
    local c = friendCache[plr.UserId]
    if c == nil then
        local ok, res = pcall(player.IsFriendsWith, player, plr.UserId)
        c = (ok and res) and true or false
        friendCache[plr.UserId] = c
    end
    return c
end

local function whitelisted(plr)
    for _, n in ipairs(S.kaWhitelist) do
        local l = string.lower(n)
        if l == string.lower(plr.Name) or l == string.lower(plr.DisplayName) then
            return true
        end
    end
    return false
end

local function skipPlayer(plr, model, mode)
    if not mode then return false end
    local sameTeam = plr.Team ~= nil and plr.Team == player.Team
    if mode == "team" then return sameTeam end
    return whitelisted(plr)
        or (S.kaSkipFriends and isFriend(plr))
        or (S.kaSkipTeam and sameTeam)
        or (S.kaSkipFF and model:FindFirstChildOfClass("ForceField") ~= nil)
end

local function eachTarget(kinds, mode, fn)
    local myChar = player.Character
    for _, kind in ipairs({"Zombies", "Clones"}) do
        if has(kinds, kind) then
            local g = npcGroups[kind]
            for model, hum in pairs(g.set) do
                if not model:IsDescendantOf(workspace) then
                    g.set[model] = nil
                elseif model ~= myChar and hum.Health > 0
                    and string.lower(model.Name) ~= ownCloneName
                    and not nameMatches(model.Name, S.kaNpcIgnore) then
                    local root = rootOf(model)
                    if root then
                        fn({model = model, hum = hum, root = root, kind = kind})
                    end
                end
            end
        end
    end
    if has(kinds, "Players") then
        for _, plr in ipairs(Players:GetPlayers()) do
            local model = plr ~= player and plr.Character
            if model then
                local hum = model:FindFirstChildOfClass("Humanoid")
                local root = model:FindFirstChild("HumanoidRootPart")
                if hum and root and hum.Health > 0 and not skipPlayer(plr, model, mode) then
                    fn({model = model, hum = hum, root = root, kind = "Players", player = plr})
                end
            end
        end
    end
end

local function getTargets(origin, range, kinds, mode)
    local out = {}
    eachTarget(kinds, mode, function(t)
        t.dist = (t.root.Position - origin).Magnitude
        if t.dist <= range then out[#out + 1] = t end
    end)
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

local function combatKinds()
    local k = {}
    if S.kaZombies then k[#k+1] = "Zombies" end
    if S.kaClones then k[#k+1] = "Clones" end
    if S.kaPlayers then k[#k+1] = "Players" end
    return k
end

local function aimKinds()
    local k = {}
    if S.aimPlayers then k[#k+1] = "Players" end
    if S.aimZombies then k[#k+1] = "Zombies" end
    if S.aimClones then k[#k+1] = "Clones" end
    return k
end

local function hbKinds()
    local k = {}
    if S.hbPlayers then k[#k+1] = "Players" end
    if S.hbZombies then k[#k+1] = "Zombies" end
    if S.hbClones then k[#k+1] = "Clones" end
    return k
end

-- ============================================
-- KILL AURA
-- ============================================
local hooked = setmetatable({}, {__mode = "k"})
local function watchKill(hum)
    if hooked[hum] then return end
    hooked[hum] = true
    hum.Died:Connect(function() STATS.kills = STATS.kills + 1 end)
end

local function getWeapon(char, hum)
    local pref = string.lower(S.kaWeapon or "")
    local tool = char:FindFirstChildOfClass("Tool")
    if tool and (pref == "" or string.find(string.lower(tool.Name), pref, 1, true)) then
        return tool
    end
    if S.kaEquip then
        local bp = player:FindFirstChildOfClass("Backpack")
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and (pref == "" or string.find(string.lower(t.Name), pref, 1, true)) then
                    pcall(function() hum:EquipTool(t) end)
                    return t
                end
            end
        end
    end
    return tool
end

local function attack(t, weapon)
    watchKill(t.hum)
    local method = S.kaMethod

    if (method == "Tool + Touch" or method == "Tool Only") and weapon then
        pcall(function() weapon:Activate() end)
    end

    if (method == "Tool + Touch" or method == "Touch Only") and weapon then
        local handle = weapon:FindFirstChild("Handle") or weapon:FindFirstChildWhichIsA("BasePart")
        if handle and typeof(firetouchinterest) == "function" then
            pcall(firetouchinterest, t.root, handle, 0)
            pcall(firetouchinterest, t.root, handle, 1)
            local head = t.model:FindFirstChild("Head")
            if head then
                pcall(firetouchinterest, head, handle, 0)
                pcall(firetouchinterest, head, handle, 1)
            end
        end
    end
end

local function auraStep()
    local char, hrp, hum = getChar()
    if not char then return end
    local targets = getTargets(hrp.Position, S.kaRange, combatKinds(), "full")
    STATS.inRange = #targets
    if #targets == 0 then return end

    local weapon = getWeapon(char, hum)
    if S.kaFace and not tripBusy and not S.autoFarm then
        local p = targets[1].root.Position
        hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(p.X, hrp.Position.Y, p.Z))
    end
    for i = 1, math.min(#targets, S.kaMax) do
        attack(targets[i], weapon)
    end
end

task.spawn(function()
    while ALIVE do
        if S.killAura then
            local ok, err = pcall(auraStep)
            if not ok then warn("[zrzocks] aura: " .. tostring(err)) end
        else
            STATS.inRange = 0
        end
        task.wait(S.kaDelay)
    end
end)

-- range ring
local ring = nil
local function destroyRing()
    if ring then ring:Destroy() end
    ring = nil
end

bind(RunService.RenderStepped, function()
    local _, hrp = getChar()
    if S.kaRing and S.killAura and hrp then
        if not ring or not ring.Parent then
            ring = Instance.new("Part")
            ring.Name = "zrz_range"
            ring.Shape = Enum.PartType.Cylinder
            ring.Anchored = true
            ring.CanCollide = false
            ring.CanTouch = false
            ring.CanQuery = false
            ring.CastShadow = false
            ring.Material = Enum.Material.Neon
            ring.Transparency = 0.8
            ring.Color = Color3.fromRGB(225, 25, 45)
            ring.Parent = camera
        end
        local r = S.kaRange
        ring.Size = Vector3.new(0.15, r * 2, r * 2)
        ring.CFrame = CFrame.new(hrp.Position - Vector3.new(0, 2.9, 0)) * CFrame.Angles(0, 0, math.rad(90))
    elseif ring then
        destroyRing()
    end
end)

-- ============================================
-- AUTO FARM
-- ============================================
task.spawn(function()
    while ALIVE do
        local waitTime = 0.15
        if S.autoFarm and not tripBusy then
            local _, hrp = getChar()
            if hrp then
                local targets = getTargets(hrp.Position, S.farmRange, combatKinds(), "full")
                local t = targets[1]
                if t and t.dist > S.farmStand + 3 then
                    STATS.status = "Farming"
                    local back = t.root.Position - t.root.CFrame.LookVector * S.farmStand
                    local ok, err = pcall(function()
                        moveTo(CFrame.lookAt(back, t.root.Position), S.farmSpeed)
                    end)
                    if not ok then warn("[zrzocks] farm: " .. tostring(err)) end
                    waitTime = 0
                else
                    STATS.status = "Idle"
                end
            end
        else
            STATS.status = tripBusy and "Auto trip" or "Idle"
        end
        task.wait(waitTime)
    end
end)

-- ============================================
-- AIMBOT / TRIGGERBOT / HITBOX
-- ============================================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function aimPartOf(model, choice)
    if choice == "Torso" then
        return model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or rootOf(model)
    end
    return model:FindFirstChild(choice) or rootOf(model)
end

local function visibleFrom(cam, pos, t)
    local list = {t.model}
    if player.Character then list[2] = player.Character end
    rayParams.FilterDescendantsInstances = list
    return workspace:Raycast(cam.CFrame.Position, pos - cam.CFrame.Position, rayParams) == nil
end

local function getAimTarget(cam)
    local center
    if S.aimCenter == "Screen Center" then
        center = cam.ViewportSize / 2
    else
        center = UserInputService:GetMouseLocation()
    end
    local best, bestScore, bestPos
    eachTarget(aimKinds(), "full", function(t)
        local part = aimPartOf(t.model, S.aimPart)
        if not part then return end
        local pos = part.Position + part.AssemblyLinearVelocity * S.aimPred
        local dist3 = (cam.CFrame.Position - pos).Magnitude
        if dist3 > S.aimMaxDist then return end
        local sp, onScreen = cam:WorldToViewportPoint(pos)
        if not onScreen then return end
        local d2 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
        if d2 > S.aimFov then return end
        if S.aimWall and not visibleFrom(cam, pos, t) then return end
        local score = d2
        if S.aimPriority == "Closest Distance" then
            score = dist3
        elseif S.aimPriority == "Lowest Health" then
            score = t.hum.Health
        end
        if not bestScore or score < bestScore then
            best, bestScore, bestPos = t, score, pos
        end
    end)
    return best, bestPos
end

-- FOV circle
local fovGui, fovCircle = nil, nil
local function ensureFov()
    if fovGui and fovGui.Parent then return end
    fovGui = Instance.new("ScreenGui")
    fovGui.Name = "zrz_fov"
    fovGui.IgnoreGuiInset = true
    fovGui.ResetOnSpawn = false
    local okHui, hui = pcall(gethui)
    fovGui.Parent = (okHui and hui) or player:FindFirstChild("PlayerGui") or game:GetService("CoreGui")

    fovCircle = Instance.new("Frame")
    fovCircle.BackgroundTransparency = 1
    fovCircle.BorderSizePixel = 0
    fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    fovCircle.Parent = fovGui
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(225, 25, 45)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.3
    stroke.Parent = fovCircle
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = fovCircle
end

bind(RunService.RenderStepped, function()
    local cam = workspace.CurrentCamera
    if not cam then return end

    -- FOV circle
    if S.aimFovShow and S.aimbot then
        ensureFov()
        local center
        if S.aimCenter == "Screen Center" then
            center = cam.ViewportSize / 2
        else
            center = UserInputService:GetMouseLocation()
        end
        fovCircle.Visible = true
        fovCircle.Size = UDim2.fromOffset(S.aimFov * 2, S.aimFov * 2)
        fovCircle.Position = UDim2.fromOffset(center.X, center.Y)
    elseif fovCircle then
        fovCircle.Visible = false
    end

    -- Aimbot
    if S.aimbot and (S.aimAlways or S.aimHeld) then
        local t, pos = getAimTarget(cam)
        if t and pos then
            local goal = CFrame.lookAt(cam.CFrame.Position, pos)
            if S.aimSmooth <= 0 then
                cam.CFrame = goal
            else
                cam.CFrame = cam.CFrame:Lerp(goal, 1 - S.aimSmooth)
            end
            -- Triggerbot
            if S.triggerbot then
                local weapon = player.Character and player.Character:FindFirstChildOfClass("Tool")
                if weapon then
                    task.delay(S.trigDelay, function()
                        if S.triggerbot and weapon.Parent then
                            pcall(function() weapon:Activate() end)
                        end
                    end)
                end
            end
        end
    end
end)

-- Hitbox expander
local hbOrig = setmetatable({}, {__mode = "k"})
local function restoreHitboxes()
    for part, data in pairs(hbOrig) do
        if part.Parent then
            part.Size = data.size
            part.Transparency = data.trans
            part.CanCollide = data.collide
        end
        hbOrig[part] = nil
    end
end

task.spawn(function()
    while ALIVE do
        if S.hitbox then
            local wanted = {}
            eachTarget(hbKinds(), "full", function(t)
                local part = t.model:FindFirstChild("HumanoidRootPart")
                if part then
                    wanted[part] = true
                    if not hbOrig[part] then
                        hbOrig[part] = {size = part.Size, trans = part.Transparency, collide = part.CanCollide}
                    end
                    part.Size = Vector3.new(S.hbSize, S.hbSize, S.hbSize)
                    part.Transparency = 0.7
                    part.CanCollide = false
                end
            end)
            for part in pairs(hbOrig) do
                if not wanted[part] then
                    local d = hbOrig[part]
                    if part.Parent then
                        part.Size = d.size
                        part.Transparency = d.trans
                        part.CanCollide = d.collide
                    end
                    hbOrig[part] = nil
                end
            end
        else
            restoreHitboxes()
        end
        task.wait(0.5)
    end
end)

-- ============================================
-- WEAPONS (auto receive)
-- ============================================
local ownedWeapons = {}
local weaponVisited = setmetatable({}, {__mode = "k"})

local function scanWeapons()
    ownedWeapons = {}
    local am = getAllModels()
    if not am then return end
    for _, d in ipairs(am:GetDescendants()) do
        if d:IsA("BasePart") and d.Name == CFG.DetectPart then
            local parent = d.Parent
            if parent and parent.Name ~= CFG.KeyGenModel then
                ownedWeapons[parent] = d
            end
        end
    end
end

task.spawn(function()
    while ALIVE do
        pcall(scanWeapons)
        task.wait(3)
    end
end)

local function tripWeapons(hrp)
    local now = os.clock()
    local best, bestPart, bestD
    for model, part in pairs(ownedWeapons) do
        if model.Parent and part.Parent then
            local seen = weaponVisited[model]
            if not seen or now - seen > 4 then
                local d = (part.Position - hrp.Position).Magnitude
                if S.maxDistance <= 0 or d <= S.maxDistance then
                    if not bestD or d < bestD then
                        best, bestPart, bestD = model, part, d
                    end
                end
            end
        end
    end
    if not best then return false end
    weaponVisited[best] = now
    visit({
        pos = bestPart.Position + Vector3.new(4, 0, 0),
        mode = S.moveMethod,
        activate = function(h) touchPart(h, bestPart) end,
        minWait = S.dwell,
        maxWait = 1.5,
    })
    STATS.weaponTrips = STATS.weaponTrips + 1
    return true
end

-- ============================================
-- GENERATED KEYS (в тайкуне)
-- ============================================
local function tripKeys(hrp)
    local part = getKeyGenPart()
    if not part or not isGreen(part) then return false end
    visit({
        pos = part.Position + CFG.StandOffset,
        mode = S.moveMethod,
        activate = function(h) touchPart(h, part) end,
        minWait = S.dwell,
        maxWait = 1.5,
        done = function()
            local p = getKeyGenPart()
            return p and not isGreen(p)
        end,
    })
    STATS.keyTrips = STATS.keyTrips + 1
    return true
end

-- ============================================
-- CASH (умный сбор по порогу)
-- ============================================
local function tripCash(hrp)
    local part, stored = getCashInfo()
    STATS.cashStored = stored
    if not part then return false end
    if not stored or stored < S.cashThreshold then return false end
    visit({
        pos = part.Position + CFG.StandOffset,
        mode = S.moveMethod,
        activate = function(h) touchPart(h, part) end,
        minWait = S.dwell,
        maxWait = 1.5,
        done = function()
            local _, now = getCashInfo()
            return now ~= nil and now < stored
        end,
    })
    STATS.cashTrips = STATS.cashTrips + 1
    return true
end

-- ============================================
-- AUTO BUILD (только зелёные кнопки)
-- ============================================
local buildVisited = setmetatable({}, {__mode = "k"})
local buttonCache = {t = 0, list = {}}

local function buttonList()
    local folder = workspace:FindFirstChild(CFG.ButtonFolder)
    if not folder then return {}, nil end
    if os.clock() - buttonCache.t > 1 then
        buttonCache.t = os.clock()
        local list = {}
        for _, d in ipairs(folder:GetDescendants()) do
            if d:IsA("BasePart") then list[#list + 1] = d end
        end
        buttonCache.list = list
    end
    return buttonCache.list, folder
end

local function blacklisted(part, folder)
    local x = part
    while x and x ~= folder do
        if nameMatches(x.Name, S.buildBlacklist) then return true end
        x = x.Parent
    end
    return false
end

local function nextButton(hrp)
    local list, folder = buttonList()
    local now = os.clock()
    local best, bestD
    for _, p in ipairs(list) do
        if p.Parent and isGreen(p) and not blacklisted(p, folder) then
            local seen = buildVisited[p]
            if not seen or now - seen > S.retryAfter then
                local d = (p.Position - hrp.Position).Magnitude
                if (S.maxDistance <= 0 or d <= S.maxDistance) and (not bestD or d < bestD) then
                    best, bestD = p, d
                end
            end
        end
    end
    return best
end

local function tripBuild(hrp)
    local part = nextButton(hrp)
    if not part then return false end
    buildVisited[part] = os.clock()
    visit({
        pos = part.Position + CFG.StandOffset,
        mode = S.moveMethod,
        back = S.returnHome,
        activate = function(h) touchPart(h, part) end,
        minWait = S.dwell,
    })
    STATS.built = STATS.built + 1
    return true
end

-- ============================================
-- COLLECTIBLES (keys / crates / event folders)
-- ============================================
local collectGroups = {
    {name = "Keys",   path = CFG.KeyFolder,   on = true},
    {name = "Crates", path = CFG.CrateFolder, on = true},
    {name = "Bones",  path = CFG.BoneFolder,  on = false},
}
local extraFolders = {}
local folderCache, folderRetry = {}, {}

local function resolveFolder(path)
    local c = folderCache[path]
    if c and c.Parent then return c end
    folderCache[path] = nil
    if (folderRetry[path] or 0) > os.clock() then return nil end
    folderRetry[path] = os.clock() + 2
    local f = workspace:FindFirstChild(path) or workspace:FindFirstChild(path, true)
    if f and f ~= workspace then
        folderCache[path] = f
        return f
    end
end

local function gatherItems(container, out, depth)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("BasePart") then
            out[#out + 1] = child
        elseif child:IsA("Model") then
            if not child:FindFirstChildOfClass("Humanoid") then
                out[#out + 1] = child
            end
        elseif (child:IsA("Folder") or child:IsA("Configuration")) and depth < 4 then
            gatherItems(child, out, depth + 1)
        end
    end
end

local function itemPart(item)
    if item:IsA("BasePart") then return item end
    return item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
end

local function activeGroups()
    local list = {}
    for _, g in ipairs(collectGroups) do
        if g.on then list[#list + 1] = g end
    end
    for _, name in ipairs(extraFolders) do
        list[#list + 1] = {name = name, path = name}
    end
    return list
end

local visited = setmetatable({}, {__mode = "k"})

local function nextItem(hrp)
    local now = os.clock()
    local best, bestPart, bestD
    local pending = 0
    for _, group in ipairs(activeGroups()) do
        local folder = resolveFolder(group.path)
        if folder then
            local items = {}
            gatherItems(folder, items, 0)
            for _, item in ipairs(items) do
                local seen = visited[item]
                if not seen or now - seen > S.retryAfter then
                    local part = itemPart(item)
                    if part and part.Parent then
                        local d = (part.Position - hrp.Position).Magnitude
                        if S.maxDistance <= 0 or d <= S.maxDistance then
                            pending = pending + 1
                            if not bestD or d < bestD then
                                best, bestPart, bestD = item, part, d
                            end
                        end
                    end
                end
            end
        end
    end
    STATS.pending = pending
    return best, bestPart
end

local function activateItem(item, part, hrp)
    local parts = {part}
    if item:IsA("Model") then
        for _, d in ipairs(item:GetDescendants()) do
            if d:IsA("BasePart") and d ~= part and #parts < 6 then
                parts[#parts + 1] = d
            end
        end
    end
    for _, p in ipairs(parts) do touchPart(hrp, p) end
    for _, d in ipairs(item:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            safeFire(fireproximityprompt, d)
        elseif d:IsA("ClickDetector") then
            safeFire(fireclickdetector, d)
            pcall(function() d:Click() end)
        end
    end
    if item:IsA("BasePart") then
        local cd = item:FindFirstChildOfClass("ClickDetector")
        if cd then
            safeFire(fireclickdetector, cd)
            pcall(function() cd:Click() end)
        end
        local pp = item:FindFirstChildOfClass("ProximityPrompt")
        if pp then safeFire(fireproximityprompt, pp) end
    end
end

local function tripItems(hrp)
    local item, part = nextItem(hrp)
    if not item then return false end
    visited[item] = os.clock()
    visit({
        pos = part.Position + Vector3.new(0, 2, 0),
        mode = S.moveMethod,
        back = S.returnHome,
        minWait = S.dwell,
        activate = function(h) activateItem(item, part, h) end,
    })
    if not item.Parent or not item:IsDescendantOf(workspace) then
        STATS.collected = STATS.collected + 1
    end
    return true
end

-- ============================================
-- SCHEDULER (приоритет поездок)
-- ============================================
local trips = {
    {name = "weapons", enabled = function() return S.autoWeapons end, run = tripWeapons},
    {name = "cash",    enabled = function() return S.collector end,   run = tripCash},
    {name = "keys",    enabled = function() return S.autoKeys end,    run = tripKeys},
    {name = "build",   enabled = function() return S.autoBuy end,     run = tripBuild},
    {name = "items",   enabled = function() return S.keyCollect end,  run = tripItems},
}

task.spawn(function()
    while ALIVE do
        local waitTime = 0.2
        local _, hrp = getChar()
        local any = false
        for _, tr in ipairs(trips) do
            if tr.enabled() then any = true end
        end
        if hrp and any then
            local did = false
            for _, tr in ipairs(trips) do
                if tr.enabled() then
                    local ok, res = pcall(tr.run, hrp)
                    if not ok then
                        warn("[zrzocks] " .. tr.name .. ": " .. tostring(res))
                    elseif res then
                        did = true
                        break
                    end
                end
            end
            if did then
                tripBusy = true
                waitTime = 0
            elseif tripBusy then
                endTrip()
            end
        elseif tripBusy then
            endTrip()
        end
        task.wait(waitTime)
    end
end)

-- ============================================
-- CRATE ATTRACTOR
-- ============================================
task.spawn(function()
    while ALIVE do
        if S.attract then
            local _, hrp = getChar()
            if hrp then
                local folder = workspace:FindFirstChild(CFG.CrateFolder)
                if folder then
                    for _, obj in ipairs(folder:GetChildren()) do
                        local part = obj:IsA("BasePart") and obj or itemPart(obj)
                        if part and part.Parent then
                            local dist = (part.Position - hrp.Position).Magnitude
                            if dist > 2 and dist < 1000 then
                                pcall(function()
                                    part.AssemblyLinearVelocity = (hrp.Position - part.Position).Unit * 120
                                end)
                                if dist > 50 then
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

-- ============================================
-- LEAF / BONE TELEPORT
-- ============================================
task.spawn(function()
    while ALIVE do
        if S.leafTeleport and not tripBusy then
            local _, hrp = getChar()
            if hrp then
                local folder = workspace:FindFirstChild(CFG.BoneFolder)
                if folder then
                    local nearest, minDist = nil, math.huge
                    for _, obj in ipairs(folder:GetChildren()) do
                        if obj:IsA("BasePart") then
                            local d = (obj.Position - hrp.Position).Magnitude
                            if d < minDist then minDist, nearest = d, obj end
                        end
                    end
                    if nearest then
                        moveTo(CFrame.new(nearest.Position + Vector3.new(0, 2, 0)), S.moveSpeed, true)
                        local _, h = getChar()
                        if h then activateItem(nearest, nearest, h) end
                    end
                end
            end
            task.wait(0.3)
        else
            task.wait(0.3)
        end
    end
end)

-- ============================================
-- ESP (лимит 30 + здоровье + дистанция)
-- ============================================
local espParent
do
    local okHui, hui = pcall(gethui)
    espParent = (okHui and hui) or player:FindFirstChild("PlayerGui") or game:GetService("CoreGui")
end
local espObjs, espLabels = {}, {}

local function setEsp(model, root, color, text)
    local h = espObjs[model]
    if not h or not h.Parent then
        h = Instance.new("Highlight")
        h.Adornee = model
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.FillTransparency = 0.65
        h.OutlineTransparency = 0
        h.Parent = espParent
        espObjs[model] = h
    end
    h.FillColor = color
    h.OutlineColor = color

    if text then
        local b = espLabels[model]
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
            espLabels[model] = b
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
        if S.espZombie then kinds[#kinds+1] = "Zombies" end
        if S.espClone then kinds[#kinds+1] = "Clones" end
        if S.espPlayer then kinds[#kinds+1] = "Players" end

        if hrp and #kinds > 0 then
            local colors = {
                Zombies = S.espZombieColor,
                Clones = S.espCloneColor,
                Players = S.espPlayerColor,
            }
            eachTarget(kinds, S.espHideTeam and "team" or nil, function(t)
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
            end)
        end

        for model, h in pairs(espObjs) do
            if not want[model] then
                h:Destroy()
                espObjs[model] = nil
            end
        end
        for model, b in pairs(espLabels) do
            if not want[model] or not S.espLabels then
                b:Destroy()
                espLabels[model] = nil
            end
        end
        task.wait(0.4)
    end
end)

-- ============================================
-- FLY (твоя фича, сохранена и улучшена)
-- ============================================
local flyConn = nil
local flyInputConns = {}
local flyControl = {f = 0, b = 0, l = 0, r = 0}
local flyBG, flyBV = nil, nil

local function stopFly()
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    for _, c in ipairs(flyInputConns) do pcall(function() c:Disconnect() end) end
    flyInputConns = {}
    flyControl = {f = 0, b = 0, l = 0, r = 0}
    if flyBG then flyBG:Destroy(); flyBG = nil end
    if flyBV then flyBV:Destroy(); flyBV = nil end
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
        local animate = char:FindFirstChild("Animate")
        if animate then animate.Disabled = false end
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("BodyGyro") or obj:IsA("BodyVelocity") then obj:Destroy() end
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

    local animate = char:FindFirstChild("Animate")
    if animate then animate.Disabled = true end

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
    local speed = 0

    flyConn = RunService.Heartbeat:Connect(function()
        if not S.fly or not torso.Parent or not flyBV or not flyBV.Parent then return end
        local maxspeed = S.flySpeed
        local moving = (flyControl.l + flyControl.r) ~= 0 or (flyControl.f + flyControl.b) ~= 0
        if moving then
            speed = math.min(speed + 0.5 + (speed / maxspeed), maxspeed)
        elseif speed ~= 0 then
            speed = math.max(speed - 1, 0)
        end
        local cam = workspace.CurrentCamera
        if moving then
            flyBV.Velocity = ((cam.CFrame.LookVector * (flyControl.f + flyControl.b))
                + ((cam.CFrame * CFrame.new(flyControl.l + flyControl.r, (flyControl.f + flyControl.b) * 0.2, 0).Position) - cam.CFrame.Position)) * speed
        else
            flyBV.Velocity = Vector3.zero
        end
        flyBG.CFrame = cam.CFrame * CFrame.Angles(-math.rad((flyControl.f + flyControl.b) * 50 * speed / maxspeed), 0, 0)
    end)

    local function began(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local k = input.KeyCode
        if k == Enum.KeyCode.W then flyControl.f = 1
        elseif k == Enum.KeyCode.S then flyControl.b = -1
        elseif k == Enum.KeyCode.A then flyControl.l = -1
        elseif k == Enum.KeyCode.D then flyControl.r = 1 end
    end
    local function ended(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local k = input.KeyCode
        if k == Enum.KeyCode.W then flyControl.f = 0
        elseif k == Enum.KeyCode.S then flyControl.b = 0
        elseif k == Enum.KeyCode.A then flyControl.l = 0
        elseif k == Enum.KeyCode.D then flyControl.r = 0 end
    end
    flyInputConns = {
        UserInputService.InputBegan:Connect(began),
        UserInputService.InputEnded:Connect(ended),
    }
end

-- ============================================
-- PLAYER UTILITIES
-- ============================================
local savedLight = nil
local savedWS, savedJP = nil, nil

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

local function setFullbright(on)
    if on then
        savedLight = savedLight or {
            Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime,
            FogEnd = Lighting.FogEnd,
            GlobalShading = Lighting.GlobalShading,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
        }
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e6
        Lighting.GlobalShading = false
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
    elseif savedLight then
        for k, v in pairs(savedLight) do Lighting[k] = v end
        savedLight = nil
    end
end

local function serverHop()
    local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if not ok then
        warn("[zrzocks] Server Hop: не удалось получить список серверов")
        return
    end
    local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok2 or not data or not data.data then return end
    local choices = {}
    for _, s in ipairs(data.data) do
        if s.id ~= game.JobId and s.playing < s.maxPlayers then
            choices[#choices + 1] = s.id
        end
    end
    if #choices == 0 then
        warn("[zrzocks] Server Hop: нет свободных серверов")
        return
    end
    TeleportService:TeleportToPlaceInstance(game.PlaceId, choices[math.random(#choices)], player)
end

-- респавн: восстанавливаем настройки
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
    tripOrigin = nil
    tripBusy = false
end)

-- ============================================
-- UI
-- ============================================
local menu = ZrzocksUI:CreateMenu({ Name = "zrzocks // tower tycoon" })

local combatTab  = menu:AddTab("Combat")
local pvpTab     = menu:AddTab("PvP")
local tycoonTab  = menu:AddTab("Tycoon")
local collectTab = menu:AddTab("Collect")
local espTab     = menu:AddTab("ESP")
local extrasTab  = menu:AddTab("Extras")
local creditsTab = menu:AddTab("Credits")

-- ---------- COMBAT ----------
menu:AddSection("Combat", "Kill Aura")
menu:AddToggle("Combat", {
    Text = "KILL AURA",
    Default = false,
    Callback = function(v) S.killAura = v end
})
menu:AddToggle("Combat", {
    Text = "TARGET: ZOMBIES",
    Default = true,
    Callback = function(v) S.kaZombies = v end
})
menu:AddToggle("Combat", {
    Text = "TARGET: CLONES",
    Default = true,
    Callback = function(v) S.kaClones = v end
})
menu:AddToggle("Combat", {
    Text = "TARGET: PLAYERS",
    Default = false,
    Callback = function(v) S.kaPlayers = v end
})
menu:AddSlider("Combat", {
    Text = "Range", Min = 5, Max = 100, Default = 25,
    Callback = function(v) S.kaRange = v end
})
menu:AddSlider("Combat", {
    Text = "Attack Delay", Min = 0.03, Max = 1, Default = 0.1,
    Callback = function(v) S.kaDelay = v end
})
menu:AddSlider("Combat", {
    Text = "Max Targets", Min = 1, Max = 10, Default = 3,
    Callback = function(v) S.kaMax = v end
})
menu:AddToggle("Combat", {
    Text = "AUTO EQUIP WEAPON",
    Default = true,
    Callback = function(v) S.kaEquip = v end
})
menu:AddToggle("Combat", {
    Text = "FACE TARGET",
    Default = false,
    Callback = function(v) S.kaFace = v end
})
menu:AddToggle("Combat", {
    Text = "SHOW RANGE RING",
    Default = false,
    Callback = function(v) S.kaRing = v end
})

menu:AddSection("Combat", "Auto Farm")
menu:AddToggle("Combat", {
    Text = "AUTO FARM (walk to target)",
    Default = false,
    Callback = function(v) S.autoFarm = v end
})
menu:AddSlider("Combat", {
    Text = "Search Range", Min = 50, Max = 3000, Default = 400,
    Callback = function(v) S.farmRange = v end
})
menu:AddSlider("Combat", {
    Text = "Farm Speed", Min = 20, Max = 400, Default = 120,
    Callback = function(v) S.farmSpeed = v end
})
menu:AddSlider("Combat", {
    Text = "Stand Distance", Min = 2, Max = 20, Default = 6,
    Callback = function(v) S.farmStand = v end
})

menu:AddSection("Combat", "Filters")
menu:AddToggle("Combat", {
    Text = "SKIP FRIENDS",
    Default = true,
    Callback = function(v) S.kaSkipFriends = v end
})
menu:AddToggle("Combat", {
    Text = "SKIP TEAMMATES",
    Default = true,
    Callback = function(v) S.kaSkipTeam = v end
})
menu:AddToggle("Combat", {
    Text = "SKIP FORCEFIELD",
    Default = true,
    Callback = function(v) S.kaSkipFF = v end
})

-- ---------- PVP ----------
menu:AddSection("PvP", "Aimbot")
menu:AddToggle("PvP", {
    Text = "AIMBOT (hold RMB)",
    Default = false,
    Callback = function(v) S.aimbot = v end
})
menu:AddToggle("PvP", {
    Text = "ALWAYS ON",
    Default = false,
    Callback = function(v) S.aimAlways = v end
})
menu:AddToggle("PvP", {
    Text = "SHOW FOV CIRCLE",
    Default = true,
    Callback = function(v) S.aimFovShow = v end
})
menu:AddToggle("PvP", {
    Text = "WALL CHECK",
    Default = true,
    Callback = function(v) S.aimWall = v end
})
menu:AddSlider("PvP", {
    Text = "FOV", Min = 20, Max = 700, Default = 150,
    Callback = function(v) S.aimFov = v end
})
menu:AddSlider("PvP", {
    Text = "Smoothness", Min = 0, Max = 0.95, Default = 0.25,
    Callback = function(v) S.aimSmooth = v end
})
menu:AddSlider("PvP", {
    Text = "Prediction", Min = 0, Max = 0.4, Default = 0,
    Callback = function(v) S.aimPred = v end
})
menu:AddSlider("PvP", {
    Text = "Max Distance", Min = 50, Max = 2000, Default = 500,
    Callback = function(v) S.aimMaxDist = v end
})
menu:AddToggle("PvP", {
    Text = "AIM: PLAYERS",
    Default = true,
    Callback = function(v) S.aimPlayers = v end
})
menu:AddToggle("PvP", {
    Text = "AIM: ZOMBIES",
    Default = false,
    Callback = function(v) S.aimZombies = v end
})
menu:AddToggle("PvP", {
    Text = "AIM: CLONES",
    Default = false,
    Callback = function(v) S.aimClones = v end
})

menu:AddSection("PvP", "Triggerbot")
menu:AddToggle("PvP", {
    Text = "TRIGGERBOT",
    Default = false,
    Callback = function(v) S.triggerbot = v end
})
menu:AddSlider("PvP", {
    Text = "Trigger Delay", Min = 0.03, Max = 0.5, Default = 0.1,
    Callback = function(v) S.trigDelay = v end
})

menu:AddSection("PvP", "Hitbox Expander")
menu:AddToggle("PvP", {
    Text = "HITBOX EXPANDER",
    Default = false,
    Callback = function(v) S.hitbox = v end
})
menu:AddSlider("PvP", {
    Text = "Hitbox Size", Min = 2, Max = 30, Default = 8,
    Callback = function(v) S.hbSize = v end
})
menu:AddToggle("PvP", {
    Text = "HB: PLAYERS",
    Default = true,
    Callback = function(v) S.hbPlayers = v end
})
menu:AddToggle("PvP", {
    Text = "HB: ZOMBIES",
    Default = false,
    Callback = function(v) S.hbZombies = v end
})
menu:AddToggle("PvP", {
    Text = "HB: CLONES",
    Default = false,
    Callback = function(v) S.hbClones = v end
})

-- aim key binding
bind(UserInputService.InputBegan, function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        S.aimHeld = true
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        S.aimHeld = false
    end
end)

-- ---------- TYCOON ----------
menu:AddSection("Tycoon", "Movement Method")
menu:AddToggle("Tycoon", {
    Text = "INSTANT TELEPORT (off = smooth tween)",
    Default = false,
    Callback = function(v) S.moveMethod = v and "Teleport" or "Tween" end
})
menu:AddSlider("Tycoon", {
    Text = "Move Speed", Min = 20, Max = 500, Default = 140,
    Callback = function(v) S.moveSpeed = v end
})
menu:AddSlider("Tycoon", {
    Text = "Dwell Time", Min = 0, Max = 1, Default = 0.15,
    Callback = function(v) S.dwell = v end
})
menu:AddToggle("Tycoon", {
    Text = "RETURN TO START WHEN DONE",
    Default = true,
    Callback = function(v) S.returnHome = v end
})
menu:AddToggle("Tycoon", {
    Text = "NOCLIP WHILE MOVING",
    Default = true,
    Callback = function(v) S.moveNoclip = v end
})

menu:AddSection("Tycoon", "Look Legit To Server")
menu:AddToggle("Tycoon", {
    Text = "FAKE WALKING",
    Default = true,
    Callback = function(v) S.fakeWalk = v end
})
menu:AddToggle("Tycoon", {
    Text = "FAKE JUMPING",
    Default = true,
    Callback = function(v) S.fakeJump = v end
})
menu:AddSlider("Tycoon", {
    Text = "Jump Interval", Min = 0.4, Max = 5, Default = 1.2,
    Callback = function(v) S.fakeJumpEvery = v end
})

menu:AddSection("Tycoon", "Automation")
menu:AddToggle("Tycoon", {
    Text = "AUTO RECEIVE WEAPONS",
    Default = false,
    Callback = function(v) S.autoWeapons = v end
})
menu:AddToggle("Tycoon", {
    Text = "AUTO COLLECT GENERATED KEYS",
    Default = false,
    Callback = function(v) S.autoKeys = v end
})
menu:AddToggle("Tycoon", {
    Text = "AUTO COLLECT MONEY",
    Default = false,
    Callback = function(v) S.collector = v end
})
menu:AddSlider("Tycoon", {
    Text = "Cash Threshold", Min = 0, Max = 100000, Default = 0,
    Callback = function(v) S.cashThreshold = v end
})
menu:AddToggle("Tycoon", {
    Text = "AUTO BUY (green buttons only)",
    Default = false,
    Callback = function(v) S.autoBuy = v end
})

menu:AddSection("Tycoon", "Debug")
menu:AddButton("Tycoon", {
    Text = "CHECK TYCOON",
    Callback = function()
        local zone = getMyZone()
        local part, stored, raw = getCashInfo()
        local kp = getKeyGenPart()
        local nw = 0
        for _ in pairs(ownedWeapons) do nw = nw + 1 end
        buttonCache.t = 0
        local list = buttonList()
        local g, r = 0, 0
        for _, p in ipairs(list) do
            if isGreen(p) then g = g + 1
            elseif colorIs(p, CFG.Red) then r = r + 1 end
        end
        print(string.format(
            "[zrzocks] Zone: %s | Cash: %s (%s) | KeyGen: %s | Weapons: %d | Buttons: %d (%d green, %d red)",
            zone and zone.Name or "NOT FOUND",
            raw or "-", formatMoney(stored),
            kp and (isGreen(kp) and "READY" or "waiting") or "not found",
            nw, #list, g, r
        ))
    end
})

-- ---------- COLLECT ----------
menu:AddSection("Collect", "Auto Collect Items")
menu:AddToggle("Collect", {
    Text = "AUTO COLLECT",
    Default = false,
    Callback = function(v) S.keyCollect = v end
})
menu:AddToggle("Collect", {
    Text = "GROUP: KEYS",
    Default = true,
    Callback = function(v) collectGroups[1].on = v end
})
menu:AddToggle("Collect", {
    Text = "GROUP: CRATES",
    Default = true,
    Callback = function(v) collectGroups[2].on = v end
})
menu:AddToggle("Collect", {
    Text = "GROUP: BONES",
    Default = false,
    Callback = function(v) collectGroups[3].on = v end
})
menu:AddSlider("Collect", {
    Text = "Max Distance (0 = any)", Min = 0, Max = 5000, Default = 0,
    Callback = function(v) S.maxDistance = v end
})
menu:AddSlider("Collect", {
    Text = "Retry Skipped After", Min = 1, Max = 30, Default = 6,
    Callback = function(v) S.retryAfter = v end
})

menu:AddSection("Collect", "Crate Attractor")
menu:AddToggle("Collect", {
    Text = "ATTRACT CRATES",
    Default = false,
    Callback = function(v) S.attract = v end
})

menu:AddSection("Collect", "Leaf / Bone Teleport")
menu:AddToggle("Collect", {
    Text = "LEAF TELEPORT",
    Default = false,
    Callback = function(v) S.leafTeleport = v end
})

menu:AddSection("Collect", "Event Folders")
menu:AddButton("Collect", {
    Text = "DETECT EVENT FOLDERS",
    Callback = function()
        local known = {}
        for _, g in ipairs(collectGroups) do known[g.path] = true end
        for _, n in ipairs(extraFolders) do known[n] = true end
        local added = {}
        for _, d in ipairs(workspace:GetChildren()) do
            if d:IsA("Folder") and string.match(d.Name, "Folder$") and not known[d.Name] then
                if d:FindFirstChildWhichIsA("BasePart", true) then
                    known[d.Name] = true
                    extraFolders[#extraFolders + 1] = d.Name
                    added[#added + 1] = d.Name
                end
            end
        end
        print("[zrzocks] Detected folders: " .. (#added > 0 and table.concat(added, ", ") or "none new"))
    end
})
menu:AddButton("Collect", {
    Text = "CHECK FOLDERS",
    Callback = function()
        for _, g in ipairs(activeGroups()) do
            local f = resolveFolder(g.path)
            if f then
                local items = {}
                gatherItems(f, items, 0)
                print("[zrzocks] " .. g.name .. ": " .. #items .. " item(s)")
            else
                print("[zrzocks] " .. g.name .. ": NOT FOUND (" .. g.path .. ")")
            end
        end
    end
})

-- ---------- ESP ----------
menu:AddSection("ESP", "Highlights (max 30)")
menu:AddToggle("ESP", {
    Text = "ZOMBIE ESP",
    Default = false,
    Callback = function(v) S.espZombie = v end
})
menu:AddToggle("ESP", {
    Text = "CLONE ESP",
    Default = false,
    Callback = function(v) S.espClone = v end
})
menu:AddToggle("ESP", {
    Text = "PLAYER ESP",
    Default = false,
    Callback = function(v) S.espPlayer = v end
})
menu:AddToggle("ESP", {
    Text = "NAME / HEALTH / DISTANCE",
    Default = true,
    Callback = function(v) S.espLabels = v end
})
menu:AddToggle("ESP", {
    Text = "HIDE TEAMMATES",
    Default = false,
    Callback = function(v) S.espHideTeam = v end
})
menu:AddSlider("ESP", {
    Text = "ESP Range", Min = 50, Max = 3000, Default = 400,
    Callback = function(v) S.espRange = v end
})

-- ---------- EXTRAS ----------
menu:AddSection("Extras", "Speed")
menu:AddSlider("Extras", {
    Text = "Speed", Min = 16, Max = 300, Default = 100,
    Callback = function(v) S.speedValue = v end
})
menu:AddToggle("Extras", {
    Text = "ENABLE SPEED",
    Default = false,
    Callback = function(v)
        S.speedEnabled = v
        local _, _, hum = getChar()
        if hum then
            if v then
                savedWS = savedWS or hum.WalkSpeed
                hum.WalkSpeed = S.speedValue
            elseif savedWS then
                hum.WalkSpeed = savedWS
            else
                hum.WalkSpeed = 16
            end
        end
    end
})

menu:AddSection("Extras", "Jump")
menu:AddSlider("Extras", {
    Text = "Jump Power", Min = 50, Max = 400, Default = 100,
    Callback = function(v) S.jumpValue = v end
})
menu:AddToggle("Extras", {
    Text = "ENABLE JUMP POWER",
    Default = false,
    Callback = function(v)
        S.jumpEnabled = v
        local _, _, hum = getChar()
        if hum then
            if v then
                savedJP = savedJP or hum.JumpPower
                hum.UseJumpPower = true
                hum.JumpPower = S.jumpValue
            elseif savedJP then
                hum.JumpPower = savedJP
            else
                hum.JumpPower = 50
            end
        end
    end
})
menu:AddToggle("Extras", {
    Text = "INF JUMP",
    Default = false,
    Callback = function(v) S.infJump = v end
})

menu:AddSection("Extras", "Fly")
menu:AddSlider("Extras", {
    Text = "Fly Speed", Min = 10, Max = 200, Default = 50,
    Callback = function(v) S.flySpeed = v end
})
menu:AddToggle("Extras", {
    Text = "FLY",
    Default = false,
    Callback = function(v)
        S.fly = v
        if v then startFly() else stopFly() end
    end
})

menu:AddSection("Extras", "Utility")
menu:AddToggle("Extras", {
    Text = "NOCLIP",
    Default = false,
    Callback = function(v) S.noclip = v end
})
menu:AddToggle("Extras", {
    Text = "ANTI-AFK",
    Default = true,
    Callback = function(v) S.antiAFK = v end
})
menu:AddToggle("Extras", {
    Text = "GOD MODE",
    Default = false,
    Callback = function(v) S.godMode = v end
})
menu:AddToggle("Extras", {
    Text = "FULLBRIGHT",
    Default = false,
    Callback = function(v)
        S.fullbright = v
        setFullbright(v)
    end
})

menu:AddSection("Extras", "Server")
menu:AddButton("Extras", {
    Text = "REJOIN SERVER",
    Callback = function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
    end
})
menu:AddButton("Extras", {
    Text = "SERVER HOP",
    Callback = function() task.spawn(serverHop) end
})
menu:AddButton("Extras", {
    Text = "COPY JOB ID",
    Callback = function()
        if setclipboard then
            setclipboard(game.JobId)
            print("[zrzocks] Job ID copied: " .. game.JobId)
        end
    end
})
menu:AddButton("Extras", {
    Text = "RESET CHARACTER",
    Callback = function()
        local _, _, hum = getChar()
        if hum then hum.Health = 0 end
    end
})

menu:AddSection("Extras", "Panic")
menu:AddButton("Extras", {
    Text = "STOP EVERYTHING + CLEANUP",
    Callback = function()
        S.killAura = false
        S.autoFarm = false
        S.keyCollect = false
        S.autoBuy = false
        S.collector = false
        S.autoKeys = false
        S.autoWeapons = false
        S.attract = false
        S.leafTeleport = false
        S.aimbot = false
        S.triggerbot = false
        S.hitbox = false
        S.espZombie = false
        S.espClone = false
        S.espPlayer = false
        S.fly = false
        S.noclip = false
        S.godMode = false
        stopFly()
        restoreHitboxes()
        destroyRing()
        setFullbright(false)
        for _, h in pairs(espObjs) do h:Destroy() end
        for _, b in pairs(espLabels) do b:Destroy() end
        table.clear(espObjs)
        table.clear(espLabels)
        for p, orig in pairs(noclipOrig) do
            if p.Parent then p.CanCollide = orig end
            noclipOrig[p] = nil
        end
        local _, _, hum = getChar()
        if hum then
            if savedWS then hum.WalkSpeed = savedWS end
            if savedJP then hum.JumpPower = savedJP end
        end
        print("[zrzocks] Everything stopped and cleaned up.")
    end
})

-- ---------- STATS ----------
menu:AddSection("Combat", "Live Stats")
local statLabel = menu:AddLabel("Combat", "Stats: loading...")
local zoneLabel = menu:AddLabel("Tycoon", "Zone: ...")

task.spawn(function()
    while ALIVE do
        local _, stored = getCashInfo()
        STATS.cashStored = stored
        local zone = getMyZone()
        pcall(function()
            statLabel:SetText(string.format(
                "Kills: %d | In range: %d | Items: %d (%d left) | Built: %d | Keys: %d | Cash trips: %d | Status: %s",
                STATS.kills, STATS.inRange, STATS.collected, STATS.pending,
                STATS.built, STATS.keyTrips, STATS.cashTrips, STATS.status
            ))
            zoneLabel:SetText("Zone: " .. (zone and zone.Name or "not found")
                .. " | Stored: " .. (stored and formatMoney(stored) or "-"))
        end)
        task.wait(0.5)
    end
end)

-- ---------- CREDITS ----------
menu:AddLabel("Credits", "Idea Maker: zrzock")
menu:AddLabel("Credits", "Creator: zrzock")
menu:AddLabel("Credits", "Kill Aura / Auto Farm / Safe Move / Smart Collect")
menu:AddLabel("Credits", "Aimbot / Triggerbot / Hitbox / ESP / Fly")
menu:AddLabel("Credits", "Thanks for using!")

-- ============================================
-- MENU TOGGLE
-- ============================================
bind(UserInputService.InputBegan, function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightAlt then
        if menu.Gui then menu.Gui.Enabled = not menu.Gui.Enabled end
    end
end)

print("[zrzocks] Loaded. RightAlt = hide/show menu.")
