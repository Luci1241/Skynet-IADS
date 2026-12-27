do

TestWP8BDCS29PerfSomon = {}

local function makeMockController(detectedTargets)
	local ctrl = {
		onOff = true,
		onOffCalls = {},
		options = {},
		optionHistory = {},
		knownTargets = {},
		detectedTargets = detectedTargets or {},
	}
	function ctrl:setOnOff(state)
		self.onOff = state
		table.insert(self.onOffCalls, state)
	end
	function ctrl:setOption(id, val)
		self.options[id] = val
		table.insert(self.optionHistory, { id = id, val = val })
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
		id_ = opts.id_,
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
		_emissionCalls = {},
		_controller = ctrl,
		_group = opts.group,
		_ammoCalls = 0,
		_descCalls = 0,
		_posCalls = 0,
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
	function unit:getDesc()
		self._descCalls = self._descCalls + 1
		return self._desc
	end
	function unit:getSensors() return self._sensors end
	function unit:getAmmo()
		self._ammoCalls = self._ammoCalls + 1
		return self._ammo
	end
	function unit:isExist() return self._exist end
	function unit:isActive() return self._active end
	function unit:getController() return self._controller end
	function unit:getGroup() return self._group end
	function unit:getPosition()
		self._posCalls = self._posCalls + 1
		return self._pos
	end
	function unit:enableEmission(state)
		self._emission = state
		table.insert(self._emissionCalls, state)
	end
	return unit
end

