local _JOB = "Garbage"
local _JOBSKILL = "garbaging"
local model = `prop_rub_binbag_sd_02` -- example
local model2 = `prop_rub_binbag_06`   -- 05, 03, prop_rub_cardpile_07, 04, prop_rub_cardpile_09
local models = {                      -- list of random models
	`prop_rub_binbag_sd_02`,
	`prop_rub_binbag_06`,
	`prop_rub_binbag_05`,
	`prop_rub_binbag_03`,
	`prop_rub_cardpile_07`,
	`prop_rub_binbag_04`,
	`prop_rub_cardpile_09`
}
local _joiners = {}
local _Garbage = {}
local _activeTrashObjects = {} -- [joiner] = { netId1, netId2, ... }
local _jobCooldowns = {}       -- [SID] = os.time() when they finished the job
local COOLDOWN_TIME = 25 * 60  -- 15 minutes in seconds
local isCooldown = false
local _highClassLoot = {
	"ironbar",
	"heavy_glue",
}

local _benchFragment = {
	"mechanical_fragment1",
	"mechanical_fragment2",
	"mechanical_fragment3",
	"mechanical_fragment4",
	-- "electrical_fragment1",
	-- "electrical_fragment2",
	-- "electrical_fragment3",
	-- "electrical_fragment4",
}

local _rareLoot = {
	"lockpick",
}

local _lootTable = {
	"scrapmetal",
	"rubber",
	"plastic",
	"copperwire",
	"glue",
	"electronic_parts",
}

