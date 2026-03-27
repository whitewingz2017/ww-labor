local _JOB = "Mining"
local COOLDOWN_TIME = 30 * 60 -- 15 minutes (in seconds)

-- State Variables
local _joiners = {}
local _mining = {}
local _jobCooldowns = {} -- [SID] = os.time()
local _antiDouche = {}

-- ====================================================================================
--                                   CONFIGURATION
-- ====================================================================================

local _payoutCuts = {
	[1] = 0.50,
	[2] = 0.45,
	[3] = 0.40,
	[4] = 0.35,
	[5] = 0.30,
}

local _repHEChance = {
	[1] = 20,
	[2] = 30,
	[3] = 40,
	[4] = 50,
	[5] = 55,
}

local _gems = {
	diamond  = { level = 4 },
	emerald  = { level = 5 },
	sapphire = { level = 3 },
	ruby     = { level = 3 },
	amethyst = { level = 2 },
	citrine  = { level = 2 },
	opal     = { level = 1 },
}

local _heOres = {
	{ label = "Diamond Ore",  object = `dl_stone_ore_01`, item = "diamond",  count = 1, factor = 0.85, scale = 1.25, size = 4 },
	{ label = "Emerald Ore",  object = `dl_gem_ore_01`,   item = "emerald",  count = 1, factor = 0.85, scale = 1.20, size = 4 },
	{ label = "Ruby Ore",     object = `dl_rare_ore_01`,  item = "ruby",     count = 1, factor = 0.85, scale = 1.20, size = 4 },
	{ label = "Sapphire Ore", object = `dl_tin_ore_01`,   item = "sapphire", count = 1, factor = 0.85, scale = 1.20, size = 4 },
}

local _valOres = {
	{ label = "Gold Ore",   object = `dl_gold_ore_01`,   item = "goldore",   count = 4, factor = 0.70, scale = 1.10, size = 5 },
	{ label = "Silver Ore", object = `dl_silver_ore_01`, item = "silverore", count = 4, factor = 0.60, scale = 1.07 },
}

local _ores = {
	{ label = "Iron Ore", object = `dl_iron_ore_01`,  item = "ironore", count = 4 },
	{ label = "Ore",      object = `dl_copper_ore_01` },
	{ label = "Ore",      object = `dl_copper_ore_01` },
	{ label = "Ore",      object = `dl_copper_ore_01` },
}

