AddEventHandler('onResourceStart', function(resource)
	if resource == GetCurrentResourceName() then
		Wait(1000)
		RegisterCallbacks()
		RegisterMiddleware()
		TriggerEvent("Labor:Server:Startup")
	end
end)

_Jobs = {}
_Groups = {}

_active = {}
_pendingInvites = {}
_offers = {}

exports('GetJobs', function()
	return _Jobs
end)

exports('GetGroups', function()
	return _Groups
end)

exports('RegisterJob', function(id, name, limit, salary, repAward, restrictions, customRep, hiddenRep, timeout)
	_Jobs[id] = {
		Id = id,
		Name = name,
		Limit = limit,
		Salary = salary or 0,
		RepAward = repAward or 0,
		OnDuty = {},
		Restricted = restrictions,
		Timeout = timeout,
	}

	exports['ocrp-characters']:RepCreate(id, name, customRep or {
		{ label = "Rank 1", value = 1500 },
		{ label = "Rank 2", value = 3000 },
		{ label = "Rank 3", value = 6000 },
		{ label = "Rank 4", value = 9000 },
		{ label = "Rank 5", value = 12000 },
	}, hiddenRep)
end)

exports('TaskOffer', function(joiner, job, text, appOverride)
	local title = "Job Activity"
	local app = "labor"
	if appOverride then
		title = appOverride.title or "Job Activity"
		app = appOverride or "labor"
	end

	for k, v in pairs(_Jobs[job].OnDuty) do
		if v.Joiner == joiner then
			if _Jobs[job].Timeout then
				if _offers[joiner] == nil then
					_offers[joiner] = { job = job }
				end
				_offers[joiner].expires = os.time() + _Jobs[job].Timeout.Duration
			end

			if v.Group then
				for k2, v2 in pairs(_Groups) do
					if v2.Creator.ID == joiner then
						for k3, v3 in ipairs(v2.Members) do
							exports['ocrp-phone']:NotificationAddWithId(
								v3.ID,
								"LABOR_OBJ",
								title,
								text,
								os.time(),
								-1,
								app,
								{}
							)
						end
					end
				end
			end

			exports['ocrp-phone']:NotificationAddWithId(joiner, "LABOR_OBJ", title, text, os.time(), -1,
				app, {})
		end
	end
end)

exports('StartOffer', function(joiner, job, text, max, appOverride)
	local title = "Job Activity"
	local app = "labor"
	if appOverride then
		title = appOverride.title or "Job Activity"
		app = appOverride or "labor"
	end

	if _Jobs[job] ~= nil then
		_offers[joiner] = {
			job = job,
			text = text,
			current = 0,
			max = max,
		}

		if _Jobs[job].Timeout then
			_offers[joiner].expires = os.time() + _Jobs[job].Timeout.Duration
		end

		for k, v in pairs(_Jobs[job].OnDuty) do
			if v.Joiner == joiner then
				if v.Group then
					for k2, v2 in pairs(_Groups) do
						if v2.Creator.ID == joiner then
							for k3, v3 in ipairs(v2.Members) do
								exports['ocrp-phone']:NotificationAddWithId(
									v3.ID,
									"LABOR_OBJ",
									title,
									string.format(
										"%s - %s/%s",
										_offers[joiner].text,
										_offers[joiner].current,
										_offers[joiner].max
									),
									os.time(),
									-1,
									app,
									{}
								)
							end
						end
					end
				end

				exports['ocrp-phone']:NotificationAddWithId(
					joiner,
					"LABOR_OBJ",
					title,
					string.format(
						"%s - %s/%s",
						_offers[joiner].text,
						_offers[joiner].current,
						_offers[joiner].max
					),
					os.time(),
					-1,
					app,
					{}
				)
			end
		end
	end
end)