local _GarbageRoutes = {
	{
		id = 1,
		coords = vector3(274.442, -84.17, 70.120),
		location = "Vinewood",
		radius = 250,
		count = 0,
		truckRental = false,
		garEntity = nil,
		trash = { --double check
			vector3(262.86, -86.93, 69.07 + 1.0),
			vector3(263.59, -86.45, 69.07 + 1.0),
			vector3(262.48, -85.75, 69.07 + 1.0),
			vector3(254.28, -58.12, 68.87 + 1.0),
			vector3(255.63, -58.48, 68.87 + 1.0),
			vector3(275.66, -54.93, 68.44 + 1.7),
			vector3(276.34, -55.65, 68.44 + 1.7),
			vector3(276.42, -55.09, 68.44 + 1.7),
			vector3(298.91, -60.96, 68.60 + 1.7),
			vector3(299.68, -61.11, 68.60 + 1.7),
			vector3(298.26, -61.03, 68.58 + 1.7),
			vector3(300.49, -76.42, 68.57 + 1.7),
			vector3(299.66, -76.57, 68.57 + 1.7),
			vector3(299.77, -77.52, 68.57 + 1.7),
			vector3(191.64, -129.39, 61.86 + 1.7),
			vector3(192.30, -129.87, 61.86 + 1.7),
			vector3(169.60, -67.65, 66.89 + 1.7),
			vector3(170.04, -66.95, 66.88 + 1.7),
			vector3(189.48, -40.51, 66.84 + 1.7),
			vector3(188.59, -39.74, 66.80 + 1.7),
			vector3(220.07, -84.68, 67.74 + 1.7),
			vector3(219.67, -85.39, 67.74 + 1.7),
			vector3(230.723, -119.219, 69.444 + 0.5), -- new
			vector3(237.128, -135.077, 63.103 + 0.5),
			vector3(275.667, -168.204, 59.407 + 0.5),
			vector3(315.236, -182.464, 56.654 + 0.5),
			vector3(318.198, -184.287, 56.614 + 0.5),
			vector3(343.909, -129.720, 66.152 + 0.5),
			vector3(382.001, -94.091, 66.274 + 0.5),
			vector3(344.649, -91.100, 67.118 + 0.5),
		}
	},
	{
		id = 2,
		coords = vector3(-626.002, -935.058, 22.284),
		location = "Little Seoul",
		radius = 250,
		count = 0,
		truckRental = false,
		garEntity = nil,
		trash = {
			vector3(-656.17, -922.07, 22.69 + 0.6),
			vector3(-655.58, -921.94, 22.74 + 0.6),
			vector3(-654.72, -919.32, 22.90 + 0.6),
			vector3(-655.62, -889.00, 24.04 + 0.6),
			vector3(-655.92, -888.91, 24.06 + 0.6),
			vector3(-661.50, -888.91, 23.95 + 0.6),
			vector3(-661.58, -889.88, 23.95 + 0.6),
			vector3(-690.19, -889.75, 23.83 + 0.6),
			-- vector3(-655.86, -977.67, 24.01 - 1.50), --need to double check
			vector3(-568.52, -857.36, 25.84 + 0.6),
			vector3(-569.55, -860.04, 25.76 + 0.6),
			vector3(-571.50, -901.32, 25.03 + 0.6),
			vector3(-572.82, -903.87, 25.03 + 0.6),
			vector3(-715.57, -856.43, 22.32 + 0.6),
			vector3(-717.86, -881.78, 22.97 + 0.6),
			vector3(-717.02, -880.17, 22.92 + 0.6),
			vector3(-737.38, -812.63, 22.20 + 0.9),
			vector3(-811.43, -843.90, 19.59 + 0.9),
			vector3(-526.026, -878.498, 24.543 + 0.6), --new
			vector3(-521.015, -878.303, 24.561 + 0.6),
			vector3(-558.479, -965.409, 22.820 + 0.6),
			vector3(-557.735, -978.385, 21.513 + 0.6),
			vector3(-561.875, -973.331, 21.513 + 0.6),
			vector3(-592.059, -979.459, 21.665 + 0.6),
			vector3(-600.991, -983.902, 21.665 + 0.6),
			vector3(-672.872, -950.067, 20.586 + 0.6),
			vector3(-657.552, -945.802, 21.107 + 0.6),
		}
	},
	{
		id = 3,
		coords = vector3(97.330, -844.267, 30.948),
		location = "Downtown",
		radius = 350,
		count = 0,
		truckRental = false,
		garEntity = nil,
		trash = {
			vector3(52.11, -831.13, 30.12 + 0.9),
			vector3(49.57, -830.31, 30.13 + 0.9),
			vector3(75.96, -873.92, 29.82 + 0.7),
			vector3(74.89, -876.57, 29.78 + 0.7),
			-- vector3(74.81, -857.47, 31.15 + 1.0),
			vector3(20.07, -952.59, 28.69 + 0.7),
			vector3(24.48, -983.31, 28.87 + 0.7),
			vector3(5.00, -976.23, 28.89 + 0.7),
			vector3(-10.61, -967.89, 28.86 + 0.7),
			vector3(-7.74, -931.19, 28.70 + 0.7),
			vector3(-23.82, -970.61, 28.70 + 0.7),
			vector3(5.58, -1029.08, 28.47 + 0.7),
			vector3(-9.65, -1038.13, 28.29 + 0.7),
			vector3(-8.44, -1035.89, 28.38 + 0.7),
			vector3(-19.46, -1034.72, 28.21 + 0.7),
			vector3(-33.42, -1029.36, 28.11 + 0.7),
			vector3(32.24, -1011.32, 28.75 + 0.7),
			vector3(42.55, -997.42, 28.68 + 0.7),
			vector3(51.19, -1000.11, 28.69 + 0.7),
			vector3(55.64, -997.56, 28.69 + 0.7),
			vector3(52.29, -963.72, 28.68 + 0.7), --new
			vector3(76.43, -1005.07, 28.65 + 0.7),
			vector3(133.12, -993.85, 28.65 + 0.7),
			vector3(163.45, -976.23, 28.89 + 0.7),
			vector3(160.12, -934.29, 29.03 + 0.7),
			vector3(187.79, -898.55, 27.61 + 0.7),
			vector3(127.46, -877.57, 29.85 + 0.7),
			vector3(195.43, -856.51, 29.81 + 0.7),
			vector3(158.41, -778.97, 30.96 + 0.7),
			vector3(98.87, -817.80, 30.65 + 0.7),
			vector3(35.18, -813.80, 30.55 + 0.7),
			vector3(5.64, -729.33, 31.41 + 0.7),
			vector3(5.30, -725.80, 31.40 + 0.7),
		}
	},
	{
		id = 4,
		coords = vector3(-1099.901, -1328.459, 5.238),
		location = "Vespucci",
		radius = 550,
		count = 0,
		truckRental = false,
		garEntity = nil,
		trash = { --need more add trash
			vector3(-1098.84, -1286.07, 4.81 + 0.7),
			vector3(-1101.98, -1286.81, 5.80 + 0.7),
			vector3(-1075.35, -1271.52, 5.19 + 0.7),
			vector3(-1094.84, -1254.71, 4.70 + 0.7),
			vector3(-1101.29, -1259.87, 4.63 + 0.7),
			vector3(-1104.30, -1242.28, 3.04 + 0.7),
			vector3(-1120.66, -1240.14, 2.53 + 0.7),
			vector3(-1109.54, -1224.22, 2.85 + 0.7),
			vector3(-1102.85, -1232.47, 3.27 + 0.7),
			vector3(-1114.58, -1251.50, 2.42 + 0.7),
			vector3(-1120.67, -1203.51, 1.76 + 0.7),
			vector3(-1115.05, -1210.00, 1.83 + 0.7),
			vector3(-1113.71, -1217.29, 2.77 + 0.7),
			vector3(-1136.02, -1207.03, 1.88 + 0.7),
			vector3(-1132.88, -1213.88, 2.17 + 0.7),
			vector3(-1145.56, -1189.16, 1.89 + 0.7),
			vector3(-1129.38, -1180.08, 1.62 + 0.7),
			vector3(-1104.48, -1181.85, 1.59 + 0.7),
			vector3(-1216.56, -1351.19, 3.56 + 0.7),
			vector3(-1218.65, -1352.19, 3.50 + 0.7),
			vector3(-1199.10, -1342.63, 4.14 + 0.7),
			vector3(-1226.05, -1313.99, 3.63 + 0.7),
			vector3(-1202.84, -1308.26, 4.23 + 0.7),
			-- vector3(-116.96, -1394.72, 5.39 + 0.7),
			vector3(-1168.70, -1398.83, 4.82 + 0.7),
			vector3(-1178.58, -1404.76, 5.36 + 0.7),
			vector3(-1153.15, -1417.40, 4.23 + 0.7),
			vector3(-1148.26, -1417.80, 5.06 + 0.7),
			vector3(-1147.69, -1412.93, 4.35 + 0.7),
			vector3(-1147.20, -1384.24, 4.48 + 0.7),
			vector3(-1147.23, -1380.94, 4.43 + 0.7),
			vector3(-913.955, -1171.817, 4.205 + 0.7), --new
			vector3(-882.719, -1231.917, 4.911 + 0.7),
			vector3(-841.917, -1259.197, 4.485 + 0.7),
			vector3(-906.797, -1391.430, 4.504 + 0.7),
			vector3(-899.754, -1482.924, 4.504 + 0.7),
			vector3(-933.111, -1510.533, 5.155 + 0.7),
			vector3(-1076.293, -1499.984, 4.439 + 0.7),
			vector3(-1194.310, -1376.265, 5.300 + 0.7),
			vector3(-1018.095, -1120.566, 1.441 + 0.7),
			vector3(-1034.362, -1131.241, 1.555 + 0.7),
			vector3(-1055.108, -1144.338, 1.494 + 0.7),
			vector3(-1076.465, -1166.474, 1.494 + 0.7),
		}
	},
	{
		id = 5,
		coords = vector3(146.379, -1619.73, 29.33),
		location = "South Los Santos",
		radius = 550,
		count = 0,
		truckRental = false,
		garEntity = nil,
		trash = { --doubled check ---need to add more
			vector3(151.77, -1625.51, 29.30),
			vector3(168.04, -1616.57, 29.40),
			vector3(132.58, -1597.47, 29.38),
			vector3(135.40, -1594.66, 28.80 + 0.5),
			vector3(142.53, -1581.56, 29.36),
			vector3(151.32, -1570.15, 29.28),
			vector3(180.24, -1540.61, 29.08),
			vector3(186.74, -1550.04, 29.08),
			vector3(191.01, -1554.04, 29.15),
			vector3(231.59, -1505.45, 29.20),
			vector3(232.25, -1505.22, 29.20),
			vector3(273.43, -1503.94, 30.0),
			vector3(273.67, -1504.71, 29.2),
			vector3(269.39, -1523.82, 29.31 + 0.8),
			vector3(153.94, -1655.09, 29.3),
			vector3(162.19, -1652.80, 29.35),
			vector3(145.97, -1652.86, 30.3),
			vector3(140.92, -1666.58, 30.0),
			vector3(130.21, -1671.89, 29.25),
			vector3(134.93, -1684.46, 29.33),
			vector3(146.09, -1700.14, 29.1),
			vector3(125.05, -1709.94, 29.2),
			vector3(99.96, -1625.94, 29.5),
			vector3(80.84, -1637.52, 29.2),
			vector3(-106.292, -1605.932, 31.127 + 0.7), -- new
			vector3(-99.210, -1580.545, 30.976 + 0.7),
			vector3(-10.401, -1565.248, 28.645 + 0.7),
			vector3(10.023, -1595.937, 28.629 + 0.7),
			vector3(24.697, -1597.929, 28.618 + 0.7),
			vector3(140.566, -1433.560, 28.684 + 0.7),
			vector3(100.842, -1432.506, 28.631 + 0.7),
			vector3(52.324, -1426.331, 28.681 + 0.7),
			vector3(242.701, -1695.020, 28.654 + 0.7),
			vector3(263.349, -1676.919, 28.671 + 0.7),
			vector3(286.789, -1687.124, 28.668 + 0.7),
			vector3(302.684, -1700.965, 28.701 + 0.7),
			vector3(302.373, -1722.640, 28.479 + 0.7),
			vector3(335.297, -1729.126, 28.776 + 0.7),
		}
	},
	{
		id = 6,
		coords = vector3(-766.331, -281.512, 53.999),
		location = "RockFord Hills",
		radius = 550,
		count = 0,
		truckRental = false,
		garEntity = nil,
		trash = { --double check --need to add more trash
			vector3(-782.62, -253.06, 36.55 + 0.7),
			vector3(-771.77, -219.55, 36.62 + 0.7),
			vector3(-771.63, -220.37, 36.62 + 0.7),
			vector3(-834.27, -128.00, 36.91 + 0.5),
			vector3(-886.91, -212.19, 38.43 + 0.7),
			vector3(-887.54, -211.91, 38.43 + 0.7),
			vector3(-858.70, -240.46, 38.52 + 0.9),
			vector3(-856.17, -240.49, 38.52 + 1),
			vector3(-892.79, -308.84, 38.91 + 0.6),
			vector3(-893.76, -309.69, 38.91 + 0.6),
			vector3(-906.49, -316.00, 38.82 + 0.6),
			vector3(-954.63, -334.97, 37.27 + 0.6),
			vector3(-941.22, -337.01, 39.20 + 0.65),
			vector3(-992.61, -327.36, 37.20 + 0.65),
			vector3(-834.84, -317.68, 37.29 + 0.7),
			vector3(-835.99, -317.62, 37.29 + 0.7),
			vector3(-860.57, -355.42, 38.01 + 0.7),
			vector3(-875.93, -381.95, 38.63 + 0.7),
			vector3(-874.71, -382.24, 38.63 + 0.7),
			vector3(-545.00, -386.74, 34.42 + 0.7), -- new
			vector3(-521.71, -332.56, 34.46 + 0.7),
			vector3(-541.73, -274.63, 34.48 + 0.7),
			vector3(-628.49, -162.05, 37.10 + 0.7),
			vector3(-690.33, -93.70, 37.21 + 0.7),
			vector3(-713.82, -65.50, 36.99 + 0.7),
			vector3(-837.70, -173.65, 36.82 + 0.7),
			vector3(-929.18, -118.23, 37.05 + 0.7),
			vector3(-964.62, -183.58, 37.14 + 0.7),
			vector3(-961.32, -187.59, 37.12 + 0.7),
		}
	},
	{
		id = 7,
		coords = vector3(1815.581, 3697.691, 33.997),
		location = "SandyShores",
		radius = 1050,
		count = 0,
		truckRental = false,
		garEntity = nil,
		trash = {
			vector3(1819.69, 3718.04, 33.01 + 0.6),
			vector3(1821.02, 3718.46, 33.01 + 0.6),
			vector3(1775.93, 3733.97, 33.29 + 0.6),
			vector3(1777.22, 3758.77, 33.13 + 0.6),
			vector3(1778.45, 3759.12, 33.13 + 0.6),
			vector3(1747.19, 3709.60, 33.48 + 0.6),
			vector3(1746.84, 3710.37, 33.48 + 0.6),
			vector3(1689.33, 3753.64, 33.62 + 0.6),
			vector3(1690.57, 3752.42, 33.62 + 0.6),
			vector3(1695.03, 3748.91, 34.17),
			vector3(1749.49, 3780.41, 33.43 + 0.6),
			vector3(1770.79, 3742.98, 33.18 + 0.6),
			vector3(1789.11, 3714.85, 33.51 + 0.6),
			vector3(1839.305, 3669.774, 33.021 + 0.6),
			vector3(1871.080, 3686.588, 33.578 + 0.6),
			vector3(1820.229, 3686.836, 33.549 + 0.6),
			vector3(1897.45, 3711.25, 32.08 + 0.6),
			vector3(1906.52, 3716.90, 32.05 + 0.6),
			vector3(1922.73, 3719.27, 32.13 + 0.6),
			vector3(1902.22, 3735.94, 31.97 + 0.6),
			vector3(1925.46, 3746.34, 31.83 + 0.6),
			vector3(1927.21, 3744.26, 31.83 + 0.6),
			vector3(1924.49, 3733.90, 32.10 + 0.6),
			vector3(1859.50, 3746.19, 32.40 + 0.6),
			vector3(1842.59, 3779.58, 32.49 + 0.6),
			vector3(1750.33, 3302.72, 40.60 + 0.6), -- new
			vector3(1700.77, 3289.67, 40.46 + 0.6),
			vector3(1680.16, 3571.61, 34.83 + 0.6),
			vector3(1784.35, 3641.01, 33.70 + 0.6),
			vector3(1722.50, 3698.77, 33.83 + 0.6),
			vector3(1643.37, 3726.55, 34.37 + 0.6),
			vector3(1662.09, 3819.04, 34.80 + 0.6),
			vector3(1692.12, 3856.88, 34.24 + 0.6),
			vector3(1721.00, 3850.63, 34.09 + 0.6),
			vector3(1763.31, 3823.23, 34.04 + 0.6),
			vector3(1735.05, 3809.61, 34.13 + 0.6),
			vector3(1702.03, 3790.70, 33.95 + 0.6),
			vector3(1877.11, 3901.61, 32.31 + 0.6),
			vector3(1897.16, 3874.68, 31.99 + 0.6),
		}
	},
}

