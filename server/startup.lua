--[[
	Rep Ideas?

	Farming: Sell food mats in bulk?
	Salvage: Gain access to chop-lists (Will be a seperate thing from boosting, chopping will be NPC-driven stuff that will give raw materials and rarely car parts opposed to boosting)
	Garbage: Gain access to pawn shop stuff allowing people to sell off chains/watches/etc
	Mining: Gain access to selling gems? And/Or crafting bench to smelt?
	Hunting: Gain access to selling hides?
	Fishing: ????
]]
local jobPeds = {
    {
        model = "s_m_y_garbage",
        coords = vector3(-348.940, -1570.224, 24.228),
        heading = 340.561
    },
    -- add more peds here if needed
}

local spawnedPeds = {} -- We'll store all created ped handles here

AddEventHandler("Labor:Server:Startup", function()
	-- exports['ocrp-labor']:RegisterJob(
	-- 	"HouseRobbery",
	-- 	"House Robbery",
	-- 	4,
	-- 	0,
	-- 	75,
	-- 	{
	-- 		state = "SCRIPT_HOUSE_ROBBERY",
	-- 	},
	-- 	{
	-- 		{ label = "Rank 1", value = 1000 },
	-- 		{ label = "Rank 2", value = 3000 },
	-- 		{ label = "Rank 3", value = 6000 },
	-- 		{ label = "Rank 4", value = 16000 },
	-- 		{ label = "Rank 5", value = 30000 },
	-- 	},
	-- 	false,
	-- 	{
	-- 		Duration = 60 * 10,
	-- 		Message = "If you wont do the job, I'll give it to someone else",
	-- 	}
	-- )
	-- exports['ocrp-labor']:RegisterJob(
	-- 	"OxyRun",
	-- 	"Oxy",
	-- 	4,
	-- 	0,
	-- 	75,
	-- 	{
	-- 		state = "SCRIPT_OXY_RUN",
	-- 	},
	-- 	{
	-- 		{ label = "Rank 1", value = 1000 },
	-- 		{ label = "Rank 2", value = 2000 },
	-- 		{ label = "Rank 3", value = 4000 },
	-- 		{ label = "Rank 4", value = 8000 },
	-- 		{ label = "Rank 5", value = 12000 },
	-- 	},
	-- 	false,
	-- 	{
	-- 		Duration = 60 * 20,
	-- 		Message = "You took too damn long, maybe next time",
	-- 	}
	-- )
	-- exports['ocrp-labor']:RegisterJob(
	-- 	"WeedRun",
	-- 	"Weed Distribution",
	-- 	0,
	-- 	0,
	-- 	75,
	-- 	{
	-- 		state = "SCRIPT_WEED_RUN",
	-- 	},
	-- 	{
	-- 		{ label = "Rank 1",  value = 1000 },
	-- 		{ label = "Rank 2",  value = 2500 },
	-- 		{ label = "Rank 3",  value = 5000 },
	-- 		{ label = "Rank 4",  value = 10000 },
	-- 		{ label = "Rank 5",  value = 25000 },
	-- 		{ label = "Rank 6",  value = 50000 },
	-- 		{ label = "Rank 7",  value = 100000 },
	-- 		{ label = "Rank 8",  value = 250000 },
	-- 		{ label = "Rank 9",  value = 500000 },
	-- 		{ label = "Rank 10", value = 1000000 },
	-- 	},
	-- 	false,
	-- 	{
	-- 		KeepRep = true,
	-- 		Duration = 60 * 20,
	-- 		Message = "Let Me Know If You Want To Do More Runs",
	-- 	}
	-- )
	-- exports['ocrp-labor']:RegisterJob(
	-- 	"CornerDealing",
	-- 	"Corner Dealing",
	-- 	4,
	-- 	0,
	-- 	75,
	-- 	{
	-- 		state = "SCRIPT_CORNER_DEALING",
	-- 	},
	-- 	{
	-- 		{ label = "Rank 1",  value = 1000 },
	-- 		{ label = "Rank 2",  value = 2500 },
	-- 		{ label = "Rank 3",  value = 5000 },
	-- 		{ label = "Rank 4",  value = 10000 },
	-- 		{ label = "Rank 5",  value = 25000 },
	-- 		{ label = "Rank 6",  value = 50000 },
	-- 		{ label = "Rank 7",  value = 100000 },
	-- 		{ label = "Rank 8",  value = 250000 },
	-- 		{ label = "Rank 9",  value = 500000 },
	-- 		{ label = "Rank 10", value = 1000000 },
	-- 	},
	-- 	false,
	-- 	{
	-- 		KeepRep = true,
	-- 		Duration = 60 * 20,
	-- 		Message = "Let me know if you have anymore product you want to sell",
	-- 	}
	-- )

	exports['ocrp-labor']:RegisterJob("Prison", "U SHOULDNT SEE THIS LOL", 0, 0, 0, {
		state = "SCRIPT_PRISON_JOB",
	}, {}, true)

	exports['ocrp-labor']:RegisterJob("Hunting", "Hunting", 0, 9, math.random(5, 12), false, {
		{ label = "Rank 1", value = 1000 },
		{ label = "Rank 2", value = 1300 },
		{ label = "Rank 3", value = 1500 },
		{ label = "Rank 4", value = 1800 },
		{ label = "Rank 5", value = 2200 },
		{ label = "Rank 6", value = 2700 },
		{ label = "Rank 7", value = 3200 },
		{ label = "Rank 8", value = 4500 },
	})
	exports['ocrp-labor']:RegisterJob("Mining", "Mining", 0, 24, 75, false, {
		{ label = "Rank 1", value = 1500 },
		{ label = "Rank 2", value = 3000 },
		{ label = "Rank 3", value = 7000 },
		{ label = "Rank 4", value = 10000 },
		{ label = "Rank 5", value = 12000 },
	})
	exports['ocrp-labor']:RegisterJob("Farming", "Farming", 0, 14, math.random(2, 6))

	exports['ocrp-labor']:RegisterJob("Salvaging", "Salvaging", 0, 18, math.random(2, 6), false, {
		{ label = "Rank 1",   value = 650 },
		{ label = "Rank 2",   value = 850 },
		{ label = "Rank 3",   value = 1050 },
		{ label = "Rank 4",   value = 1300 },
		{ label = "Rank 5",   value = 1550 },
		{ label = "Rank 6",   value = 1850 },
		{ label = "Rank 7",   value = 2100 },
		{ label = "Rank 8",   value = 2500 },
		{ label = "Rank 9",   value = 3000 },
		{ label = "Pls Stop", value = 4000 },
	})
	exports['ocrp-labor']:RegisterJob("Garbage", "Garbage", 1, 13, math.random(2, 6), false, {
		{ label = "Rank 1", value = 650 },
		{ label = "Rank 2", value = 750 },
		{ label = "Rank 3", value = 990 },
		{ label = "Rank 4", value = 1150 },
		{ label = "Rank 5", value = 1500 },
	},
	false,
	{
		KeepRep = true,
		Duration = 60 * 15,
		Message = "Comeback after 15 minutes.",
	}
	)
	exports['ocrp-labor']:RegisterJob("Fishing", "Fishing", 0, 48, 75)

	-- exports['ocrp-labor']:RegisterJob("Parcels", "Parcel Delivery", 0, 12, math.random(3, 8), false, {
	-- 	{ label = "Rank 1", value = 800 },
	-- 	{ label = "Rank 2", value = 1200 },
	-- 	{ label = "Rank 3", value = 1600 },
	-- 	{ label = "Rank 4", value = 2200 },
	-- 	{ label = "Rank 5", value = 2800 },
	-- 	{ label = "Rank 6", value = 3500 },
	-- 	{ label = "Rank 7", value = 4200 },
	-- })

	-- exports['ocrp-labor']:RegisterJob("OilRig", "Oil Rig Operations", 0, 28, math.random(4, 8), false, {
	-- 	{ label = "Rank 1", value = 1500 },
	-- 	{ label = "Rank 2", value = 2500 },
	-- 	{ label = "Rank 3", value = 3500 },
	-- 	{ label = "Rank 4", value = 5000 },
	-- 	{ label = "Rank 5", value = 7000 },
	-- 	{ label = "Rank 6", value = 9000 },
	-- 	{ label = "Rank 7", value = 11000 },
	-- 	{ label = "Rank 8", value = 14000 },
	-- })

	-- exports['ocrp-labor']:RegisterJob("Roadworks", "Road Construction", 0, 19, math.random(3, 7), false, {
	-- 	{ label = "Rank 1", value = 900 },
	-- 	{ label = "Rank 2", value = 1400 },
	-- 	{ label = "Rank 3", value = 1900 },
	-- 	{ label = "Rank 4", value = 2600 },
	-- 	{ label = "Rank 5", value = 3400 },
	-- 	{ label = "Rank 6", value = 4200 },
	-- 	{ label = "Rank 7", value = 5200 },
	-- })

	exports['ocrp-labor']:RegisterJob("Coke", "THIS SHOULD NOT BE SEEN", 1, 0, 75, {
		state = "SCRIPT_COKE_RUN",
	}, {
		{ label = "Rank 1", value = 1500 },
		{ label = "Rank 2", value = 3000 },
		{ label = "Rank 3", value = 7000 },
		{ label = "Rank 4", value = 10000 },
		{ label = "Rank 5", value = 12000 },
	}, true)

	--exports['ocrp-labor']:RegisterJob("Trucking", "Trucking", 0, 1005, 100)
end)

