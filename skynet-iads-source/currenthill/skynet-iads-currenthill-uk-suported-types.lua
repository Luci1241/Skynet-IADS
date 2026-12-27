do
-- this file contains the definitions for the CurrentHill UK Military Asset Pack: https://www.currenthill.com/uk

samTypesDB['CH_StormerHVM'] = {
	['type'] = 'single',
	['launchers'] = {
		['CH_StormerHVM'] = {
			['fallback_range'] = 7500,
		},
	},
	['name'] = {
		['NATO'] = 'Stormer HVM',
	},
	['harm_detection_chance'] = 5,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['Sky Sabre'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_SkySabreGiraffe'] = {
		},
	},
	['misc'] = {
		['CH_SkySabreC2'] = {
			['required'] = true,
		},
	},
	['launchers'] = {
		['CH_SkySabre'] = {
		},
	},
	['name']  = {
		['NATO'] = 'Sky Sabre'
	},
	['harm_detection_chance'] = 59,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}	

--[[

--]]

end



