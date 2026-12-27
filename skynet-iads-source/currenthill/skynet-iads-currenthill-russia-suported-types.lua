do
-- this file contains the definitions for the CurrentHill Russian Military Asset Pack: https://www.currenthill.com/russia

samTypesDB['2S38'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_2S38'] = {
			['fallback_range'] = 12000,
		},
	},
	['launchers'] = {
		['CH_2S38'] = {
			['shell_range'] = 5000,
		},
	},
	['name'] = {
		['NATO'] = '2S38',
	},
	['harm_detection_chance'] = 5,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2,
	['shells_per_engagement'] = 20
	
}

samTypesDB['2S38_LG'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_2S38_LG'] = {
			['fallback_range'] = 12000,
		},
	},
	['launchers'] = {
		['CH_2S38_LG'] = {
			['shell_range'] = 8000,
		},
	},
	['name'] = {
		['NATO'] = '2S38',
	},
	['harm_detection_chance'] = 5,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 2,
	['shells_per_engagement'] = 20
	
}

samTypesDB['Pantsir-S1'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['PantsirS1'] = {
		},
	},
	['launchers'] = {
		['PantsirS1'] = {
		},
	},
	['name'] = {
		['NATO'] = 'SA-22 Greyhound',
	},
	['harm_detection_chance'] = 75,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 4
	
}

samTypesDB['Pantsir-S2'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['PantsirS2'] = {
		},
		['CH_PantsirS2'] = {
		},
	},
	['launchers'] = {
		['PantsirS2'] = {
		},
		['CH_PantsirS2'] = {
		},
	},
	['name'] = {
		['NATO'] = 'SA-22 Greyhound',
	},
	['harm_detection_chance'] = 75,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 4
	
}

samTypesDB['Tor-M2'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['TorM2'] = {
		},
	},
	['launchers'] = {
		['TorM2'] = {
		},
	},
	['name'] = {
		['NATO'] = 'SA-15C "Gauntlet',
	},
	['harm_detection_chance'] = 80,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 4
	
}

samTypesDB['Tor-M2K'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['TorM2K'] = {
		},
		['CH_TorM2K'] = {
		},
	},
	['launchers'] = {
		['TorM2K'] = {
		},
		['CH_TorM2K'] = {
		},
	},
	['name'] = {
		['NATO'] = 'SA-15D "Gauntlet',
	},
	['harm_detection_chance'] = 80,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 4
	
}

samTypesDB['Tor-M2M'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['TorM2M'] = {
		},
	},
	['launchers'] = {
		['TorM2M'] = {
		},
	},
	['name'] = {
		['NATO'] = 'SA-15E "Gauntlet',
	},
	['harm_detection_chance'] = 85,
	['can_engage_harm'] = true,
	['fire_on_march'] = true,
	['arm_capacity'] = 4
	
}

samTypesDB['S-350'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_S350_96L6'] = {
			['name'] = {
				['NATO'] = '',
			},
		},
		['CH_S350_50N6'] = {
			['name'] = {
				['NATO'] = '',
			},
		},
	},
	['misc'] = {
		['CH_S350_50K6'] = {
			['required'] = true,
		},
	},
	['launchers'] = {
		['CH_S350_50P6_9M96D'] = {
		},
		['CH_S350_50P6_9M100'] = {
		},
	},
	['name']  = {
		['NATO'] = 'SA-27 Sizzler'
	},
	['harm_detection_chance'] = 95,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}	

samTypesDB['Buk-M3'] = {
	['type'] = 'complex',
	['searchRadar'] = {
		['CH_BukM3_9S18M13'] = {
			['name'] = {
				['NATO'] = 'Snow Drift',
			},
		},
	},
	['trackingRadar'] = {
		['CH_BukM3_9S36M'] = {
		},
	},
	['misc'] = {
		['CH_BukM3_9S510M'] = {
			['required'] = true,
		},
	},
	['launchers'] = {
		['CH_BukM3_9A317M'] = {
		},
		['CH_BukM3_9A317MA'] = {
		},
	},
	['name']  = {
		['NATO'] = 'SA-27 Gollum'
	},
	['harm_detection_chance'] = 92,
	['can_engage_harm'] = true,
	['arm_capacity'] = 2
}	

samTypesDB['CH_9K35'] = {
	['type'] = 'single',
	['launchers'] = {
		['CH_9K35'] = {
		},
	},
	['name'] = {
		['NATO'] = 'SA-13 Gopher',
	},
	['harm_detection_chance'] = 5,
	['fire_on_march'] = true
}

samTypesDB['CH_ZSU234'] = {
	['type'] = 'single',
	['searchRadar'] = {
		['CH_ZSU234'] = {
			['fallback_range'] = 20000,
		},
	},
	['launchers'] = {
		['CH_ZSU234'] = {
			['shell_range'] = 2500,
		},
	},
	['name'] = {
		['NATO'] = 'Shilka',
	},
	['harm_detection_chance'] = 10,
	['fire_on_march'] = true,
	['shells_per_engagement'] = 40
}

--[[

--]]

end



