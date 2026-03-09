local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Terrain = workspace.Terrain

-- =============================
-- CONFIG
-- =============================
local WORLD_SIZE = 600
local TREE_COUNT = 220
local BUSH_COUNT = 120
local ROCK_COUNT = 80

local BERRY_RESPAWN_TIME = 45
local BERRIES_PER_PICK = 3

local BUSH_RADIUS_MIN = 6
local BUSH_RADIUS_MAX = 9

local FOREST_FOLDER_NAME = "ProceduralForest"

-- =============================
-- UTILS
-- =============================
local function randomXZ(range)
	return Vector3.new(
		math.random(-range, range),
		0,
		math.random(-range, range)
	)
end

local function shallowColor(baseColor, variance)
	local function clamp(x)
		return math.clamp(x, 0, 255)
	end

	local r = clamp(baseColor.R * 255 + math.random(-variance, variance))
	local g = clamp(baseColor.G * 255 + math.random(-variance, variance))
	local b = clamp(baseColor.B * 255 + math.random(-variance, variance))
	return Color3.fromRGB(r, g, b)
end

local function makePart(parent, size, cf, color, material)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- =============================
-- ENVIRONMENT
-- =============================
local function setupLighting()
	Lighting.ClockTime = 14
	Lighting.Brightness = 2.5
	Lighting.EnvironmentDiffuseScale = 0.45
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.OutdoorAmbient = Color3.fromRGB(132, 140, 128)
	Lighting.Ambient = Color3.fromRGB(103, 112, 96)
	Lighting.FogStart = 180
	Lighting.FogEnd = 1100
	Lighting.FogColor = Color3.fromRGB(170, 188, 167)

	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Atmosphere") or child:IsA("BloomEffect") or child:IsA("ColorCorrectionEffect") then
			child:Destroy()
		end
	end

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.35
	atmosphere.Offset = 0.1
	atmosphere.Color = Color3.fromRGB(203, 223, 194)
	atmosphere.Decay = Color3.fromRGB(150, 170, 140)
	atmosphere.Glare = 0.15
	atmosphere.Haze = 1.1
	atmosphere.Parent = Lighting

	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.18
	bloom.Size = 18
	bloom.Threshold = 1.4
	bloom.Parent = Lighting

	local colorCorrection = Instance.new("ColorCorrectionEffect")
	colorCorrection.Brightness = 0.02
	colorCorrection.Contrast = 0.06
	colorCorrection.Saturation = -0.05
	colorCorrection.TintColor = Color3.fromRGB(237, 244, 232)
	colorCorrection.Parent = Lighting
end

local function setupTerrain()
	Terrain:Clear()
	Terrain:FillBlock(
		CFrame.new(0, -8, 0),
		Vector3.new(WORLD_SIZE + 180, 16, WORLD_SIZE + 180),
		Enum.Material.Grass
	)

	for _ = 1, 220 do
		local pos = randomXZ(WORLD_SIZE / 2)
		local radius = math.random(5, 14)
		local depth = math.random(1, 3)
		Terrain:FillBall(
			Vector3.new(pos.X, -depth, pos.Z),
			radius,
			Enum.Material.Grass
		)
	end

	-- Центральная полянка для спавна
	Terrain:FillBall(Vector3.new(0, 0, 0), 24, Enum.Material.Ground)
end

local function createTree(parent, pos)
	local model = Instance.new("Model")
	model.Name = "Tree"
	model.Parent = parent

	local trunkHeight = math.random(14, 26)
	local trunkRadius = math.random(2, 3)
	local trunk = makePart(
		model,
		Vector3.new(trunkRadius * 2, trunkHeight, trunkRadius * 2),
		CFrame.new(pos + Vector3.new(0, trunkHeight / 2, 0)),
		shallowColor(Color3.fromRGB(98, 70, 49), 10),
		Enum.Material.Wood
	)
	trunk.Name = "Trunk"

	for _ = 1, math.random(3, 5) do
		local crownSize = math.random(12, 18)
		local offset = Vector3.new(
			math.random(-4, 4),
			math.random(trunkHeight - 3, trunkHeight + 6),
			math.random(-4, 4)
		)
		local crown = makePart(
			model,
			Vector3.new(crownSize, crownSize, crownSize),
			CFrame.new(pos + offset),
			shallowColor(Color3.fromRGB(73, 117, 63), 14),
			Enum.Material.Grass
		)
		crown.Name = "Leaves"
		crown.Shape = Enum.PartType.Ball
		crown.CastShadow = true
	end

	model.PrimaryPart = trunk
end

