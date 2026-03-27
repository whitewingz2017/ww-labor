local _joiner = nil
local _working = false
local _blips = {}
local _state = nil
local eventHandlers = {}

local _localConfig = nil

local inMapAnim = false

local gms = {
	[581794674] = true,
	[-2041329971] = true,
	[-309121453] = true,
	[-913351839] = true,
	[-1885547121] = true,
	[-1915425863] = true,
	[-1833527165] = true,
	[2128369009] = true,
	[-124769592] = true,
	[-840216541] = true,
	[-461750719] = true,
	[930824497] = true,
	[1333033863] = true,
	[223086562] = true,
	[1109728704] = true,
	[-1286696947] = true,
	[-1942898710] = true,
	[509508168] = true,
	[-2073312001] = true,
	[627123000] = true,
	[-1595148316] = true,
	[435688960] = true,
}

local wepHash = `WEAPON_SNIPERRIFLE2`
local knifeHash = `WEAPON_KNIFE`
local wepEquipped = false
local wepBlocking = false

local _sellers = {
	{
		coords = vector3(991.803, -2140.584, 28.476),
		heading = 211.846,
		model = `cs_old_man1a`,
	},
}
-- -679.75, 5835.08, 17.33
local _huntingStore = vector3(-679.807, 5838.937, 16.331) --16.31

function Block()
	if wepBlocking then
		return
	end
	wepBlocking = true
	CreateThread(function()
		while LocalPlayer.state.loggedIn and wepEquipped do
			local ply = PlayerId()
			local ped = PlayerPedId()
			local ent = nil
			local aiming, ent = GetEntityPlayerIsFreeAimingAt(ply)
			local freeAiming = IsPlayerFreeAiming(ply)
			local et = GetEntityType(ent)
			if not freeAiming or IsPedAPlayer(ent) or et == 2 or (et == 1 and IsPedInAnyVehicle(ent)) then
				DisableControlAction(0, 24, true)
				DisableControlAction(0, 47, true)
				DisableControlAction(0, 58, true)
				DisablePlayerFiring(LocalPlayer.state.ped, true)
			end
			Wait(1)
		end
		wepBlocking = false
	end)
end

CreateThread(function()
	DecorRegister("HuntingSpawn", 2)
	DecorRegister("HuntingIllegal", 2)
	DecorRegister("BeingHarvested", 2)
	DecorRegister("HuntingHarvested", 2)

	while true do
		if LocalPlayer.state.loggedIn and Hud ~= nil then
			if GetSelectedPedWeapon(LocalPlayer.state.ped) == wepHash then
				wepEquipped = true
				Block()
			else
				wepEquipped = false
			end
		end
		Wait(1000)
	end
end)

local _baited = false
function StartBait(item, loc)
	if _baited then
		return
	end
	_baited = true

	local baitConf = _localConfig.Baits[item]
	CreateThread(function()
		local dist = 0
		while dist <= baitConf.distance and _baited and LocalPlayer.state.loggedIn do
			dist = #(vector3(LocalPlayer.state.myPos) - vector3(loc.x, loc.y, loc.z))
			Wait(500)
		end

		if _baited and LocalPlayer.state.loggedIn then
			exports["ocrp-hud"]:Notification("success", "You are far enough, wait and be alert!")
			local t = (1000 * 60 * math.random(1, baitConf.time))
			Wait(t)
			exports["ocrp-base"]:ServerCallback("Hunting:GenerateAnimal", item, function(r)
				if r ~= nil then
					SpawnAnimal(r, loc, baitConf)
					local spawnAnother = (1000 * 60 * 10)
					Wait(spawnAnother)
					if not _baited then
						exports["ocrp-hud"]:Notification("error", "Another animals smells your bait!")
						SpawnAnimal(r, loc, baitConf)
					end
				end
				_baited = false
			end)
		end

		_baited = false
	end)
end

