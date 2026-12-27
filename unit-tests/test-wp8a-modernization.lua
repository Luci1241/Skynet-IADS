do

TestWP8AModernization = {}

local function makeMockController(detectedTargets)
	local ctrl = {
		onOff = true,
		options = {},
		knownTargets = {},
		detectedTargets = detectedTargets or {},
	}
	function ctrl:setOnOff(state)
		self.onOff = state
	end
	function ctrl:setOption(id, val)
		self.options[id] = val
	end
	function ctrl:getDetectedTargets(detType)
		return self.detectedTargets
	end
	function ctrl:knowTarget(target)
		table.insert(self.knownTargets, target)
	end
	return ctrl
end

local function makeMockUnit(opts)
	local pos = opts.pos or { x = 0, y = 10, z = 0 }
	local headingRad = opts.headingRad or 0
	local ctrl = opts.controller or makeMockController(opts.detectedTargets)
	local unit = {
		_name = opts.name or "MockUnit",
		_typeName = opts.typeName or "MockType",
		_coalition = opts.coalition or coalition.side.RED,
		_category = opts.objectCategory or Object.Category.UNIT,
		_desc = opts.desc or { category = Unit.Category.GROUND_UNIT, typeName = opts.typeName or "MockType" },
		_sensors = opts.sensors,
		_ammo = opts.ammo,
		_exist = (opts.exist ~= false),
		_active = (opts.active ~= false),
		_emission = true,
		_controller = ctrl,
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
	function unit:getPosition() return self._pos end
	function unit:enableEmission(state) self._emission = state end
	return unit
end

local function makeMockGroup(name, units, opts)
	opts = opts or {}
	local ctrl = opts.controller or makeMockController(opts.detectedTargets)
	local grp = {
		_name = name,
		_units = units,
		_coalition = opts.coalition or coalition.side.RED,
		_exist = (opts.exist ~= false),
		_emission = true,
		_controller = ctrl,
	}
	setmetatable(grp, Group)
	function grp:getName() return self._name end
	function grp:getUnits() return self._units end
	function grp:getCoalition() return self._coalition end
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
					upperHemisphere = { headOn = rangeMeters },
					lowerHemisphere = { headOn = rangeMeters },
				},
			},
		},
	}
end

local function makeMissileAmmo(count, rangeMeters, altMax)
	return {
		{
			count = count,
			desc = {
				category = Weapon.Category.MISSILE,
				rangeMaxAltMin = rangeMeters,
				rangeMaxAltMax = rangeMeters,
				altMax = altMax or 15000,
			},
		},
	}
end

local function makeShellAmmo(count)
	return {
		{
			count = count,
			desc = {
				category = Weapon.Category.SHELL,
			},
		},
	}
end

local function makeMovingContact(opts, detectingRadar)
	-- Heading 0 rad = +X (North in DCS x=North, z=East). Place contact at negative X heading +X toward origin.
	local obj = makeMockUnit({
		name = opts.name or "Contact",
		typeName = opts.typeName or "F-22A",
		objectCategory = opts.objectCategory or Object.Category.UNIT,
		desc = opts.desc,
		pos = opts.pos or { x = -10000, y = 3000, z = 0 },
		headingRad = opts.headingRad or 0,
	})
	local contact = SkynetIADSContact:create({ object = obj, type = true, distance = true }, detectingRadar)
	contact.speed = opts.speedKT or 400
	contact.lastTimeSeen = timer.getAbsTime()
	if opts.altProfile then
		contact.simpleAltitudeProfile = opts.altProfile
	end
	return contact, obj
end

function TestWP8AModernization:setUp()
	DCSMock.reset()
	self.iads = SkynetIADS:create("WP8A-Test")
	-- Deterministic random for HARM detection tests unless overridden
	self._origRandom = math.random
	math.random = function(a, b)
		if a and b then
			return a
		end
		return 0.5
	end
end

function TestWP8AModernization:tearDown()
	if self.iads then
		self.iads:deactivate()
	end
	math.random = self._origRandom
end

-- =========================================================================
-- 1. Bomb vs. Ship Enum Collision (walder#107)
-- =========================================================================
function TestWP8AModernization:testGlideBombsNotFilteredAsShipsAndRealShipsStillFiltered()
	local ewUnit = makeMockUnit({
		name = "EW-1",
		typeName = "1L13 EWR",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(200000),
	})
	DCSMock.registerUnit(ewUnit)

	local torUnit = makeMockUnit({
		name = "TOR-1-1",
		typeName = "CHAP_TorM2",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(25000),
		ammo = makeMissileAmmo(16, 12000, 10000),
	})
	local torGroup = makeMockGroup("SAM-TOR-1", { torUnit })
	DCSMock.registerGroup(torGroup)

	local ew = self.iads:addEarlyWarningRadar("EW-1")
	local tor = self.iads:addSAMSite("SAM-TOR-1")
	self.iads:buildRadarCoverage()
	lu.assertEquals(tor:isActive(), false)

	-- 1) Real SHIP (Unit.Category.SHIP == 3) inside 5 km must NOT wake Tor
	local shipContact = makeMovingContact({
		name = "Ship-1",
		typeName = "CH_Arleigh_Burke_IIA",
		objectCategory = Object.Category.UNIT,
		desc = { category = Unit.Category.SHIP, typeName = "CH_Arleigh_Burke_IIA" },
		pos = { x = -5000, y = 0, z = 0 },
		speedKT = 25,
	}, ew)
	function ew:getDetectedTargets() return { shipContact } end
	self.iads:evaluateContacts()
	lu.assertEquals(tor:isActive(), false)

	-- 2) Stock GBU-39 (Object.Category.WEAPON, Weapon.Category.BOMB == 3) inside 8 km MUST wake Tor
	self.iads.contacts = {}
	local gbu39Contact = makeMovingContact({
		name = "GBU39-1",
		typeName = "GBU_39",
		objectCategory = Object.Category.WEAPON,
		desc = { category = Weapon.Category.BOMB, guidance = Weapon.GuidanceType.INS, typeName = "GBU_39" },
		pos = { x = -8000, y = 2000, z = 0 },
		speedKT = 350,
	}, ew)
	function ew:getDetectedTargets() return { gbu39Contact } end
	self.iads:evaluateContacts()
	lu.assertEquals(tor:isActive(), true)

	-- 3) PoBit F16V_GBU53 (Object.Category.WEAPON, Weapon.Category.BOMB == 3) MUST also wake Tor
	tor:goDark()
	self.iads.contacts = {}
	local gbu53Contact = makeMovingContact({
		name = "GBU53-1",
		typeName = "F16V_GBU53",
		objectCategory = Object.Category.WEAPON,
		desc = { category = Weapon.Category.BOMB, guidance = Weapon.GuidanceType.INS, typeName = "F16V_GBU53" },
		pos = { x = -8000, y = 2000, z = 0 },
		speedKT = 350,
	}, ew)
	function ew:getDetectedTargets() return { gbu53Contact } end
	self.iads:evaluateContacts()
	lu.assertEquals(tor:isActive(), true)
end

