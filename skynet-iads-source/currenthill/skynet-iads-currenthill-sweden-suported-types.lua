do
-- this file contains the definitions for the CurrentHill Swedish Military Asset Pack: https://www.currenthill.com/sweden
-- Supports both CH 1.5.0 CH_-prefixed GT.Name unit IDs and legacy unprefixed aliases.

local unde23SearchRadars = {
	['CH_UndE23'] = {
		['name'] = {
			['NATO'] = 'UndE 23',
		},
		['fallback_range'] = 300000,
	},
	['UndE23'] = {
		['name'] = {
			['NATO'] = 'UndE 23',
		},
		['fallback_range'] = 300000,
	},
}

samTypesDB['LvS-103'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_LvS-103_PM103'] = {
			['name'] = {
				['NATO'] = 'PM 103',
			},
			['fallback_range'] = 200000,
		},
		['CH_LvS-103_PM103_HX'] = {
			['name'] = {
				['NATO'] = 'PM 103',
			},
			['fallback_range'] = 200000,
		},
		['LvS-103_PM103'] = {
			['name'] = {
				['NATO'] = 'PM 103',
			},
			['fallback_range'] = 200000,
		},
		['LvS-103_PM103_HX'] = {
			['name'] = {
				['NATO'] = 'PM 103',
			},
			['fallback_range'] = 200000,
		},
	},
	['misc'] = {
		['CH_LvS-103_StriE103'] = {
			['required'] = true,
		},
		['CH_LvS-103_Elverk103'] = {
			['required'] = true,
		},
		['LvS-103_StriE103'] = {
			['required'] = true,
		},
		['LvS-103_Elverk103'] = {
			['required'] = true,
		},
	},
	['launchers'] = {
		['CH_LvS-103_Lavett103_Rb103A'] = {},
		['CH_LvS-103_Lavett103_Rb103B'] = {},
		['CH_LvS-103_Lavett103_HX_Rb103A'] = {},
		['CH_LvS-103_Lavett103_HX_Rb103B'] = {},
		['LvS-103_Lavett103_Rb103A'] = {},
		['LvS-103_Lavett103_Rb103B'] = {},
		['LvS-103_Lavett103_HX_Rb103A'] = {},
		['LvS-103_Lavett103_HX_Rb103B'] = {},
	},
	['name'] = {
		['NATO'] = 'LvS-103 Patriot',
	},
	['harm_detection_chance'] = 95,
	['can_engage_harm'] = true
}

samTypesDB['RBS-98_UndE23'] = {
	['type'] = 'complex',
	['searchRadar'] = unde23SearchRadars,
	['launchers'] = {
		['CH_RBS-98'] = {},
		['RBS-98'] = {},
	},
	['name'] = {
		['NATO'] = 'RBS 98',
	},
	['harm_detection_chance'] = 70,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}

samTypesDB['RBS-90_UndE23'] = {
	['type'] = 'complex',
	['searchRadar'] = unde23SearchRadars,
	['launchers'] = {
		['CH_RBS-90'] = {},
		['RBS-90'] = {},
	},
	['name'] = {
		['NATO'] = 'RBS 90',
	},
	['harm_detection_chance'] = 50,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}

samTypesDB['RBS-70_UndE23'] = {
	['type'] = 'complex',
	['searchRadar'] = unde23SearchRadars,
	['launchers'] = {
		['CH_RBS-70'] = {},
		['RBS-70'] = {},
	},
	['name'] = {
		['NATO'] = 'RBS 70',
	},
	['harm_detection_chance'] = 40,
	['can_engage_harm'] = false
}

-- Standalone SHORAD fallbacks when RBS-98/90/70 deploy without UndE 23
samTypesDB['CH_RBS-98'] = {
	['type'] = 'single',
	['launchers'] = {
		['CH_RBS-98'] = {},
		['RBS-98'] = {},
	},
	['name'] = {
		['NATO'] = 'RBS 98',
	},
	['harm_detection_chance'] = 15,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2
}

samTypesDB['CH_RBS-90'] = {
	['type'] = 'single',
	['launchers'] = {
		['CH_RBS-90'] = {},
		['RBS-90'] = {},
	},
	['name'] = {
		['NATO'] = 'RBS 90',
	},
	['harm_detection_chance'] = 15,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}

samTypesDB['CH_RBS-70'] = {
	['type'] = 'single',
	['launchers'] = {
		['CH_RBS-70'] = {},
		['RBS-70'] = {},
	},
	['name'] = {
		['NATO'] = 'RBS 70',
	},
	['harm_detection_chance'] = 5,
	['can_engage_harm'] = false
}

samTypesDB['CH_UndE23'] = {
	['type'] = 'ewr',
	['searchRadar'] = unde23SearchRadars,
	['harm_detection_chance'] = 70
}

samTypesDB['CH_LvKv9040'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_LvKv9040'] = {
			['fallback_range'] = 15000,
		},
		['LvKv9040'] = {
			['fallback_range'] = 15000,
		},
	},
	['launchers'] = {
		['CH_LvKv9040'] = {
			['shell_range'] = 4000,
		},
		['LvKv9040'] = {
			['shell_range'] = 4000,
		},
	},
	['name'] = {
		['NATO'] = 'Lvkv 9040',
	},
	['harm_detection_chance'] = 20,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2,
	['shells_per_engagement'] = 20
}

end
