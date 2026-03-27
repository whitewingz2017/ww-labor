local _JOB = "Fishing"
local _joiners = {}
local _fishing = {}

local _fishingCooldowns = {}
local _jobCooldowns = {}      -- [SID] = os.time() when they finished the job
local COOLDOWN_TIME = 90 * 60 -- 15 minutes in seconds

AddEventHandler("Labor:Server:Startup", function()
	RegisterFishingItems()

	exports["ocrp-base"]:RegisterServerCallback("Fishing:Catch", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local charSid = char:GetData("SID")

		if char and data?.toolUsed and data?.zone and data?.difficulty and _fishingZoneBasicBait[data.zone] and (not _fishingCooldowns[source] or _fishingCooldowns[source] <= GetGameTimer()) then
			local toolUsedCount = exports.ox_inventory:ItemsGetCount(charSid, 1,
				"fishing_" .. data.toolUsed) or 0
			local correctBaitCount = exports.ox_inventory:ItemsGetCount(charSid, 1,
				_fishingZoneBasicBait[data.zone]) or 0
			local lootTable = {}

			if toolUsedCount > 0 and data.difficulty > 0 then
				local fishLoot = GetFishingLootForZone(data.toolUsed, data.zone)
				local filteredLoot = {}

				for k, v in ipairs(fishLoot) do
					if data.difficulty >= v[3] and (not v[4] or (v[4] and correctBaitCount > 0)) and (not v[5] or (v[5] and data.toolUsed == "net")) then
						table.insert(filteredLoot, v)
					end
				end

				if #filteredLoot > 0 then
					local lootItem = exports.ox_inventory:LootCustomWeightedSetWithCount(filteredLoot, 0, 0, true)
					if lootItem then
						if FishingConfig.FishItems[lootItem.name] then
							if char:GetData("TempJob") == _JOB and _joiners[source] ~= nil and _fishing[_joiners[source]] ~= nil and (_fishing[_joiners[source]].tool == data.toolUsed) then
								if exports['ocrp-labor']:UpdateOffer(_joiners[source], _JOB, lootItem.count, true) then
									_fishing[_joiners[source]].state = 2
									_jobCooldowns[charSid] = os.time()
									isCooldown = true
									exports['ocrp-labor']:SendWorkgroupEvent(
										_joiners[source],
										string.format("Fishing:Client:%s:FinishJob", _joiners[source])
									)
									exports['ocrp-labor']:ManualFinishOffer(_joiners[source], _JOB)
								end
							end

							if exports.ox_inventory:ItemsHas(charSid, 1, _fishingZoneBasicBait[data.zone], 1) then
								exports.ox_inventory:Remove(charSid, 1,
									_fishingZoneBasicBait[data.zone], 1)
							end
						end

						exports.ox_inventory:AddItem(charSid, lootItem.name, lootItem.count, {}, 1)

						if lootItem.count > 0 then
							local hasToolItem = exports.ox_inventory:ItemsGetFirst(char:GetData("SID"),
								"fishing_" .. data
								.toolUsed, 1)
							local mult = 6
							if data.toolUsed == "net" then
								mult = 3
							end

							if hasToolItem then
								local toolData = exports.ox_inventory:ItemsGetData(hasToolItem.Name)
								local randomDeducted = math.random(1, 5) / 10
								local newDurability = hasToolItem.CreateDate - randomDeducted

								if hasToolItem.CreateDate <= 0 then
									exports.ox_inventory:RemoveId(char:GetData("SID"), 1, hasToolItem)
								else
									exports.ox_inventory:SetDurability(source, hasToolItem.Slot, newDurability)
									-- exports.ox_inventory:SetItemCreateDate(
									-- 	hasToolItem.id,
									-- 	newValue
									-- )
								end
							end
						end
					end

					_fishingCooldowns[source] = GetGameTimer() + 20000

					cb(true)
				else
					cb(false)
				end
			else
				cb(false, true)
			end
		else
			cb(false, true)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Fishing:Sell", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)

		local itemData = exports.ox_inventory:ItemsGetData(data)
		if char and itemData then
			local count = exports.ox_inventory:ItemsGetCount(char:GetData("SID"), 1, itemData.name) or 0
			if (count) > 0 then
				if exports.ox_inventory:Remove(char:GetData("SID"), 1, itemData.name, count) then
					if Player(char:GetData('Source')).state.onDuty == 'police' or Player(char:GetData('Source')).state.onDuty == 'ems' then
						exports['ocrp-hud']:Notification(source, "success",
							"Thanks for the donation! No money for you kek")
					else
						exports['ocrp-finance']:WalletModify(source, itemData.price * count)
					end
				end
			else
				exports['ocrp-hud']:Notification(source, "error", "You Have No " .. itemData.label)
			end
		end
	end)
end)

