do

SkynetIADSHARMDetection = {}
SkynetIADSHARMDetection.__index = SkynetIADSHARMDetection

SkynetIADSHARMDetection.HARM_THRESHOLD_SPEED_KTS = 800

-- Verified passive anti-radiation weapon typeName patterns (defense-in-depth alongside Weapon.GuidanceType.RADAR_PASSIVE)
SkynetIADSHARMDetection.PASSIVE_ARM_PATTERNS = {
	"MAKO_A2G_C",
	"AGM_88",
	"AGM-88",
	"POBIT_F16V_AGM88",
	"POBIT_F16V_SIAW",
	"AARGM",
	"AGM_45",
	"AGM-45",
	"AGM_78",
	"AGM-78",
	"AGM_122",
	"AGM-122",
	"KH_58",
	"KH-58",
	"X_58",
	"X-58",
	"KH_31P",
	"KH-31P",
	"X_31P",
	"X-31P",
	"KH_25MPU",
	"KH-25MPU",
	"X_25MPU",
	"X-25MPU",
	"KH_28",
	"KH-28",
	"X_28",
	"X-28",
	"LD_10",
	"LD-10",
	"ALARM",
	"AS_37",
	"AS-37",
	"MARTEL",
}

function SkynetIADSHARMDetection:create(iads)
	local harmDetection = {}
	setmetatable(harmDetection, self)
	harmDetection.contacts = {}
	harmDetection.iads = iads
	harmDetection.contactRadarsEvaluated = {}
	return harmDetection
end

function SkynetIADSHARMDetection:setContacts(contacts)
	self.contacts = contacts
end

function SkynetIADSHARMDetection:isPassiveARM(contact)
	if not contact or not contact.isWeapon or not contact:isWeapon() then
		return false
	end
	if contact.isDecoy and contact:isDecoy() then
		return false
	end
	local desc = contact:getDesc() or {}
	-- Bombs (GBU-39, GBU-53/B, JDAM, LGB) are never passive ARMs
	if Weapon and Weapon.Category and desc.category == Weapon.Category.BOMB then
		return false
	end
	if Weapon and Weapon.GuidanceType and Weapon.GuidanceType.RADAR_PASSIVE ~= nil and desc.guidance == Weapon.GuidanceType.RADAR_PASSIVE then
		return true
	end
	local rawType = ""
	if contact.getRawTypeName then
		rawType = string.upper(contact:getRawTypeName())
	elseif desc.typeName then
		rawType = string.upper(desc.typeName)
	end
	if string.len(rawType) > 0 then
		for i = 1, #SkynetIADSHARMDetection.PASSIVE_ARM_PATTERNS do
			if string.find(rawType, SkynetIADSHARMDetection.PASSIVE_ARM_PATTERNS[i], 1, true) then
				return true
			end
		end
	end
	return false
end

function SkynetIADSHARMDetection:isStandoffMunition(contact)
	if not contact or not contact.isWeapon or not contact:isWeapon() then
		return false
	end
	if contact.isDecoy and contact:isDecoy() then
		return false
	end
	if self:isPassiveARM(contact) then
		return false
	end
	local desc = contact:getDesc() or {}
	local wCat = desc.category
	if Weapon and Weapon.Category then
		if wCat == Weapon.Category.BOMB or wCat == Weapon.Category.ROCKET then
			return true
		end
		if wCat == Weapon.Category.MISSILE then
			if Weapon.MissileCategory then
				if desc.missileCategory == Weapon.MissileCategory.AAM or desc.missileCategory == Weapon.MissileCategory.SAM then
					return false
				end
			end
			return true
		end
	end
	return false
end

