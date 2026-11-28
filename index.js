local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("SnowdinWikiFull") then
    playerGui.SnowdinWikiFull:Destroy()
end
for _, s in ipairs(SoundService:GetChildren()) do
    if s.Name == "SnowdinWikiBGM" then s:Destroy() end
end

local gui = Instance.new("ScreenGui", playerGui)
gui.Name = "SnowdinWikiFull"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local function part(parent, size, pos, color, radius, z, strokeCol, strokeTh)
    local f = Instance.new("Frame", parent)
    f.Size = UDim2.new(0, size.X, 0, size.Y)
    f.Position = UDim2.new(0, pos.X, 0, pos.Y)
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    if z then f.ZIndex = z end
    if radius then Instance.new("UICorner", f).CornerRadius = UDim.new(0, radius) end
    if strokeCol then
        local st = Instance.new("UIStroke", f)
        st.Color = strokeCol
        st.Thickness = strokeTh or 2
    end
    return f
end

local function lerp(a, b, t)
    return a + (b - a) * math.clamp(t, 0, 1)
end

local function playSfx(id, vol, pitch)
    local s = Instance.new("Sound", SoundService)
    s.SoundId = "rbxassetid://" .. tostring(id)
    s.Volume = vol or 0.7
    s.PlaybackSpeed = pitch or 1.0
    s:Play()
    Debris:AddItem(s, 3.0)
end

local SNOWDIN_BGM_ID = "rbxassetid://94246774299801"
local SANS_VOICE_ID  = 928210219
local TELEPORT_SFX   = 88325704525482

local bgm = Instance.new("Sound", SoundService)
bgm.Name = "SnowdinWikiBGM"
bgm.SoundId = SNOWDIN_BGM_ID
bgm.Looped = true
bgm.Volume = 0.65
bgm:Play()

local root = part(gui, Vector2.new(0, 0), Vector2.new(0, 0), Color3.fromRGB(12, 12, 16), 0, 1)
root.Size = UDim2.new(1, 0, 1, 0)
root.ClipsDescendants = true

local roomLayer = Instance.new("Frame", root)
roomLayer.Size = UDim2.new(1, 0, 1, 0)
roomLayer.BackgroundTransparency = 1
roomLayer.ZIndex = 4

local dimOverlay = part(root, Vector2.new(0, 0), Vector2.new(0, 0), Color3.new(0, 0, 0), 0, 50)
dimOverlay.Size = UDim2.new(1, 0, 1, 0)
dimOverlay.BackgroundTransparency = 1

local fadeCurtain = part(root, Vector2.new(0, 0), Vector2.new(0, 0), Color3.new(0, 0, 0), 0, 92)
fadeCurtain.Size = UDim2.new(1, 0, 1, 0)
fadeCurtain.BackgroundTransparency = 1

local locLabel = Instance.new("TextLabel", root)
locLabel.Size = UDim2.new(1, -160, 0, 32)
locLabel.Position = UDim2.new(0, 24, 0, 14)
locLabel.BackgroundTransparency = 1
locLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
locLabel.Font = Enum.Font.Code
locLabel.TextSize = 19
locLabel.TextXAlignment = Enum.TextXAlignment.Left
locLabel.ZIndex = 80

local hintLabel = Instance.new("TextLabel", root)
hintLabel.Size = UDim2.new(1, -160, 0, 22)
hintLabel.Position = UDim2.new(0, 24, 0, 42)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "Move: [WASD / Arrows] | Run: [Shift] | Inspect: [Z / Enter]"
hintLabel.TextColor3 = Color3.fromRGB(185, 205, 235)
hintLabel.Font = Enum.Font.Code
hintLabel.TextSize = 14
hintLabel.TextXAlignment = Enum.TextXAlignment.Left
hintLabel.ZIndex = 80

local closeBtn = Instance.new("TextButton", root)
closeBtn.Size = UDim2.new(0, 86, 0, 32)
closeBtn.Position = UDim2.new(1, -106, 0, 18)
closeBtn.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
closeBtn.Text = "[EXIT]"
closeBtn.TextColor3 = Color3.fromRGB(255, 90, 100)
closeBtn.Font = Enum.Font.Code
closeBtn.TextSize = 15
closeBtn.ZIndex = 95
Instance.new("UIStroke", closeBtn).Color = Color3.fromRGB(255, 90, 100)
closeBtn.MouseButton1Click:Connect(function()
    bgm:Destroy()
    gui:Destroy()
end)

local dlgBox = part(root, Vector2.new(720, 125), Vector2.new(0, 0), Color3.new(0, 0, 0), 0, 85, Color3.new(1, 1, 1), 3)
dlgBox.Position = UDim2.new(0.5, -360, 1, -148)
dlgBox.Visible = false

local dlgText = Instance.new("TextLabel", dlgBox)
dlgText.Size = UDim2.new(1, -36, 1, -24)
dlgText.Position = UDim2.new(0, 18, 0, 12)
dlgText.BackgroundTransparency = 1
dlgText.TextColor3 = Color3.new(1, 1, 1)
dlgText.Font = Enum.Font.Code
dlgText.TextSize = 20
dlgText.TextWrapped = true
dlgText.TextXAlignment = Enum.TextXAlignment.Left
dlgText.TextYAlignment = Enum.TextYAlignment.Top
dlgText.ZIndex = 86

local isDialogOpen = false
local isTyping = false

local function showDialog(text, voiceId, charDelay, isThreat, autoClose, customColor)
    if isTyping then return end
    isDialogOpen = true
    isTyping = true
    dlgBox.Visible = true
    dlgText.Text = ""
    dlgText.TextColor3 = customColor or (isThreat and Color3.fromRGB(255, 95, 105) or Color3.new(1, 1, 1))
    local baseDelay = charDelay or 0.025
    for i = 1, #text do
        if not gui.Parent or not isDialogOpen then break end
        local ch = string.sub(text, i, i)
        dlgText.Text = string.sub(text, 1, i)
        if ch ~= " " and ch ~= "." and ch ~= "," and ch ~= "?" and ch ~= "!" and ch ~= "(" and ch ~= ")" then
            if voiceId then
                playSfx(voiceId, 0.55, isThreat and 0.78 or 0.86)
            elseif i % 2 == 1 then
                playSfx(12221967, 0.14, 1.5)
            end
        end
        if voiceId and (ch == "." or ch == "?" or ch == "!") then
            task.wait(baseDelay * 5)
        elseif voiceId and ch == "," then
            task.wait(baseDelay * 3)
        else
            task.wait(baseDelay)
        end
    end
    dlgText.Text = text
    isTyping = false
    if autoClose then
        task.wait(autoClose)
        dlgBox.Visible = false
        isDialogOpen = false
    end
end

local function makeJointedLimb(parent, w, hTop, hBot, colTop, colBot, zBase, tipColor, tipH)
    local upper = Instance.new("Frame", parent)
    upper.Size = UDim2.new(0, w, 0, hTop)
    upper.AnchorPoint = Vector2.new(0.5, 0)
    upper.BackgroundTransparency = 1
    upper.ZIndex = zBase
    local topVis = part(upper, Vector2.new(w, hTop + 2), Vector2.new(0, 0), colTop, 4, zBase, Color3.new(0, 0, 0), 2)

    local lower = Instance.new("Frame", upper)
    lower.Size = UDim2.new(0, w, 0, hBot)
    lower.AnchorPoint = Vector2.new(0.5, 0)
    lower.Position = UDim2.new(0.5, 0, 1, -2)
    lower.BackgroundTransparency = 1
    lower.ZIndex = zBase + 1
    local botVis = part(lower, Vector2.new(w, hBot), Vector2.new(0, 0), colBot, 4, zBase + 1, Color3.new(0, 0, 0), 2)

    local tip = nil
    if tipColor then
        tip = part(botVis, Vector2.new(w + 4, tipH), Vector2.new(-2, hBot - tipH), tipColor, 3, zBase + 2, Color3.new(0, 0, 0), 1.5)
    end
    return upper, lower, tip, topVis, botVis
end

local frisk = Instance.new("Frame", root)
frisk.Size = UDim2.new(0, 64, 0, 100)
frisk.BackgroundTransparency = 1
frisk.ZIndex = 20

local fShadow = part(frisk, Vector2.new(44, 12), Vector2.new(10, 90), Color3.fromRGB(78, 95, 135), 6, 15)
fShadow.BackgroundTransparency = 0.35

local fPivot = Instance.new("Frame", frisk)
fPivot.Size = UDim2.new(1, 0, 1, 0)
fPivot.BackgroundTransparency = 1
fPivot.ZIndex = 20

local fLegL, fKneeL, fShoeL = makeJointedLimb(fPivot, 12, 14, 14, Color3.fromRGB(68, 44, 28), Color3.fromRGB(68, 44, 28), 17, Color3.fromRGB(46, 28, 16), 7)
local fLegR, fKneeR, fShoeR = makeJointedLimb(fPivot, 12, 14, 14, Color3.fromRGB(68, 44, 28), Color3.fromRGB(68, 44, 28), 21, Color3.fromRGB(46, 28, 16), 7)