exports('UpdateOffer', function(joiner, job, change, skipFinish, appOverride)
	local title = "Job Activity"
	if appOverride then
		title = appOverride.title or "Job Activity"
	end

	if _offers[joiner] ~= nil then
		_offers[joiner].current = _offers[joiner].current + change

		if _Jobs[job].Timeout then
			_offers[joiner].expires = os.time() + _Jobs[job].Timeout.Duration
		end

		if _offers[joiner].current >= _offers[joiner].max and not skipFinish then
			local paidOut = {}

			for k, v in pairs(_Jobs[job].OnDuty) do
				if v.Joiner == joiner then
					if v.Group then
						for k2, v2 in pairs(_Groups) do
							if v2.Creator.ID == joiner then
								for k3, v3 in ipairs(v2.Members) do
									exports['ocrp-phone']:NotificationRemoveById(v3.ID, "LABOR_OBJ")
									if not paidOut[v3.ID] then
										paidOut[v3.ID] = true
										exports['ocrp-labor']:CompleteOffer(v3.ID, job)
									end
								end
							end
						end
					end
					exports['ocrp-phone']:NotificationRemoveById(joiner, "LABOR_OBJ")
					if not paidOut[joiner] then
						paidOut[joiner] = true
						exports['ocrp-labor']:CompleteOffer(joiner, job)
					end
					exports['ocrp-labor']:OffDuty(job, joiner, true)
					TriggerEvent(string.format("%s:Server:FinishJob", job), joiner)
				end
			end

			_offers[joiner] = nil
			return true
		else
			for k, v in pairs(_Jobs[job].OnDuty) do
				if v.Joiner == joiner then
					if v.Group then
						for k2, v2 in pairs(_Groups) do
							if v2.Creator.ID == joiner then
								for k3, v3 in ipairs(v2.Members) do
									exports['ocrp-phone']:NotificationUpdate(
										v3.ID,
										"LABOR_OBJ",
										title,
										string.format(
											"%s - %s/%s",
											_offers[joiner].text,
											_offers[joiner].current,
											_offers[joiner].max
										)
									)
								end
							end
						end
					end
					exports['ocrp-phone']:NotificationUpdate(
						joiner,
						"LABOR_OBJ",
						title,
						string.format(
							"%s - %s/%s",
							_offers[joiner].text,
							_offers[joiner].current,
							_offers[joiner].max
						)
					)
				end
			end

			if _offers[joiner].current >= _offers[joiner].max and skipFinish then
				return true
			else
				return false
			end
		end
	else
		return false
	end
end)

