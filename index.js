local Players = game:GetService("Players")
local p = Players.LocalPlayer:WaitForChild("PlayerGui")
if p:FindFirstChild("GS") then p.GS:Destroy() end
local g = Instance.new("ScreenGui", p); g.Name = "GS"; g.IgnoreGuiInset = true; g.ResetOnSpawn = false
local RS, UIS = game:GetService("RunService"), game:GetService("UserInputService")

local G, S, D, K = Color3.fromRGB(30,255,50), Color3.fromRGB(12,155,25), Color3.fromRGB(8,52,14), Color3.new(0,0,0)
local W, WG, ROSE, ROSE_D = Color3.fromRGB(255,255,255), Color3.fromRGB(205,210,220), Color3.fromRGB(175,85,125), Color3.fromRGB(115,48,80)
local W_BONE, W_SHADE, W_PURP, W_PUPIL = Color3.fromRGB(108,96,124), Color3.fromRGB(68,58,82), Color3.fromRGB(130,55,175), Color3.fromRGB(175,85,220)
local UT_ORANGE, UT_YELLOW, UT_RED = Color3.fromRGB(255,130,30), Color3.fromRGB(255,255,50), Color3.fromRGB(255,30,45)
local SOUL_BLUE, BONE_BLUE, MONEY_G = Color3.fromRGB(25,115,255), Color3.fromRGB(65,195,255), Color3.fromRGB(85,220,105)

local function F(par, w, h, x, y, c, r, z, st, sc, rot, gr)
	local f = Instance.new("Frame", par)
	f.Size, f.Position, f.BackgroundColor3, f.BorderSizePixel, f.ZIndex, f.Rotation = UDim2.fromOffset(w,h), UDim2.fromOffset(x,y), c, 0, z or 2, rot or 0
	f.Active = false
	if r then Instance.new("UICorner", f).CornerRadius = UDim.new(0, r) end
	if st then local u = Instance.new("UIStroke", f); u.Thickness = st; u.Color = sc or K end
	if gr then local u = Instance.new("UIGradient", f); u.Color = ColorSequence.new(c, gr); u.Rotation = 90 end
	return f
end

local function buildBoneGraphic(par, w, h, x, y, col, z)
	local holder = F(par, w, h, x, y, col, nil, z); holder.BackgroundTransparency = 1
	if h >= w then
		local shaftW = math.max(4, w - 6)
		local capH = math.min(9, math.floor(h * 0.28))
		F(holder, shaftW, math.max(2, h - capH), (w - shaftW) / 2, capH / 2, col, 2, z)
		F(holder, w, capH, 0, 0, col, 999, z + 1)
		F(holder, w, capH, 0, h - capH, col, 999, z + 1)
	else
		local shaftH = math.max(4, h - 6)
		local capW = math.min(9, math.floor(w * 0.28))
		F(holder, math.max(2, w - capW), shaftH, capW / 2, (h - shaftH) / 2, col, 2, z)
		F(holder, capW, h, 0, 0, col, 999, z + 1)
		F(holder, capW, h, w - capW, 0, col, 999, z + 1)
	end
	return holder
end

local function buildGasterBlaster(par, w, h, x, y, accentCol, z, rot)
	local gb = F(par, w, h, x, y, K, nil, z, nil, nil, rot); gb.BackgroundTransparency = 1
	local cw, ch = w * 0.82, h * 0.64
	local cx = (w - cw) / 2
	F(gb, cw * 0.22, ch * 0.72, 0, ch * 0.35, W, 8, z, 2.5, K, -16)
	F(gb, cw * 0.22, ch * 0.72, w - cw * 0.22, ch * 0.35, W, 8, z, 2.5, K, 16)
	local jaw = F(gb, cw * 0.68, h * 0.36, (w - cw * 0.68) / 2, ch * 0.78, WG, 10, z + 1, 2.5, K)
	for i = 0, 3 do F(jaw, 4, 8, 6 + i * ((cw * 0.68 - 16) / 3), 2, K, 1, z + 2) end
	local skull = F(gb, cw, ch, cx, 0, W, 28, z + 3, 3, K)
	F(skull, cw * 0.76, ch * 0.45, cw * 0.12, ch * 0.62, W, 12, z + 3)
	local eyeL = F(skull, cw * 0.28, ch * 0.32, cw * 0.14, ch * 0.34, K, 999, z + 4)
	F(eyeL, cw * 0.12, ch * 0.14, cw * 0.08, ch * 0.09, accentCol, 999, z + 5)
	local eyeR = F(skull, cw * 0.28, ch * 0.32, cw * 0.58, ch * 0.34, K, 999, z + 4)
	F(eyeR, cw * 0.12, ch * 0.14, cw * 0.08, ch * 0.09, accentCol, 999, z + 5)
	F(skull, 7, 11, cw * 0.5 - 3.5, ch * 0.66, K, 2, z + 5)
	F(skull, 3, 14, cw * 0.32, 4, K, 1, z + 4, nil, nil, -12)
	F(skull, 3, 14, cw * 0.65, 4, K, 1, z + 4, nil, nil, 12)
	return gb, jaw
end

local root = F(g, 0, 0, 0, 0, Color3.fromRGB(8,10,14)); root.Size = UDim2.fromScale(1,1)
local bg = F(root, 0, 0, 0, 0, Color3.fromRGB(8,10,14)); bg.Size = UDim2.fromScale(1,1); bg.BackgroundTransparency = 1
for i = 1, 7 do
	local line = F(bg, 0, 1, 0, 0, G, nil, 1)
	line.Size = UDim2.new(1, 0, 0, 1); line.Position = UDim2.fromScale(0, i * 0.125); line.BackgroundTransparency = 0.88
end

local bottomGlow = F(bg, 0, 180, 0, 0, W_PURP, nil, 3, nil, nil, 0, K)
bottomGlow.Size = UDim2.new(1, 0, 0, 180); bottomGlow.Position = UDim2.new(0, 0, 1, -180); bottomGlow.BackgroundTransparency = 1

local shadowOverlay = F(bg, 0, 0, 0, 0, K, nil, 35)
shadowOverlay.Size = UDim2.fromScale(1, 1); shadowOverlay.BackgroundTransparency = 1

local snowLayer = F(bg, 0, 0, 0, 0, K, nil, 36)
snowLayer.Size = UDim2.fromScale(1, 1); snowLayer.BackgroundTransparency = 1
local snowflakes = {}

local shakeMag = 0
local function addShake(amount) shakeMag = math.max(shakeMag, amount) end

-- 1. WARNED SANS
local warnBaseX = 0.27
local warnSans = F(bg, 320, 350, 0, 0, K); warnSans.AnchorPoint = Vector2.new(.5,.5); warnSans.Position = UDim2.fromScale(warnBaseX,.30); warnSans.BackgroundTransparency = 1
local wLegs = F(warnSans, 320, 350, 0, 0, K); wLegs.BackgroundTransparency = 1
F(wLegs, 44, 54, 108, 222, K, 6, 5, 3, W_PURP); F(wLegs, 40, 54, 158, 222, K, 6, 3, 3, W_PURP)
F(wLegs, 6, 46, 113, 226, W_BONE, 2.5, 6); F(wLegs, 5, 46, 190, 226, W_BONE, 2.5, 4)
F(wLegs, 19, 24, 121, 276, W_BONE, 5, 4, 3, K, 0, W_SHADE); F(wLegs, 18, 24, 170, 276, W_BONE, 5, 2, 3, K, 0, W_SHADE)
F(wLegs, 56, 20, 94, 298, W_BONE, 10, 6, 3, W_PURP, 0, W_SHADE); F(wLegs, 52, 20, 160, 298, W_BONE, 10, 4, 3, W_PURP, 0, W_SHADE)
F(wLegs, 14, 3.5, 110, 306, K, 1.5, 7); F(wLegs, 14, 3.5, 176, 306, K, 1.5, 5)

local wBody = F(warnSans, 320, 350, 0, 0, K); wBody.BackgroundTransparency = 1
F(wBody, 116, 32, 96, 120, W_BONE, 15, 5, 3, W_PURP, 0, W_SHADE); F(wBody, 48, 16, 126, 130, K, 8, 6)
local wArmR = F(wBody, 36, 76, 188, 136, K, 16, 4, 3, W_PURP, -18); F(wArmR, 16, 44, 14, 14, W_SHADE, 8, 5)
F(wBody, 50, 86, 124, 138, W_BONE, 6, 7, 3, K, 0, W_SHADE); F(wBody, 22, 6, 136, 162, W_SHADE, 3, 8, nil, nil, -8); F(wBody, 20, 6, 138, 184, W_SHADE, 3, 8, nil, nil, 6)
F(wBody, 30, 90, 96, 138, K, 6, 8, 3, W_PURP); F(wBody, 28, 90, 172, 138, K, 6, 8, 3, W_PURP)
local wArmL = F(wBody, 40, 78, 76, 136, K, 18, 9, 3, W_PURP, 20); F(wArmL, 18, 46, 6, 14, W_SHADE, 9, 10)
F(wBody, 24, 26, 94, 192, K, 6, 11, 2.5, W_PURP); F(wBody, 20, 24, 178, 192, K, 6, 9, 2.5, W_PURP)

