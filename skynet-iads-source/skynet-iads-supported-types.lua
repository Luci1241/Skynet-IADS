do
--this file contains the required units per sam type
samTypesDB = {	
	['S-200'] = {
        ['type'] = 'complex',
        ['searchRadar'] = {
            ['RLS_19J6'] = {
                ['name'] = {
                    ['NATO'] = 'Tin Shield',
                },
			},
			['p-19 s-125 sr'] = {
				['name'] = {
					['NATO'] = 'Flat Face',
				},
			},
			['P14_SR'] = {
				['name'] = {
					['NATO'] = 'Tall King',
				},
			},
			['EWR P-37 BAR LOCK'] = {
				['name'] = {
					['NATO'] = 'Bar Lock',
				},
				['fallback_range'] = 350000,
			},
		},
        ['trackingRadar'] = {
            ['RPC_5N62V'] = {
            },
        },
        ['launchers'] = {
            ['S-200_Launcher'] = {
            },
        },
        ['name'] = {
            ['NATO'] = 'SA-5 Gammon',
        },
        ['harm_detection_chance'] = 60
    },
	['S-300'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['S-300PS 40B6MD sr'] = {
				['name'] = {
					['NATO'] = 'Clam Shell',
				},
			},
			['S-300PS 64H6E sr'] = {
				['name'] = {
					['NATO'] = 'Big Bird',
				},
				['fallback_range'] = 160000,
			},
			['S-300PS 40B6MD sr_19J6'] = {
				['name'] = {
					['NATO'] = 'Tin Shield',
				},
			}
		},
		['trackingRadar'] = {
			['S-300PS 40B6M tr'] = {
			},	
			['S-300PS 5H63C 30H6_tr'] = {
			},
		},
		['launchers'] = {
			['S-300PS 5P85D ln'] = {
			},
			['S-300PS 5P85C ln'] = {
			},
		},
		['misc'] = {
			['S-300PS 54K6 cp'] = {
				['required'] = true,
			},
		},
		['name'] = {
			['NATO'] = 'SA-10 Grumble',
		},
		['harm_detection_chance'] = 90,
		['can_engage_harm'] = true
	},
	['Buk'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['SA-11 Buk SR 9S18M1'] = {
				['name'] = {
					['NATO'] = 'Snow Drift',
				},
			},
		},
		['launchers'] = {
			['SA-11 Buk LN 9A310M1'] = {
			},
		},
		['misc'] = {
			['SA-11 Buk CC 9S470M1'] = {
				['required'] = true,
			},
		},
		['name'] = {
			['NATO'] = 'SA-11 Gadfly',
		},
		['harm_detection_chance'] = 70
	},
	['S-125'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['p-19 s-125 sr'] = {
				['name'] = {
					['NATO'] = 'Flat Face',
				},
			},	
		},
		['trackingRadar'] = {
			['snr s-125 tr'] = {
			},
		},
		['launchers'] = {
			['5p73 s-125 ln'] = {
			},
		},
		['name'] = {
			['NATO'] = 'SA-3 Goa',
		},
		['harm_detection_chance'] = 30
	},
    ['S-75'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['p-19 s-125 sr'] = {
				['name'] = {
					['NATO'] = 'Flat Face',
				},
			},
		},
		['trackingRadar'] = {
			['SNR_75V'] = {
			},
		},
		['launchers'] = {
			['S_75M_Volhov'] = {
			},
		},
		['name'] = {
			['NATO'] = 'SA-2 Guideline',
		},
		['harm_detection_chance'] = 30
	},
	['Kub'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['Kub 1S91 str'] = {
				['name'] = {
					['NATO'] = 'Straight Flush',
				},
			},
		},
		['launchers'] = {
			['Kub 2P25 ln'] = {
			},
		},
		['name'] = {
			['NATO'] = 'SA-6 Gainful',
		},
		['harm_detection_chance'] = 40
	},
	['Patriot'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['Patriot str'] = {
				['name'] = {
					['NATO'] = 'Patriot str',
				},
			},
		},
		['launchers'] = {
			['Patriot ln'] = {
			},
		},
		['misc'] = {
			['Patriot cp'] = {
				['required'] = false,
			},
			['Patriot EPP']  = {
				['required'] = false,
			},
			['Patriot ECS']  = {
				['required'] = true,
			},
			['Patriot AMG']  = {
				['required'] = false,
			},
		},
		['name'] = {
			['NATO'] = 'Patriot',
		},
		['harm_detection_chance'] = 90,
		['can_engage_harm'] = true
	},
	['Hawk'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['Hawk sr'] = {
				['name'] = {
					['NATO'] = 'Hawk str',
				},
			},
		},
		['trackingRadar'] = {
			['Hawk tr'] = {
			},
		},
		['launchers'] = {
			['Hawk ln'] = {
			},
		},

		['name'] = {
			['NATO'] = 'Hawk',
		},
		['harm_detection_chance'] = 40

	},	
	['Roland ADS'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['Roland Radar'] = {
				['name'] = {
					['NATO'] = 'Roland EWR',
				},
			},
		},
		['launchers'] = {
			['Roland ADS'] = {
			},
		},
		['name'] = {
			['NATO'] = 'Roland ADS',
		},
		['harm_detection_chance'] = 60
	},	
	['NASAMS'] = {
		['type'] = 'complex',
		['searchRadar'] = {
			['NASAMS_Radar_MPQ64F1'] = {
			},
		},
		['launchers'] = {
			['NASAMS_LN_B'] = {		
			},
			['NASAMS_LN_C'] = {		
			},
		},
		
		['name'] = {
			['NATO'] = 'NASAMS',
		},
		['misc'] = {
			['NASAMS_Command_Post'] = {
				['required'] = false,
			},
		},
		['can_engage_harm'] = true,
		['harm_detection_chance'] = 90,
		['arm_capacity'] = 2
	},	
	['2S6 Tunguska'] = {
		['type'] = 'single',
		['searchRadar'] = {
			['2S6 Tunguska'] = {
			},
		},
		['launchers'] = {
			['2S6 Tunguska'] = {
			},
		},
		['name'] = {
			['NATO'] = 'SA-19 Grison',
		},
		['fire_on_march'] = true
	},		
	['Osa'] = {
		['type'] = 'single',
		['searchRadar'] = {
			['Osa 9A33 ln'] = {
			},
		},
		['launchers'] = {
			['Osa 9A33 ln'] = {
			
			},
		},
		['name'] = {
			['NATO'] = 'SA-8 Gecko',
		},
		['harm_detection_chance'] = 20
	},	
	['Strela-10M3'] = {
		['type'] = 'single',
		['searchRadar'] = {
			['Strela-10M3'] = {
				['trackingRadar'] = true,
			},
		},
		['launchers'] = {
			['Strela-10M3'] = {
			},
		},
		['name'] = {
			['NATO'] = 'SA-13 Gopher',
		},
	},	
	['Strela-1 9P31'] = {
		['type'] = 'single',
		['searchRadar'] = {
			['Strela-1 9P31'] = {
			},
		},
		['launchers'] = {
			['Strela-1 9P31'] = {
			},
		},
		['name'] = {
			['NATO'] = 'SA-9 Gaskin',
		},
		['harm_detection_chance'] = 20
	},
	['Tor'] = {
		['type'] = 'single',
		['searchRadar'] = {
			['Tor 9A331'] = {
			},
		},
		['launchers'] = {
			['Tor 9A331'] = {
			},
		},
		['name'] = {
			['NATO'] = 'SA-15 Gauntlet',
		},
		['harm_detection_chance'] = 90,
		['can_engage_harm'] = true,
		['fire_on_march'] = true,
		['arm_capacity'] = 2
		
	},
	['Gepard'] = {
		['type'] = 'single',
		['searchRadar'] = {
			['Gepard'] = {
			},
		},
		['launchers'] = {
			['Gepard'] = {
			},
		},
		['name'] = {
			['NATO'] = 'Gepard',
		},
		['harm_detection_chance'] = 10
	},		
    ['Rapier'] = {
        ['searchRadar'] = {
            ['rapier_fsa_blindfire_radar'] = {
            },
        },
        ['launchers'] = {
        	['rapier_fsa_launcher'] = {
				['trackingRadar'] = true,
			},
        },
        ['misc'] = {
            ['rapier_fsa_optical_tracker_unit'] = {
                ['required'] = true,
            },
        },
        ['name'] = {
			['NATO'] = 'Rapier',
		},
		['harm_detection_chance'] = 10
    },	
	['ZSU-23-4 Shilka'] = {
		['type'] = 'single',
		['searchRadar'] = {
			['ZSU-23-4 Shilka'] = {
			},
		},
		['launchers'] = {
			['ZSU-23-4 Shilka'] = {
			},
		},
		['name'] = {
			['NATO'] = 'Zues',
		},
		['harm_detection_chance'] = 10
	},
	['HQ-7'] = {
		['searchRadar'] = {
			['HQ-7_STR_SP'] = {
				['name'] = {
					['NATO'] = 'CSA-4',
				},
			},
		},
		['launchers'] = {
			['HQ-7_LN_SP'] = {
			},
		},
		['name'] = {
			['NATO'] = 'CSA-4',
		},
		['harm_detection_chance'] = 30
	},	
	['Phalanx'] = {
		['type'] = 'single',
		['searchRadar'] = {
			['HEMTT_C-RAM_Phalanx'] = {
				['fallback_range'] = 10000,
			},
		},
		['launchers'] = {
			['HEMTT_C-RAM_Phalanx'] = {
				['shell_range'] = 2000,
			},
		},
		['name'] = {
			['NATO'] = 'Phalanx',
		},
		['harm_detection_chance'] = 40,
		['can_engage_harm'] = true,
		['arm_capacity'] = 2
	},	
	['CHAP_Tor-M2'] = {
		['type'] = 'single',
		['searchRadar'] = { ['CHAP_TorM2'] = {} },
		['launchers'] = { ['CHAP_TorM2'] = {} },
		['name'] = { ['NATO'] = 'SA-15 Gauntlet' },
		['harm_detection_chance'] = 90,
		['can_engage_harm'] = true,
		['fire_on_march'] = true,
		['arm_capacity'] = 4
	},
	['CHAP_Pantsir-S1'] = {
		['type'] = 'single',
		['searchRadar'] = { ['CHAP_PantsirS1'] = {} },
		['launchers'] = { ['CHAP_PantsirS1'] = {} },
		['name'] = { ['NATO'] = 'SA-22 Greyhound' },
		['harm_detection_chance'] = 90,
		['can_engage_harm'] = true,
		['fire_on_march'] = true,
		['arm_capacity'] = 4
	},
	['CHAP_IRIS-T_SLM'] = {
		['type'] = 'complex',
		['searchRadar'] = { ['CHAP_IRISTSLM_STR'] = { ['name'] = { ['NATO'] = 'IRIS-T SLM TRML-4D' }, ['fallback_range'] = 250000 } },
		['launchers'] = { ['CHAP_IRISTSLM_LN'] = {} },
		['misc'] = { ['CHAP_IRISTSLM_CP'] = { ['required'] = true } },
		['name'] = { ['NATO'] = 'IRIS-T SLM' },
		['harm_detection_chance'] = 95,
		['can_engage_harm'] = true,
		['arm_capacity'] = 2
	},
	['CHAP_PGZ-09'] = {
		['type'] = 'single',
		['searchRadar'] = { ['CHAP_PGZ09'] = {} },
		['launchers'] = { ['CHAP_PGZ09'] = { ['shell_range'] = 4000 } },
		['name'] = { ['NATO'] = 'PGZ-09' },
		['harm_detection_chance'] = 30,
		['fire_on_march'] = true
	},
	['SON-9'] = {
		['type'] = 'complex',
		['searchRadar'] = { ['SON_9'] = { ['name'] = { ['NATO'] = 'Fire Can' }, ['fallback_range'] = 55000 } },
		['launchers'] = { ['KS-19'] = { ['shell_range'] = 20000 }, ['S-60_Type59_Artillery'] = { ['shell_range'] = 5000 } },
		['name'] = { ['NATO'] = 'Fire Can' },
		['harm_detection_chance'] = 15
	},
	['Chaparral'] = {
		['type'] = 'single',
		['searchRadar'] = { ['M48 Chaparral'] = { ['trackingRadar'] = true } },
		['launchers'] = { ['M48 Chaparral'] = {} },
		['name'] = { ['NATO'] = 'Chaparral' },
		['harm_detection_chance'] = 10
	},
	['Linebacker'] = {
		['type'] = 'single',
		['searchRadar'] = { ['M6 Linebacker'] = {} },
		['launchers'] = { ['M6 Linebacker'] = {} },
		['name'] = { ['NATO'] = 'Linebacker' },
		['harm_detection_chance'] = 20
	},
	['Vulcan'] = {
		['type'] = 'single',
		['searchRadar'] = { ['M163 Vulcan'] = {} },
		['launchers'] = { ['M163 Vulcan'] = {} },
		['name'] = { ['NATO'] = 'Vulcan' },
		['harm_detection_chance'] = 10
	},
	['Avenger'] = {
		['type'] = 'single',
		['searchRadar'] = { ['M1097 Avenger'] = { ['trackingRadar'] = true } },
		['launchers'] = { ['M1097 Avenger'] = {} },
		['name'] = { ['NATO'] = 'Avenger' },
		['harm_detection_chance'] = 10
	},