local function makeMockGroup(name, units, opts)
	opts = opts or {}
	local ctrl = opts.controller or makeMockController(opts.detectedTargets)
	local grp = {
		id_ = opts.id_,
		_name = name,
		_units = units,
		_coalition = opts.coalition or coalition.side.RED,
		_groupCategory = opts.groupCategory or Group.Category.GROUND,
		_exist = (opts.exist ~= false),
		_emission = true,
		_emissionCalls = {},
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
	function grp:enableEmission(state)
		self._emission = state
		table.insert(self._emissionCalls, state)
	end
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

local function makeMockWeapon(guidance, exist)
	local w = {
		_exist = (exist ~= false),
		_desc = {
			category = Weapon.Category.MISSILE,
			guidance = guidance,
		},
	}
	function w:isExist() return self._exist end
	function w:getDesc() return self._desc end
	return w
end

local function makeMovingContact(opts, detectingRadar)
	local obj = makeMockUnit({
		name = opts.name or "Contact",
		typeName = opts.typeName or "F-16C_50",
		objectCategory = opts.objectCategory or Object.Category.UNIT,
		desc = opts.desc or { category = Unit.Category.AIRPLANE, typeName = opts.typeName or "F-16C_50" },
		pos = opts.pos or { x = -10000, y = 3000, z = 0 },
		headingRad = opts.headingRad or 0,
	})
	local contact = SkynetIADSContact:create({ object = obj, type = true, distance = true }, detectingRadar)
	contact.speed = opts.speedKT or 450
	contact.lastTimeSeen = timer.getAbsTime()
	return contact, obj
end

function TestWP8BDCS29PerfSomon:setUp()
	DCSMock.reset()
	self.iads = SkynetIADS:create("WP8B-Test")
	self._origRandom = math.random
	math.random = function(a, b)
		if a and b then
			return a
		end
		return 0.5
	end
end

function TestWP8BDCS29PerfSomon:tearDown()
	if self.iads then
		self.iads:deactivate()
	end
	math.random = self._origRandom
end

-- =========================================================================
-- 1. EVASION_OF_ARM (31) = false on Skynet Ground Groups ONLY (Never Ships / Non-Skynet)
--    + Ground vs Naval Group Controller ROE (OPEN_FIRE = 2)
-- =========================================================================
function TestWP8BDCS29PerfSomon:testGroundEvasionOfARMAndGroundVsNavalGroupROE()
	-- Ground EWR
	local ewUnit = makeMockUnit({
		name = "EW-GND-1",
		typeName = "1L13 EWR",
		sensors = makeRadarSensor(200000),
	})
	local ewGrp = makeMockGroup("GRP-EW-GND", { ewUnit }, { groupCategory = Group.Category.GROUND })
	DCSMock.registerGroup(ewGrp)

	-- Ground SAM
	local torUnit = makeMockUnit({
		name = "SAM-TOR-U1",
		typeName = "CHAP_TorM2",
		sensors = makeRadarSensor(25000),
		ammo = makeMissileAmmo(16, 12000, 10000),
	})
	local torGrp = makeMockGroup("GRP-SAM-TOR", { torUnit }, { groupCategory = Group.Category.GROUND })
	DCSMock.registerGroup(torGrp)

	-- Unmanaged non-Skynet ground group (must NOT be touched)
	local otherUnit = makeMockUnit({ name = "INF-1", typeName = "Soldier M4" })
	local otherGrp = makeMockGroup("GRP-INFANTRY", { otherUnit }, { groupCategory = Group.Category.GROUND })
	DCSMock.registerGroup(otherGrp)

	-- Multi-ship Naval Group (DDG-1 + DDG-2)
	local shipCtrl = makeMockController()
	local ddg1 = makeMockUnit({
		name = "DDG-Burke-1",
		typeName = "CH_Arleigh_Burke_IIA",
		desc = { category = Unit.Category.SHIP, typeName = "CH_Arleigh_Burke_IIA" },
		sensors = makeRadarSensor(450000),
		controller = makeMockController(), -- unit-level controller (must NOT receive Naval ROE; Group controller must!)
	})
	local ddg2 = makeMockUnit({
		name = "DDG-Burke-2",
		typeName = "CH_Arleigh_Burke_IIA",
		desc = { category = Unit.Category.SHIP, typeName = "CH_Arleigh_Burke_IIA" },
		sensors = makeRadarSensor(450000),
		controller = makeMockController(),
	})
	local navalGrp = makeMockGroup("GRP-NAVAL-CSG", { ddg1, ddg2 }, {
		groupCategory = Group.Category.SHIP,
		controller = shipCtrl,
	})
	DCSMock.registerGroup(navalGrp)

	local ew = self.iads:addEarlyWarningRadar("EW-GND-1")
	local tor = self.iads:addSAMSite("GRP-SAM-TOR")
	local shipEW = self.iads:addEarlyWarningRadar("DDG-Burke-1")
	local unknown = self.iads:addSAMSite("GRP-INFANTRY")
	lu.assertNil(unknown)

	-- Ground EWR and Ground SAM receive EVASION_OF_ARM (31) = false
	lu.assertEquals(ewGrp._controller.options[AI.Option.Ground.id.EVASION_OF_ARM], false)
	lu.assertEquals(torGrp._controller.options[AI.Option.Ground.id.EVASION_OF_ARM], false)

	-- Non-Skynet / UNKNOWN group was NEVER touched
	lu.assertNil(otherGrp._controller.options[AI.Option.Ground.id.EVASION_OF_ARM])
	lu.assertNil(otherGrp._controller.options[AI.Option.Ground.id.ROE])

	-- Ground SAM goLive sets Ground ROE = OPEN_FIRE (2), NEVER Air WEAPON_FREE (0)
	tor:goLive()
	lu.assertEquals(torGrp._controller.options[AI.Option.Ground.id.ROE], AI.Option.Ground.val.ROE.OPEN_FIRE)
	lu.assertEquals(torGrp._controller.options[AI.Option.Ground.id.ROE], 2)
	lu.assertEquals(torGrp._controller.options[AI.Option.Ground.id.ALARM_STATE], AI.Option.Ground.val.ALARM_STATE.RED)

	-- Multi-ship Naval Group gets Naval.id.ROE = OPEN_FIRE (2) on the GROUP controller
	lu.assertEquals(shipEW:isNavalUnit(), true)
	lu.assertEquals(shipCtrl.options[AI.Option.Naval.id.ROE], AI.Option.Naval.val.ROE.OPEN_FIRE)
	lu.assertEquals(shipCtrl.options[AI.Option.Naval.id.ROE], 2)
	-- Unit-level controller on DDG-1 was NOT polluted with ground options
	lu.assertNil(ddg1._controller.options[AI.Option.Ground.id.EVASION_OF_ARM])
	lu.assertNil(ddg1._controller.options[AI.Option.Ground.id.ALARM_STATE])
	-- Group controller on Naval Group NEVER receives EVASION_OF_ARM, ground ALARM_STATE, or setOnOff(false)
	lu.assertNil(shipCtrl.options[AI.Option.Ground.id.EVASION_OF_ARM])
	lu.assertNil(shipCtrl.options[AI.Option.Ground.id.ALARM_STATE])
	lu.assertEquals(#shipCtrl.onOffCalls, 0)

	-- Ship NEVER suffers HARM shutdown or enableEmission(false)
	shipEW:goSilentToEvadeHARM(20)
	lu.assertEquals(shipEW:isDefendingHARM(), false)
	lu.assertEquals(shipEW:isActive(), true)
	lu.assertEquals(ddg1._emission, true)
	lu.assertEquals(#ddg1._emissionCalls, 0)
	lu.assertEquals(#shipCtrl.onOffCalls, 0)

	-- Even if a Naval Group is registered via addSAMSite, it skips ground options and HARM shutdown
	local shipSamCtrl = makeMockController()
	local gorshkov = makeMockUnit({
		name = "DDG-Gorshkov-1",
		typeName = "CH_Admiral_Gorshkov",
		desc = { category = Unit.Category.SHIP, typeName = "CH_Admiral_Gorshkov" },
		sensors = makeRadarSensor(350000),
		ammo = makeMissileAmmo(32, 120000, 30000),
	})
	local shipSamGrp = makeMockGroup("GRP-NAVAL-SAM", { gorshkov }, {
		groupCategory = Group.Category.SHIP,
		controller = shipSamCtrl,
	})
	DCSMock.registerGroup(shipSamGrp)
	local shipSam = SkynetIADSSamSite:create(shipSamGrp, self.iads)
	shipSam.natoName = "Gorshkov"
	local shipRadar = SkynetIADSSAMSearchRadar:create(gorshkov)
	shipRadar:setupRangeData()
	table.insert(shipSam.searchRadars, shipRadar)
	shipSam:disableNativeEvasionOfARM()
	shipSam:setCanEngageAirWeapons(true)
	shipSam:goLive()
	lu.assertEquals(shipSam:isNavalUnit(), true)
	lu.assertEquals(shipSamCtrl.options[AI.Option.Naval.id.ROE], AI.Option.Naval.val.ROE.OPEN_FIRE)
	lu.assertNil(shipSamCtrl.options[AI.Option.Ground.id.EVASION_OF_ARM])
	lu.assertNil(shipSamCtrl.options[AI.Option.Ground.id.ALARM_STATE])
	lu.assertNil(shipSamCtrl.options[AI.Option.Ground.id.ENGAGE_AIR_WEAPONS])
	shipSam:goDark()
	lu.assertEquals(shipSamGrp._emission, true)
	lu.assertEquals(#shipSamCtrl.onOffCalls, 0)
end

-- =========================================================================
-- 2. Mobile ActMobile HARM Shutdown (enableEmission(false) + ALARM_STATE.GREEN,
--    NOT setOnOff(false)) & Stationary-Only Legacy Opt-In Flag
-- =========================================================================
function TestWP8BDCS29PerfSomon:testMobileHARMShutdownAndStationaryLegacyOptIn()
	-- Mobile SAM (ActMobile = true)
	local srMob = makeMockUnit({ name = "MOB-SA6-SR", typeName = "Kub 1S91 str", sensors = makeRadarSensor(70000) })
	local lnMob = makeMockUnit({ name = "MOB-SA6-LN", typeName = "Kub 2P25 ln", ammo = makeMissileAmmo(3, 25000, 14000) })
	local mobGrp = makeMockGroup("SAM-MOBILE-SA6", { srMob, lnMob })
	DCSMock.registerGroup(mobGrp)

	-- Stationary SAM (ActMobile = false)
	local srStat = makeMockUnit({ name = "STAT-SA2-SR", typeName = "p-19 s-125 sr", sensors = makeRadarSensor(70000) })
	local trStat = makeMockUnit({ name = "STAT-SA2-TR", typeName = "SNR_75V", sensors = makeRadarSensor(70000) })
	local lnStat = makeMockUnit({ name = "STAT-SA2-LN", typeName = "S_75M_Volhov", ammo = makeMissileAmmo(6, 40000, 25000) })
	local statGrp = makeMockGroup("SAM-STAT-SA2", { srStat, trStat, lnStat })
	DCSMock.registerGroup(statGrp)

	local mobSam = self.iads:addSAMSite("SAM-MOBILE-SA6")
	mobSam:setActMobile(true, 10, 500, 1000)
	local statSam = self.iads:addSAMSite("SAM-STAT-SA2")

	-- Default: legacy flag is false on IADS and elements
	lu.assertEquals(self.iads:getUseLegacyAIOnOffForStationaryHARM(), false)
	lu.assertEquals(mobSam:getUseLegacyAIOnOffForStationaryHARM(), false)
	lu.assertEquals(statSam:getUseLegacyAIOnOffForStationaryHARM(), false)

	-- Track relocation call during HARM evasion
	local relocateCalled = false
	local origGroupToZone = mist.groupToRandomZone
	mist.groupToRandomZone = function(grp)
		if grp == mobGrp then
			relocateCalled = true
		end
	end

	-- Put mobile SAM into SHOOT phase near emission max so HARM triggers relocateNow()
	mobSam:goLive()
	mobSam.isAutonomous = false
	mobSam.mobilePhase = SkynetIADSSamSite.MOBILE_PHASE_SHOOT
	mobSam.mobilePhaseBeginTime = timer.getTime()
	mobGrp._controller.onOffCalls = {}

	mobSam:goSilentToEvadeHARM(20)
	mist.groupToRandomZone = origGroupToZone

	-- Mobile SAM used enableEmission(false) + ALARM_STATE.GREEN, NEVER setOnOff(false), AND relocated!
	lu.assertEquals(mobGrp._emission, false)
	lu.assertEquals(mobGrp._controller.options[AI.Option.Ground.id.ALARM_STATE], AI.Option.Ground.val.ALARM_STATE.GREEN)
	lu.assertEquals(mobGrp._controller.onOff, true)
	lu.assertEquals(#mobGrp._controller.onOffCalls, 0)
	lu.assertEquals(relocateCalled, true)

	-- Even if global useLegacyAIOnOffForStationaryHARM is enabled, mobile SAMs NEVER get setOnOff(false)!
	self.iads:setUseLegacyAIOnOffForStationaryHARM(true)
	lu.assertEquals(mobSam:shouldUseLegacyAIOnOffForStationaryHARM(), false)
	lu.assertEquals(statSam:shouldUseLegacyAIOnOffForStationaryHARM(), true)

	-- Stationary SAM with default flag false -> enableEmission(false) + ALARM_STATE.GREEN, no setOnOff(false)
	self.iads:setUseLegacyAIOnOffForStationaryHARM(false)
	statSam:goLive()
	statGrp._controller.onOffCalls = {}
	statSam:goSilentToEvadeHARM(20)
	lu.assertEquals(statGrp._emission, false)
	lu.assertEquals(statGrp._controller.options[AI.Option.Ground.id.ALARM_STATE], AI.Option.Ground.val.ALARM_STATE.GREEN)
	lu.assertEquals(statGrp._controller.onOff, true)
	lu.assertEquals(#statGrp._controller.onOffCalls, 0)

	-- Stationary SAM with opt-in flag true -> uses setOnOff(false)
	statSam:finishHarmDefence()
	statSam:setUseLegacyAIOnOffForStationaryHARM(true)
	statSam:goLive()
	statGrp._controller.onOffCalls = {}
	statSam:goSilentToEvadeHARM(20)
	lu.assertEquals(statGrp._emission, false)
	lu.assertEquals(statGrp._controller.onOff, false)
	lu.assertEquals(statGrp._controller.onOffCalls[1], false)
end

-- =========================================================================
-- 3. Active-Radar / IR Shoot-and-Blink in weaponFired()
-- =========================================================================
function TestWP8BDCS29PerfSomon:testWeaponFiredShootAndBlinkGuidanceAware()
	local sr = makeMockUnit({ name = "S400B-SR", typeName = "S-400 91N6E sr", sensors = makeRadarSensor(300000) })
	local tr = makeMockUnit({ name = "S400B-TR", typeName = "S-400 92N6E tr", sensors = makeRadarSensor(250000) })
	local ln = makeMockUnit({ name = "S400B-LN", typeName = "S-400 51P6A ln", ammo = makeMissileAmmo(8, 200000, 30000) })
	DCSMock.registerGroup(makeMockGroup("SAM-S400-BLINK", { sr, tr, ln }))

	local sam = self.iads:addSAMSite("SAM-S400-BLINK")
	sam:goLive()

	-- A) IR-guided SAM -> releases radar hold IMMEDIATELY!
	local irMissile = makeMockWeapon(Weapon.GuidanceType.IR, true)
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOT, initiator = ln, weapon = irMissile })
	lu.assertEquals(sam:hasMissilesInFlight(), false)
	lu.assertEquals(sam:getNumberOfMissilesInFlight(), 0)

	-- B) Active-radar SAM (RADAR_ACTIVE) -> holds for midcourse datalink (default 12s), then releases!
	local activeMissile = makeMockWeapon(Weapon.GuidanceType.RADAR_ACTIVE, true)
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOT, initiator = ln, weapon = activeMissile })
	lu.assertEquals(sam:hasMissilesInFlight(), true)
	lu.assertEquals(sam:getNumberOfMissilesInFlight(), 1)

	-- At t + 6s: still holding for midcourse datalink
	timer._time = timer._time + 6
	lu.assertEquals(sam:hasMissilesInFlight(), true)

	-- At t + 12s: midcourse hold expired -> releases radar hold even while missile still exists!
	timer._time = timer._time + 6
	lu.assertEquals(activeMissile:isExist(), true)
	lu.assertEquals(sam:hasMissilesInFlight(), false)
	lu.assertEquals(sam:getNumberOfMissilesInFlight(), 0)

	-- Active missile terminating early (isExist == false) releases immediately before 12s
	local activeEarly = makeMockWeapon(Weapon.GuidanceType.RADAR_ACTIVE, true)
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOT, initiator = ln, weapon = activeEarly })
	lu.assertEquals(sam:hasMissilesInFlight(), true)
	activeEarly._exist = false
	lu.assertEquals(sam:hasMissilesInFlight(), false)

	-- C) SARH (RADAR_SEMI_ACTIVE) and command-guided (TELE) -> hold until missile termination!
	local sarhMissile = makeMockWeapon(Weapon.GuidanceType.RADAR_SEMI_ACTIVE, true)
	local cmdMissile = makeMockWeapon(Weapon.GuidanceType.TELE, true)
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOT, initiator = ln, weapon = sarhMissile })
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOT, initiator = ln, weapon = cmdMissile })
	lu.assertEquals(sam:getNumberOfMissilesInFlight(), 2)

	-- Advance 60 seconds: SARH & command missiles still alive -> MUST keep holding radar live!
	timer._time = timer._time + 60
	lu.assertEquals(sam:hasMissilesInFlight(), true)
	lu.assertEquals(sam:getNumberOfMissilesInFlight(), 2)

	-- Terminate both -> hold releases
	sarhMissile._exist = false
	cmdMissile._exist = false
	lu.assertEquals(sam:hasMissilesInFlight(), false)