local wHead = F(warnSans, 148, 128, 76, 12, K, nil, 12); wHead.BackgroundTransparency = 1
F(wHead, 112, 92, 16, 3, W_PURP, 999, 11); F(wHead, 90, 62, 26, 56, W_PURP, 34, 11)
F(wHead, 105, 85, 19.5, 6.5, W_BONE, 999, 12, 0, nil, 0, W_SHADE); F(wHead, 83, 55, 29.5, 59.5, W_BONE, 30, 12, 0, nil, 0, W_SHADE); F(wHead, 96, 46, 23, 44, W_BONE, 20, 13)
local weL = F(wHead, 30, 26, 24, 37, K, 999, 15); local wPupilL = F(weL, 10, 10, 9, 8, W_PUPIL, 999, 38, 1.5, W_BONE)
local wBagL = F(wHead, 22, 8, 28, 59, K, 999, 14); F(wBagL, 24, 6, -1, -2, W_BONE, 999, 15)
local weR = F(wHead, 32, 27, 72, 36, K, 999, 15); local wPupilR = F(weR, 10, 10, 10, 8, W_PUPIL, 999, 38, 1.5, W_BONE)
local wBagR = F(wHead, 22, 8, 77, 59, K, 999, 14); F(wBagR, 24, 6, -1, -2, W_BONE, 999, 15)
F(wHead, 4, 4, 58, 60, K, 2, 16); F(wHead, 9, 5, 55.5, 63, K, 2, 16); F(wHead, 14, 6, 53, 67, K, 3, 16)
local wmBox = F(wHead, 88, 34, 20, 74, K, nil, 15); wmBox.BackgroundTransparency = 1
for x = -36, 36 do
	local t = x / 36; local curve = 1 - (t * t); local tilt = t * 3
	local topY = 5 + curve * 9 + tilt; local botY = 5 + curve * 23 + tilt; local h = math.max(3, botY - topY)
	F(wmBox, 3.2, h, 40 + x, topY, K, 1.5, 15)
	if h > 6.5 then F(wmBox, 2.2, h - 5.5, 40.5 + x, topY + 2.8, W_BONE, 1, 16) end
end
for _, t in ipairs({ -0.52, -0.2, 0.15, 0.5 }) do
	local curve = 1 - (t * t); local tilt = t * 3; local topY = 5 + curve * 9 + tilt + 2.5; local h = (curve * 14) - 5
	F(wmBox, 3, h, 40.5 + (t * 36), topY, K, 1, 17)
end

-- 2. GREEN SANS
local greenBaseX = 0.50
local greenSans = F(bg, 320, 350, 0, 0, K); greenSans.AnchorPoint = Vector2.new(.5,.5); greenSans.Position = UDim2.fromScale(greenBaseX,.30); greenSans.BackgroundTransparency = 1
local legs = F(greenSans, 320, 350, 0, 0, K); legs.BackgroundTransparency = 1
F(legs, 42, 54, 114, 222, K, 6, 4, 3.5, G); F(legs, 42, 54, 164, 222, K, 6, 4, 3.5, G)
F(legs, 5, 46, 119, 226, G, 2.5, 5); F(legs, 5, 46, 196, 226, G, 2.5, 5)
F(legs, 18, 24, 126, 276, G, 5, 3, 3.5, K, 0, S); F(legs, 18, 24, 176, 276, G, 5, 3, 3.5, K, 0, S)
F(legs, 54, 20, 100, 298, G, 10, 5, 3.5, K, 0, S); F(legs, 54, 20, 166, 298, G, 10, 5, 3.5, K, 0, S)
F(legs, 14, 4, 118, 306, K, 2, 6); F(legs, 14, 4, 188, 306, K, 2, 6)

local body = F(greenSans, 320, 350, 0, 0, K); body.BackgroundTransparency = 1
F(body, 112, 30, 104, 122, G, 15, 5, 3.5, K, 0, S); F(body, 46, 16, 137, 130, D, 8, 6)
F(body, 40, 28, 92, 132, G, 14, 7, 3.5, K); F(body, 40, 28, 188, 132, G, 14, 7, 3.5, K)
local armL = F(body, 32, 82, 77, 148, K, 11, 6, 3.5, G, 16)
local handL = F(armL, 34, 30, -14, 68, G, 13, 8, 3.5, K, -16)
F(handL, 12, 16, 22, -9, G, 6, 9, 3, K, -20); F(handL, 14, 4, 5, 13, K, 2, 9, nil, nil, 15)
local armR = F(body, 32, 82, 211, 148, K, 11, 6, 3.5, G, -16)
local handR = F(armR, 34, 30, 12, 68, G, 13, 8, 3.5, K, 16)
F(handR, 12, 16, 0, -9, G, 6, 9, 3, K, 20); F(handR, 14, 4, 15, 13, K, 2, 9, nil, nil, -15)
F(body, 48, 86, 136, 138, G, 6, 7, 3.5, K, 0, S)
F(body, 22, 6, 148, 158, D, 3, 8, nil, nil, -14); F(body, 18, 6, 150, 172, D, 3, 8, nil, nil, 18); F(body, 22, 6, 148, 186, D, 3, 8, nil, nil, -12)
F(body, 28, 88, 110, 140, K, 6, 8, 3.5, G); F(body, 28, 88, 182, 140, K, 6, 8, 3.5, G)
F(body, 14, 18, 115, 198, K, 4, 9, 2.5, G); F(body, 14, 18, 191, 198, K, 4, 9, 2.5, G)

