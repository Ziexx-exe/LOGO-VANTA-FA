-- ============================================================
-- AURORA Death — Serveur
-- ============================================================

RegisterNetEvent('aurora:death:died', function(killerId)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    MySQL.update('UPDATE characters SET is_dead = 1 WHERE id = ?', { p.characterId })
    local killerInfo = ''
    killerId = tonumber(killerId)
    if killerId and killerId > 0 then
        local k = exports['core-framework']:GetPlayer(killerId)
        killerInfo = k and (' — tué par %s'):format(k:GetName()) or (' — tué par ID %d'):format(killerId)
    end
    exports['core-logs']:Log('death', {
        title = 'Mort',
        description = ('%s [ID %d] est mort%s'):format(p:GetName(), src, killerInfo),
        player = { name = p:GetName(), id = src, license = p.license },
    })
end)

RegisterNetEvent('aurora:death:respawned', function()
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    MySQL.update('UPDATE characters SET is_dead = 0 WHERE id = ?', { p.characterId })
    exports['core-logs']:Log('death', {
        title = 'Réanimation (hôpital)',
        description = ('%s [ID %d] s\'est réveillé à l\'hôpital'):format(p:GetName(), src),
        player = { name = p:GetName(), id = src, license = p.license },
    })
end)

-- Réanimation par EMS : permission métier vérifiée côté serveur
RegisterNetEvent('aurora:death:requestRevive', function(targetId)
    local src = source
    local officer = exports['core-framework']:GetPlayer(src)
    targetId = tonumber(targetId)
    if not officer or not targetId then return end
    if not officer:HasJobPermission('ems.revive') then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Refusé', text = 'Réservé aux secouristes.', type = 'error' })
    end
    local target = exports['core-framework']:GetPlayer(targetId)
    if not target then return end
    local p1 = GetPlayerPed(src)
    local p2 = GetPlayerPed(targetId)
    if #(GetEntityCoords(p1) - GetEntityCoords(p2)) > 3.0 then return end
    TriggerClientEvent('aurora:ems:revived', targetId)
    MySQL.update('UPDATE characters SET is_dead = 0 WHERE id = ?', { target.characterId })
    TriggerClientEvent('aurora:client:notify', src, { title = 'Réanimation', text = ('%s réanimé.'):format(target:GetName()), type = 'success' })
    exports['core-logs']:Log('death', {
        title = 'Réanimation EMS',
        description = ('%s [ID %d] a réanimé %s [ID %d]'):format(officer:GetName(), src, target:GetName(), targetId),
        player = { name = officer:GetName(), id = src, license = officer.license },
    })
end)
