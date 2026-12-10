-- ============================================================
-- AURORA Mechanic — Serveur
-- ============================================================

RegisterNetEvent('aurora:mechanic:repairRequest', function(netId)
    local src = source
    local mech = exports['core-framework']:GetPlayer(src)
    netId = tonumber(netId)
    if not mech or not mech:HasJobPermission('mechanic.repair') then return end
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    if #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(vehicle)) > 6.0 then return end
    TriggerClientEvent('aurora:mechanic:repaired', src, netId)
    exports['core-logs']:Log('jobs', {
        title = 'Réparation mécanicien',
        description = ('%s [ID %d] a réparé un véhicule'):format(mech:GetName(), src),
        player = { name = mech:GetName(), id = src, license = mech.license },
    })
end)