local head = F(greenSans, 148, 128, 86, 12, K, nil, 12); head.BackgroundTransparency = 1
F(head, 116, 92, 16, 3, K, 999, 11); F(head, 94, 62, 27, 56, K, 34, 11)
F(head, 109, 85, 19.5, 6.5, G, 999, 12); F(head, 87, 55, 30.5, 59.5, G, 30, 12); F(head, 102, 46, 23, 44, G, 20, 13)
local brow = F(head, 32, 18, 28, 16, K, 999, 15, nil, nil, -12); F(brow, 30, 15, 2, 4, G, 999, 16)
local eL = F(head, 33, 25, 27.5, 35, K, 999, 15); local gPupil = F(eL, 9.5, 9.5, 13, 8, G, 999, 38)
local bagL = F(head, 25, 9, 31.5, 57, K, 999, 14); F(bagL, 27, 7, -1, -2, G, 999, 15)
local wE = F(head, 33, 24, 86, 35, K, 999, 15); F(wE, 31, 18, 2, -3, G, 999, 16); F(head, 14, 12, 83, 30, G, 999, 17)
local bagR = F(head, 24, 9, 91, 57, K, 999, 14); F(bagR, 26, 7, -1, -2, G, 999, 15)
F(head, 4, 4, 72, 60, K, 2, 16); F(head, 10, 5, 69, 63, K, 2, 16); F(head, 15, 6, 66.5, 67, K, 3, 16)
local mouthBox = F(head, 96, 34, 26, 74, K, nil, 15); mouthBox.BackgroundTransparency = 1
for x = -40, 40 do
local t = x / 40; local curve = 1 - (t * t)
local topY = 4 + curve * 10; local botY = 4 + curve * 24; local h = math.max(3, botY - topY)
F(mouthBox, 3.2, h, 46 + x, topY, K, 1.5, 15)
if h > 6.5 then F(mouthBox, 2.2, h - 5.5, 46.5 + x, topY + 2.8, G, 1, 16) end
end
for _, t in ipairs({ -0.58, -0.29, 0, 0.29, 0.58 }) do
local curve = 1 - (t * t); local topY = 4 + curve * 10 + 2.5; local h = (curve * 14) - 5
F(mouthBox, 2.8, h, 46.5 + (t * 40), topY, K, 1, 17)
end
-- 3. PROMISED SANS
local promBaseX = 0.73
local promSans = F(bg, 340, 350, 0, 0, K); promSans.AnchorPoint = Vector2.new(.5,.5); promSans.Position = UDim2.fromScale(promBaseX,.30); promSans.BackgroundTransparency = 1
local pLegs = F(promSans, 340, 350, 0, 0, K); pLegs.BackgroundTransparency = 1
F(pLegs, 46, 54, 130, 224, K, 6, 5, 3.5, W); F(pLegs, 42, 54, 184, 224, K, 6, 3, 3.5, W)
F(pLegs, 5, 46, 135, 228, W, 2, 6); F(pLegs, 4, 46, 218, 228, W, 2, 4)
F(pLegs, 18, 12, 136, 226, ROSE, 5, 7); F(pLegs, 16, 12, 204, 226, ROSE, 5, 5)
F(pLegs, 20, 24, 143, 278, W, 5, 4, 3.5, K, 0, WG); F(pLegs, 19, 24, 194, 278, W, 5, 2, 3.5, K, 0, WG)
F(pLegs, 56, 20, 120, 298, W, 10, 6, 3.5, K, 0, WG); F(pLegs, 52, 20, 190, 298, W, 10, 4, 3.5, K, 0, WG)
local pBody = F(promSans, 340, 350, 0, 0, K); pBody.BackgroundTransparency = 1
local pArmR = F(pBody, 34, 72, 220, 142, W, 12, 4, 3.5, K, -28, WG); F(pArmR, 26, 20, 4, 44, ROSE, 8, 5)
local pHandR = F(pArmR, 32, 28, 16, 58, W, 12, 5, 3.5, K, 28); F(pHandR, 11, 16, 0, -8, W, 5, 6, 3, K, 18)
F(pBody, 102, 94, 128, 134, W, 14, 7, 3.5, K, 0, WG); F(pBody, 22, 6, 176, 184, WG, 3, 8, nil, nil, 10); F(pBody, 26, 6, 176, 200, WG, 3, 8, nil, nil, -8)
for i = 0, 5 do F(pBody, 3.5, 11, 138 + i * 15, 215, K, 1, 9) end
local pArmL = F(pBody, 38, 76, 104, 142, W, 12, 10, 3.5, K, 30, WG); F(pArmL, 30, 22, 4, 46, ROSE, 8, 11)
local pHandL = F(pArmL, 36, 32, -14, 62, W, 12, 11, 3.5, K, -30); F(pHandL, 12, 18, 24, -10, W, 6, 12, 3, K, -18)
F(pBody, 106, 26, 126, 120, ROSE_D, 12, 8)
for i = 0, 4 do F(pBody, 20, 18, 132 + i * 19, 122 + math.abs(i - 2.2) * 2, W, 8, 10, 3, K) end
local pHead = F(promSans, 148, 128, 104, 10, K, nil, 12); pHead.BackgroundTransparency = 1
F(pHead, 110, 92, 20, 3, K, 999, 11); F(pHead, 90, 62, 32, 56, K, 34, 11)
F(pHead, 103, 85, 23.5, 6.5, W, 999, 12); F(pHead, 83, 55, 35.5, 59.5, W, 30, 12); F(pHead, 96, 46, 29, 44, W, 20, 13)
F(pHead, 8, 28, 86, 28, ROSE, 4, 14, nil, nil, -8); F(pHead, 5, 18, 86, 18, ROSE_D, 3, 14, nil, nil, 12)
local peL = F(pHead, 33, 20, 44, 41, K, 10, 15); F(pHead, 35, 9, 43, 35, W, 4, 16); local pPupil = F(peL, 7, 7, 15, 7, W, 999, 38)
F(pHead, 31, 27, 94, 36, K, 999, 15)
F(pHead, 4, 4, 85, 60, K, 2, 16); F(pHead, 9, 5, 83, 63, K, 2, 16); F(pHead, 14, 6, 80.5, 67, K, 3, 16)
local pmBox = F(pHead, 88, 34, 38, 74, K, nil, 15); pmBox.BackgroundTransparency = 1
for x = -34, 34 do
local t = x / 34; local curve = 1 - (t * t); local tilt = -t * 4
local topY = 4 + curve * 9 + tilt; local botY = 4 + curve * 23 + tilt; local h = math.max(3, botY - topY)
F(pmBox, 3.2, h, 46 + x, topY, K, 1.5, 15)
if h > 6.5 then F(pmBox, 2.2, h - 5.5, 46.5 + x, topY + 2.8, W, 1, 16) end
end
for _, t in ipairs({ -0.52, -0.2, 0.15, 0.5 }) do
local curve = 1 - (t * t); local tilt = -t * 4; local topY = 4 + curve * 9 + tilt + 2.5; local h = (curve * 14) - 5
F(pmBox, 3, h, 46.5 + (t * 34), topY, K, 1, 17)
end
-- 4. BATTLE HUD
local uiHolder = F(bg, 680, 265, 0, 0, K, nil, 40)
uiHolder.AnchorPoint = Vector2.new(0.5, 1); uiHolder.Position = UDim2.new(0.5, 0, 1, -55); uiHolder.BackgroundTransparency = 1
local battleOuter = F(uiHolder, 660, 154, 10, 0, K, 4, 41, 4, W)
battleOuter.AnchorPoint = Vector2.new(0.5, 1); battleOuter.Position = UDim2.fromOffset(340, 154)
local battleInner = F(battleOuter, 650, 144, 5, 5, Color3.fromRGB(6, 8, 12), 2, 42, 1.5, G)
battleInner.ClipsDescendants = true
local dialogTxt = Instance.new("TextLabel", battleInner)
dialogTxt.Size = UDim2.fromOffset(610, 116); dialogTxt.Position = UDim2.fromOffset(22, 14)
dialogTxt.BackgroundTransparency = 1; dialogTxt.TextColor3 = W; dialogTxt.Font = Enum.Font.Code
dialogTxt.TextSize = 21; dialogTxt.TextXAlignment = Enum.TextXAlignment.Left; dialogTxt.TextYAlignment = Enum.TextYAlignment.Top
dialogTxt.TextWrapped = true; dialogTxt.ZIndex = 45; dialogTxt.Text = ""
local typingId = 0
local function sayText(str)
typingId += 1; local cur = typingId; dialogTxt.Text = ""
task.spawn(function()
for i = 1, #str do
if typingId ~= cur or not dialogTxt.Parent then return end
dialogTxt.Text = str:sub(1, i); task.wait(0.015)
end
end)
end
local subMenu = F(battleInner, 620, 124, 15, 10, K, nil, 80); subMenu.BackgroundTransparency = 1; subMenu.Visible = false
local attackLayer = F(battleInner, 650, 144, 0, 0, K, nil, 55); attackLayer.BackgroundTransparency = 1; attackLayer.Visible = false
local playerSoul = F(attackLayer, 16, 16, 110, 110, K, nil, 65); playerSoul.BackgroundTransparency = 1
local soulParts = {
F(playerSoul, 7, 7, 1, 1, UT_RED, 999, 66), F(playerSoul, 7, 7, 8, 1, UT_RED, 999, 66),
F(playerSoul, 12, 7, 2, 4, UT_RED, 2, 66), F(playerSoul, 8, 5, 4, 9, UT_RED, 1, 66), F(playerSoul, 4, 3, 6, 12, UT_RED, 1, 66)
}
local function setSoulColor(col)
for _, pt in ipairs(soulParts) do pt.BackgroundColor3 = col end
end
local hpVal, krVal, maxHp = 84, 0, 84
local invuln = 0
local statusRow = F(uiHolder, 660, 34, 10, 162, K, nil, 41); statusRow.BackgroundTransparency = 1
local function makeStatLabel(txt, x, w, col, size)
local l = Instance.new("TextLabel", statusRow)
l.Size = UDim2.fromOffset(w, 30); l.Position = UDim2.fromOffset(x, 2)
l.BackgroundTransparency = 1; l.TextColor3 = col; l.Font = Enum.Font.Code
l.TextSize = size or 20; l.TextXAlignment = Enum.TextXAlignment.Left; l.Text = txt; l.ZIndex = 43
return l
end
makeStatLabel(Players.LocalPlayer.Name:upper():sub(1, 10), 4, 155, W, 20)
makeStatLabel("LV 17", 168, 75, W, 20)
makeStatLabel("HP", 256, 36, UT_YELLOW, 18)
local hpBack = F(statusRow, 130, 22, 294, 6, UT_RED, 2, 43, 2, K)
local hpFill = F(hpBack, 130, 22, 0, 0, UT_YELLOW, 2, 44)
local krFill = F(hpBack, 0, 22, 130, 0, W_PUPIL, 2, 45)
makeStatLabel("KR", 434, 34, W_PUPIL, 18)
local hpText = makeStatLabel("84 / 84", 476, 140, W, 20)
local function updateHp(newHp, addKr)
hpVal = math.clamp(math.round(newHp), 1, maxHp)
if addKr then krVal = math.clamp(krVal + addKr, 0, hpVal - 1) end
krVal = math.min(krVal, hpVal - 1)
local yellowW = math.round(130 * ((hpVal - krVal) / maxHp))
local krW = math.round(130 * (krVal / maxHp))
hpFill.Size = UDim2.fromOffset(yellowW, 22)
krFill.Size = UDim2.fromOffset(krW, 22)
krFill.Position = UDim2.fromOffset(yellowW, 0)
hpText.TextColor3 = (krVal > 0) and W_PUPIL or W
hpText.Text = string.format("%d / %d", hpVal, maxHp)
end
local soulIcon = Instance.new("Frame", uiHolder); soulIcon.Size = UDim2.fromOffset(18, 18); soulIcon.BackgroundTransparency = 1; soulIcon.ZIndex = 95
F(soulIcon, 7, 7, 2, 2, UT_RED, 999, 96); F(soulIcon, 7, 7, 9, 2, UT_RED, 999, 96)
F(soulIcon, 12, 8, 3, 5, UT_RED, 2, 96); F(soulIcon, 8, 6, 5, 10, UT_RED, 1, 96); F(soulIcon, 4, 4, 7, 13, UT_RED, 1, 96)

