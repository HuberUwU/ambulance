player = {}
distressCalls = {}

RegisterNetEvent("ars_ambulancejob:updateDeathStatus", function(death)
    local data = {}
    data.target = source
    data.status = death.isDead
    data.killedBy = death?.weapon or false

    updateStatus(data)
end)

RegisterNetEvent("ars_ambulancejob:revivePlayer", function(data)
    if not hasJob(source, Config.EmsJobs) or not source or source < 1 then return end

    local sourcePed = GetPlayerPed(source)
    local targetPed = GetPlayerPed(data.targetServerId)

    if data.targetServerId < 1 or #(GetEntityCoords(sourcePed) - GetEntityCoords(targetPed)) > 4.0 then
        print(source .. ' probile modder')
    else
        local dataToSend = {}
        dataToSend.revive = true

        TriggerClientEvent('ars_ambulancejob:healPlayer', tonumber(data.targetServerId), dataToSend)
    end
end)

RegisterNetEvent("ars_ambulancejob:healPlayer", function(data)
    if not hasJob(source, Config.EmsJobs) or not source or source < 1 then return end


    local sourcePed = GetPlayerPed(source)
    local targetPed = GetPlayerPed(data.targetServerId)

    if data.targetServerId < 1 or #(GetEntityCoords(sourcePed) - GetEntityCoords(targetPed)) > 4.0 then
        return print(source .. ' probile modder')
    end


    if data.injury then
        TriggerClientEvent('ars_ambulancejob:healPlayer', tonumber(data.targetServerId), data)
    else
        data.anim = "medic"
        TriggerClientEvent("ars_ambulancejob:playHealAnim", source, data)
        data.anim = "dead"
        TriggerClientEvent("ars_ambulancejob:playHealAnim", data.targetServerId, data)
    end
end)

RegisterNetEvent("ars_ambulancejob:createDistressCall", function(data)
    if not source or source < 1 then return end
    distressCalls[#distressCalls + 1] = {
        msg = data.msg,
        gps = data.gps,
        location = data.location,
        name = getPlayerName(source)
    }

    local players = GetPlayers()

    for i = 1, #players do
        local id = tonumber(players[i])

        if hasJob(id, Config.EmsJobs) then
            TriggerClientEvent("ars_ambulancejob:createDistressCall", id, getPlayerName(source))
        end
    end
end)

RegisterNetEvent("ars_ambulancejob:callCompleted", function(call)
    for i = #distressCalls, 1, -1 do
        if distressCalls[i].gps == call.gps and distressCalls[i].msg == call.msg then
            table.remove(distressCalls, i)
            break
        end
    end
end)

RegisterNetEvent("ars_ambulancejob:removAddItem", function(data)
    if data.toggle then
        exports.ox_inventory:RemoveItem(source, data.item, data.quantity)
    else
        exports.ox_inventory:AddItem(source, data.item, data.quantity)
    end
end)

RegisterNetEvent("ars_ambulancejob:useItem", function(data)
    if not hasJob(source, Config.EmsJobs) then return end

    if not data or not data.item then return end -- basic nil checks

    local item = exports.ox_inventory:GetSlotWithItem(source, data.item)
    if not item then
        print(("Item '%s' not found in inventory for player %s"):format(data.item, source))
        return
    end

    local slot = item.slot
    local currentDurability = item.metadata and item.metadata.durability or 100
    local newDurability = currentDurability - data.value

    exports.ox_inventory:SetDurability(source, slot, newDurability)
end)

RegisterNetEvent("ars_ambulancejob:removeInventory", function()
    local src = source

    if player[src] and player[src].isDead and Config.RemoveItemsOnRespawn then
        local items = exports.ox_inventory:GetInventoryItems(src)

        local keepItems = {
            emerald = true,
            punch = true,
            punch2 = true,
            punch4 = true,
            punch5 = true,
            punch6 = true,
            punch7 = true,
            punch8 = true,
            punch9 = true
        }

        if items then
            for _, item in pairs(items) do
                if not keepItems[item.name] then
                    exports.ox_inventory:RemoveItem(src, item.name, item.count, item.metadata)
                end
            end
        end
    end
end)

RegisterNetEvent("ars_ambulancejob:putOnStretcher", function(data)
    if not player[data.target].isDead then return end
    TriggerClientEvent("ars_ambulancejob:putOnStretcher", data.target, data.toggle)
end)

RegisterNetEvent("ars_ambulancejob:togglePatientFromVehicle", function(data)
    print(data.target)
    if not player[data.target].isDead then return end

    TriggerClientEvent("ars_ambulancejob:togglePatientFromVehicle", data.target, data.vehicle)
end)

lib.callback.register('ars_ambulancejob:getDeathStatus', function(source, target)
    return player[target] and player[target] or getDeathStatus(target or source)
end)

lib.callback.register('ars_ambulancejob:getData', function(source, target)
    local data = {}
    data.injuries = Player(target).state.injuries or false
    data.status = getDeathStatus(target or source) or Player(target).state.dead
    data.killedBy = player[target]?.killedBy or false

    return data
end)

lib.callback.register('ars_ambulancejob:getDistressCalls', function(source)
    return distressCalls
end)

lib.callback.register('ars_ambulancejob:openMedicalBag', function(source)
    exports.ox_inventory:RegisterStash("medicalBag_" .. source, "Medical Bag", 10, 50 * 1000)

    return "medicalBag_" .. source
end)
lib.callback.register('ars_ambulancejob:getItem', function(source, name)
    local item = exports.ox_inventory:GetSlotWithItem(source, name)

    return item
end)

lib.callback.register('ars_ambulancejob:getMedicsOniline', function(source)
    local count = 0
    local players = GetPlayers()

    for i = 1, #players do
        local id = tonumber(players[i])

        if hasJob(id, Config.EmsJobs) then
            count += 1
        end
    end
    return count
end)

exports.ox_inventory:registerHook('swapItems', function(payload)
    if string.find(payload.toInventory, "medicalBag_") then
        if payload.fromSlot.name == Config.MedicBagItem then return false end
    end
end, {})

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        if not Config or not Config.Hospitals then
            print("❌ ERROR: Config.Hospitals no está definido o está vacío")
            return
        end

        for index, hospital in pairs(Config.Hospitals) do
            local cfg = hospital

            -- Registrar stashes si existen
            if cfg.stash and type(cfg.stash) == "table" then
                for id, stash in pairs(cfg.stash) do
                    if stash.label and stash.slots and stash.weight then
                        exports.ox_inventory:RegisterStash(
                            id,
                            stash.label,
                            stash.slots,
                            stash.weight * 1000,
                            cfg.stash.shared and true or nil
                        )
                        print(("✅ Stash registrado en %s - ID: %s, Label: %s"):format(index, id, stash.label))
                    end
                end
            end

            -- Registrar farmacias si existen
            if cfg.pharmacy and type(cfg.pharmacy) == "table" then
                for id, pharmacy in pairs(cfg.pharmacy) do
                    if pharmacy.label and pharmacy.items then
                        exports.ox_inventory:RegisterShop(id, {
                            name = pharmacy.label,
                            inventory = pharmacy.items,
                        })
                        print(("✅ Tienda de farmacia registrada en %s - ID: %s, Label: %s"):format(index, id, pharmacy.label))
                    end
                end
            end
        end
    end
end)


lib.versionCheck('Arius-Development/ars_ambulancejob')
