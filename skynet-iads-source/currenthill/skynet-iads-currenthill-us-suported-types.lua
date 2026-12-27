do
-- this file contains the definitions for the CurrentHill USA Military Asset Pack: https://www.currenthill.com/usa

samTypesDB['Centurion_C_RAM'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_Centurion_C_RAM'] = {
			['fallback_range'] = 20000,
		},
	},
	['launchers'] = {
		['CH_Centurion_C_RAM'] = {
			['shell_range'] = 2000,
		},
	},
	['name'] = {
		['NATO'] = 'Centurion',
	},
	['harm_detection_chance'] = 38,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['LAV_AD'] = {
	['type'] = 'single',
	['launchers'] = {
		['CH_LAVAD'] = {
			['shell_range'] = 2500,
		},
	},
	['name'] = {
		['NATO'] = 'LAV-AD',
	},
	['harm_detection_chance'] = 5,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
	
}

samTypesDB['MIM-104_US'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['MIM104_ANMPQ65'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['MIM104_ANMPQ65_HEMTT'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['MIM104_ANMPQ65A'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['MIM104_ANMPQ65A_HEMTT'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['MIM104_LTAMDS'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['MIM104_LTAMDS_HEMTT'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['CH_MIM104_ANMPQ65'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['CH_MIM104_ANMPQ65_HEMTT'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['CH_MIM104_ANMPQ65A'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['CH_MIM104_ANMPQ65A_HEMTT'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['CH_MIM104_LTAMDS'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['CH_MIM104_LTAMDS_HEMTT'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
		['CH_MIM104_ANMPQ53_KAT1'] = {
			['name'] = {
				['NATO'] = 'Fire Finder',
			},
		},
	},
	['misc'] = {
		['MIM104_ECS'] = {
			['required'] = true,
		},
		['MIM104_EPP'] = {
			['required'] = true,
		},
		['CH_MIM104_ECS'] = {
			['required'] = true,
		},
		['CH_MIM104_EPP'] = {
			['required'] = true,
		},
		['CH_MIM104_ECS_KAT1'] = {
			['required'] = true,
		},
		['CH_MIM104_EPP_KAT1'] = {
			['required'] = true,
		},
	},
	['launchers'] = {
		['MIM104_M903_PAC2'] = {
		},
		['MIM104_M903_PAC2_HEMTT'] = {
		},
		['MIM104_M903_PAC3'] = {
		},
		['MIM104_M903_PAC3_HEMTT'] = {
		},
		['CH_MIM104_M903_PAC2'] = {
		},
		['CH_MIM104_M903_PAC2_HEMTT'] = {
		},
		['CH_MIM104_M903_PAC3'] = {
		},
		['CH_MIM104_M903_PAC3_HEMTT'] = {
		},
		['CH_MIM104_M901_PAC2_KAT1'] = {
		},
	},
	['name']  = {
		['NATO'] = 'SAM-10 Guardian'
	},
	['harm_detection_chance'] = 95,
	['can_engage_harm'] = true
}	

samTypesDB['NASAMS_CH'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_NASAMS3_SR'] = {
		},
	},
	['misc'] = {
		['CH_NASAMS3_CP'] = {
			['required'] = false,
		},
	},
	['launchers'] = {
		['CH_NASAMS3_LN_AMRAAM_ER'] = {
		},
		['CH_NASAMS3_LN_AIM9X2'] = {
		},
	},
	['name']  = {
		['NATO'] = 'NASAMS'
	},
	['harm_detection_chance'] = 86,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}	

-- Standalone SHORAD fallback for CH_NASAMS3_LN_AIM9X2 without CH_NASAMS3_SR (e.g. mixed C-RAM + AIM-9X2 PD groups)
samTypesDB['NASAMS_CH_AIM9X2'] = {
	['type'] = 'single',
	['launchers'] = {
		['CH_NASAMS3_LN_AIM9X2'] = {
		},
	},
	['name'] = {
		['NATO'] = 'NASAMS AIM-9X',
	},
	['harm_detection_chance'] = 15,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}

samTypesDB['THAAD'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_THAAD_ANTPY2'] = {
		},
	},
	['misc'] = {
		['CH_THAAD_TFCC'] = {
			['required'] = true,
		},
	},
	['launchers'] = {
		['CH_THAAD_M1120'] = {
		},
	},
	['name']  = {
		['NATO'] = 'THAAD'
	},
	['harm_detection_chance'] = 98,
	['can_engage_harm'] = true
}	

--[[

--]]

end



