local QBCore = GetResourceState('qb-core'):find('start') and exports['qb-core']:GetCoreObject() or nil

if not QBCore then return end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    player.loaded = true
    Wait(3000)
    onPlayerLoaded()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    player.loaded = false
    player.isDead = false
end)

function getPlayerJobGrade()
    local playerData = QBCore.Functions.GetPlayerData()
    local jobGrade = playerData.job.grade

    return type(jobGrade) == "table" and jobGrade.level or jobGrade
end

function playerJob()
    local playerData = QBCore.Functions.GetPlayerData()

    return playerData.job.name
end

function hasJob(jobs)
    local playerData = QBCore.Functions.GetPlayerData()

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
    TriggerEvent("qb-bossmenu:client:OpenMenu")
end

function healStatus()
    local playerData = QBCore.Functions.GetPlayerData()

    TriggerServerEvent('consumables:server:addHunger', playerData.metadata.hunger + 100000)
    TriggerServerEvent('consumables:server:addThirst', playerData.metadata.hunger + 100000)
end

function playerSpawned()
end

-- © 𝐴𝑟𝑖𝑢𝑠 𝐷𝑒𝑣𝑒𝑙𝑜𝑝𝑚𝑒𝑛𝑡