local function spawnBerryCluster(bushModel)
	local berryFolder = bushModel:FindFirstChild("Berries")
	if not berryFolder then
		berryFolder = Instance.new("Folder")
		berryFolder.Name = "Berries"
		berryFolder.Parent = bushModel
	end

	berryFolder:ClearAllChildren()

	local core = bushModel:FindFirstChild("Core")
	if not core then
		return
	end

	for i = 1, math.random(5, 9) do
		local angle = (math.pi * 2) * (i / math.random(6, 12))
		local radius = math.random(BUSH_RADIUS_MIN, BUSH_RADIUS_MAX) * 0.6
		local height = math.random(2, 6)
		local offset = Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)

		local berry = makePart(
			berryFolder,
			Vector3.new(0.8, 0.8, 0.8),
			core.CFrame + offset,
			Color3.fromRGB(166, 15, 49),
			Enum.Material.SmoothPlastic
		)
		berry.Shape = Enum.PartType.Ball
		berry.Name = "Berry"
	end
end

local function createBerryBush(parent, pos)
	local bush = Instance.new("Model")
	bush.Name = "BerryBush"
	bush.Parent = parent

	local bushRadius = math.random(BUSH_RADIUS_MIN, BUSH_RADIUS_MAX)
	local core = makePart(
		bush,
		Vector3.new(bushRadius * 1.8, bushRadius * 1.5, bushRadius * 1.8),
		CFrame.new(pos + Vector3.new(0, bushRadius * 0.7, 0)),
		shallowColor(Color3.fromRGB(65, 109, 58), 12),
		Enum.Material.Grass
	)
	core.Name = "Core"
	core.Shape = Enum.PartType.Ball

	local promptHolder = makePart(
		bush,
		Vector3.new(2, 2, 2),
		CFrame.new(pos + Vector3.new(0, bushRadius + 1, 0)),
		Color3.fromRGB(20, 20, 20),
		Enum.Material.SmoothPlastic
	)
	promptHolder.Transparency = 1
	promptHolder.CanCollide = false
	promptHolder.Name = "PromptHolder"

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Собрать ягоды"
	prompt.ObjectText = "Ягодный куст"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0.4
	prompt.Parent = promptHolder

	local cooldown = false
	local function setBerriesVisible(visible)
		local berries = bush:FindFirstChild("Berries")
		if not berries then
			return
		end
		for _, b in ipairs(berries:GetChildren()) do
			if b:IsA("BasePart") then
				b.Transparency = visible and 0 or 1
				b.CanQuery = visible
				b.CanTouch = visible
			end
		end
	end

	spawnBerryCluster(bush)

	prompt.Triggered:Connect(function(player)
		if cooldown then
			return
		end
		cooldown = true

		local stats = player:FindFirstChild("leaderstats")
		local berriesValue = stats and stats:FindFirstChild("Berries")
		if berriesValue and berriesValue:IsA("IntValue") then
			berriesValue.Value += BERRIES_PER_PICK
		end

		setBerriesVisible(false)
		prompt.Enabled = false

		task.delay(BERRY_RESPAWN_TIME, function()
			spawnBerryCluster(bush)
			setBerriesVisible(true)
			prompt.Enabled = true
			cooldown = false
		end)
	end)

	bush.PrimaryPart = core
end

local function createRock(parent, pos)
	local size = Vector3.new(math.random(4, 10), math.random(3, 7), math.random(4, 10))
	local rock = makePart(
		parent,
		size,
		CFrame.new(pos + Vector3.new(0, size.Y / 2 - 0.5, 0))
			* CFrame.Angles(math.rad(math.random(-15, 15)), math.rad(math.random(0, 360)), math.rad(math.random(-8, 8))),
		shallowColor(Color3.fromRGB(108, 108, 108), 12),
		Enum.Material.Slate
	)
	rock.Name = "Rock"
end

local function plantForest(folder)
	for i = 1, TREE_COUNT do
		local p = randomXZ(WORLD_SIZE / 2)
		if p.Magnitude > 30 then
			createTree(folder, p)
		end
	end

	for _ = 1, BUSH_COUNT do
		local p = randomXZ(WORLD_SIZE / 2)
		if p.Magnitude > 24 then
			createBerryBush(folder, p)
		end
	end

	for _ = 1, ROCK_COUNT do
		local p = randomXZ(WORLD_SIZE / 2)
		if p.Magnitude > 20 then
			createRock(folder, p)
		end
	end
end

-- =============================
-- PLAYER STATS
-- =============================
Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local berries = Instance.new("IntValue")
	berries.Name = "Berries"
	berries.Value = 0
	berries.Parent = leaderstats
end)

-- =============================
-- BOOTSTRAP
-- =============================
setupLighting()
setupTerrain()

local oldForest = workspace:FindFirstChild(FOREST_FOLDER_NAME)
if oldForest then
	oldForest:Destroy()
end

local forestFolder = Instance.new("Folder")
forestFolder.Name = FOREST_FOLDER_NAME
forestFolder.Parent = workspace

plantForest(forestFolder)

local spawn = Instance.new("SpawnLocation")
spawn.Name = "ForestSpawn"
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(0, 1, 0)
spawn.Anchored = true
spawn.CanCollide = true
spawn.Material = Enum.Material.WoodPlanks
spawn.Color = Color3.fromRGB(115, 92, 68)
spawn.Neutral = true
spawn.Parent = workspace