-- =========================================================================
-- 2. groundSpeed == 0 Loop-Abort Bug Fix
-- =========================================================================
function TestWP8AModernization:testGroundSpeedZeroDoesNotAbortSubsequentHARM()
	local ewUnit = makeMockUnit({
		name = "EW-GS0",
		typeName = "1L13 EWR",
		sensors = makeRadarSensor(200000),
	})
	DCSMock.registerUnit(ewUnit)
	local ew = self.iads:addEarlyWarningRadar("EW-GS0")
	ew:setHARMDetectionChance(100)

	local hoveringHelo = makeMovingContact({
		name = "Helo-Hover",
		typeName = "AH-64D_BLK_II",
		objectCategory = Object.Category.UNIT,
		desc = { category = Unit.Category.HELICOPTER, typeName = "AH-64D_BLK_II" },
		speedKT = 0,
	}, ew)

	local harm = makeMovingContact({
		name = "HARM-1",
		typeName = "AGM_88",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			missileCategory = Weapon.MissileCategory.OTHER,
			guidance = Weapon.GuidanceType.RADAR_PASSIVE,
			typeName = "AGM_88",
		},
		pos = { x = -15000, y = 5000, z = 0 },
		speedKT = 1200,
	}, ew)

	local informed = false
	function self.iads.harmDetection:informRadarsOfHARM(c)
		if c == harm then
			informed = true
		end
	end

	self.iads.harmDetection:setContacts({ hoveringHelo, harm })
	self.iads.harmDetection:evaluateContacts()

	lu.assertEquals(harm:isIdentifiedAsHARM(), true)
	lu.assertEquals(informed, true)
end

-- =========================================================================
-- 3. No False HARM Shutdowns for Supercruising F-22A / F-15EX or MALD Decoys
-- =========================================================================
function TestWP8AModernization:testSupercruisingF22AndMALDDoNotTriggerHARMShutdown()
	local ewUnit = makeMockUnit({
		name = "EW-SEEKER",
		typeName = "1L13 EWR",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(200000),
	})
	DCSMock.registerUnit(ewUnit)

	local srUnit = makeMockUnit({
		name = "SA6-SR",
		typeName = "Kub 1S91 str",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(70000),
	})
	local lnUnit = makeMockUnit({
		name = "SA6-LN",
		typeName = "Kub 2P25 ln",
		pos = { x = 20, y = 10, z = 0 },
		ammo = makeMissileAmmo(3, 25000, 14000),
	})
	local sa6Group = makeMockGroup("SAM-SA6", { srUnit, lnUnit })
	DCSMock.registerGroup(sa6Group)

	local ew = self.iads:addEarlyWarningRadar("EW-SEEKER")
	ew:setHARMDetectionChance(100)
	local sa6 = self.iads:addSAMSite("SAM-SA6")
	sa6:setHARMDetectionChance(100)
	self.iads:buildRadarCoverage()

	-- Supercruising F-22A at 950 kt inside 18 km (within 25 km SA-6 kill zone)
	local f22 = makeMovingContact({
		name = "Raptor-1",
		typeName = "F-22A",
		objectCategory = Object.Category.UNIT,
		desc = { category = Unit.Category.AIRPLANE, typeName = "F-22A" },
		pos = { x = -18000, y = 10000, z = 0 },
		speedKT = 950,
		altProfile = { SkynetIADSContact.CLIMB },
	}, ew)
	function ew:getDetectedTargets() return { f22 } end
	self.iads:evaluateContacts()
	lu.assertEquals(f22:isIdentifiedAsHARM(), false)
	lu.assertEquals(sa6:isActive(), true)
	lu.assertEquals(sa6:isDefendingHARM(), false)

	-- ADM-160B MALD (spoofed onto ADM_141A, INS guidance): baits dark SAM live, NEVER triggers HARM shutdown
	sa6:goDark()
	self.iads.contacts = {}
	local mald = makeMovingContact({
		name = "MALD-1",
		typeName = "ADM_141A",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			missileCategory = Weapon.MissileCategory.OTHER,
			guidance = Weapon.GuidanceType.INS,
			typeName = "ADM_141A",
			displayName = "ADM-160B MALD",
		},
		pos = { x = -18000, y = 6000, z = 0 },
		speedKT = 900,
	}, ew)
	function ew:getDetectedTargets() return { mald } end
	self.iads:evaluateContacts()
	lu.assertEquals(mald:isDecoy(), true)
	lu.assertEquals(mald:isIdentifiedAsHARM(), false)
	lu.assertEquals(sa6:isActive(), true)
	lu.assertEquals(sa6:isDefendingHARM(), false)
end

-- =========================================================================
-- 4. Passive ARMs & Hypersonic MAKO_A2G_C TTI Lookahead (Radar-Gated)
-- =========================================================================
function TestWP8AModernization:testPassiveARMAndHypersonicMakoTTILookahead()
	local ewUnit = makeMockUnit({
		name = "EW-MAKO",
		typeName = "1L13 EWR",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(250000),
	})
	DCSMock.registerUnit(ewUnit)

	local srUnit = makeMockUnit({
		name = "SA2-SR",
		typeName = "p-19 s-125 sr",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(70000),
	})
	local trUnit = makeMockUnit({
		name = "SA2-TR",
		typeName = "SNR_75V",
		pos = { x = 10, y = 10, z = 0 },
		sensors = makeRadarSensor(70000),
	})
	local lnUnit = makeMockUnit({
		name = "SA2-LN",
		typeName = "S_75M_Volhov",
		pos = { x = 20, y = 10, z = 0 },
		ammo = makeMissileAmmo(6, 40000, 25000),
	})
	local sa2Group = makeMockGroup("SAM-SA2", { srUnit, trUnit, lnUnit })
	DCSMock.registerGroup(sa2Group)

	local ew = self.iads:addEarlyWarningRadar("EW-MAKO")
	ew:setHARMDetectionChance(100)
	local sa2 = self.iads:addSAMSite("SAM-SA2")
	sa2:setHARMDetectionChance(100)
	self.iads:buildRadarCoverage()
	sa2:goLive()

	-- Verify TTI-based lookahead math
	lu.assertEquals(sa2:getHARMLookaheadNM(600), 20)
	lu.assertTrue(sa2:getHARMLookaheadNM(1944) > 40 and sa2:getHARMLookaheadNM(1944) < 41)
	lu.assertEquals(sa2:getHARMLookaheadNM(4000), 65) -- clamped to HARM_LOOKAHEAD_MAX_NM

	-- MAKO_A2G_C at 35 NM (~64,820 m) flying Mach 5 (1944 kt) straight at SA-2
	-- Old flat 20 NM lookahead would miss it; TTI lookahead (~40.5 NM) MUST trigger shutdown!
	local mako = makeMovingContact({
		name = "MAKO-1",
		typeName = "MAKO_A2G_C",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			missileCategory = Weapon.MissileCategory.AAM, -- matches MAKO_A2G_C.lua CAT_AIR_TO_AIR
			guidance = Weapon.GuidanceType.RADAR_PASSIVE, -- Head_Type = 3
			typeName = "MAKO_A2G_C",
		},
		pos = { x = -64820, y = 15000, z = 0 },
		headingRad = 0,
		speedKT = 1944,
	}, ew)

	-- Verify radar detection chance gate: if chance == 0, Skynet does NOT cheat
	ew:setHARMDetectionChance(0)
	sa2:setHARMDetectionChance(0)
	self.iads.harmDetection:setContacts({ mako })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(mako:isIdentifiedAsHARM(), false)
	lu.assertEquals(sa2:isDefendingHARM(), false)

	-- Now allow radar detection (new radar / fresh contact with 100% chance)
	ew:setHARMDetectionChance(100)
	local mako2 = makeMovingContact({
		name = "MAKO-2",
		typeName = "MAKO_A2G_C",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			missileCategory = Weapon.MissileCategory.AAM,
			guidance = Weapon.GuidanceType.RADAR_PASSIVE,
			typeName = "MAKO_A2G_C",
		},
		pos = { x = -64820, y = 15000, z = 0 },
		headingRad = 0,
		speedKT = 1944,
	}, ew)
	self.iads.harmDetection:setContacts({ mako2 })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(mako2:isIdentifiedAsHARM(), true)
	lu.assertEquals(sa2:isDefendingHARM(), true)
	lu.assertEquals(sa2:isActive(), false)

	-- Slow/lofted AGM-88C at 650 kt (below old 800 kt threshold) STILL identified via RADAR_PASSIVE
	local slowHarm = makeMovingContact({
		name = "HARM-Slow",
		typeName = "AGM_88",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			guidance = Weapon.GuidanceType.RADAR_PASSIVE,
			typeName = "AGM_88",
		},
		pos = { x = -20000, y = 8000, z = 0 },
		headingRad = 0,
		speedKT = 650,
	}, ew)
	lu.assertEquals(self.iads.harmDetection:isPassiveARM(slowHarm), true)
