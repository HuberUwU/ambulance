if not Config.Debug then return end

for name, hospital in pairs(Config.Hospitals) do
    local zonePos = hospital.zone.pos
    local zoneSize = hospital.zone.size
    local inZone = false

    -- Paramedic
    inZone = utils.inHospitalZone(hospital.paramedic.pos, zonePos, zoneSize)
    if not inZone then
        utils.debug(("^6HOSPITAL %s"):format(string.upper(name)))
        utils.debug("^1Paramedic ^0 is not in the hospital zone change coordinates")
    end

    -- Blip
    inZone = utils.inHospitalZone(hospital.blip.pos, zonePos, zoneSize)
    if not inZone then
        utils.debug("^1Blip ^0 is not in the hospital zone change coordinates")
    end

    -- Bed points
    for bedIndex = 1, #hospital.respawn do
        local bed = hospital.respawn[bedIndex]
        inZone = utils.inHospitalZone(bed.bedPoint, zonePos, zoneSize)
        if not inZone then
            utils.debug(("^1Bed N.%s ^0 is not in the hospital zone change coordinates"):format(bedIndex))
        end
    end

end
