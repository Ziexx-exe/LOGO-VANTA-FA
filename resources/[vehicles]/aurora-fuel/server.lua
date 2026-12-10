-- ============================================================
-- AURORA Fuel — Serveur (paiement validé)
-- ============================================================

local FUEL_PRICE = 2

RegisterNetEvent('aurora:fuel:pay', function(liters, netId)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    liters = math.floor(tonumber(liters) or 0)
    netId = tonumber(netId)
    if not p or liters <= 0 or liters > 100 or not netId then return end
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    local ped = GetPlayerPed(src)
    if #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) > 8.0 then return end
    local cost = liters * FUEL_PRICE
    if not p:RemoveMoney('cash', cost, ('Carburant %d L'):format(liters)) then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Station', text = 'Espèces insuffisantes.', type = 'error' })
    end
    TriggerClientEvent('aurora:fuel:refuel', src, liters, netId)
end)