function SkynetIADSHARMDetection:evaluateContacts()
	self:cleanAgedContacts()
	for i = 1, #self.contacts do
		local contact = self.contacts[i]
		local groundSpeed = contact:getGroundSpeedInKnots(0)
		-- If a contact has only been hit by a radar once its speed is 0: skip ONLY this contact, do not abort the loop
		if groundSpeed > 0 then
			local hasWeaponCheck = (contact.isWeapon ~= nil)
			local isWeaponContact = hasWeaponCheck and contact:isWeapon() or false
			local isConfirmedPassiveARM = isWeaponContact and self:isPassiveARM(contact) or false
			local isNonPassiveMunition = isWeaponContact and (not isConfirmedPassiveARM) and self:isStandoffMunition(contact) or false

			if hasWeaponCheck and not isWeaponContact then
				-- Aircraft / helicopter / unit: never trigger HARM shutdown (prevents F-22A / F-15EX supercruise false positives)
				if contact:isIdentifiedAsHARM() then
					contact:setHARMState(SkynetIADSContact.NOT_HARM)
				end
			elseif isNonPassiveMunition then
				-- Non-passive standoff PGMs (GBU-39, GBU-53/B, JSOW, JDAM, cruise missiles, rockets):
				-- do NOT force parent SAM EMCON shutdown, DO trigger range-gated Point-Defense wake-up
				if contact:isHARMStateUnknown() or contact:isIdentifiedAsHARM() then
					contact:setHARMState(SkynetIADSContact.NOT_HARM)
				end
				self:informRadarsOfIncomingMunition(contact)
			elseif isWeaponContact and not isConfirmedPassiveARM then
				-- Decoys (ADM-160B MALD, ADM-141A TALD), AAMs, SAMs, shells: never trigger HARM shutdown
				if contact:isHARMStateUnknown() or contact:isIdentifiedAsHARM() then
					contact:setHARMState(SkynetIADSContact.NOT_HARM)
				end
			else
				-- Confirmed passive ARM (weapon with RADAR_PASSIVE / verified ARM type) OR legacy unit-test mock without isWeapon
				local simpleAltitudeProfile = contact:getSimpleAltitudeProfile()
				local newRadarsToEvaluate = self:getNewRadarsThatHaveDetectedContact(contact)
				local matchesHARMCriteria = isConfirmedPassiveARM or (groundSpeed > SkynetIADSHARMDetection.HARM_THRESHOLD_SPEED_KTS and #simpleAltitudeProfile <= 2)
				if (#newRadarsToEvaluate > 0 and contact:isIdentifiedAsHARM() == false and matchesHARMCriteria) then
					local detectionProbability = self:getDetectionProbability(newRadarsToEvaluate)
					if (self:shallReactToHARM(detectionProbability)) then
						contact:setHARMState(SkynetIADSContact.HARM)
						if (self.iads:getDebugSettings().harmDefence) then
							self.iads:printOutputToLog("HARM IDENTIFIED: "..contact:getTypeName().." | DETECTION PROBABILITY WAS: "..detectionProbability.."%")
						end
					else
						contact:setHARMState(SkynetIADSContact.NOT_HARM)
						if (self.iads:getDebugSettings().harmDefence) then
							self.iads:printOutputToLog("HARM NOT IDENTIFIED: "..contact:getTypeName().." | DETECTION PROBABILITY WAS: "..detectionProbability.."%")
						end
					end
				end

				if (not isConfirmedPassiveARM and #simpleAltitudeProfile > 2 and contact:isIdentifiedAsHARM()) then
					contact:setHARMState(SkynetIADSContact.HARM_UNKNOWN)
					if (self.iads:getDebugSettings().harmDefence) then
						self.iads:printOutputToLog("CORRECTING HARM STATE: CONTACT IS NOT A HARM: "..contact:getName())
					end
				end

				if (contact:isIdentifiedAsHARM()) then
					self:informRadarsOfHARM(contact)
				end
			end
		end
	end
	self:cleanUpSiteTrackedMunitions()
end

function SkynetIADSHARMDetection:cleanUpSiteTrackedMunitions()
	local samSites = self.iads:getUsableSAMSites()
	for i = 1, #samSites do
		local site = samSites[i]
		if site.cleanUpOldObjectsIdentifiedAsHARMS then
			site:cleanUpOldObjectsIdentifiedAsHARMS()
		end
	end
	local ewRadars = self.iads:getUsableEarlyWarningRadars()
	for i = 1, #ewRadars do
		local site = ewRadars[i]
		if site.cleanUpOldObjectsIdentifiedAsHARMS then
			site:cleanUpOldObjectsIdentifiedAsHARMS()
		end
	end
end

function SkynetIADSHARMDetection:informRadarsOfIncomingMunition(contact)
	local samSites = self.iads:getUsableSAMSites()
	self:updateRadarsOfSitesIncomingMunition(samSites, contact)

	local ewRadars = self.iads:getUsableEarlyWarningRadars()
	self:updateRadarsOfSitesIncomingMunition(ewRadars, contact)
end

function SkynetIADSHARMDetection:updateRadarsOfSitesIncomingMunition(sites, contact)
	for i = 1, #sites do
		local site = sites[i]
		if site.informOfIncomingMunition then
			site:informOfIncomingMunition(contact)
		end
	end
end

function SkynetIADSHARMDetection:cleanAgedContacts()
	local activeContactRadars = {}
	for contact, radars in pairs (self.contactRadarsEvaluated) do
		if contact:getAge() < 32 then
			activeContactRadars[contact] = radars
		end
	end
	self.contactRadarsEvaluated = activeContactRadars
end

function SkynetIADSHARMDetection:getNewRadarsThatHaveDetectedContact(contact)
	local radarsFromContact = contact:getAbstractRadarElementsDetected()
	local evaluatedRadars = self.contactRadarsEvaluated[contact]
	local newRadars = {}
	if evaluatedRadars == nil then
		evaluatedRadars = {}
		self.contactRadarsEvaluated[contact] = evaluatedRadars
	end
	for i = 1, #radarsFromContact do
		local contactRadar = radarsFromContact[i]
		if self:isElementInTable(evaluatedRadars, contactRadar) == false then
			table.insert(evaluatedRadars, contactRadar)
			table.insert(newRadars, contactRadar)
		end
	end
	return newRadars
end

function SkynetIADSHARMDetection:isElementInTable(tbl, element)
	for i = 1, #tbl do
		local tblElement = tbl[i]
		if tblElement == element then
			return true
		end
	end
	return false
end

function SkynetIADSHARMDetection:informRadarsOfHARM(contact)
	local samSites = self.iads:getUsableSAMSites()
	self:updateRadarsOfSites(samSites, contact)
	
	local ewRadars = self.iads:getUsableEarlyWarningRadars()
	self:updateRadarsOfSites(ewRadars, contact)
end

function SkynetIADSHARMDetection:updateRadarsOfSites(sites, contact)
	for i = 1, #sites do
		local site = sites[i]
		site:informOfHARM(contact)
	end
end

function SkynetIADSHARMDetection:shallReactToHARM(chance)
	return chance >=  math.random(1, 100)
end

function SkynetIADSHARMDetection:getDetectionProbability(radars)
	local detectionChance = 0
	local missChance = 100
	local detection = 0
	for i = 1, #radars do
		detection = radars[i]:getHARMDetectionChance()
		if ( detectionChance == 0 ) then
			detectionChance = detection
		else
			detectionChance = detectionChance + (detection * (missChance / 100))
		end	
		missChance = 100 - detection
	end
	return detectionChance
end

end