local function GenerateSpawnLocation(bait, baitLoc)
	local playerCoords = GetEntityCoords(PlayerPedId())
	local spawnCoords = nil
	while spawnCoords == nil do
		local xVariance = math.random(-bait.distance, bait.distance)
		local yVariance = math.random(-bait.distance, bait.distance)
		local zLoc = baitLoc.z
		local pos = vector3(baitLoc.x + xVariance, baitLoc.y + yVariance, zLoc)
		if #(baitLoc - pos) > bait.distance then
			spawnCoords = pos
		end
	end
	local worked, groundZ, normal = GetGroundZAndNormalFor_3dCoord(spawnCoords.x, spawnCoords.y, 1023.9)
	return vector3(spawnCoords.x, spawnCoords.y, groundZ)
end
local spawnedAnimal = 0
function SpawnAnimal(data, loc, bait)
	local modelName = data.animal.Model
	if spawnedAnimal ~= 0 and spawnedAnimal and not IsPedDeadOrDying(spawnedAnimal) then
		if DoesEntityExist(spawnedAnimal) then
			DeleteEntity(spawnedAnimal)
		end
	end
	RequestModel(modelName)
	while not HasModelLoaded(modelName) do
		Wait(100)
	end
	local spawn = GenerateSpawnLocation(bait, loc)
	spawnedAnimal = CreatePed(28, data.animal.Model, spawn, true, true, true)
	SetEntityAsMissionEntity(spawnedAnimal, true, true)

	DecorSetBool(spawnedAnimal, "HuntingSpawn", true)
	DecorSetBool(spawnedAnimal, "HuntingIllegal", data.animal.Illegal)
	if data.isIllegal then
		TriggerServerEvent("EmergencyAlerts:Server:DoPredefined", "illegalHunting")
	end

	SetModelAsNoLongerNeeded(modelName)
	TaskGoStraightToCoord(spawnedAnimal, loc, 1.0, -1, 0.0, 0.0)
	CreateThread(function()
		local startFlee = false
		while not IsPedDeadOrDying(spawnedAnimal) and not startFlee do
			local spawnedAnimalCoords = GetEntityCoords(spawnedAnimal)
			if #(loc - spawnedAnimalCoords) < 0.5 then
				ClearPedTasks(spawnedAnimal)
				Wait(1500)
				TaskStartScenarioInPlace(spawnedAnimal, "WORLD_DEER_GRAZING", 0, true)
				SetTimeout(12500, function()
					startFlee = true
				end)
			end
			if #(spawnedAnimalCoords - GetEntityCoords(PlayerPedId())) < bait.distance then
				ClearPedTasks(spawnedAnimal)
				TaskSmartFleePed(spawnedAnimal, PlayerPedId(), 750.0, -1)
				startFlee = true
			end
			Wait(1000)
		end
		if not IsPedDeadOrDying(spawnedAnimal) then
			TaskSmartFleePed(spawnedAnimal, PlayerPedId(), 750.0, -1)
		end
	end)
end

RegisterNetEvent("Hunting:Client:Polys", function(c)
	_localConfig = c
	for k, v in ipairs(_localConfig.Zones) do
		exports['ocrp-polyzone']:CreateCircle(string.format("hunting%s", k), v.coords, v.radius, v.options)
	end

	for k, v in pairs(_localConfig.Animals) do
		exports['ocrp-interact']:addModel(v.Model, {
			icon = "rabbit-running",
				label = string.format("Harvest %s", v.Name),
				event = "Hunting:Client:Harvest",
				data = k,
				canInteract = function(entity, data)
					local isEquipped, hash = GetCurrentPedWeapon(LocalPlayer.state.ped, 1)
					return hash == knifeHash
						and IsPedDeadOrDying(entity)
						and (not DecorExistOn(entity, "BeingHarvested") or not DecorGetBool(
							entity,
							"BeingHarvested"
						))
						and (
							not DecorExistOn(entity, "HuntingHarvested")
							or not DecorGetBool(entity, "HuntingHarvested")
						)
				end,
		}, {
			icon = "magnifying-glass",
				label = "Inspect Corpse",
				event = "Hunting:Client:Inspect",
				distance = 2.0,
				groups = { "tow", "police" },
				canInteract = function(entity, data)
					return IsPedDeadOrDying(entity)
				end,
		})
	end
end)