exports('ManualFinishOffer', function(joiner, job, appOverride)
    local paidOut = {}
    
    -- [CONFIGURATION] DYNAMIC PAYOUT MULTIPLIERS
    local payMultipliers = {}

    if job == 'Hunting' then
        -- [BALANCED FOR LOOT]
        -- Base: $9. Max Cash Target: ~$64 (Quint solo-equivalent)
        -- REASON: Players sell hides ($5-$20 each) + meat for additional income.
        -- Real-world equiv: ~$22/hr (Game Warden/Hunter) | Target ~$176/day solo
        payMultipliers = {
            [1] = 1.00,  -- SOLO: $9 Cash (+ Loot)
            [2] = 2.10,  -- DUO:  ~$9.45 each
            [3] = 3.30,  -- TRIO: ~$9.90 each
            [4] = 4.80,  -- QUAD: ~$10.80 each
            [5] = 7.15   -- QUINT: ~$12.87 each (Capped lower due to loot)
        }

    elseif job == 'Garbage' or job == 'Farming' then
        -- Base: $13 (Garbage) / $14 (Farming) | Max Target scales with group
        -- No Loot = Higher Cash Payout
        -- Real-world equiv: ~$20/hr (Garbage) / $17.87/hr (Farming)
        payMultipliers = {
            [1] = 1.00,  -- SOLO: $13/$14
            [2] = 2.25,  -- DUO:  ~$14.63/$15.75 each
            [3] = 3.90,  -- TRIO: ~$16.90/$18.20 each
            [4] = 6.50,  -- QUAD: ~$21.13/$22.75 each
            [5] = 9.75   -- QUINT: ~$25.35/$27.30 each
        }

    elseif job == 'Mining' then
        -- Base: $24 | Max Target scales with group
        -- High Base + gem/rock income supplement
        -- Real-world equiv: ~$30/hr (Mining Operator) | Target ~$240/day solo
        payMultipliers = {
            [1] = 1.00,  -- SOLO: $24
            [2] = 2.15,  -- DUO:  ~$25.80 each
            [3] = 3.50,  -- TRIO: ~$28.00 each
            [4] = 5.33,  -- QUAD: ~$31.98 each
            [5] = 8.33   -- QUINT: ~$39.98 each
        }

    elseif job == 'Salvaging' then
        -- Base: $18 | Max Target scales with group
        -- Best Solo, Worst Group Scaling
        -- Real-world equiv: ~$22/hr (Salvage Worker) | Target ~$176/day solo
        payMultipliers = {
            [1] = 1.00,  -- SOLO: $18
            [2] = 2.10,  -- DUO:  ~$18.90 each
            [3] = 3.30,  -- TRIO: ~$19.80 each
            [4] = 4.80,  -- QUAD: ~$21.60 each
            [5] = 7.60   -- QUINT: ~$27.36 each
        }

    elseif job == 'Fishing' then
        -- Base: $48 | Max Target scales with group
        -- Long cooldown (90 min) = fewer cycles, higher per-cycle payout
        -- Real-world equiv: ~$24/hr (Commercial Fisher) | Target ~$192/day solo
        payMultipliers = {
            [1] = 1.00,  -- SOLO: $48
            [2] = 2.20,  -- DUO:  ~$52.80 each
            [3] = 3.60,  -- TRIO: ~$57.60 each
            [4] = 5.40,  -- QUAD: ~$64.80 each
            [5] = 8.54   -- QUINT: ~$81.98 each
        }
    elseif job == 'Parcels' then
        -- Base: $12 | Max Target scales with group
        -- Delivery job - benefits from group efficiency
        -- Real-world equiv: ~$19/hr (Delivery Driver) | Target ~$152/day solo
        payMultipliers = {
            [1] = 1.00,  -- SOLO: $12
            [2] = 2.30,  -- DUO:  ~$13.80 each
            [3] = 3.90,  -- TRIO: ~$15.60 each
            [4] = 6.00,  -- QUAD: ~$18.00 each
            [5] = 8.50   -- QUINT: ~$20.40 each
        }
    else
        -- Fallback default (covers OilRig, Roadworks if not explicitly handled above)
        -- Real-world equiv: ~$28-35/hr (Construction/Oil Rig) | Target ~$224-280/day solo
        payMultipliers = {
            [1] = 1.00, [2] = 2.25, [3] = 3.90, [4] = 6.50, [5] = 9.75
        }
    end

    for k, v in pairs(_Jobs[job].OnDuty) do
        if v.Joiner == joiner then
            
            -- [1] COUNT GROUP SIZE
            local groupSize = 1 
            local groupMembers = {} 
            
            if v.Group then
                for k2, v2 in pairs(_Groups) do
                    if v2.Creator.ID == v.Joiner then
                        groupSize = groupSize + #v2.Members
                        groupMembers = v2.Members
                    end
                end
            end

            -- [2] CALCULATE PAYOUT
            local baseSalary = _Jobs[job].Salary or 0
            
            -- Get multiplier (Default to Max tier if group is huge)
            local multiplier = payMultipliers[groupSize] or payMultipliers[5] or 9.75
            
            local totalPot = math.floor(baseSalary * multiplier)
            local individualPay = math.floor(totalPot / groupSize)

            -- [DEBUG PRINT]
            print(string.format("^3[Labor Payout] Job: %s | Base: $%s | Size: %d | Each Gets: ~$ %s^7", 
                job, baseSalary, groupSize, individualPay))

            -- [3] PAY GROUP MEMBERS
            for _, member in ipairs(groupMembers) do
                exports['ocrp-phone']:NotificationRemoveById(member.ID, "LABOR_OBJ")
                if not paidOut[member.ID] then
                    paidOut[member.ID] = true
                    exports['ocrp-labor']:CompleteOffer(member.ID, job, individualPay)
                end
            end

            -- [4] PAY THE LEADER
            exports['ocrp-phone']:NotificationRemoveById(v.Joiner, "LABOR_OBJ")
            if not paidOut[v.Joiner] then
                paidOut[v.Joiner] = true
                exports['ocrp-labor']:CompleteOffer(v.Joiner, job, individualPay)
            end
            
            TriggerEvent(string.format("%s:Server:FinishJob", job), v.Joiner)
            exports['ocrp-labor']:OffDuty(job, v.Joiner, true)
        end
    end

    _offers[joiner] = nil
end)