local alive = true
local inAttack = false
local busyTurn = false
local activeAttacker = 0
local turnCount = 0
local bullets = {}
local menuHazards = {}
local arenaW, arenaH = 660, 154
local soulX, soulY = 105, 105
local soulMode = "RED"
local gravDir = Vector2.new(0, 1)
local soulVel = Vector2.new(0, 0)
local isGrounded = false
local defCount = { 0, 0, 0 }

local function clearBullets()
	for _, b in ipairs(bullets) do if b.obj and b.obj.Parent then b.obj:Destroy() end end
	table.clear(bullets)
end

local function clearMenuHazards()
	for _, h in ipairs(menuHazards) do if h.obj and h.obj.Parent then h.obj:Destroy() end end
	table.clear(menuHazards)
end

local function spawnBullet(x, y, w, h, vx, vy, col, kind, dmg, life, isWarn)
	if not alive then return nil end
	local obj
	if kind == "BONE" then
		obj = buildBoneGraphic(attackLayer, w, h, x, y, col, isWarn and 56 or 60)
	elseif kind == "MINE" then
		obj = F(attackLayer, w, h, x, y, G, 999, 60, 2, UT_YELLOW)
		F(obj, w * 0.45, h * 0.45, w * 0.27, h * 0.27, UT_RED, 999, 61)
	elseif kind == "MONEY" then
		obj = F(attackLayer, w, h, x, y, MONEY_G, 3, 60, 1.5, K, math.random(-25, 25))
		local lbl = Instance.new("TextLabel", obj); lbl.Size = UDim2.fromScale(1,1); lbl.BackgroundTransparency = 1
		lbl.TextColor3 = K; lbl.Font = Enum.Font.Code; lbl.TextSize = 11; lbl.Text = "$"; lbl.ZIndex = 61
	elseif kind == "CAUTION" then
		obj = F(attackLayer, w, h, x, y, UT_YELLOW, 2, isWarn and 56 or 60, 2, K)
		for s = 0, math.floor(math.max(w, h) / 22) do
			if w >= h then F(obj, 10, h, s * 22, 0, K, 0, 61)
			else F(obj, w, 10, 0, s * 22, K, 0, 61) end
		end
	else
		obj = F(attackLayer, w, h, x, y, col, (kind == "ORB") and 999 or 2, isWarn and 56 or 60)
	end
	if isWarn then
		obj.BackgroundTransparency = 0.55
		Instance.new("UIStroke", obj).Color = col
	end
	local b = {
		obj = obj, x = x, y = y, w = w, h = h,
		vx = vx, vy = vy, dmg = dmg or 5, life = life or 6,
		warn = isWarn, blue = (col == BONE_BLUE), kind = kind
	}
	table.insert(bullets, b)
	return b
end

local function fireBlasterInArena(bx, by, beamX, beamY, beamW, beamH, accentCol, rot)
	if not alive then return end
	local gb, jaw = buildGasterBlaster(attackLayer, 56, 62, bx, by, accentCol, 62, rot)
	task.spawn(function()
		task.wait(0.36)
		if not alive or not inAttack then if gb then gb:Destroy() end return end
		jaw.Position = UDim2.new(jaw.Position.X.Scale, jaw.Position.X.Offset, jaw.Position.Y.Scale, jaw.Position.Y.Offset + 9)
		addShake(6)
		local beam = spawnBullet(beamX, beamY, beamW, beamH, 0, 0, W, "BEAM", 8, 0.34, false)
		if beam then
			local stroke = Instance.new("UIStroke", beam.obj); stroke.Color = accentCol; stroke.Thickness = 3
		end
		task.wait(0.36)
		if gb then gb:Destroy() end
	end)
end

local function setSoulGravity(mode, dir)
	soulMode = mode
	gravDir = dir or Vector2.new(0, 1)
	soulVel = Vector2.new(0, 0)
	isGrounded = false
	setSoulColor(mode == "BLUE" and SOUL_BLUE or UT_RED)
end

local function spawnMenuHazard(btnIdx)
	if not alive or inAttack or busyTurn then return end
	local bx = 10 + (btnIdx - 1) * 169
	local warnBox = F(uiHolder, 152, 54, bx, 204, UT_YELLOW, 3, 85, 2, K)
	warnBox.BackgroundTransparency = 0.55
	local wLbl = Instance.new("TextLabel", warnBox); wLbl.Size = UDim2.fromScale(1,1); wLbl.BackgroundTransparency = 1
	wLbl.TextColor3 = UT_YELLOW; wLbl.Font = Enum.Font.Code; wLbl.TextSize = 16; wLbl.Text = "[!] WARNING"; wLbl.ZIndex = 86

	task.spawn(function()
		task.wait(0.65)
		if warnBox then warnBox:Destroy() end
		if not alive or inAttack or busyTurn then return end
		local spike = buildBoneGraphic(uiHolder, 140, 26, bx + 6, 218, W_PUPIL, 88)
		table.insert(menuHazards, { obj = spike, btnIdx = btnIdx, life = 0.55 })
	end)
end

local function playBossDefenseAnim(who, isCrit)
	defCount[who] += 1
	local variant = ((defCount[who] + who) % 4) + 1
	local targetHolder = (who == 1) and warnSans or ((who == 2) and greenSans or promSans)
	local accentCol = (who == 1) and W_PUPIL or ((who == 2) and G or ROSE)

	local fxLayer = F(bg, 360, 360, 0, 0, K, nil, 150)
	fxLayer.AnchorPoint = Vector2.new(0.5, 0.5)
	fxLayer.Position = targetHolder.Position
	fxLayer.BackgroundTransparency = 1

	local slash = F(fxLayer, 14, 10, 80, 70, isCrit and UT_YELLOW or UT_RED, 4, 160, 2, W, 38)
	task.spawn(function()
		for i = 1, 10 do
			if not alive then break end
			slash.Size = UDim2.fromOffset(14 + i * 18, 8)
			slash.Position = UDim2.fromOffset(75 + i * 9, 65 + i * 13)
			task.wait(0.014)
		end
		task.wait(0.14)
		for i = 1, 8 do
			if not alive then break end
			slash.BackgroundTransparency = i * 0.12
			task.wait(0.018)
		end
		if slash then slash:Destroy() end
	end)

	task.wait(0.11)
	addShake(isCrit and 12 or 7)

	local flash = F(fxLayer, 150, 150, 105, 95, W, 999, 155); flash.BackgroundTransparency = 0.5
	task.delay(0.09, function() if flash then flash:Destroy() end end)

	local dodgeDesc = "* MISS!"

	if variant == 1 then
		local origPos = targetHolder.Position
		if who == 2 then gPupil.BackgroundColor3 = W end
		targetHolder.Position = UDim2.new(origPos.X.Scale + 0.06, 0, origPos.Y.Scale, 0)
		task.delay(0.85, function()
			if alive then
				targetHolder.Position = origPos
				if who == 2 then gPupil.BackgroundColor3 = G end
			end
		end)
		dodgeDesc = (who == 2) and "* White Eyes flash! Green Sans dodged effortlessly!" or "* Swift sidestep! Your slash missed!"
	elseif variant == 2 then
		local ghost = F(fxLayer, 120, 220, 120, 60, accentCol, 24, 152); ghost.BackgroundTransparency = 0.35
		local origPos = targetHolder.Position
		targetHolder.Visible = false
		task.wait(0.07)
		targetHolder.Position = UDim2.new(origPos.X.Scale - 0.07, 0, origPos.Y.Scale - 0.02, 0)
		targetHolder.Visible = true
		task.spawn(function()
			for i = 1, 10 do
				if not alive then break end
				ghost.BackgroundTransparency = 0.35 + i * 0.065
				task.wait(0.022)
			end
			if ghost then ghost:Destroy() end
		end)
		task.delay(0.85, function() if alive then targetHolder.Position = origPos end end)
		dodgeDesc = "* Portal short-cut! Teleported out of range!"
	elseif variant == 3 then
		if who == 2 then
			local statue = F(fxLayer, 126, 230, 97, 55, WG, 26, 165, 4, K)
			statue.BackgroundTransparency = 0.25
			local sLbl = Instance.new("TextLabel", statue); sLbl.Size = UDim2.fromScale(1,1); sLbl.BackgroundTransparency = 1
			sLbl.TextColor3 = K; sLbl.Font = Enum.Font.Code; sLbl.TextSize = 18; sLbl.Text = "[STATUE]"; sLbl.ZIndex = 166
			task.delay(0.8, function() if statue then statue:Destroy() end end)
			dodgeDesc = "* Materialism! Turned into solid stone and negated the hit!"
		else
			local bones = {}
			for i = 1, 3 do
				local bx = 112 + (i - 1) * 44
				local b = buildBoneGraphic(fxLayer, 26, 185, bx, 290, accentCol, 165)
				b.Rotation = (i - 2) * 7
				table.insert(bones, b)
			end
			task.spawn(function()
				for step = 1, 8 do
					if not alive then break end
					for idx, b in ipairs(bones) do b.Position = UDim2.fromOffset(112 + (idx - 1) * 44, 290 - step * 24) end
					task.wait(0.015)
				end
				task.wait(0.55)
				for step = 1, 8 do
					if not alive then break end
					for idx, b in ipairs(bones) do b.Position = UDim2.fromOffset(112 + (idx - 1) * 44, 98 + step * 24) end
					task.wait(0.016)
				end
				for _, b in ipairs(bones) do if b then b:Destroy() end end
			end)
			dodgeDesc = "* Rising bone barrier blocked your attack!"
		end
	else
		local gb, jaw = buildGasterBlaster(fxLayer, 165, 220, 95, 35, accentCol, 168, 0)
		task.spawn(function()
			task.wait(0.18)
			if alive and jaw then jaw.Position = UDim2.new(jaw.Position.X.Scale, jaw.Position.X.Offset, jaw.Position.Y.Scale, jaw.Position.Y.Offset + 14) end
			task.wait(0.65)
			if gb then gb:Destroy() end
		end)
		dodgeDesc = "* Giant Gaster Blaster intercepted the strike!"
	end

	local missLbl = Instance.new("TextLabel", fxLayer)
	missLbl.Size = UDim2.fromOffset(160, 44); missLbl.Position = UDim2.fromOffset(100, 35)
	missLbl.BackgroundTransparency = 1; missLbl.TextColor3 = W; missLbl.TextStrokeTransparency = 0
	missLbl.Font = Enum.Font.Code; missLbl.TextSize = 32; missLbl.Text = "MISS"; missLbl.ZIndex = 180
	task.spawn(function()
		for i = 1, 22 do
			if not alive then break end
			missLbl.Position = UDim2.fromOffset(100, 35 - math.sin(i * 0.14) * 26)
			if i > 14 then missLbl.TextTransparency = (i - 14) * 0.12 end
			task.wait(0.025)
		end
		if fxLayer then fxLayer:Destroy() end
	end)

	return dodgeDesc
