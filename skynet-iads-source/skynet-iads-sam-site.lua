do

SkynetIADSSamSite = {}
SkynetIADSSamSite = inheritsFrom(SkynetIADSAbstractRadarElement)

SkynetIADSSamSite.MOBILE_PHASE_HIDE = 1
SkynetIADSSamSite.MOBILE_PHASE_SHOOT = 2
SkynetIADSSamSite.MOBILE_PHASE_SCOOT = 3

function SkynetIADSSamSite:create(samGroup, iads)
	local sam = self:superClass():create(samGroup, iads)
	setmetatable(sam, self)
	self.__index = self
	sam.targetsInRange = false
	sam.goLiveConstraints = {}
	sam.actMobile = false
	sam.mobilePhase = SkynetIADSSamSite.MOBILE_PHASE_HIDE
	sam.mobilePhaseBeginTime = 0
	sam.mobileSiteZone = nil
	sam.mobileScootZones = nil
	sam.mobilePhaseEvaluateTaskID = nil
	sam.mobilePhaseEmissionTimeMax = 60*3
	sam.mobileScootDistanceMin = 1000
	sam.mobileScootDistanceMax = 2000
	return sam
end

function SkynetIADSSamSite:addGoLiveConstraint(constraintName, constraint)
	self.goLiveConstraints[constraintName] = constraint
end

function SkynetIADSAbstractRadarElement:areGoLiveConstraintsSatisfied(contact)
	for constraintName, constraint in pairs(self.goLiveConstraints) do
		if ( constraint(contact) ~= true ) then
			return false
		end
	end
	return true
end

function SkynetIADSAbstractRadarElement:removeGoLiveConstraint(constraintName)
	local constraints = {}
	for cName, constraint in pairs(self.goLiveConstraints) do
		if cName ~= constraintName then
			constraints[cName] = constraint
		end
	end
	self.goLiveConstraints = constraints
end

function SkynetIADSAbstractRadarElement:getGoLiveConstraints()
	return self.goLiveConstraints
end

function SkynetIADSAbstractRadarElement:removeGoLiveConstraint(constraintName)
	local constraints = {}
	for cName, constraint in pairs(self.goLiveConstraints) do
		if cName ~= constraintName then
			constraints[cName] = constraint
		end
	end
	self.goLiveConstraints = constraints
end

function SkynetIADSSamSite:isDestroyed()
	local isDestroyed = true
	for i = 1, #self.launchers do
		local launcher = self.launchers[i]
		if launcher:isExist() == true then
			isDestroyed = false
		end
	end
	local radars = self:getRadars()
	for i = 1, #radars do
		local radar = radars[i]
		if radar:isExist() == true then
			isDestroyed = false
		end
	end	
	return isDestroyed
end

function SkynetIADSSamSite:targetCycleUpdateStart()
	self.targetsInRange = false
end

function SkynetIADSSamSite:targetCycleUpdateEnd()
	if self:isAutonomousDark() then
		self:goDark()
	elseif self.targetsInRange == false and self.actAsEW == false and self:getAutonomousState() == false then
		self:goDark()
	end
end

function SkynetIADSSamSite:informOfContact(contact)
	local isNonDecoyWeapon = (contact.isWeapon and contact:isWeapon()) and not (contact.isDecoy and contact:isDecoy())
	local allowedToEngageContact = (contact:isIdentifiedAsHARM() == false and (not isNonDecoyWeapon or self:getCanEngageAirWeapons() == true))
		or (contact:isIdentifiedAsHARM() == true and self:getCanEngageHARM() == true)
	-- we make sure isTargetInRange (expensive call) is only triggered if no previous calls to this method resulted in targets in range
	if ( self.targetsInRange == false and allowedToEngageContact and self:areGoLiveConstraintsSatisfied(contact) == true and self:isTargetInRange(contact) ) then
		self:goLive()
		self.targetsInRange = true

		local grp = self:getDCSRepresentation()
		if grp and grp:isExist() then
			for i, unit in pairs(grp:getUnits()) do
				if unit and unit:isExist() then
					unit:getController():knowTarget(contact:getDCSRepresentation())
				end
			end
		end
	end
end

