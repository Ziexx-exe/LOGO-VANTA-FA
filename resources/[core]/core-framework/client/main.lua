-- ============================================================
-- AURORA Framework — Client
-- ============================================================

local playerData = nil
local isLoggedIn = false

RegisterNetEvent('aurora:client:playerDataLoaded', function(data)
    playerData = data
    isLoggedIn = true
    TriggerEvent('aurora:framework:ready', data)
end)

RegisterNetEvent('aurora:framework:loggedOut', function()
    playerData = nil
    isLoggedIn = false
end)

exports('GetPlayerData', function() return playerData end)
exports('IsLoggedIn', function() return isLoggedIn end)
exports('GetJob', function()
    return playerData and playerData.job or nil
end)
exports('GetMoney', function(account)
    if not playerData then return 0 end
    return account == 'bank' and playerData.bank or playerData.cash
end)
exports('HasPermission', function(perm)
    return FrameworkCheck(perm)
end)

-- État mort (utilisé par le HUD, le téléphone, le menu contextuel)
local isDead = false
RegisterNetEvent('aurora:client:setDead', function(state) isDead = state end)
exports('IsDead', function() return isDead end)

-- Sauvegarde de la position (léger : 1 requête toutes les 60s si connecté)
CreateThread(function()
    while true do
        Wait(60000)
        if isLoggedIn and not isDead then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            TriggerServerEvent('aurora:server:savePosition', { x = coords.x, y = coords.y, z = coords.z }, GetEntityHeading(ped))
        end
    end
end)

function FrameworkCheck(perm)
    -- Côté client : indicatif uniquement. Le serveur reste l'autorité.
    if playerData and playerData.group == 'admin' then return true end
    return false
end

-- Spawn initial après sélection de personnage
RegisterNetEvent('aurora:client:startSession', function(position)
    CreateThread(function()
        local ped = PlayerPedId()
        FreezeEntityPosition(ped, true)
        ShutdownLoadingScreen()
        ShutdownLoadingScreenNui()
        if position then
            RequestCollisionAtCoord(position.x, position.y, position.z)
            SetEntityCoordsNoOffset(ped, position.x, position.y, position.z, false, false, false)
            SetEntityHeading(ped, position.h or 0.0)
        end
        Wait(500)
        FreezeEntityPosition(ped, false)
        DoScreenFadeIn(800)
        TriggerServerEvent('aurora:server:playerSpawned')
    end)
end)
