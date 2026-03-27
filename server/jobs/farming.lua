local _JOB = "Farming"

local _joiners = {}
local _farming = {}
local _jobCooldowns = {}   -- [SID] = os.time() when they finished the job
local COOLDOWN_TIME = 35 * 60   -- 15 minutes in seconds
local isCooldown = false

AddEventHandler("Labor:Server:Startup", function()
	exports["ocrp-base"]:RegisterServerCallback("Farming:StartJob", function(source, data, cb)
		if _farming[data] ~= nil and _farming[data].state == 0 then
			local randJob = math.random(#availableJobs)

			_farming[data].job = deepcopy(availableJobs[randJob])
			_farming[data].jobs = deepcopy(availableJobs)
			_farming[data].tasks = 0
			_farming[data].nodes =
				deepcopy(availableJobs[randJob].locationSets[math.random(#availableJobs[randJob].locationSets)])

			table.remove(_farming[data].jobs, randJob)
			_farming[data].job.locationSets = nil

			exports['ocrp-labor']:StartOffer(data, _JOB, _farming[data].job.objective, #_farming[data].nodes)
			exports['ocrp-labor']:SendWorkgroupEvent(
				data,
				string.format("Farming:Client:%s:Startup", data),
				_farming[data].nodes,
				_farming[data].job.action,
				_farming[data].job.durationBase,
				_farming[data].job.animation
			)

			_farming[data].state = 1
			cb(true)
		else
			cb(false)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Farming:CompleteNode", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		if char:GetData("TempJob") == _JOB and _joiners[source] ~= nil and _farming[_joiners[source]] ~= nil then
			for k, v in ipairs(_farming[_joiners[source]].nodes) do
				if v.id == data then
					exports.ox_inventory:LootCustomSetWithCount(_farming[_joiners[source]].job.loot,
						source, 1)
					exports['ocrp-labor']:SendWorkgroupEvent(
						_joiners[source],
						string.format("Farming:Client:%s:Action", _joiners[source]),
						data
					)
					table.remove(_farming[_joiners[source]].nodes, k)
					if exports['ocrp-labor']:UpdateOffer(_joiners[source], _JOB, 1, true) then
						_farming[_joiners[source]].tasks = _farming[_joiners[source]].tasks + 1

						if _farming[_joiners[source]].tasks < 2 then
							local randJob = math.random(#_farming[_joiners[source]].jobs)
							_farming[_joiners[source]].job = deepcopy(_farming[_joiners[source]].jobs[randJob])
							_farming[_joiners[source]].nodes = deepcopy(
								_farming[_joiners[source]].job.locationSets[math.random(
									#_farming[_joiners[source]].job.locationSets
								)]
							)
							table.remove(_farming[_joiners[source]].jobs, randJob)
							_farming[_joiners[source]].job.locationSets = nil
							exports['ocrp-labor']:StartOffer(
								_joiners[source],
								_JOB,
								_farming[_joiners[source]].job.objective,
								#_farming[_joiners[source]].nodes
							)
							exports['ocrp-labor']:SendWorkgroupEvent(
								_joiners[source],
								string.format("Farming:Client:%s:NewTask", _joiners[source]),
								_farming[_joiners[source]].nodes,
								_farming[_joiners[source]].job.action,
								_farming[_joiners[source]].job.durationBase,
								_farming[_joiners[source]].job.animation
							)
						else
							exports['ocrp-labor']:SendWorkgroupEvent(
								_joiners[source],
								string.format("Farming:Client:%s:EndFarming", _joiners[source])
							)
							_farming[_joiners[source]].state = 2
							exports['ocrp-labor']:TaskOffer(_joiners[source], _JOB, "Return To The Farm Supervisor")
						end
					end
					return
				end
			end
		end
	end)

	-- exports["ocrp-base"]:RegisterServerCallback("Farming:TurnIn", function(source, data, cb)
	-- 	local char = exports['ocrp-characters']:FetchCharacterSource(source)
	-- 	if
	-- 		char:GetData("TempJob") == _JOB
	-- 		and _joiners[source] ~= nil
	-- 		and _farming[_joiners[source]] ~= nil
	-- 		and _farming[_joiners[source]].state == 2
	-- 	then
	-- 		local SID = char:GetData("SID")
	-- 		_jobCooldowns[SID] = os.time()
	-- 		isCooldown = true
	-- 		_farming[_joiners[source]].state = 3
	-- 		print("FINISH")
	-- 		exports['ocrp-labor']:ManualFinishOffer(_joiners[source], _JOB)
	-- 		cb(true)
	-- 	else
	-- 		exports['ocrp-hud']:Notification(source, "error", "Unable To Turn In Farm")
	-- 		cb(false)
	-- 	end
	-- end)
	exports["ocrp-base"]:RegisterServerCallback("Farming:TurnIn", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		if
			char:GetData("TempJob") == _JOB
			and _joiners[source] ~= nil
			and _farming[_joiners[source]] ~= nil
			and _farming[_joiners[source]].state == 2
		then
			local leaderSource = _joiners[source]  -- this is the joiner/leader
			local now = os.time()

			-- Find the group (same logic as previous jobs)
			local group = nil
			for _, g in ipairs(_Groups or {}) do
				if g.Creator and g.Creator.ID == leaderSource and g.Job == _JOB then
					group = g
					break
				end
			end

			local cooldownSIDs = {}

			if group then
				-- Leader
				if group.Creator and group.Creator.SID then
					cooldownSIDs[group.Creator.SID] = true
				end
				-- Members
				if group.Members then
					for _, member in ipairs(group.Members) do
						if member.SID then
							cooldownSIDs[member.SID] = true
						end
					end
				end
			else
				-- Fallback: solo player
				cooldownSIDs[char:GetData("SID")] = true
			end

			-- Apply cooldown to all
			for sid in pairs(cooldownSIDs) do
				_jobCooldowns[sid] = now
			end

			-- Optional: notify group members (if you want)
			-- for sid in pairs(cooldownSIDs) do
			--     local src = -- function to get source from SID if you have one
			--     if src then
			--         exports['ocrp-hud']:Notification(src, "info", "Farming job completed – group cooldown started")
			--     end
			-- end

			_farming[leaderSource].state = 3
			print("FINISH - Group cooldown applied")
			exports['ocrp-labor']:ManualFinishOffer(leaderSource, _JOB)
			cb(true)
		else
			exports['ocrp-hud']:Notification(source, "error", "Unable To Turn In Farm")
			cb(false)
		end
	end)
end)

AddEventHandler("Farming:Server:OnDuty", function(joiner, members, isWorkgroup)
	_joiners[joiner] = joiner
	_farming[joiner] = {
		joiner = joiner,
		isWorkgroup = isWorkgroup,
		started = os.time(),
		state = 0,
	}

	local char = exports['ocrp-characters']:FetchCharacterSource(joiner)
	char:SetData("TempJob", _JOB)
	exports['ocrp-phone']:NotificationAdd(joiner, "Job Activity", "You started a job", os.time(), 6000, "labor",
		{})
	TriggerClientEvent("Farming:Client:OnDuty", joiner, joiner, os.time())

	exports['ocrp-labor']:TaskOffer(joiner, _JOB, "Speak With The Farm Supervisor")
	if #members > 0 then
		for k, v in ipairs(members) do
			_joiners[v.ID] = joiner

			local member = exports['ocrp-characters']:FetchCharacterSource(v.ID)
			member:SetData("TempJob", _JOB)
			exports['ocrp-phone']:NotificationAdd(v.ID, "Job Activity", "You started a job", os.time(), 6000,
				"labor", {})
			TriggerClientEvent("Farming:Client:OnDuty", v.ID, joiner, os.time())
		end
	end
end)

AddEventHandler("Farming:Server:OffDuty", function(source, joiner)
	_joiners[source] = nil
	TriggerClientEvent("Farming:Client:OffDuty", source)
end)

AddEventHandler("Farming:Server:FinishJob", function(joiner)
	_farming[joiner] = nil
end)


AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    Wait(2000)  -- give FiveM a second to load everything
	-- Clean expired cooldowns
    local now = os.time()
    for SID, finishTime in pairs(_jobCooldowns) do
        if now - finishTime > COOLDOWN_TIME then
            _jobCooldowns = nil
        end
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    Wait(2000)  -- give FiveM a second to load everything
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
        string.format("Farming job on cooldown! Wait %02d:%02d", minutes, seconds)
    )
    return true
end

exports('GetFarmingCooldowns', function(source)
    return gettingCooldown(source)
end)