function SkynetIADSSamSite:isRelocating()
	return self.actMobile == true and self.mobilePhase == SkynetIADSSamSite.MOBILE_PHASE_SCOOT and not self.dataBaseSupportedTypesCanFireOnMarch
end

function SkynetIADSSamSite:getActMobile()
	return self.actMobile
end

function SkynetIADSSamSite:setActMobile(enable, emissionTimeMax, scootDistanceMin, scootDistanceMax, scootZones)
	local normalizedEnable = SkynetIADSAbstractRadarElement.normalizeBoolean(enable)
	if normalizedEnable ~= nil then
		enable = normalizedEnable
	end
	if emissionTimeMax then self.mobilePhaseEmissionTimeMax = emissionTimeMax end
	if scootDistanceMin then self.mobileScootDistanceMin = scootDistanceMin end
	if scootDistanceMax then self.mobileScootDistanceMax = scootDistanceMax end
	self:setMobileScootZones(scootZones)

	if not self.actMobile and enable then
		self.actMobile = true
		local startTime = (self.iads and self.iads.getNextHarmScanStartTime and self.iads:getNextHarmScanStartTime(5)) or 1
		self.mobilePhaseEvaluateTaskID = mist.scheduleFunction(SkynetIADSSamSite.evaluateMobilePhase,{self},startTime, 5)
	elseif self.actMobile and not enable then
		self.actMobile = false
	end
	return self
end

function SkynetIADSSamSite:setMobileScootZones(triggerZoneNameTable)
	self.mobileScootZones = triggerZoneNameTable
end

function SkynetIADSSamSite:relocateNow(newSiteZone)
	if self.mobilePhase == SkynetIADSSamSite.MOBILE_PHASE_HIDE
	or self.mobilePhase == SkynetIADSSamSite.MOBILE_PHASE_SHOOT then
		self.mobilePhase = SkynetIADSSamSite.MOBILE_PHASE_SCOOT
		self.mobilePhaseBeginTime = timer.getTime()
		if not self.dataBaseSupportedTypesCanFireOnMarch then
			self:goDark()
			self:addGoLiveConstraint("relocating",function () return false end)
			if self:isGroundUnit() and self:isDestroyed() == false then
				local cont = self:getController()
				if cont then
					cont:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ALARM_STATE, SkynetIADSAbstractRadarElement.GROUND_VAL_ALARM_GREEN)
					cont:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ROE, SkynetIADSAbstractRadarElement.GROUND_VAL_ROE_WEAPON_HOLD)
				end
			end
		end

		if self.mobilePhaseEvaluateTaskID ~= nil then
			mist.removeFunction(self.mobilePhaseEvaluateTaskID)
		end
		self.mobilePhaseEvaluateTaskID = mist.scheduleFunction(SkynetIADSSamSite.evaluateMobilePhase,{self},timer.getTime() + 1,5)
	end
	self.mobileSiteZone = newSiteZone

	local formation
	local ignoreRoads
	if land.getSurfaceType({x = self.mobileSiteZone.point.x,y = self.mobileSiteZone.point.z}) == land.SurfaceType.ROAD then
		formation = "On road"
		ignoreRoads = false
	else
		formation = "Diamond"
		ignoreRoads = true
	end

	local mistZone = {}
	mistZone.point = self.mobileSiteZone.point
	mistZone.radius = 1
	mist.groupToRandomZone(self:getDCSRepresentation(), mistZone, formation, nil, 80, ignoreRoads)

	for i = 1, #self.pointDefences do
		if self.pointDefences[i]:getActMobile() then
			self.pointDefences[i]:relocateNow(newSiteZone)
		end
	end
end