exports('CompleteOffer', function(source, job, overridePay)
    local char = exports['ocrp-characters']:FetchCharacterSource(source)
    if char then
        -- LOGIC CHANGE: Check for override first, otherwise use Config Salary
        local grossSalary = 0
        
        if overridePay then
            grossSalary = overridePay
        elseif _Jobs[job] and _Jobs[job].Salary then
            grossSalary = _Jobs[job].Salary
        end

        local netSalary = grossSalary
        local taxAmount = 0

        -- 1. CALCULATE TAX (Using your finance export)
        if grossSalary > 0 then
            netSalary, taxAmount = exports['ocrp-finance']:CalculateIncomeTax(source, grossSalary)
        end

        -- 2. LOGGING
        exports['ocrp-base']:LoggerInfo(
            "Labor",
            string.format(
                "%s %s (%s) Completed %s - Gross: $%s | Net: $%s | Tax: $%s",
                char:GetData("First"), char:GetData("Last"), char:GetData("SID"),
                job, grossSalary, netSalary, taxAmount
            )
        )

        -- 3. PAY THE PLAYER
        if netSalary > 0 then
            exports['ocrp-finance']:BalanceDeposit(
                exports['ocrp-finance']:AccountsGetPersonal(char:GetData("SID")).Account,
                netSalary, 
                {
                    type = "paycheck",
                    title = "Paycheck",
                    description = string.format("Labor Pay: %s (Taxed: $%s)", job, taxAmount),
                    data = netSalary,
                })
        end

        -- 4. PAY THE GOVERNMENT
        if taxAmount > 0 then
            exports['ocrp-finance']:DepositTax(taxAmount, "Labor Tax Revenue from Shops")
        end

        -- Reputation is unaffected by pay cuts
        if _Jobs[job] and _Jobs[job].RepAward then
            exports['ocrp-characters']:RepAdd(source, job, _Jobs[job].RepAward)
        end
    end
end)

exports('FailOffer', function(joiner, job, timeout)
	local paidOut = {}
	for k, v in pairs(_Jobs[job].OnDuty) do
		if v.Joiner == joiner then
			if v.Group then
				for k2, v2 in pairs(_Groups) do
					if v2.Creator.ID == joiner then
						for k3, v3 in ipairs(v2.Members) do
							exports['ocrp-phone']:NotificationRemoveById(v3.ID, "LABOR_OBJ")
							if timeout ~= nil then
								exports['ocrp-phone']:NotificationAdd(
									v3.ID,
									"Job Failed",
									timeout.Message,
									os.time(),
									6000,
									"labor",
									{}
								)
							end
							if not paidOut[v3.ID] then
								paidOut[v3.ID] = true
								if not _Jobs[job]?.Timeout?.KeepRep then
									exports['ocrp-characters']:RepRemove(v3.ID, job, _Jobs[job].RepAward)
								end
							end
						end
					end
				end
			end
			exports['ocrp-phone']:NotificationRemoveById(joiner, "LABOR_OBJ")
			if timeout ~= nil then
				exports['ocrp-phone']:NotificationAdd(
					joiner,
					"Job Failed",
					timeout.Message,
					os.time(),
					6000,
					"labor",
					{}
				)
			end
			if not paidOut[v.Joiner] then
				paidOut[v.Joiner] = true
				if not _Jobs[job]?.Timeout?.KeepRep then
					exports['ocrp-characters']:RepRemove(joiner, job, _Jobs[job].RepAward)
				end
			end
			TriggerEvent(string.format("%s:Server:CancelJob", job), joiner)
			exports['ocrp-labor']:OffDuty(job, joiner, false, true)
		end
	end

	_offers[joiner] = nil
end)