end

-- =========================================================================
-- 4. walder#87: Live Site Goes Dark on Power Loss (Immediate) and C2 Loss
--    (AUTONOMOUS_STATE_DARK once in-flight SARH missiles clear)
-- =========================================================================
function TestWP8BDCS29PerfSomon:testWalder87PowerLossAndC2LossAutonomousDark()
	local ccObj = makeMockUnit({ name = "CC-W87", typeName = "Command Center", pos = { x = 0, y = 10, z = 0 } })
	local ccPwr = makeMockUnit({ name = "CC-PWR-W87", typeName = "Power Plant", pos = { x = 10, y = 10, z = 0 } })
	DCSMock.registerUnit(ccObj)
	DCSMock.registerUnit(ccPwr)

	local ewUnit = makeMockUnit({ name = "EW-W87", typeName = "1L13 EWR", pos = { x = 0, y = 10, z = 0 }, sensors = makeRadarSensor(200000) })
	DCSMock.registerUnit(ewUnit)

	local sr = makeMockUnit({ name = "SA6-W87-SR", typeName = "Kub 1S91 str", pos = { x = 500, y = 10, z = 0 }, sensors = makeRadarSensor(70000) })
	local ln = makeMockUnit({ name = "SA6-W87-LN", typeName = "Kub 2P25 ln", pos = { x = 520, y = 10, z = 0 }, ammo = makeMissileAmmo(6, 25000, 14000) })
	local samGrp = makeMockGroup("SAM-W87-1", { sr, ln })
	DCSMock.registerGroup(samGrp)

	local samPwr = makeMockUnit({ name = "SAM-PWR-W87", typeName = "Generator", pos = { x = 550, y = 10, z = 0 } })
	DCSMock.registerUnit(samPwr)

	local cc = self.iads:addCommandCenter(ccObj):addPowerSource(ccPwr)
	local ew = self.iads:addEarlyWarningRadar("EW-W87")
	local sam = self.iads:addSAMSite("SAM-W87-1")
	sam:setAutonomousBehaviour(SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK)
	sam:addPowerSource(samPwr)
	self.iads:buildRadarCoverage()

	-- Target actively detected by both EWR and SAM (this used to trap live sites on forever!)
	local targetObj = makeMockUnit({
		name = "Bandit-1",
		typeName = "F-16C_50",
		desc = { category = Unit.Category.AIRPLANE, typeName = "F-16C_50" },
		pos = { x = -15000, y = 5000, z = 0 },
	})
	ewUnit._controller.detectedTargets = { { object = targetObj, type = true, distance = true } }
	samGrp._controller.detectedTargets = { { object = targetObj, type = true, distance = true } }

	sam:goLive()
	lu.assertEquals(ew:isActive(), true)
	lu.assertEquals(sam:isActive(), true)
	lu.assertEquals(sam:getAutonomousState(), false)

	-- Fire a SARH missile while live
	local sarh = makeMockWeapon(Weapon.GuidanceType.RADAR_SEMI_ACTIVE, true)
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOT, initiator = ln, weapon = sarh })
	lu.assertEquals(sam:hasMissilesInFlight(), true)

	-- Kill Command Center power source -> propagates to EWR and SAM via centralized S_EVENT_DEAD!
	ccPwr._exist = false
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_DEAD, initiator = ccPwr })

	-- EWR goes dark immediately even while detecting Bandit-1
	lu.assertEquals(self.iads:isCommandCenterUsable(), false)
	lu.assertEquals(ew:getAutonomousState(), true)
	lu.assertEquals(ew:isActive(), false)

	-- SAM is now AUTONOMOUS_STATE_DARK, but keeps illuminating its in-flight SARH missile!
	lu.assertEquals(sam:getAutonomousState(), true)
	lu.assertEquals(sam:isActive(), true)

	-- SARH missile terminates -> updateMissilesInFlight() immediately transitions SAM dark despite Bandit-1 still in range!
	sarh._exist = false
	sam:updateMissilesInFlight()
	lu.assertEquals(sam:isActive(), false)
	lu.assertEquals(samGrp._emission, false)

	-- Now test Part B: Live SAM loses its OWN power source while SARH missile is in flight -> goes dark IMMEDIATELY!
	ccPwr._exist = true
	cc:informChildrenOfStateChange()
	lu.assertEquals(ew:isActive(), true)
	lu.assertEquals(sam:getAutonomousState(), false)
	sam:goLive()
	lu.assertEquals(sam:isActive(), true)

	local sarh2 = makeMockWeapon(Weapon.GuidanceType.RADAR_SEMI_ACTIVE, true)
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOT, initiator = ln, weapon = sarh2 })
	lu.assertEquals(sam:hasMissilesInFlight(), true)

	-- Destroy SAM's power source -> unpowered radar CANNOT emit, goes dark IMMEDIATELY!
	samPwr._exist = false
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_DEAD, initiator = samPwr })
	lu.assertEquals(sam:isActive(), false)
	lu.assertEquals(samGrp._emission, false)
	lu.assertEquals(_G.SkynetDarkGroups["SAM-W87-1"], true)