end

local function toggleBattleAtmosphere(active)
	if active then
		bottomGlow.BackgroundTransparency = 0.25
		shadowOverlay.BackgroundTransparency = 0.58
	else
		bottomGlow.BackgroundTransparency = 1
		shadowOverlay.BackgroundTransparency = 1
		battleOuter.Rotation = 0
		for _, sf in ipairs(snowflakes) do if sf.obj then sf.obj:Destroy() end end
		table.clear(snowflakes)
	end
end

local attackModules = {
	{
		owner = 1,
		tags = { "arena_warp", "zone" },
		run = function()
			local tilt = (math.random(0, 1) == 0) and 4 or -4
			for i = 1, 4 do
				if not alive or not inAttack then break end
				battleOuter.Rotation = (i % 2 == 0) and tilt or -tilt
				local horiz = (math.random(0, 1) == 0)
				if horiz then
					local ty = math.random(0, 1) == 0 and 0 or 148
					spawnBullet(0, ty, 230, 52, 0, 0, UT_YELLOW, "CAUTION", 0, 0.48, true)
					task.wait(0.5)
					if alive and inAttack then addShake(4); spawnBullet(0, ty, 230, 52, 0, 0, UT_YELLOW, "CAUTION", 7, 0.32, false) end
				else
					local tx = math.random(0, 1) == 0 and 0 or 178
					spawnBullet(tx, 0, 52, 200, 0, 0, UT_YELLOW, "CAUTION", 0, 0.48, true)
					task.wait(0.5)
if alive and inAttack then addShake(4); spawnBullet(tx, 0, 52, 200, 0, 0, UT_YELLOW, "CAUTION", 7, 0.32, false) end
end
task.wait(0.85)
end
end
},
{
owner = 1,
tags = { "gravity" },
run = function()
local allDirs = { Vector2.new(0, 1), Vector2.new(0, -1), Vector2.new(-1, 0), Vector2.new(1, 0) }
setSoulGravity("BLUE", allDirs[math.random(1, #allDirs)])
task.wait(2.6)
if alive and inAttack and math.random(1, 2) == 1 then
setSoulGravity("BLUE", allDirs[math.random(1, #allDirs)])
addShake(4)
end
end
},
{
owner = 1,
tags = { "strings" },
run = function()
for i = 1, 5 do
if not alive or not inAttack then break end
if math.random(0, 1) == 0 then
local sy = math.random(18, 178)
spawnBullet(0, sy, 230, 4, 0, 0, UT_RED, "RECT", 0, 0.42, true)
task.wait(0.45)
if alive and inAttack then spawnBullet(0, sy, 230, 5, 0, 0, UT_RED, "RECT", 6, 0.35, false) end
else
local sx = math.random(18, 208)
spawnBullet(sx, 0, 4, 200, 0, 0, UT_RED, "RECT", 0, 0.42, true)
task.wait(0.45)
if alive and inAttack then spawnBullet(sx, 0, 5, 200, 0, 0, UT_RED, "RECT", 6, 0.35, false) end
end
task.wait(0.65)
end
end
},
{
owner = 1,
tags = { "bones_horiz" },
run = function()
local dir = (math.random(0, 1) == 0) and -1 or 1
local startX = (dir == -1) and 235 or -20
for i = 1, 6 do
if not alive or not inAttack then break end
local gap = math.random(35, 110)
spawnBullet(startX, 0, 16, gap, dir * 130, 0, W_PUPIL, "BONE", 6, 2.5)
spawnBullet(startX, gap + 66, 16, 140, dir * 130, 0, W_PUPIL, "BONE", 6, 2.5)
task.wait(0.88)
end
end
},
{
owner = 2,
tags = { "projectiles" },
run = function()
local count = math.random(10, 15)
for i = 1, count do
if not alive or not inAttack then break end
local side = math.random(1, 3)
if side == 1 then
spawnBullet(-15, math.random(15, 180), 14, 5, math.random(165, 205), math.random(-25, 25), UT_YELLOW, "RECT", 5, 2.0)
elseif side == 2 then
spawnBullet(235, math.random(15, 180), 14, 5, -math.random(165, 205), math.random(-25, 25), UT_YELLOW, "RECT", 5, 2.0)
else
spawnBullet(math.random(15, 210), -15, 5, 14, math.random(-25, 25), math.random(165, 205), UT_YELLOW, "RECT", 5, 2.0)
end
task.wait(0.36)
end
end
},
{
owner = 2,
tags = { "zone" },
run = function()
for d = 1, 3 do
if not alive or not inAttack then break end
local dx = math.random(25, 185)
spawnBullet(dx - 16, 4, 38, 16, 0, 0, G, "RECT", 0, 0.72, true)
spawnBullet(dx, 20, 10, 180, 0, 0, UT_RED, "RECT", 0, 0.48, true)
task.wait(0.5)
if alive and inAttack then
addShake(5)
spawnBullet(dx - 8, 20, 26, 180, 0, 0, G, "BEAM", 8, 0.3, false)
end
task.wait(1.25)
end
end
},
{
owner = 2,
tags = { "scatter" },
run = function()
for i = 1, 5 do
if not alive or not inAttack then break end
spawnBullet(math.random(22, 195), math.random(22, 175), 16, 16, 0, 0, G, "MINE", 6, 1.8, false)
for m = 1, 2 do
spawnBullet(math.random(10, 205), -20, 16, 22, math.random(-40, 40), math.random(115, 150), MONEY_G, "MONEY", 5, 2.2, false)
end
task.wait(1.05)
end
end
},
{
owner = 2,
tags = { "bones_horiz", "blue_bone" },
run = function()
for i = 1, 5 do
if not alive or not inAttack then break end
if i % 2 == 0 then
spawnBullet(235, 4, 16, 192, -135, 0, BONE_BLUE, "BONE", 6, 2.4)
else
local wy = math.random(25, 165)
spawnBullet(0, wy, 230, 8, 0, 0, G, "RECT", 6, 0.42, false)
end
task.wait(1.0)
end
end
},
{
owner = 3,
tags = { "blaster_v" },
run = function()
for i = 1, 4 do
if not alive or not inAttack then break end
local bx = math.random(18, 165)
fireBlasterInArena(bx, 2, bx + 11, 56, 28, 145, ROSE, 0)
task.wait(1.3)
end
end
},
{
owner = 3,
tags = { "blaster_h" },
run = function()
for i = 1, 4 do
if not alive or not inAttack then break end
local by = math.random(16, 130)
if math.random(0, 1) == 0 then
fireBlasterInArena(4, by, 56, by + 16, 175, 26, W, -90)
else
fireBlasterInArena(172, by, 0, by + 16, 175, 26, ROSE, 90)
end
task.wait(1.3)
end
end
},
{
owner = 3,
tags = { "bones_horiz" },
run = function()
for i = 1, 7 do
if not alive or not inAttack then break end
local fromLeft = (math.random(0, 1) == 0)
local sx = fromLeft and -20 or 235
local vx = fromLeft and 140 or -140
local top = (math.random(0, 1) == 0)
spawnBullet(sx, top and 0 or 148, 16, 52, vx, 0, W, "BONE", 6, 2.4)
task.wait(0.75)
end
end
},
{
owner = 3,
tags = { "rings" },
run = function()
for wave = 1, 3 do
if not alive or not inAttack then break end
local skip = math.random(0, 7)
for k = 0, 7 do
if k ~= skip then
local a = (k / 8) * math.pi * 2 + wave * 0.45
spawnBullet(103, 92, 11, 11, math.cos(a) * 95, math.sin(a) * 95, (k % 2 == 0) and ROSE or W, "ORB", 6, 2.5)
end
end
task.wait(1.65)
end
end
},
}
local function pickRandomCombo()
local pool = {}
for i = 1, #attackModules do pool[i] = attackModules[i] end
for i = #pool, 2, -1 do
local j = math.random(1, i)
pool[i], pool[j] = pool[j], pool[i]
end
local chosen = {}
local usedTags = {}
local targetCount = math.random(2, 3)
for _, mod in ipairs(pool) do
local conflict = false
for _, tag in ipairs(mod.tags) do
if usedTags[tag] then conflict = true; break end
end
if not conflict then
table.insert(chosen, mod)
for _, tag in ipairs(mod.tags) do usedTags[tag] = true end
if #chosen >= targetCount then break end
end
end
return chosen
end
local function runDynamicCombo()
if not alive then return end
inAttack = true
subMenu.Visible = false; dialogTxt.Visible = false; soulIcon.Visible = false; clearMenuHazards()
attackLayer.Visible = true; clearBullets()
toggleBattleAtmosphere(true)
arenaW, arenaH = 240, 210
battleOuter.Size = UDim2.fromOffset(arenaW, arenaH)
battleInner.Size = UDim2.fromOffset(arenaW - 10, arenaH - 10)
attackLayer.Size = UDim2.fromOffset(arenaW - 10, arenaH - 10)
soulX, soulY = (arenaW - 26) / 2, (arenaH - 26) / 2
playerSoul.Position = UDim2.fromOffset(soulX, soulY)
setSoulGravity("RED")
local combo = pickRandomCombo()
activeAttacker = combo and combo.owner or 1
local duration = 5.8
for idx, mod in ipairs(combo) do
task.spawn(function()
if idx > 1 then task.wait(math.random(35, 95) / 100) end
if alive and inAttack then mod.run() end
end)
end
task.spawn(function()
local t0 = os.clock()
while alive and inAttack and (os.clock() - t0 < duration) do task.wait(0.05) end
if alive and inAttack then
inAttack = false; activeAttacker = 0; busyTurn = false; clearBullets()
setSoulGravity("RED")
toggleBattleAtmosphere(false)
attackLayer.Visible = false; soulIcon.Visible = true
arenaW, arenaH = 660, 154
battleOuter.Size = UDim2.fromOffset(arenaW, arenaH)
battleInner.Size = UDim2.fromOffset(arenaW - 10, arenaH - 10)
dialogTxt.Visible = true
sayText("* The blizzard stops. Watch out for menu traps!")
task.delay(0.7, function()
if alive and not inAttack and not busyTurn then
spawnMenuHazard(math.random(1, 4))
end
end)
end
end)
end
local function triggerEnemyTurn()
turnCount += 1
runDynamicCombo()
end
local function startFightBar(who)
if not alive or inAttack then return end
busyTurn = true
clearMenuHazards()
for _, ch in ipairs(subMenu:GetChildren()) do ch:Destroy() end
subMenu.Visible = false
dialogTxt.Visible = false
soulIcon.Visible = false
clearBullets()
arenaW, arenaH = 660, 154
battleOuter.Size = UDim2.fromOffset(arenaW, arenaH)
battleInner.Size = UDim2.fromOffset(arenaW - 10, arenaH - 10)
attackLayer.Size = UDim2.fromOffset(arenaW - 10, arenaH - 10)
attackLayer.Visible = true
playerSoul.Visible = false
local targetBg = F(attackLayer, 610, 114, 20, 15, Color3.fromRGB(14, 18, 26), 6, 58, 2, G)
local centerZone = F(targetBg, 36, 106, 287, 4, UT_YELLOW, 3, 59); centerZone.BackgroundTransparency = 0.45
local bar = F(targetBg, 10, 114, 0, 0, W, 2, 62, 2, K)
local clicked = false
local barX = 0
local barConn, hitConn
local function finishSlash(isCrit)
if clicked then return end
clicked = true
if barConn then barConn:Disconnect() end
if hitConn then hitConn:Disconnect() end
if targetBg and targetBg.Parent then targetBg:Destroy() end
if not alive then return end
attackLayer.Visible = false
playerSoul.Visible = true
dialogTxt.Visible = true
task.spawn(function()
local msg = playBossDefenseAnim(who, isCrit)
sayText(msg)
task.wait(1.65)
if alive and not inAttack then
triggerEnemyTurn()
else
busyTurn = false
end
end)
end
barConn = RS.RenderStepped:Connect(function(dt)
if not alive then if barConn then barConn:Disconnect() end return end
barX += 520 * dt
if bar and bar.Parent then
bar.Position = UDim2.fromOffset(barX, 0)
end
if barX >= 600 then
finishSlash(false)
end
end)
task.defer(function()
if clicked or not alive then return end
hitConn = UIS.InputBegan:Connect(function(inp, gp)
if gp or clicked or not alive then return end
if inp.KeyCode == Enum.KeyCode.Z or inp.KeyCode == Enum.KeyCode.Return or inp.UserInputType == Enum.UserInputType.MouseButton1 then
finishSlash(math.abs(barX - 300) < 25)
end
end)
end)
end
local inventory = {
{ name = "Butterscotch Pie", heal = 84, desc = "* You ate the Butterscotch Pie. HP maxed out!" },
{ name = "Instant Noodles",  heal = 90, desc = "* They're better dry. Recovered all HP!" },
{ name = "Face Steak",       heal = 60, desc = "* You ate the Face Steak. Recovered 60 HP!" },
{ name = "Snowman Piece",    heal = 45, desc = "* You ate the Snowman Piece. Recovered 45 HP!" },
{ name = "Legendary Hero",   heal = 40, desc = "* You ate the Legendary Hero. Recovered 40 HP!" },
{ name = "Glamburger",       heal = 27, desc = "* You ate the Glamburger. Recovered 27 HP!" },
{ name = "Starfait",         heal = 14, desc = "* You ate the Starfait. Recovered 14 HP!" },
{ name = "Bisicle",          heal = 11, desc = "* You ate one half of the Bisicle. Recovered 11 HP!", nextName = "Unisicle" },
}
local sansActs = {
{
name = "Warned Sans",
acts = {
{ title = "Check",     msg = "* WARNED SANS — ATK 1  DEF 1\n* Corrupts the UI, lays caution tape, and warps gravity." },
{ title = "Foresight", msg = "* You tried to predict his next move... he already rewrote the script." },
{ title = "Whisper",   msg = "* You whispered a warning. Red strings flickered behind his back." },
}
},
{
name = "Green Sans",
acts = {
{ title = "Check",      msg = "* GREEN SANS — ATK 1  DEF 1\n* Armed with a 36-round pistol, drone strikes, mines, and White Eyes." },
{ title = "Matador",    msg = "* You waved your soul like a matador! Green Sans laughed and winked." },
{ title = "Guitar Jam", msg = "* You air-guitared back at him. He respected the rhythm!" },
}
},
{
name = "Promised Sans",
acts = {
{ title = "Check",     msg = "* PROMISED SANS — ATK 1  DEF 1\n* Commands snowstorms, heavy Gaster Blasters, and shadows." },
{ title = "Reason",    msg = "* You tried to remind him of the promise... only silence answered." },
{ title = "Reach Out", msg = "* You reached out to Promised Sans. His single eye socket darkened." },
}
}
}
local actionData = { "FIGHT", "ACT", "ITEM", "MERCY" }
local actionBtns, selectedIdx = {}, 1
local subOptions, subSelected = {}, 1
local function highlightBtn(idx)
selectedIdx = idx
for i, item in ipairs(actionBtns) do
local active = (i == idx) and not busyTurn and not inAttack
local col = active and UT_YELLOW or UT_ORANGE
item.stroke.Color = col; item.innerStroke.Color = col; item.label.TextColor3 = col
item.btn.BackgroundColor3 = active and Color3.fromRGB(28, 24, 10) or Color3.fromRGB(10, 10, 12)
if (i == idx) and not subMenu.Visible and not inAttack and not busyTurn then
soulIcon.Visible = true
soulIcon.Position = UDim2.fromOffset(item.btn.Position.X.Offset + 16, item.btn.Position.Y.Offset + 18)
end
end
end
local function selectSubOption(idx)
if #subOptions == 0 then return end
subSelected = math.clamp(idx, 1, #subOptions)
for i, opt in ipairs(subOptions) do
local active = (i == subSelected)
opt.btn.TextColor3 = active and UT_YELLOW or W
if active then
soulIcon.Visible = true
soulIcon.Position = UDim2.fromOffset(28 + opt.x, 18 + opt.y + 7)
end
end
end
local function clearSubMenu()
for _, ch in ipairs(subMenu:GetChildren()) do ch:Destroy() end
table.clear(subOptions)
subMenu.Visible = false
dialogTxt.Visible = true
highlightBtn(selectedIdx)
end
local function makeSubOption(text, x, y, onClick)
local b = Instance.new("TextButton", subMenu)
b.Size = UDim2.fromOffset(295, 32); b.Position = UDim2.fromOffset(x, y)
b.BackgroundTransparency = 1; b.TextColor3 = W; b.Font = Enum.Font.Code
b.TextSize = 19; b.TextXAlignment = Enum.TextXAlignment.Left
b.Text = "   * " .. text; b.ZIndex = 82; b.Active = true
local idx = #subOptions + 1
table.insert(subOptions, { btn = b, x = x, y = y, onClick = onClick })
b.MouseEnter:Connect(function() selectSubOption(idx) end)
b.MouseButton1Click:Connect(function()
if not alive or inAttack then return end
busyTurn = false
onClick()
end)
return b
end
local function executeActionTurn(msg)
busyTurn = true
clearMenuHazards()
clearSubMenu()
soulIcon.Visible = false
sayText(msg)
task.delay(1.85, function()
if alive and not inAttack then triggerEnemyTurn() end
end)
end
local function openActTarget(targetIdx)
clearSubMenu(); dialogTxt.Visible = false; subMenu.Visible = true
local data = sansActs[targetIdx]
for i, act in ipairs(data.acts) do
local x = (i % 2 == 1) and 14 or 315
local y = (i <= 2) and 12 or 52
makeSubOption(act.title, x, y, function()
executeActionTurn(act.msg)
end)
end
selectSubOption(1)
end
local function openItemPage(page)
clearSubMenu(); dialogTxt.Visible = false; subMenu.Visible = true
local startIdx = (page - 1) * 4 + 1
local slot = 0
for i = startIdx, math.min(startIdx + 3, #inventory) do
local item = inventory[i]
if item then
slot += 1
local x = (slot % 2 == 1) and 14 or 315
local y = (slot <= 2) and 8 or 44
makeSubOption(item.name, x, y, function()
krVal = 0
updateHp(hpVal + item.heal)
local msg = item.desc
if item.nextName then
item.name = item.nextName
item.nextName = nil
item.desc = "* You ate the Unisicle. Recovered 11 HP!"
else
table.remove(inventory, i)
end
executeActionTurn(msg)
end)
end
end
if #inventory > 4 then
local nextPg = (page == 1) and 2 or 1
makeSubOption("PAGE " .. nextPg, 315, 84, function() openItemPage(nextPg) end)
end
if #inventory == 0 then
makeSubOption("(Inventory is empty)", 14, 12, function() clearSubMenu(); sayText("* Your inventory is empty.") end)
end
selectSubOption(1)
end
local function openActionMenu(idx)
if not alive or inAttack then return end
busyTurn = false
clearSubMenu(); dialogTxt.Visible = false; subMenu.Visible = true
if idx == 1 then
makeSubOption("Warned Sans", 14, 10, function() startFightBar(1) end)
makeSubOption("Green Sans", 315, 10, function() startFightBar(2) end)
makeSubOption("Promised Sans", 14, 50, function() startFightBar(3) end)
elseif idx == 2 then
makeSubOption("Warned Sans", 14, 10, function() openActTarget(1) end)
makeSubOption("Green Sans", 315, 10, function() openActTarget(2) end)
makeSubOption("Promised Sans", 14, 50, function() openActTarget(3) end)
elseif idx == 3 then
openItemPage(1)
return
elseif idx == 4 then
makeSubOption("Spare", 14, 14, function()
executeActionTurn("* You tried to SPARE them... but nobody accepted your mercy.")
end)
end
selectSubOption(1)
end
for i, name in ipairs(actionData) do
local btnW, bx, by = 152, 10 + (i - 1) * 169, 204
local btn = Instance.new("TextButton", uiHolder)
btn.Size = UDim2.fromOffset(btnW, 54); btn.Position = UDim2.fromOffset(bx, by)
btn.BackgroundColor3 = Color3.fromRGB(10, 10, 12); btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 45; btn.Active = true
local st = Instance.new("UIStroke", btn); st.Color = UT_ORANGE; st.Thickness = 3
local innerBox = F(btn, btnW - 8, 46, 4, 4, K, 2, 46, 1.5, UT_ORANGE); innerBox.BackgroundTransparency = 1
local inSt = innerBox:FindFirstChildOfClass("UIStroke")
local lbl = Instance.new("TextLabel", btn); lbl.Size = UDim2.fromOffset(105, 44); lbl.Position = UDim2.fromOffset(40, 5); lbl.BackgroundTransparency = 1; lbl.TextColor3 = UT_ORANGE; lbl.Font = Enum.Font.Code; lbl.TextSize = 24; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = name; lbl.ZIndex = 48
actionBtns[i] = { btn = btn, stroke = st, innerStroke = inSt, label = lbl }
btn.MouseEnter:Connect(function() if not subMenu.Visible and not busyTurn and not inAttack then highlightBtn(i) end end)
btn.MouseButton1Click:Connect(function()
if not alive or busyTurn or inAttack then return end
highlightBtn(i); openActionMenu(i)
end)
end
highlightBtn(1)
sayText("* Warned, Green, and Promised Sans block the way!\n* Choose an action below. ([X] or [ESC] to cancel)")
local topBar = Instance.new("Frame", bg)
topBar.Size = UDim2.new(1, 0, 0, 56); topBar.Position = UDim2.new(0, 0, 0, 0)
topBar.BackgroundTransparency = 1; topBar.ZIndex = 250; topBar.Active = false
local topBtns = {}
local function setMode(m)
for i = 1, 4 do topBtns[i].BackgroundColor3 = (i == m) and Color3.fromRGB(32, 52, 40) or Color3.fromRGB(16, 20, 26) end
warnSans.Visible = (m == 1 or m == 4); greenSans.Visible = (m == 2 or m == 4); promSans.Visible = (m == 3 or m == 4)
if m == 1 then warnBaseX = 0.50; warnSans.Position = UDim2.fromScale(0.50, 0.30)
elseif m == 2 then greenBaseX = 0.50; greenSans.Position = UDim2.fromScale(0.50, 0.30)
elseif m == 3 then promBaseX = 0.50; promSans.Position = UDim2.fromScale(0.50, 0.30)
else
warnBaseX, greenBaseX, promBaseX = 0.27, 0.50, 0.73
warnSans.Position = UDim2.fromScale(warnBaseX, 0.30)
greenSans.Position = UDim2.fromScale(greenBaseX, 0.30)
promSans.Position = UDim2.fromScale(promBaseX, 0.30)
end
end
for i, info in ipairs({ {txt="1: WARNED",col=W_PUPIL}, {txt="2: GREEN",col=G}, {txt="3: PROMISED",col=ROSE}, {txt="4: ALL TRIO",col=W} }) do
local b = Instance.new("TextButton", topBar)
b.Size = UDim2.fromOffset(115, 32); b.Position = UDim2.new(0.5, -315 + (i - 1) * 122, 0, 14)
b.BackgroundColor3 = Color3.fromRGB(16, 20, 26); b.TextColor3 = info.col; b.Font = Enum.Font.Code; b.TextSize = 13; b.Text = info.txt
b.ZIndex = 260; b.Active = true
Instance.new("UIStroke", b).Color = info.col; topBtns[i] = b
b.MouseButton1Click:Connect(function() setMode(i) end)
end
setMode(4)
local atkBtn = Instance.new("TextButton", topBar)
atkBtn.Size = UDim2.fromOffset(135, 32); atkBtn.Position = UDim2.new(0.5, 180, 0, 14); atkBtn.ZIndex = 260; atkBtn.Active = true
atkBtn.BackgroundColor3 = Color3.fromRGB(30, 18, 28); atkBtn.TextColor3 = UT_YELLOW; atkBtn.Font = Enum.Font.Code; atkBtn.TextSize = 13; atkBtn.Text = "[TEST ATTACK]"
Instance.new("UIStroke", atkBtn).Color = UT_YELLOW
atkBtn.MouseButton1Click:Connect(function()
if alive and not inAttack and not busyTurn then
busyTurn = true
triggerEnemyTurn()
end
end)
local cb = Instance.new("TextButton", topBar); cb.Size = UDim2.fromOffset(96, 32); cb.Position = UDim2.new(1, -112, 0, 14); cb.ZIndex = 260; cb.Active = true
cb.BackgroundColor3 = Color3.fromRGB(25, 16, 18); cb.TextColor3 = Color3.fromRGB(255, 80, 90); cb.Font = Enum.Font.Code; cb.TextSize = 13; cb.Text = "[X] EXIT"
Instance.new("UIStroke", cb).Color = Color3.fromRGB(255, 80, 90)
local renderConn, inputConn
local function stop()
if not alive then return end
alive = false
inAttack = false
busyTurn = false
if renderConn then renderConn:Disconnect(); renderConn = nil end
if inputConn then inputConn:Disconnect(); inputConn = nil end
if g and g.Parent then g:Destroy() end
end
g.Destroying:Connect(stop)
cb.MouseButton1Click:Connect(stop)
inputConn = UIS.InputBegan:Connect(function(i, pr)
if pr or not alive then return end
if i.KeyCode == Enum.KeyCode.Backspace or i.KeyCode == Enum.KeyCode.Delete then
stop()
return
end
if inAttack or busyTurn then return end
if subMenu.Visible then
if i.KeyCode == Enum.KeyCode.X or i.KeyCode == Enum.KeyCode.Escape then
clearSubMenu()
sayText("* Warned, Green, and Promised Sans await your move.")
elseif i.KeyCode == Enum.KeyCode.Left or i.KeyCode == Enum.KeyCode.A then
selectSubOption(subSelected > 1 and subSelected - 1 or #subOptions)
elseif i.KeyCode == Enum.KeyCode.Right or i.KeyCode == Enum.KeyCode.D then
selectSubOption(subSelected < #subOptions and subSelected + 1 or 1)
elseif i.KeyCode == Enum.KeyCode.Up or i.KeyCode == Enum.KeyCode.W then
selectSubOption(subSelected - 2 >= 1 and subSelected - 2 or subSelected)
elseif i.KeyCode == Enum.KeyCode.Down or i.KeyCode == Enum.KeyCode.S then
selectSubOption(subSelected + 2 <= #subOptions and subSelected + 2 or subSelected)
elseif i.KeyCode == Enum.KeyCode.Return or i.KeyCode == Enum.KeyCode.Z then
if subOptions[subSelected] then subOptions[subSelected].onClick() end
end
else
if i.KeyCode == Enum.KeyCode.Left or i.KeyCode == Enum.KeyCode.A then
highlightBtn(selectedIdx > 1 and selectedIdx - 1 or 4)
elseif i.KeyCode == Enum.KeyCode.Right or i.KeyCode == Enum.KeyCode.D then
highlightBtn(selectedIdx < 4 and selectedIdx + 1 or 1)
elseif i.KeyCode == Enum.KeyCode.Return or i.KeyCode == Enum.KeyCode.Z then
openActionMenu(selectedIdx)
end
end
end)
local t = 0
local krTick = 0
local snowTimer = 0
renderConn = RS.RenderStepped:Connect(function(dt)
if not alive or not g or not g.Parent then stop() return end
t += dt
if shakeMag > 0 then
shakeMag = math.max(0, shakeMag - dt * 28)
bg.Position = UDim2.fromOffset(math.random(-math.ceil(shakeMag), math.ceil(shakeMag)), math.random(-math.ceil(shakeMag), math.ceil(shakeMag)))
else
bg.Position = UDim2.fromOffset(0, 0)
end
for i = #menuHazards, 1, -1 do
local mh = menuHazards[i]
mh.life -= dt
if not subMenu.Visible and not inAttack and selectedIdx == mh.btnIdx and invuln <= 0 then
invuln = 0.65
addShake(5)
updateHp(hpVal - 4, 3)
end
if mh.life <= 0 then
if mh.obj then mh.obj:Destroy() end
table.remove(menuHazards, i)
end
end
if krVal > 0 and hpVal > 1 then
krTick += dt
if krTick >= 0.45 then
krTick = 0
krVal -= 1
updateHp(hpVal - 1)
end
end
if invuln > 0 then
invuln -= dt
playerSoul.Visible = (math.floor(invuln * 20) % 2 == 0)
elseif inAttack then
playerSoul.Visible = true
end
if inAttack then
snowTimer += dt
if snowTimer >= 0.04 then
snowTimer = 0
local sx = math.random(0, 1000) / 1000
local sf = F(snowLayer, math.random(3, 6), math.random(3, 6), 0, -10, W, 999, 37)
sf.Position = UDim2.new(sx, 0, 0, -10)
sf.BackgroundTransparency = 0.25
table.insert(snowflakes, { obj = sf, x = sx, y = -10, vy = math.random(240, 380), vx = math.random(-45, 45) })
end
for i = #snowflakes, 1, -1 do
local sf = snowflakes[i]
sf.y += sf.vy * dt
sf.x += (sf.vx * dt) / 1200
sf.obj.Position = UDim2.new(sf.x, 0, 0, sf.y)
if sf.y > 900 then sf.obj:Destroy(); table.remove(snowflakes, i) end
end
local dx, dy = 0, 0
if UIS:IsKeyDown(Enum.KeyCode.A) or UIS:IsKeyDown(Enum.KeyCode.Left) then dx -= 1 end
if UIS:IsKeyDown(Enum.KeyCode.D) or UIS:IsKeyDown(Enum.KeyCode.Right) then dx += 1 end
if UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Up) then dy -= 1 end
if UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.Down) then dy += 1 end
local maxW, maxH = (arenaW - 10) - 18, (arenaH - 10) - 18
local prevX, prevY = soulX, soulY
if soulMode == "RED" then
if dx ~= 0 and dy ~= 0 then dx *= 0.707; dy *= 0.707 end
local spd = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 90 or 165
soulX = math.clamp(soulX + dx * spd * dt, 2, maxW)
soulY = math.clamp(soulY + dy * spd * dt, 2, maxH)
else
local jumpPressed = UIS:IsKeyDown(Enum.KeyCode.Space) or (gravDir.Y == 1 and dy < 0) or (gravDir.Y == -1 and dy > 0) or (gravDir.X == 1 and dx < 0) or (gravDir.X == -1 and dx > 0)
if gravDir.Y ~= 0 then
soulX = math.clamp(soulX + dx * 160 * dt, 2, maxW)
if jumpPressed and isGrounded then
soulVel = Vector2.new(0, -gravDir.Y * 260)
isGrounded = false
end
soulVel = Vector2.new(0, soulVel.Y + gravDir.Y * 620 * dt)
soulY += soulVel.Y * dt
if gravDir.Y == 1 and soulY >= maxH then soulY = maxH; soulVel = Vector2.new(0, 0); isGrounded = true
elseif gravDir.Y == -1 and soulY <= 2 then soulY = 2; soulVel = Vector2.new(0, 0); isGrounded = true end
else
soulY = math.clamp(soulY + dy * 160 * dt, 2, maxH)
if jumpPressed and isGrounded then
soulVel = Vector2.new(-gravDir.X * 260, 0)
isGrounded = false
end
soulVel = Vector2.new(soulVel.X + gravDir.X * 620 * dt, 0)
soulX += soulVel.X * dt
if gravDir.X == 1 and soulX >= maxW then soulX = maxW; soulVel = Vector2.new(0, 0); isGrounded = true
elseif gravDir.X == -1 and soulX <= 2 then soulX = 2; soulVel = Vector2.new(0, 0); isGrounded = true end
end
soulX = math.clamp(soulX, 2, maxW)
soulY = math.clamp(soulY, 2, maxH)
end
playerSoul.Position = UDim2.fromOffset(soulX, soulY)
local isMoving = (math.abs(soulX - prevX) + math.abs(soulY - prevY)) > 0.25
for i = #bullets, 1, -1 do
local b = bullets[i]
b.life -= dt
b.x += b.vx * dt; b.y += b.vy * dt
b.obj.Position = UDim2.fromOffset(b.x, b.y)
if not b.warn and invuln <= 0 then
if soulX + 3 < b.x + b.w and soulX + 13 > b.x and soulY + 3 < b.y + b.h and soulY + 13 > b.y then
if not b.blue or isMoving then
invuln = 0.65
addShake(6)
updateHp(hpVal - b.dmg, 3)
end
end
end
if b.life <= 0 then
b.obj:Destroy()
table.remove(bullets, i)
end
end
end
local atkSpeed = inAttack and 5.5 or 3.2
local atkAmp = inAttack and 6.5 or 3.5
local wx, wy = math.sin(t * atkSpeed - 0.8) * atkAmp, math.abs(math.cos(t * atkSpeed - 0.8)) * 3
wBody.Position = UDim2.fromOffset(wx, wy); wHead.Position = UDim2.fromOffset(76 + wx * 1.15, 12 + wy * 1.15)
local pSize = 9.5 + math.sin(t * 10) * 1.5
wPupilL.Size = UDim2.fromOffset(pSize, pSize); wPupilL.Position = UDim2.fromOffset(14 - pSize / 2, 13 - pSize / 2)
wPupilR.Size = UDim2.fromOffset(pSize, pSize); wPupilR.Position = UDim2.fromOffset(15 - pSize / 2, 13.5 - pSize / 2)
local bx, by = math.sin(t * atkSpeed) * atkAmp, math.abs(math.cos(t * atkSpeed)) * 3
body.Position = UDim2.fromOffset(bx, by); head.Position = UDim2.fromOffset(86 + bx * 1.15, 12 + by * 1.15)
local px, py = math.sin(t * atkSpeed + 0.8) * atkAmp, math.abs(math.cos(t * atkSpeed + 0.8)) * 3
pBody.Position = UDim2.fromOffset(px, py); pHead.Position = UDim2.fromOffset(104 + px * 1.15, 10 + py * 1.15)
local pulse = math.sin(t * 7) * 1.5
soulIcon.Size = UDim2.fromOffset(18 + pulse, 18 + pulse)
end)