AddEventHandler("Labor:Client:Setup", function()
	exports["ocrp-base"]:RegisterClientCallback("Hunting:Client:CanShowMap", function(data, cb)
		if
			not inMapAnim
			and not LocalPlayer.state.doingAction
			and not LocalPlayer.state.isDead
			and not exports['ocrp-animations']:EmotesGet()
			and IsPedOnFoot(LocalPlayer.state.ped)
		then
			cb(true)
			StartMapAnim()
			Wait(2500)
		else
			cb(false)
		end
	end)
local distanceTolerance = 2.5
	for k, v in ipairs(_sellers) do
		exports['ocrp-interact']:addGlobalPed(
		{
			{
				icon = "fas fa-cart-shopping",
				label = "Buy Stuff",
				event = "Garbage:Client:StartJob",
				distance = 2.0,
				canInteract = function(entity, distance, coords, name)
					if not entity or entity == 0 then return false end
					
					local pedModel = GetEntityModel(entity)
					local pedCoords = GetEntityCoords(entity)
					
					if pedModel ~= v.model then
						return false
					end
					if #(pedCoords - v.coords) > distanceTolerance then
						return false
					end

					return true
					
				end,
				onSelect = function()
					TriggerEvent("Vendor:Client:GetItems", { id = "HuntingBaits" })
				end,
				rep = { id = "Hunting", level = 2 },
			},
			{
				icon = "fas fa-sack-dollar",
				label = "Sell Tier 1 Hides",
				distance = 2.0,
				canInteract = function(entity, distance, coords, name)
					if not entity or entity == 0 then return false end
					
					local pedModel = GetEntityModel(entity)
					local pedCoords = GetEntityCoords(entity)
					
					if pedModel ~= v.model then
						return false
					end
					if #(pedCoords - v.coords) > distanceTolerance then
						return false
					end

					return true
					
				end,
				onSelect = function()
					TriggerEvent("Hunting:Client:Sell", { tier = 1 })
				end,
				rep = { id = "Hunting", level = 4 },
			},
			{
				icon = "fas fa-sack-dollar",
				label = "Sell Tier 2 Hides",
				canInteract = function(entity, distance, coords, name)
					if not entity or entity == 0 then return false end
					
					local pedModel = GetEntityModel(entity)
					local pedCoords = GetEntityCoords(entity)
					
					if pedModel ~= v.model then
						return false
					end
					if #(pedCoords - v.coords) > distanceTolerance then
						return false
					end

					return true
					
				end,
				onSelect = function()
					TriggerEvent("Hunting:Client:Sell", { tier = 2 })
				end,
				rep = { id = "Hunting", level = 5 },
			},
			{
				icon = "fas fa-sack-dollar",
				label = "Sell Tier 3 Hides",
				canInteract = function(entity, distance, coords, name)
					if not entity or entity == 0 then return false end
					
					local pedModel = GetEntityModel(entity)
					local pedCoords = GetEntityCoords(entity)
					
					if pedModel ~= v.model then
						return false
					end
					if #(pedCoords - v.coords) > distanceTolerance then
						return false
					end

					return true
					
				end,
				onSelect = function()
					TriggerEvent("Hunting:Client:Sell", { tier = 3 })
				end,
				rep = { id = "Hunting", level = 6 },
			},
			{
				icon = "fas fa-sack-dollar",
				label = "Sell Tier 4 Hides",
				canInteract = function(entity, distance, coords, name)
					if not entity or entity == 0 then return false end
					
					local pedModel = GetEntityModel(entity)
					local pedCoords = GetEntityCoords(entity)
					
					if pedModel ~= v.model then
						return false
					end
					if #(pedCoords - v.coords) > distanceTolerance then
						return false
					end

					return true
					
				end,
				onSelect = function()
					TriggerEvent("Hunting:Client:Sell", { tier = 4 })
				end,
				rep = { id = "Hunting", level = 7 },
			}
    	})
		-- exports['ocrp-pedinteraction']:Add(string.format("HideSeller%s", k), v.model, v.coords, v.heading, 25.0, {
		-- 	{
		-- 		icon = "fas fa-cart-shopping",
		-- 		text = "Buy Stuff",
		-- 		onSelect = function()
		-- 			TriggerEvent("Vendor:Client:GetItems", { id = "HuntingBaits" })
		-- 		end,
		-- 		rep = { id = "Hunting", level = 2 },
		-- 	},
		-- 	{
		-- 		icon = "fas fa-sack-dollar",
		-- 		text = "Sell Tier 1 Hides",
		-- 		onSelect = function()
		-- 			TriggerEvent("Hunting:Client:Sell", { tier = 1 })
		-- 		end,
		-- 		rep = { id = "Hunting", level = 4 },
		-- 	},
		-- 	{
		-- 		icon = "fas fa-sack-dollar",
		-- 		text = "Sell Tier 2 Hides",
		-- 		onSelect = function()
		-- 			TriggerEvent("Hunting:Client:Sell", { tier = 2 })
		-- 		end,
		-- 		rep = { id = "Hunting", level = 5 },
		-- 	},
		-- 	{
		-- 		icon = "fas fa-sack-dollar",
		-- 		text = "Sell Tier 3 Hides",
		-- 		onSelect = function()
		-- 			TriggerEvent("Hunting:Client:Sell", { tier = 3 })
		-- 		end,
		-- 		rep = { id = "Hunting", level = 6 },
		-- 	},
		-- 	{
		-- 		icon = "fas fa-sack-dollar",
		-- 		text = "Sell Tier 4 Hides",
		-- 		onSelect = function()
		-- 			TriggerEvent("Hunting:Client:Sell", { tier = 4 })
		-- 		end,
		-- 		rep = { id = "Hunting", level = 7 },
		-- 	},
		-- }, "paw", "WORLD_HUMAN_SMOKING")
	end
	local huntingPed = exports['ocrp-npcs']:getNPCData('hunting_foreman')
	if huntingPed then
		exports['ocrp-interact']:addGlobalPed(
			{
				{
					icon = "fas fa-shop",
					label = "Shop",
					event = "Hunting:Client:OpenShop",
					distance = 2.0,
					canInteract = function(entity, distance, coords, name)
						if not entity or entity == 0 then return false end
						
						local pedModel = GetEntityModel(entity)
						local pedCoords = GetEntityCoords(entity)
						
						if pedModel ~= huntingPed.model then
							return false
						end
						if #(pedCoords - huntingPed.coords) > huntingPed.distance then
							return false
						end

						return true
						
					end,
				},
				{
					icon = "fas fa-gun",
					label = "Start Hunt",
					event = "Hunting:Client:StartJob",
					distance = 2.0,
					canInteract = function(entity, distance, coords, name)
						if not entity or entity == 0 then return false end
						
						local pedModel = GetEntityModel(entity)
						local pedCoords = GetEntityCoords(entity)
						
						if pedModel ~= huntingPed.model then
							return false
						end
						if #(pedCoords - huntingPed.coords) > huntingPed.distance then
							return false
						end

						return not _working
						
					end,
				},
				{
					icon = "fas fa-ballot-check",
					label = "Complete Job",
					event = "Hunting:Client:FinishJob",
					distance = 2.0,
					canInteract = function(entity, distance, coords, name)
						if not entity or entity == 0 then return false end
						
						local pedModel = GetEntityModel(entity)
						local pedCoords = GetEntityCoords(entity)
						
						if pedModel ~= huntingPed.model then
							return false
						end
						if #(pedCoords - huntingPed.coords) > huntingPed.distance then
							return false
						end

						return _working and _state == 2
						
					end,
				}
			})
	end


	exports["ocrp-base"]:RegisterClientCallback("Hunting:PlaceTrap", function(item, cb)
		if _baited then
			return cb(false)
		end

		local dist = #(GetEntityCoords(LocalPlayer.state.ped) - _huntingStore)
		if dist <= 300.0 then
			exports["ocrp-hud"]:Notification("error", "At Least Stop Being Lazy and Move Away From the Store")
			return cb(false)
		end

		local x, y, z = table.unpack(GetOffsetFromEntityInWorldCoords(PlayerPedId(), 0.0, 0.7, 0))
		local foundGround, zPos = GetGroundZFor_3dCoord(x, y, z - 0.5, 0)
		if foundGround then
			z = zPos
		end
		local rayHandle = StartExpensiveSynchronousShapeTestLosProbe(x, y, z + 4, x, y, z - 2, 1, 0, 4)
		local retval, hit, endCoords, _, materialHash, _ = GetShapeTestResultIncludingMaterial(rayHandle)

		if hit then
			if gms[materialHash] then
				exports['ocrp-hud']:Progress({
					name = "trap-action",
					duration = (math.random(5) + 10) * 1000,
					label = "Placing Bait",
					useWhileDead = false,
					canCancel = true,
					vehicle = false,
					controlDisables = {
						disableMovement = true,
						disableCarMovement = true,
						disableCombat = true,
					},
					animation = {
						task = "WORLD_HUMAN_GARDENER_PLANT",
					},
				}, function(cancelled)
					cb(not cancelled)
					if not cancelled then
						StartBait(item, vector3(x, y, z))
						exports["ocrp-hud"]:Notification("success", "Go far away from the bait and hide.")
					end
				end)
			else
				exports["ocrp-hud"]:Notification("error", "Cannot Place Trap Here")
				cb(false)
			end
		else
			exports["ocrp-hud"]:Notification("error", "Cannot Place Trap Here")
			cb(false)
		end
	end)
end)

