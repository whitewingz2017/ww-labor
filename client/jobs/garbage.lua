lib.locale()
local _joiner = nil
local _working = false
local _blips = {}
local _blip = nil
local _state = 0
local eventHandlers = {}
local _entities = {}
local _route = nil
local location = nil
local isTrashDebug = false
local _debugBlips = {}
local debugTrashEntities = {}

local trashBins = {
	`prop_bin_01a`,
	`zprop_bin_01a_old`,
	`prop_bin_02a`,
	`prop_bin_03a`,
	`prop_bin_04a`,
	`prop_bin_05a`,
	`prop_bin_06a`,
	`prop_bin_07a`,
	`prop_bin_08a`,
	`prop_bin_08open`,
	`prop_bin_09a`,
	`prop_bin_10a`,
	`prop_bin_11a`,
	`prop_bin_12a`,
	`prop_bin_13a`,
	`prop_bin_14a`,
	`prop_bin_07b`,
	`prop_bin_10b`,
	`prop_bin_11b`,
	`prop_bin_14b`,
	`prop_bin_07c`,
	`prop_bin_beach_01a`,
	`prop_bin_beach_01d`,
	`prop_bin_delpiero`,
	`prop_bin_delpiero_b`,
	`prop_rub_binbag_sd_01`,
	`prop_rub_binbag_sd_02`,
	`prop_rub_binbag_01`,
	`prop_rub_binbag_01b`,
	`prop_rub_binbag_03`,
	`prop_rub_binbag_03b`,
	`prop_rub_binbag_04`,
	`prop_rub_binbag_05`,
	`prop_rub_binbag_06`,
	`prop_rub_binbag_08`,
	`prop_dumpster_01a`,
	`prop_dumpster_02a`,
	`prop_dumpster_02b`,
	`prop_dumpster_3a`,
	`prop_dumpster_4a`,
	`prop_dumpster_4b`,
	1143473856, -- Plebmasters doesn't have an object with this id but its very much a garbage can?
}

loadAnimDict = function(dict)
	RequestAnimDict(dict)
	while not HasAnimDictLoaded(dict) do
		Wait(10)
	end
end

local allowedPedCoords = vector3(-348.940, -1570.224, 24.228) -- example: Mission Row PD desk ped
local allowedPedModel = GetHashKey("s_m_y_garbage")           -- change if needed
local distanceTolerance = 2.5                                 -- how close the ped must be to these coords

