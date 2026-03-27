local _JOB = "Salvaging"
local _joiners = {}
local _salvaging = {}
local _jobCooldowns = {}   -- [SID] = os.time() when they finished the job
local COOLDOWN_TIME = 30 * 60   -- 15 minutes in seconds
local isCooldown = false

local _rareLoot = {
	{ 25, { item = "lockpick", min = 1, max = 2 } },
}

local _benchFragment = {
	{ 1, { item = "mechanical_fragment1", min = 1, max = 1 } },
	{ 1, { item = "mechanical_fragment2", min = 1, max = 1 } },
	{ 1, { item = "mechanical_fragment3", min = 1, max = 1 } },
	{ 1, { item = "mechanical_fragment4", min = 1, max = 1 } },
	-- "electrical_fragment1",
	-- "electrical_fragment2",
	-- "electrical_fragment3",
	-- "electrical_fragment4",
}

local _lootTable = {
	{ 5,  { item = "heavy_glue", min = 1, max = 2 } },
	{ 10, { item = "electronic_parts", min = 1, max = 3 } },
	{ 10, { item = "ironbar", min = 1, max = 3 } },
	{ 15, { item = "scrapmetal", min = 1, max = 3 } },
	{ 18, { item = "plastic", min = 1, max = 3 } },
	{ 17, { item = "copperwire", min = 1, max = 3 } },
	{ 10, { item = "glue", min = 1, max = 3 } },
	{ 15, { item = "rubber", min = 1, max = 3 } },
}

local _deliveryLocs = {
	{ coords = vector3(751.675, 6459.170, 30.389),   heading = 63.946 },
	{ coords = vector3(-358.859, 6062.094, 30.500),  heading = 40.943 },
	{ coords = vector3(58.984, 2795.010, 56.878),    heading = 318.115 },
	{ coords = vector3(1332.288, 4381.922, 43.328),  heading = 163.755 },
	{ coords = vector3(-1143.611, 2672.218, 17.178), heading = 223.368 },
	{ coords = vector3(915.404, 3560.406, 32.805),   heading = 273.063 },
	{ coords = vector3(2909.706, 4471.410, 47.136),  heading = 135.970 },
	{ coords = vector3(678.187, 73.964, 82.138),     heading = 264.695 },
	{ coords = vector3(1667.063, -62.022, 173.170),  heading = 252.920 },
}

