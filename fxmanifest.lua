fx_version("cerulean")
lua54("yes")
game("gta5")
client_script("@ocrp-base/exports/cl_error.lua")
client_script("@ocrp-pwnzor/client/check.lua")

client_scripts({
	"client/**/*.lua",
	'@ocrp-interact/init.lua',
})

shared_scripts({
	'@ox_lib/init.lua',
	"shared/**/*.lua",
})

server_scripts({
	"configs/**/*.lua",
	"server/**/*.lua",
})

data_file "DLC_ITYP_REQUEST" "stream/hwore_prop.ytyp"
data_file "DLC_ITYP_REQUEST" "stream/prop_byard_planks01.ytyp"