end

-- =========================================================================
-- 5. Non-Passive PGMs, Range-Gated PD Wake (walder#56), & goLive() PD Hold
-- =========================================================================
function TestWP8AModernization:testNonPassivePGMWakesPDAtRangeGatedEnvelopeNotParentShutdown()
	local ewUnit = makeMockUnit({
		name = "EW-PD",
		typeName = "1L13 EWR",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(250000),
	})
	DCSMock.registerUnit(ewUnit)

	local s400SR = makeMockUnit({
		name = "S400-SR",
		typeName = "S-400 91N6E sr",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(300000),
	})
	local s400TR = makeMockUnit({
		name = "S400-TR",
		typeName = "S-400 92N6E tr",
		pos = { x = 20, y = 10, z = 0 },
		sensors = makeRadarSensor(250000),
	})
	local s400LN = makeMockUnit({
		name = "S400-LN",
		typeName = "S-400 51P6A ln",
		pos = { x = 40, y = 10, z = 0 },
		ammo = makeMissileAmmo(4, 200000, 30000),
	})
	local s400Group = makeMockGroup("SAM-S400", { s400SR, s400TR, s400LN })
	DCSMock.registerGroup(s400Group)

	local torUnit = makeMockUnit({
		name = "PD-TOR-1",
		typeName = "CHAP_TorM2",
		pos = { x = 100, y = 10, z = 0 },
		sensors = makeRadarSensor(25000),
		ammo = makeMissileAmmo(16, 12000, 10000),
	})
	local torGroup = makeMockGroup("PD-TOR", { torUnit })
	DCSMock.registerGroup(torGroup)

	local ew = self.iads:addEarlyWarningRadar("EW-PD")
	ew:setHARMDetectionChance(100)
	local s400 = self.iads:addSAMSite("SAM-S400")
	local torPD = self.iads:addSAMSite("PD-TOR")
	s400:addPointDefence(torPD)
	self.iads:buildRadarCoverage()
	s400:goLive()
	lu.assertEquals(torPD:getActAsEW(), false)
	lu.assertEquals(torPD:isActive(), false)

	-- Tor-M2 range = 12,000 m -> 1.4x wake range = 16,800 m.
	-- Step A: GBU-53/B gliding at 350 kt, 20 NM (37,040 m) away -> PD MUST stay asleep (walder#56)
	local sdbFar, sdbFarObj = makeMovingContact({
		name = "GBU53-Far",
		typeName = "F16V_GBU53",
		objectCategory = Object.Category.WEAPON,
		desc = { category = Weapon.Category.BOMB, guidance = Weapon.GuidanceType.INS, typeName = "F16V_GBU53" },
		pos = { x = -37040, y = 8000, z = 0 },
		headingRad = 0,
		speedKT = 350,
	}, ew)
	self.iads.harmDetection:setContacts({ sdbFar })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(s400:isDefendingHARM(), false)
	lu.assertEquals(s400:isActive(), true)
	lu.assertEquals(torPD:getActAsEW(), false)

	-- Step B: GBU-53/B closes to 15,000 m (inside 16,800 m wake range) -> PD wakes, parent does NOT shut down
	sdbFarObj._pos.p.x = -15000
	sdbFar.position = sdbFarObj:getPosition()
	self.iads.harmDetection:setContacts({ sdbFar })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(s400:isDefendingHARM(), false)
	lu.assertEquals(s400:isActive(), true)
	lu.assertEquals(torPD:getActAsEW(), true)
	lu.assertEquals(torPD:isActive(), true)

	-- Step C: Parent cycles dark then calls goLive() while GBU-53/B is still closing -> MUST NOT put PD back to sleep!
	s400.aiState = false
	s400:goLive()
	lu.assertEquals(s400:isActive(), true)
	lu.assertEquals(torPD:getActAsEW(), true)
	lu.assertEquals(torPD:isActive(), true)

	-- Step D: GBU-53/B is intercepted (isExist() == false) -> next cycle puts PD back to dark!
	sdbFarObj._exist = false
	self.iads.harmDetection:setContacts({})
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(torPD:getActAsEW(), false)

	-- Step E: Non-passive AGM-154A JSOW (Weapon.Category.MISSILE, INS) wakes PD at 15 km without shutting parent down
	local jsow = makeMovingContact({
		name = "JSOW-1",
		typeName = "AGM_154A",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			missileCategory = Weapon.MissileCategory.CRUISE,
			guidance = Weapon.GuidanceType.INS,
			typeName = "AGM_154A",
		},
		pos = { x = -15000, y = 4000, z = 0 },
		headingRad = 0,
		speedKT = 400,
	}, ew)
	self.iads.harmDetection:setContacts({ jsow })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(s400:isDefendingHARM(), false)
	lu.assertEquals(torPD:getActAsEW(), true)
end

function TestWP8AModernization:testRangeGatedPDWakeForHARMAndAAMIgnoredByPD()
	local ewUnit = makeMockUnit({
		name = "EW-HARM-PD",
		typeName = "1L13 EWR",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(250000),
	})
	DCSMock.registerUnit(ewUnit)

	local s400SR = makeMockUnit({ name = "S400H-SR", typeName = "S-400 91N6E sr", pos = { x = 0, y = 10, z = 0 }, sensors = makeRadarSensor(300000) })
	local s400TR = makeMockUnit({ name = "S400H-TR", typeName = "S-400 92N6E tr", pos = { x = 20, y = 10, z = 0 }, sensors = makeRadarSensor(250000) })
	local s400LN = makeMockUnit({ name = "S400H-LN", typeName = "S-400 51P6A ln", pos = { x = 40, y = 10, z = 0 }, ammo = makeMissileAmmo(4, 200000, 30000) })
	DCSMock.registerGroup(makeMockGroup("SAM-S400H", { s400SR, s400TR, s400LN }))

	local torUnit = makeMockUnit({
		name = "PD-TORH-1",
		typeName = "CHAP_TorM2",
		pos = { x = 100, y = 10, z = 0 },
		sensors = makeRadarSensor(25000),
		ammo = makeMissileAmmo(16, 12000, 10000),
	})
	DCSMock.registerGroup(makeMockGroup("PD-TORH", { torUnit }))

	local ew = self.iads:addEarlyWarningRadar("EW-HARM-PD")
	ew:setHARMDetectionChance(100)
	local s400 = self.iads:addSAMSite("SAM-S400H")
	s400:setCanEngageHARM(false) -- rely on Tor PD
	local torPD = self.iads:addSAMSite("PD-TORH")
	s400:addPointDefence(torPD)
	self.iads:buildRadarCoverage()
	s400:goLive()

	-- 1) Active-radar AAM (AIM-120D) at 10 km: MUST NOT trigger HARM shutdown OR wake ground PD
	local aim120 = makeMovingContact({
		name = "AIM120D-1",
		typeName = "AIM_120D",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			missileCategory = Weapon.MissileCategory.AAM,
			guidance = Weapon.GuidanceType.RADAR_ACTIVE,
			typeName = "AIM_120D",
		},
		pos = { x = -10000, y = 8000, z = 0 },
		headingRad = 0,
		speedKT = 2000,
	}, ew)
	self.iads.harmDetection:setContacts({ aim120 })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(aim120:isIdentifiedAsHARM(), false)
	lu.assertEquals(s400:isDefendingHARM(), false)
	lu.assertEquals(torPD:getActAsEW(), false)

	-- 2) AGM-88C at 19 NM (35,188 m, 1150 kt -> Tor wake range ~17,916 m):
	-- S-400 tracks HARM and stays live under PD coverage, while Tor stays CONCEALED (NOT woken 20 NM early!)
	local harm, harmObj = makeMovingContact({
		name = "HARM-RG",
		typeName = "AGM_88",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			missileCategory = Weapon.MissileCategory.OTHER,
			guidance = Weapon.GuidanceType.RADAR_PASSIVE,
			typeName = "AGM_88",
		},
		pos = { x = -35188, y = 9000, z = 0 },
		headingRad = 0,
		speedKT = 1150,
	}, ew)
	self.iads.harmDetection:setContacts({ harm })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(harm:isIdentifiedAsHARM(), true)
	lu.assertEquals(s400:isDefendingHARM(), false)
	lu.assertEquals(s400:isActive(), true)
	lu.assertEquals(torPD:getActAsEW(), false)

	-- 3) AGM-88C closes to 16,000 m (inside Tor ~17.9 km wake range) -> Tor snaps LIVE!
	harmObj._pos.p.x = -16000
	harm.position = harmObj:getPosition()
	self.iads.harmDetection:setContacts({ harm })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(s400:isActive(), true)
	lu.assertEquals(torPD:getActAsEW(), true)