local _jewelryPrices = {
	[1] = 1,
	[2] = 1,
	[3] = 1,
	[4] = 1,
	[5] = 2,
	[6] = 2,
}

local _jewelryItems = {
	{ item = "rolex",     ratio = 0.5 },
	{ item = "watch",     ratio = 0.5 },
	{ item = "chain",     ratio = 0.5 },
	{ item = "earrings",  ratio = 0.5 },
	{ item = "ring",      ratio = 0.5 },
	{ item = "goldcoins", ratio = 0.5 },
}

local _pawnItems = {
	{ item = "sequencer", coin = "MALD", price = 1, qty = 1 },
}

local function deleteAllTrashForGroup(joiner)
	if not _activeTrashObjects[joiner] then return end

	for _, netId in ipairs(_activeTrashObjects[joiner]) do
		local entity = NetworkGetEntityFromNetworkId(netId)
		if DoesEntityExist(entity) then
			DeleteEntity(entity)
		end
	end

	-- Tell all clients to remove ox_target too
	exports['ocrp-labor']:SendWorkgroupEvent(joiner, "Garbage:Client:ClearAllTrash")

	_activeTrashObjects[joiner] = nil
end

AddEventHandler("Labor:Server:Startup", function()
	exports["ocrp-base"]:RegisterServerCallback("Garbage:StartJob", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local SID = char:GetData("SID")

		if _Garbage[data] ~= nil and _Garbage[data].state == 0 then
			_Garbage[data].state = 1
			exports['ocrp-labor']:TaskOffer(_joiners[source], _JOB, "Grab a garbage truck")
			exports['ocrp-labor']:SendWorkgroupEvent(data, string.format("Garbage:Client:%s:Startup", data))
			cb(true)
		else
			cb(false)
		end
	end)

	local _isSpawningTruck = false
	exports["ocrp-base"]:RegisterServerCallback("Garbage:GarbageSpawn", function(source, data, cb)
		if _isSpawningTruck then
			cb(false)
			return
		end
		if
			_joiners[source] ~= nil
			and _Garbage[_joiners[source]].truck == nil
			and _Garbage[_joiners[source]].state == 1
		then
			_isSpawningTruck = true
			exports['ocrp-vehicles']:SpawnTemp(source, `trash`, 'automobile', vector3(-334.989, -1562.966, 25.230),
				57.510,
				function(veh, VIN)
					exports['ocrp-vehicles']:KeysAdd(source, VIN)
					_Garbage[_joiners[source]].truck = veh
					local vehState = Entity(veh).state
					vehState.isTrashVehicle = true
					local availRoutes = {}
					for k, v in ipairs(_GarbageRoutes) do
						table.insert(availRoutes, k)
					end
					local randRoute = math.random(#availRoutes)
					local selectedRoute = deepcopy(_GarbageRoutes[availRoutes[randRoute]])
					_Garbage[_joiners[source]].route = deepcopy(_GarbageRoutes[availRoutes[randRoute]])
					table.remove(availRoutes, randRoute)
					_Garbage[_joiners[source]].routes = availRoutes
					_Garbage[_joiners[source]].state = 2
					_Garbage[_joiners[source]].bagCounts = 2
					local joiner = _joiners[source]
					exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
						string.format("Garbage:Client:%s:NewRoute", _joiners[source]), _Garbage[_joiners[source]].route)
					exports['ocrp-labor']:StartOffer(
						_joiners[source],
						_JOB,
						string.format("Collect Garbage In %s", _Garbage[_joiners[source]].route["location"]),
						5
					)

					for _, coordsTable in ipairs(selectedRoute.trash) do
						local coords = vector3(coordsTable.x, coordsTable.y, coordsTable.z)
						local randomModel = models[math.random(#models)]
						local obj = CreateObject(model, coords.x, coords.y, coords.z - 1.0, true, true, true)
						while not DoesEntityExist(obj) do Wait(30) end
						while NetworkGetNetworkIdFromEntity(obj) == 0 do Wait(30) end

						local netId = NetworkGetNetworkIdFromEntity(obj)
						-- SetEntityDistanceCullingRadius(obj, 9999.0) -- optional
						_activeTrashObjects[joiner] = _activeTrashObjects[joiner] or {}
						table.insert(_activeTrashObjects[joiner], netId)
						local state = Entity(obj).state
						state.isTrash = true
						state.group = joiner

						exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
							string.format("Garbage:Client:%s:SpawnTrashBag", _joiners[source]), {
								coords = coords,
								joinerId = joiner,
								netId = netId,
								entity = obj
							})
					end
					_isSpawningTruck = false

					cb(veh)
				end)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Garbage:GarbageSpawnRemove", function(source, data, cb)
		if _joiners[source] ~= nil and _Garbage[_joiners[source]].truck ~= nil then
			if _Garbage[_joiners[source]].state == 3 then
				local garCoords = GetEntityCoords(_Garbage[_joiners[source]].truck)
				local pedCoords = GetEntityCoords(GetPlayerPed(source))
				local distance = #(pedCoords - garCoords)
				if distance <= 25 then
					exports['ocrp-vehicles']:Delete(_Garbage[_joiners[source]].truck, function()
						_Garbage[_joiners[source]].truck = nil
						_Garbage[_joiners[source]].state = 4
						exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
							string.format("Garbage:Client:%s:ReturnTruck", _joiners[source]))
						exports['ocrp-labor']:TaskOffer(_joiners[source], _JOB, "Speak with the Sanitation Foreman")
					end)
				else
					exports['ocrp-hud']:Notification(source, "error", "Truck Needs To Be With You")
				end
			end
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Garbage:TrashGrab", function(source, data, cb)
		if _joiners[source] ~= nil and _Garbage[_joiners[source]].state == 2 then
			exports["ocrp-base"]:ClientCallback(source, "Garbage:DoingSomeAction", "grabTrash")
			exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
				string.format("Garbage:Client:%s:Action", _joiners[source]),
				data)
			cb(true)
		else
			cb(false)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Garbage:TrashPutIn", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local charSid = char:GetData("SID")
		local charTempJob = char:GetData("TempJob")
		local skill = data.skill or nil

		if charTempJob == _JOB and _joiners[source] ~= nil and _Garbage[_joiners[source]] ~= nil then
			local utilRandData = { skill = skill }
			local luck = exports['ocrp-base']:UtilsRandom(100, utilRandData)
			if luck <= 3 then
				exports.ox_inventory:LootCustomSet(_benchFragment, charSid, 1, 1)
				exports.ox_inventory:LootCustomSet(_rareLoot, charSid, 1, 1)
			elseif luck <= 10 then
				local hclCount = exports['ocrp-base']:UtilsRandom(2, 5, utilRandData)
				exports.ox_inventory:LootCustomSet(_highClassLoot, charSid, 1, hclCount)
			elseif luck <= 25 then
				local ltCount = exports['ocrp-base']:UtilsRandom(1, 4, utilRandData)
				exports.ox_inventory:LootCustomSet(_lootTable, charSid, 1, ltCount)
			end
			local rgCount = exports['ocrp-base']:UtilsRandom(5, utilRandData)
			exports.ox_inventory:AddItem(charSid, "recycledgoods", rgCount, {}, 1)

			exports["ocrp-base"]:ClientCallback(source, "Garbage:DoingSomeAction", "trashPutIn")
			if exports['ocrp-labor']:UpdateOffer(_joiners[source], _JOB, 1, true) then
				if _Garbage[_joiners[source]].tasks <= 2 then
					_Garbage[_joiners[source]].tasks = _Garbage[_joiners[source]].tasks + 1
					local randRoute = math.random(#_Garbage[_joiners[source]].routes)
					_Garbage[_joiners[source]].route =
						deepcopy(_GarbageRoutes[_Garbage[_joiners[source]].routes[randRoute]])
					table.remove(_Garbage[_joiners[source]].routes, randRoute)
					exports['ocrp-labor']:StartOffer(
						_joiners[source],
						_JOB,
						string.format("Collect Garbage In %s", _Garbage[_joiners[source]].route.location),
						5
					)
					deleteAllTrashForGroup(_joiners[source])

					for _, coordsTable in ipairs(_Garbage[_joiners[source]].route.trash) do
						local coords = vector3(coordsTable.x, coordsTable.y, coordsTable.z)
						local randomModel = models[math.random(#models)]
						local obj = CreateObject(model, coords.x, coords.y, coords.z - 1.0, true, true, true)
						while not DoesEntityExist(obj) do Wait(30) end
						while NetworkGetNetworkIdFromEntity(obj) == 0 do Wait(30) end

						local netId = NetworkGetNetworkIdFromEntity(obj)
						_activeTrashObjects[_joiners[source]] = _activeTrashObjects[_joiners[source]] or {}
						table.insert(_activeTrashObjects[_joiners[source]], netId)
						local state = Entity(obj).state
						state.isTrash = true
						state.group = _joiners[source]
						exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
							string.format("Garbage:Client:%s:SpawnTrashBag", _joiners[source]), {
								coords = coords,
								joinerId = _joiners[source],
								netId = netId,
								entity = obj
							})
					end
					exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
						string.format("Garbage:Client:%s:NewRoute", _joiners[source]), _Garbage[_joiners[source]].route)
				else
					deleteAllTrashForGroup(_joiners[source])
					_Garbage[_joiners[source]].state = 3
					exports['ocrp-labor']:SendWorkgroupEvent(_joiners[source],
						string.format("Garbage:Client:%s:EndRoutes", _joiners[source]))
					exports['ocrp-labor']:TaskOffer(_joiners[source], _JOB, "Return your truck")
				end
			end
			cb(true)
		else
			cb(false)
		end
	end)

	-- exports["ocrp-base"]:RegisterServerCallback("Garbage:TurnIn", function(source, data, cb)
	-- 	if _joiners[source] ~= nil and _Garbage[_joiners[source]].tasks >= 3 then
	-- 		local char = exports['ocrp-characters']:FetchCharacterSource(source)
	-- 		if char:GetData("TempJob") == _JOB and _Garbage[_joiners[source]].state == 4 then
	-- 			local SID = char:GetData("SID")
	-- 			_jobCooldowns[SID] = os.time()
	-- 			isCooldown = true
	-- 			_Garbage[_joiners[source]].state = 5
	-- 			exports['ocrp-labor']:ManualFinishOffer(_joiners[source], _JOB)
	-- 			cb(true)
	-- 		else
	-- 			isCooldown = false
	-- 			exports['ocrp-hud']:Notification(source, "error", "Unable To Finish Job")
	-- 			cb(false)
	-- 		end
	-- 	else
	-- 		exports['ocrp-hud']:Notification(source, "error", "You've Not Completed All Routes")
	-- 		cb(false)
	-- 	end
	-- end)
	exports["ocrp-base"]:RegisterServerCallback("Garbage:TurnIn", function(source, data, cb)
		if _joiners[source] ~= nil and _Garbage[_joiners[source]].tasks >= 3 then
			local char = exports['ocrp-characters']:FetchCharacterSource(source)
			if char:GetData("TempJob") == _JOB and _Garbage[_joiners[source]].state == 4 then
				local leaderSource = _joiners[source] -- the joiner/leader
				local now = os.time()

				local group = nil
				for _, g in ipairs(_Groups or {}) do
					if g.Creator and g.Creator.ID == leaderSource and g.Job == _JOB then
						group = g
						break
					end
				end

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
					cooldownSIDs[char:GetData("SID")] = true
				end

				for sid in pairs(cooldownSIDs) do
					_jobCooldowns[sid] = now
				end

				_Garbage[leaderSource].state = 5
				exports['ocrp-labor']:ManualFinishOffer(leaderSource, _JOB)
				cb(true)
			else
				exports['ocrp-hud']:Notification(source, "error", "Unable To Finish Job")
				cb(false)
			end
		else
			exports['ocrp-hud']:Notification(source, "error", "You've Not Completed All Routes")
			cb(false)
		end
	end)

	exports["ocrp-base"]:RegisterServerCallback("Garbage:Pawn:Sell", function(source, data, cb)
		local char = exports['ocrp-characters']:FetchCharacterSource(source)
		local repLvl = exports['ocrp-characters']:RepGetLevel(source, _JOB)

		if repLvl > 0 then
			local money = 0
			for k, v in ipairs(_jewelryItems) do
				local count = exports.ox_inventory:ItemsGetCount(char:GetData("SID"), 1, v.item) or 0
				if count > 0 then
					if exports.ox_inventory:Remove(char:GetData("SID"), 1, v.item, count) then
						money = money + math.floor(_jewelryPrices[repLvl] * v.ratio) * count
					end
				end
			end

			if money > 0 then
				exports['ocrp-finance']:WalletModify(source, money)
			else
				exports['ocrp-hud']:Notification(source, "error", "You Have Nothing To Sell")
			end
		else
			exports['ocrp-hud']:Notification(source, "error",
				"You're Not Trusted Enough To Do This Yet")
		end
	end)

	-- exports["ocrp-base"]:RegisterServerCallback("Gabage:Pawn:Buy", function(source, data, cb)
	-- 	local char = exports['ocrp-characters']:FetchCharacterSource(source)
	-- 	local repLvl = exports['ocrp-characters']:RepGetLevel(source, _JOB)

	-- 	if repLvl >= 3 then
	-- 		cb(_pawnItems)
	-- 	else
	-- 		exports['ocrp-hud']:Notification(source, "error", "You're Not Trusted Enough To Do This Yet")
	-- 	end
	-- end)

	-- exports["ocrp-base"]:RegisterServerCallback("Garbage:Pawn:BuyLimited", function(source, data, cb)
	-- 	local char = exports['ocrp-characters']:FetchCharacterSource(source)
	-- 	local repLvl = exports['ocrp-characters']:RepGetLevel(source, _JOB)

	-- 	if repLvl >= 3 then
	-- 		if _pawnItems[data.index] and _pawnItems[data.index].qty > 0 then
	-- 			if exports['ocrp-finance']:CryptoExchangeRemove(_pawnItems[data.index].coin, char:GetData("SID"), _pawnItems[data.index].price) then
	-- 				_pawnItems[data.index].qty = _pawnItems[data.index].qty - 1

	-- 				exports['ocrp-phone']:NotificationAdd(
	-- 					source,
	-- 					"Crypto Purchase",
	-- 					string.format("You Paid %s $%s", _pawnItems[data.index].price, _pawnItems[data.index].coin),
	-- 					os.time(),
	-- 					6000,
	-- 					"crypto",
	-- 					{}
	-- 				)

	-- 				cb(exports.ox_inventory:AddItem(char:GetData("SID"), _pawnItems[data.index].item, 1, {}, 1))
	-- 			else
	-- 				exports['ocrp-hud']:Notification(source, "error", "Not Enough Crypto")
	-- 			end
	-- 		else
	-- 			exports['ocrp-hud']:Notification(source, "error", "Item Not In Stock")
	-- 		end
	-- 	else
	-- 		exports['ocrp-hud']:Notification(source, "error", "You're Not Trusted Enough To Do This Yet")
	-- 	end
	-- end)
end)
local antiSpam = {} -- Changed from false to a table