exports('CancelOffer', function(joiner, job)
	for k, v in pairs(_Jobs[job].OnDuty) do
		if v.Joiner == joiner then
			if v.Group then
				for k2, v2 in pairs(_Groups) do
					if v2.Creator.ID == joiner then
						for k3, v3 in ipairs(v2.Members) do
							exports['ocrp-phone']:NotificationRemoveById(v3.ID, "LABOR_OBJ")
						end
					end
				end
			end

			exports['ocrp-phone']:NotificationRemoveById(joiner, "LABOR_OBJ")
			TriggerEvent(string.format("%s:Server:CancelJob", job), joiner)
			exports['ocrp-labor']:OffDuty(job, joiner, false, true)
		end
	end
end)

exports('CreateWorkgroup', function(source)
	local char = exports['ocrp-characters']:FetchCharacterSource(source)
	if char ~= nil then
		if char:GetData("ICU") ~= nil and not char:GetData("ICU").Released then
			return false
		end

		local myId = char:GetData("SID")
		for k, v in ipairs(_Groups) do
			if v.Creator.ID == source then
				return false
			end

			for k2, v2 in ipairs(v.Members) do
				if v2.ID == source then
					return false
				end
			end
		end

		local name = { First = char:GetData("First"), Last = char:GetData("Last") }

		if exports.ox_inventory:ItemsHas(char:GetData("SID"), 1, 'vpn', 1) then
		    local vpn = exports.ox_inventory:ItemsGetFirst(char:GetData("SID"), "vpn", 1)
		    local vpnName = vpn.MetaData.VpnName
		    if type(vpnName) == "string" then
		        local first, last = vpnName:match("^(%S+)%s*(.*)$")
		        name.First = first or vpnName
		        name.Last = last or ""
		    elseif type(vpnName) == "table" then
		        name.First = vpnName.First or name.First
		        name.Last = vpnName.Last or name.Last
		    end
		end

		table.insert(_Groups, {
			ID = source,
			Creator = {
				ID = source,
				SID = char:GetData("SID"),
				CharID = char:GetData("ID"),
				First = name.First,
				Last = name.Last,
			},
			Members = {},
		})

		return true
	else
		return false
	end
end)


exports('DisbandWorkgroup', function(source, force)
	for k, v in ipairs(_Groups) do
		if v.Creator.ID == source and (not _Groups[k].Working or force) then
			if _Groups[k].Working then
				exports['ocrp-labor']:OffDuty(_Groups[k].Job, v.Creator.ID, false, true)
			end
			for k2, v2 in ipairs(v.Members) do
				TriggerClientEvent("Labor:Client:WorkgroupDisbanded", v2.ID)
				exports['ocrp-phone']:NotificationAdd(
					v2.ID,
					"Job Activity",
					string.format(
						"%s %s Disbanded Your Workgroup",
						v.Creator.First,
						v.Creator.Last
					),
					os.time(),
					6000,
					"labor",
					{}
				)
			end

			table.remove(_Groups, k)
			return true
		end
	end
	return false
end)

exports('JoinWorkgroup', function(creator, source)
	local char = exports['ocrp-characters']:FetchCharacterSource(source)
	if char ~= nil and char:GetData("TempJob") == nil then
		if char:GetData("ICU") ~= nil and not char:GetData("ICU").Released then
			return false
		end

		local myId = char:GetData("SID")
		for k, v in ipairs(_Groups) do
			if v.Creator.ID == source then
				return false
			end

			for k2, v2 in ipairs(v.Members) do
				if v2.ID == source then
					return false
				end
			end
		end

		for k, v in ipairs(_Groups) do
			if v.Creator.ID == creator then
				if #_Groups[k].Members < 4 and not _Groups[k].Working then
					for k2, v2 in ipairs(_Groups[k].Members) do
						if v2.ID == source then
							return
						end
					end

					local name = { First = char:GetData("First"), Last = char:GetData("Last") }
							
					if exports.ox_inventory:ItemsHas(char:GetData("SID"), 1, 'vpn', 1) then
					    local vpn = exports.ox_inventory:ItemsGetFirst(char:GetData("SID"), "vpn", 1)
					    local vpnName = vpn.MetaData.VpnName
					    if type(vpnName) == "string" then
					        local first, last = vpnName:match("^(%S+)%s*(.*)$")
					        name.First = first or vpnName
					        name.Last = last or ""
					    elseif type(vpnName) == "table" then
					        name.First = vpnName.First or name.First
					        name.Last = vpnName.Last or name.Last
					    end
					end

					local d = {
						ID = source,
						SID = char:GetData("SID"),
						CharID = char:GetData("ID"),
						First = name.First,
						Last = name.Last,
					}
					table.insert(_Groups[k].Members, d)

					exports['ocrp-phone']:NotificationAdd(
						v.Creator.ID,
						"Job Activity",
						string.format("%s %s Joined Your Workgroup", name.First, name.Last),
						os.time(),
						6000,
						"labor",
						{}
					)

					return true
				end
			end
		end
		return false
	else
		return false
	end
end)

