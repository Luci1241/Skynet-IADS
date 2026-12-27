do

TestWP2BMixedPDAndDB = {}

local function makeMockController(detectedTargets)
	local ctrl = {
		onOff = true,
		options = {},
		detectedTargets = detectedTargets or {},
	}
	function ctrl:setOnOff(state)
		self.onOff = state
	end
	function ctrl:setOption(id, val)
		self.options[id] = val
	end
	function ctrl:getDetectedTargets()
		return self.detectedTargets
	end
	function ctrl:knowTarget() end
	return ctrl
end

local function makeMockUnit(opts)
	local pos = opts.pos or { x = 0, y = 10, z = 0 }
	local headingRad = opts.headingRad or 0
	local ctrl = opts.controller or makeMockController(opts.detectedTargets)
	local unit = {
		id_ = opts.id_,
		_name = opts.name or "MockUnit",
		_typeName = opts.typeName or "MockType",
		_coalition = opts.coalition or coalition.side.BLUE,
		_category = opts.objectCategory or Object.Category.UNIT,
		_desc = opts.desc or { category = Unit.Category.GROUND_UNIT, typeName = opts.typeName or "MockType" },
		_sensors = opts.sensors,
		_ammo = opts.ammo,
		_exist = (opts.exist ~= false),
		_active = (opts.active ~= false),
		_emission = true,
		_controller = ctrl,
		_group = opts.group,
		_pos = {
			p = { x = pos.x, y = pos.y or 10, z = pos.z },
			x = { x = math.cos(headingRad), y = 0, z = math.sin(headingRad) },
		},
	}
	setmetatable(unit, Unit)
	function unit:getName() return self._name end
	function unit:getTypeName() return self._typeName end
	function unit:getCoalition() return self._coalition end
	function unit:getCategory() return self._category end
	function unit:getDesc() return self._desc end
	function unit:getSensors() return self._sensors end
	function unit:getAmmo() return self._ammo end
	function unit:isExist() return self._exist end
	function unit:isActive() return self._active end
	function unit:getController() return self._controller end
	function unit:getGroup() return self._group end
	function unit:getPosition() return self._pos end
	function unit:enableEmission(state) self._emission = state end
	return unit
end

local function makeMockGroup(name, units, opts)
	opts = opts or {}
	local ctrl = opts.controller or makeMockController(opts.detectedTargets)
	local grp = {
		id_ = opts.id_,
		_name = name,
		_units = units,
		_coalition = opts.coalition or coalition.side.BLUE,
		_groupCategory = opts.groupCategory or Group.Category.GROUND,
		_exist = (opts.exist ~= false),
		_emission = true,
		_controller = ctrl,
	}
	setmetatable(grp, Group)
	for i = 1, #units do
		units[i]._group = grp
	end
	function grp:getName() return self._name end
	function grp:getUnits() return self._units end
	function grp:getCoalition() return self._coalition end
	function grp:getCategory() return self._groupCategory end
	function grp:isExist() return self._exist end
	function grp:getController() return self._controller end
	function grp:enableEmission(state) self._emission = state end
	return grp
end

local function makeRadarSensor(rangeMeters)
	return {
		[1] = {
			{
				type = Unit.SensorType.RADAR,
				detectionDistanceAir = {
					upperHemisphere = { headOn = rangeMeters, tailOn = rangeMeters },
					lowerHemisphere = { headOn = rangeMeters, tailOn = rangeMeters },
				},
			},
		},
	}
end

local function makeMissileAmmo(count, rangeMeters)
	return {
		{
			count = count or 4,
			desc = {
				category = Weapon.Category.MISSILE,
				missileCategory = Weapon.MissileCategory.SAM,
				rangeMaxAltMax = rangeMeters or 20000,
				rangeMaxAltMin = rangeMeters or 20000,
				rangeMin = 500,
			},
		},
	}
end

local function makeShellAmmo(count)
	return {
		{
			count = count or 1000,
			desc = {
				category = Weapon.Category.SHELL,
			},
		},
	}
end

local function buildGroupFromSpecs(groupName, specs, coalitionSide)
	local units = {}
	for i = 1, #specs do
		local s = specs[i]
		local u = makeMockUnit({
			id_ = (s.id_ or (1000 + i)),
			name = s.name or (groupName .. "_U" .. tostring(i)),
			typeName = s.typeName,
			coalition = coalitionSide or coalition.side.BLUE,
			sensors = s.sensors,
			ammo = s.ammo,
		})
		table.insert(units, u)
	end
	local grp = makeMockGroup(groupName, units, { coalition = coalitionSide or coalition.side.BLUE })
	DCSMock.registerGroup(grp)
	return grp
end

function TestWP2BMixedPDAndDB:setUp()
	DCSMock.reset()
end

function TestWP2BMixedPDAndDB:tearDown()
	DCSMock.reset()
end