AddEventHandler("Garbage:Server:OnDuty", function(joiner, members, isWorkgroup)
    local char = exports['ocrp-characters']:FetchCharacterSource(joiner)
    local SID = char:GetData("SID")
    _joiners[joiner] = joiner
    _Garbage[joiner] = {
        joiner = joiner,
        isWorkgroup = isWorkgroup,
        started = os.time(),
        state = 0,
        tasks = 0,
    }
    antiSpam[joiner] = true  -- Set only for this specific joiner
    char:SetData("TempJob", _JOB)
    exports['ocrp-phone']:NotificationAdd(joiner, "Job Activity", "You started a job", os.time(), 6000, "labor", {})
    TriggerClientEvent("Garbage:Client:OnDuty", joiner, joiner, os.time())

    exports['ocrp-labor']:TaskOffer(joiner, _JOB, "Speak with the Sanitation Foreman")
    if #members > 0 then
        for k, v in ipairs(members) do
            _joiners[v.ID] = joiner
            local member = exports['ocrp-characters']:FetchCharacterSource(v.ID)
            member:SetData("TempJob", _JOB)
            exports['ocrp-phone']:NotificationAdd(v.ID, "Job Activity", "You started a job", os.time(), 6000, "labor", {})
            TriggerClientEvent("Garbage:Client:OnDuty", v.ID, joiner, os.time())
        end
    end
end)

