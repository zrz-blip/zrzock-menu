local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SansTabbedHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 360, 0, 340)
MainFrame.Position = UDim2.new(0.5, -180, 0.5, -170)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(255, 255, 255)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Title.Text = "SANS HUB"
Title.TextColor3 = Color3.fromRGB(255, 0, 0)
Title.Font = Enum.Font.Code
Title.TextSize = 20
Title.Parent = MainFrame

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, 0, 0, 30)
TabBar.Position = UDim2.new(0, 0, 0, 35)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -20, 1, -80)
ContentFrame.Position = UDim2.new(0, 10, 0, 70)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

local tabs = {}
local tabContents = {}

local function createTab(name, index)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.5, -3, 1, 0)
btn.Position = UDim2.new((index - 1) * 0.5, 0, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.BorderSizePixel = 1
    btn.BorderColor3 = Color3.fromRGB(100, 100, 100)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(150, 150, 150)
    btn.Font = Enum.Font.Code
    btn.TextSize = 12
    btn.Parent = TabBar

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 1, 0)
    content.BackgroundTransparency = 1
    content.Visible = false
    content.Parent = ContentFrame

    tabs[name] = btn
    tabContents[name] = content

    btn.MouseButton1Click:Connect(function()
        for tabName, tabBtn in pairs(tabs) do
            tabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            tabBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
            tabContents[tabName].Visible = false
        end
        btn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        content.Visible = true
    end)

    return content
end

local dummyContent = createTab("Dummy Farm", 1)
local miscContent = createTab("Misc", 2)
tabs["Dummy Farm"].BackgroundColor3 = Color3.fromRGB(150, 0, 0)
tabs["Dummy Farm"].TextColor3 = Color3.fromRGB(255, 255, 255)
dummyContent.Visible = true

local function createToggle(parent, text, y, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 35)
    btn.Position = UDim2.new(0, 0, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.BorderSizePixel = 1
    btn.BorderColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text .. " [OFF]"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Code
    btn.TextSize = 12
    btn.Parent = parent
    
    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = text .. (state and " [ON]" or " [OFF]")
        btn.BackgroundColor3 = state and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(30, 30, 30)
        if callback then callback(state) end
    end)
    return btn
end

local selectedSlots = {} -- Таблица выбранных слотов: [1] = true, [2] = false ... [10] = true
local autoSkillsEnabled = false
local spamThread = nil

local function useSelectedSkills()
	local char = player.Character
	local hum = char and char:FindFirstChild("Humanoid")
	local backpack = player:FindFirstChild("Backpack")
	if not (hum and backpack) then return end
	if hum.Health < 1000 then return end

	local tools = {}
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") then table.insert(tools, item) end
	end
	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") then table.insert(tools, item) end
	end
	table.sort(tools, function(a, b) return a.Name < b.Name end)

	for i = 1, 10 do
		if selectedSlots[i] and tools[i] then
			pcall(function() hum:EquipTool(tools[i]) task.wait(0.05) tools[i]:Activate() end)
		end
	end
end
local autoFarmNPCEnabled = false

local function toggleSkillSpam(state)
	autoSkillsEnabled = state
	if spamThread then task.cancel(spamThread) spamThread = nil end
	if state then
		spamThread = task.spawn(function()
			while autoSkillsEnabled do useSelectedSkills() task.wait(0.15) end
		end)
	end
end
local candyFarmEnabled = false
createToggle(dummyContent, " SPAM SELECTED SKILLS", 0, toggleSkillSpam)
createToggle(dummyContent, " AUTO FARM DUMMY", 40, function(state) if toggleAutoFarm then toggleAutoFarm(state) end end)

for i = 1, 10 do
	local b = Instance.new("TextButton", dummyContent)
	b.Size, b.Position = UDim2.new(0.18, 0, 0, 35), UDim2.new(((i - 1) % 5) * 0.2, 0, 0, 85 + math.floor((i - 1) / 5) * 40)
	b.BackgroundColor3, b.BorderColor3, b.TextColor3 = Color3.fromRGB(30, 30, 30), Color3.new(1, 1, 1), Color3.new(1, 1, 1)
	b.Font, b.TextSize, b.Text = Enum.Font.Code, 14, tostring(i % 10)
	b.MouseButton1Click:Connect(function() selectedSlots[i] = not selectedSlots[i] b.BackgroundColor3 = selectedSlots[i] and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(30, 30, 30) end)
end


local antiAFKEnabled = false

createToggle(miscContent, " ANTI-AFK", 0, function(state)
	antiAFKEnabled = state
end)

player.Idled:Connect(function()
	if antiAFKEnabled then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new(500, 400))
		end)
	end
end)

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)
local farmThread = nil

local function loadMapZones(hrp)
	local map = workspace:FindFirstChild("Map")
	if not map then return end

	local points = {
		map:FindFirstChild("Hotlands") and map.Hotlands:GetChildren()[9],
		map:FindFirstChild("Zone") and map.Zone:FindFirstChild("Waterfall") and map.Zone.Waterfall:FindFirstChild("Part"),
		map:FindFirstChild("Zone") and map.Zone:FindFirstChild("Snowdin") and map.Zone.Snowdin:FindFirstChild("Part"),
		map:FindFirstChild("Zone") and map.Zone:FindFirstChild("Ruins") and map.Zone.Ruins:FindFirstChild("Part")
	}

	for _, part in ipairs(points) do
		if not autoFarmNPCEnabled then break end
		if part and part:IsA("BasePart") then
			hrp.CFrame = part.CFrame + Vector3.new(0, 3, 0)
			task.wait(0.8)
		end
	end
end
local function getTargetNPC()
	local playersFolder = workspace:FindFirstChild("Players")
	if not playersFolder then return nil end

	for _, npc in ipairs(playersFolder:GetChildren()) do
		local hum = npc:FindFirstChild("Humanoid")
		local isRealPlayer = npc:FindFirstChild("Camera") or game.Players:GetPlayerFromCharacter(npc)
		if hum and hum.Health > 0 and not isRealPlayer and npc.Name:lower() ~= "pablo" then
			local root = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head")
			if root then return root end
		end
	end
	return nil
end

local function stepFarmLoop(rootPart, humanoid, targetRoot)
	if humanoid.Health < 1000 then
		rootPart.AssemblyLinearVelocity = Vector3.zero
		rootPart.CFrame = CFrame.new(rootPart.Position.X, 5000, rootPart.Position.Z)
		return true
	end
	rootPart.CFrame = CFrame.new(targetRoot.Position + Vector3.new(0, 3, 0))
	return false
end

function toggleAutoFarm(state)
	autoFarmNPCEnabled = state
	if farmThread then task.cancel(farmThread) farmThread = nil end
	if not state then return end

	farmThread = task.spawn(function()
		while autoFarmNPCEnabled do
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				local target = getTargetNPC()
				if target and not stepFarmLoop(hrp, hum, target) then
					VirtualUser:CaptureController()
					VirtualUser:ClickButton1(Vector2.new(500, 500))
				elseif not target and hum.Health >= 1000 then
					loadMapZones(hrp)
				end
			end
			task.wait(0.2)
		end
	end)
end
