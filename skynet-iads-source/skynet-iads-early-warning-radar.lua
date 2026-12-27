do

SkynetIADSEWRadar = {}
SkynetIADSEWRadar = inheritsFrom(SkynetIADSAbstractRadarElement)

function SkynetIADSEWRadar:create(radarUnit, iads)
	local instance = self:superClass():create(radarUnit, iads)
	setmetatable(instance, self)
	self.__index = self
	instance.autonomousBehaviour = SkynetIADSAbstractRadarElement.AUTONOMOUS_STATE_DARK
	return instance
end

function SkynetIADSEWRadar:setupElements()
	local unit = self:getDCSRepresentation()
	local unitType = unit:getTypeName()
	self.searchRadars = {}

	local bestTypeName = nil
	local bestDataType = nil
	local bestUnitData = nil
	local bestIsEwr = false
	local bestHarmChance = -1

	for typeName, dataType in pairs(SkynetIADS.database) do
		local unitData = type(dataType['searchRadar']) == 'table' and dataType['searchRadar'] or nil
		if unitData and unitData[unitType] ~= nil then
			local isEwr = (dataType['type'] == 'ewr')
			local harmChance = dataType['harm_detection_chance'] or 0
			local better = false
			if bestTypeName == nil then
				better = true
			elseif isEwr ~= bestIsEwr then
				better = isEwr
			elseif harmChance ~= bestHarmChance then
				better = harmChance > bestHarmChance
			elseif typeName < bestTypeName then
				better = true
			end
			if better then
				bestTypeName = typeName
				bestDataType = dataType
				bestUnitData = unitData
				bestIsEwr = isEwr
				bestHarmChance = harmChance
			end
		end
	end

	if bestDataType ~= nil then
		self:buildSingleUnit(unit, SkynetIADSSAMSearchRadar, self.searchRadars, bestUnitData)
		if #self.searchRadars > 0 then
			local harmDetection = bestDataType['harm_detection_chance']
			self:setHARMDetectionChance(harmDetection)
			if type(bestUnitData[unitType]) == 'table' and bestUnitData[unitType]['name'] then
				local natoName = bestUnitData[unitType]['name']['NATO']
				self:buildNatoName(natoName)
			end
		end
	end
end

--an Early Warning Radar has simplified check to determine if its autonomous or not
function SkynetIADSEWRadar:setToCorrectAutonomousState()
	if self:hasWorkingPowerSource() == false then
		self:goDark()
		return
	end
	if self:hasActiveConnectionNode() and self:hasWorkingPowerSource() and self.iads:isCommandCenterUsable() then
		self:resetAutonomousState()
		self:goLive()
	end
	if self:hasActiveConnectionNode() == false or self.iads:isCommandCenterUsable() == false then
		self:goAutonomous()
	end
end

end
