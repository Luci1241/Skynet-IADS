do

_G.SkynetDarkGroups = _G.SkynetDarkGroups or {}

SkynetIADSAbstractRadarElement = {}
SkynetIADSAbstractRadarElement = inheritsFrom(SkynetIADSAbstractElement)

SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DCS_AI = 1
SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK = 2

SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_KILL_ZONE = 1
SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_SEARCH_RANGE = 2

SkynetIADSAbstractRadarElement.HARM_TO_SAM_ASPECT = 15
SkynetIADSAbstractRadarElement.HARM_LOOKAHEAD_NM = 20
SkynetIADSAbstractRadarElement.HARM_LOOKAHEAD_TTI_SECONDS = 75
SkynetIADSAbstractRadarElement.HARM_LOOKAHEAD_MAX_NM = 65

SkynetIADSAbstractRadarElement.MUNITION_TO_SAM_ASPECT = 25
SkynetIADSAbstractRadarElement.PD_WAKE_RANGE_MULTIPLIER = 1.4
SkynetIADSAbstractRadarElement.PD_WAKE_LEAD_SECONDS = 10
SkynetIADSAbstractRadarElement.PD_WAKE_MAX_LEAD_METERS = 15000
SkynetIADSAbstractRadarElement.PD_FALLBACK_RANGE_METERS = 3000
SkynetIADSAbstractRadarElement.SHELLS_PER_ENGAGEMENT = 30

-- Active-radar SAM midcourse datalink hold before allowing shoot-and-blink dark transition
SkynetIADSAbstractRadarElement.ACTIVE_RADAR_MIDCOURSE_HOLD_SECONDS = 12
SkynetIADSAbstractRadarElement.HARM_SCAN_INTERVAL_SECONDS = 2

-- Guarded DCS 2.9 Ground & Naval AI option IDs/values (never pass Air WEAPON_FREE to ground/naval!)
SkynetIADSAbstractRadarElement.GROUND_OPT_ROE = (AI and AI.Option and AI.Option.Ground and AI.Option.Ground.id and AI.Option.Ground.id.ROE) or 0
SkynetIADSAbstractRadarElement.GROUND_VAL_ROE_OPEN_FIRE = (AI and AI.Option and AI.Option.Ground and AI.Option.Ground.val and AI.Option.Ground.val.ROE and AI.Option.Ground.val.ROE.OPEN_FIRE) or 2
SkynetIADSAbstractRadarElement.GROUND_VAL_ROE_WEAPON_HOLD = (AI and AI.Option and AI.Option.Ground and AI.Option.Ground.val and AI.Option.Ground.val.ROE and AI.Option.Ground.val.ROE.WEAPON_HOLD) or 4
SkynetIADSAbstractRadarElement.GROUND_OPT_ALARM_STATE = (AI and AI.Option and AI.Option.Ground and AI.Option.Ground.id and AI.Option.Ground.id.ALARM_STATE) or 9
SkynetIADSAbstractRadarElement.GROUND_VAL_ALARM_GREEN = (AI and AI.Option and AI.Option.Ground and AI.Option.Ground.val and AI.Option.Ground.val.ALARM_STATE and AI.Option.Ground.val.ALARM_STATE.GREEN) or 1
SkynetIADSAbstractRadarElement.GROUND_VAL_ALARM_RED = (AI and AI.Option and AI.Option.Ground and AI.Option.Ground.val and AI.Option.Ground.val.ALARM_STATE and AI.Option.Ground.val.ALARM_STATE.RED) or 2
SkynetIADSAbstractRadarElement.GROUND_OPT_ENGAGE_AIR_WEAPONS = (AI and AI.Option and AI.Option.Ground and AI.Option.Ground.id and AI.Option.Ground.id.ENGAGE_AIR_WEAPONS) or 20
SkynetIADSAbstractRadarElement.GROUND_OPT_EVASION_OF_ARM = (AI and AI.Option and AI.Option.Ground and AI.Option.Ground.id and AI.Option.Ground.id.EVASION_OF_ARM) or 31

SkynetIADSAbstractRadarElement.NAVAL_OPT_ROE = (AI and AI.Option and AI.Option.Naval and AI.Option.Naval.id and AI.Option.Naval.id.ROE) or 0
SkynetIADSAbstractRadarElement.NAVAL_VAL_ROE_OPEN_FIRE = (AI and AI.Option and AI.Option.Naval and AI.Option.Naval.val and AI.Option.Naval.val.ROE and AI.Option.Naval.val.ROE.OPEN_FIRE) or 2
SkynetIADSAbstractRadarElement.NAVAL_VAL_ROE_WEAPON_HOLD = (AI and AI.Option and AI.Option.Naval and AI.Option.Naval.val and AI.Option.Naval.val.ROE and AI.Option.Naval.val.ROE.WEAPON_HOLD) or 4

function SkynetIADSAbstractRadarElement.normalizeBoolean(val)
	if val == true or val == false then
		return val
	end
	if type(val) == "string" then
		local s = string.lower(val:match("^%s*(.-)%s*$") or "")
		if s == "true" or s == "1" or s == "yes" then
			return true
		elseif s == "false" or s == "0" or s == "no" then
			return false
		end
	end
	return nil
end

function SkynetIADSAbstractRadarElement.normalizeEngagementZone(val)
	if val == SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_KILL_ZONE
		or val == SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_SEARCH_RANGE then
		return val
	end
	if type(val) == "string" then
		local s = val:match("^%s*(.-)%s*$") or ""
		local num = tonumber(s)
		if num == SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_KILL_ZONE
			or num == SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_SEARCH_RANGE then
			return num
		end
		local token = string.upper(s)
		token = token:gsub("^SKYNETIADSABSTRACTRADARELEMENT%.", "")
		if token == "GO_LIVE_WHEN_IN_KILL_ZONE" then
			return SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_KILL_ZONE
		elseif token == "GO_LIVE_WHEN_IN_SEARCH_RANGE" then
			return SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_SEARCH_RANGE
		end
	end
	return nil
end

function SkynetIADSAbstractRadarElement.normalizeAutonomousBehaviour(val)
	if val == SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DCS_AI
		or val == SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK then
		return val
	end
	if type(val) == "string" then
		local s = val:match("^%s*(.-)%s*$") or ""
		local num = tonumber(s)
		if num == SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DCS_AI
			or num == SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK then
			return num
		end
		local token = string.upper(s)
		token = token:gsub("^SKYNETIADSABSTRACTRADARELEMENT%.", "")
		if token == "AUTONOMOUS_STATE_DCS_AI" then
			return SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DCS_AI
		elseif token == "AUTONOMOUS_STATE_DARK" then
			return SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK
		end
	end
	return nil
end

function SkynetIADSAbstractRadarElement:create(dcsElementWithRadar, iads)
	local instance = self:superClass():create(dcsElementWithRadar, iads)
	setmetatable(instance, self)
	self.__index = self
	instance.aiState = false
	instance.harmScanID = nil
	instance.harmSilenceID = nil
	instance.lastJammerUpdate = 0
	instance.objectsIdentifiedAsHarms = {}
	instance.objectsIdentifiedAsIncomingMunitions = {}
	instance.objectsIdentifiedAsHarmsMaxTargetAge = 60
	instance.launchers = {}
	instance.trackingRadars = {}
	instance.searchRadars = {}
	instance.parentRadars = {}
	instance.childRadars = {}
	instance.missilesInFlight = {}
	instance.missileHoldUntil = {}
	instance.activeRadarMidcourseHoldSeconds = SkynetIADSAbstractRadarElement.ACTIVE_RADAR_MIDCOURSE_HOLD_SECONDS
	instance.pointDefences = {}
	instance.harmDecoys = {}
	instance.autonomousBehaviour = SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DCS_AI
	instance.goLiveRange = SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_KILL_ZONE
	instance.isAutonomous = true
	instance.harmDetectionChance = 0
	instance.minHarmShutdownTime = 0
	instance.maxHarmShutDownTime = 0
	instance.minHarmPresetShutdownTime = 30
	instance.maxHarmPresetShutdownTime = 180
	instance.harmShutdownTime = 0
	instance.firingRangePercent = 100
	instance.actAsEW = false
	instance.cachedTargets = {}
	instance.cachedTargetsMaxAge = 1
	instance.cachedTargetsCurrentAge = 0
	instance.goLiveTime = 0
	instance.engageAirWeapons = false
	instance.isAPointDefence = false
	instance.canEngageHARM = false
	instance.dataBaseSupportedTypesCanEngageHARM = false
	instance.dataBaseSupportedTypesCanFireOnMarch = false
	instance.armCapacityPerLauncher = 1
	instance.shellsPerEngagement = SkynetIADSAbstractRadarElement.SHELLS_PER_ENGAGEMENT
	instance.useLegacyAIOnOffForStationaryHARM = nil
	instance.roeDeferredByExternalJam = false
	instance.elementCategory = nil
	-- 5 seconds seems to be a good value for the sam site to find the target with its organic radar
	instance.noCacheActiveForSecondsAfterGoLive = 5
	instance:getElementCategory()
	return instance
end