end

-- =========================================================================
-- 5. Bidirectional SOMON Handshake (_G.JammedLaunchers + _G.SkynetDarkGroups)
-- =========================================================================
function TestWP8BDCS29PerfSomon:testBidirectionalSomonHandshakeAndDarkGroups()
	local sr = makeMockUnit({ name = "SOMON-SR", typeName = "Kub 1S91 str", sensors = makeRadarSensor(70000) })
	local ln = makeMockUnit({ name = "SOMON-LN", typeName = "Kub 2P25 ln", ammo = makeMissileAmmo(6, 25000, 14000) })
	local samGrp = makeMockGroup("SAM-SOMON-1", { sr, ln })
	DCSMock.registerGroup(samGrp)

	local sam = self.iads:addSAMSite("SAM-SOMON-1")
	-- Newly added dark SAM is marked dark in _G.SkynetDarkGroups
	lu.assertEquals(sam:isActive(), false)
	lu.assertEquals(_G.SkynetDarkGroups["SAM-SOMON-1"], true)

	-- Simulate SOMON putting this SAM on WEAPON_HOLD with an active lease
	samGrp._controller:setOption(AI.Option.Ground.id.ROE, AI.Option.Ground.val.ROE.WEAPON_HOLD)
	_G.JammedLaunchers["SAM-SOMON-1"] = { untilT = timer.getTime() + 7, by = "SomonEW" }

	-- Skynet wakes SAM live: radar MUST emit (ALARM_STATE.RED + enableEmission(true)),
	-- _G.SkynetDarkGroups cleared, AND SOMON's WEAPON_HOLD ROE MUST NOT be overwritten!
	sam:goLive()
	lu.assertEquals(sam:isActive(), true)
	lu.assertEquals(samGrp._emission, true)
	lu.assertEquals(samGrp._controller.options[AI.Option.Ground.id.ALARM_STATE], AI.Option.Ground.val.ALARM_STATE.RED)
	lu.assertEquals(samGrp._controller.options[AI.Option.Ground.id.ROE], AI.Option.Ground.val.ROE.WEAPON_HOLD)
	lu.assertNil(_G.SkynetDarkGroups["SAM-SOMON-1"])

	-- Advance past SOMON lease expiry while SAM is STILL live -> next cycle cleanly restores OPEN_FIRE (no deadlock!)
	timer._time = timer._time + 10
	SkynetIADSAbstractRadarElement.evaluateIfTargetsContainHARMs(sam)
	lu.assertEquals(samGrp._controller.options[AI.Option.Ground.id.ROE], AI.Option.Ground.val.ROE.OPEN_FIRE)

	-- SAM goes dark -> _G.SkynetDarkGroups set true again
	sam:goDark()
	lu.assertEquals(sam:isActive(), false)
	lu.assertEquals(_G.SkynetDarkGroups["SAM-SOMON-1"], true)

	-- SAM destroyed -> _G.SkynetDarkGroups entry cleared (nil, no leak!)
	sr._exist = false
	ln._exist = false
	samGrp._exist = false
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_DEAD, initiator = ln })
	lu.assertNil(_G.SkynetDarkGroups["SAM-SOMON-1"])
