--[[
	EggData (READ-ONLY)

	This ModuleScript contains static egg + rarity + pity config data for Pet Empire.

	Required by:
	- ServerScriptService/Core/EggManager.server.lua (server): rolls rarity, picks creature, applies pity (authoritative RNG)
	- StarterPlayer/StarterPlayerScripts/UI/HatchUI.client.lua (client): displays egg name/cost and rarity colors
	- StarterPlayer/StarterPlayerScripts/UI/ShopUI.client.lua (client): displays egg cards + costs on island shop

	Important:
	- RNG rolls happen in EggManager server-side. This module only defines pools/weights + helpers.
	- Pity state is NOT stored here. EggManager tracks pity per player in PlayerDataManager.
	- No RemoteEvents, no DataStore, no stateful mutation.
	- Bulk hatch (x1/x5/x10) is handled by EggManager looping N rolls.
]]

local EggData = {}

EggData.GrandHatcherySecretMultiplier = 3 -- Secret/UltraSecret weights are multiplied by this factor in Grand Hatchery pools.

EggData.Rarities = {
	Common = {
		color = Color3.new(1, 1, 1),
		isSecret = false,
		feedThreshold = false,
		incomeMultiplier = 1,
		displayOrder = 1,
	},
	Uncommon = {
		color = Color3.new(0.18, 0.8, 0.44),
		isSecret = false,
		feedThreshold = false,
		incomeMultiplier = 1.5,
		displayOrder = 2,
	},
	Rare = {
		color = Color3.new(0.16, 0.5, 1),
		isSecret = false,
		feedThreshold = true,
		incomeMultiplier = 3,
		displayOrder = 3,
	},
	Epic = {
		color = Color3.new(0.6, 0.2, 0.9),
		isSecret = false,
		feedThreshold = true,
		incomeMultiplier = 8,
		displayOrder = 4,
	},
	Legendary = {
		color = Color3.new(1, 0.84, 0),
		isSecret = false,
		feedThreshold = true,
		incomeMultiplier = 20,
		displayOrder = 5,
	},
	Mythic = {
		color = Color3.new(1, 0.15, 0.15),
		isSecret = false,
		feedThreshold = true,
		incomeMultiplier = 50,
		displayOrder = 6,
	},
	Secret = {
		color = "rainbow",
		isSecret = true,
		feedThreshold = true,
		incomeMultiplier = 100,
		displayOrder = 7,
	},
	UltraSecret = {
		color = "ultraRainbow",
		isSecret = true,
		feedThreshold = true,
		incomeMultiplier = 500,
		displayOrder = 7,
	},
	Void = {
		color = "void",
		isSecret = true,
		feedThreshold = true,
		incomeMultiplier = 2000,
		displayOrder = 8,
	},
	EventExclusive = {
		color = Color3.new(0, 1, 1),
		isSecret = true,
		feedThreshold = true,
		incomeMultiplier = 30,
		displayOrder = 9,
	},
}

EggData.PityConfig = {
	pitiedRarity = "Legendary",
	incrementPerEgg = 0.5, -- % added to Legendary weight per egg without a Legendary
	resetOnRarity = { "Legendary", "Mythic", "Secret", "UltraSecret" },
	maxBonus = 50,
}