function SkynetIADSAbstractRadarElement:getElementCategory()
	if self.elementCategory ~= nil then
		return self.elementCategory
	end
	local dcsRep = self:getDCSRepresentation()
	if dcsRep == nil or (dcsRep.isExist and not dcsRep:isExist()) then
		return "GROUND"
	end
	local shipGroupCat = (Group and Group.Category and Group.Category.SHIP) or 3
	local airGroupCat = (Group and Group.Category and Group.Category.AIRPLANE) or 0
	local heloGroupCat = (Group and Group.Category and Group.Category.HELICOPTER) or 1
	local groundGroupCat = (Group and Group.Category and Group.Category.GROUND) or 2

	local shipUnitCat = (Unit and Unit.Category and Unit.Category.SHIP) or 3
	local airUnitCat = (Unit and Unit.Category and Unit.Category.AIRPLANE) or 0
	local heloUnitCat = (Unit and Unit.Category and Unit.Category.HELICOPTER) or 1

	if getmetatable(dcsRep) == Group then
		if dcsRep.getCategory then
			local ok, gCat = pcall(function() return dcsRep:getCategory() end)
			if ok and gCat ~= nil then
				if gCat == shipGroupCat then
					self.elementCategory = "SHIP"
					return self.elementCategory
				elseif gCat == airGroupCat or gCat == heloGroupCat then
					self.elementCategory = "AIR"
					return self.elementCategory
				elseif gCat == groundGroupCat then
					self.elementCategory = "GROUND"
					return self.elementCategory
				end
			end
		end
		if dcsRep.getUnits then
			local units = dcsRep:getUnits()
			if units and units[1] and units[1].getDesc then
				local ok, desc = pcall(function() return units[1]:getDesc() end)
				local uCat = ok and desc and desc.category or nil
				if uCat == shipUnitCat then
					self.elementCategory = "SHIP"
					return self.elementCategory
				elseif uCat == airUnitCat or uCat == heloUnitCat then
					self.elementCategory = "AIR"
					return self.elementCategory
				end
			end
		end
		self.elementCategory = "GROUND"
		return self.elementCategory
	end

	if dcsRep.getDesc then
		local ok, desc = pcall(function() return dcsRep:getDesc() end)
		local uCat = ok and desc and desc.category or nil
		if uCat == shipUnitCat then
			self.elementCategory = "SHIP"
			return self.elementCategory
		elseif uCat == airUnitCat or uCat == heloUnitCat then
			self.elementCategory = "AIR"
			return self.elementCategory
		end
	end
	self.elementCategory = "GROUND"
	return self.elementCategory
end

function SkynetIADSAbstractRadarElement:isNavalUnit()
	return self:getElementCategory() == "SHIP"
end

function SkynetIADSAbstractRadarElement:isAirUnit()
	return self:getElementCategory() == "AIR"
end

function SkynetIADSAbstractRadarElement:isGroundUnit()
	return self:getElementCategory() == "GROUND"
end

function SkynetIADSAbstractRadarElement:isRelocating()
	return false
end

function SkynetIADSAbstractRadarElement:isAutonomousDark()
	return self:getAutonomousState() == true
		and self:getAutonomousBehaviour() == SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK
end

function SkynetIADSAbstractRadarElement:getGroupController()
	if self:isDestroyed() then
		return nil
	end
	local dcsRep = self:getDCSRepresentation()
	if dcsRep == nil or not dcsRep:isExist() then
		return nil
	end
	if getmetatable(dcsRep) == Group then
		return dcsRep:getController()
	end
	if dcsRep.getGroup then
		local ok, grp = pcall(function() return dcsRep:getGroup() end)
		if ok and grp and grp.isExist and grp:isExist() and grp.getController then
			return grp:getController()
		end
	end
	return dcsRep:getController()
end

function SkynetIADSAbstractRadarElement:disableNativeEvasionOfARM()
	if not self:isGroundUnit() or self:isDestroyed() then
		return self
	end
	local cont = self:getGroupController()
	if cont then
		cont:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_EVASION_OF_ARM, false)
	end
	return self
end

function SkynetIADSAbstractRadarElement:setUseLegacyAIOnOffForStationaryHARM(state)
	if state == nil then
		self.useLegacyAIOnOffForStationaryHARM = nil
		return self
	end
	local normalized = SkynetIADSAbstractRadarElement.normalizeBoolean(state)
	if normalized ~= nil then
		self.useLegacyAIOnOffForStationaryHARM = normalized
	end
	return self
end

function SkynetIADSAbstractRadarElement:getUseLegacyAIOnOffForStationaryHARM()
	if self.useLegacyAIOnOffForStationaryHARM ~= nil then
		return self.useLegacyAIOnOffForStationaryHARM
	end
	if self.iads and self.iads.getUseLegacyAIOnOffForStationaryHARM then
		return self.iads:getUseLegacyAIOnOffForStationaryHARM() == true
	end
	return false
end

function SkynetIADSAbstractRadarElement:shouldUseLegacyAIOnOffForStationaryHARM()
	if not self:isGroundUnit() then
		return false
	end
	if self.getActMobile and self:getActMobile() == true then
		return false
	end
	return self:getUseLegacyAIOnOffForStationaryHARM() == true
end

function SkynetIADSAbstractRadarElement:setActiveRadarMidcourseHoldSeconds(seconds)
	if type(seconds) == "number" and seconds >= 0 then
		self.activeRadarMidcourseHoldSeconds = seconds
	end
	return self
end

function SkynetIADSAbstractRadarElement:getActiveRadarMidcourseHoldSeconds()
	return self.activeRadarMidcourseHoldSeconds or SkynetIADSAbstractRadarElement.ACTIVE_RADAR_MIDCOURSE_HOLD_SECONDS
end

function SkynetIADSAbstractRadarElement:isJammedByExternalEW()
	local tbl = _G and _G.JammedLaunchers
	if type(tbl) ~= "table" then
		return false
	end
	local groupName = self:getGroupName()
	if not groupName or groupName == "" then
		return false
	end
	local entry = tbl[groupName]
	if type(entry) == "table" and type(entry.untilT) == "number" then
		return entry.untilT > timer.getTime()
	end
	return false
end

function SkynetIADSAbstractRadarElement:syncExternalJammerROE()
	if self:isDestroyed() or self.aiState ~= true then
		return
	end
	if self:isJammedByExternalEW() then
		self.roeDeferredByExternalJam = true
		return
	end
	if self.roeDeferredByExternalJam == true and not self:isRelocating() then
		if self:isNavalUnit() then
			local cont = self:getGroupController()
			if cont then
				cont:setOption(SkynetIADSAbstractRadarElement.NAVAL_OPT_ROE, SkynetIADSAbstractRadarElement.NAVAL_VAL_ROE_OPEN_FIRE)
			end
		elseif self:isGroundUnit() then
			local cont = self:getController()
			if cont then
				cont:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ROE, SkynetIADSAbstractRadarElement.GROUND_VAL_ROE_OPEN_FIRE)
			end
		end
		self.roeDeferredByExternalJam = false
	end
end

function SkynetIADSAbstractRadarElement:syncDarkGroupState()
	_G.SkynetDarkGroups = _G.SkynetDarkGroups or {}
	local groupName = self:getGroupName()
	if not groupName or groupName == "" then
		return
	end
	if self.iads and self.iads.isElementRegisteredInDarkGroupTracker and self.iads:isElementRegisteredInDarkGroupTracker(self, groupName) then
		self.iads:updateDarkGroupState(groupName)
		return
	end
	if self:isDestroyed() or self:isNavalUnit() then
		_G.SkynetDarkGroups[groupName] = nil
	elseif self:isActive() and self:hasWorkingPowerSource() then
		_G.SkynetDarkGroups[groupName] = nil
	else
		_G.SkynetDarkGroups[groupName] = true
	end
end

function SkynetIADSAbstractRadarElement:findMatchingLauncher(initiator)
	if initiator == nil then
		return nil
	end
	local initName = nil
	if initiator.getName then
		local ok, n = pcall(function() return initiator:getName() end)
		if ok then
			initName = n
		end
	end
	for i = 1, #self.launchers do
		local launcher = self.launchers[i]
		local rep = launcher:getDCSRepresentation()
		if rep == initiator or (initName ~= nil and launcher:getName() == initName) then
			return launcher
		end
	end
	return nil
end

-- Guidance-aware shoot-and-blink:
--   IR-guided SAMs -> release radar hold immediately
--   Active-radar SAMs -> hold briefly for midcourse datalink support, then allow blink dark
--   SARH / TVM / command / unknown -> hold radar live until missile termination
function SkynetIADSAbstractRadarElement:weaponFired(event)
	if event.id == world.event.S_EVENT_SHOT then
		local weapon = event.weapon
		local launcherFired = event.initiator
		if weapon and launcherFired then
			local launcher = self:findMatchingLauncher(launcherFired)
			if launcher then
				if launcher.invalidateAmmoCache then
					launcher:invalidateAmmoCache()
				end
				local guidance = nil
				if weapon.getDesc then
					local ok, desc = pcall(function() return weapon:getDesc() end)
					if ok and desc then
						guidance = desc.guidance
					end
				end
				if Weapon and Weapon.GuidanceType and Weapon.GuidanceType.IR ~= nil and guidance == Weapon.GuidanceType.IR then
					-- IR-guided SAM: no radar illumination required, release immediately
					return
				elseif Weapon and Weapon.GuidanceType and Weapon.GuidanceType.RADAR_ACTIVE ~= nil and guidance == Weapon.GuidanceType.RADAR_ACTIVE then
					local holdSec = self:getActiveRadarMidcourseHoldSeconds()
					if holdSec > 0 then
						table.insert(self.missilesInFlight, weapon)
						self.missileHoldUntil[weapon] = timer.getTime() + holdSec
					end
				else
					table.insert(self.missilesInFlight, weapon)
					self.missileHoldUntil[weapon] = nil
				end
			end
		end
	end
end

function SkynetIADSAbstractRadarElement:onLauncherShootingEnd(event, matchedLauncher)
	local launcher = matchedLauncher
	if launcher == nil and event and event.initiator then
		launcher = self:findMatchingLauncher(event.initiator)
	end
	if launcher then
		if launcher.invalidateAmmoCache then
			launcher:invalidateAmmoCache()
		end
		self:goDarkIfOutOfAmmo()
	end
end

function SkynetIADSAbstractRadarElement:setCachedTargetsMaxAge(maxAge)
	self.cachedTargetsMaxAge = maxAge
end

function SkynetIADSAbstractRadarElement:cleanUp()
	for i = 1, #self.pointDefences do
		local pointDefence = self.pointDefences[i]
		pointDefence:cleanUp()
	end
	mist.removeFunction(self.harmScanID)
	mist.removeFunction(self.harmSilenceID)
	--call method from super class
	self:removeEventHandlers()
end

function SkynetIADSAbstractRadarElement:setIsAPointDefence(state)
	local normalized = SkynetIADSAbstractRadarElement.normalizeBoolean(state)
	if normalized ~= nil then
		self.isAPointDefence = normalized
	end
end

function SkynetIADSAbstractRadarElement:getIsAPointDefence()
	return self.isAPointDefence