AddEventHandler("Labor:Client:Setup", function()
	-- exports['ocrp-npcs']:addNPC(GetHashKey("s_m_y_garbage"), vector3(-348.940, -1570.224, 25.228), 340.561)
	-- exports['ocrp-interact']:addGlobalPed(
	-- 	{
	-- 		{
	-- 			label = "Start Work",
	-- 			name = "talk_to_foreman",
	-- 			icon = "recycle",
	-- 			event = "Garbage:Client:StartJob",
	-- 			distance = 2.0,
	-- 			canInteract = function(entity, distance, coords, name)
	-- 				if not entity or entity == 0 then return false end

	-- 				local pedModel = GetEntityModel(entity)
	-- 				local pedCoords = GetEntityCoords(entity)
	-- 				-- Check model (optional but recommended)
	-- 				if pedModel ~= allowedPedModel then
	-- 					return false
	-- 				end

	-- 				-- Check if this ped is within tolerance of our allowed position
	-- 				if #(pedCoords - allowedPedCoords) > distanceTolerance then
	-- 					return false
	-- 				end
	-- 				return not _working and _joiner ~= nil
	-- 			end
	-- 		},
	-- 		{
	-- 			label = "Borrow Garbage Truck",
	-- 			name = "borrow_garbage_truck",
	-- 			icon = "truck",
	-- 			event = "Garbage:Client:GarbageSpawn",
	-- 			distance = 2.0,
	-- 			canInteract = function(entity, distance, coords, name)
	-- 				if not entity or entity == 0 then return false end

	-- 				local pedModel = GetEntityModel(entity)
	-- 				local pedCoords = GetEntityCoords(entity)
	-- 				-- Check model (optional but recommended)
	-- 				if pedModel ~= allowedPedModel then
	-- 					return false
	-- 				end

	-- 				-- Check if this ped is within tolerance of our allowed position
	-- 				if #(pedCoords - allowedPedCoords) > distanceTolerance then
	-- 					return false
	-- 				end

	-- 				return _working and _state == 1
	-- 			end,
	-- 			-- onSelect = function(data)
	-- if not _working and _state == 1 then
	-- 	exports["ocrp-hud"]:Notification("error", `You didn't start the job.`)
	-- end
	-- 			-- end
	-- 		},
	-- 		{
	-- 			label = "Return Garbage Truck",
	-- 			name = "return_garbage_truck",
	-- 			icon = "square-parking",
	-- 			event = "Garbage:Client:GarbageSpawnRemove",
	-- 			distance = 2.0,
	-- 			canInteract = function(entity, distance, coords, name)
	-- 				if not entity or entity == 0 then return false end

	-- 				local pedModel = GetEntityModel(entity)
	-- 				local pedCoords = GetEntityCoords(entity)
	-- 				-- Check model (optional but recommended)
	-- 				if pedModel ~= allowedPedModel then
	-- 					return false
	-- 				end

	-- 				-- Check if this ped is within tolerance of our allowed position
	-- 				if #(pedCoords - allowedPedCoords) > distanceTolerance then
	-- 					return false
	-- 				end

	-- 				return _working and _state == 3
	-- 			end,
	-- 		},
	-- 		{
	-- 			label = "Complete Job",
	-- 			name = "complete_job",
	-- 			icon = "square-check",
	-- 			event = "Garbage:Client:TurnIn",
	-- 			distance = 2.0,
	-- 			canInteract = function(entity, distance, coords, name)
	-- 				if not entity or entity == 0 then return false end

	-- 				local pedModel = GetEntityModel(entity)
	-- 				local pedCoords = GetEntityCoords(entity)
	-- 				-- Check model (optional but recommended)
	-- 				if pedModel ~= allowedPedModel then
	-- 					return false
	-- 				end

	-- 				-- Check if this ped is within tolerance of our allowed position
	-- 				if #(pedCoords - allowedPedCoords) > distanceTolerance then
	-- 					return false
	-- 				end

	-- 				return _working and _state == 4
	-- 			end,
	-- 		}
	-- 	})
	-- exports['ocrp-pedinteraction']:Add("GarbageJob", GetHashKey("s_m_y_garbage"), vector3(-348.940, -1570.224, 24.228),
	-- 340.561, 25.0, {}, "trash")

	exports["ocrp-base"]:RegisterClientCallback("Garbage:DoingSomeAction", function(item, cb)
		local ped = PlayerPedId()
		if item == "grabTrash" then
			exports['ocrp-animations']:EmotesPlay("garbage", false, nil, true)
		else
			if item == "trashPutIn" then
				exports['ocrp-animations']:EmotesPlay("garbagethrow", false, nil, true)
				SetTimeout(1250, function()
					exports['ocrp-animations']:EmotesForceCancel()
					GarbageObject = nil
				end)
			end
		end
	end)
end)