local fArmBack, fElbowBack = makeJointedLimb(fPivot, 10, 12, 12, Color3.fromRGB(52, 78, 175), Color3.fromRGB(245, 200, 125), 15)
local fTorso = part(fPivot, Vector2.new(28, 28), Vector2.new(18, 36), Color3.fromRGB(64, 96, 205), 5, 20, Color3.new(0, 0, 0), 2)
local fStripe1 = part(fTorso, Vector2.new(26, 5), Vector2.new(1, 8), Color3.fromRGB(195, 68, 172), 0, 21)
local fStripe2 = part(fTorso, Vector2.new(26, 5), Vector2.new(1, 17), Color3.fromRGB(195, 68, 172), 0, 21)
local fArmFront, fElbowFront = makeJointedLimb(fPivot, 10, 12, 12, Color3.fromRGB(64, 96, 205), Color3.fromRGB(245, 200, 125), 24)

local fHeadPivot = Instance.new("Frame", fPivot)
fHeadPivot.Size = UDim2.new(0, 32, 0, 28)
fHeadPivot.AnchorPoint = Vector2.new(0.5, 1)
fHeadPivot.Position = UDim2.new(0.5, 0, 0, 37)
fHeadPivot.BackgroundTransparency = 1
fHeadPivot.ZIndex = 26

local fHead = part(fHeadPivot, Vector2.new(32, 28), Vector2.new(0, 0), Color3.fromRGB(245, 200, 125), 9, 26, Color3.new(0, 0, 0), 2)
part(fHead, Vector2.new(36, 13), Vector2.new(-2, -2), Color3.fromRGB(82, 46, 24), 6, 27)
local fHairBack = part(fHead, Vector2.new(10, 22), Vector2.new(-2, 4), Color3.fromRGB(82, 46, 24), 4, 27)
local fEyeL = part(fHead, Vector2.new(4, 3), Vector2.new(9, 15), Color3.new(0, 0, 0), 0, 28)
local fEyeR = part(fHead, Vector2.new(4, 3), Vector2.new(20, 15), Color3.new(0, 0, 0), 0, 28)

local promptBadge = part(frisk, Vector2.new(138, 22), Vector2.new(-37, -24), Color3.fromRGB(15, 15, 22), 4, 65, Color3.fromRGB(255, 230, 80), 1.5)
promptBadge.Visible = false
local promptTxt = Instance.new("TextLabel", promptBadge)
promptTxt.Size = UDim2.new(1, 0, 1, 0)
promptTxt.BackgroundTransparency = 1
promptTxt.Text = "[Z] INSPECT"
promptTxt.TextColor3 = Color3.fromRGB(255, 230, 80)
promptTxt.Font = Enum.Font.Code
promptTxt.TextSize = 12
promptTxt.ZIndex = 66

local friskFacing = ""
local function setFriskFacing(dir)
    if friskFacing == dir then return end
    friskFacing = dir
    if dir == "RIGHT" then
        fTorso.Size = UDim2.new(0, 24, 0, 28)
        fTorso.Position = UDim2.new(0, 20, 0, 36)
        fStripe1.Size = UDim2.new(0, 22, 0, 5)
        fStripe2.Size = UDim2.new(0, 22, 0, 5)
        fLegL.Position = UDim2.new(0, 32, 0, 62)
        fLegR.Position = UDim2.new(0, 32, 0, 62)
        fShoeL.Size = UDim2.new(0, 16, 0, 7)
        fShoeR.Size = UDim2.new(0, 16, 0, 7)
        fShoeL.Position = UDim2.new(0, -1, 0, 7)
        fShoeR.Position = UDim2.new(0, -1, 0, 7)
        fArmBack.Position = UDim2.new(0, 32, 0, 39)
