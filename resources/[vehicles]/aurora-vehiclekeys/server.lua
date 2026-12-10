-- ============================================================
-- AURORA Vehicle Keys — Serveur
-- ============================================================

RegisterNetEvent('aurora:keys:grantOnPurchase', function(plate, targetCharId)
    local src = source
    local characterId = tonumber(targetCharId) or exports['core-framework']:GetCharacterId(src)
    if not characterId or type(plate) ~= 'string' then return end
    plate = plate:sub(1, 10)
    MySQL.insert('INSERT IGNORE INTO vehicle_keys (character_id, plate) VALUES (?, ?)', { characterId, plate })
end)

RegisterNetEvent('aurora:keys:give', function(targetId, plate)
    local src = source
    local characterId = exports['core-framework']:GetCharacterId(src)
    local targetChar = exports['core-framework']:GetCharacterId(tonumber(targetId))
    if not characterId or not targetChar or type(plate) ~= 'string' then return end
    plate = plate:sub(1, 10)
    local row = MySQL.single.await('SELECT id FROM vehicle_keys WHERE character_id = ? AND plate = ?', { characterId, plate })
    local owner = MySQL.single.await('SELECT id FROM vehicles WHERE plate = ? AND owner = ?', { plate, characterId })
    if not row and not owner then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Clés', text = 'Vous n\'avez pas les clés de ce véhicule.', type = 'error' })
    end
    local ped1, ped2 = GetPlayerPed(src), GetPlayerPed(tonumber(targetId))
    if #(GetEntityCoords(ped1) - GetEntityCoords(ped2)) > 5.0 then return end
    MySQL.insert('INSERT IGNORE INTO vehicle_keys (character_id, plate, granted_by) VALUES (?, ?, ?)', { targetChar, plate, characterId })
    TriggerClientEvent('aurora:client:notify', tonumber(targetId), { title = 'Clés', text = ('Clés reçues pour %s'):format(plate), type = 'success' })
    TriggerClientEvent('aurora:client:notify', src, { title = 'Clés', text = 'Clés données.', type = 'success' })
    exports['core-logs']:Log('vehicles', {
        title = 'Clés données',
        description = ('ID %d a donné les clés de %s à ID %d'):format(src, plate, tonumber(targetId)),
    })
end)

RegisterNetEvent('aurora:keys:load', function()
    local src = source
    local characterId = exports['core-framework']:GetCharacterId(src)
    if not characterId then return end
    local rows = MySQL.query.await('SELECT plate FROM vehicle_keys WHERE character_id = ?', { characterId })
    local plates = {}
    for _, r in ipairs(rows or {}) do plates[#plates + 1] = r.plate end
    TriggerClientEvent('aurora:keys:sync', src, plates)
end)