function addPedInteractions(id, ped)
	exports.interactions:AddLocalEntityInteraction({
		entity = ped,
		name = 'talk_to_foreman',
		id = id,
		distance = 5.0,
		interactDst = 1.0,
		ignoreLos = false,
		options = {
			{
				label = 'Start Work',
				action = function(entity, coords, args)
					if not _working and _joiner ~= nil then
						TriggerEvent('Garbage:Client:StartJob')
						return
					end
					exports["ocrp-hud"]:Notification("error", "You didn't start the job in the phone.")
				end,
			},
			{
				label = 'Spawn Truck',
				action = function(entity, coords, args)
					print("BARRTOW", _working, _state)
					if _working and _state == 1 then
						TriggerEvent('Garbage:Client:GarbageSpawn')
						return
					end
					exports["ocrp-hud"]:Notification("error", "You didn't start the job.")
				end,
			},
			{
				label = 'Return Truck',
				action = function(entity, coords, args)
					print("BARRTOW")
					if _working and _state == 3 then
						TriggerEvent('Garbage:Client:GarbageSpawnRemove')
						return
					end
					exports["ocrp-hud"]:Notification("error", "You can't return the truck right now.")
				end,
			},
			{
				label = 'Complete Job',
				action = function(entity, coords, args)
					if _working and _state == 4 then
						TriggerEvent('Garbage:Client:TurnIn')
						return
					end
					exports["ocrp-hud"]:Notification("error", "You can't complete the job right now.")
				end,
			},
		},
		canInteract = function(entity, distance, coords, name)
			return true
		end
	})
end