RegisterNetEvent("Hunting:Client:OnDuty", function(joiner, time)
	_joiner = joiner
	DeleteWaypoint()
	SetNewWaypoint(_huntingStore.x, _huntingStore.y)
	_blip = exports["ocrp-blips"]:Add("HuntingStart", "Shop Owner", _huntingStore, 480, 2, 1.4)

	eventHandlers["startup"] = RegisterNetEvent(string.format("Hunting:Client:%s:Startup", joiner), function()
		_working = true
		_state = 1

		if _blip ~= nil then
			exports["ocrp-blips"]:Remove("HuntingStart")
			RemoveBlip(_blip)
		end
	end)

	eventHandlers["finish"] = RegisterNetEvent(string.format("Hunting:Client:%s:Finish", joiner), function()
		_state = 2
		if _blip ~= nil then
			exports["ocrp-blips"]:Remove("HuntingStart")
			RemoveBlip(_blip)
		end
		_blip = exports["ocrp-blips"]:Add("HuntingStart", "Shop Owner", { x = -676.4336, y = 5840.2813, z = 16.4404 },
			480, 2, 1.4)
	end)

	eventHandlers["end"] = RegisterNetEvent(string.format("Hunting:Client:%s:FinishJob", joiner), function()
		_state = 3
	end)
end)

