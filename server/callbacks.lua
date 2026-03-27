function RegisterCallbacks()
	exports["ocrp-base"]:RegisterServerCallback("Labor:GetJobs", function(source, data, cb)
		cb(exports['ocrp-labor']:GetJobs())
	end)
	exports["ocrp-base"]:RegisterServerCallback("Labor:GetGroups", function(source, data, cb)
		cb(exports['ocrp-labor']:GetGroups())
	end)

	exports["ocrp-base"]:RegisterServerCallback("Labor:GetReputations", function(source, data, cb)
		cb(exports['ocrp-characters']:RepView(source))
	end)

	exports["ocrp-base"]:RegisterServerCallback("Labor:AcceptRequest", function(source, data, cb)
		if _pendingInvites[data.source] ~= nil then
			local state = exports['ocrp-labor']:JoinWorkgroup(_pendingInvites[data.source], data.source)

			if state then
				exports['ocrp-phone']:NotificationAdd(
					data.source,
					"Job Activity",
					"You Joined A Workgroup",
					os.time(),
					6000,
					"labor",
					{}
				)
			end

			_pendingInvites[data.source] = nil
			cb(state)
		else
			cb(false)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Labor:DeclineRequest", function(source, data, cb)
		if _pendingInvites[data.source] ~= nil then
			_pendingInvites[data.source] = nil

			exports['ocrp-phone']:NotificationAdd(
				data.source,
				"Job Activity",
				"Your Group Request Was Denied",
				os.time(),
				6000,
				"labor",
				{}
			)

			exports['ocrp-phone']:NotificationAdd(
				source,
				"Labor Activity",
				"You Denied A Group Request",
				os.time(),
				6000,
				"labor",
				{}
			)

			cb(true)
		else
			cb(false)
		end
	end)
end