AddEventHandler("Garbage:Server:OffDuty", function(source, joiner)
    if source ~= nil and joiner ~= nil then
        if _Garbage[_joiners[source]].truck ~= nil then
            exports['ocrp-hud']:Notification(source, "error", "Vehicle will be deleted in 2 minutes.")
            Wait(120000)
            antiSpam[joiner] = false  -- Clear only for this joiner
            exports['ocrp-hud']:Notification(source, "success", "Vehicle deleted.")
            exports['ocrp-vehicles']:Delete(_Garbage[_joiners[source]].truck, function()
                local vehState = Entity(_Garbage[_joiners[source]].truck).state
                vehState.isTrashVehicle = false
                _Garbage[_joiners[source]].truck = nil
            end)
        else
            Wait(5000)
            antiSpam[joiner] = false  -- Clear only for this joiner
        end
    end
    _joiners[source] = nil
    TriggerClientEvent("Garbage:Client:OffDuty", source)
    deleteAllTrashForGroup(joiner or source)
end)

AddEventHandler("Garbage:Server:FinishJob", function(joiner)
	_Garbage[joiner] = nil
	deleteAllTrashForGroup(joiner)
end)

AddEventHandler('onResourceStop', function(resourceName)
	if GetCurrentResourceName() ~= resourceName then return end

	Wait(2000) -- give FiveM a second to load everything

	print("^3[Garbage] Cleaning up old trash bags from previous session...^7")

	-- Delete every single trash bag that might still exist
	for joiner, netIds in pairs(_activeTrashObjects) do
		for _, netId in ipairs(netIds) do
			local entity = NetworkGetEntityFromNetworkId(netId)
			if DoesEntityExist(entity) then
				DeleteEntity(entity)
				print("^3Deleted old trash bag netId:", netId, "^7")
			end
		end
	end

	-- Reset the table so we don't try to delete them again
	_activeTrashObjects = {}

	print("^2[Garbage] Cleanup complete – ready for new routes!^7")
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

	Wait(2000) -- give FiveM a second to load everything

	print("^3[Garbage] Cleaning up old trash bags from previous session...^7")

	-- Delete every single trash bag that might still exist
	for joiner, netIds in pairs(_activeTrashObjects) do
		for _, netId in ipairs(netIds) do
			local entity = NetworkGetEntityFromNetworkId(netId)
			if DoesEntityExist(entity) then
				DeleteEntity(entity)
				print("^3Deleted old trash bag netId:", netId, "^7")
			end
		end
	end

	-- Reset the table so we don't try to delete them again
	_activeTrashObjects = {}

	print("^2[Garbage] Cleanup complete – ready for new routes!^7")
	-- Clean expired cooldowns
	local now = os.time()
	for SID, finishTime in pairs(_jobCooldowns) do
		if now - finishTime > COOLDOWN_TIME then
			_jobCooldowns = nil
		end
	end
end)

