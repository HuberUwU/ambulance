local ESX = GetResourceState('es_extended'):find('start') and exports['es_extended']:getSharedObject() or nil

if not ESX then return end


RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerData)
    player.loaded = true
    Wait(3000)
    onPlayerLoaded()
end)

RegisterNetEvent('esx:onPlayerLogout')
AddEventHandler('esx:onPlayerLogout', function()
    player.loaded = false
    player.isDead = false
end)

function getPlayerJobGrade()
    local playerData = ESX.GetPlayerData()
    local jobGrade = playerData.job.grade

    return jobGrade
end

function playerJob()
    local playerData = ESX.GetPlayerData()

    return playerData.job.name
end

function hasJob(jobs)
    local playerData = ESX.GetPlayerData()

    if type(jobs) == "table" then
        for index, jobName in pairs(jobs) do
            if playerData.job.name == jobName then return true end
        end
    else
        return playerData.job.name == jobs
    end

    return false
end

function openBossMenu(job)
    TriggerEvent('esx_society:openBossMenu', job, function(data, menu) end, { wash = false })
end

function healStatus()
    TriggerEvent('esx_status:add', "hunger", 1000000)
    TriggerEvent('esx_status:add', "thirst", 1000000)
end

function playerSpawned()
    TriggerEvent('esx_basicneeds:resetStatus')
    TriggerServerEvent('esx:onPlayerSpawn')
    TriggerEvent('esx:onPlayerSpawn')
    TriggerEvent('playerSpawned')
end

-- © 𝐴𝑟𝑖𝑢𝑠 𝐷𝑒𝑣𝑒𝑙𝑜𝑝𝑚𝑒𝑛𝑡