end

-- =========================================================================
-- 6. C-RAM Shell Accounting & arm_capacity Saturation
-- =========================================================================
function TestWP8AModernization:testCRAMShellAmmoAndARMCapacity()
	local srUnit = makeMockUnit({
		name = "PAT-SR",
		typeName = "Patriot str",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(160000),
	})
	local lnUnit = makeMockUnit({
		name = "PAT-LN",
		typeName = "Patriot ln",
		pos = { x = 20, y = 10, z = 0 },
		ammo = makeMissileAmmo(4, 100000, 25000),
	})
	local patGroup = makeMockGroup("SAM-PAT", { srUnit, lnUnit })
	DCSMock.registerGroup(patGroup)

	-- Phalanx C-RAM: 0 missiles, 1500 shells, arm_capacity = 2, can_engage_harm = true
	local phalanxUnit = makeMockUnit({
		name = "CRAM-1",
		typeName = "HEMTT_C-RAM_Phalanx",
		pos = { x = 50, y = 10, z = 0 },
		sensors = makeRadarSensor(10000),
		ammo = makeShellAmmo(1500),
	})
	local phalanxGroup = makeMockGroup("PD-PHALANX", { phalanxUnit })
	DCSMock.registerGroup(phalanxGroup)

	local pat = self.iads:addSAMSite("SAM-PAT")
	pat:setCanEngageHARM(false) -- force reliance on PD
	local phalanx = self.iads:addSAMSite("PD-PHALANX")
	pat:addPointDefence(phalanx)

	lu.assertEquals(phalanx:getCanEngageHARM(), true)
	lu.assertEquals(phalanx:getARMCapacityPerLauncher(), 2)
	lu.assertEquals(phalanx:getLaunchers()[1]:getRange(), 2000)

	-- 2 inbound HARMs: Phalanx has 1500 shells (50 engagements) and arm_capacity 2 -> parent ignores HARM shutdown!
	local h1 = makeMovingContact({ name = "H1", typeName = "AGM_88", objectCategory = Object.Category.WEAPON, desc = { category = Weapon.Category.MISSILE, guidance = Weapon.GuidanceType.RADAR_PASSIVE } })
	local h2 = makeMovingContact({ name = "H2", typeName = "AGM_88", objectCategory = Object.Category.WEAPON, desc = { category = Weapon.Category.MISSILE, guidance = Weapon.GuidanceType.RADAR_PASSIVE } })
	pat:addObjectIdentifiedAsHARM(h1)
	pat:addObjectIdentifiedAsHARM(h2)
	lu.assertEquals(pat:pointDefencesHaveRemainingAmmo(2), true)
	lu.assertEquals(pat:pointDefencesHaveEnoughLaunchers(2), true)
	lu.assertEquals(pat:shallIgnoreHARMShutdown(), true)

	-- 3 inbound HARMs: exceeds Phalanx arm_capacity (2) -> parent must shut down
	local h3 = makeMovingContact({ name = "H3", typeName = "AGM_88", objectCategory = Object.Category.WEAPON, desc = { category = Weapon.Category.MISSILE, guidance = Weapon.GuidanceType.RADAR_PASSIVE } })
	pat:addObjectIdentifiedAsHARM(h3)
	lu.assertEquals(pat:pointDefencesHaveEnoughLaunchers(3), false)
	lu.assertEquals(pat:shallIgnoreHARMShutdown(), false)

	-- Deplete Phalanx shells (fires S_EVENT_SHOOTING_END for C-RAM gun burst) -> 0 engagements -> parent cannot rely on PD even for 1 HARM
	phalanxUnit._ammo = nil
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOOTING_END, initiator = phalanxUnit })
	pat.objectsIdentifiedAsHarms = { h1 }
	lu.assertEquals(pat:pointDefencesHaveRemainingAmmo(1), false)
	lu.assertEquals(pat:shallIgnoreHARMShutdown(), false)

	-- Single CHAP_TorM2 (arm_capacity = 4) handles 3 inbound HARMs despite being only 1 vehicle!
	local torUnit = makeMockUnit({
		name = "TOR-CAP",
		typeName = "CHAP_TorM2",
		pos = { x = 60, y = 10, z = 0 },
		sensors = makeRadarSensor(25000),
		ammo = makeMissileAmmo(16, 12000, 10000),
	})
	local torGroup = makeMockGroup("PD-TOR-CAP", { torUnit })
	DCSMock.registerGroup(torGroup)
	local torPD = self.iads:addSAMSite("PD-TOR-CAP")
	pat.pointDefences = {}
	pat:addPointDefence(torPD)
	pat.objectsIdentifiedAsHarms = { h1, h2, h3 }
	lu.assertEquals(torPD:getTotalARMCapacity(), 4)
	lu.assertEquals(pat:pointDefencesHaveEnoughLaunchers(3), true)
	lu.assertEquals(pat:shallIgnoreHARMShutdown(), true)

	-- Destroyed PD launcher no longer contributes to arm_capacity
	torUnit._exist = false
	lu.assertEquals(torPD:getTotalARMCapacity(), 0)
	lu.assertEquals(pat:pointDefencesHaveEnoughLaunchers(1), false)

	-- Legacy unit without explicit arm_capacity defaults to 1 per launcher
	local osaUnit = makeMockUnit({
		name = "OSA-1",
		typeName = "Osa 9A33 ln",
		sensors = makeRadarSensor(30000),
		ammo = makeMissileAmmo(6, 10000, 5000),
	})
	DCSMock.registerGroup(makeMockGroup("SAM-OSA", { osaUnit }))
	local osa = self.iads:addSAMSite("SAM-OSA")
	lu.assertEquals(osa:getARMCapacityPerLauncher(), 1)
	lu.assertEquals(osa:getTotalARMCapacity(), 1)
