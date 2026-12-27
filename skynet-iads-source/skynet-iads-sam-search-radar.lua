do

SkynetIADSSAMSearchRadar = {}
SkynetIADSSAMSearchRadar = inheritsFrom(SkynetIADSAbstractDCSObjectWrapper)

function SkynetIADSSAMSearchRadar:create(unit)
	local instance = self:superClass():create(unit)
	setmetatable(instance, self)
	self.__index = self
	instance.firingRangePercent = 100
	instance.maximumRange = 0
	instance.fallbackRange = 0
	instance.initialNumberOfMissiles = 0
	instance.remainingNumberOfMissiles = 0
	instance.initialNumberOfShells = 0
	instance.remainingNumberOfShells = 0
	instance.triedSensors = 0
	return instance
end

function SkynetIADSSAMSearchRadar:setFallbackRange(range)
	if range and range > 0 then
		self.fallbackRange = range
	end
end

function SkynetIADSSAMSearchRadar:getFallbackRange()
	return self.fallbackRange
end

--override in subclasses to match different datastructure of getSensors()
function SkynetIADSSAMSearchRadar:setupRangeData()
	if self:isExist() then
		local data = self:getDCSRepresentation():getSensors()
		local maxRadarRange = 0
		if data ~= nil then
			for _, subEntries in pairs(data) do
				if type(subEntries) == "table" then
					for _, sensorInformation in pairs(subEntries) do
						-- some sam sites have IR and passive EWR detection, we are just interested in the radar data
						-- take math.max() across all radars so multi-radar warships keep their long-range air-search radar
						if type(sensorInformation) == "table" and sensorInformation.type == Unit.SensorType.RADAR and sensorInformation['detectionDistanceAir'] then
							local air = sensorInformation['detectionDistanceAir']
							local upperHemisphere = (air['upperHemisphere'] and air['upperHemisphere']['headOn']) or 0
							local lowerHemisphere = (air['lowerHemisphere'] and air['lowerHemisphere']['headOn']) or 0
							maxRadarRange = math.max(maxRadarRange, upperHemisphere, lowerHemisphere)
						end
					end
				end
			end
		end
		if maxRadarRange > 0 then
			self.maximumRange = math.max(self.maximumRange, maxRadarRange)
		end
		if self.fallbackRange and self.fallbackRange > 0 then
			self.maximumRange = math.max(self.maximumRange, self.fallbackRange)
		end
		if self.maximumRange == 0 and self.triedSensors <= 2 then
			--this is to prevent infinite calls between launcher and search radar
			self.triedSensors = self.triedSensors + 1
			--the SA-13 and EO/IR-only SHORADs do not have radar sensor data, so fall back to launcher range
			SkynetIADSSAMLauncher.setupRangeData(self)
		end
	end
end

function SkynetIADSSAMSearchRadar:getMaxRangeFindingTarget()
	return self.maximumRange
end

function SkynetIADSSAMSearchRadar:isRadarWorking()
	-- the ammo check is for the SA-13 which does not return any sensor data,
	-- and maximumRange > 0 covers units using DB fallback_range (e.g. HDS EWRs whose getSensors() returns nil)
	return (self:isExist() == true and ( self:getDCSRepresentation():getSensors() ~= nil or self:getDCSRepresentation():getAmmo() ~= nil or self.maximumRange > 0 ) )
end

function SkynetIADSSAMSearchRadar:setFiringRangePercent(percent)
	self.firingRangePercent = percent
end

function SkynetIADSSAMSearchRadar:getDistance(target)
	return mist.utils.get2DDist(target:getPosition().p, self:getDCSRepresentation():getPosition().p)
end

function SkynetIADSSAMSearchRadar:getHeight(target)
	local radarElevation = self:getDCSRepresentation():getPosition().p.y
	local targetElevation = target:getPosition().p.y
	return math.abs(targetElevation - radarElevation)
end

function SkynetIADSSAMSearchRadar:isInHorizontalRange(target)
	return (self:getMaxRangeFindingTarget() / 100 * self.firingRangePercent) >= self:getDistance(target)
end

function SkynetIADSSAMSearchRadar:isInRange(target)
	if self:isExist() == false then
		return false
	end
	return self:isInHorizontalRange(target)
end

end

