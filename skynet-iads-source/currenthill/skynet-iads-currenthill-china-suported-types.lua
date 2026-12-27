do
-- this file contains the definitions for the CurrentHill Chinese Military Asset Pack: https://www.currenthill.com/china

samTypesDB['PGL-625'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['PGL_625'] = {
		},
	},
	['launchers'] = {
		['PGL_625'] = {
			['shell_range'] = 3000,
		},
	},
	['name'] = {
		['NATO'] = 'PGL=625 SPAAGM',
	},
	['harm_detection_chance'] = 24,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['HQ-17A'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['HQ17A'] = {
		},
	},
	['launchers'] = {
		['HQ17A'] = {
		},
	},
	['name'] = {
		['NATO'] = 'SA-22 Greyhound',
	},
	['harm_detection_chance'] = 56,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 4
	
}

samTypesDB['PGZ-09'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_PGZ09'] = {
		},
	},
	['launchers'] = {
		['CH_PGZ09'] = {
			['shell_range'] = 4000,
		},
	},
	['name'] = {
		['NATO'] = 'PGZ-09',
	},
	['harm_detection_chance'] = 14,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
	
}


samTypesDB['PGZ-95'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_PGZ95'] = {
		},
	},
	['launchers'] = {
		['CH_PGZ95'] = {
			['shell_range'] = 2500,
		},
	},
	['name'] = {
		['NATO'] = 'PGZ-95',
	},
	['harm_detection_chance'] = 16,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['LD-3000'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_LD3000'] = {
			['fallback_range'] = 15000,
		},
	},
	['launchers'] = {
		['CH_LD3000'] = {
			['shell_range'] = 3000,
		},
	},
	['name'] = {
		['NATO'] = 'LD-3000',
	},
	['harm_detection_chance'] = 22,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['LD-3000_stationery'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_LD3000_stationary'] = {
			['fallback_range'] = 15000,
		},
	},
	['launchers'] = {
		['CH_LD3000_stationary'] = {
			['shell_range'] = 3000,
		},
	},
	['name'] = {
		['NATO'] = 'LD-3000',
	},
	['harm_detection_chance'] = 22,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['HQ-22'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_HQ22_STR'] = {
		},
		['CH_HQ22_SR'] = {
		},
	},
	['launchers'] = {
		['CH_HQ22_LN'] = {
		},
	},
	['name']  = {
		['NATO'] = 'HQ-22 (FK-3)'
	},
	['harm_detection_chance'] = 92,
	['can_engage_harm'] = true
}	

	

--[[

--]]

end