end

function SkynetIADSAbstractRadarElement:addPointDefence(pointDefence)
	if pointDefence then
		table.insert(self.pointDefences, pointDefence)
		pointDefence:setIsAPointDefence(true)
	end
	return self
end

function SkynetIADSAbstractRadarElement:getPointDefences()
	return self.pointDefences
end

function SkynetIADSAbstractRadarElement:addHARMDecoy(harmDecoy)
	table.insert(self.harmDecoys, harmDecoy)
end

function SkynetIADSAbstractRadarElement:addParentRadar(parentRadar)
	self:insertToTableIfNotAlreadyAdded(self.parentRadars, parentRadar)
	self:informChildrenOfStateChange()
end

function SkynetIADSAbstractRadarElement:getParentRadars()
	return self.parentRadars
end

function SkynetIADSAbstractRadarElement:clearParentRadars()
	self.parentRadars = {}
end

function SkynetIADSAbstractRadarElement:addChildRadar(childRadar)
	self:insertToTableIfNotAlreadyAdded(self.childRadars, childRadar)
end

function SkynetIADSAbstractRadarElement:getChildRadars()
	return self.childRadars
end

function SkynetIADSAbstractRadarElement:clearChildRadars()
	self.childRadars = {}
end

--TODO: unit test this method
function SkynetIADSAbstractRadarElement:getUsableChildRadars()
	local usableRadars = {}
	for i = 1, #self.childRadars do
		local childRadar = self.childRadars[i]
		if childRadar:hasWorkingPowerSource() and childRadar:hasActiveConnectionNode() then
			table.insert(usableRadars, childRadar)
		end
	end	
	return usableRadars
end

function SkynetIADSAbstractRadarElement:informChildrenOfStateChange()
	self:setToCorrectAutonomousState()
	local children = self:getChildRadars()
	for i = 1, #children do
		local childRadar = children[i]
		childRadar:setToCorrectAutonomousState()
	end
	self.iads:getMooseConnector():update()
end

function SkynetIADSAbstractRadarElement:setToCorrectAutonomousState()
	local parents = self:getParentRadars()
	for i = 1, #parents do
		local parent = parents[i]
		--if one parent exists that still is connected to the IADS, the SAM site does not have to go autonomous
		--Point defences waking up temporarily via setActAsEW(true) do not act as theater EW parents
		local parentIsPD = (parent.getIsAPointDefence and parent:getIsAPointDefence() == true)
		if not parentIsPD and self:hasActiveConnectionNode() and self.iads:isCommandCenterUsable() and parent:hasWorkingPowerSource() and parent:hasActiveConnectionNode() and parent:getActAsEW() == true and parent:isDestroyed() == false then
			if self.isAutonomous == true then
				self:resetAutonomousState()
			end
			return
		end
	end
	self:goAutonomous()
end


function SkynetIADSAbstractRadarElement:setAutonomousBehaviour(mode)
	local normalized = SkynetIADSAbstractRadarElement.normalizeAutonomousBehaviour(mode)
	if normalized ~= nil then
		self.autonomousBehaviour = normalized
	end
	return self
end

function SkynetIADSAbstractRadarElement:getAutonomousBehaviour()
	return self.autonomousBehaviour
end

function SkynetIADSAbstractRadarElement:resetAutonomousState()
	self.isAutonomous = false
	self:goDark()
end

function SkynetIADSAbstractRadarElement:goAutonomous()
	self.isAutonomous = true
	if self.autonomousBehaviour == SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK then
		self:goDark()
	else
		self:goLive()
	end
end

function SkynetIADSAbstractRadarElement:getAutonomousState()
	return self.isAutonomous
end

function SkynetIADSAbstractRadarElement:getARMCapacityPerLauncher()
	return self.armCapacityPerLauncher or 1
end

function SkynetIADSAbstractRadarElement:setARMCapacityPerLauncher(capacity)
	if capacity and capacity > 0 then
		self.armCapacityPerLauncher = capacity
	end
	return self
end

function SkynetIADSAbstractRadarElement:getShellsPerEngagement()
	return self.shellsPerEngagement or SkynetIADSAbstractRadarElement.SHELLS_PER_ENGAGEMENT
end

function SkynetIADSAbstractRadarElement:getRemainingEngagementAmmo()
	local remaining = self:getRemainingNumberOfMissiles()
	local shells = self:getRemainingNumberOfShells()
	if shells and shells > 0 then
		local shellsPerBurst = self:getShellsPerEngagement()
		remaining = remaining + math.floor(shells / shellsPerBurst)
	end
	return remaining
end

function SkynetIADSAbstractRadarElement:getTotalARMCapacity()
	local launchers = self:getLaunchers()
	if launchers == nil then
		return 0
	end
	local aliveLaunchers = 0
	for i = 1, #launchers do
		local launcher = launchers[i]
		if launcher and (not launcher.isExist or launcher:isExist()) then
			aliveLaunchers = aliveLaunchers + 1
		end
	end
	return aliveLaunchers * self:getARMCapacityPerLauncher()
end

function SkynetIADSAbstractRadarElement:pointDefencesHaveRemainingAmmo(minNumberOfMissiles)
	local remainingEngagements = 0
	for i = 1, #self.pointDefences do
		local pointDefence = self.pointDefences[i]
		local isAlive = (not pointDefence.isDestroyed or pointDefence:isDestroyed() == false)
		local hasPower = (not pointDefence.hasWorkingPowerSource or pointDefence:hasWorkingPowerSource() == true)
		local canDefendHARM = (not pointDefence.getCanEngageHARM or pointDefence:getCanEngageHARM() == true)
		if isAlive and hasPower and canDefendHARM then
			if pointDefence.getRemainingEngagementAmmo then
				remainingEngagements = remainingEngagements + pointDefence:getRemainingEngagementAmmo()
			else
				remainingEngagements = remainingEngagements + pointDefence:getRemainingNumberOfMissiles()
				if pointDefence.getRemainingNumberOfShells then
					local shells = pointDefence:getRemainingNumberOfShells()
					if shells and shells > 0 then
						remainingEngagements = remainingEngagements + math.floor(shells / SkynetIADSAbstractRadarElement.SHELLS_PER_ENGAGEMENT)
					end
				end
			end
		end
	end
	return self:hasRequiredNumberOfMissiles(minNumberOfMissiles, remainingEngagements)
end

function SkynetIADSAbstractRadarElement:hasRequiredNumberOfMissiles(minNumberOfMissiles, remainingMissiles)
	local returnValue = false
	if ( remainingMissiles > 0 and remainingMissiles >= minNumberOfMissiles ) then
		returnValue = true
	end
	return returnValue
end

function SkynetIADSAbstractRadarElement:hasRemainingAmmoToEngageMissiles(minNumberOfMissiles)
	local remainingEngagements = self:getRemainingEngagementAmmo()
	return self:hasRequiredNumberOfMissiles(minNumberOfMissiles, remainingEngagements)
end

-- Uses per-system arm_capacity (default 1 per alive launcher) so multi-channel SHORAD/C-RAMs evaluate saturation accurately
function SkynetIADSAbstractRadarElement:hasEnoughLaunchersToEngageMissiles(minNumberOfLaunchers)
	local capacity = self:getTotalARMCapacity()
	return self:hasRequiredNumberOfMissiles(minNumberOfLaunchers, capacity)
end

function SkynetIADSAbstractRadarElement:pointDefencesHaveEnoughLaunchers(minNumberOfLaunchers)
	local totalCapacity = 0
	for i = 1, #self.pointDefences do
		local pointDefence = self.pointDefences[i]
		local isAlive = (not pointDefence.isDestroyed or pointDefence:isDestroyed() == false)
		local hasPower = (not pointDefence.hasWorkingPowerSource or pointDefence:hasWorkingPowerSource() == true)
		local canDefendHARM = (not pointDefence.getCanEngageHARM or pointDefence:getCanEngageHARM() == true)
		if isAlive and hasPower and canDefendHARM then
			local pdCapacity = 0
			if pointDefence.getTotalARMCapacity then
				pdCapacity = pointDefence:getTotalARMCapacity()
			elseif pointDefence.getLaunchers then
				pdCapacity = #pointDefence:getLaunchers()
			end
			-- Cap each PD's ARM capacity by its actual remaining engagement ammo so dry/low-ammo hulls cannot inflate capacity
			if pointDefence.getRemainingEngagementAmmo then
				local pdRemaining = pointDefence:getRemainingEngagementAmmo()
				pdCapacity = math.min(pdCapacity, pdRemaining)
			end
			totalCapacity = totalCapacity + pdCapacity
		end
	end
	return self:hasRequiredNumberOfMissiles(minNumberOfLaunchers, totalCapacity)
end

function SkynetIADSAbstractRadarElement:setIgnoreHARMSWhilePointDefencesHaveAmmo(state)
	self.iads:printOutputToLog("DEPRECATED: setIgnoreHARMSWhilePointDefencesHaveAmmo SAM Site will stay live automaticall as long as itself or it's point defences can defend against a HARM")
	return self
end

function SkynetIADSAbstractRadarElement:pruneMissilesInFlight()
	local now = (timer and timer.getTime and timer.getTime()) or 0
	local missilesInFlight = {}
	local activeSet = {}
	for i = 1, #self.missilesInFlight do
		local missile = self.missilesInFlight[i]
		local holdUntil = self.missileHoldUntil and self.missileHoldUntil[missile] or nil
		local holdActive = (holdUntil == nil) or (now < holdUntil)
		if missile and missile:isExist() and holdActive then
			table.insert(missilesInFlight, missile)
			activeSet[missile] = true
		end
	end
	self.missilesInFlight = missilesInFlight
	if self.missileHoldUntil then
		for m in pairs(self.missileHoldUntil) do
			if not activeSet[m] then
				self.missileHoldUntil[m] = nil
			end
		end
	end
end

function SkynetIADSAbstractRadarElement:hasMissilesInFlight()
	self:pruneMissilesInFlight()
	return #self.missilesInFlight > 0
end

function SkynetIADSAbstractRadarElement:getNumberOfMissilesInFlight()
	self:pruneMissilesInFlight()
	return #self.missilesInFlight