end

function TestWP8BDCS29PerfSomon:testMultiElementGroupDarkGroupTracking()
	-- Two EWR units in the SAME DCS Group
	local ewU1 = makeMockUnit({ name = "EW-MULTI-1", typeName = "1L13 EWR", sensors = makeRadarSensor(200000) })
	local ewU2 = makeMockUnit({ name = "EW-MULTI-2", typeName = "1L13 EWR", sensors = makeRadarSensor(200000) })
	local ewGrp = makeMockGroup("GRP-EW-MULTI", { ewU1, ewU2 })
	DCSMock.registerGroup(ewGrp)

	local ew1 = self.iads:addEarlyWarningRadar("EW-MULTI-1")
	local ew2 = self.iads:addEarlyWarningRadar("EW-MULTI-2")
	lu.assertNil(_G.SkynetDarkGroups["GRP-EW-MULTI"])

	-- First unit goes dark while second is STILL live -> group is NOT dark!
	ew1:goDark()
	lu.assertEquals(ew1:isActive(), false)
	lu.assertEquals(ew2:isActive(), true)
	lu.assertNil(_G.SkynetDarkGroups["GRP-EW-MULTI"])

	-- Second unit also goes dark -> group IS dark!
	ew2:goDark()
	lu.assertEquals(_G.SkynetDarkGroups["GRP-EW-MULTI"], true)

	-- First unit goes live again -> group is NO LONGER dark!
	ew1:goLive()
	lu.assertNil(_G.SkynetDarkGroups["GRP-EW-MULTI"])
end

-- =========================================================================
-- 6. Defensive Setter Normalization (String Booleans & Enum Tokens)
-- =========================================================================
function TestWP8BDCS29PerfSomon:testDefensiveSetterNormalization()
	local sr = makeMockUnit({ name = "NORM-SR", typeName = "Kub 1S91 str", sensors = makeRadarSensor(70000) })
	local ln = makeMockUnit({ name = "NORM-LN", typeName = "Kub 2P25 ln", ammo = makeMissileAmmo(6, 25000, 14000) })
	local grp = makeMockGroup("SAM-NORM", { sr, ln })
	DCSMock.registerGroup(grp)

	local sam = self.iads:addSAMSite("SAM-NORM")

	-- String booleans on setCanEngageAirWeapons & setCanEngageHARM
	sam:setCanEngageAirWeapons("false")
	lu.assertEquals(sam:getCanEngageAirWeapons(), false)
	lu.assertEquals(grp._controller.options[AI.Option.Ground.id.ENGAGE_AIR_WEAPONS], false)

	sam:setCanEngageAirWeapons("true")
	lu.assertEquals(sam:getCanEngageAirWeapons(), true)
	lu.assertEquals(grp._controller.options[AI.Option.Ground.id.ENGAGE_AIR_WEAPONS], true)

	-- Invalid garbage string MUST NOT flip ENGAGE_AIR_WEAPONS off!
	sam:setCanEngageAirWeapons("not-a-bool")
	lu.assertEquals(sam:getCanEngageAirWeapons(), true)

	sam:setCanEngageHARM("true")
	lu.assertEquals(sam:getCanEngageHARM(), true)
	sam:setCanEngageHARM("false")
	lu.assertEquals(sam:getCanEngageHARM(), false)

	-- String enum tokens (both qualified and unqualified) on setEngagementZone
	sam:setEngagementZone("GO_LIVE_WHEN_IN_SEARCH_RANGE")
	lu.assertEquals(sam:getEngagementZone(), SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_SEARCH_RANGE)

	sam:setEngagementZone("SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_KILL_ZONE")
	lu.assertEquals(sam:getEngagementZone(), SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_KILL_ZONE)

	sam:setEngagementZone("SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_SEARCH_RANGE")
	lu.assertEquals(sam:getEngagementZone(), SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_SEARCH_RANGE)

	-- String enum tokens on setAutonomousBehaviour
	sam:setAutonomousBehaviour("AUTONOMOUS_STATE_DARK")
	lu.assertEquals(sam:getAutonomousBehaviour(), SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK)

	sam:setAutonomousBehaviour("SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DCS_AI")
	lu.assertEquals(sam:getAutonomousBehaviour(), SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DCS_AI)

	sam:setAutonomousBehaviour("SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK")
	lu.assertEquals(sam:getAutonomousBehaviour(), SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK)

	-- Invalid enum token leaves value unchanged (does NOT corrupt to string!)
	sam:setAutonomousBehaviour("BOGUS_STATE")
	lu.assertEquals(sam:getAutonomousBehaviour(), SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK)
end

