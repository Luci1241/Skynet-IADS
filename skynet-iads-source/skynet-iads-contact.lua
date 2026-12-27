do

SkynetIADSContact = {}
SkynetIADSContact = inheritsFrom(SkynetIADSAbstractDCSObjectWrapper)

SkynetIADSContact.CLIMB = "CLIMB"
SkynetIADSContact.DESCEND = "DESCEND"

SkynetIADSContact.HARM = "HARM"
SkynetIADSContact.NOT_HARM = "NOT_HARM"
SkynetIADSContact.HARM_UNKNOWN = "HARM_UNKNOWN"

function SkynetIADSContact:create(dcsRadarTarget, abstractRadarElementDetected)
	local instance = self:superClass():create(dcsRadarTarget.object)
	setmetatable(instance, self)
	self.__index = self
	instance.abstractRadarElementsDetected = {}
	table.insert(instance.abstractRadarElementsDetected, abstractRadarElementDetected)
	instance.firstContactTime = timer.getAbsTime()
	instance.lastTimeSeen = 0
	instance.dcsRadarTarget = dcsRadarTarget
	instance.position = instance:getDCSRepresentation():getPosition()
	instance.numOfTimesRefreshed = 0
	instance.speed = 0
	instance.harmState = SkynetIADSContact.HARM_UNKNOWN
	instance.simpleAltitudeProfile = {}
	instance._tickCacheActive = false
	instance._tickDesc = nil
	instance._tickCategory = nil
	instance._tickHeading = nil
	instance._tickExist = nil
	return instance
end

function SkynetIADSContact:beginTickCache()
	self._tickCacheActive = true
	self._tickDesc = nil
	self._tickCategory = nil
	self._tickHeading = nil
	self._tickExist = nil
end

function SkynetIADSContact:endTickCache()
	self._tickCacheActive = false
	self._tickDesc = nil
	self._tickCategory = nil
	self._tickHeading = nil
	self._tickExist = nil
end

function SkynetIADSContact:isExist()
	if self._tickCacheActive then
		if self._tickExist == nil then
			self._tickExist = SkynetIADSAbstractDCSObjectWrapper.isExist(self)
		end
		return self._tickExist
	end
	return SkynetIADSAbstractDCSObjectWrapper.isExist(self)
end

function SkynetIADSContact:setHARMState(state)
	self.harmState = state
end

function SkynetIADSContact:getHARMState()
	return self.harmState
end

function SkynetIADSContact:isIdentifiedAsHARM()
	return self.harmState == SkynetIADSContact.HARM
end

function SkynetIADSContact:isHARMStateUnknown()
	return self.harmState == SkynetIADSContact.HARM_UNKNOWN
end

function SkynetIADSContact:getMagneticHeading()
	if self._tickCacheActive and self._tickHeading ~= nil then
		return self._tickHeading
	end
	local heading = -1
	if self:isExist() then
		if self._tickCacheActive and self.position and self.position.x then
			local hRad = math.atan2(self.position.x.z, self.position.x.x)
			if hRad < 0 then
				hRad = hRad + 2 * math.pi
			end
			heading = mist.utils.round(mist.utils.toDegree(hRad))
		else
			heading = mist.utils.round(mist.utils.toDegree(mist.getHeading(self:getDCSRepresentation())))
		end
	end
	if self._tickCacheActive then
		self._tickHeading = heading
	end
	return heading
end

function SkynetIADSContact:getAbstractRadarElementsDetected()
	return self.abstractRadarElementsDetected
end

function SkynetIADSContact:addAbstractRadarElementDetected(radar)
	self:insertToTableIfNotAlreadyAdded(self.abstractRadarElementsDetected, radar)
end

function SkynetIADSContact:isTypeKnown()
	return self.dcsRadarTarget.type
end

function SkynetIADSContact:isDistanceKnown()
	return self.dcsRadarTarget.distance
end

function SkynetIADSContact:getObjectCategory()
	if self._tickCacheActive and self._tickCategory ~= nil then
		if self._tickCategory == false then
			return nil
		end
		return self._tickCategory
	end
	local cat = nil
	local dcsObject = self:getDCSRepresentation()
	if dcsObject ~= nil and self:isExist() and dcsObject.getCategory then
		cat = dcsObject:getCategory()
	end
	if self._tickCacheActive then
		self._tickCategory = (cat ~= nil) and cat or false
	end
	return cat
end