EggData.Eggs = {
	MeadowEgg = {
		name = "Meadow Egg",
		cost = 5000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 1,
		pool = {
			{ rarity = "Common", weight = 70 },
			{ rarity = "Uncommon", weight = 29.9 },
			{ rarity = "Rare", weight = 0.1 },
		},
		grandHatcheryPool = nil, -- assigned below (same reference as pool)
	},
	GoldenMeadowEgg = {
		name = "Golden Meadow Egg",
		cost = 50000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 1,
		pool = {
			{ rarity = "Uncommon", weight = 60 },
			{ rarity = "Rare", weight = 38 },
			{ rarity = "Epic", weight = 1.9 },
			{ rarity = "Legendary", weight = 0.1 },
		},
		grandHatcheryPool = nil, -- assigned below (same reference as pool)
	},

	EmberEgg = {
		name = "Ember Egg",
		cost = 500000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 2,
		pool = {
			{ rarity = "Uncommon", weight = 60 },
			{ rarity = "Rare", weight = 38.9 },
			-- Adjusted by +0.1 to ensure exact 100 sum (spec totals to 99.9 otherwise).
			{ rarity = "Epic", weight = 1.1 },
		},
		grandHatcheryPool = nil, -- assigned below (same reference as pool)
	},
	MagmaEgg = {
		name = "Magma Egg",
		cost = 5000000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 2,
		pool = {
			{ rarity = "Rare", weight = 55 },
			{ rarity = "Epic", weight = 43.9 },
			{ rarity = "Legendary", weight = 1 },
		},
		grandHatcheryPool = nil, -- assigned below (same reference as pool)
	},

	FrostEgg = {
		name = "Frost Egg",
		cost = 50000000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 3,
		pool = {
			{ rarity = "Epic", weight = 60 },
			{ rarity = "Legendary", weight = 39 },
			{ rarity = "Mythic", weight = 1 },
		},
		grandHatcheryPool = nil, -- assigned below (same reference as pool)
	},
	AuroraEgg = {
		name = "Aurora Egg",
		cost = 500000000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 3,
		pool = {
			{ rarity = "Epic", weight = 55 },
			{ rarity = "Legendary", weight = 44 },
			{ rarity = "Mythic", weight = 1 },
		},
		grandHatcheryPool = nil, -- assigned below (same reference as pool)
	},

	ReefEgg = {
		name = "Reef Egg",
		cost = 5000000000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 4,
		pool = {
			{ rarity = "Legendary", weight = 60 },
			{ rarity = "Mythic", weight = 39 },
			{ rarity = "Secret", weight = 1 },
		},
		grandHatcheryPool = nil, -- assigned below
	},
	AbyssEgg = {
		name = "Abyss Egg",
		cost = 50000000000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 4,
		pool = {
			{ rarity = "Legendary", weight = 55 },
			{ rarity = "Mythic", weight = 44 },
			{ rarity = "Secret", weight = 1 },
		},
		grandHatcheryPool = nil, -- assigned below
	},

	ThunderEgg = {
		name = "Thunder Egg",
		cost = 500000000000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 5,
		pool = {
			{ rarity = "Mythic", weight = 60 },
			{ rarity = "Secret", weight = 39 },
			{ rarity = "UltraSecret", weight = 1 },
		},
		grandHatcheryPool = nil, -- assigned below
	},
	VoidEgg = {
		name = "Void Egg",
		cost = 5000000000000,
		currency = "coins",
		purchaseLocation = "island",
		islandId = 5,
		pool = {
			{ rarity = "Mythic", weight = 55 },
			{ rarity = "Secret", weight = 39 },
			{ rarity = "UltraSecret", weight = 5.9 },
			{ rarity = "Void", weight = 0.1 },
		},
		grandHatcheryPool = nil, -- assigned below
	},

	PremiumEgg = {
		name = "Premium Egg",
		cost = 75,
		currency = "gems",
		purchaseLocation = "hub",
		islandId = 0,
		pool = {
			{ rarity = "Rare", weight = 40 },
			{ rarity = "Epic", weight = 44 },
			{ rarity = "Legendary", weight = 14 },
			{ rarity = "Secret", weight = 1.9 },
			{ rarity = "UltraSecret", weight = 0.1 },
		},
		grandHatcheryPool = nil, -- assigned below
	},
	EventEgg = {
		name = "Event Egg",
		cost = 0,
		currency = "robux",
		purchaseLocation = "hub",
		islandId = 0,
		-- Placeholder: event-specific pool.
		pool = {
			{ rarity = "EventExclusive", weight = 100 },
		},
		grandHatcheryPool = nil, -- assigned below (same reference as pool)
	},
}

local function assertEggExists(eggId: string)
	local egg = EggData.Eggs[eggId]
	if egg == nil then
		error(("[EggData] Unknown eggId '%s'"):format(tostring(eggId)), 3)
	end
	return egg
end

local function assertValidRoll(roll: number)
	if typeof(roll) ~= "number" then
		error(("[EggData] roll must be a number (got %s)"):format(typeof(roll)), 3)
	end
	if roll < 1 or roll > 100 then
		error(("[EggData] roll must be in range 1..100 (got %s)"):format(tostring(roll)), 3)
	end
end

function EggData.getEgg(eggId: string)
	return assertEggExists(eggId)
end

local function sumWeights(pool)
	local total = 0
	for _, e in ipairs(pool) do
		total += e.weight
	end
	return total
end

local function hasBoostedRarities(pool)
	for _, e in ipairs(pool) do
		if e.rarity == "Secret" or e.rarity == "UltraSecret" then
			return true
		end
	end
	return false
end