function RegisterFishingItems()
	exports.ox_inventory:RegisterUse("fishing_rod", "Labor", function(source, itemData)
		if _joiners[source] and _fishing[_joiners[source]] ~= nil and _fishing[_joiners[source]].state == 0 then
			_fishing[_joiners[source]].state = 1
			_fishing[_joiners[source]].tool = "rod"
			exports['ocrp-labor']:StartOffer(_joiners[source], _JOB, "Catch Fish", 20)
			exports['ocrp-labor']:SendWorkgroupEvent(
				_joiners[source],
				string.format("Fishing:Client:%s:Startup", _joiners[source])
			)
		end

		TriggerClientEvent("Fishing:Client:StartFishing", source, "rod")
	end)

	exports.ox_inventory:RegisterUse("fishing_net", "Labor", function(source, itemData)
		local repLvl = exports['ocrp-characters']:RepGetLevel(source, _JOB)

		if repLvl < 3 then
			exports['ocrp-hud']:Notification(source, "error",
				"Your Net is Tangled and You Don't Know What to Do...")
			return
		end

		if _joiners[source] and _fishing[_joiners[source]] ~= nil and _fishing[_joiners[source]].state == 0 then
			_fishing[_joiners[source]].state = 1
			_fishing[_joiners[source]].tool = "net"
			exports['ocrp-labor']:StartOffer(_joiners[source], _JOB, "Catch Fish", 30)
			exports['ocrp-labor']:SendWorkgroupEvent(
				_joiners[source],
				string.format("Fishing:Client:%s:Startup", _joiners[source])
			)
		end

		TriggerClientEvent("Fishing:Client:StartFishing", source, "net")
	end)

	exports.ox_inventory:RegisterUse("fishing_boot", "Fishing", function(source, item)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)

		if char and exports.ox_inventory:Remove(char:GetData("SID"), 1, item.Name, 1) then
			exports.ox_inventory:LootCustomWeightedSetWithCount({
				{ 35, { name = "scrapmetal", min = 1, max = 2 } },
				{ 20, { name = "rubber", min = 1, max = 3 } },
				{ 15, { name = "goldcoins", min = 3, max = 7 } },
				{ 1,  { name = "diamond", min = 1, max = 1 } },
				{ 1,  { name = "opal", min = 1, max = 1 } },
				{ 10, { name = "ring", min = 2, max = 3 } },
			}, char:GetData("SID"), 1)
		end
	end)

	exports.ox_inventory:RegisterUse("fishing_chest", "Fishing", function(source, item)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		if char and exports.ox_inventory:Remove(char:GetData("SID"), 1, item.Name, 1) then
			exports.ox_inventory:LootCustomWeightedSetWithCount({
				{ 35, { name = "goldcoins", min = 7, max = 15 } },
				{ 25, { name = "ring", min = 6, max = 12 } },
				{ 18, { name = "goldbar", min = 1, max = 3 } },
				{ 13, { name = "house_art", min = 1, max = 1 } },
				{ 9,  { name = "opal", min = 1, max = 2 } },
				{ 7,  { name = "valuegoods", min = 1, max = 1 } },
				{ 1,  { name = "diamond", min = 1, max = 1 } },
				{ 5,  { name = "amethyst", min = 1, max = 2 } },
			}, char:GetData("SID"), 1)
		end
	end)