-- =========================================================================
-- 7. Centralized Single world.addEventHandler per SkynetIADS Instance
-- =========================================================================
function TestWP8BDCS29PerfSomon:testCentralizedSingleWorldEventHandler()
	-- setUp() created self.iads -> exactly 1 handler
	lu.assertEquals(#world._handlers, 1)

	-- Add 1 Command Center, 3 EWRs, and 10 SAM sites -> handler count MUST STAY 1!
	local cc = makeMockUnit({ name = "CC-BUS", typeName = "Command Center" })
	DCSMock.registerUnit(cc)
	self.iads:addCommandCenter(cc)

	for i = 1, 3 do
		local ewU = makeMockUnit({ name = "EW-BUS-" .. i, typeName = "1L13 EWR", sensors = makeRadarSensor(200000) })
		DCSMock.registerUnit(ewU)
		self.iads:addEarlyWarningRadar("EW-BUS-" .. i)
	end

	for i = 1, 10 do
		local torU = makeMockUnit({
			name = "TOR-BUS-" .. i,
			typeName = "CHAP_TorM2",
			sensors = makeRadarSensor(25000),
			ammo = makeMissileAmmo(16, 12000, 10000),
		})
		DCSMock.registerGroup(makeMockGroup("SAM-BUS-" .. i, { torU }))
		self.iads:addSAMSite("SAM-BUS-" .. i)
	end

	lu.assertEquals(#world._handlers, 1)

	-- Deactivate removes the single handler cleanly
	self.iads:deactivate()
	lu.assertEquals(#world._handlers, 0)
	self.iads = nil
end

-- =========================================================================
-- 8. Event-Driven Ammo Cache: S_EVENT_SHOT, S_EVENT_SHOOTING_END (C-RAM!),
--    & 30s Reconciliation Poll
-- =========================================================================
function TestWP8BDCS29PerfSomon:testEventDrivenAmmoCacheShotShootingEndAnd30sReconcile()
	-- A) Missile SAM (Tor-M2)
	local torU = makeMockUnit({
		name = "CACHE-TOR-1",
		typeName = "CHAP_TorM2",
		sensors = makeRadarSensor(25000),
		ammo = makeMissileAmmo(8, 12000, 10000),
	})
	DCSMock.registerGroup(makeMockGroup("SAM-CACHE-TOR", { torU }))
	local tor = self.iads:addSAMSite("SAM-CACHE-TOR")

	local callsAfterSetup = torU._ammoCalls
	-- 10 repeated hasRemainingAmmo() / getRemainingNumberOfMissiles() calls -> ZERO extra getAmmo() C++ calls!
	for _ = 1, 10 do
		lu.assertEquals(tor:hasRemainingAmmo(), true)
		lu.assertEquals(tor:getRemainingNumberOfMissiles(), 8)
	end
	lu.assertEquals(torU._ammoCalls, callsAfterSetup)

	-- Fire a missile -> S_EVENT_SHOT invalidates cache -> next read sees updated count (7) with 1 getAmmo() call!
	torU._ammo = makeMissileAmmo(7, 12000, 10000)
	local m = makeMockWeapon(Weapon.GuidanceType.TELE, true)
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOT, initiator = torU, weapon = m })
	lu.assertEquals(tor:getRemainingNumberOfMissiles(), 7)
	lu.assertEquals(torU._ammoCalls, callsAfterSetup + 1)

	-- Repeated checks stay cached
	lu.assertEquals(tor:getRemainingNumberOfMissiles(), 7)
	lu.assertEquals(torU._ammoCalls, callsAfterSetup + 1)

	-- Warehouse rearms back to 8 missiles; before 30s no poll, at 30s reconciliation picks it up!
	torU._ammo = makeMissileAmmo(8, 12000, 10000)
	timer._time = timer._time + 20
	lu.assertEquals(tor:getRemainingNumberOfMissiles(), 7)
	lu.assertEquals(torU._ammoCalls, callsAfterSetup + 1)

	timer._time = timer._time + 10
	lu.assertEquals(tor:getRemainingNumberOfMissiles(), 8)
	lu.assertEquals(torU._ammoCalls, callsAfterSetup + 2)

	-- B) C-RAM Autocannon (Phalanx) -> S_EVENT_SHOOTING_END refreshes shell ammo immediately!
	local phalanxU = makeMockUnit({
		name = "CACHE-CRAM-1",
		typeName = "HEMTT_C-RAM_Phalanx",
		sensors = makeRadarSensor(10000),
		ammo = makeShellAmmo(1500),
	})
	DCSMock.registerGroup(makeMockGroup("SAM-CACHE-CRAM", { phalanxU }))
	local phalanx = self.iads:addSAMSite("SAM-CACHE-CRAM")
	phalanx:goLive()

	local cramCallsAfterSetup = phalanxU._ammoCalls
	for _ = 1, 10 do
		lu.assertEquals(phalanx:hasRemainingAmmo(), true)
		lu.assertEquals(phalanx:getRemainingNumberOfShells(), 1500)
	end
	lu.assertEquals(phalanxU._ammoCalls, cramCallsAfterSetup)

	-- Phalanx fires a burst (DCS fires S_EVENT_SHOOTING_END, NOT S_EVENT_SHOT) -> drops to 900 shells
	phalanxU._ammo = makeShellAmmo(900)
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOOTING_END, initiator = phalanxU })
	lu.assertEquals(phalanx:getRemainingNumberOfShells(), 900)
	lu.assertEquals(phalanxU._ammoCalls, cramCallsAfterSetup + 1)
	lu.assertEquals(phalanx:isActive(), true)

	-- Phalanx empties magazine on next burst -> S_EVENT_SHOOTING_END refreshes to 0 and puts site dark!
	phalanxU._ammo = nil
	DCSMock.dispatchEvent({ id = world.event.S_EVENT_SHOOTING_END, initiator = phalanxU })
	lu.assertEquals(phalanx:getRemainingNumberOfShells(), 0)
	lu.assertEquals(phalanx:hasRemainingAmmo(), false)
	lu.assertEquals(phalanx:isActive(), false)
end

-- =========================================================================
-- 9. Timer Staggering (RED vs BLUE 2.5s Offset + Per-SAM HARM Scan Stagger)
--    & Per-Tick Contact Caching During evaluateContacts()
-- =========================================================================
function TestWP8BDCS29PerfSomon:testRedBlueStaggerPerSAMHarmStaggerAndPerTickContactCache()
	-- RED IADS vs BLUE IADS evaluateContacts 2.5s offset
	local redIADS = SkynetIADS:create("RED-STAGGER")
	local blueIADS = SkynetIADS:create("BLUE-STAGGER")

	local redEW = makeMockUnit({ name = "RED-EW-S", typeName = "1L13 EWR", coalition = coalition.side.RED, sensors = makeRadarSensor(200000) })
	local blueEW = makeMockUnit({ name = "BLUE-EW-S", typeName = "1L13 EWR", coalition = coalition.side.BLUE, sensors = makeRadarSensor(200000) })
	DCSMock.registerUnit(redEW)
	DCSMock.registerUnit(blueEW)

	redIADS:addEarlyWarningRadar("RED-EW-S")
	blueIADS:addEarlyWarningRadar("BLUE-EW-S")

	redIADS:activate()
	blueIADS:activate()

	local redTask = mist._scheduled[redIADS.ewRadarScanMistTaskID]
	local blueTask = mist._scheduled[blueIADS.ewRadarScanMistTaskID]
	lu.assertNotNil(redTask)
	lu.assertNotNil(blueTask)
	lu.assertAlmostEquals(blueTask.startTime - redTask.startTime, 2.5, 0.001)

	-- Per-SAM HARM scan stagger across multiple SAM sites
	local startTimes = {}
	for i = 1, 4 do
		local u = makeMockUnit({
			name = "STAG-TOR-" .. i,
			typeName = "CHAP_TorM2",
			coalition = coalition.side.RED,
			sensors = makeRadarSensor(25000),
			ammo = makeMissileAmmo(16, 12000, 10000),
		})
		DCSMock.registerGroup(makeMockGroup("SAM-STAG-" .. i, { u }, { coalition = coalition.side.RED }))
		local sam = redIADS:addSAMSite("SAM-STAG-" .. i)
		sam:goLive()
		local task = mist._scheduled[sam.harmScanID]
		lu.assertNotNil(task)
		startTimes[i] = task.startTime
	end
	-- All 4 SAMs must have distinct staggered start times (not lockstep!)
	for i = 1, 3 do
		lu.assertNotEquals(startTimes[i], startTimes[i + 1])
	end

	-- Per-tick contact getDesc() / getPosition() caching across multiple dark SAMs
	local ew = redIADS:getEarlyWarningRadarByUnitName("RED-EW-S")
	local darkSams = {}
	for i = 1, 5 do
		local u = makeMockUnit({
			name = "CACHESAM-" .. i,
			typeName = "CHAP_TorM2",
			coalition = coalition.side.RED,
			pos = { x = 50000 + i * 1000, y = 10, z = 0 }, -- far from contact so all stay dark and iterate contact
			sensors = makeRadarSensor(25000),
			ammo = makeMissileAmmo(16, 12000, 10000),
		})
		DCSMock.registerGroup(makeMockGroup("SAM-CACHE-TICK-" .. i, { u }, { coalition = coalition.side.RED }))
		table.insert(darkSams, redIADS:addSAMSite("SAM-CACHE-TICK-" .. i))
	end
	redIADS:buildRadarCoverage()

	local contact, contactObj = makeMovingContact({
		name = "Bandit-Cache",
		typeName = "F-15E",
		pos = { x = -20000, y = 6000, z = 0 },
		speedKT = 500,
	}, ew)
	function ew:getDetectedTargets() return { contact } end

	-- Reset counters right before evaluateContacts()
	contactObj._descCalls = 0
	contactObj._posCalls = 0
	redIADS:evaluateContacts()

	-- Across 5 dark SAMs + HARM evaluation, getDesc() must be called AT MOST ONCE, and getPosition() AT MOST ONCE!
	lu.assertTrue(contactObj._descCalls <= 1, "Expected <= 1 getDesc() call per tick, got " .. tostring(contactObj._descCalls))
	lu.assertTrue(contactObj._posCalls <= 1, "Expected <= 1 getPosition() call per tick, got " .. tostring(contactObj._posCalls))

	redIADS:deactivate()
	blueIADS:deactivate()