exports('RequestWorkgroup', function(group, source)
	if _pendingInvites[source] == nil then
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		if char ~= nil and char:GetData("TempJob") == nil then
			if char:GetData("ICU") ~= nil and not char:GetData("ICU").Released then
				return false
			end

			local myId = char:GetData("SID")
			for k, v in ipairs(_Groups) do
				if v.Creator.ID == source then
					return false
				end

				for k2, v2 in ipairs(v.Members) do
					if v2.ID == source then
						return false
					end
				end
			end

			for k, v in ipairs(_Groups) do
				if v.Creator.ID == group.Creator.ID then
					if #_Groups[k].Members < 4 and not _Groups[k].Working then
						for k2, v2 in ipairs(_Groups[k].Members) do
							if v2.ID == source then
								return
							end
						end

						_pendingInvites[source] = group.Creator.ID

						local name = { First = char:GetData("First"), Last = char:GetData("Last") }

						if exports.ox_inventory:ItemsHas(char:GetData("SID"), 1, 'vpn', 1) then
						    local vpn = exports.ox_inventory:ItemsGetFirst(char:GetData("SID"), "vpn", 1)
						    local vpnName = vpn.MetaData.VpnName
						    if type(vpnName) == "string" then
						        local first, last = vpnName:match("^(%S+)%s*(.*)$")
						        name.First = first or vpnName
						        name.Last = last or ""
						    elseif type(vpnName) == "table" then
						        name.First = vpnName.First or name.First
						        name.Last = vpnName.Last or name.Last
						    end
						end

						exports['ocrp-phone']:NotificationAdd(
							v.Creator.ID,
							"Job Activity",
							string.format("%s %s Request To Join Your Group", name.First, name.Last),
							os.time(),
							20000,
							"labor",
							{
								accept = "Labor:Client:AcceptRequest",
								cancel = "Labor:Client:DeclineRequest",
							},
							{
								source = source,
							}
						)

						SetTimeout(30 * 1000, function()
							if _pendingInvites[source] ~= nil then
								_pendingInvites[source] = nil

								exports['ocrp-phone']:NotificationAdd(
									source,
									"Job Activity",
									"Your Group Request Was Ignored",
									os.time(),
									4000,
									"labor",
									{}
								)
							end
						end)

						return true
					end
				end
			end
			return false
		else
			return false
		end
	end
end)

exports('LeaveWorkgroup', function(group, source)
	local char = exports['ocrp-characters']:FetchCharacterSource(source)
	if char ~= nil then
		local myId = char:GetData("SID")
		for k, v in ipairs(_Groups) do
			if v.Creator.ID == group.Creator.ID then
				for k2, v2 in ipairs(v.Members) do
					if v2.ID == source then
						table.remove(_Groups[k].Members, k2)

						exports['ocrp-phone']:NotificationAdd(
							v.Creator.ID,
							"Job Activity",
							string.format("%s %s Left Your Workgroup", v2.First, v2.Last),
							os.time(),
							6000,
							"labor",
							{}
						)

						return true
					end
				end
			end
		end
		return false
	else
		return false
	end
end)

exports('SendWorkgroupEvent', function(joiner, event, ...)
	for k, v in ipairs(_Groups) do
		if v.Creator.ID == joiner then
			for k2, v2 in ipairs(v.Members) do
				TriggerClientEvent(event, v2.ID, ...)
			end

			TriggerClientEvent(event, v.Creator.ID, ...)
			return
		end
	end

	TriggerClientEvent(event, joiner, ...)
end)

