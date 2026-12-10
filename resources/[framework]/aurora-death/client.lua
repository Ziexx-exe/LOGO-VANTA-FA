-- ============================================================
-- AURORA Death — Client
-- ============================================================

local isDead = false
local deathTime = 0
local lastDamage = nil

local Hospital = vector3(298.6, -584.4, 43.3)

RegisterNetEvent('aurora:client:restoreHealth', function(health)
    local ped = PlayerPedId()
    local current = GetEntityHealth(ped)
    SetEntityHealth(ped, math.min(200, current + health))
end)

AddEventHandler('baseevents:onPlayerDied', function(killerType, coords)
    HandleDeath()
end)

AddEventHandler('baseevents:onPlayerKilled', function(killerId, data)
    HandleDeath(killerId)
end)

function HandleDeath(killerId)
    if isDead then return end
    isDead = true
    deathTime = GetGameTimer()
    local ped = PlayerPedId()
    TriggerEvent('aurora:client:setDead', true)
    TriggerServerEvent('aurora:death:died', killerId)
    local coords = GetEntityCoords(ped)
    local street = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local hospitalName = GetLabelText(street.main or street.street1 or 0)
    if hospitalName == 'NULL' then hospitalName = 'Los Santos' end
    SendNUIMessage({ action = 'death', data = { hospital = hospitalName } })
    SetNuiFocus(false, false)
    -- Caméra de mort
    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', GetEntityCoords(ped), 0.0, 0.0, 0.0, 50.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 0, true, true)
    -- Timer de respawn
    CreateThread(function()
        while isDead do
            Wait(1000)
            local elapsed = math.floor((GetGameTimer() - deathTime) / 1000)
            if elapsed >= 15 then
                SendNUIMessage({ action = 'canRespawn' })
                break
            end
        end
    end)
end

RegisterNUICallback('respawn', function(_, cb)
    if not isDead then cb('ok') return end
    isDead = false
    TriggerEvent('aurora:client:setDead', false)
    DestroyAllCams(true)
    RenderScriptCams(false, false, 0, true, true)
    SendNUIMessage({ action = 'hide' })
    DoScreenFadeOut(500)
    Wait(600)
    local ped = PlayerPedId()
    SetEntityCoordsNoOffset(ped, Hospital.x, Hospital.y, Hospital.z, false, false, false)
    SetEntityHeading(ped, 158.0)
    SetEntityHealth(ped, 200)
    ClearPedBloodDamage(ped)
    TriggerServerEvent('aurora:death:respawned')
    TriggerServerEvent('aurora:server:savePosition', { x = Hospital.x, y = Hospital.y, z = Hospital.z }, 158.0)
    Wait(300)
    DoScreenFadeIn(500)
    cb('ok')
end)

RegisterNetEvent('aurora:ems:revived', function()
    if not isDead then return end
    isDead = false
    TriggerEvent('aurora:client:setDead', false)
    DestroyAllCams(true)
    RenderScriptCams(false, false, 0, true, true)
    SendNUIMessage({ action = 'hide' })
    local ped = PlayerPedId()
    SetEntityHealth(ped, 200)
    ClearPedBloodDamage(ped)
end)

-- Réanimer un joueur à proximité (EMS)
RegisterCommand('revive', function()
    local closest = GetClosestPlayer()
    if closest == -1 or #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(GetPlayerPed(closest))) > 2.0 then
        return exports['core-notifications']:Notify({ title = 'Erreur', text = 'Aucun joueur à proximité.', type = 'error' })
    end
    TriggerServerEvent('aurora:death:requestRevive', GetPlayerServerId(closest))
end, false)

-- Heal admin via event serveur
RegisterNetEvent('aurora:client:heal', function()
    local ped = PlayerPedId()
    SetEntityHealth(ped, 200)
end)

exports('IsDead', function() return isDead end)