end

-- DCS does not send an event, when a missile is destroyed, so this method needs to be polled so that the missiles in flight are current, polling is done in the HARM Search call: evaluateIfTargetsContainHARMs
function SkynetIADSAbstractRadarElement:updateMissilesInFlight()
	self:pruneMissilesInFlight()
	self:goDarkIfOutOfAmmo()
	-- walder#87: once in-flight SARH/command missiles clear on an AUTONOMOUS_STATE_DARK site, go dark immediately
	if self:isAutonomousDark() and self:isActive() and #self.missilesInFlight == 0 then
		self:goDark()
	end
end

function SkynetIADSAbstractRadarElement:goDarkIfOutOfAmmo()
	if self:hasRemainingAmmo() == false and self:getActAsEW() == false then
		self:goDark()
	end
end

function SkynetIADSAbstractRadarElement:getActAsEW()
	return self.actAsEW
end	

function SkynetIADSAbstractRadarElement:setActAsEW(ewState)
	local normalized = SkynetIADSAbstractRadarElement.normalizeBoolean(ewState)
	if normalized ~= nil then
		local stateChange = false
		if normalized ~= self.actAsEW then
			stateChange = true
		end
		self.actAsEW = normalized
		if stateChange and not self:getIsAPointDefence() then
			self:informChildrenOfStateChange()
		end
	end
	if self.actAsEW == true then
		self:goLive()
	else
		self:goDark()
	end
	return self
end

function SkynetIADSAbstractRadarElement:getUnitsToAnalyse()
	local units = {}
	table.insert(units, self:getDCSRepresentation())
	if getmetatable(self:getDCSRepresentation()) == Group then
		units = self:getDCSRepresentation():getUnits()
	end
	return units
end

function SkynetIADSAbstractRadarElement:getRemainingNumberOfMissiles()
	local remainingNumberOfMissiles = 0
	for i = 1, #self.launchers do
		local launcher = self.launchers[i]
		remainingNumberOfMissiles = remainingNumberOfMissiles + launcher:getRemainingNumberOfMissiles()
	end
	return remainingNumberOfMissiles
end

function SkynetIADSAbstractRadarElement:getInitialNumberOfMissiles()
	local initalNumberOfMissiles = 0
	for i = 1, #self.launchers do
		local launcher = self.launchers[i]
		initalNumberOfMissiles = launcher:getInitialNumberOfMissiles() + initalNumberOfMissiles
	end
	return initalNumberOfMissiles
end

function SkynetIADSAbstractRadarElement:getRemainingNumberOfShells()
	local remainingNumberOfShells = 0
	for i = 1, #self.launchers do
		local launcher = self.launchers[i]
		remainingNumberOfShells = remainingNumberOfShells + launcher:getRemainingNumberOfShells()
	end
	return remainingNumberOfShells
end

function SkynetIADSAbstractRadarElement:getInitialNumberOfShells()
	local initialNumberOfShells = 0
	for i = 1, #self.launchers do
		local launcher = self.launchers[i]
		initialNumberOfShells = initialNumberOfShells + launcher:getInitialNumberOfShells()
	end
	return initialNumberOfShells
end