-- DEBUG: Spawn / Despawn ALL trash bags instantly
-- SERVER: Handles the actual spawn/despawn
-- DEBUG: Toggle ALL trash bags in the map (no job, no group needed)
-- DEBUG: Toggle ALL trash bags (no job/group needed)
RegisterNetEvent('Garbage:DebugToggleTrash', function()
	local src = source
	local char = exports['ocrp-characters']:FetchCharacterSource(source)
	local SID = char:GetData("SID")
	if _activeTrashObjects['__DEBUG__'] == nil then
		exports['ocrp-hud']:Notification(src, "success", "Enabled trash bags debug!")
	end
	-- APPLY COOLDOWN
	-- isCooldown = true
	-- _jobCooldowns[SID] = os.time()
	-- print('Cooldown Added', json.encode(_jobCooldowns[SID]))
	-- === DESPAWN ALL DEBUG TRASH ===
	if _activeTrashObjects['__DEBUG__'] and type(_activeTrashObjects['__DEBUG__']) == "table" then
		for _, netId in ipairs(_activeTrashObjects['__DEBUG__']) do
			local ent = NetworkGetEntityFromNetworkId(netId)
			if DoesEntityExist(ent) then
				DeleteEntity(ent)
			end
		end

		_activeTrashObjects['__DEBUG__'] = nil
		exports['ocrp-hud']:Notification(src, "success", "All debug trash bags removed!")
		return
	end

	-- === SPAWN ALL TRASH FROM EVERY ROUTE ===
	_activeTrashObjects['__DEBUG__'] = {} -- <-- THIS LINE WAS MISSING BEFORE

	local total = 0

	for _, route in ipairs(_GarbageRoutes) do
		TriggerClientEvent("Garbage:Client:DebugBlips", src, {
			id = route.id,
			coords = route.coords,
			radius = route.radius
		})
		for _, coordsTable in ipairs(route.trash) do
			local coords = vector3(coordsTable.x, coordsTable.y, coordsTable.z)

			local obj = CreateObject(model, coords.x, coords.y, coords.z - 1.0, true, true, true)
			while not DoesEntityExist(obj) do Wait(10) end
			while NetworkGetNetworkIdFromEntity(obj) == 0 do Wait(10) end

			local netId = NetworkGetNetworkIdFromEntity(obj)

			-- Now safe to insert
			table.insert(_activeTrashObjects['__DEBUG__'], netId)

			local state = Entity(obj).state
			state.isTrash = true
			state.group = "DEBUG"

			-- Only the player who ran the command sees ox_target
			TriggerClientEvent(string.format("Garbage:Client:%s:SpawnTrashBag", src), src, {
				coords = coords,
				joinerId = src,
				netId = netId,
				entity = obj
			})

			TriggerClientEvent("Garbage:Client:SpawnTrashBag", src, {
				coords = coords,
				joinerId = src,
				netId = netId,
				entity = obj
			})

			total = total + 1
		end
	end

	exports['ocrp-hud']:Notification(src, "success",
		string.format("Spawned %d trash bags across all routes!", total)
	)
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
				string.format("Garbage job on cooldown! Wait %02d:%02d", minutes, seconds)
			)
			status = true
		else
			_jobCooldowns[SID] = nil -- cooldown expired
			status = false
		end
	end
	return status
end

exports('GetGarbageCooldowns', function(source)
	return gettingCooldown(source)
end)

exports('GetGarbageAntiSpam', function(joiner)
    return antiSpam[joiner] or false  -- Return only this player's antispam state
end)