local function buildGrandHatcheryPool(basePool)
	-- Triples Secret/UltraSecret, then rescales all other weights proportionally to keep sum at exactly 100.
	local boostedSum = 0
	local nonBoostSum = 0
	for _, e in ipairs(basePool) do
		if e.rarity == "Secret" or e.rarity == "UltraSecret" then
			boostedSum += e.weight * EggData.GrandHatcherySecretMultiplier
		else
			nonBoostSum += e.weight
		end
	end

	local remaining = 100 - boostedSum
	if remaining < 0 then
		error("[EggData] Invalid pool: boosted Secret/UltraSecret exceeds 100 total", 3)
	end

	local out = table.create(#basePool)
	local running = 0
	local lastIndex = #basePool
	for i, e in ipairs(basePool) do
		local w
		if e.rarity == "Secret" or e.rarity == "UltraSecret" then
			w = e.weight * EggData.GrandHatcherySecretMultiplier
		else
			if nonBoostSum <= 0 then
				w = 0
			else
				w = (e.weight / nonBoostSum) * remaining
			end
		end

		-- Force exact 100 sum by assigning remainder to final entry.
		if i == lastIndex then
			w = 100 - running
		end
		running += w
		out[i] = { rarity = e.rarity, weight = w }
	end

	-- Sanity: data bug if we drift materially.
	local total = sumWeights(out)
	if math.abs(total - 100) > 1e-6 then
		error(("[EggData] Grand Hatchery pool sum mismatch: got %.12f"):format(total), 3)
	end

	return out
end

local function applyPityToPool(basePool, pityBonus)
	-- Adds pityBonus to Legendary, then reduces all non-Legendary weights proportionally so total stays 100.
	if pityBonus <= 0 then
		return basePool
	end

	local legendaryIndex = nil
	local nonLegendarySum = 0
	for i, e in ipairs(basePool) do
		if e.rarity == EggData.PityConfig.pitiedRarity then
			legendaryIndex = i
		else
			nonLegendarySum += e.weight
		end
	end
	if legendaryIndex == nil then
		return basePool
	end

	local legendaryBase = basePool[legendaryIndex].weight
	local newLegendary = legendaryBase + pityBonus
	if newLegendary > 100 then
		newLegendary = 100
	end

	local remaining = 100 - newLegendary
	local out = table.create(#basePool)
	local running = 0
	local lastIndex = #basePool

	for i, e in ipairs(basePool) do
		local w
		if i == legendaryIndex then
			w = newLegendary
		else
			if nonLegendarySum <= 0 then
				w = 0
			else
				w = (e.weight / nonLegendarySum) * remaining
			end
		end

		if i == lastIndex then
			w = 100 - running
		end
		running += w
		out[i] = { rarity = e.rarity, weight = w }
	end

	local total = sumWeights(out)
	if math.abs(total - 100) > 1e-6 then
		error(("[EggData] Pity-adjusted pool sum mismatch: got %.12f"):format(total), 3)
	end

	return out
end

for _, egg in pairs(EggData.Eggs) do
	-- If no Secret/UltraSecret exists, grandHatcheryPool must be the same table reference.
	if hasBoostedRarities(egg.pool) then
		egg.grandHatcheryPool = buildGrandHatcheryPool(egg.pool)
	else
		egg.grandHatcheryPool = egg.pool
	end

	local total = sumWeights(egg.pool)
	if math.abs(total - 100) > 1e-6 then
		error(("[EggData] Pool for '%s' must sum to 100 (got %.12f)"):format(egg.name, total), 2)
	end
end

function EggData.getRarityFromRoll(eggId: string, roll: number, isGrandHatchery: boolean?, pitySoFar: number?)
	assertValidRoll(roll)

	local egg = assertEggExists(eggId)
	local pool = (isGrandHatchery and egg.grandHatcheryPool) or egg.pool

	local pityBonus = 0
	if typeof(pitySoFar) == "number" and pitySoFar > 0 then
		pityBonus = math.min(pitySoFar, EggData.PityConfig.maxBonus)
	end

	-- Apply pity only to the roll pool (does not mutate the source data).
	pool = applyPityToPool(pool, pityBonus)

	local cumulative = 0
	for _, entry in ipairs(pool) do
		cumulative += entry.weight
		if roll <= cumulative then
			return entry.rarity
		end
	end

	-- If weights don't sum to 100, this indicates a data bug (should never happen).
	error(("[EggData] Pool for '%s' did not resolve roll %d (check weights sum to 100)"):format(tostring(eggId), roll), 2)
end

function EggData.getEggsForIsland(islandId: number)
	local out = {}
	for _, egg in pairs(EggData.Eggs) do
		if egg.islandId == islandId and egg.purchaseLocation == "island" then
			out[#out + 1] = egg
		end
	end
	table.sort(out, function(a, b)
		return a.cost < b.cost
	end)
	return out
end

return EggData