RegisterNetEvent("Garbage:Client:OnDuty", function(joiner, time)
	_joiner = joiner
	DeleteWaypoint()
	SetNewWaypoint(-348.940, -1570.224)

	_blip = exports["ocrp-blips"]:Add("GarbageStart", "Sanitation Foreman", { x = -348.940, y = -1570.224, z = 0 },
		480, 2, 1.4)

	eventHandlers["startup"] = RegisterNetEvent(string.format("Garbage:Client:%s:Startup", joiner), function()
		_working = true
		_state = 1
		-- CreateThread(function()
		-- 	while _working do
		-- 		local playerCoords = GetEntityCoords(PlayerPedId())
		-- 		for k, v in ipairs(trashBins) do
		-- 			local obj = GetClosestObjectOfType(playerCoords.x, playerCoords.y, playerCoords.z, 50.0, v, false,
		-- 				false, false)
		-- 			if obj and obj ~= 0 then
		-- 				local entityId = GetEntityModel(obj) ..
		-- 					"_" ..
		-- 					GetEntityCoords(obj).x .. "_" .. GetEntityCoords(obj).y .. "_" .. GetEntityCoords(obj).z
		-- 				if not _entities[entityId] then
		-- 					exports.ox_target:addLocalEntity(obj, {
		-- 						{
		-- 							icon = "fas fa-trash-can",
		-- 							label = "Pick Up Trash",
		-- 							event = "Garbage:Client:TrashGrab",
		-- 							distance = 3.0,
		-- 							canInteract = function(entity)
		-- 								local entityId = GetEntityModel(entity) ..
		-- 									"_" ..
		-- 									GetEntityCoords(entity).x ..
		-- 									"_" .. GetEntityCoords(entity).y .. "_" .. GetEntityCoords(entity).z
		-- 								local isGrabbed = _entities[entityId] == "grabbed"
		-- 								return LocalPlayer.state.inGarbagbeZone
		-- 									and GarbageObject == nil
		-- 									and _state == 2
		-- 									and not isGrabbed
		-- 							end,
		-- 						},
		-- 					})
		-- 					_entities[entityId] = obj
		-- 				end
		-- 			end
		-- 		end
		-- 		Wait(2000)
		-- 	end
		-- end)

		CreateThread(function()
			while _working do
				if _route ~= nil then
					local dist = #(
						vector3(LocalPlayer.state.myPos.x, LocalPlayer.state.myPos.y, LocalPlayer.state.myPos.z)
						- vector3(_route.coords.x, _route.coords.y, _route.coords.z)
					)
					if dist <= (_route.radius / 2) then
						LocalPlayer.state.inGarbagbeZone = true
					else
						LocalPlayer.state.inGarbagbeZone = false
					end
				end
				Wait(1000)
			end
		end)
	end)

	eventHandlers["new-route"] = RegisterNetEvent(string.format("Garbage:Client:%s:NewRoute", joiner), function(r)
		_state = 2
		_route = r
		DeleteWaypoint()
		SetNewWaypoint(_route.coords)

		if _blip ~= nil then
			exports["ocrp-blips"]:Remove("GarbageStart")
			RemoveBlip(_blip)
			_blip = nil
		end
		_blip = AddBlipForRadius(_route.coords.x, _route.coords.y, _route.coords.maxZ, (_route.radius / 2) + 0.0)
		SetBlipColour(_blip, 3)
		SetBlipAlpha(_blip, 90)
	end)

	eventHandlers["actions"] = RegisterNetEvent(string.format("Garbage:Client:%s:Action", joiner), function(netId)
		_entities[netId] = true
	end)

	eventHandlers["actions"] = RegisterNetEvent(string.format("Garbage:Client:%s:SpawnTrashBag", joiner), function(data)
		if not _joiner or _joiner ~= data.joinerId then return end
		local obj = NetworkGetEntityFromNetworkId(data.netId)
		-- Wait until it actually exists (server-owned objects appear fast)
		for i = 1, 100 do
			if DoesEntityExist(obj) and NetworkDoesEntityExistWithNetworkId(data.netId) then break end
			Wait(10)
		end
		if not DoesEntityExist(obj) then
			return print("Failed to get server trash bag", data.netId)
		end
		-- Now it's 100% safe
		SetEntityCollision(obj, false, false)
		FreezeEntityPosition(obj, true)
		PlaceObjectOnGroundProperly(obj)
		Wait(10)
		SetEntityCollision(obj, true, true)
		FreezeEntityPosition(obj, true)
		SetEntityInvincible(obj, true)
		SetEntityRotation(obj, 0.0, 0.0, math.random(0, 360), 2, true)

		_entities[obj] = obj

		exports['ocrp-interact']:addEntity(data.netId, {
			label = "Pick Up Trash Bag",
			name = 'Trash',
			icon = 'trash-arrow-up',
			canInteract = function(ent)
				local netId = NetworkGetNetworkIdFromEntity(ent)
				local state = Entity(ent).state
				local isGrabbed = _entities[ent] == "grabbed"
				return LocalPlayer.state.inGarbagbeZone and GarbageObject == nil and state.isTrash and
					state.group == _joiner and _state == 2
			end,
			onSelect = function(data)
				if DoesEntityExist(data.entity) then
					local entityId = GetEntityModel(data.entity)
					exports["ocrp-base"]:ServerCallback("Garbage:TrashGrab", ObjToNet(data.entity), function(s)
						if s then
							LocalPlayer.state.carryingGarbabge = true
							_entities[entityId] = "grabbed"
						end
					end)
					exports.ox_target:removeEntity(data.entity)
					DeleteEntity(data.entity)
				end
			end,
		})
		-- exports.ox_target:addEntity(data.netId, {
		--     {
		--         icon = 'fas fa-trash',
		--         label = 'Pick Up Trash Bag',
		-- 		event = "Garbage:Client:TrashGrab",
		--         distance = 2.0,
		--         canInteract = function(ent)
		-- 			local netId = NetworkGetNetworkIdFromEntity(ent)
		--             local state = Entity(ent).state
		-- 			local isGrabbed = _entities[ent] == "grabbed"
		-- 			return  LocalPlayer.state.inGarbagbeZone and GarbageObject == nil and state.isTrash and state.group == _joiner and _state == 2
		--         end,
		-- 		onSelect = function (data)
		-- 			if DoesEntityExist(data.entity) then
		-- 				local entityId = GetEntityModel(data.entity)
		-- 				exports["ocrp-base"]:ServerCallback("Garbage:TrashGrab", ObjToNet(data.entity), function(s)
		-- 					if s then
		-- 						LocalPlayer.state.carryingGarbabge = true
		-- 						_entities[entityId] = "grabbed"
		-- 					end
		-- 				end)
		-- 				exports.ox_target:removeEntity(data.entity)
		-- 				DeleteEntity(data.entity)		
		-- 			end
		-- 		end,
		--     }
		-- })
	end)

	eventHandlers["end-pickup"] = RegisterNetEvent(string.format("Garbage:Client:%s:EndRoutes", joiner), function()
		DeleteWaypoint()
		SetNewWaypoint(-334.989, -1562.966)
		if _blip ~= nil then
			exports["ocrp-blips"]:Remove("GarbageStart")
			RemoveBlip(_blip)
			_blip = nil
		end
		_blip = exports["ocrp-blips"]:Add("GarbageStart", "Sanitation Foreman", { x = -348.940, y = -1570.224, z = 0 },
			480, 2, 1.4)
		_state = 3
	end)

	eventHandlers["gabrage-grab"] = AddEventHandler("Garbage:Client:TrashGrab", function(entity, data)
		console.log("GRAB SHIT")
		if GarbageObject ~= nil then
			DetachEntity(GarbageObject, 1, false)
			DeleteObject(GarbageObject)
			GarbageObject = nil
		end

		local entityId = GetEntityModel(entity.entity) ..
			"_" ..
			GetEntityCoords(entity.entity).x ..
			"_" .. GetEntityCoords(entity.entity).y .. "_" .. GetEntityCoords(entity.entity).z
		exports["ocrp-base"]:ServerCallback("Garbage:TrashGrab", ObjToNet(entity.entity), function(s)
			if s then
				LocalPlayer.state.carryingGarbabge = true
				_entities[entityId] = "grabbed"
			end
		end)
	end)

	eventHandlers["toss-gabrage"] = AddEventHandler("Garbage:Client:TossBag", function()
		exports["ocrp-base"]:ServerCallback("Garbage:TrashPutIn", { skill = "garbaging" }, function(s)
			exports['ocrp-skills']:Get("garbaging")
			if s then
				LocalPlayer.state.carryingGarbabge = false
				exports['ocrp-skills']:Learn("garbaging", true)
			end
		end)
	end)

	eventHandlers["spawn-truck"] = RegisterNetEvent("Garbage:Client:GarbageSpawn", function()
		exports["ocrp-base"]:ServerCallback("Garbage:GarbageSpawn", {}, function(netId)
			if netId == false then
				exports["ocrp-hud"]:Notification("error", "Attempting to spawn garbage truck you pepega.")
				return
			end
			-- Entity(netId).state.isTrashVehicle = true
			SetEntityAsMissionEntity(NetToVeh(netId))
			exports['ocrp-interact']:addGlobalVehicle({
				label = "Toss Garbage",
				name = 'enter_vehicle',
				icon = "car",
				bones = 'boot',
				event = 'Garbage:Client:TossBag',
				distance = 4.0,
				canInteract = function(entity, distance, coords, name)
					if not entity or entity == 0 then return false end


					local allowedPedModel = GetHashKey("trash")

					local pedModel = GetEntityModel(entity)
					local pedCoords = GetEntityCoords(PlayerPedId())
					local vehCoords = GetEntityCoords(entity)
					if pedModel ~= allowedPedModel then
						return false
					end
					if #(pedCoords - vehCoords) > 5 then
						return false
					end
					local netId = NetworkGetNetworkIdFromEntity(entity)
					local vehicle = Entity(entity).state
					if not vehicle.isTrashVehicle then
						return false
					end

					return LocalPlayer.state.carryingGarbabge and LocalPlayer.state.inGarbagbeZone
				end,
				-- onSelect = function(data) print("Entering vehicle") end
			})
		end)
	end)

	eventHandlers["despawn-truck"] = AddEventHandler("Garbage:Client:GarbageSpawnRemove", function()
		exports["ocrp-base"]:ServerCallback("Garbage:GarbageSpawnRemove", {})
	end)

	eventHandlers["return-truck"] = RegisterNetEvent(string.format("Garbage:Client:%s:ReturnTruck", joiner), function()
		_state = 4
	end)

	eventHandlers["turn-in"] = AddEventHandler("Garbage:Client:TurnIn", function()
		exports["ocrp-base"]:ServerCallback("Garbage:TurnIn", _joiner)
		Wait(2000)
		_state = 0
		_working = false
	end)