end

-- Regression tests for Stage 1 Adversarial Review findings:
-- (1) Mixed/dry/unpowered PDs must not inflate HARM capacity/ammo in shallIgnoreHARMShutdown()
-- (2) Transiting cruise missile flying past a frontline PD must release PD back to dark once out of wake envelope
function TestWP8AModernization:testMixedDryUnpoweredPDsAndTransitingCruiseMissileRelease()
	local ewUnit = makeMockUnit({
		name = "EW-S1",
		typeName = "1L13 EWR",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(250000),
	})
	DCSMock.registerUnit(ewUnit)

	local s400SR = makeMockUnit({ name = "S400S1-SR", typeName = "S-400 91N6E sr", pos = { x = 0, y = 10, z = 0 }, sensors = makeRadarSensor(300000) })
	local s400TR = makeMockUnit({ name = "S400S1-TR", typeName = "S-400 92N6E tr", pos = { x = 20, y = 10, z = 0 }, sensors = makeRadarSensor(250000) })
	local s400LN = makeMockUnit({ name = "S400S1-LN", typeName = "S-400 51P6A ln", pos = { x = 40, y = 10, z = 0 }, ammo = makeMissileAmmo(4, 200000, 30000) })
	DCSMock.registerGroup(makeMockGroup("SAM-S400S1", { s400SR, s400TR, s400LN }))

	-- Dry Tor-M2 (0 missiles, alive hull, can_engage_harm = true) + full Shilka (2000 shells, can_engage_harm = false)
	local dryTorUnit = makeMockUnit({
		name = "TOR-DRY-1",
		typeName = "CHAP_TorM2",
		pos = { x = 50, y = 10, z = 0 },
		sensors = makeRadarSensor(25000),
		ammo = nil,
	})
	DCSMock.registerGroup(makeMockGroup("PD-TOR-DRY", { dryTorUnit }))

	local shilkaUnit = makeMockUnit({
		name = "SHILKA-1",
		typeName = "ZSU-23-4 Shilka",
		pos = { x = 60, y = 10, z = 0 },
		sensors = makeRadarSensor(10000),
		ammo = makeShellAmmo(2000),
	})
	DCSMock.registerGroup(makeMockGroup("PD-SHILKA", { shilkaUnit }))

	local ew = self.iads:addEarlyWarningRadar("EW-S1")
	local s400 = self.iads:addSAMSite("SAM-S400S1")
	s400:setCanEngageHARM(false)
	local dryTor = self.iads:addSAMSite("PD-TOR-DRY")
	local shilka = self.iads:addSAMSite("PD-SHILKA")
	s400:addPointDefence(dryTor)
	s400:addPointDefence(shilka)

	local h1 = makeMovingContact({ name = "H-S1-1", typeName = "AGM_88", objectCategory = Object.Category.WEAPON, desc = { category = Weapon.Category.MISSILE, guidance = Weapon.GuidanceType.RADAR_PASSIVE } })
	s400:addObjectIdentifiedAsHARM(h1)

	-- Shilka (can_engage_harm = false) must NOT supply HARM ammo, and dry Tor must contribute 0 capacity!
	lu.assertEquals(s400:pointDefencesHaveRemainingAmmo(1), false)
	lu.assertEquals(s400:pointDefencesHaveEnoughLaunchers(1), false)
	lu.assertEquals(s400:shallIgnoreHARMShutdown(), false)

	-- Add a wet Tor-M2 with 6 missiles (arm_capacity = 4) alongside the dry Tor-M2:
	-- Total HARM capacity MUST be 4 (NOT 4 + 4 = 8!)
	local wetTorUnit = makeMockUnit({
		name = "TOR-WET-1",
		typeName = "CHAP_TorM2",
		pos = { x = 70, y = 10, z = 0 },
		sensors = makeRadarSensor(25000),
		ammo = makeMissileAmmo(6, 12000, 10000),
	})
	DCSMock.registerGroup(makeMockGroup("PD-TOR-WET", { wetTorUnit }))
	local wetTor = self.iads:addSAMSite("PD-TOR-WET")
	s400:addPointDefence(wetTor)

	lu.assertEquals(s400:pointDefencesHaveRemainingAmmo(6), true)
	lu.assertEquals(s400:pointDefencesHaveEnoughLaunchers(4), true)
	lu.assertEquals(s400:pointDefencesHaveEnoughLaunchers(5), false)

	-- Unpowered PD must NOT count toward ammo or launchers
	local deadPower = makeMockUnit({ name = "PWR-DEAD", typeName = "Generator", exist = false })
	wetTor:addPowerSource(deadPower)
	lu.assertEquals(s400:pointDefencesHaveRemainingAmmo(1), false)
	lu.assertEquals(s400:pointDefencesHaveEnoughLaunchers(1), false)

	-- Restore power for cruise-missile transit test
	wetTor.powerSources = {}
	s400.objectsIdentifiedAsHarms = {}
	self.iads:buildRadarCoverage()
	s400:goLive()

	-- Transiting JASSM enters within 15 km -> wakes wetTor; then flies past to 30 km (still tracked by EWR, age = 0!)
	local jassm, jassmObj = makeMovingContact({
		name = "JASSM-Transit",
		typeName = "AGM_158B",
		objectCategory = Object.Category.WEAPON,
		desc = {
			category = Weapon.Category.MISSILE,
			missileCategory = Weapon.MissileCategory.CRUISE,
			guidance = Weapon.GuidanceType.INS,
			typeName = "AGM_158B",
		},
		pos = { x = -15000, y = 500, z = 0 },
		headingRad = 0,
		speedKT = 480,
	}, ew)
	self.iads.harmDetection:setContacts({ jassm })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(wetTor:getActAsEW(), true)

	-- JASSM continues 30 km past the site while EWR keeps refreshing it (age == 0, isExist == true)
	jassmObj._pos.p.x = 30000
	jassm.position = jassmObj:getPosition()
	jassm.lastTimeSeen = timer.getAbsTime()
	self.iads.harmDetection:setContacts({ jassm })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(s400:getNumberOfObjectsIdentifiedAsIncomingMunitions(), 0)
	lu.assertEquals(wetTor:getActAsEW(), false)
end

-- =========================================================================
-- 7. Multi-Radar Warship math.max() Fix
-- =========================================================================
function TestWP8AModernization:testMultiRadarWarshipKeepsMaxRange()
	local ddg = makeMockUnit({
		name = "DDG-Burke",
		typeName = "CH_Arleigh_Burke_IIA",
		desc = { category = Unit.Category.SHIP, typeName = "CH_Arleigh_Burke_IIA" },
		pos = { x = 0, y = 0, z = 0 },
		sensors = {
			[0] = {
				{ type = Unit.SensorType.OPTIC },
			},
			[1] = {
				{
					type = Unit.SensorType.RADAR,
					detectionDistanceAir = {
						upperHemisphere = { headOn = 450000 },
						lowerHemisphere = { headOn = 325000 },
					},
				},
				{
					type = Unit.SensorType.RADAR,
					detectionDistanceAir = {
						upperHemisphere = { headOn = 650000 },
						lowerHemisphere = { headOn = 400000 },
					},
				},
				-- Shorter surface radar iterated LAST must NOT overwrite 650 km air-search radar!
				{
					type = Unit.SensorType.RADAR,
					detectionDistanceAir = {
						upperHemisphere = { headOn = 40000 },
						lowerHemisphere = { headOn = 35000 },
					},
				},
			},
		},
	})
	DCSMock.registerUnit(ddg)
	local shipEW = self.iads:addEarlyWarningRadar("DDG-Burke")
	lu.assertEquals(shipEW:getSearchRadars()[1]:getMaxRangeFindingTarget(), 650000)