local _miningNodes = {
	{ -- Zone 1
		{ id = 1,  coords = vector3(2938.144, 2772.396, 39.252) },
		{ id = 2,  coords = vector3(2952.930, 2769.443, 39.096) },
		{ id = 3,  coords = vector3(2928.800, 2789.580, 40.154) },
		{ id = 4,  coords = vector3(2922.429, 2798.988, 41.225) },
		{ id = 5,  coords = vector3(2977.805, 2790.959, 40.593) },
		{ id = 6,  coords = vector3(2987.681, 2813.613, 45.148) },
		{ id = 7,  coords = vector3(2978.518, 2828.737, 46.135) },
		{ id = 8,  coords = vector3(2970.544, 2845.862, 46.590) },
		{ id = 9,  coords = vector3(2998.696, 2758.649, 42.981) },
		{ id = 10, coords = vector3(2991.046, 2750.637, 43.686) },
		{ id = 11, coords = vector3(2977.352, 2741.483, 44.631) },
		{ id = 12, coords = vector3(2941.840, 2741.984, 43.521) },
		{ id = 13, coords = vector3(2929.043, 2759.290, 45.067) },
		{ id = 14, coords = vector3(2911.868, 2778.041, 45.255) },
		{ id = 15, coords = vector3(2907.100, 2788.490, 46.406) },
		{ id = 16, coords = vector3(2909.723, 2780.596, 45.487) },
		{ id = 17, coords = vector3(2923.366, 2769.726, 44.268) },
		{ id = 18, coords = vector3(2928.584, 2758.843, 44.480) },
		{ id = 19, coords = vector3(2935.295, 2752.764, 44.013) },
		{ id = 20, coords = vector3(2934.728, 2740.575, 43.724) },
	},
	{ -- Zone 2
		{ id = 1,  coords = vector3(2659.231, 2905.037, 36.431) },
		{ id = 2,  coords = vector3(2648.106, 2906.361, 37.245) },
		{ id = 3,  coords = vector3(2643.043, 2911.251, 37.175) },
		{ id = 4,  coords = vector3(2645.326, 2916.472, 36.794) },
		{ id = 5,  coords = vector3(2668.878, 2936.764, 37.274) },
		{ id = 6,  coords = vector3(2675.047, 2935.462, 37.336) },
		{ id = 7,  coords = vector3(2718.989, 2939.137, 36.692) },
		{ id = 8,  coords = vector3(2725.688, 2937.714, 36.223) },
		{ id = 9,  coords = vector3(2731.663, 2933.119, 36.108) },
		{ id = 10, coords = vector3(2740.036, 2928.666, 36.783) },
		{ id = 11, coords = vector3(2746.769, 2944.376, 35.814) },
		{ id = 12, coords = vector3(2757.438, 2939.536, 36.703) },
		{ id = 13, coords = vector3(2761.567, 2937.006, 36.737) },
		{ id = 14, coords = vector3(2785.439, 2919.508, 38.923) },
		{ id = 15, coords = vector3(2795.665, 2900.989, 39.290) },
		{ id = 16, coords = vector3(2766.109, 2884.633, 34.025) },
		{ id = 17, coords = vector3(2765.604, 2872.120, 33.236) },
		{ id = 18, coords = vector3(2763.253, 2858.278, 34.619) },
		{ id = 19, coords = vector3(2788.558, 2872.768, 36.167) },
		{ id = 20, coords = vector3(2799.109, 2853.487, 36.646) },
	},
	{ -- Zone 3
		{ id = 1,  coords = vector3(2926.581, 2922.312, 90.317) },
		{ id = 2,  coords = vector3(2934.832, 2930.792, 91.181) },
		{ id = 3,  coords = vector3(2945.168, 2944.622, 92.029) },
		{ id = 4,  coords = vector3(2947.963, 2951.895, 92.094) },
		{ id = 5,  coords = vector3(2960.703, 2967.157, 91.192) },
		{ id = 6,  coords = vector3(2969.028, 2977.197, 89.481) },
		{ id = 7,  coords = vector3(2972.374, 2983.273, 88.794) },
		{ id = 8,  coords = vector3(2978.499, 2992.683, 87.506) },
		{ id = 9,  coords = vector3(2983.067, 3006.238, 89.416) },
		{ id = 10, coords = vector3(2989.504, 3018.260, 89.303) },
		{ id = 11, coords = vector3(3000.554, 3031.342, 90.469) },
		{ id = 12, coords = vector3(3013.113, 3038.370, 92.252) },
		{ id = 13, coords = vector3(3045.072, 3034.309, 91.494) },
		{ id = 14, coords = vector3(3059.861, 3018.096, 91.376) },
		{ id = 15, coords = vector3(3073.169, 3008.398, 95.435) },
		{ id = 16, coords = vector3(3082.868, 2983.443, 92.631) },
		{ id = 17, coords = vector3(3083.505, 2974.740, 92.534) },
		{ id = 18, coords = vector3(3088.864, 2968.161, 93.399) },
		{ id = 19, coords = vector3(3090.117, 2939.537, 93.902) },
		{ id = 20, coords = vector3(3085.635, 2920.477, 93.381) },
	},
	{ -- Zone 4
		{ id = 1,  coords = vector3(2985.130, 2707.875, 54.994) },
		{ id = 2,  coords = vector3(2982.273, 2699.220, 55.827) },
		{ id = 3,  coords = vector3(2968.980, 2693.589, 54.772) },
		{ id = 4,  coords = vector3(2957.219, 2692.233, 55.364) },
		{ id = 5,  coords = vector3(2935.035, 2711.480, 54.301) },
		{ id = 6,  coords = vector3(2916.866, 2741.743, 54.344) },
		{ id = 7,  coords = vector3(2905.849, 2757.351, 53.693) },
		{ id = 8,  coords = vector3(2899.150, 2764.472, 53.772) },
		{ id = 9,  coords = vector3(2884.477, 2796.901, 56.040) },
		{ id = 10, coords = vector3(2874.509, 2772.755, 59.852) },
		{ id = 11, coords = vector3(2889.584, 2750.469, 64.111) },
		{ id = 12, coords = vector3(2895.904, 2743.068, 63.588) },
		{ id = 13, coords = vector3(2908.053, 2730.871, 63.626) },
		{ id = 14, coords = vector3(2917.821, 2710.271, 63.943) },
		{ id = 15, coords = vector3(2924.810, 2703.965, 64.443) },
		{ id = 16, coords = vector3(2933.103, 2690.344, 66.854) },
		{ id = 17, coords = vector3(2938.128, 2682.258, 64.369) },
		{ id = 18, coords = vector3(2951.314, 2678.136, 63.929) },
		{ id = 19, coords = vector3(2979.940, 2680.500, 65.257) },
		{ id = 20, coords = vector3(2988.109, 2686.097, 65.589) },
	},
	{ -- Zone 5
		{ id = 1,  coords = vector3(2983.771, 2959.722, 79.222) },
		{ id = 2,  coords = vector3(3000.422, 2970.566, 75.890) },
		{ id = 3,  coords = vector3(3008.430, 2982.145, 74.070) },
		{ id = 4,  coords = vector3(3018.553, 2994.703, 72.448) },
		{ id = 5,  coords = vector3(3027.995, 2996.917, 72.641) },
		{ id = 6,  coords = vector3(3041.438, 2979.969, 74.375) },
		{ id = 7,  coords = vector3(3048.038, 2960.285, 71.745) },
		{ id = 8,  coords = vector3(3048.168, 2937.676, 69.885) },
		{ id = 9,  coords = vector3(3046.663, 2928.586, 70.100) },
		{ id = 10, coords = vector3(3044.607, 2912.102, 70.978) },
		{ id = 11, coords = vector3(3027.494, 2887.198, 74.306) },
		{ id = 12, coords = vector3(3022.800, 2870.059, 75.364) },
		{ id = 13, coords = vector3(3009.044, 2869.983, 73.367) },
		{ id = 14, coords = vector3(3026.088, 2850.535, 72.727) },
		{ id = 15, coords = vector3(3041.110, 2822.618, 71.250) },
		{ id = 16, coords = vector3(3049.218, 2812.666, 69.271) },
		{ id = 17, coords = vector3(3055.347, 2801.704, 69.220) },
		{ id = 18, coords = vector3(3057.002, 2782.756, 69.188) },
		{ id = 19, coords = vector3(3056.146, 2768.567, 67.652) },
		{ id = 20, coords = vector3(3062.535, 2755.198, 64.389) },
	},
}