end

AddEventHandler("Fishing:Server:OnDuty", function(joiner, members, isWorkgroup)
	_joiners[joiner] = joiner
	_fishing[joiner] = {
		joiner = joiner,
		isWorkgroup = isWorkgroup,
		started = os.time(),
		state = 0,
	}

	local char = exports['ocrp-characters']:FetchCharacterSource(joiner)
	char:SetData("TempJob", _JOB)
	exports['ocrp-phone']:NotificationAdd(joiner, "Job Activity", "You started a job", os.time(), 6000, "labor",
		{})
	TriggerClientEvent("Fishing:Client:OnDuty", joiner, joiner, os.time())

	exports['ocrp-labor']:TaskOffer(joiner, _JOB, "Buy Fishing Equipment & Start Fishing")
	if #members > 0 then
		for k, v in ipairs(members) do
			_joiners[v.ID] = joiner
			local member = exports['ocrp-characters']:FetchCharacterSource(v.ID)
			member:SetData("TempJob", _JOB)
			exports['ocrp-phone']:NotificationAdd(v.ID, "Job Activity", "You started a job", os.time(), 6000,
				"labor", {})
			TriggerClientEvent("Fishing:Client:OnDuty", v.ID, joiner, os.time())
		end
	end
end)

RegisterNetEvent('ox_inventory:ready', function()
	if GetResourceState(GetCurrentResourceName()) == 'started' then
		RegisterFishingItems()
	end
end)

AddEventHandler("Fishing:Server:OffDuty", function(source, joiner)
	_joiners[source] = nil
	TriggerClientEvent("Fishing:Client:OffDuty", source)
end)

AddEventHandler("Fishing:Server:FinishJob", function(joiner)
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

	if group then
		if group.Creator and group.Creator.SID then
			cooldownSIDs[group.Creator.SID] = true
		end

		if group.Members then
			for _, member in ipairs(group.Members) do
				if member.SID then
					cooldownSIDs[member.SID] = true
				end
			end
		end
	else
		local leaderChar = exports['ocrp-characters']:FetchCharacterSource(leaderSource)
		if leaderChar then
			cooldownSIDs[leaderChar:GetData("SID")] = true
		end
	end

	for sid in pairs(cooldownSIDs) do
		_jobCooldowns[sid] = now
	end

	_fishing[joiner] = nil
end)


AddEventHandler('onResourceStop', function(resourceName)
	if GetCurrentResourceName() ~= resourceName then return end

	Wait(2000) -- give FiveM a second to load everything
	local now = os.time()
	for SID, finishTime in pairs(_jobCooldowns) do
		if now - finishTime > COOLDOWN_TIME then
			_jobCooldowns = nil
		end
	end
end)

AddEventHandler('onResourceStart', function(resourceName)
	if GetCurrentResourceName() ~= resourceName then return end

	Wait(2000) -- give FiveM a second to load everything
	local now = os.time()
	for SID, finishTime in pairs(_jobCooldowns) do
		if now - finishTime > COOLDOWN_TIME then
			_jobCooldowns = nil
		end
	end
end)

local function gettingCooldown(joiner)
	local char = exports['ocrp-characters']:FetchCharacterSource(joiner)
	local SID = char:GetData("SID")
	-- CHECK COOLDOWN
	local status
	if _jobCooldowns[SID] then
		local timeLeft = COOLDOWN_TIME - (os.time() - _jobCooldowns[SID])
		if timeLeft > 0 then
			local minutes = math.floor(timeLeft / 60)
			local seconds = timeLeft % 60
			exports['ocrp-hud']:Notification(joiner, "error",
				string.format("Fishing job on cooldown! Wait %02d:%02d", minutes, seconds)
			)
			status = true
		else
			_jobCooldowns[SID] = nil -- cooldown expired
			status = false
		end
	end
	return status
end

exports('GetFishingCooldowns', function(joiner)
	return gettingCooldown(joiner)
end)
