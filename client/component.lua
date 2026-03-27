
local jobPeds = {
    { -- Garbage Foreman
        id = "garbage_foreman",
        model = GetHashKey("s_m_y_garbage"),
        coords = vector3(-348.940, -1570.224, 24.228 + 1),
        heading = 340.561,
        distance = 2.5
    },
    { -- Hunting store
        id = "hunting_foreman",
		coords = vector3(-679.807, 5838.937, 17.331),
		heading = 227.201,
		model = `cs_hunter`,
        distance = 2.5
	},
    { -- Hunting Seller
        id = "hunting_seller",
		coords = vector3(991.803, -2140.584, 29.476),
		heading = 211.846,
		model = `cs_old_man1a`,
        distance = 2.5
	},
    -- { -- Salvaging Foreman
    --     id = "salvaging_foreman",
	-- 	coords = vector3(2369.771, 3157.132, 47.209),
	-- 	heading = 10.633,
	-- 	model = `s_m_y_construct_02`,
    --     distance = 2.5
	-- },
    -- add more peds here if needed
}

local spawnedPeds = {} -- We'll store all created ped handles here

AddEventHandler('onClientResourceStart', function(resource)
    print("Resource started: " .. resource, GetCurrentResourceName())
    if resource ~= GetCurrentResourceName() then
        return
    end
        print("Labor started...")
        for i,v in pairs(jobPeds) do 
            -- print('peds', i,v, v.model)
            local spawnPeds = exports['ocrp-npcs']:addNPC(v.id, v.model, v.coords, v.heading, v.distance)
            -- print('spawnpeds for id',spawnPeds.ped, json.encode(spawnPeds))
            addPedInteractions(v.id, spawnPeds.ped)
            exports['ocrp-base']:LoggerTrace("Labor", "Spawn Job Peds " )
            Wait(1000)
            TriggerEvent("Labor:Client:Setup")
        end
end)

function Draw3DText(x, y, z, text)
	local onScreen, _x, _y = World3dToScreen2d(x, y, z)
	local px, py, pz = table.unpack(GetGameplayCamCoords())

	SetTextScale(0.25, 0.25)
	SetTextFont(4)
	SetTextProportional(1)
	SetTextColour(255, 255, 255, 245)
	SetTextOutline(true)
	SetTextEntry("STRING")
	SetTextCentre(1)
	AddTextComponentString(text)
	DrawText(_x, _y)
end

function PedFaceCoord(pPed, pCoords)
	TaskTurnPedToFaceCoord(pPed, pCoords.x, pCoords.y, pCoords.z)

	Wait(100)

	while GetScriptTaskStatus(pPed, 0x574bb8f5) == 1 do
		Wait(0)
	end
end

AddEventHandler("Labor:Client:AcceptRequest", function(data)
	exports["ocrp-base"]:ServerCallback("Labor:AcceptRequest", data)
end)

AddEventHandler("Labor:Client:DeclineRequest", function(data)
	exports["ocrp-base"]:ServerCallback("Labor:DeclineRequest", data)
end)

exports('GetJobs', function()
	local p = promise.new()
	exports["ocrp-base"]:ServerCallback("Labor:GetJobs", {}, function(jobs)
		p:resolve(jobs)
	end)
	return Citizen.Await(p)
end)

exports('GetGroups', function()
	local p = promise.new()
	exports["ocrp-base"]:ServerCallback("Labor:GetGroups", {}, function(groups)
		p:resolve(groups)
	end)
	return Citizen.Await(p)
end)

exports('GetReputations', function()
	local p = promise.new()
	exports["ocrp-base"]:ServerCallback("Labor:GetReputations", {}, function(jobs)
		p:resolve(jobs)
	end)
	return Citizen.Await(p)
end)

-- Spawn all peds
local function SpawnJobPeds()
    for i, pedData in ipairs(jobPeds) do
		-- print(pedData.model,pedData.coords.x)
		-- RequestModel(pedData.model)
		-- while not HasModelLoaded(pedData.model) do
		-- 	Wait(100)
		-- end
        -- local ped = CreatePed(
        --     5, -- or 5, both work for static NPCs
        --     pedData.model,
        --     pedData.coords.x,
        --     pedData.coords.y,
        --     pedData.coords.z - 1.0, -- subtract 1.0 to avoid Z-floating
        --     pedData.heading,
        --     false,
        --     false
        -- )

        -- -- Make the ped static and invincible
        -- FreezeEntityPosition(ped, true)
        -- SetEntityInvincible(ped, true)
        -- SetBlockingOfNonTemporaryEvents(ped, true)
        -- SetPedFleeAttributes(ped, 0, false)
        -- SetPedCombatAttributes(ped, 17, true)
        -- SetPedCanRagdoll(ped, false)
        -- SetPedDiesWhenInjured(ped, false)
        -- SetEntityAsMissionEntity(ped, true, true)

        -- -- Optional: give default variation and disable seeing/hearing
        -- SetPedDefaultComponentVariation(ped)
        -- SetPedSeeingRange(ped, 0.0)
        -- SetPedHearingRange(ped, 0.0)

        -- Store the handle so we can delete it later
        -- table.insert(spawnedPeds, ped)

        -- No longer need the model in memory after all peds are created
        -- SetModelAsNoLongerNeeded(modelHash)
    end
end

-- Delete all spawned peds
local function DeleteJobPeds()
    for _, ped in ipairs(spawnedPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
    spawnedPeds = {}
end

-- CreateThread(function()
-- --function here
-- TriggerEvent('Characters:Client:Spawns')
-- end)

-- When resource starts
-- RegisterNetEvent("Characters:Client:Spawn", function()
-- -- AddEventHandler('onClientResourceStart', function(resourceName)
-- --     if GetCurrentResourceName() ~= resourceName then return end

--     -- Wait(1000)  -- give FiveM a second to load everything
--     for i,v in pairs(jobPeds) do 
--         print('peds', i,v, v.model)
--         exports['ocrp-npcs']:addNPC(v.id, v.model, v.coords, v.heading, v.distance)
--     end
-- 	-- local peds = exports['ocrp-npcs']:addNPC(GetHashKey("s_m_y_garbage"), vector3(-348.940, -1570.224, 25.228), 340.561)
--     exports['ocrp-base']:LoggerTrace("Labor", "Spawn Job Peds " )
-- end)

-- When resource stops (or is restarted)
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    DeleteJobPeds()
	exports['ocrp-base']:LoggerTrace("Labor", "^7Cleaned up all job peds")
    print("^1[Job Peds] ^7Cleaned up all job peds.")
end)