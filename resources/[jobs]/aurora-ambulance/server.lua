-- ============================================================
-- AURORA Ambulance — Serveur
-- ============================================================

RegisterNetEvent('aurora:ems:healRequest', function(targetId)
    local src = source
    local medic = exports['core-framework']:GetPlayer(src)
    targetId = tonumber(targetId)
    if not medic or medic.job ~= 'ambulance' then return end
    local target = exports['core-framework']:GetPlayer(targetId)
    if not target then return end
    local p1, p2 = GetPlayerPed(src), GetPlayerPed(targetId)
    if #(GetEntityCoords(p1) - GetEntityCoords(p2)) > 3.0 then return end
    TriggerClientEvent('aurora:client:restoreHealth', targetId, 60)
    TriggerClientEvent('aurora:client:notify', src, { title = 'EMS', text = ('%s soigné.'):format(target:GetName()), type = 'success' })
    TriggerClientEvent('aurora:client:notify', targetId, { title = 'EMS', text = 'Vous avez été soigné.', type = 'success' })
    exports['core-logs']:Log('jobs', {
        title = 'Soin EMS',
        description = ('%s [ID %d] a soigné %s [ID %d]'):format(medic:GetName(), src, target:GetName(), targetId),
        player = { name = medic:GetName(), id = src, license = medic.license },
    })
end)