-- 1. Mixed PD: C-RAM + LAV-AD (both unit orderings yield identical deterministic aggregation)
function TestWP2BMixedPDAndDB:testMixedPDCramAndLavad()
	local iads = SkynetIADS:create("WP2B-CRAM-LAVAD")

	buildGroupFromSpecs("PD-CRAM-LAVAD-A", {
		{ typeName = "CH_Centurion_C_RAM", ammo = makeShellAmmo(1500) },
		{ typeName = "CH_Centurion_C_RAM", ammo = makeShellAmmo(1500) },
		{ typeName = "CH_LAVAD", ammo = makeMissileAmmo(8, 6000) },
		{ typeName = "CH_LAVAD", ammo = makeMissileAmmo(8, 6000) },
	})
	buildGroupFromSpecs("PD-CRAM-LAVAD-B", {
		{ typeName = "CH_LAVAD", ammo = makeMissileAmmo(8, 6000) },
		{ typeName = "CH_LAVAD", ammo = makeMissileAmmo(8, 6000) },
		{ typeName = "CH_Centurion_C_RAM", ammo = makeShellAmmo(1500) },
		{ typeName = "CH_Centurion_C_RAM", ammo = makeShellAmmo(1500) },
	})

	local siteA = iads:addSAMSite("PD-CRAM-LAVAD-A")
	local siteB = iads:addSAMSite("PD-CRAM-LAVAD-B")

	for _, site in ipairs({ siteA, siteB }) do
		lu.assertEquals(#site:getSearchRadars(), 2)
		lu.assertEquals(#site:getTrackingRadars(), 0)
		lu.assertEquals(#site:getLaunchers(), 4)
		lu.assertEquals(site:getNatoName(), "Centurion")
		lu.assertEquals(site:getHARMDetectionChance(), 38)
		lu.assertTrue(site:getCanEngageHARM())
		lu.assertTrue(site.dataBaseSupportedTypesCanFireOnMarch)
		lu.assertEquals(site.armCapacityPerLauncher, 2)
	end

	-- Verify all 4 launchers of siteA registered once in iads.launcherByUnitName
	for i = 1, 4 do
		local uName = "PD-CRAM-LAVAD-A_U" .. tostring(i)
		lu.assertNotNil(iads.launcherByUnitName[uName])
		lu.assertEquals(iads.launcherByUnitName[uName].element, siteA)
	end

	iads:deactivate()
end

-- 2. Mixed PD: Turn 26 "0340 | CRICKET (PD)" (C-RAM + NASAMS3_LN_AIM9X2 without SR) + full NASAMS_CH deduplication
function TestWP2BMixedPDAndDB:testMixedPDCramAndNasams3Aim9x2()
	local iads = SkynetIADS:create("WP2B-CRICKET-PD")

	-- Exact Turn 26 CRICKET (PD) composition: 2x CH_NASAMS3_LN_AIM9X2 + 2x CH_Centurion_C_RAM, no SR
	buildGroupFromSpecs("0340 | CRICKET (PD)", {
		{ typeName = "CH_NASAMS3_LN_AIM9X2", ammo = makeMissileAmmo(6, 15000) },
		{ typeName = "CH_NASAMS3_LN_AIM9X2", ammo = makeMissileAmmo(6, 15000) },
		{ typeName = "CH_Centurion_C_RAM", ammo = makeShellAmmo(1500) },
		{ typeName = "CH_Centurion_C_RAM", ammo = makeShellAmmo(1500) },
	})
	local cricket = iads:addSAMSite("0340 | CRICKET (PD)")
	lu.assertEquals(#cricket:getSearchRadars(), 2)
	lu.assertEquals(#cricket:getTrackingRadars(), 0)
	lu.assertEquals(#cricket:getLaunchers(), 4)
	lu.assertEquals(cricket:getNatoName(), "Centurion")
	lu.assertEquals(cricket:getHARMDetectionChance(), 38)
	lu.assertTrue(cricket:getCanEngageHARM())
	lu.assertFalse(cricket.dataBaseSupportedTypesCanFireOnMarch)
	lu.assertEquals(cricket.armCapacityPerLauncher, 2)

	-- Full NASAMS_CH battery (SR + CP + AMRAAM_ER + AIM9X2) must rank NASAMS_CH first and never duplicate AIM9X2
	buildGroupFromSpecs("NASAMS-FULL", {
		{ typeName = "CH_NASAMS3_SR", sensors = makeRadarSensor(120000) },
		{ typeName = "CH_NASAMS3_CP" },
		{ typeName = "CH_NASAMS3_LN_AMRAAM_ER", ammo = makeMissileAmmo(6, 50000) },
		{ typeName = "CH_NASAMS3_LN_AIM9X2", ammo = makeMissileAmmo(6, 15000) },
	})
	local nasamsFull = iads:addSAMSite("NASAMS-FULL")
	lu.assertEquals(#nasamsFull:getSearchRadars(), 1)
	lu.assertEquals(#nasamsFull:getLaunchers(), 2)
	lu.assertEquals(nasamsFull:getNatoName(), "NASAMS")
	lu.assertEquals(nasamsFull:getHARMDetectionChance(), 86)
	lu.assertTrue(nasamsFull:getCanEngageHARM())

	-- Full NASAMS_CH battery without CP (SR + AIM9X2 only) still ranks NASAMS_CH first with zero duplication
	buildGroupFromSpecs("NASAMS-NO-CP", {
		{ typeName = "CH_NASAMS3_SR", sensors = makeRadarSensor(120000) },
		{ typeName = "CH_NASAMS3_LN_AIM9X2", ammo = makeMissileAmmo(6, 15000) },
	})
	local nasamsNoCp = iads:addSAMSite("NASAMS-NO-CP")
	lu.assertEquals(#nasamsNoCp:getSearchRadars(), 1)
	lu.assertEquals(#nasamsNoCp:getLaunchers(), 1)
	lu.assertEquals(nasamsNoCp:getNatoName(), "NASAMS")
	lu.assertEquals(nasamsNoCp:getHARMDetectionChance(), 86)

	-- Standalone CH_NASAMS3_LN_AIM9X2 without SR uses NASAMS_CH_AIM9X2 fallback
	buildGroupFromSpecs("NASAMS-AIM9X-SOLO", {
		{ typeName = "CH_NASAMS3_LN_AIM9X2", ammo = makeMissileAmmo(6, 15000) },
	})
	local solo = iads:addSAMSite("NASAMS-AIM9X-SOLO")
	lu.assertEquals(#solo:getSearchRadars(), 0)
	lu.assertEquals(#solo:getLaunchers(), 1)
	lu.assertEquals(solo:getNatoName(), "NASAMS AIM-9X")
	lu.assertEquals(solo:getHARMDetectionChance(), 15)
	lu.assertTrue(solo:getCanEngageHARM())
	lu.assertEquals(solo.armCapacityPerLauncher, 2)

	iads:deactivate()
end

-- 3. Mixed PD: Tor + Shilka (stock & CH_ZSU234)
function TestWP2BMixedPDAndDB:testMixedPDTorAndShilka()
	local iads = SkynetIADS:create("WP2B-TOR-SHILKA")

	buildGroupFromSpecs("PD-TOR-SHILKA", {
		{ typeName = "ZSU-23-4 Shilka", sensors = makeRadarSensor(15000), ammo = makeShellAmmo(2000) },
		{ typeName = "Tor 9A331", sensors = makeRadarSensor(25000), ammo = makeMissileAmmo(8, 12000) },
	}, coalition.side.RED)

	local torShilka = iads:addSAMSite("PD-TOR-SHILKA")
	lu.assertEquals(#torShilka:getSearchRadars(), 2)
	lu.assertEquals(#torShilka:getLaunchers(), 2)
	lu.assertEquals(torShilka:getNatoName(), "SA-15")
	lu.assertEquals(torShilka:getHARMDetectionChance(), 90)
	lu.assertTrue(torShilka:getCanEngageHARM())
	lu.assertFalse(torShilka.dataBaseSupportedTypesCanFireOnMarch)
	lu.assertEquals(torShilka.armCapacityPerLauncher, 2)

	-- Tor + CH_ZSU234: both fire_on_march = true, max shells_per_engagement = 40
	buildGroupFromSpecs("PD-TOR-CH-SHILKA", {
		{ typeName = "CH_ZSU234", ammo = makeShellAmmo(2000) },
		{ typeName = "Tor 9A331", sensors = makeRadarSensor(25000), ammo = makeMissileAmmo(8, 12000) },
	}, coalition.side.RED)

	local torChShilka = iads:addSAMSite("PD-TOR-CH-SHILKA")
	lu.assertEquals(#torChShilka:getSearchRadars(), 2)
	lu.assertEquals(#torChShilka:getLaunchers(), 2)
	lu.assertEquals(torChShilka:getNatoName(), "SA-15")
	lu.assertTrue(torChShilka:getCanEngageHARM())
	lu.assertTrue(torChShilka.dataBaseSupportedTypesCanFireOnMarch)
	lu.assertEquals(torChShilka.shellsPerEngagement, 40)

	iads:deactivate()
end

-- 4. Mixed complex SAM + AAA: S-75 + ZSU-23-4 Shilka
function TestWP2BMixedPDAndDB:testMixedS75AndShilka()
	local iads = SkynetIADS:create("WP2B-S75-SHILKA")

	buildGroupFromSpecs("SA2-ZSU", {
		{ typeName = "ZSU-23-4 Shilka", sensors = makeRadarSensor(15000), ammo = makeShellAmmo(2000) },
		{ typeName = "p-19 s-125 sr", sensors = makeRadarSensor(160000) },
		{ typeName = "SNR_75V", sensors = makeRadarSensor(100000) },
		{ typeName = "S_75M_Volhov", ammo = makeMissileAmmo(1, 45000) },
		{ typeName = "S_75M_Volhov", ammo = makeMissileAmmo(1, 45000) },
		{ typeName = "ZSU-23-4 Shilka", sensors = makeRadarSensor(15000), ammo = makeShellAmmo(2000) },
	}, coalition.side.RED)

	local sa2 = iads:addSAMSite("SA2-ZSU")
	lu.assertEquals(#sa2:getSearchRadars(), 3)
	lu.assertEquals(#sa2:getTrackingRadars(), 1)
	lu.assertEquals(#sa2:getLaunchers(), 4)
	lu.assertEquals(sa2:getNatoName(), "SA-2")
	lu.assertEquals(sa2:getHARMDetectionChance(), 30)
	lu.assertFalse(sa2:getCanEngageHARM())

	iads:deactivate()
end

-- 5. Overlapping DB keys: S-300 vs S-300PMU1 zero-duplication and deterministic CP/alphabetical resolution
function TestWP2BMixedPDAndDB:testS300VsS300PMU1ZeroDuplication()
	local iads = SkynetIADS:create("WP2B-S300-DEDUP")

	-- S-300PS CP selects S-300 (SA-10) with zero duplication
	buildGroupFromSpecs("S300PS-WITH-CP", {
		{ typeName = "S-300PS 40B6MD sr", sensors = makeRadarSensor(120000) },
		{ typeName = "S-300PS 40B6M tr", sensors = makeRadarSensor(160000) },
		{ typeName = "S-300PS 5P85DE ln", ammo = makeMissileAmmo(4, 75000) },
		{ typeName = "S-300PS 5P85CE ln", ammo = makeMissileAmmo(4, 75000) },
		{ typeName = "S-300PS 54K6 cp" },
	}, coalition.side.RED)
	local s300ps = iads:addSAMSite("S300PS-WITH-CP")
	lu.assertEquals(#s300ps:getSearchRadars(), 1)
	lu.assertEquals(#s300ps:getTrackingRadars(), 1)
	lu.assertEquals(#s300ps:getLaunchers(), 2)
	lu.assertEquals(s300ps:getNatoName(), "SA-10")

	-- S-300PMU1 CP selects S-300PMU1 (SA-20A) via hasMiscMatch with zero duplication
	buildGroupFromSpecs("S300PMU1-WITH-CP", {
		{ typeName = "S-300PS 40B6MD sr", sensors = makeRadarSensor(120000) },
		{ typeName = "S-300PS 40B6M tr", sensors = makeRadarSensor(160000) },
		{ typeName = "S-300PS 5P85DE ln", ammo = makeMissileAmmo(4, 150000) },
		{ typeName = "S-300PS 5P85CE ln", ammo = makeMissileAmmo(4, 150000) },
		{ typeName = "S-300PMU1 54K6 cp" },
	}, coalition.side.RED)
	local s300pmu1 = iads:addSAMSite("S300PMU1-WITH-CP")
	lu.assertEquals(#s300pmu1:getSearchRadars(), 1)
	lu.assertEquals(#s300pmu1:getTrackingRadars(), 1)
	lu.assertEquals(#s300pmu1:getLaunchers(), 2)
	lu.assertEquals(s300pmu1:getNatoName(), "SA-20A")

	-- No CP: alphabetical tie-breaker selects S-300 deterministically with zero duplication
	buildGroupFromSpecs("S300-NO-CP", {
		{ typeName = "S-300PS 40B6MD sr", sensors = makeRadarSensor(120000) },
		{ typeName = "S-300PS 40B6M tr", sensors = makeRadarSensor(160000) },
		{ typeName = "S-300PS 5P85DE ln", ammo = makeMissileAmmo(4, 75000) },
	}, coalition.side.RED)
	local s300NoCp = iads:addSAMSite("S300-NO-CP")
	lu.assertEquals(#s300NoCp:getSearchRadars(), 1)
	lu.assertEquals(#s300NoCp:getTrackingRadars(), 1)
	lu.assertEquals(#s300NoCp:getLaunchers(), 1)
	lu.assertEquals(s300NoCp:getNatoName(), "SA-10")

	iads:deactivate()
end

-- 6. HDS Israel DB lookups: Iron Dome, David's Sling, mixed battery, and ELM2084 EWRs
function TestWP2BMixedPDAndDB:testHDSIsraelDBLookups()
	local iads = SkynetIADS:create("WP2B-HDS-ISRAEL")

	buildGroupFromSpecs("IRON-DOME-1", {
		{ typeName = "ELM2084_MMR_AD_RT" },
		{ typeName = "Iron_Dome_David_Sling_CP" },
		{ typeName = "IRON_DOME_LN", ammo = makeMissileAmmo(20, 20000) },
		{ typeName = "IRON_DOME_LN", ammo = makeMissileAmmo(20, 20000) },
	})
	local ironDome = iads:addSAMSite("IRON-DOME-1")
	lu.assertEquals(#ironDome:getSearchRadars(), 1)
	lu.assertEquals(#ironDome:getLaunchers(), 2)
	lu.assertEquals(ironDome:getNatoName(), "Iron Dome")
	lu.assertEquals(ironDome:getHARMDetectionChance(), 90)
	lu.assertTrue(ironDome:getCanEngageHARM())
	lu.assertEquals(ironDome.armCapacityPerLauncher, 4)

	buildGroupFromSpecs("DAVIDS-SLING-1", {
		{ typeName = "ELM2084_MMR_AD_SC" },
		{ typeName = "Iron_Dome_David_Sling_CP" },
		{ typeName = "DAVID_SLING_LN", ammo = makeMissileAmmo(12, 250000) },
	})
	local davidsSling = iads:addSAMSite("DAVIDS-SLING-1")
	lu.assertEquals(#davidsSling:getSearchRadars(), 1)
	lu.assertEquals(#davidsSling:getLaunchers(), 1)
	lu.assertEquals(davidsSling:getNatoName(), "David's Sling")
	lu.assertEquals(davidsSling:getHARMDetectionChance(), 95)
	lu.assertTrue(davidsSling:getCanEngageHARM())
	lu.assertEquals(davidsSling.armCapacityPerLauncher, 2)

	-- Mixed Iron Dome + David's Sling sharing one ELM2084_MMR_WLR: radar claimed once, both launchers kept
	buildGroupFromSpecs("ISRAEL-MIXED-1", {
		{ typeName = "ELM2084_MMR_WLR" },
		{ typeName = "Iron_Dome_David_Sling_CP" },
		{ typeName = "IRON_DOME_LN", ammo = makeMissileAmmo(20, 20000) },
		{ typeName = "DAVID_SLING_LN", ammo = makeMissileAmmo(12, 250000) },
	})
	local mixedIsrael = iads:addSAMSite("ISRAEL-MIXED-1")
	lu.assertEquals(#mixedIsrael:getSearchRadars(), 1)
	lu.assertEquals(#mixedIsrael:getLaunchers(), 2)
	lu.assertEquals(mixedIsrael:getHARMDetectionChance(), 95)
	lu.assertEquals(mixedIsrael.armCapacityPerLauncher, 4)

	-- Standalone ELM2084 EWR variants
	local ewrSpecs = {
		{ name = "EWR-ELM-RT", typeName = "ELM2084_MMR_AD_RT", expectedRange = 475000 },
		{ name = "EWR-ELM-SC", typeName = "ELM2084_MMR_AD_SC", expectedRange = 650000 },
		{ name = "EWR-ELM-WLR", typeName = "ELM2084_MMR_WLR", expectedRange = 160000 },
	}
	for _, spec in ipairs(ewrSpecs) do
		local u = makeMockUnit({ name = spec.name, typeName = spec.typeName })
		DCSMock.registerUnit(u)
		local ewr = iads:addEarlyWarningRadar(spec.name)
		lu.assertEquals(#ewr:getSearchRadars(), 1)
		lu.assertEquals(ewr:getNatoName(), "ELM-2084 MMR")
		lu.assertEquals(ewr:getHARMDetectionChance(), 90)
		lu.assertEquals(ewr:getSearchRadars()[1]:getMaxRangeFindingTarget(), spec.expectedRange)
	end

	iads:deactivate()
end

-- 7. CH Sweden DB lookups (CH_-prefixed + legacy unprefixed, paired + standalone SHORAD + EWR + SPAAG)
function TestWP2BMixedPDAndDB:testCHSwedenDBLookups()
	local iads = SkynetIADS:create("WP2B-CH-SWEDEN")

	-- LvS-103 (CH_ prefixed mobile HX)
	buildGroupFromSpecs("LVS103-CH", {
		{ typeName = "CH_LvS-103_PM103_HX" },
		{ typeName = "CH_LvS-103_StriE103" },
		{ typeName = "CH_LvS-103_Elverk103" },
		{ typeName = "CH_LvS-103_Lavett103_HX_Rb103A", ammo = makeMissileAmmo(4, 160000) },
		{ typeName = "CH_LvS-103_Lavett103_HX_Rb103B", ammo = makeMissileAmmo(16, 120000) },
	})
	local lvsCh = iads:addSAMSite("LVS103-CH")
	lu.assertEquals(#lvsCh:getSearchRadars(), 1)
	lu.assertEquals(#lvsCh:getLaunchers(), 2)
	lu.assertEquals(lvsCh:getNatoName(), "LvS-103 Patriot")
	lu.assertEquals(lvsCh:getHARMDetectionChance(), 95)
	lu.assertTrue(lvsCh:getCanEngageHARM())

	-- LvS-103 (legacy unprefixed static)
	buildGroupFromSpecs("LVS103-LEGACY", {
		{ typeName = "LvS-103_PM103" },
		{ typeName = "LvS-103_StriE103" },
		{ typeName = "LvS-103_Lavett103_Rb103A", ammo = makeMissileAmmo(4, 160000) },
	})
	local lvsLegacy = iads:addSAMSite("LVS103-LEGACY")
	lu.assertEquals(#lvsLegacy:getSearchRadars(), 1)
	lu.assertEquals(#lvsLegacy:getLaunchers(), 1)
	lu.assertEquals(lvsLegacy:getNatoName(), "LvS-103 Patriot")

	-- RBS-98/90/70 paired with CH_UndE23 (paired key outranks standalone fallback, zero duplication)
	local pairedSpecs = {
		{ grp = "RBS98-PAIRED", ln = "CH_RBS-98", sr = "CH_UndE23", nato = "RBS 98", harm = 70, canHarm = true },
		{ grp = "RBS90-PAIRED", ln = "CH_RBS-90", sr = "CH_UndE23", nato = "RBS 90", harm = 50, canHarm = true },
		{ grp = "RBS70-PAIRED", ln = "RBS-70", sr = "UndE23", nato = "RBS 70", harm = 40, canHarm = false },
	}
	for _, spec in ipairs(pairedSpecs) do
		buildGroupFromSpecs(spec.grp, {
			{ typeName = spec.sr },
			{ typeName = spec.ln, ammo = makeMissileAmmo(4, 15000) },
		})
		local site = iads:addSAMSite(spec.grp)
		lu.assertEquals(#site:getSearchRadars(), 1)
		lu.assertEquals(#site:getLaunchers(), 1)
		lu.assertEquals(site:getNatoName(), spec.nato)
		lu.assertEquals(site:getHARMDetectionChance(), spec.harm)
		lu.assertEquals(site:getCanEngageHARM(), spec.canHarm)
	end

	-- Standalone SHORAD fallbacks without UndE23
	local soloSpecs = {
		{ grp = "RBS98-SOLO", ln = "CH_RBS-98", nato = "RBS 98", harm = 15, canHarm = true },
		{ grp = "RBS90-SOLO", ln = "CH_RBS-90", nato = "RBS 90", harm = 15, canHarm = true },
		{ grp = "RBS70-SOLO", ln = "CH_RBS-70", nato = "RBS 70", harm = 5, canHarm = false },
	}
	for _, spec in ipairs(soloSpecs) do
		buildGroupFromSpecs(spec.grp, {
			{ typeName = spec.ln, ammo = makeMissileAmmo(4, 8000) },
		})
		local site = iads:addSAMSite(spec.grp)
		lu.assertEquals(#site:getSearchRadars(), 0)
		lu.assertEquals(#site:getLaunchers(), 1)
		lu.assertEquals(site:getNatoName(), spec.nato)
		lu.assertEquals(site:getHARMDetectionChance(), spec.harm)
		lu.assertEquals(site:getCanEngageHARM(), spec.canHarm)
	end

	-- CH_UndE23 and legacy UndE23 as EWR
	for _, spec in ipairs({
		{ name = "EWR-CH-UNDE23", typeName = "CH_UndE23" },
		{ name = "EWR-UNDE23", typeName = "UndE23" },
	}) do
		local u = makeMockUnit({ name = spec.name, typeName = spec.typeName })
		DCSMock.registerUnit(u)
		local ewr = iads:addEarlyWarningRadar(spec.name)
		lu.assertEquals(#ewr:getSearchRadars(), 1)
		lu.assertEquals(ewr:getNatoName(), "UndE 23")
		lu.assertEquals(ewr:getHARMDetectionChance(), 70)
		lu.assertEquals(ewr:getSearchRadars()[1]:getMaxRangeFindingTarget(), 300000)
	end

	-- CH_LvKv9040 and legacy LvKv9040 SPAAG
	for _, spec in ipairs({
		{ grp = "SPAAG-CH-LVKV", typeName = "CH_LvKv9040" },
		{ grp = "SPAAG-LVKV", typeName = "LvKv9040" },
	}) do
		buildGroupFromSpecs(spec.grp, {
			{ typeName = spec.typeName, ammo = makeShellAmmo(240) },
		})
		local spaag = iads:addSAMSite(spec.grp)
		lu.assertEquals(#spaag:getSearchRadars(), 1)
		lu.assertEquals(#spaag:getLaunchers(), 1)
		lu.assertEquals(spaag:getNatoName(), "Lvkv 9040")
		lu.assertEquals(spaag:getSearchRadars()[1]:getMaxRangeFindingTarget(), 15000)
		lu.assertEquals(spaag:getLaunchers()[1]:getRange(), 4000)
		lu.assertEquals(spaag.shellsPerEngagement, 20)
		lu.assertTrue(spaag.dataBaseSupportedTypesCanFireOnMarch)
		lu.assertTrue(spaag:getCanEngageHARM())
	end

	iads:deactivate()
end

-- 8. CH Russia DB lookups: CH_9K35 (Strela-10M3) & CH_ZSU234 (Shilka)
function TestWP2BMixedPDAndDB:testCHRussiaDBLookups()
	local iads = SkynetIADS:create("WP2B-CH-RUSSIA")

	buildGroupFromSpecs("CH-STRELA-1", {
		{ typeName = "CH_9K35", ammo = makeMissileAmmo(4, 5000) },
	}, coalition.side.RED)
	local strela = iads:addSAMSite("CH-STRELA-1")
	lu.assertEquals(#strela:getSearchRadars(), 0)
	lu.assertEquals(#strela:getLaunchers(), 1)
	lu.assertEquals(strela:getNatoName(), "SA-13")
	lu.assertEquals(strela:getHARMDetectionChance(), 5)
	lu.assertTrue(strela.dataBaseSupportedTypesCanFireOnMarch)
	lu.assertFalse(strela:getCanEngageHARM())

	buildGroupFromSpecs("CH-SHILKA-1", {
		{ typeName = "CH_ZSU234", ammo = makeShellAmmo(2000) },
	}, coalition.side.RED)
	local shilka = iads:addSAMSite("CH-SHILKA-1")
	lu.assertEquals(#shilka:getSearchRadars(), 1)
	lu.assertEquals(#shilka:getLaunchers(), 1)
	lu.assertEquals(shilka:getNatoName(), "Shilka")
	lu.assertEquals(shilka:getHARMDetectionChance(), 10)
	lu.assertEquals(shilka:getSearchRadars()[1]:getMaxRangeFindingTarget(), 20000)
	lu.assertEquals(shilka:getLaunchers()[1]:getRange(), 2500)
	lu.assertTrue(shilka.dataBaseSupportedTypesCanFireOnMarch)
	lu.assertEquals(shilka.shellsPerEngagement, 40)

	-- Mixed CH_9K35 + CH_ZSU234 PD group
	buildGroupFromSpecs("CH-RU-MIXED-PD", {
		{ typeName = "CH_9K35", ammo = makeMissileAmmo(4, 5000) },
		{ typeName = "CH_ZSU234", ammo = makeShellAmmo(2000) },
	}, coalition.side.RED)
	local mixedRu = iads:addSAMSite("CH-RU-MIXED-PD")
	lu.assertEquals(#mixedRu:getSearchRadars(), 1)
	lu.assertEquals(#mixedRu:getLaunchers(), 2)
	lu.assertEquals(mixedRu:getHARMDetectionChance(), 10)
	lu.assertTrue(mixedRu.dataBaseSupportedTypesCanFireOnMarch)
	lu.assertEquals(mixedRu.shellsPerEngagement, 40)

	iads:deactivate()
end

-- 9. O(1) mergeContact, cleanAgedTargets sync, and self-healing external mutation guards
function TestWP2BMixedPDAndDB:testO1MergeContactCleanAgedAndExternalResetSafety()
	local iads = SkynetIADS:create("WP2B-O1-CONTACTS")

	local radar1 = { name = "EWR-1" }
	local radar2 = { name = "EWR-2" }

	local function makeContact(unitName, radar, posX)
		local u = makeMockUnit({
			name = unitName,
			typeName = "F-16C_50",
			coalition = coalition.side.BLUE,
			desc = { category = Unit.Category.AIRPLANE, typeName = "F-16C_50" },
			pos = { x = posX or 10000, y = 5000, z = 0 },
		})
		local c = SkynetIADSContact:create({ object = u, type = true, distance = true }, radar)
		c:refresh()
		return c
	end

	-- Merge 50 distinct contacts
	timer._absTime = 1000
	for i = 1, 50 do
		iads:mergeContact(makeContact("TARGET-" .. tostring(i), radar1, 10000 + i * 100))
	end
	lu.assertEquals(#iads:getContacts(), 50)
	lu.assertEquals(iads.contactsIndexedLen, 50)
	lu.assertNotNil(iads.contactsByName["TARGET-25"])

	-- Mark TARGET-10 as HARM and re-merge from radar2: verify O(1) merge, radar union, HARM propagation, and refresh
	local existing10 = iads.contactsByName["TARGET-10"]
	existing10:setHARMState(SkynetIADSContact.HARM)
	local refreshesBefore = existing10.numOfTimesRefreshed
	local incoming10 = makeContact("TARGET-10", radar2, 11000)
	timer._absTime = 1005
	iads:mergeContact(incoming10)
	lu.assertEquals(#iads:getContacts(), 50)
	lu.assertEquals(existing10.numOfTimesRefreshed, refreshesBefore + 1)
	lu.assertEquals(incoming10:getHARMState(), SkynetIADSContact.HARM)
	lu.assertEquals(#existing10:getAbstractRadarElementsDetected(), 2)

	-- Age contacts 1..25 (except TARGET-10 which was refreshed at 1005): advance time past maxTargetAge (32)
	-- Refresh TARGET-26..50 at t=1025 so they remain fresh at t=1040 (age 15 < 32), while 1..9 & 11..25 have age 40 >= 32, and TARGET-10 has age 35 >= 32
	timer._absTime = 1025
	for i = 26, 50 do
		iads:mergeContact(makeContact("TARGET-" .. tostring(i), radar2, 10000 + i * 100))
	end
	timer._absTime = 1040
	iads:cleanAgedTargets()
	lu.assertEquals(#iads:getContacts(), 25)
	lu.assertEquals(iads.contactsIndexedLen, 25)
	lu.assertNil(iads.contactsByName["TARGET-1"])
	lu.assertNil(iads.contactsByName["TARGET-10"])
	lu.assertNotNil(iads.contactsByName["TARGET-26"])
	lu.assertNotNil(iads.contactsByName["TARGET-50"])

	-- Re-merging an evicted contact inserts the new instance cleanly
	local fresh10 = makeContact("TARGET-10", radar1, 12000)
	iads:mergeContact(fresh10)
	lu.assertEquals(#iads:getContacts(), 26)
	lu.assertEquals(iads.contactsByName["TARGET-10"], fresh10)

	-- External reset: iads.contacts = {} must self-heal index instead of merging into stale ghost
	iads.contacts = {}
	local postReset26 = makeContact("TARGET-26", radar1, 15000)
	iads:mergeContact(postReset26)
	lu.assertEquals(#iads:getContacts(), 1)
	lu.assertEquals(iads.contacts[1], postReset26)
	lu.assertEquals(iads.contactsByName["TARGET-26"], postReset26)
	lu.assertNil(iads.contactsByName["TARGET-50"])

	-- External table.insert(iads.contacts, ...) must self-heal index and merge without duplicating
	local external99 = makeContact("TARGET-99", radar1, 20000)
	table.insert(iads.contacts, external99)
	local merged99 = makeContact("TARGET-99", radar2, 20500)
	iads:mergeContact(merged99)
	lu.assertEquals(#iads:getContacts(), 2)
	lu.assertEquals(iads.contactsByName["TARGET-99"], external99)
	lu.assertEquals(#external99:getAbstractRadarElementsDetected(), 2)

	-- External table.remove(iads.contacts, ...) must self-heal index
	table.remove(iads.contacts, 2)
	local reinserted99 = makeContact("TARGET-99", radar1, 21000)
	iads:mergeContact(reinserted99)
	lu.assertEquals(#iads:getContacts(), 2)
	lu.assertEquals(iads.contactsByName["TARGET-99"], reinserted99)

	-- In-place overwrite (iads.contacts[1] = cB): preserves table ref and #contacts
	-- Must neither duplicate BRAVO nor merge ALPHA into removed ghost cA
	iads.contacts = {}
	local cA = makeContact("ALPHA", radar1, 30000)
	local cB = makeContact("BRAVO", radar1, 31000)
	iads:mergeContact(cA)
	local cARefreshesBefore = cA.numOfTimesRefreshed
	iads.contacts[1] = cB
	local cB2 = makeContact("BRAVO", radar2, 31500)
	timer._absTime = 1045
	iads:mergeContact(cB2)
	lu.assertEquals(#iads:getContacts(), 1)
	lu.assertEquals(iads.contacts[1], cB)
	lu.assertEquals(#cB:getAbstractRadarElementsDetected(), 2)
	local cA2 = makeContact("ALPHA", radar2, 30500)
	iads:mergeContact(cA2)
	lu.assertEquals(#iads:getContacts(), 2)
	lu.assertEquals(cA.numOfTimesRefreshed, cARefreshesBefore)
	lu.assertEquals(iads.contactsByName["ALPHA"], cA2)

	-- Lua 5.1 nil hole at slot 1 (iads.contacts[1] = nil): #contacts stays 2
	-- Re-merging H1 must NOT refresh removed ghost h1, and must insert h1New cleanly
	iads.contacts = {}
	local h1 = makeContact("HOLE-1", radar1, 40000)
	local h2 = makeContact("HOLE-2", radar1, 41000)
	iads:mergeContact(h1)
	iads:mergeContact(h2)
	local h1RefreshesBefore = h1.numOfTimesRefreshed
	iads.contacts[1] = nil
	local h1New = makeContact("HOLE-1", radar2, 40500)
	timer._absTime = 1050
	iads:mergeContact(h1New)
	lu.assertEquals(h1.numOfTimesRefreshed, h1RefreshesBefore)
	lu.assertEquals(iads.contactsByName["HOLE-1"], h1New)
	lu.assertEquals(iads.contacts[iads.contactsIndexByName["HOLE-1"]], h1New)

	-- Lua 5.1 nil hole in middle slot (iads.contacts[2] = nil out of 3): head/tail refs unchanged
	-- O(1) slot verification self.contacts[idx] == candidate catches mismatch and rebuilds
	iads.contacts = {}
	local m1 = makeContact("MID-1", radar1, 50000)
	local m2 = makeContact("MID-2", radar1, 51000)
	local m3 = makeContact("MID-3", radar1, 52000)
	iads:mergeContact(m1)
	iads:mergeContact(m2)
	iads:mergeContact(m3)
	local m2RefreshesBefore = m2.numOfTimesRefreshed
	iads.contacts[2] = nil
	local m2New = makeContact("MID-2", radar2, 51500)
	timer._absTime = 1055
	iads:mergeContact(m2New)
	lu.assertEquals(m2.numOfTimesRefreshed, m2RefreshesBefore)
	lu.assertEquals(iads.contactsByName["MID-2"], m2New)
	lu.assertEquals(iads.contacts[iads.contactsIndexByName["MID-2"]], m2New)
	iads:cleanAgedTargets()
	lu.assertEquals(#iads:getContacts(), 3)

	-- Defensive nil-name contact does not raise "table index is nil"
	iads.contacts = {}
	iads:mergeContact(makeContact("KEEP-1", radar1, 60000))
	iads:mergeContact(makeContact("KEEP-2", radar1, 61000))
	local nilNameContact = {
		getName = function() return nil end,
		getAge = function() return 0 end,
		getAbstractRadarElementsDetected = function() return {} end,
		setHARMState = function() end,
		getHARMState = function() return SkynetIADSContact.HARM_UNKNOWN end,
	}
	iads:mergeContact(nilNameContact)
	lu.assertEquals(#iads:getContacts(), 3)
	iads:cleanAgedTargets()
	lu.assertEquals(#iads:getContacts(), 3)

	iads:deactivate()
end

end