function SkynetIADSSamSite:selectNewLocation()
	local newZone
	if self.mobileScootZones == nil then
		local currentPosition = mist.getLeadPos(self:getDCSRepresentation())
		local vec2Rand

		for i = 1, 10 do
			vec2Rand = mist.getRandPointInCircle(currentPosition,self.mobileScootDistanceMax, self.mobileScootDistanceMin)

			if i <= 5 then
				local vec2Road = {}
				local distance
				vec2Road.x, vec2Road.y = land.getClosestPointOnRoads("roads",vec2Rand.x,vec2Rand.y)
				distance = mist.utils.get2DDist(currentPosition, vec2Road)
				if distance < self.mobileScootDistanceMax and distance > self.mobileScootDistanceMin then
					vec2Rand = vec2Road
				end
			end

			local surfaceType = land.getSurfaceType(vec2Rand)
			if (surfaceType == land.SurfaceType.LAND or surfaceType == land.SurfaceType.ROAD) and mist.terrainHeightDiff(vec2Rand,50) < 5 then
				break
			end
		end

		newZone = {}
		newZone.radius = 50
		newZone.point = {x = vec2Rand.x, y = land.getHeight(vec2Rand), z = vec2Rand.y}
	else
		local currentPosition = mist.getLeadPos(self:getDCSRepresentation())
		for i = 1, 10 do
			newZone = mist.DBs.zonesByName[self.mobileScootZones[math.random(1, #self.mobileScootZones)]]
			local distance = mist.utils.get3DDist(currentPosition, newZone.point)
			if distance > self.mobileScootDistanceMin and distance < self.mobileScootDistanceMax then
				break
			end
		end
	end

	return newZone
end

function SkynetIADSSamSite.evaluateMobilePhase(self)
	if self:isDestroyed() then
		if self.mobilePhaseEvaluateTaskID ~= nil then
			mist.removeFunction(self.mobilePhaseEvaluateTaskID)
			self.mobilePhaseEvaluateTaskID = nil
		end
		return
	end

	if self.mobilePhase == SkynetIADSSamSite.MOBILE_PHASE_HIDE and self.goLiveTime > 0 then
		self.mobilePhase = SkynetIADSSamSite.MOBILE_PHASE_SHOOT
		self.mobilePhaseBeginTime = self.goLiveTime
		if self.mobilePhaseEvaluateTaskID ~= nil then
			mist.removeFunction(self.mobilePhaseEvaluateTaskID)
		end
		self.mobilePhaseEvaluateTaskID = mist.scheduleFunction(SkynetIADSSamSite.evaluateMobilePhase,{self},self.mobilePhaseBeginTime + self.mobilePhaseEmissionTimeMax,5)
	elseif self.mobilePhase == SkynetIADSSamSite.MOBILE_PHASE_SHOOT and not self:hasMissilesInFlight() and not self:getIsAPointDefence() and self:getAutonomousState() == false then
		self:relocateNow(self:selectNewLocation())
	elseif self.mobilePhase == SkynetIADSSamSite.MOBILE_PHASE_SCOOT then
		if mist.utils.get2DDist(mist.getLeadPos(self:getDCSRepresentation()), self.mobileSiteZone.point) < self.mobileSiteZone.radius
		or (self:getAutonomousState() == true and self:getAutonomousBehaviour() == SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DCS_AI) then
			self.mobilePhase = SkynetIADSSamSite.MOBILE_PHASE_HIDE
			self.mobilePhaseBeginTime = timer.getTime()
			self.goLiveTime = 0
			if not self.dataBaseSupportedTypesCanFireOnMarch then
				self:removeGoLiveConstraint("relocating")
				if self:isGroundUnit() and self:isDestroyed() == false then
					local cont = self:getController()
					if cont then
						cont:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ALARM_STATE, SkynetIADSAbstractRadarElement.GROUND_VAL_ALARM_RED)
						if not self:isJammedByExternalEW() then
							cont:setOption(SkynetIADSAbstractRadarElement.GROUND_OPT_ROE, SkynetIADSAbstractRadarElement.GROUND_VAL_ROE_OPEN_FIRE)
							self.roeDeferredByExternalJam = false
						else
							self.roeDeferredByExternalJam = true
						end
					end
				end
			end

			for i=1, #self.parentRadars do
				for c=1, #self.parentRadars[i].childRadars do
					if self.parentRadars[i].childRadars[c] == self then
						table.remove(self.parentRadars[i].childRadars, c)
						break
					end
				end
			end
			self:clearParentRadars()
			self:clearChildRadars()
			self.iads:buildRadarCoverageForSAMSite(self)
			self:informChildrenOfStateChange()
		end
	end
end

end
