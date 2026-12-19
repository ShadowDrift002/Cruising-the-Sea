local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local HEAL_PER_SEC = 0.25
local DELAY_AFTER_DAMAGE = 5

local function setupCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")

	local default = character:FindFirstChild("Health")
	if default then
		default:Destroy()
	end

	local lastHealth = humanoid.Health
	local lastDamageTime = 0

	humanoid.HealthChanged:Connect(function(newHealth)
		if newHealth < lastHealth then
			lastDamageTime = os.clock()
		end
		lastHealth = newHealth
	end)

	local connection
	connection = RunService.Heartbeat:Connect(function(dt)
		if humanoid.Health <= 0 or not humanoid.Parent then
			connection:Disconnect()
			return
		end

		if os.clock() - lastDamageTime >= DELAY_AFTER_DAMAGE and humanoid.Health < humanoid.MaxHealth then
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + HEAL_PER_SEC * dt)
		end
	end)
end

local function setupPlayer(player)
	player.CharacterAdded:Connect(setupCharacter)
	if player.Character then
		task.spawn(setupCharacter, player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end