AddEventHandler("Hunting:Client:OpenShop", function()
	exports.ox_inventory:openInventory("shop", { type = "HuntingSupplies" })
end)

AddEventHandler("Hunting:Client:Sell", function(data)
	exports["ocrp-base"]:ServerCallback("Hunting:Sell", data.tier)
end)

AddEventHandler("Hunting:Client:StartJob", function()
	exports["ocrp-base"]:ServerCallback("Hunting:StartJob", _joiner, function(state)
		if not state then
			exports["ocrp-hud"]:Notification("error", "Unable To Start Job")
		end
	end)
end)

AddEventHandler("Hunting:Client:FinishJob", function()
	exports["ocrp-base"]:ServerCallback("Hunting:FinishJob", _joiner, function(state) end)
end)


AddEventHandler("Hunting:Client:Harvest", function(entity, data)  -- data can be ignored/stay nil
    if not entity or not entity.entity then return end

    local modelHash = GetEntityModel(entity.entity)
    local animalKey = nil
    for key, animal in pairs(_localConfig.Animals) do
        if animal.Model == modelHash then
            animalKey = key
            break
        end
    end

    if not animalKey then
        exports['ocrp-hud']:Notification("error", "Unknown animal model – can't harvest.")
        return
    end

    -- Debug: Confirm it found the right animal
    -- print("Found animal key:", animalKey, "Name:", _localConfig.Animals[animalKey].Name)

    DecorSetBool(entity.entity, "BeingHarvested", true)
    TaskTurnPedToFaceEntity(LocalPlayer.state.ped, entity.entity, -1)

    if GetPedCauseOfDeath(entity.entity) ~= wepHash then
        exports["ocrp-hud"]:Notification("error", "Can't Harvest. This Animal Definitely Wasn't Shot With a Hunting Rifle.")
        DecorSetBool(entity.entity, "BeingHarvested", false)
        return
    end

    Wait(1000)
    exports['ocrp-hud']:ProgressWithTickEvent({
        name = "trap-action",
        duration = 18000,
        label = "Harvesting",
        useWhileDead = false,
        canCancel = true,
        vehicle = false,
        controlDisables = {
            disableMovement = true,
            disableCarMovement = true,
            disableCombat = true,
        },
        animation = {
            task = "WORLD_HUMAN_GARDENER_PLANT",
        },
    }, function()
        if DecorGetBool(entity.entity, "HuntingHarvested") then
            exports['ocrp-hud']:ProgressCancel()
        end
    end, function(cancelled)
        if not cancelled and not DecorGetBool(entity.entity, "HuntingHarvested") then
            DecorSetBool(entity.entity, "HuntingHarvested", true)

            local animalData = _localConfig.Animals[animalKey]
            if animalData.Illegal then
                TriggerServerEvent("EmergencyAlerts:Server:DoPredefined", "illegalHunting")
                exports['ocrp-status']:Add("PLAYER_STRESS", 10, false, true)
            else
                exports['ocrp-status']:Add("PLAYER_STRESS", 5, false, true)
            end

            exports["ocrp-base"]:ServerCallback("Hunting:HarvestAnimal", {
                animal = animalKey,
                isSpawned = DecorGetBool(entity.entity, "HuntingSpawn")
            })
        end

        DecorSetBool(entity.entity, "BeingHarvested", false)
    end)
end)