function SkynetIADSContact:isWeapon()
	return Object ~= nil and Object.Category ~= nil and self:getObjectCategory() == Object.Category.WEAPON
end

function SkynetIADSContact:isUnit()
	return Object ~= nil and Object.Category ~= nil and self:getObjectCategory() == Object.Category.UNIT
end

function SkynetIADSContact:getRawTypeName()
	if self.typeName ~= nil and string.len(self.typeName) > 0 then
		return self.typeName
	end
	local desc = self:getDesc()
	if desc and desc.typeName then
		return desc.typeName
	end
	return ""
end

function SkynetIADSContact:isDecoy()
	if not self:isWeapon() then
		return false
	end
	local rawType = string.upper(self:getRawTypeName())
	if string.find(rawType, "ADM_141", 1, true)
		or string.find(rawType, "ADM-141", 1, true)
		or string.find(rawType, "ADM_160", 1, true)
		or string.find(rawType, "ADM-160", 1, true)
		or string.find(rawType, "MALD", 1, true)
		or string.find(rawType, "TALD", 1, true) then
		return true
	end
	local desc = self:getDesc()
	if desc and desc.displayName then
		local display = string.upper(desc.displayName)
		if string.find(display, "MALD", 1, true) or string.find(display, "TALD", 1, true) then
			return true
		end
	end
	return false
end

function SkynetIADSContact:getTypeName()
	if self:isIdentifiedAsHARM() then
		return SkynetIADSContact.HARM
	end
	if self:getDCSRepresentation() ~= nil then
		local category = self:getObjectCategory()
		if category == Object.Category.UNIT then
			return self.typeName
		end
	end
	return "UNKNOWN"
end

function SkynetIADSContact:getPosition()
	return self.position
end

function SkynetIADSContact:getGroundSpeedInKnots(decimals)
	if decimals == nil then
		decimals = 2
	end
	return mist.utils.round(self.speed, decimals)
end

function SkynetIADSContact:getHeightInFeetMSL()
	if self:isExist() then
		local pos = (self._tickCacheActive and self.position) or self:getDCSRepresentation():getPosition()
		if pos and pos.p then
			return mist.utils.round(mist.utils.metersToFeet(pos.p.y), 0)
		end
	end
	return 0
end

function SkynetIADSContact:getDesc()
	if self._tickCacheActive and self._tickDesc ~= nil then
		return self._tickDesc
	end
	local desc = {}
	if self:isExist() then
		desc = self:getDCSRepresentation():getDesc() or {}
	end
	if self._tickCacheActive then
		self._tickDesc = desc
	end
	return desc
end

function SkynetIADSContact:getNumberOfTimesHitByRadar()
	return self.numOfTimesRefreshed
end

function SkynetIADSContact:refresh()
	if self:isExist() then
		local timeDelta = (timer.getAbsTime() - self.lastTimeSeen)
		if timeDelta > 0 then
			self.numOfTimesRefreshed = self.numOfTimesRefreshed + 1
			local newPos = self:getDCSRepresentation():getPosition()
			local distance = mist.utils.metersToNM(mist.utils.get2DDist(self.position.p, newPos.p))
			local hours = timeDelta / 3600
			self.speed = (distance / hours)
			self:updateSimpleAltitudeProfile(newPos.p.y)
			self.position = newPos
		end
	end
	self.lastTimeSeen = timer.getAbsTime()
end

function SkynetIADSContact:updateSimpleAltitudeProfile(currentAltitude)
	if currentAltitude == nil then
		currentAltitude = self:getDCSRepresentation():getPosition().p.y
	end
	
	local previousPath = ""
	if #self.simpleAltitudeProfile > 0 then
		previousPath = self.simpleAltitudeProfile[#self.simpleAltitudeProfile]
	end
	
	if self.position.p.y > currentAltitude and previousPath ~= SkynetIADSContact.DESCEND then
		table.insert(self.simpleAltitudeProfile, SkynetIADSContact.DESCEND)
	elseif self.position.p.y < currentAltitude and previousPath ~= SkynetIADSContact.CLIMB then
		table.insert(self.simpleAltitudeProfile, SkynetIADSContact.CLIMB)
	end
end

function SkynetIADSContact:getSimpleAltitudeProfile()
	return self.simpleAltitudeProfile
end

function SkynetIADSContact:getAge()
	return mist.utils.round(timer.getAbsTime() - self.lastTimeSeen)
end

end