end)

-- RegisterNetEvent('Garbage:Client:StartJob')
AddEventHandler("Garbage:Client:StartJob", function()
	exports["ocrp-base"]:ServerCallback("Garbage:StartJob", _joiner, function(state)
		if not state then
			exports["ocrp-hud"]:Notification("error", "Unable To Start Job")
		end
	end)
end)


RegisterNetEvent('Garbage:Client:DebugBlips')
AddEventHandler('Garbage:Client:DebugBlips', function(data)
	if _debugBlips[data.id] ~= nil and isTrashDebug then
		RemoveBlip(_debugBlips[data.id])
		_debugBlips[data.id] = nil
	end
	_debugBlips[data.id] = AddBlipForRadius(data.coords.x, data.coords.y, data.coords.maxZ, (data.radius / 2) + 0.0)
	SetBlipColour(_debugBlips[data.id], 3)
	SetBlipAlpha(_debugBlips[data.id], 90)
end)

AddEventHandler("Garbage:Client:Buy", function()
	exports["ocrp-base"]:ServerCallback("Gabage:Pawn:Buy", {}, function(items)
		local itemList = {}

		for k, v in ipairs(items) do
			local itemData = exports.ox_inventory:ItemsGetData(v.item)
			if v.qty > 0 then
				table.insert(itemList, {
					label = itemData.label,
					description = string.format("%s $%s", v.price, v.coin),
					event = "Garbage:Client:Pawn:BuyLimited",
					data = {
						index = k,
						item = v.item,
					},
				})
			else
				table.insert(itemList, {
					label = itemData.label,
					description = "Sold Out",
				})
			end
		end

		exports['ocrp-hud']:ListMenuShow({
			main = {
				label = "Pawn Shop",
				items = itemList,
			},
		})
	end)
end)

