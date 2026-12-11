-- ============================================================
-- AURORA Mechanic — Client
-- ============================================================

local Garage = { coords = vector3(-347.3, -133.4, 39.0), label = "Benny's" }

exports['core-contextmenu']:RegisterProvider(function(target)
    local data = exports['core-framework']:GetPlayerData()
    if not data or data.job.name ~= 'mechanic' then return nil end
    if target.type ~= 'vehicle' then return nil end
    return {
        { label = 'Mécanicien', type = 'header' },
        { label = 'Réparer le véhicule', icon = 'hood', event = 'aurora:mechanic:repair', data = { entity = VehToNet(target.entity) } },
        { label = 'Nettoyer', icon = 'hood', event = 'aurora:mechanic:clean', data = { entity = VehToNet(target.entity) } },
    }
end)

RegisterNetEvent('aurora:mechanic:repair', function(data)
    local vehicle = NetworkGetEntityFromNetworkId(data.entity)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    TriggerServerEvent('aurora:mechanic:repairRequest', data.entity)
end)

RegisterNetEvent('aurora:mechanic:clean', function(data)
    local vehicle = NetworkGetEntityFromNetworkId(data.entity)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    SetVehicleDirtLevel(vehicle, 0.0)
end)

RegisterNetEvent('aurora:mechanic:repaired', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    exports['core-progress']:Start('Réparation professionnelle', 10000, function(done)
        if done then
            SetVehicleEngineHealth(vehicle, 1000.0)
            SetVehicleFixed(vehicle)
            exports['core-notifications']:Notify({ title = 'Mécanicien', text = 'Véhicule réparé.', type = 'success' })
        end
    end, true)
end)