function SkynetIADSAbstractRadarElement:hasRemainingAmmo()
	--the launcher check is due to ew radars they have no launcher and no ammo and therefore are never out of ammo
	return ( #self.launchers == 0 ) or ((self:getRemainingNumberOfMissiles() > 0 ) or ( self:getRemainingNumberOfShells() > 0 ) )
end

function SkynetIADSAbstractRadarElement:getHARMDetectionChance()
	return self.harmDetectionChance
end

function SkynetIADSAbstractRadarElement:setHARMDetectionChance(chance)
	if chance and chance >= 0 and chance <= 100 then
		self.harmDetectionChance = chance
	end
	return self
end

local function createRadarComponent(unit, class, tableToAdd, unitPerformanceData)
	local samElement = class:create(unit)
	if type(unitPerformanceData) == "table" then
		if unitPerformanceData['fallback_range'] and samElement.setFallbackRange then
			samElement:setFallbackRange(unitPerformanceData['fallback_range'])
		end
		if unitPerformanceData['shell_range'] and samElement.setShellRange then
			samElement:setShellRange(unitPerformanceData['shell_range'])
		end
	end
	samElement:setupRangeData()
	table.insert(tableToAdd, samElement)
end

function SkynetIADSAbstractRadarElement:setupElements()
	local units = self:getUnitsToAnalyse()
	local unitTypeNames = {}
	for i = 1, #units do
		unitTypeNames[i] = units[i]:getTypeName()
	end

	self.searchRadars = {}
	self.trackingRadars = {}
	self.launchers = {}

	local candidates = {}
	for typeName, dataType in pairs(SkynetIADS.database) do
		local searchData = type(dataType['searchRadar']) == 'table' and dataType['searchRadar'] or nil
		local trackData = type(dataType['trackingRadar']) == 'table' and dataType['trackingRadar'] or nil
		local launchData = type(dataType['launchers']) == 'table' and dataType['launchers'] or nil
		local miscData = type(dataType['misc']) == 'table' and dataType['misc'] or nil

		local hasSearchRadar = (searchData ~= nil)
		local hasTrackingRadar = (trackData ~= nil)
		local hasLauncher = (launchData ~= nil)

		if hasLauncher then
			local matchedSearch = {}
			local matchedTrack = {}
			local matchedLaunch = {}
			local distinctSet = {}
			local distinctCount = 0
			local hasMiscMatch = false

			for i = 1, #units do
				local uType = unitTypeNames[i]
				if searchData and searchData[uType] ~= nil then
					table.insert(matchedSearch, { idx = i, perf = searchData[uType] })
					if not distinctSet[i] then
						distinctSet[i] = true
						distinctCount = distinctCount + 1
					end
				end
				if trackData and trackData[uType] ~= nil then
					table.insert(matchedTrack, { idx = i, perf = trackData[uType] })
					if not distinctSet[i] then
						distinctSet[i] = true
						distinctCount = distinctCount + 1
					end
				end
				if launchData and launchData[uType] ~= nil then
					table.insert(matchedLaunch, { idx = i, perf = launchData[uType] })
					if not distinctSet[i] then
						distinctSet[i] = true
						distinctCount = distinctCount + 1
					end
				end
				if miscData and miscData[uType] ~= nil then
					hasMiscMatch = true
				end
			end

			-- Completeness predicate: SR+TR+LN, SR+LN, TR+LN, or LN-only (EO/IR SHORADs)
			if (hasLauncher and hasSearchRadar and hasTrackingRadar and #matchedLaunch > 0 and #matchedSearch > 0 and #matchedTrack > 0)
				or (hasSearchRadar and hasLauncher and hasTrackingRadar == false and #matchedSearch > 0 and #matchedLaunch > 0)
				or (hasTrackingRadar and hasLauncher and hasSearchRadar == false and #matchedTrack > 0 and #matchedLaunch > 0)
				or (hasLauncher and hasSearchRadar == false and hasTrackingRadar == false and #matchedLaunch > 0) then
				local roleMaskScore = (hasTrackingRadar and 4 or 0) + (hasSearchRadar and 2 or 0) + (hasLauncher and 1 or 0)
				table.insert(candidates, {
					typeName = typeName,
					dataType = dataType,
					matchedSearch = matchedSearch,
					matchedTrack = matchedTrack,
					matchedLaunch = matchedLaunch,
					hasMiscMatch = hasMiscMatch,
					distinctMatchedUnits = distinctCount,
					roleMaskScore = roleMaskScore,
					canEngageHarm = (dataType['can_engage_harm'] == true),
					harmDetectionChance = dataType['harm_detection_chance'] or 0,
				})
			end
		end
	end

	if #candidates == 0 then
		return
	end

	table.sort(candidates, function(a, b)
		if a.hasMiscMatch ~= b.hasMiscMatch then
			return a.hasMiscMatch
		end
		if a.distinctMatchedUnits ~= b.distinctMatchedUnits then
			return a.distinctMatchedUnits > b.distinctMatchedUnits
		end
		if a.roleMaskScore ~= b.roleMaskScore then
			return a.roleMaskScore > b.roleMaskScore
		end
		if a.canEngageHarm ~= b.canEngageHarm then
			return a.canEngageHarm
		end
		if a.harmDetectionChance ~= b.harmDetectionChance then
			return a.harmDetectionChance > b.harmDetectionChance
		end
		return a.typeName < b.typeName
	end)

	local claimedSearch = {}
	local claimedTrack = {}
	local claimedLaunch = {}

	local acceptedCount = 0
	local primaryNatoName = nil
	local maxHarmDetectionChance = nil
	local anyCanEngageHARM = false
	local allFireOnMarch = true
	local maxArmCapacity = 1
	local maxShellsPerEngagement = nil

	for c = 1, #candidates do
		local cand = candidates[c]
		local newSearch = {}
		local newTrack = {}
		local newLaunch = {}

		for i = 1, #cand.matchedSearch do
			local m = cand.matchedSearch[i]
			if not claimedSearch[m.idx] then
				table.insert(newSearch, m)
			end
		end
		for i = 1, #cand.matchedTrack do
			local m = cand.matchedTrack[i]
			if not claimedTrack[m.idx] then
				table.insert(newTrack, m)
			end
		end
		for i = 1, #cand.matchedLaunch do
			local m = cand.matchedLaunch[i]
			if not claimedLaunch[m.idx] then
				table.insert(newLaunch, m)
			end
		end

		if (#newSearch + #newTrack + #newLaunch) > 0 then
			acceptedCount = acceptedCount + 1
			for i = 1, #newSearch do
				local m = newSearch[i]
				claimedSearch[m.idx] = true
				createRadarComponent(units[m.idx], SkynetIADSSAMSearchRadar, self.searchRadars, m.perf)
			end
			for i = 1, #newTrack do
				local m = newTrack[i]
				claimedTrack[m.idx] = true
				createRadarComponent(units[m.idx], SkynetIADSSAMTrackingRadar, self.trackingRadars, m.perf)
			end
			for i = 1, #newLaunch do
				local m = newLaunch[i]
				claimedLaunch[m.idx] = true
				createRadarComponent(units[m.idx], SkynetIADSSAMLauncher, self.launchers, m.perf)
			end

			local dt = cand.dataType
			if primaryNatoName == nil and dt['name'] and dt['name']['NATO'] then
				primaryNatoName = dt['name']['NATO']
			end
			local harmChance = dt['harm_detection_chance']
			if harmChance ~= nil and (maxHarmDetectionChance == nil or harmChance > maxHarmDetectionChance) then
				maxHarmDetectionChance = harmChance
			end
			if dt['can_engage_harm'] == true then
				anyCanEngageHARM = true
			end
			if dt['fire_on_march'] ~= true then
				allFireOnMarch = false
			end
			local armCap = dt['arm_capacity'] or 1
			if armCap > maxArmCapacity then
				maxArmCapacity = armCap
			end
			local shells = dt['shells_per_engagement']
			if shells and shells > 0 and (maxShellsPerEngagement == nil or shells > maxShellsPerEngagement) then
				maxShellsPerEngagement = shells
			end
		end
	end

	if acceptedCount > 0 then
		if maxHarmDetectionChance ~= nil then
			self:setHARMDetectionChance(maxHarmDetectionChance)
		end
		self.dataBaseSupportedTypesCanEngageHARM = anyCanEngageHARM
		self.dataBaseSupportedTypesCanFireOnMarch = allFireOnMarch
		self.armCapacityPerLauncher = maxArmCapacity
		if maxShellsPerEngagement ~= nil then
			self.shellsPerEngagement = maxShellsPerEngagement
		end
		self:setCanEngageHARM(self.dataBaseSupportedTypesCanEngageHARM)
		if primaryNatoName ~= nil then
			self:buildNatoName(primaryNatoName)
		end
		if (#self.launchers > 0 or #self.searchRadars > 0 or #self.trackingRadars > 0)
			and self.iads and self.iads.registerElementLaunchers then
			self.iads:registerElementLaunchers(self)
		end
	end
end

function SkynetIADSAbstractRadarElement:setCanEngageHARM(canEngage)
	local normalized = SkynetIADSAbstractRadarElement.normalizeBoolean(canEngage)
	if normalized ~= nil then
		self.canEngageHARM = normalized
		if ( normalized == true and self:getCanEngageAirWeapons() == false ) then
			self:setCanEngageAirWeapons(true)
		end
	end
	return self
end

function SkynetIADSAbstractRadarElement:getCanEngageHARM()
	return self.canEngageHARM
end

function SkynetIADSAbstractRadarElement:setCanEngageAirWeapons(engageAirWeapons)
	local normalized = SkynetIADSAbstractRadarElement.normalizeBoolean(engageAirWeapons)
	if normalized == nil then
		return self
	end
	if self:isDestroyed() == false then
		local controller = self:isGroundUnit() and self:getController() or nil
		if ( normalized == true ) then
			if controller then
				controller:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ENGAGE_AIR_WEAPONS, true)
			end
			--its important that we set var to true here, to prevent recursion in setCanEngageHARM
			self.engageAirWeapons = true
			--we set the original value we got when loading info about the SAM site
			self:setCanEngageHARM(self.dataBaseSupportedTypesCanEngageHARM)
		else
			if controller then
				controller:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ENGAGE_AIR_WEAPONS, false)
			end
			self:setCanEngageHARM(false)
			self.engageAirWeapons = false
		end
	end
	return self
end

function SkynetIADSAbstractRadarElement:getCanEngageAirWeapons()
	return self.engageAirWeapons
end

function SkynetIADSAbstractRadarElement:buildNatoName(natoName)
	--we shorten the SA-XX names and don't return their code names eg goa, gainful..
	local pos = natoName:find(" ")
	local prefix = natoName:sub(1, 2)
	if string.lower(prefix) == 'sa' and pos ~= nil then
		self.natoName = natoName:sub(1, (pos-1))
	else
		self.natoName = natoName
	end
end

function SkynetIADSAbstractRadarElement:analyseAndAddUnit(class, tableToAdd, unitData)
	local units = self:getUnitsToAnalyse()
	for i = 1, #units do
		local unit = units[i]
		self:buildSingleUnit(unit, class, tableToAdd, unitData)
	end
end

function SkynetIADSAbstractRadarElement:buildSingleUnit(unit, class, tableToAdd, unitData)
	local unitTypeName = unit:getTypeName()
	for unitName, unitPerformanceData in pairs(unitData) do
		if unitName == unitTypeName then
			local samElement = class:create(unit)
			if type(unitPerformanceData) == "table" then
				if unitPerformanceData['fallback_range'] and samElement.setFallbackRange then
					samElement:setFallbackRange(unitPerformanceData['fallback_range'])
				end
				if unitPerformanceData['shell_range'] and samElement.setShellRange then
					samElement:setShellRange(unitPerformanceData['shell_range'])
				end
			end
			samElement:setupRangeData()
			table.insert(tableToAdd, samElement)
		end
	end
end

function SkynetIADSAbstractRadarElement:getController()
	local dcsRepresentation = self:getDCSRepresentation()
	if dcsRepresentation:isExist() then
		return dcsRepresentation:getController()
	else
		return nil
	end
end

function SkynetIADSAbstractRadarElement:getLaunchers()
	return self.launchers
end

function SkynetIADSAbstractRadarElement:getSearchRadars()
	return self.searchRadars
end

function SkynetIADSAbstractRadarElement:getTrackingRadars()
	return self.trackingRadars
end

function SkynetIADSAbstractRadarElement:getRadars()
	local radarUnits = {}	
	for i = 1, #self.searchRadars do
		table.insert(radarUnits, self.searchRadars[i])
	end	
	for i = 1, #self.trackingRadars do
		table.insert(radarUnits, self.trackingRadars[i])
	end
	return radarUnits
end

function SkynetIADSAbstractRadarElement:setGoLiveRangeInPercent(percent)
	if percent ~= nil then
		self.firingRangePercent = percent	
		for i = 1, #self.launchers do
			local launcher = self.launchers[i]
			launcher:setFiringRangePercent(self.firingRangePercent)
		end
		for i = 1, #self.searchRadars do
			local radar = self.searchRadars[i]
			radar:setFiringRangePercent(self.firingRangePercent)
		end
	end
	return self
end

function SkynetIADSAbstractRadarElement:getGoLiveRangeInPercent()
	return self.firingRangePercent
end

function SkynetIADSAbstractRadarElement:setEngagementZone(engagementZone)
	local normalized = SkynetIADSAbstractRadarElement.normalizeEngagementZone(engagementZone)
	if normalized ~= nil then
		self.goLiveRange = normalized
	end
	return self
end

function SkynetIADSAbstractRadarElement:getEngagementZone()
	return self.goLiveRange
end

function SkynetIADSAbstractRadarElement:getReferenceUnits()
	local radars = self:getRadars()
	if #radars > 0 then
		return radars
	end
	return self:getLaunchers()
end

function SkynetIADSAbstractRadarElement:getDistanceMetersToContact(contact)
	local referenceUnits = self:getReferenceUnits()
	local minDist = nil
	local contactPos = contact:getPosition().p
	for i = 1, #referenceUnits do
		local refUnit = referenceUnits[i]
		if refUnit:isExist() then
			local dist = mist.utils.get2DDist(refUnit:getPosition().p, contactPos)
			if minDist == nil or dist < minDist then
				minDist = dist
			end
		end
	end
	return minDist
end

function SkynetIADSAbstractRadarElement:getPointDefenceEngagementRangeInMeters()
	local maxRange = 0
	for i = 1, #self.launchers do
		local launcher = self.launchers[i]
		if launcher:isExist() then
			maxRange = math.max(maxRange, launcher:getRange() or 0)
		end
	end
	if maxRange == 0 then
		for i = 1, #self.searchRadars do
			local radar = self.searchRadars[i]
			if radar:isExist() then
				maxRange = math.max(maxRange, radar:getMaxRangeFindingTarget() or 0)
			end
		end
	end
	if maxRange == 0 then
		maxRange = SkynetIADSAbstractRadarElement.PD_FALLBACK_RANGE_METERS
	end
	return maxRange
end

function SkynetIADSAbstractRadarElement:getPointDefenceWakeRangeInMeters(speedKT)
	local pdRange = self:getPointDefenceEngagementRangeInMeters()
	local rangeByMultiplier = pdRange * SkynetIADSAbstractRadarElement.PD_WAKE_RANGE_MULTIPLIER
	local rangeByLead = pdRange
	if speedKT and speedKT > 0 then
		local speedMPS = speedKT * 0.514444
		local leadMeters = math.min(speedMPS * SkynetIADSAbstractRadarElement.PD_WAKE_LEAD_SECONDS, SkynetIADSAbstractRadarElement.PD_WAKE_MAX_LEAD_METERS)
		rangeByLead = pdRange + leadMeters
	end
	return math.max(rangeByMultiplier, rangeByLead)
end

function SkynetIADSAbstractRadarElement:isIncomingMunitionStillThreatening(munitionContact)
	if not munitionContact then
		return false
	end
	if munitionContact:getAge() >= self.objectsIdentifiedAsHarmsMaxTargetAge then
		return false
	end
	if munitionContact.isExist and not munitionContact:isExist() then
		return false
	end
	if #self.pointDefences == 0 then
		return false
	end
	local speedKT = (munitionContact.getGroundSpeedInKnots and munitionContact:getGroundSpeedInKnots(0)) or 0
	-- Small 1.15x exit hysteresis prevents boundary flapping while releasing PDs once a transiting cruise missile flies away
	return self:isMunitionWithinAnyPointDefenceWakeRange(munitionContact, speedKT, 1.15)
end

function SkynetIADSAbstractRadarElement:hasActiveIncomingMunitions()
	for i = 1, #self.objectsIdentifiedAsHarms do
		local harm = self.objectsIdentifiedAsHarms[i]
		if harm and harm:getAge() < self.objectsIdentifiedAsHarmsMaxTargetAge and (not harm.isExist or harm:isExist()) then
			return true
		end
	end
	for i = 1, #self.objectsIdentifiedAsIncomingMunitions do
		local munition = self.objectsIdentifiedAsIncomingMunitions[i]
		if self:isIncomingMunitionStillThreatening(munition) then
			return true
		end
	end
	return false
end

function SkynetIADSAbstractRadarElement:goLive()
	if self.aiState == true then
		self:syncExternalJammerROE()
		return
	end
	if ( self.aiState == false and self:hasWorkingPowerSource() and self.harmSilenceID == nil and not self:isAutonomousDark() )
	and (self:hasRemainingAmmo() == true  )
	then
		if self:isDestroyed() == false then
			if self:isNavalUnit() then
				local cont = self:getGroupController()
				if cont then
					if not self:isJammedByExternalEW() then
						cont:setOption(SkynetIADSAbstractRadarElement.NAVAL_OPT_ROE, SkynetIADSAbstractRadarElement.NAVAL_VAL_ROE_OPEN_FIRE)
						self.roeDeferredByExternalJam = false
					else
						self.roeDeferredByExternalJam = true
					end
				end
			elseif self:isAirUnit() then
				if self:getDCSRepresentation().enableEmission then
					self:getDCSRepresentation():enableEmission(true)
				end
			else
				local cont = self:getController()
				if cont then
					cont:setOnOff(true)
					self:disableNativeEvasionOfARM()
					cont:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ALARM_STATE, SkynetIADSAbstractRadarElement.GROUND_VAL_ALARM_RED)
					if not self:isJammedByExternalEW() then
						cont:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ROE, SkynetIADSAbstractRadarElement.GROUND_VAL_ROE_OPEN_FIRE)
						self.roeDeferredByExternalJam = false
					else
						self.roeDeferredByExternalJam = true
					end
				end
				self:getDCSRepresentation():enableEmission(true)
			end
			self.goLiveTime = timer.getTime()
			self.aiState = true
		end
		self:syncDarkGroupState()
		-- Do not put point defences back to sleep while munitions are actively closing on the site
		if not self:hasActiveIncomingMunitions() then
			self:pointDefencesStopActingAsEW()
		end
		if  self.iads:getDebugSettings().radarWentLive then
			self.iads:printOutputToLog("GOING LIVE: "..self:getDescription())
		end
		self:scanForHarms()
	end
end

function SkynetIADSAbstractRadarElement:pointDefencesStopActingAsEW()
	for i = 1, #self.pointDefences do
		local pointDefence = self.pointDefences[i]
		pointDefence:setActAsEW(false)
	end
end


function SkynetIADSAbstractRadarElement:isHARMTrackedByOtherActiveRadar(harmContact)
	if not harmContact then
		return false
	end
	if harmContact.isExist and not harmContact:isExist() then
		return true
	end
	local updateInterval = (self.iads and self.iads.contactUpdateInterval) or 5
	local maxExternalTrackAge = math.max(updateInterval * 2, 10)
	if harmContact.getAge and harmContact:getAge() > maxExternalTrackAge then
		return false
	end
	if not harmContact.getAbstractRadarElementsDetected then
		return false
	end
	local radars = harmContact:getAbstractRadarElementsDetected()
	if not radars then
		return false
	end
	for i = 1, #radars do
		local radar = radars[i]
		if radar and radar ~= self then
			local isAlive = (not radar.isDestroyed or radar:isDestroyed() == false)
			local hasPower = (not radar.hasWorkingPowerSource or radar:hasWorkingPowerSource() == true)
			local hasConnection = (not radar.hasActiveConnectionNode or radar:hasActiveConnectionNode() == true)
			local isActive = (radar.isActive and radar:isActive() == true)
			local isEvading = (radar.isDefendingHARM and radar:isDefendingHARM() == true)
			if isAlive and hasPower and hasConnection and isActive and not isEvading then
				return true
			end
		end
	end
	return false
end

function SkynetIADSAbstractRadarElement:areAllTrackedHARMsCoveredByOtherActiveRadars()
	local hasLiveHARM = false
	for i = 1, #self.objectsIdentifiedAsHarms do
		local harm = self.objectsIdentifiedAsHarms[i]
		if harm and (not harm.isExist or harm:isExist()) then
			hasLiveHARM = true
			if not self:isHARMTrackedByOtherActiveRadar(harm) then
				return false
			end
		end
	end
	return hasLiveHARM
end

function SkynetIADSAbstractRadarElement:goDark()
	local hasPower = self:hasWorkingPowerSource()
	local canGoDark = false
	if hasPower == false then
		-- Unpowered radar cannot emit: go dark immediately regardless of contacts or missiles in flight
		canGoDark = true
	elseif self.aiState == true then
		if self.harmSilenceID ~= nil then
			canGoDark = true
		elseif self:isAutonomousDark() and self:hasMissilesInFlight() == false then
			-- walder#87: live site losing C2 under AUTONOMOUS_STATE_DARK shuts down once in-flight missiles clear
			canGoDark = true
		elseif self:hasMissilesInFlight() == false and (#self:getDetectedTargets() == 0 or self:hasRemainingAmmo() == false) then
			canGoDark = true
		end
	end
	if canGoDark then
		if self:isDestroyed() == false and not self:isNavalUnit() then
			if self:getDCSRepresentation().enableEmission then
				self:getDCSRepresentation():enableEmission(false)
			end
		end
		-- point defence will only go live if the Radar Emitting site it is protecting goes dark due to defending against a HARM
		if (self.harmSilenceID ~= nil) then
			if #self.objectsIdentifiedAsHarms == 0 or self:getAutonomousState() == true or not self:areAllTrackedHARMsCoveredByOtherActiveRadars() then
				self:pointDefencesGoLive()
			else
				self:pointDefencesGoLiveForTrackedMunitions()
			end
			if self:isDestroyed() == false and self:isGroundUnit() then
				local controller = self:getController()
				if controller then
					if self:shouldUseLegacyAIOnOffForStationaryHARM() then
						-- Optional legacy opt-in strictly for stationary sites if a future DCS MP patch regresses enableEmission(false)
						controller:setOnOff(false)
					else
						-- DCS 2.9: enableEmission(false) + ALARM_STATE.GREEN lets ActMobile SAMs drive away instead of freezing in place
						controller:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ALARM_STATE, SkynetIADSAbstractRadarElement.GROUND_VAL_ALARM_GREEN)
					end
				end
			end
		end
		self.aiState = false
		self:stopScanningForHARMs()
		self.cachedTargets = {}
		self:syncDarkGroupState()
		if self.iads:getDebugSettings().samWentDark then
			self.iads:printOutputToLog("GOING DARK: "..self:getDescription())
		end
	end
end

function SkynetIADSAbstractRadarElement:pointDefencesGoLive()
	local setActive = false
	for i = 1, #self.pointDefences do
		local pointDefence = self.pointDefences[i]
		local isAlive = (not pointDefence.isDestroyed or pointDefence:isDestroyed() == false)
		local hasPower = (not pointDefence.hasWorkingPowerSource or pointDefence:hasWorkingPowerSource() == true)
		local hasAmmo = (not pointDefence.hasRemainingAmmo or pointDefence:hasRemainingAmmo() == true)
		if isAlive and hasPower and hasAmmo and ( pointDefence:getActAsEW() == false ) then
			setActive = true
			pointDefence:setActAsEW(true)
		end
	end
	return setActive
end

function SkynetIADSAbstractRadarElement:pointDefencesGoLiveForMunition(munitionContact, speedKT)
	local setActive = false
	for i = 1, #self.pointDefences do
		local pointDefence = self.pointDefences[i]
		local isAlive = (not pointDefence.isDestroyed or pointDefence:isDestroyed() == false)
		local hasPower = (not pointDefence.hasWorkingPowerSource or pointDefence:hasWorkingPowerSource() == true)
		local hasAmmo = (not pointDefence.hasRemainingAmmo or pointDefence:hasRemainingAmmo() == true)
		if isAlive and hasPower and hasAmmo then
			local distMeters = nil
			if pointDefence.getDistanceMetersToContact then
				distMeters = pointDefence:getDistanceMetersToContact(munitionContact)
			end
			if distMeters == nil then
				distMeters = self:getDistanceMetersToContact(munitionContact)
			end
			local wakeRangeMeters = nil
			if pointDefence.getPointDefenceWakeRangeInMeters then
				wakeRangeMeters = pointDefence:getPointDefenceWakeRangeInMeters(speedKT)
			end
			if distMeters == nil or wakeRangeMeters == nil or distMeters <= wakeRangeMeters then
				if pointDefence:getActAsEW() == false then
					setActive = true
					pointDefence:setActAsEW(true)
				end
			end
		end
	end
	return setActive
end

function SkynetIADSAbstractRadarElement:isMunitionWithinAnyPointDefenceWakeRange(munitionContact, speedKT, rangeScale)
	local scale = rangeScale or 1.0
	for i = 1, #self.pointDefences do
		local pointDefence = self.pointDefences[i]
		local isAlive = (not pointDefence.isDestroyed or pointDefence:isDestroyed() == false)
		local hasPower = (not pointDefence.hasWorkingPowerSource or pointDefence:hasWorkingPowerSource() == true)
		local hasAmmo = (not pointDefence.hasRemainingAmmo or pointDefence:hasRemainingAmmo() == true)
		if isAlive and hasPower and hasAmmo then
			local distMeters = nil
			if pointDefence.getDistanceMetersToContact then
				distMeters = pointDefence:getDistanceMetersToContact(munitionContact)
			end
			if distMeters == nil then
				distMeters = self:getDistanceMetersToContact(munitionContact)
			end
			if distMeters ~= nil and pointDefence.getPointDefenceWakeRangeInMeters then
				if distMeters <= (pointDefence:getPointDefenceWakeRangeInMeters(speedKT) * scale) then
					return true
				end
			end
		end
	end
	return false
end

function SkynetIADSAbstractRadarElement:pointDefencesGoLiveForTrackedMunitions()
	local setActive = false
	for i = 1, #self.objectsIdentifiedAsHarms do
		local harm = self.objectsIdentifiedAsHarms[i]
		if harm and (not harm.isExist or harm:isExist()) then
			if self:pointDefencesGoLiveForMunition(harm, harm:getGroundSpeedInKnots(0)) then
				setActive = true
			end
		end
	end
	for i = 1, #self.objectsIdentifiedAsIncomingMunitions do
		local munition = self.objectsIdentifiedAsIncomingMunitions[i]
		if munition and (not munition.isExist or munition:isExist()) then
			if self:pointDefencesGoLiveForMunition(munition, munition:getGroundSpeedInKnots(0)) then
				setActive = true
			end
		end
	end
	return setActive
end

function SkynetIADSAbstractRadarElement:isActive()
	return self.aiState
end

function SkynetIADSAbstractRadarElement:isTargetInRange(target)

	local hasWorkingSearchRadar = self:hasWorkingSearchRadars()
	local isSearchRadarInRange = false
	local isTrackingRadarInRange = false
	local isLauncherInRange = false
	for i = 1, #self.searchRadars do
		local searchRadar = self.searchRadars[i]
		if searchRadar:isInRange(target) then
			isSearchRadarInRange = true
			break
		end
	end
	
	if not hasWorkingSearchRadar or self.goLiveRange == SkynetIADSAbstractRadarElement.GO_LIVE_WHEN_IN_KILL_ZONE then
		
		isLauncherInRange = ( #self.launchers == 0 )
		for i = 1, #self.launchers do
			local launcher = self.launchers[i]
			if launcher:isInRange(target) then
				isLauncherInRange = true
				break
			end
		end
		
		isTrackingRadarInRange = ( #self.trackingRadars == 0 )
		for i = 1, #self.trackingRadars do
			local trackingRadar = self.trackingRadars[i]
			if trackingRadar:isInRange(target) then
				isTrackingRadarInRange = true
				break
			end
		end
	else
		isLauncherInRange = true
		isTrackingRadarInRange = true
	end
	return  ((isSearchRadarInRange or not hasWorkingSearchRadar) and isTrackingRadarInRange and isLauncherInRange )
end

function SkynetIADSAbstractRadarElement:isInRadarDetectionRangeOf(abstractRadarElement)
	local radars = self:getReferenceUnits()
	local abstractRadarElementRadars = abstractRadarElement:getRadars()
	for i = 1, #radars do
		local radar = radars[i]
		for j = 1, #abstractRadarElementRadars do
			local abstractRadarElementRadar = abstractRadarElementRadars[j]
			if  abstractRadarElementRadar:isExist() and radar:isExist() then
				local distance = self:getDistanceToUnit(radar:getDCSRepresentation():getPosition().p, abstractRadarElementRadar:getDCSRepresentation():getPosition().p)	
				if abstractRadarElementRadar:getMaxRangeFindingTarget() >= distance then
					return true
				end
			end
		end
	end
	return false
end

function SkynetIADSAbstractRadarElement:getDistanceToUnit(unitPosA, unitPosB)
	return mist.utils.round(mist.utils.get2DDist(unitPosA, unitPosB, 0))
end

function SkynetIADSAbstractRadarElement:hasWorkingRadar()
	local radars = self:getRadars()
	for i = 1, #radars do
		local radar = radars[i]
		if radar:isRadarWorking() == true then
			return true
		end
	end
	return false
end

function SkynetIADSAbstractRadarElement:hasWorkingSearchRadars()
	for i = 1, #self.searchRadars do
		local radar = self.searchRadars[i]
		if radar:isRadarWorking() == true then
			return true
		end
	end
	return false
end

function SkynetIADSAbstractRadarElement:jam(successProbability)
	if self:isDestroyed() == false then
		local controller = self:isNavalUnit() and self:getGroupController() or self:getController()
		if not controller then
			return
		end
		local roeId, roeHold, roeOpen
		if self:isNavalUnit() then
			roeId = SkynetIADSAbstractRadarElement.NAVAL_OPT_ROE
			roeHold = SkynetIADSAbstractRadarElement.NAVAL_VAL_ROE_WEAPON_HOLD
			roeOpen = SkynetIADSAbstractRadarElement.NAVAL_VAL_ROE_OPEN_FIRE
		elseif self:isGroundUnit() then
			roeId = SkynetIADSAbstractRadarElement.GROUND_OPT_ROE
			roeHold = SkynetIADSAbstractRadarElement.GROUND_VAL_ROE_WEAPON_HOLD
			roeOpen = SkynetIADSAbstractRadarElement.GROUND_VAL_ROE_OPEN_FIRE
		else
			return
		end
		local probability = math.random(1, 100)
		if self.iads:getDebugSettings().jammerProbability then
			self.iads:printOutputToLog("JAMMER: "..self:getDescription()..": Probability: "..successProbability)
		end
		if successProbability > probability then
			controller:setOption(roeId, roeHold)
			if self.iads:getDebugSettings().jammerProbability then
				self.iads:printOutputToLog("JAMMER: "..self:getDescription()..": jammed, setting to weapon hold")
			end
		else
			if not self:isJammedByExternalEW() then
				controller:setOption(roeId, roeOpen)
				self.roeDeferredByExternalJam = false
				if self.iads:getDebugSettings().jammerProbability then
					self.iads:printOutputToLog("JAMMER: "..self:getDescription()..": jammed, setting to open fire")
				end
			else
				self.roeDeferredByExternalJam = true
			end
		end
		self.lastJammerUpdate = timer:getTime()
	end
end

function SkynetIADSAbstractRadarElement:scanForHarms()
	self:stopScanningForHARMs()
	local interval = SkynetIADSAbstractRadarElement.HARM_SCAN_INTERVAL_SECONDS
	local startTime = (self.iads and self.iads.getNextHarmScanStartTime and self.iads:getNextHarmScanStartTime(interval)) or (timer.getTime() + 1)
	self.harmScanID = mist.scheduleFunction(SkynetIADSAbstractRadarElement.evaluateIfTargetsContainHARMs, {self}, startTime, interval)
end

function SkynetIADSAbstractRadarElement:isScanningForHARMs()
	return self.harmScanID ~= nil
end

function SkynetIADSAbstractRadarElement:isDefendingHARM()
	return self.harmSilenceID ~= nil
end

function SkynetIADSAbstractRadarElement:stopScanningForHARMs()
	mist.removeFunction(self.harmScanID)
	self.harmScanID = nil
end

function SkynetIADSAbstractRadarElement:goSilentToEvadeHARM(timeToImpact)
	if not self:isGroundUnit() then
		return
	end
	mist.removeFunction(self.harmSilenceID)
	self.harmSilenceID = nil
	self.harmShutdownTime = 0
	if ( timeToImpact == nil ) then
		timeToImpact = 0
	end
	
	self.minHarmShutdownTime = self:calculateMinimalShutdownTimeInSeconds(timeToImpact)
	self.maxHarmShutDownTime = self:calculateMaximalShutdownTimeInSeconds(self.minHarmShutdownTime)
	
	self.harmShutdownTime = self:calculateHARMShutdownTime()
	if self.iads:getDebugSettings().harmDefence then
		self.iads:printOutputToLog("HARM DEFENCE SHUTTING DOWN: "..self:getDCSName().." | FOR: "..self.harmShutdownTime.." seconds | TTI: "..timeToImpact)
	end
	self.harmSilenceID = mist.scheduleFunction(SkynetIADSAbstractRadarElement.finishHarmDefence, {self}, timer.getTime() + self.harmShutdownTime, 1)
	self:goDark()

	-- if we are a mobile SkynetIADSSamSite and harmShutdownTime exceeds mobileMaxEmissionTime, relocate now
	if(getmetatable(self) == SkynetIADSSamSite and self:getActMobile() and not self:getIsAPointDefence() and not self:getAutonomousState() and self.mobilePhase == SkynetIADSSamSite.MOBILE_PHASE_SHOOT and timer.getTime() + self.harmShutdownTime > self.mobilePhaseBeginTime + self.mobilePhaseEmissionTimeMax) then
		self:relocateNow(self:selectNewLocation())
	end
end

function SkynetIADSAbstractRadarElement:getHARMShutdownTime()
	return self.harmShutdownTime
end

function SkynetIADSAbstractRadarElement:calculateHARMShutdownTime()
	local shutDownTime = math.random(self.minHarmShutdownTime, self.maxHarmShutDownTime)
	return shutDownTime
end

function SkynetIADSAbstractRadarElement.finishHarmDefence(self)
	mist.removeFunction(self.harmSilenceID)
	self.harmSilenceID = nil
	self.harmShutdownTime = 0

	self:cleanUpOldObjectsIdentifiedAsHARMS()
	if not self:hasActiveIncomingMunitions() then
		self:pointDefencesStopActingAsEW()
	end
	
	if ( self:getAutonomousState() == true ) then
		self:goAutonomous()
	end	
end

function SkynetIADSAbstractRadarElement:getDetectedTargets()
	if ( timer.getTime() - self.cachedTargetsCurrentAge > self.cachedTargetsMaxAge ) or ( timer.getTime() - self.goLiveTime < self.noCacheActiveForSecondsAfterGoLive ) then
		self.cachedTargets = {}
		self.cachedTargetsCurrentAge = timer.getTime()
		if self:hasWorkingPowerSource() and self:isDestroyed() == false then
			local targets = self:getController():getDetectedTargets(Controller.Detection.RADAR)
			for i = 1, #targets do
				local target = targets[i]
				-- there are cases when a destroyed object is still visible as a target to the radar, don't add it, will cause errors everywhere the dcs object is accessed
				if target.object then
					local iadsTarget = SkynetIADSContact:create(target, self)
					iadsTarget:refresh()
					if self:isTargetInRange(iadsTarget) then
						table.insert(self.cachedTargets, iadsTarget)
					end
				end
			end
		end
	end
	return self.cachedTargets
end

function SkynetIADSAbstractRadarElement:getSecondsToImpact(distanceNM, speedKT)
	local tti = 0
	if speedKT > 0 then
		tti = mist.utils.round((distanceNM / speedKT) * 3600, 0)
		if tti < 0 then
			tti = 0
		end
	end
	return tti
end

function SkynetIADSAbstractRadarElement:getDistanceInMetersToContact(radarUnit, point)
	return mist.utils.round(mist.utils.get3DDist(radarUnit:getPosition().p, point), 0)
end

function SkynetIADSAbstractRadarElement:calculateMinimalShutdownTimeInSeconds(timeToImpact)
	return timeToImpact + self.minHarmPresetShutdownTime
end

function SkynetIADSAbstractRadarElement:calculateMaximalShutdownTimeInSeconds(minShutdownTime)	
	return minShutdownTime + mist.random(1, self.maxHarmPresetShutdownTime)
end

function SkynetIADSAbstractRadarElement:calculateImpactPoint(target, distanceInMeters)
	-- distance needs to be incremented by a certain value for ip calculation to work, check why presumably due to rounding errors in the previous distance calculation
	return land.getIP(target:getPosition().p, target:getPosition().x, distanceInMeters + 50)
end

function SkynetIADSAbstractRadarElement:shallReactToHARM()
	return self.harmDetectionChance >=  math.random(1, 100)
end

-- will only check for missiles, if DCS ads AAA than can engage HARMs then this code must be updated:
function SkynetIADSAbstractRadarElement:shallIgnoreHARMShutdown()
	local numOfHarms = self:getNumberOfObjectsItentifiedAsHARMS()
	--[[
	self.iads:printOutputToLog("Self enough launchers: "..tostring(self:hasEnoughLaunchersToEngageMissiles(numOfHarms)))
	self.iads:printOutputToLog("Self enough missiles: "..tostring(self:hasRemainingAmmoToEngageMissiles(numOfHarms)))
	self.iads:printOutputToLog("PD enough missiles: "..tostring(self:pointDefencesHaveRemainingAmmo(numOfHarms)))
	self.iads:printOutputToLog("PD enough launchers: "..tostring(self:pointDefencesHaveEnoughLaunchers(numOfHarms)))
	--]]
	return ( ((self:hasEnoughLaunchersToEngageMissiles(numOfHarms) and self:hasRemainingAmmoToEngageMissiles(numOfHarms) and self:getCanEngageHARM()) or (self:pointDefencesHaveRemainingAmmo(numOfHarms) and self:pointDefencesHaveEnoughLaunchers(numOfHarms))))
end

function SkynetIADSAbstractRadarElement:getHARMLookaheadNM(speedKT)
	local dynamicNM = 0
	if speedKT and speedKT > 0 then
		dynamicNM = (speedKT / 3600) * SkynetIADSAbstractRadarElement.HARM_LOOKAHEAD_TTI_SECONDS
	end
	local lookaheadNM = math.max(SkynetIADSAbstractRadarElement.HARM_LOOKAHEAD_NM, dynamicNM)
	if lookaheadNM > SkynetIADSAbstractRadarElement.HARM_LOOKAHEAD_MAX_NM then
		lookaheadNM = SkynetIADSAbstractRadarElement.HARM_LOOKAHEAD_MAX_NM
	end
	return lookaheadNM
end

function SkynetIADSAbstractRadarElement:informOfHARM(harmContact)
	if not self:isGroundUnit() then
		return
	end
	local radars = self:getReferenceUnits()
	local speedKT = harmContact:getGroundSpeedInKnots(0)
	local lookaheadNM = self:getHARMLookaheadNM(speedKT)
	local shortestTTI = nil
	local threatDetected = false
	for j = 1, #radars do
		local radar = radars[j]
		if radar:isExist() then
			local distanceNM = mist.utils.metersToNM(self:getDistanceInMetersToContact(radar, harmContact:getPosition().p))
			local harmToSAMHeading = mist.utils.toDegree(mist.utils.getHeadingPoints(harmContact:getPosition().p, radar:getPosition().p))
			local harmToSAMAspect = self:calculateAspectInDegrees(harmContact:getMagneticHeading(), harmToSAMHeading)
			local secondsToImpact = self:getSecondsToImpact(distanceNM, speedKT)
			if ( harmToSAMAspect < SkynetIADSAbstractRadarElement.HARM_TO_SAM_ASPECT and distanceNM < lookaheadNM ) then
				threatDetected = true
				if shortestTTI == nil or secondsToImpact < shortestTTI then
					shortestTTI = secondsToImpact
				end
			end
		end
	end
	if threatDetected then
		self:addObjectIdentifiedAsHARM(harmContact)
		if ( #self:getPointDefences() > 0 and self:pointDefencesGoLiveForMunition(harmContact, speedKT) == true and self.iads:getDebugSettings().harmDefence ) then
			self.iads:printOutputToLog("POINT DEFENCES GOING LIVE FOR: "..self:getDCSName().." | TTI: "..tostring(shortestTTI))
		end
		if ( self:getIsAPointDefence() == false and ( self:isDefendingHARM() == false or ( self:getHARMShutdownTime() < shortestTTI ) ) and self:shallIgnoreHARMShutdown() == false) then
			self:goSilentToEvadeHARM(shortestTTI)
		end
	end
end

function SkynetIADSAbstractRadarElement:informOfIncomingMunition(munitionContact)
	if #self:getPointDefences() == 0 then
		return
	end
	local referenceUnits = self:getReferenceUnits()
	local speedKT = munitionContact:getGroundSpeedInKnots(0)
	local headingTowardSite = false
	for j = 1, #referenceUnits do
		local unit = referenceUnits[j]
		if unit:isExist() then
			local distanceMeters = self:getDistanceInMetersToContact(unit, munitionContact:getPosition().p)
			local toSiteHeading = mist.utils.toDegree(mist.utils.getHeadingPoints(munitionContact:getPosition().p, unit:getPosition().p))
			local aspect = self:calculateAspectInDegrees(munitionContact:getMagneticHeading(), toSiteHeading)
			if aspect < SkynetIADSAbstractRadarElement.MUNITION_TO_SAM_ASPECT or distanceMeters <= 3000 then
				headingTowardSite = true
				break
			end
		end
	end
	if headingTowardSite then
		local pdWoken = self:pointDefencesGoLiveForMunition(munitionContact, speedKT)
		if pdWoken or self:isMunitionWithinAnyPointDefenceWakeRange(munitionContact, speedKT) then
			self:addObjectIdentifiedAsIncomingMunition(munitionContact)
			if pdWoken and self.iads:getDebugSettings().harmDefence then
				local munitionName = (munitionContact.getRawTypeName and munitionContact:getRawTypeName()) or munitionContact:getTypeName()
				self.iads:printOutputToLog("POINT DEFENCES GOING LIVE FOR INCOMING MUNITION: "..self:getDCSName().." | MUNITION: "..tostring(munitionName))
			end
		end
	end
end

function SkynetIADSAbstractElement:addObjectIdentifiedAsHARM(harmContact)
	self:insertToTableIfNotAlreadyAdded(self.objectsIdentifiedAsHarms, harmContact)
end

function SkynetIADSAbstractRadarElement:addObjectIdentifiedAsIncomingMunition(munitionContact)
	self:insertToTableIfNotAlreadyAdded(self.objectsIdentifiedAsIncomingMunitions, munitionContact)
end

function SkynetIADSAbstractRadarElement:getNumberOfObjectsIdentifiedAsIncomingMunitions()
	return #self.objectsIdentifiedAsIncomingMunitions
end

function SkynetIADSAbstractRadarElement:calculateAspectInDegrees(harmHeading, harmToSAMHeading)
		local aspect = harmHeading - harmToSAMHeading
		if ( aspect < 0 ) then
			aspect = -1 * aspect
		end
		if aspect > 180 then
			aspect = 360 - aspect
		end
		return mist.utils.round(aspect)
end

function SkynetIADSAbstractRadarElement:getNumberOfObjectsItentifiedAsHARMS()
	return #self.objectsIdentifiedAsHarms
end

function SkynetIADSAbstractRadarElement:cleanUpOldObjectsIdentifiedAsHARMS()
	local hadActiveMunitions = (#self.objectsIdentifiedAsHarms > 0) or (#self.objectsIdentifiedAsIncomingMunitions > 0)
	local isDefending = self:isDefendingHARM()
	local newHARMS = {}
	for i = 1, #self.objectsIdentifiedAsHarms do
		local harmContact = self.objectsIdentifiedAsHarms[i]
		local harmAlive = (not harmContact.isExist or harmContact:isExist())
		if harmAlive and (isDefending or harmContact:getAge() < self.objectsIdentifiedAsHarmsMaxTargetAge) then
			table.insert(newHARMS, harmContact)
		end
	end
	local newMunitions = {}
	for i = 1, #self.objectsIdentifiedAsIncomingMunitions do
		local munitionContact = self.objectsIdentifiedAsIncomingMunitions[i]
		if self:isIncomingMunitionStillThreatening(munitionContact) then
			table.insert(newMunitions, munitionContact)
		end
	end
	self.objectsIdentifiedAsHarms = newHARMS
	self.objectsIdentifiedAsIncomingMunitions = newMunitions
	-- If parent is dark defending HARMs and external radar tracking is lost (e.g., co-evasion, destruction, terrain mask), wake PDs
	if isDefending and #self.pointDefences > 0 and #newHARMS > 0 then
		if not self:areAllTrackedHARMsCoveredByOtherActiveRadars() then
			self:pointDefencesGoLive()
		end
	end
	--stop point defences acting as ew (always on) only when previously tracked munitions have all cleared
	if (#newHARMS == 0 and #newMunitions == 0 and hadActiveMunitions) then
		self:pointDefencesStopActingAsEW()
	end
end


function SkynetIADSAbstractRadarElement.evaluateIfTargetsContainHARMs(self)

	--if an emitter dies the SAM site being jammed will revert back to normal operation:
	if self.lastJammerUpdate > 0 and ( timer:getTime() - self.lastJammerUpdate ) > 10 then
		self:jam(0)
		self.lastJammerUpdate = 0
	end

	-- Restore OPEN_FIRE cleanly once an external SOMON EW jammer lease expires
	self:syncExternalJammerROE()
	
	--we use the regular interval of this method to update to other states: 
	self:updateMissilesInFlight()	
	self:cleanUpOldObjectsIdentifiedAsHARMS()
end

end