exports('OnDuty', function(job, joiner, isWorkgroup, data)
	if _Jobs[job] ~= nil then
		if (_Jobs[job].Limit == 0) or #_Jobs[job].OnDuty < _Jobs[job].Limit then
			table.insert(_Jobs[job].OnDuty, {
				Joiner = joiner,
				Group = isWorkgroup,
				Data = data or {},
			})

			if isWorkgroup then
				for k, v in ipairs(_Groups) do
					if v.Creator.ID == joiner then
						TriggerEvent(string.format("%s:Server:OnDuty", job), joiner, v.Members, isWorkgroup,
							data or {})
						_Groups[k].Job = job
						_Groups[k].Working = true
						return true
					end
				end

				TriggerEvent(string.format("%s:Server:OnDuty", job), joiner, {}, false, data or {})
			else
				TriggerEvent(string.format("%s:Server:OnDuty", job), joiner, {}, isWorkgroup, data or {})
			end
			return true
		else
			return false
		end
	else
		return false
	end
end)

exports('OffDuty', function(job, joiner, wasFinished, noAlert)
	if _Jobs[job] ~= nil then
		for k, v in ipairs(_Jobs[job].OnDuty) do
			if v.Joiner == joiner then
				if v.Group then
					for k, v in ipairs(_Groups) do
						if v.Creator.ID == joiner then
							for k2, v2 in ipairs(v.Members) do
								local c = exports['ocrp-characters']:FetchCharacterSource(v2.ID)
								if c ~= nil then
									c:SetData("TempJob", nil)
									exports['ocrp-phone']:NotificationRemoveById(v2.ID, "LABOR_OBJ")
									TriggerEvent(string.format("%s:Server:OffDuty", job), v2.ID, joiner)

									if not noAlert then
										if wasFinished then
											exports['ocrp-phone']:NotificationAdd(
												v2.ID,
												"Job Activity",
												"You finished a job",
												os.time(),
												6000,
												"labor",
												{}
											)
										else
											exports['ocrp-phone']:NotificationAdd(
												v2.ID,
												"Job Activity",
												"You quit a job",
												os.time(),
												6000,
												"labor",
												{}
											)
										end
									end
								end
							end
							_Groups[k].Working = false
						end
					end
				end
				table.remove(_Jobs[job].OnDuty, k)

				_offers[joiner] = nil

				local char = exports['ocrp-characters']:FetchCharacterSource(joiner)
				if char then
					char:SetData("TempJob", nil)
					exports['ocrp-phone']:NotificationRemoveById(joiner, "LABOR_OBJ")
					TriggerEvent(string.format("%s:Server:OffDuty", job), joiner, joiner)
					if not noAlert then
						if wasFinished then
							exports['ocrp-phone']:NotificationAdd(
								joiner,
								"Job Activity",
								"You finished a job",
								os.time(),
								6000,
								"labor",
								{}
							)
						else
							exports['ocrp-phone']:NotificationAdd(
								joiner,
								"Job Activity",
								"You quit a job",
								os.time(),
								6000,
								"labor",
								{}
							)
							TriggerEvent(string.format("%s:Server:CancelJob", job), joiner)
						end
					end
					return true
				end
			end
		end
		return false
	else
		return false
	end
end)

exports('JailSentenced', function(source)
	for k, v in pairs(_Jobs) do
		if not v.Restricted or not v.Restricted.state or v.Restricted.state ~= "SCRIPT_PRISON_JOB" then
			if v.Restricted then
				exports['ocrp-labor']:FailOffer(source, k)
			else
				exports['ocrp-labor']:OffDuty(k, source, false, true)
			end
		end
	end
end)

exports('JailReleased', function(source)
	for k, v in pairs(_Jobs) do
		if v.Restricted and v.Restricted.state and v.Restricted.state == "SCRIPT_PRISON_JOB" then
			exports['ocrp-labor']:OffDuty(k, source, false, true)
		end
	end
end)

exports('GetOffers', function()
	return _offers
end)