AddEventHandler("Garbage:Client:Pawn:BuyLimited", function(data)
	exports["ocrp-base"]:ServerCallback("Garbage:Pawn:BuyLimited", data)
end)

RegisterNetEvent("Garbage:Client:OffDuty", function(time)
	exports["ocrp-base"]:ServerCallback("Garbage:GarbageSpawnRemove", {})
	for k, v in pairs(eventHandlers) do
		RemoveEventHandler(v)
	end

	for entityId, entity in pairs(_entities) do
		if entity and entity ~= 0 and entity ~= "grabbed" then
			exports.ox_target:removeLocalEntity(entity)
		end
	end

	if _blip ~= nil then
		exports["ocrp-blips"]:Remove("GarbageStart")
		RemoveBlip(_blip)
		_blip = nil
	end

	if LocalPlayer.state.carryingGarbabge or GarbageObject ~= nil then
		DetachEntity(GarbageObject, 1, false)
		DeleteObject(GarbageObject)
		LocalPlayer.state.carryingGarbabge = false
	end

	eventHandlers = {}
	_joiner = nil
	_working = false
	_route = nil
	GarbageObject = nil
	_state = 0
	LocalPlayer.state.inGarbagbeZone = false
	TriggerEvent("Labor:Dumpster:RegisterDumpsters")
end)


-- RegisterCommand('trashDebug', function()
-- 	isTrashDebug = not isTrashDebug
--     TriggerServerEvent('Garbage:DebugToggleTrash')
-- end, false)

-- RegisterKeyMapping('trashDebug', 'Garbage: Toggle All Trash (Debug)', 'keyboard', 'F9')

-- RegisterNetEvent('Garbage:Client:SpawnTrashBag')
-- AddEventHandler('Garbage:Client:SpawnTrashBag', function(data)
--     local entity = data.entity
--     local netId = data.netId
--     local coords = data.coords


--     table.insert(debugTrashEntities, entity)

-- 		exports['ocrp-interact']:addEntity(netId, {
-- 			label = "Check Trash Bag ["..entity.."]",
-- 			name = 'Trash',
-- 			icon = 'trash-arrow-up',
-- 			distance = 2.0,
-- 			canInteract = function(ent)
-- 				return true
-- 			end,
-- 			onSelect = function (data)
-- 				if DoesEntityExist(data.entity) then
-- 					local entityId = GetEntityModel(data.entity)
-- 					OpenDebugTrashContext(data.entity, netId, coords)
-- 				end
-- 			end,
-- 		})
-- end)

