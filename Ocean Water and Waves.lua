local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Terrain = workspace.Terrain

local WATER_DEPTH = 60
local MAX_OXYGEN = 20
local OXYGEN_DRAIN_PER_SEC = 1
local OXYGEN_REFILL_PER_SEC = 6
local DAMAGE_PER_SEC = 5

local base = workspace:FindFirstChild("Baseplate")
local center = base and base.Position or Vector3.new(0, -10, 0)
local size = base and base.Size or Vector3.new(512, 20, 512)
local topY = center.Y + size.Y / 2
local SURFACE_Y = topY + WATER_DEPTH

Terrain:FillBlock(
	CFrame.new(center.X, topY + WATER_DEPTH / 2, center.Z),
	Vector3.new(size.X, WATER_DEPTH, size.Z),
	Enum.Material.Water
)

Terrain.WaterColor = Color3.fromRGB(0, 20, 85)
Terrain.WaterTransparency = 0.1
Terrain.WaterReflectance = 0.25
Terrain.WaterWaveSize = 1
Terrain.WaterWaveSpeed = 30

if not Lighting:FindFirstChildOfClass("Atmosphere") then
	local atmo = Instance.new("Atmosphere")
	atmo.Density = 0.3
	atmo.Offset = 0.25
	atmo.Color = Color3.fromRGB(199, 220, 235)
	atmo.Decay = Color3.fromRGB(106, 140, 170)
	atmo.Glare = 0.2
	atmo.Haze = 1.2
	atmo.Parent = Lighting
end

local data = {}

local function createGui(player)
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "OxygenGui"
	gui.ResetOnSpawn = false
	gui.Parent = playerGui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0, 300, 0, 20)
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.new(0.5, 0, 1, -58)
	label.BackgroundTransparency = 1
	label.Text = "OXYGEN"
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.5
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.Parent = gui

	local back = Instance.new("Frame")
	back.Size = UDim2.new(0, 300, 0, 22)
	back.AnchorPoint = Vector2.new(0.5, 1)
	back.Position = UDim2.new(0.5, 0, 1, -30)
	back.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	back.BackgroundTransparency = 0.3
	back.BorderSizePixel = 0
	back.Parent = gui

	local backCorner = Instance.new("UICorner")
	backCorner.CornerRadius = UDim.new(0, 11)
	backCorner.Parent = back

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = 2
	stroke.Transparency = 0.4
	stroke.Parent = back

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(60, 170, 255)
	fill.BorderSizePixel = 0
	fill.Parent = back

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 11)
	fillCorner.Parent = fill

	return fill
end

local function onCharacterAdded(player, character)
	character:WaitForChild("HumanoidRootPart")
	task.wait(0.1)
	character:PivotTo(CFrame.new(
		center.X + math.random(-8, 8),
		SURFACE_Y + 5,
		center.Z + math.random(-8, 8)
	))
	if data[player] then
		data[player].oxygen = MAX_OXYGEN
	end
end

local function setupPlayer(player)
	data[player] = {
		oxygen = MAX_OXYGEN,
		fill = createGui(player),
	}
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, player)
end

Players.PlayerRemoving:Connect(function(player)
	data[player] = nil
end)

RunService.Heartbeat:Connect(function(dt)
	for player, info in pairs(data) do
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local head = char and char:FindFirstChild("Head")

		if hum and head and hum.Health > 0 then
			local p = head.Position
			local insideX = math.abs(p.X - center.X) <= size.X / 2
			local insideZ = math.abs(p.Z - center.Z) <= size.Z / 2
			local underwater = insideX and insideZ and p.Y < SURFACE_Y - 1

			if underwater then
				info.oxygen = math.max(0, info.oxygen - OXYGEN_DRAIN_PER_SEC * dt)
			else
				info.oxygen = math.min(MAX_OXYGEN, info.oxygen + OXYGEN_REFILL_PER_SEC * dt)
			end

			if info.oxygen <= 0 then
				hum:TakeDamage(DAMAGE_PER_SEC * dt)
			end

			local ratio = info.oxygen / MAX_OXYGEN
			info.fill.Size = UDim2.new(ratio, 0, 1, 0)
			if ratio > 0.3 then
				info.fill.BackgroundColor3 = Color3.fromRGB(60, 170, 255)
			else
				info.fill.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
			end
		end
	end
end)