AddEventHandler("Hunting:Client:StartJob", function()
	-- exports["ocrp-base"]:ServerCallback("Mining:StartJob", _joiner, function(state)
	-- 	if not state then
	-- 		exports["ocrp-hud"]:Notification("error", "Unable To Start Job")
	-- 	end
	-- end)
end)

RegisterNetEvent("Hunting:Client:OffDuty", function(time)
	for k, v in pairs(eventHandlers) do
		RemoveEventHandler(v)
	end

	if _blip ~= nil then
		exports["ocrp-blips"]:Remove("HuntingStart")
		RemoveBlip(_blip)
	end

	eventHandlers = {}
	_joiner = nil
	_state = nil
	_working = false
end)

RegisterNetEvent("Hunting:Client:ShowMap", function(data)
	if not LocalPlayer.state.loggedIn or LocalPlayer.state.inventoryOpen then
		return
	end

	exports['ocrp-base']:LoggerTrace(
		"Hunting/Map",
		string.format("My Source: %s; My Ped: %s; Map Type: %s", LocalPlayer.state.ID, LocalPlayer.state.ped, data.Name)
	)

	exports['ocrp-hud']:OverlayShow(data)
end)

function StartMapAnim()
	if inMapAnim then
		return
	end

	local playerPed = PlayerPedId()
	local model = `p_tourist_map_01_s`
	inMapAnim = true

	loadAnim("amb@world_human_tourist_map@male@idle_b")
	loadModel(model)

	licenseEntity = CreateObject(model, GetEntityCoords(playerPed), 1, 1, 0)
	AttachEntityToEntity(
		licenseEntity,
		playerPed,
		GetPedBoneIndex(playerPed, 28422),
		0.0,
		0.00,
		0.00,
		0.0,
		05.0,
		0.0,
		1,
		1,
		0,
		1,
		0,
		1
	)

	TaskPlayAnim(playerPed, 1.0, -1, -1, 50, 0, 0, 0, 0)
	TaskPlayAnim(playerPed, "amb@world_human_tourist_map@male@idle_b", "idle_d", 2.0, 8.0, -1, 53, 0, 0, 0, 0)

	-- SetTimeout(11000, function()
	-- 	StopMapAnim()
	-- end)
end

function StopMapAnim()
	if inMapAnim then
		StopAnimTask(PlayerPedId(), "amb@world_human_tourist_map@male@idle_b", "idle_d", 3.0)
		DeleteEntity(licenseEntity)
		exports['ocrp-hud']:OverlayHide()
		inMapAnim = false
	end
end

AddEventHandler("Keybinds:Client:KeyUp:cancel_action", function()
	if inMapAnim then
		StopMapAnim()
	end
end)