-- -- Optional: Clear targets when debug is turned off
-- RegisterNetEvent('Garbage:Client:ClearDebugTrash')
-- AddEventHandler('Garbage:Client:ClearDebugTrash', function()
--     for _, entity in ipairs(debugTrashEntities) do
--         if DoesEntityExist(entity) then
--             exports.ox_target:removeLocalEntity(entity, 'debug_trash_bag_menu')
--         end
--     end
--     debugTrashEntities = {}
-- end)

-- function OpenDebugTrashContext(entity, netId, originalCoords)
--     if not DoesEntityExist(entity) then
--         -- lib.notify({ type = 'error', description = 'Trash bag no longer exists!' })
-- 		lib.notify({title = "Debug", description = 'Trash bag no longer exists', type = "error", duration = 3000})
--         return
--     end

--     local model = GetEntityModel(entity)
--     local modelName = 'Unknown'
--     -- Try to get a readable name (works for some props)
--     -- You can expand this with a hash table if needed

--     local currentCoords = GetEntityCoords(entity)
--     local heading = GetEntityHeading(entity)

--     local options = {
--         {
--             title = 'Model Hash',
--             description = tostring(model),
--             icon = 'box',
--             readOnly = true
--         },
--         {
--             title = 'Coordinates (Current)',
--             description = string.format('%.3f, %.3f, %.3f', currentCoords.x, currentCoords.y, currentCoords.z),
--             icon = 'map-marker-alt',
--             onSelect = function()
--                 lib.setClipboard(string.format('vector3(%.4f, %.4f, %.4f)', currentCoords.x, currentCoords.y, currentCoords.z))
--                 lib.notify({ type = 'success', description = 'Current coords copied!' })
--             end
--         },
--         {
--             title = 'Original Spawn Coords',
--             description = string.format('%.3f, %.3f, %.3f', originalCoords.x, originalCoords.y, originalCoords.z),
--             icon = 'map-pin',
--             onSelect = function()
--                 lib.setClipboard(string.format('vector3(%.4f, %.4f, %.4f)', originalCoords.x, originalCoords.y, originalCoords.z))
--                 lib.notify({ type = 'success', description = 'Original coords copied!' })
--             end
--         },
--         {
--             title = 'Heading',
--             description = string.format('%.2f°', heading),
--             icon = 'compass',
--             readOnly = true
--         },
--         {
--             title = 'Network ID',
--             description = tostring(netId),
--             icon = 'network-wired',
--             readOnly = true
--         },
--         {
--             title = 'Delete This Bag',
--             description = 'Remove only this debug trash bag',
--             icon = 'trash',
--             onSelect = function()
--                 DeleteEntity(entity)
--                 lib.notify({ type = 'success', description = 'Trash bag deleted!' })
--                 lib.hideContext(true)
--             end
--         },
--         {
--             title = 'Copy Full Debug Info',
--             icon = 'clipboard',
--             onSelect = function()
--                 local info = ([[
-- 					Debug Trash Bag Info:
-- 					Model: %d
-- 					Current Coords: vector3(%.4f, %.4f, %.4f)
-- 					Original Coords: vector3(%.4f, %.4f, %.4f)
-- 					Heading: %.2f°
-- 					NetID: %s
-- 					]]):format(
-- 						model,
-- 						currentCoords.x, currentCoords.y, currentCoords.z,
-- 						originalCoords.x, originalCoords.y, originalCoords.z,
-- 						heading,
-- 						netId
-- 					)
--                 lib.setClipboard(info)
--                 lib.notify({ type = 'success', description = 'Full info copied to clipboard!' })
--             end
--         }
--     }

--     lib.registerContext({
--         id = 'debug_trash_context',
--         title = 'Debug Trash Bag',
--         menu = nil,
--         onExit = function() end,
--         options = options
--     })

--     lib.showContext('debug_trash_context')
-- end