-- ====================================================================================
--                                   HELPER FUNCTIONS
-- ====================================================================================

local function GenerateNodes(source)
	local nodes = {}
	local template = deepcopy(_miningNodes[math.random(#_miningNodes)])

	if not _antiDouche[source] then
		_antiDouche[source] = true

		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local repLevel = exports['ocrp-characters']:RepGetLevel(source, "Mining") or 0
		local calcLvl = math.max(1, repLevel)

		local heCount = 0
		local luck = math.random(100)
		local ultra = math.random(1000000)

		-- Determine High-End Ore Count
		if ultra == 1000000 then
			heCount = 15
			exports['ocrp-base']:LoggerWarn("Labor",
				string.format("%s %s (%s) Got 1 in a million 15 HE ore node job", char:GetData("First"),
					char:GetData("Last"), char:GetData("SID")), {
					console = true,
					file = true,
					database = true,
					discord = { embed = true },
				})
		elseif luck == 100 then
			heCount = 2
		elseif luck >= (100 - _repHEChance[calcLvl]) then
			heCount = 1
		end

		-- Insert High-End Ores
		for i = 1, heCount do
			if #template > 0 then
				local id = math.random(#template)
				table.insert(nodes, {
					ore = _heOres[math.random(#_heOres)],
					location = template[id].coords,
					luck = 1,
				})
				table.remove(template, id)
			end
		end

		-- Insert Valuable Ores based on Level
		if #template > 0 then
			local nCount = math.min(calcLvl, #template)
			for i = 1, nCount do
				local id = math.random(#template)
				table.insert(nodes, {
					ore = _valOres[math.random(#_valOres)],
					location = template[id].coords,
					luck = 1,
				})
				table.remove(template, id)
			end
		end
	end

	-- Fill remaining nodes with Standard Ores
	if #template > 0 then
		for k, v in ipairs(template) do
			table.insert(nodes, {
				ore = _ores[math.random(#_ores)],
				location = v.coords,
				luck = math.random(100),
			})
		end
	end

	return nodes
end

local function GetCooldown(source)
	local char = exports['ocrp-characters']:FetchCharacterSource(source)
	if not char then return false end

	local SID = char:GetData("SID")
	if not _jobCooldowns[SID] then return false end

	local elapsed = os.time() - _jobCooldowns[SID]
	local timeLeft = COOLDOWN_TIME - elapsed

	if timeLeft <= 0 then
		_jobCooldowns[SID] = nil
		return false
	end

	local minutes = math.floor(timeLeft / 60)
	local seconds = timeLeft % 60
	exports['ocrp-hud']:Notification(source, "error",
		string.format("Mining job on cooldown! Wait %02d:%02d", minutes, seconds))

	return true
end

-- ====================================================================================
--                                   SERVER CALLBACKS
-- ====================================================================================

AddEventHandler("Labor:Server:Startup", function()
	exports["ocrp-base"]:RegisterServerCallback("Mining:SellStone", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local count = exports.ox_inventory:ItemsGetCount(char:GetData("SID"), 1, "crushedrock")

		if (count or 0) > 0 then
			if exports.ox_inventory:Remove(char:GetData("SID"), 1, "crushedrock", count) then
				exports['ocrp-finance']:WalletModify(source, (5 * count))
				cb(true)
			else
				exports['ocrp-hud']:Notification(source, "error", "Unable To Remove Crushed Rock")
				cb(false)
			end
		else
			exports['ocrp-hud']:Notification(source, "error", "You Have No Crushed Rock")
			cb(false)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Mining:SellGem", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local repLvl = exports['ocrp-characters']:RepGetLevel(source, _JOB)

		if _gems[data] and _gems[data].level <= repLvl then
			local itemData = exports.ox_inventory:ItemsGetData(data)
			if itemData then
				local count = exports.ox_inventory:ItemsGetCount(char:GetData("SID"), 1, data)

				if count > 0 then
					local totalPayout = 0
					for i = 1, count do
						local item = exports.ox_inventory:ItemsGetFirst(char:GetData("SID"), data, 1)
						if item then
							local payout = itemData.price * ((item.MetaData.Quality / 100) - _payoutCuts[repLvl])
							if payout <= 0 then payout = 100 end

							if exports.ox_inventory:Remove(char:GetData("SID"), 1, data, 1) then
								totalPayout = math.ceil(totalPayout + payout)
							end
						end
					end

					exports['ocrp-finance']:BalanceDeposit(
						exports['ocrp-finance']:AccountsGetPersonal(char:GetData("SID")).Account,
						totalPayout,
						{
							type = "deposit",
							title = "Gems Sale",
							description = string.format("Sold %s x%s", itemData.label, count),
							data = { gem = data, repLvl = repLvl }
						}
					)
					exports['ocrp-hud']:Notification(source, "info",
						string.format("$%s Has Been Deposited Into Your Account", totalPayout))
				else
					exports['ocrp-hud']:Notification(source, "error",
						string.format("You Don't Have Any %s's", itemData.label))
				end
			end
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Mining:StartJob", function(source, data, cb)
		if _mining[_joiners[source]] and _mining[_joiners[source]].state == 0 then
			_mining[_joiners[source]].nodes = GenerateNodes(_joiners[source])
			-- print("This Groups", _Groups, json.encode(_Groups))
			exports['ocrp-labor']:StartOffer(_joiners[source], _JOB, "Mine Ore Nodes", 20)
			exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
				string.format("Mining:Client:%s:Startup", _joiners[source]), _mining[_joiners[source]].nodes)
			_mining[_joiners[source]].state = 1
			cb(true)
		else
			cb(false)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Mining:Server:MineNode", function(source, data, cb)
		math.randomseed(GetGameTimer())

		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local charTempJob = char:GetData("TempJob")
		local charSid = char:GetData("SID")
		local joinerID = _joiners[source]

		local skill = data.skill or nil
		local skillDiff = 1
		if skill then
			skillDiff = skill.multiplier.difficulty
		end


		if charTempJob == _JOB and joinerID and _mining[joinerID] then
			if _mining[joinerID].state == 1 then
				for i = #_mining[joinerID].nodes, 1, -1 do
					local node = _mining[joinerID].nodes[i]
					if node then
						local nodeLoc = vector3(node.location.x, node.location.y, node.location.z)
						local dataLoc = vector3(data.location.x, data.location.y, data.location.z)
						local nodeOreItem = node.ore.item or "Generic Ore"
						local nodeOreCount = node.ore.count or 0

						if nodeLoc == dataLoc then
							-- 1. Give Crushed Rock
							exports.ox_inventory:AddItem(charSid, "crushedrock", math.random(8), {}, 1)

							-- 2. Determine Loot
							local luck = math.random(100) * skillDiff
							if luck > 100 then luck = 100 end

							if nodeOreItem then
								-- Specific Ore Logic
								if (data.failed and luck <= 3) or (luck <= 15) or (not data.failed and node.luck <= 10) then
									local amt = (nodeOreCount > 1) and math.random(nodeOreCount) or 1
									exports.ox_inventory:AddItem(charSid, nodeOreItem, amt, {}, 1)
								end
							else
								-- Random Gem Logic
								if (data.failed and luck <= 3) or (luck <= 5) or (not data.failed and node.luck <= 10) then
									exports.ox_inventory:LootCustomWeightedSetWithCount({
										{ 30, { name = "amethyst", max = 1 } },
										{ 30, { name = "citrine", max = 1 } },
										{ 40, { name = "opal", max = 1 } },
									}, charSid, 1)
								end
							end

							-- 3. Update Job State
							exports['ocrp-labor']:SendWorkgroupEvent(joinerID,
								string.format("Mining:Client:%s:RemoveNode", joinerID), node.location)

							if exports['ocrp-labor']:UpdateOffer(joinerID, _JOB, 1, false) then
								_antiDouche[joinerID] = false
							elseif not _mining[joinerID].nodes or #_mining[joinerID].nodes == 0 then
								_antiDouche[joinerID] = false
								-- print("Finish Job")
								exports['ocrp-labor']:ManualFinishOffer(joinerID, _JOB)
							else
								table.remove(_mining[joinerID].nodes, i)
							end

							return
						end
					else
						-- Fallback cleanup if node list is empty/invalid
						if not _mining[joinerID].nodes or #_mining[joinerID].nodes == 0 then
							_antiDouche[joinerID] = false
							-- print('[Second] Finish Job')
							exports['ocrp-labor']:ManualFinishOffer(joinerID, _JOB)
						else
							exports['ocrp-hud']:Notification(source, "error", "Invalid Node")
						end
					end
				end
			else
				exports['ocrp-hud']:Notification(source, "error", "Not Currently Requested To Mine Nodes")
			end
		else
			exports['ocrp-hud']:Notification(source, "error", "Incorrect Job")
		end
	end)
end)

-- ====================================================================================
--                                   JOB EVENTS
-- ====================================================================================

AddEventHandler("Mining:Server:OnDuty", function(joiner, members, isWorkgroup)
	_joiners[joiner] = joiner
	_mining[joiner] = {
		joiner = joiner,
		isWorkgroup = isWorkgroup,
		started = os.time(),
		state = 0,
	}

	local char = exports['ocrp-characters']:FetchCharacterSource(joiner)
	char:SetData("TempJob", _JOB)
	exports['ocrp-phone']:NotificationAdd(joiner, "Job Activity", "You started a job", os.time(), 6000, "labor", {})
	TriggerClientEvent("Mining:Client:OnDuty", joiner, joiner, os.time())

	exports['ocrp-labor']:TaskOffer(joiner, _JOB, "Talk To The Foreman")

	if #members > 0 then
		for _, v in ipairs(members) do
			_joiners[v.ID] = joiner
			local member = exports['ocrp-characters']:FetchCharacterSource(v.ID)
			member:SetData("TempJob", _JOB)
			exports['ocrp-phone']:NotificationAdd(v.ID, "Job Activity", "You started a job", os.time(), 6000, "labor", {})
			TriggerClientEvent("Mining:Client:OnDuty", v.ID, joiner, os.time())
		end
	end
end)

AddEventHandler("Mining:Server:OffDuty", function(source, joiner)
	_joiners[source] = nil
	TriggerClientEvent("Mining:Client:OffDuty", source)
end)

AddEventHandler("Mining:Server:FinishJob", function(joiner)
	local leaderSource = tonumber(joiner)
	if not leaderSource then return end

	local group = nil
	for _, g in ipairs(_Groups or {}) do
		if g.Creator and g.Creator.ID == leaderSource then
			group = g
			break
		end
	end

	local now = os.time()
	local cooldownSIDs = {}

	-- Gather SIDs for cooldown
	if group then
		if group.Creator and group.Creator.SID then cooldownSIDs[group.Creator.SID] = true end
		if group.Members then
			for _, member in ipairs(group.Members) do
				if member.SID then cooldownSIDs[member.SID] = true end
			end
		end
	else
		local leaderChar = exports['ocrp-characters']:FetchCharacterSource(leaderSource)
		if leaderChar then cooldownSIDs[leaderChar:GetData("SID")] = true end
	end

	-- Apply Cooldowns
	for sid in pairs(cooldownSIDs) do
		_jobCooldowns[sid] = now
	end

	_mining[joiner] = nil
end)

AddEventHandler('onResourceStart', function(resourceName)
	if GetCurrentResourceName() ~= resourceName then return end
	Wait(2000)

	local now = os.time()
	for SID, finishTime in pairs(_jobCooldowns) do
		if now - finishTime > COOLDOWN_TIME then
			_jobCooldowns[SID] = nil -- Fixed: Clear only specific expired cooldowns, not the whole table
		end
	end
end)

exports('GetMiningCooldowns', function(source)
	return GetCooldown(source)
end)