fArmFront.Position = UDim2.new(0, 32, 0, 39)
fHairBack.Visible = true
fHairBack.Size = UDim2.new(0, 10, 0, 22)
fHairBack.Position = UDim2.new(0, -2, 0, 4)
fEyeL.Visible = false
fEyeR.Visible = true
fEyeR.Position = UDim2.new(0, 23, 0, 15)
elseif dir == "LEFT" then
fTorso.Size = UDim2.new(0, 24, 0, 28)
fTorso.Position = UDim2.new(0, 20, 0, 36)
fStripe1.Size = UDim2.new(0, 22, 0, 5)
fStripe2.Size = UDim2.new(0, 22, 0, 5)
fLegL.Position = UDim2.new(0, 32, 0, 62)
fLegR.Position = UDim2.new(0, 32, 0, 62)
fShoeL.Size = UDim2.new(0, 16, 0, 7)
fShoeR.Size = UDim2.new(0, 16, 0, 7)
fShoeL.Position = UDim2.new(0, -3, 0, 7)
fShoeR.Position = UDim2.new(0, -3, 0, 7)
fArmBack.Position = UDim2.new(0, 32, 0, 39)
fArmFront.Position = UDim2.new(0, 32, 0, 39)
fHairBack.Visible = true
fHairBack.Size = UDim2.new(0, 10, 0, 22)
fHairBack.Position = UDim2.new(0, 24, 0, 4)
fEyeL.Visible = true
fEyeL.Position = UDim2.new(0, 5, 0, 15)
fEyeR.Visible = false
elseif dir == "DOWN" then
fTorso.Size = UDim2.new(0, 32, 0, 28)
fTorso.Position = UDim2.new(0, 16, 0, 36)
fStripe1.Size = UDim2.new(0, 30, 0, 5)
fStripe2.Size = UDim2.new(0, 30, 0, 5)
fLegL.Position = UDim2.new(0, 24, 0, 62)
fLegR.Position = UDim2.new(0, 40, 0, 62)
fShoeL.Size = UDim2.new(0, 14, 0, 7)
fShoeR.Size = UDim2.new(0, 14, 0, 7)
fShoeL.Position = UDim2.new(0, -1, 0, 7)
fShoeR.Position = UDim2.new(0, -1, 0, 7)
fArmBack.Position = UDim2.new(0, 12, 0, 39)
fArmFront.Position = UDim2.new(0, 52, 0, 39)
fHairBack.Visible = false
fEyeL.Visible = true
fEyeL.Position = UDim2.new(0, 9, 0, 15)
fEyeR.Visible = true
fEyeR.Position = UDim2.new(0, 20, 0, 15)
elseif dir == "UP" then
fTorso.Size = UDim2.new(0, 32, 0, 28)
fTorso.Position = UDim2.new(0, 16, 0, 36)
fStripe1.Size = UDim2.new(0, 30, 0, 5)
fStripe2.Size = UDim2.new(0, 30, 0, 5)
fLegL.Position = UDim2.new(0, 24, 0, 62)
fLegR.Position = UDim2.new(0, 40, 0, 62)
fArmBack.Position = UDim2.new(0, 12, 0, 39)
fArmFront.Position = UDim2.new(0, 52, 0, 39)
fHairBack.Visible = true
fHairBack.Size = UDim2.new(0, 36, 0, 26)
fHairBack.Position = UDim2.new(0, -2, 0, 0)
fEyeL.Visible = false
fEyeR.Visible = false
end
end
setFriskFacing("RIGHT")
local sans = Instance.new("Frame", root)
sans.Size = UDim2.new(0, 68, 0, 102)
sans.BackgroundTransparency = 1
sans.Visible = false
sans.ZIndex = 22
local sShadow = part(sans, Vector2.new(48, 12), Vector2.new(10, 92), Color3.fromRGB(45, 55, 80), 6, 15)
sShadow.BackgroundTransparency = 0.25
local sPivot = Instance.new("Frame", sans)
sPivot.Size = UDim2.new(1, 0, 1, 0)
sPivot.BackgroundTransparency = 1
sPivot.ZIndex = 22
local sLegL, sKneeL, sSlipperL, sLegLTop, sLegLBot = makeJointedLimb(sPivot, 13, 13, 13, Color3.fromRGB(22, 24, 34), Color3.new(1, 1, 1), 18, Color3.fromRGB(255, 145, 185), 7)
local sLegR, sKneeR, sSlipperR, sLegRTop, sLegRBot = makeJointedLimb(sPivot, 13, 13, 13, Color3.fromRGB(22, 24, 34), Color3.new(1, 1, 1), 22, Color3.fromRGB(255, 145, 185), 7)
sLegL.Position = UDim2.new(0, 34, 0, 65)
sLegR.Position = UDim2.new(0, 34, 0, 65)
sSlipperL.Size = UDim2.new(0, 18, 0, 7)
sSlipperR.Size = UDim2.new(0, 18, 0, 7)
sSlipperL.Position = UDim2.new(0, -1, 0, 6)
sSlipperR.Position = UDim2.new(0, -1, 0, 6)
local sArmBack, sElbowBack, _, sArmBTop, sArmBBot = makeJointedLimb(sPivot, 11, 13, 13, Color3.fromRGB(38, 92, 195), Color3.new(1, 1, 1), 16)
local sTorso = part(sPivot, Vector2.new(30, 30), Vector2.new(19, 37), Color3.fromRGB(52, 118, 235), 7, 21, Color3.new(0, 0, 0), 2)
local sShirt = part(sTorso, Vector2.new(10, 26), Vector2.new(18, 2), Color3.new(1, 1, 1), 2, 22)
local sArmFront, sElbowFront, _, sArmFTop, sArmFBot = makeJointedLimb(sPivot, 11, 13, 13, Color3.fromRGB(52, 118, 235), Color3.new(1, 1, 1), 25)
sArmBack.Position = UDim2.new(0, 34, 0, 40)
sArmFront.Position = UDim2.new(0, 34, 0, 40)
local sHeadPivot = Instance.new("Frame", sPivot)
sHeadPivot.Size = UDim2.new(0, 34, 0, 30)
sHeadPivot.AnchorPoint = Vector2.new(0.5, 1)
sHeadPivot.Position = UDim2.new(0.5, 0, 0, 38)
sHeadPivot.BackgroundTransparency = 1
sHeadPivot.ZIndex = 27
local sHead = part(sHeadPivot, Vector2.new(34, 30), Vector2.new(0, 0), Color3.new(1, 1, 1), 11, 27, Color3.new(0, 0, 0), 2)
local sEyeL = part(sHead, Vector2.new(8, 8), Vector2.new(14, 9), Color3.new(0, 0, 0), 4, 28)
local sEyeR = part(sHead, Vector2.new(7, 7), Vector2.new(24, 9), Color3.new(0, 0, 0), 3, 28)
local sMouth = part(sHead, Vector2.new(18, 5), Vector2.new(14, 21), Color3.new(0, 0, 0), 2, 28)
local function setSansSilhouette(isBlack)
local blk = Color3.fromRGB(8, 8, 12)
sHead.BackgroundColor3 = isBlack and blk or Color3.new(1, 1, 1)
sTorso.BackgroundColor3 = isBlack and blk or Color3.fromRGB(52, 118, 235)
sShirt.BackgroundColor3 = isBlack and blk or Color3.new(1, 1, 1)
sArmFTop.BackgroundColor3 = isBlack and blk or Color3.fromRGB(52, 118, 235)
sArmFBot.BackgroundColor3 = isBlack and blk or Color3.new(1, 1, 1)
sArmBTop.BackgroundColor3 = isBlack and blk or Color3.fromRGB(38, 92, 195)
sArmBBot.BackgroundColor3 = isBlack and blk or Color3.new(1, 1, 1)
sLegLTop.BackgroundColor3 = isBlack and blk or Color3.fromRGB(22, 24, 34)
sLegLBot.BackgroundColor3 = isBlack and blk or Color3.new(1, 1, 1)
sLegRTop.BackgroundColor3 = isBlack and blk or Color3.fromRGB(22, 24, 34)
sLegRBot.BackgroundColor3 = isBlack and blk or Color3.new(1, 1, 1)
sSlipperL.BackgroundColor3 = isBlack and blk or Color3.fromRGB(255, 145, 185)
sSlipperR.BackgroundColor3 = isBlack and blk or Color3.fromRGB(255, 145, 185)
sEyeL.Visible = not isBlack
sEyeR.Visible = not isBlack
sMouth.Visible = not isBlack
end
local fpLayer = part(root, Vector2.new(0, 0), Vector2.new(0, 0), Color3.fromRGB(6, 7, 11), 0, 78)
fpLayer.Size = UDim2.new(1, 0, 1, 0)
fpLayer.Visible = false
fpLayer.ClipsDescendants = true
local fpCamera = Instance.new("Frame", fpLayer)
fpCamera.Size = UDim2.new(1.12, 0, 1.12, 0)
fpCamera.Position = UDim2.new(-0.06, 0, -0.06, 0)
fpCamera.BackgroundTransparency = 1
fpCamera.ZIndex = 79
local fpGround = part(fpCamera, Vector2.new(0, 0), Vector2.new(0, 0), Color3.fromRGB(92, 112, 152), 0, 79)
fpGround.Size = UDim2.new(1, 0, 0.48, 0)
fpGround.Position = UDim2.new(0, 0, 0.52, 0)
local fpPath = part(fpCamera, Vector2.new(0, 0), Vector2.new(0, 0), Color3.fromRGB(64, 78, 112), 0, 80)
fpPath.Size = UDim2.new(0.42, 0, 0.48, 0)
fpPath.Position = UDim2.new(0.29, 0, 0.52, 0)
for i = 0, 5 do
local tScale = 1 - i * 0.13
local lTree = part(fpCamera, Vector2.new(64 * tScale, 0), Vector2.new(0, 0), Color3.fromRGB(14, 15, 20), 6, 81 + i, Color3.fromRGB(5, 5, 8), 2)
lTree.Size = UDim2.new(0, 64 * tScale, 0.85 * tScale, 0)
lTree.Position = UDim2.new(0.04 + i * 0.055, 0, 0.08 + i * 0.05, 0)
local rTree = part(fpCamera, Vector2.new(64 * tScale, 0), Vector2.new(0, 0), Color3.fromRGB(14, 15, 20), 6, 81 + i, Color3.fromRGB(5, 5, 8), 2)
rTree.Size = UDim2.new(0, 64 * tScale, 0.85 * tScale, 0)
rTree.Position = UDim2.new(0.96 - i * 0.055, -64 * tScale, 0.08 + i * 0.05, 0)
end
local fpFigure = Instance.new("Frame", fpCamera)
fpFigure.Size = UDim2.new(0, 110, 0, 175)
fpFigure.Position = UDim2.new(0.5, -55, 0.54, -155)
fpFigure.BackgroundTransparency = 1
fpFigure.ZIndex = 84
local blkFig = Color3.fromRGB(5, 5, 8)
part(fpFigure, Vector2.new(84, 16), Vector2.new(13, 162), Color3.fromRGB(28, 34, 52), 8, 83)
part(fpFigure, Vector2.new(22, 46), Vector2.new(26, 116), blkFig, 5, 84)
part(fpFigure, Vector2.new(22, 46), Vector2.new(62, 116), blkFig, 5, 84)
part(fpFigure, Vector2.new(78, 66), Vector2.new(16, 54), blkFig, 16, 85)
part(fpFigure, Vector2.new(18, 56), Vector2.new(2, 58), blkFig, 8, 84)
part(fpFigure, Vector2.new(18, 56), Vector2.new(90, 58), blkFig, 8, 84)
part(fpFigure, Vector2.new(58, 52), Vector2.new(26, 4), blkFig, 22, 86)
local vigTop = part(fpLayer, Vector2.new(0, 0), Vector2.new(0, 0), Color3.new(0, 0, 0), 0, 88)
vigTop.Size = UDim2.new(1, 0, 0.16, 0)
vigTop.BackgroundTransparency = 0.25
local vigBot = part(fpLayer, Vector2.new(0, 0), Vector2.new(0, 0), Color3.new(0, 0, 0), 0, 88)
vigBot.Size = UDim2.new(1, 0, 0.18, 0)
vigBot.Position = UDim2.new(0, 0, 0.82, 0)
vigBot.BackgroundTransparency = 0.2
local TOTAL_ROOMS = 14
local currentRoom = 1
local friskPos = Vector2.new(0.18, 0.64)
local walkCycle = 0
local moveBlend = 0
local isTransitioning = false
local inCutscene = false
local inFirstPerson = false
local interactables = {}
local activeInteract = nil
local branchBroken = false
local branchMain, branchPiece1
local bridgeEncounterDone = false
local townThoughtDone = false
local snowmanPieces = 0
local mazeShocked = false
local ballPushed = false
local tilesDone = false
local sansX = 0.08
local sansWalkCycle = 0
local sansMoveBlend = 0
local sansHandReach = 0
local friskHandReach = 0
local shakeJitter = 0
local headTwitch = 0
local function reg(pos, radius, label, fn)
table.insert(interactables, {pos = pos, radius = radius, label = label, onInteract = fn})
end
local function buildTreeWall(x0, x1, yBot, zBase)
local zb = zBase or 12
local wall = Instance.new("Frame", roomLayer)
wall.Size = UDim2.new(x1 - x0, 0, yBot, 0)
wall.Position = UDim2.new(x0, 0, 0, 0)
wall.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
wall.BorderSizePixel = 0
wall.ZIndex = zb
local cnt = math.max(1, math.floor((x1 - x0) * 46))
for i = 0, cnt do
local xn = i / cnt
local tr = part(wall, Vector2.new(26, 0), Vector2.new(0, 0), Color3.fromRGB(28, 26, 30), 6, zb + 1, Color3.fromRGB(8, 8, 10), 2)
tr.Size = UDim2.new(0, 26, 1, 6)
tr.Position = UDim2.new(xn, -13, 0, 0)
part(tr, Vector2.new(4, 0), Vector2.new(6, 0), Color3.fromRGB(44, 42, 48), 0, zb + 2).Size = UDim2.new(0, 4, 1, -8)
part(tr, Vector2.new(28, 10), Vector2.new(-1, 0), Color3.fromRGB(135, 162, 210), 4, zb + 3).Position = UDim2.new(0, -1, 1, -8)
end
end
local function buildSnow(fullScreen)
local snow = part(roomLayer, Vector2.new(0, 0), Vector2.new(0, 0), Color3.fromRGB(145, 175, 228), 0, 5)
snow.Size = fullScreen and UDim2.new(1, 0, 1, 0) or UDim2.new(1, 0, 0.56, 0)
snow.Position = fullScreen and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 0, 0.44, 0)
local cliff = part(snow, Vector2.new(0, 26), Vector2.new(0, 0), Color3.fromRGB(58, 64, 82), 0, 14, Color3.fromRGB(15, 16, 22), 3)
cliff.Size = UDim2.new(1, 0, 0, 26)
cliff.Position = UDim2.new(0, 0, 1, -26)
return snow
end
local function addRoad(snow, x0, w, y, h)
local r = part(snow, Vector2.new(0, h or 64), Vector2.new(0, 0), Color3.fromRGB(122, 138, 182), 4, 7, Color3.fromRGB(78, 92, 132), 2)
r.Size = UDim2.new(w, 0, 0, h or 64)
r.Position = UDim2.new(x0, 0, y or 0.28, 0)
return r
end
local function addPine(x, y, sc, z)
local tr = Instance.new("Frame", roomLayer)
tr.Size = UDim2.new(0, 96 * sc, 0, 145 * sc)
tr.Position = UDim2.new(x, -48 * sc, y, -135 * sc)
tr.BackgroundTransparency = 1
tr.ZIndex = z or 22
part(tr, Vector2.new(18 * sc, 28 * sc), Vector2.new(39 * sc, 116 * sc), Color3.fromRGB(48, 32, 24), 2, z or 22)
for t = 0, 3 do
local w = (92 - t * 18) * sc
local h = 34 * sc
local py = (86 - t * 24) * sc
local px = (48 * sc) - w / 2
part(tr, Vector2.new(w, h), Vector2.new(px, py), Color3.fromRGB(28, 56, 66), 6, (z or 22) + 1, Color3.fromRGB(12, 22, 28), 2)
part(tr, Vector2.new(w * 0.86, 15 * sc), Vector2.new(px + w * 0.07, py + 2), Color3.fromRGB(215, 232, 252), 5, (z or 22) + 2)
end
end
local function addSign(x, y, txt)
local s = part(roomLayer, Vector2.new(32, 34), Vector2.new(0, 0), Color3.fromRGB(175, 135, 125), 4, 23, Color3.new(0, 0, 0), 2)
s.Position = UDim2.new(x, -16, y, -34)
part(s, Vector2.new(8, 16), Vector2.new(12, 32), Color3.fromRGB(95, 65, 55), 0, 22)
reg(Vector2.new(x, y + 0.04), 0.06, "[Z] READ SIGN", function() showDialog(txt) end)
end
local function addSavePoint(x, y, txt)
local st = part(roomLayer, Vector2.new(22, 22), Vector2.new(0, 0), Color3.fromRGB(255, 240, 60), 4, 24, Color3.fromRGB(180, 140, 20), 2)
st.Position = UDim2.new(x, -11, y, -11)
st.Rotation = 45
reg(Vector2.new(x, y + 0.03), 0.06, "[Z] SAVE POINT", function()
playSfx(12221967, 0.8, 1.5)
showDialog(txt)
end)
end
local function addBooth(x, y, w, h, roofCol, label, desc)
local b = part(roomLayer, Vector2.new(w, h), Vector2.new(0, 0), Color3.fromRGB(168, 112, 58), 4, 18, Color3.fromRGB(28, 18, 12), 2.5)
b.Position = UDim2.new(x, -w / 2, y, -h + 10)
part(b, Vector2.new(w + 16, 24), Vector2.new(-8, -14), roofCol or Color3.fromRGB(232, 242, 255), 8, 19, Color3.fromRGB(28, 18, 12), 2)
part(b, Vector2.new(w - 24, h * 0.4), Vector2.new(12, 14), Color3.fromRGB(48, 30, 18), 2, 19)
reg(Vector2.new(x, y + 0.05), 0.08, label, function() showDialog(desc) end)
return b
end
local function addUndertaleBuilding(x, y, w, h, wallCol, roofCol, signTitle, label, desc, hasChimney)
local b = part(roomLayer, Vector2.new(w, h), Vector2.new(0, 0), wallCol, 6, 17, Color3.fromRGB(22, 14, 10), 3)
b.Position = UDim2.new(x, -w / 2, y, -h + 8)
local sideShade = part(b, Vector2.new(18, h - 4), Vector2.new(w - 20, 2), Color3.new(0, 0, 0), 4, 18)
sideShade.BackgroundTransparency = 0.72
part(b, Vector2.new(w + 10, 14), Vector2.new(-5, h - 10), Color3.fromRGB(215, 232, 252), 5, 19, Color3.fromRGB(22, 14, 10), 2)
if hasChimney then
local chim = part(b, Vector2.new(26, 46), Vector2.new(w * 0.74, -56), Color3.fromRGB(130, 62, 54), 3, 16, Color3.fromRGB(22, 14, 10), 2.5)
part(chim, Vector2.new(32, 10), Vector2.new(-3, -4), Color3.fromRGB(238, 246, 255), 4, 17, Color3.fromRGB(22, 14, 10), 2)
end
local topRoof = part(b, Vector2.new(w - 18, 34), Vector2.new(9, -38), roofCol, 10, 18, Color3.fromRGB(22, 14, 10), 2.5)
part(topRoof, Vector2.new(w - 14, 16), Vector2.new(-2, -2), Color3.fromRGB(240, 248, 255), 8, 19)
local mainRoof = part(b, Vector2.new(w + 26, 36), Vector2.new(-13, -18), roofCol, 8, 19, Color3.fromRGB(22, 14, 10), 3)
part(mainRoof, Vector2.new(w + 22, 18), Vector2.new(2, 2), Color3.fromRGB(238, 246, 255), 7, 20)
for _, wx in ipairs({18, w - 54}) do
local win = part(b, Vector2.new(36, 36), Vector2.new(wx, h * 0.44), Color3.fromRGB(42, 48, 66), 4, 19, Color3.fromRGB(22, 14, 10), 2.5)
part(win, Vector2.new(36, 3), Vector2.new(0, 16), Color3.fromRGB(22, 14, 10), 0, 20)
part(win, Vector2.new(3, 36), Vector2.new(16, 0), Color3.fromRGB(22, 14, 10), 0, 20)
end
local door = part(b, Vector2.new(48, 68), Vector2.new(w / 2 - 24, h - 72), Color3.fromRGB(68, 38, 20), 4, 19, Color3.fromRGB(22, 14, 10), 2.5)
part(door, Vector2.new(8, 8), Vector2.new(34, 34), Color3.fromRGB(240, 205, 80), 4, 20)
local sg = part(b, Vector2.new(112, 30), Vector2.new(w / 2 - 56, 22), Color3.fromRGB(248, 228, 165), 4, 21, Color3.fromRGB(22, 14, 10), 2)
local tx = Instance.new("TextLabel", sg)
tx.Size = UDim2.new(1, 0, 1, 0)
tx.BackgroundTransparency = 1
tx.Text = signTitle
tx.TextColor3 = Color3.fromRGB(20, 14, 10)
tx.Font = Enum.Font.Code
tx.TextSize = 14
tx.ZIndex = 22
reg(Vector2.new(x, y + 0.05), 0.09, label, function() showDialog(desc) end)
end
local function buildRoom(r)
roomLayer:ClearAllChildren()
interactables = {}
activeInteract = nil
promptBadge.Visible = false
sans.Visible = false
if r == 1 then
locLabel.Text = "1/14 // RUINS EXIT"
local snow = buildSnow(false)
buildTreeWall(0.22, 1.0, 0.45)
local rock = part(roomLayer, Vector2.new(0, 0), Vector2.new(0, 0), Color3.fromRGB(108, 62, 128), 0, 13, Color3.fromRGB(32, 16, 42), 3)
rock.Size = UDim2.new(0.23, 0, 0.72, 0)
local door = part(rock, Vector2.new(124, 185), Vector2.new(0, 0), Color3.fromRGB(168, 86, 188), 18, 15, Color3.fromRGB(35, 16, 45), 3)
door.Position = UDim2.new(0.45, -62, 1, -185)
part(door, Vector2.new(18, 150), Vector2.new(6, 35), Color3.fromRGB(145, 70, 165), 4, 16, Color3.fromRGB(35, 16, 45), 2)
part(door, Vector2.new(18, 150), Vector2.new(100, 35), Color3.fromRGB(145, 70, 165), 4, 16, Color3.fromRGB(35, 16, 45), 2)
part(door, Vector2.new(72, 145), Vector2.new(26, 40), Color3.fromRGB(78, 42, 92), 4, 16, Color3.fromRGB(35, 16, 45), 2)
part(door, Vector2.new(2, 145), Vector2.new(61, 40), Color3.fromRGB(35, 16, 45), 0, 17)
local bush = part(roomLayer, Vector2.new(86, 54), Vector2.new(0, 0), Color3.fromRGB(74, 108, 138), 22, 18, Color3.fromRGB(22, 34, 48), 2.5)
bush.Position = UDim2.new(0.31, -43, 0.50, -27)
part(bush, Vector2.new(78, 32), Vector2.new(4, 2), Color3.fromRGB(225, 240, 255), 16, 19)
addRoad(snow, 0.38, 0.62, 0.28, 64)
reg(Vector2.new(0.13, 0.60), 0.08, "[Z] RUINS DOOR", function()
showDialog("The Delta Rune door is closed and locked.\nThere is no going back into the Ruins.")
end)
reg(Vector2.new(0.31, 0.54), 0.07, "[Z] SNOWY BUSH", function()
showDialog("A stray bush near the door.\nInside the leaves is one of Alphys's hidden cameras!")
end)
elseif r == 2 then
locLabel.Text = "2/14 // SANS WALKWAY (THE BRANCH)"
local snow = buildSnow(false)
buildTreeWall(0.0, 1.0, 0.45)
addRoad(snow, 0.0, 1.0, 0.28, 66)
branchMain = part(roomLayer, Vector2.new(20, 74), Vector2.new(0, 0), Color3.fromRGB(78, 48, 30), 6, 18, Color3.new(0, 0, 0), 2)
branchMain.Position = UDim2.new(0.46, -10, 0.64, -37)
branchMain.Rotation = branchBroken and -38 or 14
if branchBroken then branchMain.Size = UDim2.new(0, 18, 0, 36) end
branchPiece1 = part(roomLayer, Vector2.new(16, 36), Vector2.new(0, 0), Color3.fromRGB(78, 48, 30), 5, 18, Color3.new(0, 0, 0), 2)
branchPiece1.Position = UDim2.new(0.48, 6, 0.67, -12)
branchPiece1.Rotation = 48
branchPiece1.Visible = branchBroken
for _, cx in ipairs({0.35, 0.39, 0.53, 0.57, 0.61}) do
local fg = part(roomLayer, Vector2.new(28, 0), Vector2.new(0, 0), Color3.fromRGB(24, 22, 26), 6, 42, Color3.fromRGB(8, 8, 10), 2)
fg.Size = UDim2.new(0, 28, 0.78, 0)
fg.Position = UDim2.new(cx, -14, 0, 0)
part(fg, Vector2.new(4, 0), Vector2.new(6, 0), Color3.fromRGB(40, 38, 44), 0, 43).Size = UDim2.new(0, 4, 1, -8)
part(fg, Vector2.new(30, 10), Vector2.new(-1, 0), Color3.fromRGB(135, 162, 210), 4, 44).Position = UDim2.new(0, -1, 1, -8)
end
reg(Vector2.new(0.46, 0.64), 0.07, "[Z] HEAVY BRANCH", function()
showDialog(branchBroken and "The heavy branch has been splintered in two." or "A heavy branch lies across the snow. It's too heavy to pick up.")
end)
elseif r == 3 then
locLabel.Text = "3/14 // BRIDGE & SENTRY STATION"
local snow = buildSnow(false)
buildTreeWall(0.0, 1.0, 0.45)
addRoad(snow, 0.02, 0.40, 0.28, 66)
addRoad(snow, 0.57, 0.41, 0.28, 66)
local chasm = part(snow, Vector2.new(0, 0), Vector2.new(0, 0), Color3.fromRGB(10, 10, 14), 0, 8)
chasm.Size = UDim2.new(0.14, 0, 1, -26)
chasm.Position = UDim2.new(0.43, 0, 0, 0)
local bridge = part(snow, Vector2.new(0, 74), Vector2.new(0, 0), Color3.fromRGB(195, 142, 58), 2, 10, Color3.fromRGB(22, 16, 10), 2.5)
bridge.Size = UDim2.new(0.15, 0, 0, 74)
bridge.Position = UDim2.new(0.425, 0, 0.26, 0)
for p = 1, 6 do
part(bridge, Vector2.new(3, 70), Vector2.new(p * 26, 2), Color3.fromRGB(115, 78, 32), 0, 11)
end
local bars = Instance.new("Frame", roomLayer)
bars.Size = UDim2.new(0, 170, 0, 150)
bars.Position = UDim2.new(0.43, 0, 0.46, 0)
bars.BackgroundTransparency = 1
bars.ZIndex = 36
for b = 0, 3 do
part(bars, Vector2.new(11, 124), Vector2.new(10 + b * 42, 10 + b * 9), Color3.fromRGB(76, 68, 62), 3, 36, Color3.new(0, 0, 0), 2)
end
local rail = part(bars, Vector2.new(160, 14), Vector2.new(4, 18), Color3.fromRGB(88, 78, 72), 4, 37, Color3.new(0, 0, 0), 2)
rail.Rotation = 13
local lamp = Instance.new("Frame", roomLayer)
lamp.Size = UDim2.new(0, 42, 0, 70)
lamp.Position = UDim2.new(0.66, -21, 0.56, -60)
lamp.BackgroundTransparency = 1
lamp.ZIndex = 18
part(lamp, Vector2.new(22, 8), Vector2.new(10, 62), Color3.fromRGB(195, 165, 70), 3, 18)
part(lamp, Vector2.new(8, 34), Vector2.new(17, 28), Color3.fromRGB(215, 185, 85), 2, 18)
part(lamp, Vector2.new(36, 26), Vector2.new(3, 2), Color3.fromRGB(255, 235, 130), 8, 19, Color3.new(0, 0, 0), 2)
local b = addBooth(0.82, 0.54, 112, 96, Color3.fromRGB(228, 240, 255), "[Z] SANS'S STATION", "Sans's sentry station. Ketchup and mustard are inside.\nThere is another hidden camera in the tree behind it.")
part(b, Vector2.new(10, 18), Vector2.new(76, 36), Color3.fromRGB(225, 30, 40), 3, 21)
reg(Vector2.new(0.66, 0.59), 0.06, "[Z] CONVENIENT LAMP", function()
showDialog("It's a conveniently-shaped lamp.")
end)
elseif r == 4 then
locLabel.Text = "4/14 // BOX ROAD & RIVER BANK"
local snow = buildSnow(true)
addRoad(snow, 0.02, 0.96, 0.58, 58)
addRoad(snow, 0.44, 0.12, 0.16, 240)
local river = part(snow, Vector2.new(0, 76), Vector2.new(0, 0), Color3.fromRGB(48, 105, 195), 0, 8, Color3.fromRGB(22, 48, 95), 2)
river.Size = UDim2.new(1, 0, 0, 76)
river.Position = UDim2.new(0, 0, 0.08, 0)
local rod = part(roomLayer, Vector2.new(4, 52), Vector2.new(0, 0), Color3.fromRGB(115, 72, 42), 2, 22)
rod.Position = UDim2.new(0.56, 0, 0.16, 0)
rod.Rotation = -28
addSavePoint(0.24, 0.62, "The sight of such a friendly town ahead fills you with DETERMINATION.")
addSign(0.72, 0.54, "Sign: 'Box Road - Put items inside to access them anywhere!'")
local dBox = part(roomLayer, Vector2.new(34, 38), Vector2.new(0, 0), Color3.fromRGB(185, 95, 42), 6, 23, Color3.new(0, 0, 0), 2)
dBox.Position = UDim2.new(0.80, -17, 0.50, -28)
part(dBox, Vector2.new(34, 4), Vector2.new(0, 14), Color3.new(0, 0, 0), 0, 24)
part(dBox, Vector2.new(8, 8), Vector2.new(13, 12), Color3.fromRGB(245, 215, 70), 2, 25)
local pines4 = {
{x = 0.10, y = 0.34}, {x = 0.26, y = 0.38},
{x = 0.72, y = 0.34}, {x = 0.88, y = 0.38}
}
for _, p in ipairs(pines4) do
addPine(p.x, p.y, 1.05, 22)
end
reg(Vector2.new(0.80, 0.54), 0.06, "[Z] DIMENSIONAL BOX", function() showDialog("You opened the Dimensional Box. It's empty.") end)
reg(Vector2.new(0.54, 0.24), 0.08, "[Z] FISHING ROD", function()
showDialog("You reeled in the line...\nThere is a photo attached of a weird-looking monster.")
end)
elseif r == 5 then
locLabel.Text = "5/14 // PAPYRUS'S SENTRY STATION"
local snow = buildSnow(false)
buildTreeWall(0.0, 1.0, 0.45)
addRoad(snow, 0.0, 1.0, 0.28, 64)
local pb = addBooth(0.72, 0.55, 118, 108, Color3.fromRGB(215, 175, 115), "[Z] CARDBOARD STATION", "Papyrus's cardboard sentry station.\nThere is a note attached, and another camera hidden behind it!")
part(pb, Vector2.new(96, 18), Vector2.new(11, -6), Color3.fromRGB(235, 65, 65), 3, 21)
elseif r == 6 then
locLabel.Text = "6/14 // DOGGO'S SENTRY STATION"
local snow = buildSnow(false)
buildTreeWall(0.0, 1.0, 0.45)
addRoad(snow, 0.0, 1.0, 0.28, 64)
addSign(0.24, 0.55, "Sign: 'Warning! Do not move if you see a blue attack!'")
addBooth(0.54, 0.55, 106, 90, Color3.fromRGB(235, 245, 255), "[Z] DOGGO'S STATION", "Doggo's sentry station. Nobody is here.")
local treats = part(roomLayer, Vector2.new(34, 20), Vector2.new(0, 0), Color3.fromRGB(165, 105, 65), 4, 22, Color3.new(0, 0, 0), 2)
treats.Position = UDim2.new(0.80, -17, 0.56, 0)
reg(Vector2.new(0.80, 0.58), 0.06, "[Z] DOG TREATS", function() showDialog("A bag of smoked dog treats.") end)
elseif r == 7 then
locLabel.Text = "7/14 // ICE FIELD & SNOWMAN"
local snow = buildSnow(true)
addRoad(snow, 0.0, 1.0, 0.58, 58)
addRoad(snow, 0.44, 0.12, 0.14, 240)
local ice = part(snow, Vector2.new(0, 130), Vector2.new(0, 0), Color3.fromRGB(170, 228, 255), 10, 9, Color3.fromRGB(95, 165, 220), 2.5)
ice.Size = UDim2.new(0.56, 0, 0, 130)
ice.Position = UDim2.new(0.22, 0, 0.48, 0)
addSign(0.50, 0.58, "Sign: 'Ice in all directions. Snowdin Town is to the east!'")
local sm = Instance.new("Frame", roomLayer)
sm.Size = UDim2.new(0, 44, 0, 66)
sm.Position = UDim2.new(0.50, -22, 0.20, -56)
sm.BackgroundTransparency = 1
sm.ZIndex = 24
if snowmanPieces < 3 then
part(sm, Vector2.new(38, 28), Vector2.new(3, 38), Color3.new(1, 1, 1), 14, 24, Color3.fromRGB(130, 155, 200), 2)
if snowmanPieces < 2 then
part(sm, Vector2.new(28, 24), Vector2.new(8, 18), Color3.new(1, 1, 1), 12, 25, Color3.fromRGB(130, 155, 200), 2)
end
if snowmanPieces < 1 then
part(sm, Vector2.new(20, 18), Vector2.new(12, 2), Color3.new(1, 1, 1), 9, 26, Color3.fromRGB(130, 155, 200), 2)
part(sm, Vector2.new(8, 4), Vector2.new(24, 9), Color3.fromRGB(255, 130, 30), 2, 27)
end
else
part(sm, Vector2.new(40, 12), Vector2.new(2, 54), Color3.fromRGB(220, 232, 250), 6, 24)
end
local pines7 = {
{x = 0.10, y = 0.30}, {x = 0.26, y = 0.34},
{x = 0.74, y = 0.34}, {x = 0.90, y = 0.30}
}
for _, p in ipairs(pines7) do
addPine(p.x, p.y, 1.05, 22)
end
reg(Vector2.new(0.50, 0.23), 0.08, "[Z] SNOWMAN", function()
if snowmanPieces < 3 then
snowmanPieces = snowmanPieces + 1
playSfx(12221967, 0.7, 0.8)
buildRoom(7)
if snowmanPieces == 3 then
showDialog("You took a third piece. Only a useless pile of snow remains.")
else
showDialog("You tore off a piece of the Snowman (" .. snowmanPieces .. "/3).")
end
else
showDialog("It's just a pile of snow.")
end
end)
elseif r == 8 then
locLabel.Text = "8/14 // INVISIBLE ELECTRICITY MAZE"
local snow = buildSnow(false)
for _, tx in ipairs({0.08, 0.20, 0.80, 0.92}) do addPine(tx, 0.48, 1.1, 22) end
local darkSnow = part(snow, Vector2.new(0, 130), Vector2.new(0, 0), Color3.fromRGB(115, 140, 188), 6, 9, Color3.fromRGB(65, 82, 125), 2)
darkSnow.Size = UDim2.new(0.52, 0, 0, 130)
darkSnow.Position = UDim2.new(0.24, 0, 0.20, 0)
local orb = part(roomLayer, Vector2.new(18, 18), Vector2.new(0, 0), Color3.fromRGB(255, 240, 70), 9, 25, Color3.new(0, 0, 0), 2)
orb.Position = UDim2.new(0.50, -9, 0.62, -9)
reg(Vector2.new(0.50, 0.62), 0.07, "[Z] MAZE ORB", function()
mazeShocked = true
playSfx(12221967, 0.9, 1.7)
showDialog("BZZZT! The invisible maze already left footprints in the snow.")
end)
elseif r == 9 then
locLabel.Text = "9/14 // BALL GAME"
local snow = buildSnow(true)
for _, tx in ipairs({0.07, 0.18, 0.82, 0.93}) do addPine(tx, 0.36, 1.1, 22) end
local ball = part(roomLayer, Vector2.new(30, 30), Vector2.new(0, 0), Color3.new(1, 1, 1), 15, 25, Color3.fromRGB(115, 138, 185), 2)
ball.Position = ballPushed and UDim2.new(0.50, -15, 0.72, -15) or UDim2.new(0.50, -15, 0.36, -15)
local hole = part(roomLayer, Vector2.new(42, 22), Vector2.new(0, 0), Color3.fromRGB(16, 18, 26), 11, 15, Color3.fromRGB(78, 92, 132), 2)
hole.Position = UDim2.new(0.50, -21, 0.72, -11)
local dodeca = part(roomLayer, Vector2.new(26, 26), Vector2.new(0, 0), Color3.fromRGB(235, 245, 255), 5, 24, Color3.fromRGB(100, 120, 165), 2)
dodeca.Position = UDim2.new(0.76, -13, 0.70, -13)
dodeca.Rotation = 22
local lump = part(roomLayer, Vector2.new(46, 30), Vector2.new(0, 0), Color3.fromRGB(220, 235, 255), 14, 23, Color3.fromRGB(90, 110, 155), 2)
lump.Position = UDim2.new(0.68, -23, 0.71, -15)
reg(Vector2.new(0.50, 0.38), 0.07, "[Z] SNOWBALL", function()
ballPushed = true
ball.Position = UDim2.new(0.50, -15, 0.72, -15)
playSfx(12221967, 0.8, 1.4)
showDialog("You kicked the snowball into the hole! Red Flag.")
end)
reg(Vector2.new(0.50, 0.72), 0.06, "[Z] HOLE", function() showDialog("There's a hole here.") end)
reg(Vector2.new(0.76, 0.70), 0.06, "[Z] SNOWDECAHEDRON", function() showDialog("It's a snowball.") end)
reg(Vector2.new(0.68, 0.71), 0.06, "[Z] SNOW LUMP", function() showDialog("Another one of Alphys's cameras is hidden inside this snow lump!") end)
elseif r == 10 then
locLabel.Text = "10/14 // DOGI'S STATION & WORD SEARCH"
local snow = buildSnow(false)
buildTreeWall(0.0, 1.0, 0.45)
addRoad(snow, 0.0, 1.0, 0.28, 64)
local db = addBooth(0.34, 0.55, 138, 92, Color3.fromRGB(235, 245, 255), "[Z] DOGI'S STATION", "The sentry station of Dogamy and Dogaressa.")
part(db, Vector2.new(16, 16), Vector2.new(61, 56), Color3.fromRGB(255, 70, 110), 8, 21)
addSign(0.16, 0.55, "Sign: 'Smell Danger Ratings: Blue = Safe, White = Danger!'")
local ws = part(snow, Vector2.new(120, 74), Vector2.new(0, 0), Color3.fromRGB(245, 245, 240), 4, 15, Color3.new(0, 0, 0), 2)
ws.Position = UDim2.new(0.72, -60, 0.28, 0)
local wt = Instance.new("TextLabel", ws)
wt.Size = UDim2.new(1, 0, 1, 0)
wt.BackgroundTransparency = 1
wt.Text = "G I A S F E L\nF E B R E H J\nO L D U Q W E"
wt.TextColor3 = Color3.new(0, 0, 0)
wt.Font = Enum.Font.Code
wt.TextSize = 13
wt.ZIndex = 16
reg(Vector2.new(0.72, 0.62), 0.08, "[Z] WORD SEARCH", function() showDialog("Monster Kidz Word Search. Even the Junior Jumble is harder.") end)
elseif r == 11 then
locLabel.Text = "11/14 // SPAGHETTI & SNOW POFFS"
local snow = buildSnow(false)
for _, tx in ipairs({0.07, 0.18, 0.84, 0.94}) do addPine(tx, 0.48, 1.1, 22) end
addRoad(snow, 0.0, 1.0, 0.32, 60)
addSavePoint(0.18, 0.58, "The spaghetti is frozen solid. Determination.")
local t1 = part(roomLayer, Vector2.new(54, 34), Vector2.new(0, 0), Color3.fromRGB(165, 115, 75), 4, 22, Color3.new(0, 0, 0), 2)
t1.Position = UDim2.new(0.32, -27, 0.54, -24)
part(t1, Vector2.new(26, 10), Vector2.new(14, -6), Color3.fromRGB(245, 210, 70), 4, 23)
reg(Vector2.new(0.32, 0.58), 0.06, "[Z] FROZEN SPAGHETTI", function() showDialog("A plate of frozen spaghetti stuck firmly to the table.") end)
local t2 = part(roomLayer, Vector2.new(54, 34), Vector2.new(0, 0), Color3.fromRGB(165, 115, 75), 4, 22, Color3.new(0, 0, 0), 2)
t2.Position = UDim2.new(0.44, -27, 0.54, -24)
part(t2, Vector2.new(34, 22), Vector2.new(10, -18), Color3.fromRGB(220, 225, 235), 3, 23, Color3.new(0, 0, 0), 1.5)
reg(Vector2.new(0.44, 0.58), 0.06, "[Z] MICROWAVE", function() showDialog("A microwave. All the settings say 'SPAGHETTI'.") end)
for idx, px in ipairs({0.60, 0.70, 0.80}) do
local pf = part(roomLayer, Vector2.new(52, 38), Vector2.new(0, 0), Color3.fromRGB(232, 242, 255), 18, 23, Color3.fromRGB(95, 120, 165), 2)
pf.Position = UDim2.new(px, -26, 0.64, -19)
reg(Vector2.new(px, 0.64), 0.06, "[Z] SNOW POFF", function()
showDialog(idx == 2 and "It's a snow poff. There is 30G inside!" or "It's a snow poff.")
end)
end
elseif r == 12 then
locLabel.Text = "12/14 // TILE PUZZLE & SUSPENSION BRIDGE"
local snow = buildSnow(false)
for _, tx in ipairs({0.06, 0.94}) do addPine(tx, 0.48, 1.1, 22) end
local grid = part(snow, Vector2.new(180, 92), Vector2.new(0, 0), Color3.fromRGB(40, 44, 58), 4, 12, Color3.new(0, 0, 0), 2)
grid.Position = UDim2.new(0.12, 0, 0.24, 0)
local pal = {Color3.fromRGB(255, 80, 160), Color3.fromRGB(70, 220, 100), Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 230, 60), Color3.fromRGB(70, 140, 255)}
for row = 0, 2 do
for col = 0, 4 do
local c = tilesDone and Color3.fromRGB(255, 130, 190) or pal[((row * 5 + col) % #pal) + 1]
part(grid, Vector2.new(32, 26), Vector2.new(6 + col * 34, 6 + row * 28), c, 2, 13)
end
end
reg(Vector2.new(0.22, 0.60), 0.09, "[Z] TILE MACHINE", function()
tilesDone = true
playSfx(12221967, 0.8, 1.4)
buildRoom(12)
showDialog("Multicolor Tile Puzzle! Pink tiles don't do anything.")
end)
local chasm = part(snow, Vector2.new(0, 0), Vector2.new(0, 0), Color3.fromRGB(10, 10, 14), 0, 9)
chasm.Size = UDim2.new(0.42, 0, 1, -26)
chasm.Position = UDim2.new(0.42, 0, 0, 0)
local br = part(snow, Vector2.new(0, 64), Vector2.new(0, 0), Color3.fromRGB(185, 135, 58), 2, 11, Color3.fromRGB(25, 18, 12), 2.5)
br.Size = UDim2.new(0.45, 0, 0, 64)
br.Position = UDim2.new(0.405, 0, 0.30, 0)
for p = 1, 14 do part(br, Vector2.new(3, 60), Vector2.new(p * 28, 2), Color3.fromRGB(115, 78, 32), 0, 12) end
addSavePoint(0.90, 0.60, "Snowdin Town lies just ahead. Determination.")
elseif r == 13 then
locLabel.Text = "13/14 // SNOWDIN TOWN (WEST)"
local snow = buildSnow(false)
addRoad(snow, 0.0, 1.0, 0.28, 76)
addUndertaleBuilding(0.25, 0.54, 240, 175, Color3.fromRGB(165, 104, 58), Color3.fromRGB(125, 68, 42), "SHOP / INN", "[Z] SNOWDIN SHOP", "Snowdin Shop & Snowed Inn.\nAll the residents seem to have vanished...", true)
addPine(0.58, 0.55, 1.55, 22)
local orbs13 = {
{x = 0.56, y = 0.39, c = Color3.fromRGB(255, 60, 70)},
{x = 0.59, y = 0.44, c = Color3.fromRGB(255, 220, 50)},
{x = 0.57, y = 0.49, c = Color3.fromRGB(60, 220, 255)}
}
for _, orb in ipairs(orbs13) do
part(roomLayer, Vector2.new(10, 10), Vector2.new(0, 0), orb.c, 5, 26).Position = UDim2.new(orb.x, 0, orb.y, 0)
end
reg(Vector2.new(0.58, 0.59), 0.08, "[Z] HOLIDAY TREE", function() showDialog("A giant decorated tree in the middle of Snowdin Town.") end)
elseif r == 14 then
locLabel.Text = "14/14 // SNOWDIN TOWN (EAST)"
local snow = buildSnow(false)
addRoad(snow, 0.0, 1.0, 0.28, 76)
addUndertaleBuilding(0.20, 0.54, 215, 165, Color3.fromRGB(142, 78, 46), Color3.fromRGB(108, 52, 34), "GRILLBY'S", "[Z] GRILLBY'S", "Grillby's Restaurant. The counter is completely empty.", true)
addUndertaleBuilding(0.49, 0.54, 205, 158, Color3.fromRGB(98, 128, 162), Color3.fromRGB(68, 92, 122), "LIBRARBY", "[Z] LIBRARBY", "Sign: 'LIBRARBY - Yes, we know it is spelled wrong.'", false)
addUndertaleBuilding(0.78, 0.54, 235, 185, Color3.fromRGB(172, 118, 74), Color3.fromRGB(132, 82, 48), "SKELEBROS", "[Z] SKELETON HOUSE", "Sans and Papyrus's house. The front door is locked.", true)
end
end
local function switchRoom(nextIdx, spawnX, spawnY)
if isTransitioning then return end
isTransitioning = true
isDialogOpen = false
dlgBox.Visible = false
TweenService:Create(fadeCurtain, TweenInfo.new(0.22), {BackgroundTransparency = 0}):Play()
task.wait(0.24)
currentRoom = nextIdx
friskPos = Vector2.new(spawnX, spawnY or friskPos.Y)
buildRoom(currentRoom)
TweenService:Create(fadeCurtain, TweenInfo.new(0.22), {BackgroundTransparency = 1}):Play()
task.wait(0.22)
isTransitioning = false
end
local function runBridgeCutscene()
if bridgeEncounterDone or inCutscene then return end
bridgeEncounterDone = true
inCutscene = true
promptBadge.Visible = false
moveBlend = 0
setFriskFacing("RIGHT")
setSansSilhouette(true)
sans.Visible = true
sansX = 0.05
sansWalkCycle = 0
sansMoveBlend = 0
sansHandReach = 0
friskHandReach = 0
shakeJitter = 0
headTwitch = 0
bgm:Pause()
task.wait(0.6)
while sansX < (friskPos.X - 0.105) do
if not gui.Parent then return end
local dt = RunService.RenderStepped:Wait()
sansMoveBlend = lerp(sansMoveBlend, 1, dt * 8)
sansX = math.min(friskPos.X - 0.105, sansX + 0.088 * dt)
sansWalkCycle = sansWalkCycle + dt * 6.8
local walkProg = math.clamp((sansX - 0.05) / math.max(0.05, (friskPos.X - 0.155)), 0, 1)
dimOverlay.BackgroundTransparency = 1 - (walkProg * 0.48)
end
while sansMoveBlend > 0.03 do
if not gui.Parent then return end
local dt = RunService.RenderStepped:Wait()
sansMoveBlend = lerp(sansMoveBlend, 0, dt * 8)
end
sansMoveBlend = 0
task.wait(0.75)
showDialog("Human.", SANS_VOICE_ID, 0.072, false)
task.wait(1.0)
showDialog("Don't you know how to greet a new pal?", SANS_VOICE_ID, 0.060, false)
task.wait(1.1)
showDialog("Turn around and shake my hand.", SANS_VOICE_ID, 0.060, false)
task.wait(0.7)
dlgBox.Visible = false
isDialogOpen = false
playSfx(12221967, 0.3, 1.2)
setFriskFacing("LEFT")
task.wait(0.65)
while sansHandReach < 0.98 do
if not gui.Parent then return end
local dt = RunService.RenderStepped:Wait()
sansHandReach = lerp(sansHandReach, 1, dt * 4.5)
end
sansHandReach = 1
task.wait(0.6)
while friskHandReach < 0.98 do
if not gui.Parent then return end
local dt = RunService.RenderStepped:Wait()
friskHandReach = lerp(friskHandReach, 1, dt * 5.5)
end
friskHandReach = 1
setSansSilhouette(false)
for _ = 1, 18 do
if not gui.Parent then return end
shakeJitter = math.sin(tick() * 38) * 5
task.wait(0.03)
end
shakeJitter = 0
task.wait(0.55)
dimOverlay.BackgroundTransparency = 0.25
headTwitch = -5
showDialog("you really shouldn't have done that.", SANS_VOICE_ID, 0.066, true)
task.wait(1.0)
dlgBox.Visible = false
isDialogOpen = false
playSfx(TELEPORT_SFX, 0.95, 0.95)
fadeCurtain.BackgroundTransparency = 0
task.wait(0.16)
sans.Visible = false
friskHandReach = 0
sansHandReach = 0
headTwitch = 0
dimOverlay.BackgroundTransparency = 1
fadeCurtain.BackgroundTransparency = 1
bgm:Resume()
inCutscene = false
end
local function triggerFirstPersonHorror()
if inFirstPerson then return end
inFirstPerson = true
promptBadge.Visible = false
moveBlend = 0
bgm:Stop()
playSfx(TELEPORT_SFX, 0.95, 0.72)
fadeCurtain.BackgroundTransparency = 0
task.wait(0.12)
if not gui.Parent then return end
fpLayer.Visible = true
locLabel.Text = "??? // OUTSKIRTS"
hintLabel.Text = ""
fadeCurtain.BackgroundTransparency = 1
for breathIdx = 1, 4 do
if not gui.Parent then return end
playSfx(12221967, 0.25, 0.35)
local t0 = tick()
while tick() - t0 < 0.95 and gui.Parent do
local p = (tick() - t0) / 0.95
local wave = math.sin(p * math.pi)
fpCamera.Position = UDim2.new(-0.06, 0, -0.06 - wave * 0.022, 0)
fpCamera.Size = UDim2.new(1.12 + wave * 0.03, 0, 1.12 + wave * 0.03, 0)
vigTop.BackgroundTransparency = 0.25 - wave * 0.14
vigBot.BackgroundTransparency = 0.20 - wave * 0.14
RunService.RenderStepped:Wait()
end
if breathIdx == 3 then
playSfx(TELEPORT_SFX, 0.7, 1.1)
fpFigure.Size = UDim2.new(0, 148, 0, 235)
fpFigure.Position = UDim2.new(0.5, -74, 0.56, -205)
end
end
showDialog("(It's him...\nHe's been waiting at the end of town the whole time.)", nil, 0.038, false, nil, Color3.fromRGB(220, 230, 255))
task.wait(2.4)
if not gui.Parent then return end
dlgBox.Visible = false
isDialogOpen = false
playSfx(TELEPORT_SFX, 1.0, 0.9)
fadeCurtain.BackgroundTransparency = 0
task.wait(0.35)
bgm:Destroy()
gui:Destroy()
end
UserInputService.InputBegan:Connect(function(inp, gp)
if gp or not gui.Parent or inCutscene or inFirstPerson then return end
local k = inp.KeyCode
if k == Enum.KeyCode.Z or k == Enum.KeyCode.Return or k == Enum.KeyCode.X then
if isDialogOpen then
if not isTyping then
isDialogOpen = false
dlgBox.Visible = false
end
elseif activeInteract and not isTransitioning then
task.spawn(activeInteract.onInteract)
end
end
end)
buildRoom(1)
RunService.RenderStepped:Connect(function(dt)
if not gui.Parent then
bgm:Destroy()
return
end
if inFirstPerson then return end
local mx, my = 0, 0
local isRunning = false
local isMoving = false
if not isTransitioning and not isDialogOpen and not inCutscene then
if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then mx = mx - 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then mx = mx + 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then my = my - 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then my = my + 1 end
isRunning = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
isMoving = (mx ~= 0 or my ~= 0)
end
moveBlend = lerp(moveBlend, isMoving and 1 or 0, dt * 12)
if isMoving then
if math.abs(mx) > math.abs(my) then
setFriskFacing(mx > 0 and "RIGHT" or "LEFT")
else
setFriskFacing(my > 0 and "DOWN" or "UP")
end
local speed = isRunning and 0.34 or 0.19
local animFreq = isRunning and 14.5 or 9.2
local step = Vector2.new(mx, my).Unit * speed * dt
local minX = (currentRoom == 1) and 0.14 or 0.02
local maxX = (currentRoom == TOTAL_ROOMS) and 0.94 or 0.98
local minY = (currentRoom == 4 or currentRoom == 7 or currentRoom == 9) and 0.22 or 0.54
local maxY = (currentRoom == 9) and 0.78 or 0.72
friskPos = Vector2.new(
math.clamp(friskPos.X + step.X, minX, maxX),
math.clamp(friskPos.Y + step.Y, minY, maxY)
)
walkCycle = walkCycle + dt * animFreq
end
local swing = math.sin(walkCycle) * moveBlend
local bounce = math.abs(math.cos(walkCycle)) * (isRunning and 5.5 or 3.0) * moveBlend
local breath = math.sin(tick() * 2.5) * 1.1 * (1 - moveBlend)
fPivot.Position = UDim2.new(0, 0, 0, -bounce + breath)
fHeadPivot.Rotation = math.sin(walkCycle - 0.5) * 3.5 * moveBlend
fShadow.Size = UDim2.new(0, 44 - bounce * 1.5, 0, 12)
fShadow.Position = UDim2.new(0, 10 + bounce * 0.75, 0, 90)
if friskFacing == "LEFT" or friskFacing == "RIGHT" then
local sideSign = (friskFacing == "RIGHT") and 1 or -1
local hipAmp = isRunning and 42 or 28
local armAmp = isRunning and 46 or 30
fPivot.Rotation = sideSign * (isRunning and 7 or 2.5) * moveBlend
fLegL.Rotation = swing * hipAmp
fLegR.Rotation = -swing * hipAmp
fKneeL.Rotation = sideSign * math.max(0, -sideSign * swing) * (isRunning and 48 or 30)
fKneeR.Rotation = sideSign * math.max(0, sideSign * swing) * (isRunning and 48 or 30)
local walkArmF = -swing * armAmp
local walkElbowF = -sideSign * (10 + math.max(0, sideSign * swing) * 26) * moveBlend
fArmFront.Rotation = lerp(walkArmF, 68 - shakeJitter, friskHandReach)
fElbowFront.Rotation = lerp(walkElbowF, 18 + shakeJitter * 0.5, friskHandReach)
fArmBack.Rotation = swing * armAmp
fElbowBack.Rotation = -sideSign * (10 + math.max(0, -sideSign * swing) * 26) * moveBlend
fLegL.Position = UDim2.new(0, 32, 0, 62 - math.max(0, -sideSign * swing) * 3.5)
fLegR.Position = UDim2.new(0, 32, 0, 62 - math.max(0, sideSign * swing) * 3.5)
else
fPivot.Rotation = swing * 2.5
fLegL.Rotation = 0
fLegR.Rotation = 0
fKneeL.Rotation = 0
fKneeR.Rotation = 0
fArmFront.Rotation = swing * 7
fArmBack.Rotation = swing * 7
fElbowFront.Rotation = 0
fElbowBack.Rotation = 0
local liftL = math.max(0, swing) * (isRunning and 8.5 or 5.5)
local liftR = math.max(0, -swing) * (isRunning and 8.5 or 5.5)
fLegL.Position = UDim2.new(0, 24, 0, 62 - liftL)
fLegR.Position = UDim2.new(0, 40, 0, 62 - liftR)
fArmBack.Position = UDim2.new(0, 12, 0, 39 + liftR * 0.45)
fArmFront.Position = UDim2.new(0, 52, 0, 39 + liftL * 0.45)
end
frisk.Position = UDim2.new(friskPos.X, -32, friskPos.Y, -90)
if sans.Visible then
local sSwing = math.sin(sansWalkCycle) * sansMoveBlend
local sBounce = math.abs(math.cos(sansWalkCycle)) * 3.0 * sansMoveBlend
local sBreath = math.sin(tick() * 2.4) * 1.1 * (1 - sansMoveBlend)
sPivot.Position = UDim2.new(0, 0, 0, -sBounce + sBreath)
sPivot.Rotation = 2.2 * sansMoveBlend
sHeadPivot.Rotation = (math.sin(sansWalkCycle - 0.5) * 3.2 * sansMoveBlend) + headTwitch
sShadow.Size = UDim2.new(0, 48 - sBounce * 1.5, 0, 12)
sShadow.Position = UDim2.new(0, 10 + sBounce * 0.75, 0, 92)
sLegL.Rotation = sSwing * 26
sLegR.Rotation = -sSwing * 26
sKneeL.Rotation = math.max(0, -sSwing) * 28
sKneeR.Rotation = math.max(0, sSwing) * 28
sLegL.Position = UDim2.new(0, 34, 0, 65 - math.max(0, -sSwing) * 3)
sLegR.Position = UDim2.new(0, 34, 0, 65 - math.max(0, sSwing) * 3)
sArmBack.Rotation = sSwing * 24
sElbowBack.Rotation = -(8 + math.max(0, -sSwing) * 20) * sansMoveBlend
local walkArmF = -sSwing * 24
local walkElbowF = -(8 + math.max(0, sSwing) * 20) * sansMoveBlend
sArmFront.Rotation = lerp(walkArmF, -68 + shakeJitter, sansHandReach)
sElbowFront.Rotation = lerp(walkElbowF, -18 - shakeJitter * 0.5, sansHandReach)
sans.Position = UDim2.new(sansX, -34, friskPos.Y, -92)
end
if inCutscene or isTransitioning then return end
local closest = nil
local bestDist = math.huge
for _, item in ipairs(interactables) do
local d = (friskPos - item.pos).Magnitude
if d <= item.radius and d < bestDist then
bestDist = d
closest = item
end
end
activeInteract = closest
if activeInteract and not isDialogOpen then
promptBadge.Visible = true
promptTxt.Text = activeInteract.label
else
promptBadge.Visible = false
end
if currentRoom <= 11 then
bgm.PlaybackSpeed = 1.0
else
local lateProg = math.clamp(((currentRoom - 12) + friskPos.X) / 2.9, 0, 1)
bgm.PlaybackSpeed = 1.0 - (lateProg * 0.48)
end
if currentRoom == 13 and not townThoughtDone and friskPos.X >= 0.28 then
townThoughtDone = true
task.spawn(function()
showDialog("(Where is everyone...?\nSomething isn't right here.)", nil, 0.036, false, nil, Color3.fromRGB(195, 215, 255))
end)
end
if currentRoom == 2 and not branchBroken and friskPos.X > 0.54 then
branchBroken = true
playSfx(12221967, 0.95, 0.45)
if branchMain then
branchMain.Size = UDim2.new(0, 18, 0, 36)
branchMain.Rotation = -38
end
if branchPiece1 then
branchPiece1.Visible = true
end
task.spawn(function()
showDialog("CRACK!\nSomething heavy just snapped the branch behind you...", nil, 0.025, false, 2.2)
end)
end
if currentRoom == 3 and not bridgeEncounterDone and friskPos.X >= 0.415 then
task.spawn(runBridgeCutscene)
return
end
if currentRoom == TOTAL_ROOMS and friskPos.X >= 0.88 then
task.spawn(triggerFirstPersonHorror)
return
end
if friskPos.X >= 0.96 and currentRoom < TOTAL_ROOMS then
local nextY = (currentRoom + 1 == 4 or currentRoom + 1 == 7) and 0.62 or friskPos.Y
task.spawn(function() switchRoom(currentRoom + 1, 0.05, nextY) end)
elseif friskPos.X <= 0.03 and currentRoom > 1 then
local prevY = (currentRoom - 1 == 4 or currentRoom - 1 == 7) and 0.62 or 0.62
task.spawn(function() switchRoom(currentRoom - 1, 0.93, prevY) end)
end
end)