-- Start of RED EW radars:
	['P-14 EWR'] = {
		['type'] = 'ewr',
		['searchRadar'] = { ['P14_SR'] = { ['name'] = { ['NATO'] = 'Tall King' } } },
		['harm_detection_chance'] = 60
	},
	['Roland EWR'] = {
		['type'] = 'ewr',
		['searchRadar'] = { ['Roland Radar'] = { ['name'] = { ['NATO'] = 'Roland EWR' } } },
		['harm_detection_chance'] = 60
	},	
	['1L13 EWR'] = {
		['type'] = 'ewr',
		['searchRadar'] = {
			['1L13 EWR'] = {
				['name'] = {
					['NATO'] = 'Box Spring',
				},
			},
		},
		['harm_detection_chance'] = 60
	},
	['55G6 EWR'] = {
		['type'] = 'ewr',
		['searchRadar'] = {
			['55G6 EWR'] = {
				['name'] = {
					['NATO'] = 'Tall Rack',
				},
			},
		},
		['harm_detection_chance'] = 60
	},
	['Dog Ear'] = {
		['type'] = 'ewr',
		['searchRadar'] = {
			['Dog Ear radar'] = {
				['name'] = {
					['NATO'] = 'Dog Ear',
				},
			},
		},
		['harm_detection_chance'] = 20
	},
-- Start of BLUE EW radars:
	['FPS-117 Dome'] = {
		['type'] = 'ewr',
		['searchRadar'] = {
			['FPS-117 Dome'] = {
				['name'] = {
					['NATO'] = 'FPS-117 Dome',
				},
			},
		},
		['harm_detection_chance'] = 80
	},
	['FPS-117'] = {
		['type'] = 'ewr',
		['searchRadar'] = {
			['FPS-117'] = {
				['name'] = {
					['NATO'] = 'FPS-117',
				},
			},
		},
		['harm_detection_chance'] = 80
	}
}
end