end

-- =========================================================================
-- 8. HDS EWR fallback_range, Stock Big Bird / IRIS-T, Gun-Only & Launcher-Only DB Audit
-- =========================================================================
function TestWP8AModernization:testHDSEWRFallbackRangesAndChildAdoption()
	local expectedEWRs = {
		["EWR 1L119 Nebo-SVU"] = 400000,
		["EWR 55G6U NEBO-U"] = 500000,
		["EWR P-37 BAR LOCK"] = 350000,
		["EWR Generic radar tower"] = 350000,
	}
	local idx = 0
	for typeName, expectedRange in pairs(expectedEWRs) do
		idx = idx + 1
		local unitName = "HDS-EWR-" .. idx
		local u = makeMockUnit({
			name = unitName,
			typeName = typeName,
			pos = { x = 0, y = 10, z = 0 },
			sensors = nil, -- HDS EWRs return nil from getSensors() in DCS!
			ammo = nil,
		})
		DCSMock.registerUnit(u)
		local ew = self.iads:addEarlyWarningRadar(unitName)
		lu.assertEquals(#ew:getSearchRadars(), 1)
		lu.assertEquals(ew:getSearchRadars()[1]:getMaxRangeFindingTarget(), expectedRange)
		lu.assertEquals(ew:getSearchRadars()[1]:isRadarWorking(), true)
	end

	-- Verify HDS EWR adopts a child SAM 150 km away
	local torUnit = makeMockUnit({
		name = "DISTANT-TOR-1",
		typeName = "CHAP_TorM2",
		pos = { x = 150000, y = 10, z = 0 },
		sensors = makeRadarSensor(25000),
		ammo = makeMissileAmmo(16, 12000, 10000),
	})
	DCSMock.registerGroup(makeMockGroup("DISTANT-TOR", { torUnit }))
	local sam = self.iads:addSAMSite("DISTANT-TOR")
	self.iads:buildRadarCoverage()
	lu.assertTrue(#sam:getParentRadars() >= 4)
end

function TestWP8AModernization:testStockBigBirdIRISTGunOnlyAndLauncherOnlyUnits()
	-- 1) Stock S-300PS 64H6E sr (Big Bird) reporting 60 km Clam Shell sensor -> lifted to 160 km
	local bbUnit = makeMockUnit({
		name = "BB-SR",
		typeName = "S-300PS 64H6E sr",
		sensors = makeRadarSensor(60000),
	})
	local bbTR = makeMockUnit({ name = "BB-TR", typeName = "S-300PS 40B6M tr", sensors = makeRadarSensor(120000) })
	local bbLN = makeMockUnit({ name = "BB-LN", typeName = "S-300PS 5P85C ln", ammo = makeMissileAmmo(4, 75000, 27000) })
	DCSMock.registerGroup(makeMockGroup("SAM-S300-BB", { bbUnit, bbTR, bbLN }))
	local s300 = self.iads:addSAMSite("SAM-S300-BB")
	lu.assertEquals(s300:getSearchRadars()[1]:getMaxRangeFindingTarget(), 160000)

	-- 2) Native CHAP_IRISTSLM_STR reporting 120 km -> lifted to 250 km
	local irSTR = makeMockUnit({ name = "IR-STR", typeName = "CHAP_IRISTSLM_STR", sensors = makeRadarSensor(120000) })
	local irLN = makeMockUnit({ name = "IR-LN", typeName = "CHAP_IRISTSLM_LN", ammo = makeMissileAmmo(8, 40000, 20000) })
	DCSMock.registerGroup(makeMockGroup("SAM-IRIST", { irSTR, irLN }))
	local irist = self.iads:addSAMSite("SAM-IRIST")
	lu.assertEquals(irist:getSearchRadars()[1]:getMaxRangeFindingTarget(), 250000)

	-- 3) Gun-only CH_Skyshield_Gun + CH_Skyshield_FCU (#901 AAA radar check)
	local fcu = makeMockUnit({ name = "SKY-FCU", typeName = "CH_Skyshield_FCU", sensors = makeRadarSensor(20000) })
	local gun = makeMockUnit({ name = "SKY-GUN", typeName = "CH_Skyshield_Gun", sensors = { [0] = { { type = Unit.SensorType.OPTIC } } }, ammo = makeShellAmmo(2520) })
	DCSMock.registerGroup(makeMockGroup("SAM-SKYSHIELD", { fcu, gun }))
	local skyshield = self.iads:addSAMSite("SAM-SKYSHIELD")
	lu.assertNotEquals(skyshield:getNatoName(), "UNKNOWN")
	lu.assertEquals(skyshield:getLaunchers()[1]:getRange(), 3500)
	lu.assertEquals(skyshield:getSearchRadars()[1]:getMaxRangeFindingTarget(), 20000)

	-- 4) Gun-only CH_2S38 (OPTIC only, no radar sensor!)
	local u2s38 = makeMockUnit({
		name = "U-2S38",
		typeName = "CH_2S38",
		sensors = { [0] = { { type = Unit.SensorType.OPTIC } } },
		ammo = makeShellAmmo(148),
	})
	DCSMock.registerGroup(makeMockGroup("SAM-2S38", { u2s38 }))
	local s2s38 = self.iads:addSAMSite("SAM-2S38")
	lu.assertNotEquals(s2s38:getNatoName(), "UNKNOWN")
	lu.assertEquals(s2s38:getSearchRadars()[1]:getMaxRangeFindingTarget(), 12000)
	lu.assertEquals(s2s38:getLaunchers()[1]:getRange(), 5000)

	-- 5) Launcher-only & EO/IR CurrentHill units (CH_StormerHVM, CH_LAVAD, CH_Wiesel2Ozelot, CH_BoxerSkyranger)
	local ewUnit = makeMockUnit({ name = "EW-CH", typeName = "1L13 EWR", pos = { x = 0, y = 10, z = 0 }, sensors = makeRadarSensor(200000) })
	DCSMock.registerUnit(ewUnit)
	local ew = self.iads:addEarlyWarningRadar("EW-CH")

	local chTests = {
		{ grp = "SAM-STORMER", typeName = "CH_StormerHVM", sensors = { [0] = { { type = Unit.SensorType.OPTIC } } }, ammo = makeMissileAmmo(8, 7500, 5000) },
		{ grp = "SAM-LAVAD", typeName = "CH_LAVAD", sensors = { [0] = { { type = Unit.SensorType.OPTIC } } }, ammo = makeMissileAmmo(8, 8000, 4800) },
		{ grp = "SAM-OZELOT", typeName = "CH_Wiesel2Ozelot", sensors = { [0] = { { type = Unit.SensorType.OPTIC } } }, ammo = makeMissileAmmo(4, 8000, 4800) },
		{ grp = "SAM-BOXER", typeName = "CH_BoxerSkyranger", sensors = makeRadarSensor(20000), ammo = makeMissileAmmo(2, 8000, 4800) },
	}
	local registeredSams = {}
	for i = 1, #chTests do
		local spec = chTests[i]
		local u = makeMockUnit({ name = spec.grp .. "-U", typeName = spec.typeName, pos = { x = 1000, y = 10, z = 0 }, sensors = spec.sensors, ammo = spec.ammo })
		DCSMock.registerGroup(makeMockGroup(spec.grp, { u }))
		local site = self.iads:addSAMSite(spec.grp)
		lu.assertNotNil(site, "Failed to register " .. spec.typeName)
		lu.assertNotEquals(site:getNatoName(), "UNKNOWN")
		lu.assertTrue(site:getLaunchers()[1]:getRange() > 0)
		table.insert(registeredSams, site)
	end
	self.iads:buildRadarCoverage()
	for i = 1, #registeredSams do
		lu.assertTrue(#registeredSams[i]:getParentRadars() >= 1, "EWR must adopt " .. registeredSams[i]:getDCSName())
	end

	-- 6) #901 SON_9 AAA radar + KS-19 registers cleanly with non-zero gun range
	local son9 = makeMockUnit({ name = "SON9-R", typeName = "SON_9", sensors = makeRadarSensor(55000) })
	local ks19 = makeMockUnit({ name = "KS19-G", typeName = "KS-19", ammo = makeShellAmmo(200) })
	DCSMock.registerGroup(makeMockGroup("SAM-SON9", { son9, ks19 }))
	local son9Site = self.iads:addSAMSite("SAM-SON9")
	lu.assertNotNil(son9Site)
	lu.assertEquals(son9Site:getNatoName(), "Fire Can")
	lu.assertEquals(son9Site:getLaunchers()[1]:getRange(), 20000)

	-- 7) Verify fire_on_march = true on CurrentHill mobile SHORADs (including CH Russia 2.0.1 CH_PantsirS2 / CH_TorM2K)
	local mobileDBKeys = {
		"Pantsir-S1", "Pantsir-S2", "Tor-M2", "Tor-M2K", "Tor-M2M",
		"HQ-17A", "PGL-625", "FlaRakRad", "Skynex SPAAG", "Boxer SPAAGM",
		"Wiesel Ozelot", "LAV_AD", "CH_StormerHVM", "Centurion_C_RAM", "2S38",
	}
	for i = 1, #mobileDBKeys do
		local key = mobileDBKeys[i]
		lu.assertNotNil(samTypesDB[key], "Missing samTypesDB entry: " .. key)
		lu.assertEquals(samTypesDB[key]['fire_on_march'], true, "Expected fire_on_march = true on " .. key)
	end
	lu.assertNotNil(samTypesDB['Pantsir-S2']['launchers']['CH_PantsirS2'])
	lu.assertNotNil(samTypesDB['Tor-M2K']['launchers']['CH_TorM2K'])