AddEventHandler("Labor:Server:Startup", function()
	exports["ocrp-base"]:RegisterServerCallback("Salvaging:StartJob", function(source, data, cb)
		if _salvaging[data] ~= nil and _salvaging[data].state == 0 then
			exports['ocrp-labor']:StartOffer(data, _JOB, "Scrap Cars", 15)
			_salvaging[data].state = 1
			exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
				string.format("Salvaging:Client:%s:Startup", _joiners[source]))
			cb(true)
		else
			cb(false)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Salvaging:SalvageCar", function(source, datas, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local data = datas.entity
		local dataSkill = datas.skill
		if
			char:GetData("TempJob") == _JOB
			and _joiners[source] ~= nil
			and _salvaging[_joiners[source]] ~= nil
			and _salvaging[_joiners[source]].state == 1
		then
			if _salvaging[_joiners[source]].entities[data] == nil then
				_salvaging[_joiners[source]].entities[data] = false
			end

			if not _salvaging[_joiners[source]].entities[data] then
				_salvaging[_joiners[source]].entities[data] = true
				
				local luck = math.random(100)
				local partsCount = math.random(1, 5)

				local randomLoot = exports['ocrp-base']:UtilsWeightedRandom(_lootTable)
				-- _benchFragment
				local rareLoot = exports['ocrp-base']:UtilsWeightedRandom(_rareLoot)
				local benchFragment = exports['ocrp-base']:UtilsWeightedRandom(_benchFragment)

				local skill = dataSkill.skill
				if skill ~= nil then
					luck *= skill.multiplier.difficulty
					partsCount = exports['ocrp-base']:UtilsRound(partsCount / skill.multiplier.difficulty)

					if luck > 100 then
						luck = 100
					end

					if partsCount < 1 then
						partsCount = 1
					end
				end

				if luck <= 3 then
					exports.ox_inventory:AddItem(char:GetData("SID"), rareLoot.item, 1,
						{}, 1)
					exports.ox_inventory:AddItem(char:GetData("SID"), benchFragment.item, 1,
						{}, 1)
				elseif luck <= 25 then
					exports.ox_inventory:AddItem(char:GetData("SID"), randomLoot.item, math.random(randomLoot.max),
						{}, 1)
				end
				-- local luck = math.random(100)
				-- if luck == 100 then
				-- 	exports.ox_inventory:LootCustomSet(_highClassLoot, char:GetData("SID"), 1, math.random(5))
				-- elseif luck >= 75 then
				-- 	exports.ox_inventory:LootCustomSet(_lootTable, char:GetData("SID"), 1, math.random(10))
				-- end

				exports.ox_inventory:AddItem(char:GetData("SID"), "salvagedparts", partsCount, {}, 1)
				exports['ocrp-labor']:SendWorkgroupEvent(
					_joiners[source],
					string.format("Salvaging:Client:%s:Action", _joiners[source]),
					data
				)

				if exports['ocrp-labor']:UpdateOffer(_joiners[source], _JOB, 1, true) then
					_salvaging[_joiners[source]].state = 2
					exports['ocrp-labor']:SendWorkgroupEvent(
						_joiners[source],
						string.format("Salvaging:Client:%s:EndScrapping", _joiners[source])
					)
					exports['ocrp-labor']:TaskOffer(_joiners[source], _JOB, "Return To The Yard Manager")
				end
			end
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Salvaging:TriggerDelivery", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		if _salvaging[_joiners[source]].state == 2 then
			_salvaging[_joiners[source]].state = 3
			exports.ox_inventory:AddItem(char:GetData("SID"), "packaged_parts", 1, {}, 1)
			exports['ocrp-labor']:StartOffer(_joiners[source], _JOB, "Deliver Packaged Parts", 1)
			exports['ocrp-labor']:SendWorkgroupEvent(
				_joiners[source],
				string.format("Salvaging:Client:%s:StartDelivery", _joiners[source]),
				_deliveryLocs[math.random(#_deliveryLocs)]
			)
		else
			exports['ocrp-hud']:Notification(source, "error", "Not On That Step")
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Salvaging:EndDelivery", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		if
			char:GetData("TempJob") == _JOB
			and _joiners[source] ~= nil
			and _salvaging[_joiners[source]] ~= nil
			and _salvaging[_joiners[source]].state == 3
		then
			local SID = char:GetData("SID")
			_jobCooldowns[SID] = os.time()
			isCooldown = true
			local count = exports.ox_inventory:ItemsGetCount(char:GetData("SID"), 1, "packaged_parts")
			if (count or 0) > 0 then
				if exports.ox_inventory:Remove(char:GetData("SID"), 1, "packaged_parts", count) then
					_salvaging[_joiners[source]].state = 4
					exports['ocrp-labor']:ManualFinishOffer(_joiners[source], _JOB)
					cb(true)
				else
					exports['ocrp-hud']:Notification(source, "error",
						"Unable To Remove Packaged Parts")
					cb(false)
				end
			else
				exports['ocrp-hud']:Notification(source, "error", "You Have No Packaged Parts")
				cb(false)
			end
		else
			exports['ocrp-hud']:Notification(source, "error", "Unable To Turn In Packaged Parts")
			cb(false)
		end
	end)
end)

AddEventHandler("Salvaging:Server:OnDuty", function(joiner, members, isWorkgroup)
	_joiners[joiner] = joiner
	_salvaging[joiner] = {
		joiner = joiner,
		isWorkgroup = isWorkgroup,
		started = os.time(),
		entities = {},
		state = 0,
	}

	local char = exports['ocrp-characters']:FetchCharacterSource(joiner)
	char:SetData("TempJob", _JOB)
	exports['ocrp-phone']:NotificationAdd(joiner, "Job Activity", "You started a job", os.time(), 6000, "labor",
		{})
	TriggerClientEvent("Salvaging:Client:OnDuty", joiner, joiner, os.time())

	if #members > 0 then
		for k, v in ipairs(members) do
			_joiners[v.ID] = joiner
			local member = exports['ocrp-characters']:FetchCharacterSource(v.ID)
			member:SetData("TempJob", _JOB)
			exports['ocrp-phone']:NotificationAdd(v.ID, "Job Activity", "You started a job", os.time(), 6000,
				"labor", {})
			TriggerClientEvent("Salvaging:Client:OnDuty", v.ID, joiner, os.time())
		end
	end
	exports['ocrp-labor']:TaskOffer(joiner, _JOB, "Talk To The Yard Manager")
end)

AddEventHandler("Salvaging:Server:OffDuty", function(source, joiner)
	_joiners[source] = nil
	TriggerClientEvent("Salvaging:Client:OffDuty", source)
end)

AddEventHandler("Salvaging:Server:FinishJob", function(joiner)
    local leaderSource = tonumber(joiner)
    if not leaderSource then return end

    local group = nil
    for _, g in ipairs(_Groups or {}) do
        if g.Creator and g.Creator.ID == leaderSource and g.Job == _JOB then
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

    _salvaging[joiner] = nil

end)

AddEventHandler('onResourceStart', function(resourceName)
	if GetCurrentResourceName() ~= resourceName then return end

	Wait(2000) -- give FiveM a second to load everything

	-- Clean expired cooldowns
	local now = os.time()
	for SID, finishTime in pairs(_jobCooldowns) do
		if now - finishTime > COOLDOWN_TIME then
			_jobCooldowns = nil
		end
	end
end)

local function gettingCooldown(source)
    local char = exports['ocrp-characters']:FetchCharacterSource(source)
    if not char then return false end

    local SID = char:GetData("SID")
    if not _jobCooldowns[SID] then return false end

    local timeLeft = COOLDOWN_TIME - (os.time() - _jobCooldowns[SID])
    if timeLeft <= 0 then
        _jobCooldowns[SID] = nil
        return false
    end

    local minutes = math.floor(timeLeft / 60)
    local seconds = timeLeft % 60
    exports['ocrp-hud']:Notification(source, "error",
        string.format("Salvaging job on cooldown! Wait %02d:%02d", minutes, seconds)
    )

    return true
end

exports('GetSalvagingCooldowns', function(source)
    return gettingCooldown(source)
end)
