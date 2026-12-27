do
-- this file contains the definitions for the CurrentHill Germany Military Asset Pack: https://www.currenthill.com/germany

samTypesDB['FlaRakRad'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_FlaRakRad'] = {
		},
	},
	['launchers'] = {
		['CH_FlaRakRad'] = {
		},
	},
	['name'] = {
		['NATO'] = 'FlaRakRad',
	},
	['harm_detection_chance'] = 32,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['Skynex SPAAG'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_SkynexHX'] = {
			['fallback_range'] = 50000,
		},
	},
	['launchers'] = {
		['CH_SkynexHX'] = {
			['shell_range'] = 3500,
		},
	},
	['name'] = {
		['NATO'] = 'Skynex SPAAGM',
	},
	['harm_detection_chance'] = 22,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 3
	
}

samTypesDB['Wiesel Ozelot'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_Wiesel2Ozelot'] = {
			['trackingRadar'] = true,
			['fallback_range'] = 20000,
		},
	},
	['launchers'] = {
		['CH_Wiesel2Ozelot'] = {
		},
	},
	['name'] = {
		['NATO'] = 'Ozelot',
	},
	['harm_detection_chance'] = 5,
	['can_engage_harm'] = false,
	['fire_on_march'] = true
	
}

samTypesDB['Boxer SPAAGM'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_BoxerSkyranger'] = {
			['fallback_range'] = 20000,
		},
	},
	['launchers'] = {
		['CH_BoxerSkyranger'] = {
			['shell_range'] = 3000,
		},
	},
	['name'] = {
		['NATO'] = 'Boxer SPAAGM',
	},
	['harm_detection_chance'] = 30,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['Skynex C-RAM'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_Skyshield_FCU'] = {
			['fallback_range'] = 20000,
		},
	},
	['launchers'] = {
		['CH_Skyshield_Gun'] = {
			['shell_range'] = 3500,
		},
	},
	['name']  = {
		['NATO'] = 'Skynex C-RAM'
	},
	['harm_detection_chance'] = 28,
	['can_engage_harm'] = true,
	['arm_capacity'] = 3
}	

samTypesDB['IRIS-T SML'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_TRML4D'] = {
			['fallback_range'] = 250000,
		},
	},
	['misc'] = {
		['CH_IRIST_SLM_C2'] = {
			['required'] = true,
		},
	},
	['launchers'] = {
		['CH_IRIST_SLM'] = {
		},
	},
	['name']  = {
		['NATO'] = 'IRIS-T SLM'
	},
	['harm_detection_chance'] = 79,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}	

-- CH_MIM104_*_KAT1 Patriot units are unified under samTypesDB['MIM-104_US']
-- (identical SAM-10 Guardian metadata) so mixed HEMTT+KAT1 batteries match deterministically.

--[[

--]]

end