end

-- =========================================================================
-- 9. Regression Tests for Stage 2 Pass 1 Finding:
--    Non-Autonomous SAM / EWR Shutting Down as Sole HARM Tracker Must Wake PD
--    Without Regressing walder#56 Range-Gating When Tracked Externally or Live
-- =========================================================================
function TestWP8AModernization:testSoleTrackerNonAutonomousSAMWakesPDOnHARMShutdownAndPreservesWalder56()
	-- Rear EWR covers frontline S-400 (within 250 km) so S-400 is non-autonomous (getAutonomousState() == false),
	-- but small-RCS HARMs at 25 NM are ONLY detected by the frontline S-400 itself.
	local rearEWUnit = makeMockUnit({
		name = "EW-REAR-P1",
		typeName = "1L13 EWR",
		pos = { x = 150000, y = 10, z = 0 },
		sensors = makeRadarSensor(250000),
	})
	DCSMock.registerUnit(rearEWUnit)

	local s400SR = makeMockUnit({ name = "S400P1-SR", typeName = "S-400 91N6E sr", pos = { x = 0, y = 10, z = 0 }, sensors = makeRadarSensor(300000) })
	local s400TR = makeMockUnit({ name = "S400P1-TR", typeName = "S-400 92N6E tr", pos = { x = 20, y = 10, z = 0 }, sensors = makeRadarSensor(250000) })
	local s400LN = makeMockUnit({ name = "S400P1-LN", typeName = "S-400 51P6A ln", pos = { x = 40, y = 10, z = 0 }, ammo = makeMissileAmmo(4, 200000, 30000) })
	DCSMock.registerGroup(makeMockGroup("SAM-S400P1", { s400SR, s400TR, s400LN }))

	-- Phalanx C-RAM PD: arm_capacity = 2, wake range ~8.2 km at 1150 kt
	local phalanxUnit = makeMockUnit({
		name = "CRAM-P1-1",
		typeName = "HEMTT_C-RAM_Phalanx",
		pos = { x = 50, y = 10, z = 0 },
		sensors = makeRadarSensor(10000),
		ammo = makeShellAmmo(1500),
	})
	DCSMock.registerGroup(makeMockGroup("PD-PHALANX-P1", { phalanxUnit }))

	local rearEW = self.iads:addEarlyWarningRadar("EW-REAR-P1")
	rearEW:setHARMDetectionChance(100)
	local s400 = self.iads:addSAMSite("SAM-S400P1")
	s400:setHARMDetectionChance(100)
	s400:setCanEngageHARM(false) -- rely on Phalanx PD (arm_capacity = 2)
	local phalanx = self.iads:addSAMSite("PD-PHALANX-P1")
	s400:addPointDefence(phalanx)
	self.iads:buildRadarCoverage()
	s400:goLive()

	lu.assertEquals(s400:getAutonomousState(), false)
	lu.assertEquals(s400:isActive(), true)
	lu.assertEquals(phalanx:isActive(), false)

	-- 25 NM (46,300 m), 1150 kt (TTI ~78 s): outside Phalanx ~8.2 km wake envelope, inside TTI lookahead (~24 NM -> use 23 NM / 42,600 m so TTI ~72 s and < 24 NM lookahead)
	local function makeSoleTrackedHARM(name)
		return makeMovingContact({
			name = name,
			typeName = "AGM_88",
			objectCategory = Object.Category.WEAPON,
			desc = {
				category = Weapon.Category.MISSILE,
				missileCategory = Weapon.MissileCategory.OTHER,
				guidance = Weapon.GuidanceType.RADAR_PASSIVE,
				typeName = "AGM_88",
			},
			pos = { x = -42600, y = 10000, z = 0 },
			headingRad = 0,
			speedKT = 1150,
		}, s400)
	end

	-- Step 1 (walder#56 when parent stays LIVE): 2 HARMs <= Phalanx arm_capacity (2) -> S-400 stays LIVE, Phalanx stays DARK at 23 NM!
	local h1, h1Obj = makeSoleTrackedHARM("HARM-SOLE-1")
	local h2, h2Obj = makeSoleTrackedHARM("HARM-SOLE-2")
	self.iads.harmDetection:setContacts({ h1, h2 })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(s400:isActive(), true)
	lu.assertEquals(s400:isDefendingHARM(), false)
	lu.assertEquals(phalanx:getActAsEW(), false)
	lu.assertEquals(phalanx:isActive(), false)

	-- Step 2 (Pass 1 failing scenario): 3rd HARM saturates Phalanx arm_capacity (2) -> S-400 executes goSilentToEvadeHARM() -> goDark().
	-- Because S-400 was the SOLE radar tracking these HARMs, shutting down blinds the IADS, so Phalanx MUST wake immediately!
	local h3, h3Obj = makeSoleTrackedHARM("HARM-SOLE-3")
	self.iads.harmDetection:setContacts({ h1, h2, h3 })
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(s400:isDefendingHARM(), true)
	lu.assertEquals(s400:isActive(), false)
	lu.assertEquals(phalanx:getActAsEW(), true)
	lu.assertEquals(phalanx:isActive(), true)

	-- Step 3 (Long flight > 60s maxTargetAge): Advance clock 65 s while HARMs are still alive in flight and S-400 is still dark.
	-- Phalanx MUST stay awake (not shut down at t=60s before HARMs reach its 10 km radar!).
	timer._absTime = timer._absTime + 65
	timer._time = timer._time + 65
	self.iads.harmDetection:setContacts({})
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(phalanx:getActAsEW(), true)
	lu.assertEquals(phalanx:isActive(), true)

	-- Step 4 (Clean shutdown after intercept): Once all 3 HARMs are destroyed (isExist() == false), Phalanx goes cleanly back to dark.
	h1Obj._exist = false
	h2Obj._exist = false
	h3Obj._exist = false
	self.iads.harmDetection:setContacts({})
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(phalanx:getActAsEW(), false)
	lu.assertEquals(phalanx:isActive(), false)
end

function TestWP8AModernization:testFrontlineEWRAndExternalTrackerFailoverWakePD()
	-- Part A: Connected frontline EWR (isAutonomous == false under alive Command Center) as sole tracker of HARM at 23 NM
	local ccStatic = makeMockUnit({ name = "CC-P1", typeName = "Command Center", pos = { x = 200000, y = 10, z = 0 } })
	DCSMock.registerUnit(ccStatic)
	self.iads:addCommandCenter(ccStatic)

	local frontEWUnit = makeMockUnit({
		name = "EW-FRONT-P1",
		typeName = "1L13 EWR",
		pos = { x = 0, y = 10, z = 0 },
		sensors = makeRadarSensor(200000),
	})
	DCSMock.registerUnit(frontEWUnit)

	local ewPDUnit = makeMockUnit({
		name = "CRAM-EW-1",
		typeName = "HEMTT_C-RAM_Phalanx",
		pos = { x = 40, y = 10, z = 0 },
		sensors = makeRadarSensor(10000),
		ammo = makeShellAmmo(1500),
	})
	DCSMock.registerGroup(makeMockGroup("PD-EW-CRAM", { ewPDUnit }))

	local frontEW = self.iads:addEarlyWarningRadar("EW-FRONT-P1")
	frontEW:setHARMDetectionChance(100)
	local ewPD = self.iads:addSAMSite("PD-EW-CRAM")
	frontEW:addPointDefence(ewPD)
	self.iads:buildRadarCoverage()

	lu.assertEquals(frontEW:getAutonomousState(), false)
	lu.assertEquals(frontEW:isActive(), true)
	lu.assertEquals(ewPD:isActive(), false)

	-- 3 HARMs saturate Phalanx arm_capacity (2) -> frontline EWR shuts down -> PD wakes immediately
	local ewHarms = {}
	for i = 1, 3 do
		local c = makeMovingContact({
			name = "EW-HARM-" .. i,
			typeName = "AGM_88",
			objectCategory = Object.Category.WEAPON,
			desc = {
				category = Weapon.Category.MISSILE,
				missileCategory = Weapon.MissileCategory.OTHER,
				guidance = Weapon.GuidanceType.RADAR_PASSIVE,
				typeName = "AGM_88",
			},
			pos = { x = -42600, y = 10000, z = 0 },
			headingRad = 0,
			speedKT = 1150,
		}, frontEW)
		table.insert(ewHarms, c)
	end
	self.iads.harmDetection:setContacts(ewHarms)
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(frontEW:isDefendingHARM(), true)
	lu.assertEquals(frontEW:isActive(), false)
	lu.assertEquals(ewPD:getActAsEW(), true)
	lu.assertEquals(ewPD:isActive(), true)

	-- After HARM evasion timer expires and contacts have aged out, finishHarmDefence releases PD cleanly even before EWR goes live
	timer._absTime = timer._absTime + 120
	timer._time = timer._time + 120
	frontEW:finishHarmDefence()
	lu.assertEquals(ewPD:getActAsEW(), false)
	lu.assertEquals(ewPD:isActive(), false)

	-- Part B: When an active rear EWR ALSO tracks the HARM while frontline SAM shuts down, PD obeys walder#56 (stays dark at 23 NM),
	-- then immediately fails over and wakes if the rear EWR loses track (destroyed, dark, or stale > 10s).
	local rearEW2Unit = makeMockUnit({
		name = "EW-REAR-P2",
		typeName = "1L13 EWR",
		pos = { x = 100000, y = 10, z = 0 },
		sensors = makeRadarSensor(250000),
	})
	DCSMock.registerUnit(rearEW2Unit)
	local s400SR2 = makeMockUnit({ name = "S400P2-SR", typeName = "S-400 91N6E sr", pos = { x = 0, y = 10, z = 0 }, sensors = makeRadarSensor(300000) })
	local s400TR2 = makeMockUnit({ name = "S400P2-TR", typeName = "S-400 92N6E tr", pos = { x = 20, y = 10, z = 0 }, sensors = makeRadarSensor(250000) })
	local s400LN2 = makeMockUnit({ name = "S400P2-LN", typeName = "S-400 51P6A ln", pos = { x = 40, y = 10, z = 0 }, ammo = makeMissileAmmo(4, 200000, 30000) })
	DCSMock.registerGroup(makeMockGroup("SAM-S400P2", { s400SR2, s400TR2, s400LN2 }))
	local pd2Unit = makeMockUnit({
		name = "CRAM-P2-1",
		typeName = "HEMTT_C-RAM_Phalanx",
		pos = { x = 60, y = 10, z = 0 },
		sensors = makeRadarSensor(10000),
		ammo = makeShellAmmo(1500),
	})
	DCSMock.registerGroup(makeMockGroup("PD-PHALANX-P2", { pd2Unit }))

	local rearEW2 = self.iads:addEarlyWarningRadar("EW-REAR-P2")
	rearEW2:setHARMDetectionChance(100)
	local s400_2 = self.iads:addSAMSite("SAM-S400P2")
	s400_2:setHARMDetectionChance(100)
	s400_2:setCanEngageHARM(false)
	local pd2 = self.iads:addSAMSite("PD-PHALANX-P2")
	s400_2:addPointDefence(pd2)
	self.iads:buildRadarCoverage()
	s400_2:goLive()

	local sharedHarms = {}
	for i = 1, 3 do
		local c = makeMovingContact({
			name = "SHARED-HARM-" .. i,
			typeName = "AGM_88",
			objectCategory = Object.Category.WEAPON,
			desc = {
				category = Weapon.Category.MISSILE,
				missileCategory = Weapon.MissileCategory.OTHER,
				guidance = Weapon.GuidanceType.RADAR_PASSIVE,
				typeName = "AGM_88",
			},
			pos = { x = -42600, y = 10000, z = 0 },
			headingRad = 0,
			speedKT = 1150,
		}, rearEW2)
		c:addAbstractRadarElementDetected(s400_2)
		table.insert(sharedHarms, c)
	end

	-- S-400 shuts down, but rearEW2 is actively tracking all 3 HARMs -> PD stays concealed at 23 NM (walder#56!)
	self.iads.harmDetection:setContacts(sharedHarms)
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(s400_2:isDefendingHARM(), true)
	lu.assertEquals(s400_2:isActive(), false)
	lu.assertEquals(pd2:getActAsEW(), false)
	lu.assertEquals(pd2:isActive(), false)

	-- Rear EWR loses track (terrain mask / RCS fade -> 15 seconds pass without refresh) -> PD automatically wakes up!
	timer._absTime = timer._absTime + 15
	timer._time = timer._time + 15
	self.iads.harmDetection:setContacts({})
	self.iads.harmDetection:evaluateContacts()
	lu.assertEquals(pd2:getActAsEW(), true)
	lu.assertEquals(pd2:isActive(), true)
end

end