end

-- =========================================================================
-- 10. CurrentHill USA Patriot (CH_MIM104_*) & SA-5 P14_SR / Bar Lock DB Entries
-- =========================================================================
function TestWP8BDCS29PerfSomon:testCurrentHillUSAPatriotAndSA5TallKingEntries()
	-- A) Stationary CH USA Patriot (LTAMDS + ANMPQ65 + ANMPQ65A + PAC2 + PAC3 + ECS + EPP)
	local patStatUnits = {
		makeMockUnit({ name = "PAT-LTAMDS", typeName = "CH_MIM104_LTAMDS", coalition = coalition.side.BLUE, sensors = makeRadarSensor(180000) }),
		makeMockUnit({ name = "PAT-MPQ65", typeName = "CH_MIM104_ANMPQ65", coalition = coalition.side.BLUE, sensors = makeRadarSensor(160000) }),
		makeMockUnit({ name = "PAT-MPQ65A", typeName = "CH_MIM104_ANMPQ65A", coalition = coalition.side.BLUE, sensors = makeRadarSensor(170000) }),
		makeMockUnit({ name = "PAT-ECS", typeName = "CH_MIM104_ECS", coalition = coalition.side.BLUE }),
		makeMockUnit({ name = "PAT-EPP", typeName = "CH_MIM104_EPP", coalition = coalition.side.BLUE }),
		makeMockUnit({ name = "PAT-PAC2", typeName = "CH_MIM104_M903_PAC2", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(4, 160000, 30000) }),
		makeMockUnit({ name = "PAT-PAC3", typeName = "CH_MIM104_M903_PAC3", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(16, 40000, 24000) }),
	}
	DCSMock.registerGroup(makeMockGroup("PATRIOT-CH-STAT", patStatUnits, { coalition = coalition.side.BLUE }))

	-- B) Mobile HEMTT CH USA Patriot
	local patMobUnits = {
		makeMockUnit({ name = "PAT-LTAMDS-H", typeName = "CH_MIM104_LTAMDS_HEMTT", coalition = coalition.side.BLUE, sensors = makeRadarSensor(180000) }),
		makeMockUnit({ name = "PAT-MPQ65-H", typeName = "CH_MIM104_ANMPQ65_HEMTT", coalition = coalition.side.BLUE, sensors = makeRadarSensor(160000) }),
		makeMockUnit({ name = "PAT-MPQ65A-H", typeName = "CH_MIM104_ANMPQ65A_HEMTT", coalition = coalition.side.BLUE, sensors = makeRadarSensor(170000) }),
		makeMockUnit({ name = "PAT-PAC2-H", typeName = "CH_MIM104_M903_PAC2_HEMTT", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(4, 160000, 30000) }),
		makeMockUnit({ name = "PAT-PAC3-H", typeName = "CH_MIM104_M903_PAC3_HEMTT", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(16, 40000, 24000) }),
	}
	DCSMock.registerGroup(makeMockGroup("PATRIOT-CH-HEMTT", patMobUnits, { coalition = coalition.side.BLUE }))

	-- C) Legacy unprefixed MIM104_* Patriot still works
	local patLegacyUnits = {
		makeMockUnit({ name = "PAT-LEG-SR", typeName = "MIM104_ANMPQ65A", coalition = coalition.side.BLUE, sensors = makeRadarSensor(170000) }),
		makeMockUnit({ name = "PAT-LEG-LN", typeName = "MIM104_M903_PAC2", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(4, 160000, 30000) }),
	}
	DCSMock.registerGroup(makeMockGroup("PATRIOT-LEGACY", patLegacyUnits, { coalition = coalition.side.BLUE }))

	-- C2) Pure KAT1 and mixed HEMTT + KAT1 Patriot batteries
	local patKat1Units = {
		makeMockUnit({ name = "PAT-KAT-SR", typeName = "CH_MIM104_ANMPQ53_KAT1", coalition = coalition.side.BLUE, sensors = makeRadarSensor(160000) }),
		makeMockUnit({ name = "PAT-KAT-LN", typeName = "CH_MIM104_M901_PAC2_KAT1", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(4, 160000, 30000) }),
	}
	DCSMock.registerGroup(makeMockGroup("PATRIOT-KAT1", patKat1Units, { coalition = coalition.side.BLUE }))

	local patMix1Units = {
		makeMockUnit({ name = "PAT-M1-SR", typeName = "CH_MIM104_ANMPQ53_KAT1", coalition = coalition.side.BLUE, sensors = makeRadarSensor(160000) }),
		makeMockUnit({ name = "PAT-M1-LN", typeName = "CH_MIM104_M903_PAC2_HEMTT", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(4, 160000, 30000) }),
	}
	DCSMock.registerGroup(makeMockGroup("PATRIOT-MIX-KAT1-HEMTT", patMix1Units, { coalition = coalition.side.BLUE }))

	local patMix2Units = {
		makeMockUnit({ name = "PAT-M2-SR", typeName = "CH_MIM104_LTAMDS_HEMTT", coalition = coalition.side.BLUE, sensors = makeRadarSensor(180000) }),
		makeMockUnit({ name = "PAT-M2-SR2", typeName = "CH_MIM104_ANMPQ53_KAT1", coalition = coalition.side.BLUE, sensors = makeRadarSensor(160000) }),
		makeMockUnit({ name = "PAT-M2-LN", typeName = "CH_MIM104_M901_PAC2_KAT1", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(4, 160000, 30000) }),
		makeMockUnit({ name = "PAT-M2-LN2", typeName = "CH_MIM104_M903_PAC3_HEMTT", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(16, 40000, 24000) }),
	}
	DCSMock.registerGroup(makeMockGroup("PATRIOT-MIX-4WAY", patMix2Units, { coalition = coalition.side.BLUE }))

	-- D) Point defences (Centurion C-RAM + LAV-AD) link cleanly to CH Patriot
	local cram = makeMockUnit({ name = "PD-CRAM", typeName = "CH_Centurion_C_RAM", coalition = coalition.side.BLUE, sensors = makeRadarSensor(20000) })
	local lavad = makeMockUnit({ name = "PD-LAVAD", typeName = "CH_LAVAD", coalition = coalition.side.BLUE, ammo = makeMissileAmmo(8, 5000, 4000) })
	DCSMock.registerGroup(makeMockGroup("PATRIOT-PD-CRAM", { cram }, { coalition = coalition.side.BLUE }))
	DCSMock.registerGroup(makeMockGroup("PATRIOT-PD-LAVAD", { lavad }, { coalition = coalition.side.BLUE }))

	local blueIADS = SkynetIADS:create("BLUE-CH-TEST")
	local statSam = blueIADS:addSAMSite("PATRIOT-CH-STAT")
	local mobSam = blueIADS:addSAMSite("PATRIOT-CH-HEMTT")
	local legSam = blueIADS:addSAMSite("PATRIOT-LEGACY")
	local kat1Sam = blueIADS:addSAMSite("PATRIOT-KAT1")
	local mix1Sam = blueIADS:addSAMSite("PATRIOT-MIX-KAT1-HEMTT")
	local mix4Sam = blueIADS:addSAMSite("PATRIOT-MIX-4WAY")
	local cramPd = blueIADS:addSAMSite("PATRIOT-PD-CRAM")
	local lavPd = blueIADS:addSAMSite("PATRIOT-PD-LAVAD")

	lu.assertNotNil(statSam)
	lu.assertEquals(statSam:getNatoName(), "SAM-10")
	lu.assertEquals(#statSam:getSearchRadars(), 3)
	lu.assertEquals(#statSam:getLaunchers(), 2)
	lu.assertEquals(statSam:getCanEngageHARM(), true)

	lu.assertNotNil(mobSam)
	lu.assertEquals(mobSam:getNatoName(), "SAM-10")
	lu.assertEquals(#mobSam:getSearchRadars(), 3)
	lu.assertEquals(#mobSam:getLaunchers(), 2)

	lu.assertNotNil(legSam)
	lu.assertEquals(legSam:getNatoName(), "SAM-10")

	lu.assertNotNil(kat1Sam)
	lu.assertEquals(kat1Sam:getNatoName(), "SAM-10")

	lu.assertNotNil(mix1Sam)
	lu.assertEquals(mix1Sam:getNatoName(), "SAM-10")
	lu.assertEquals(#mix1Sam:getSearchRadars(), 1)
	lu.assertEquals(#mix1Sam:getLaunchers(), 1)

	lu.assertNotNil(mix4Sam)
	lu.assertEquals(mix4Sam:getNatoName(), "SAM-10")
	lu.assertEquals(#mix4Sam:getSearchRadars(), 2)
	lu.assertEquals(#mix4Sam:getLaunchers(), 2)

	statSam:addPointDefence(cramPd)
	mobSam:addPointDefence(lavPd)
	lu.assertEquals(#statSam:getPointDefences(), 1)
	lu.assertEquals(#mobSam:getPointDefences(), 1)

	-- E) Red SA-5 site with P14_SR (Tall King) + RPC_5N62V + S-200_Launcher + UAZ-469
	local sa5P14Units = {
		makeMockUnit({ name = "SA5-P14", typeName = "P14_SR", coalition = coalition.side.RED, sensors = makeRadarSensor(350000) }),
		makeMockUnit({ name = "SA5-TR", typeName = "RPC_5N62V", coalition = coalition.side.RED, sensors = makeRadarSensor(250000) }),
		makeMockUnit({ name = "SA5-LN", typeName = "S-200_Launcher", coalition = coalition.side.RED, ammo = makeMissileAmmo(6, 250000, 35000) }),
		makeMockUnit({ name = "SA5-UAZ", typeName = "UAZ-469", coalition = coalition.side.RED }),
	}
	DCSMock.registerGroup(makeMockGroup("SA5-TALLKING", sa5P14Units, { coalition = coalition.side.RED }))

	-- F) Red SA-5 site with EWR P-37 BAR LOCK
	local sa5P37Units = {
		makeMockUnit({ name = "SA5-P37", typeName = "EWR P-37 BAR LOCK", coalition = coalition.side.RED, sensors = makeRadarSensor(350000) }),
		makeMockUnit({ name = "SA5-P37-TR", typeName = "RPC_5N62V", coalition = coalition.side.RED, sensors = makeRadarSensor(250000) }),
		makeMockUnit({ name = "SA5-P37-LN", typeName = "S-200_Launcher", coalition = coalition.side.RED, ammo = makeMissileAmmo(6, 250000, 35000) }),
	}
	DCSMock.registerGroup(makeMockGroup("SA5-BARLOCK", sa5P37Units, { coalition = coalition.side.RED }))

	-- G) Standalone P14_SR EWR still registers cleanly as an EWR
	local standaloneP14 = makeMockUnit({ name = "EWR-P14-SOLO", typeName = "P14_SR", coalition = coalition.side.RED, sensors = makeRadarSensor(350000) })
	DCSMock.registerGroup(makeMockGroup("EWR-P14-GRP", { standaloneP14 }, { coalition = coalition.side.RED }))

	local redIADS = SkynetIADS:create("RED-SA5-TEST")
	local sa5Tk = redIADS:addSAMSite("SA5-TALLKING")
	local sa5Bl = redIADS:addSAMSite("SA5-BARLOCK")
	local ewP14 = redIADS:addEarlyWarningRadar("EWR-P14-SOLO")

	lu.assertNotNil(sa5Tk)
	lu.assertEquals(sa5Tk:getNatoName(), "SA-5")
	lu.assertEquals(#sa5Tk:getSearchRadars(), 1)
	lu.assertEquals(#sa5Tk:getTrackingRadars(), 1)
	lu.assertEquals(#sa5Tk:getLaunchers(), 1)

	lu.assertNotNil(sa5Bl)
	lu.assertEquals(sa5Bl:getNatoName(), "SA-5")
	lu.assertEquals(#sa5Bl:getSearchRadars(), 1)

	lu.assertNotNil(ewP14)
	lu.assertEquals(ewP14:getNatoName(), "Tall King")
	lu.assertEquals(ewP14:getHARMDetectionChance(), 60)

	blueIADS:deactivate()
	redIADS:deactivate()
end

end
