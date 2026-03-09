local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local FOOTSTEP_INTERVAL = 0.4
local lastStepTime = 0

local function createFootstepSound(parent)
	local s = Instance.new("Sound")
	s.Name = "FootstepRustle"
	s.SoundId = "rbxassetid://9120037543"
	s.Volume = 0.08
	s.RollOffMode = Enum.RollOffMode.Linear
	s.RollOffMaxDistance = 25
	s.PlaybackSpeed = 0.95
	s.Parent = parent
	return s
end

local function hookCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	local root = character:WaitForChild("HumanoidRootPart")
	local footstep = createFootstepSound(root)

	RunService.RenderStepped:Connect(function()
		if humanoid.Health <= 0 then
			return
		end

		local moving = humanoid.MoveDirection.Magnitude > 0.2
		local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
		local now = tick()

		if moving and grounded and now - lastStepTime >= FOOTSTEP_INTERVAL then
			lastStepTime = now
			footstep.PlaybackSpeed = 0.88 + math.random() * 0.2
			footstep:Play()
		end
	end)
end

if player.Character then
	hookCharacter(player.Character)
end

player.CharacterAdded:Connect(hookCharacter)
