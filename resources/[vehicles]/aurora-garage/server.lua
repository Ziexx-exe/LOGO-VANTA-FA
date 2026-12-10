-- ============================================================
-- AURORA Garage — Serveur
-- ============================================================

local function GetPlayer(src) return exports['core-framework']:GetPlayer(src) end

RegisterNetEvent('aurora:garage:store', function(data)
    local src = source
    local p = GetPlayer(src)
    if not p or type(data) ~= 'table' then return end
    local plate = tostring(data.plate or ''):gsub('%s+$', ''):sub(1, 10)
    local netId = tonumber(data.netId)
    local garage = tostring(data.garage or 'legion')
    if plate == '' then return end
    local vehicle = netId and NetworkGetEntityFromNetworkId(netId) or 0
    if not vehicle or not DoesEntityExist(vehicle) then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Garage', text = 'Véhicule introuvable.', type = 'error' })
    end
    local props = Entity(vehicle).state and json.encode({
        mods = {},
        fuel = data.fuel or 100.0,
        engine = GetVehicleEngineHealth(vehicle),
    }) or nil
    MySQL.update.await('UPDATE vehicles SET state = "stored", garage = ?, fuel = ?, engine = ?, props = ? WHERE plate = ? AND owner = ?', {
        garage, data.fuel or 100.0, GetVehicleEngineHealth(vehicle), props, plate, p.characterId,
    })
    -- Retirer les clés si stocké (optionnel : les clés restent)
    exports['core-logs']:Log('vehicles', {
        title = 'Rangement véhicule',
        description = ('%s [ID %d] a rangé %s au garage %s'):format(p:GetName(), src, plate, garage),
        player = { name = p:GetName(), id = src, license = p.license },
    })
    TriggerClientEvent('aurora:client:notify', src, { title = 'Garage', text = ('%s rangé.'):format(plate), type = 'success' })
    TriggerClientEvent('aurora:garage:stored', src, netId)
end)

RegisterNetEvent('aurora:garage:list', function(garage)
    local src = source
    local p = GetPlayer(src)
    if not p then return end
    garage = tostring(garage or 'legion')
    local rows = MySQL.query.await('SELECT plate, model, label, state, garage, fuel, engine FROM vehicles WHERE owner = ?', { p.characterId })
    TriggerClientEvent('aurora:garage:menu', src, { garage = garage, vehicles = rows or {} })
end)

RegisterNetEvent('aurora:garage:take', function(plate, garage)
    local src = source
    local p = GetPlayer(src)
    if not p then return end
    plate = tostring(plate or ''):gsub('%s+$', ''):sub(1, 10)
    garage = tostring(garage or 'legion')
    local row = MySQL.single.await('SELECT * FROM vehicles WHERE plate = ? AND owner = ?', { plate, p.characterId })
    if not row then return end
    if row.state ~= 'stored' then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Garage', text = 'Ce véhicule n\'est pas dans le garage.', type = 'error' })
    end
    if row.garage ~= garage then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Garage', text = ('Ce véhicule est au garage %s.'):format(row.garage), type = 'error' })
    end
    TriggerClientEvent('aurora:garage:spawn', src, {
        plate = row.plate, model = row.model, fuel = row.fuel, engine = row.engine, props = row.props,
    })
    exports['core-logs']:Log('vehicles', {
        title = 'Sortie de garage',
        description = ('%s [ID %d] a sorti %s'):format(p:GetName(), src, plate),
        player = { name = p:GetName(), id = src, license = p.license },
    })
end)

-- Sortie validée : l'état passe "out" quand le spawn client est confirmé
RegisterNetEvent('aurora:garage:taken', function(plate)
    local src = source
    local p = GetPlayer(src)
    if not p then return end
    plate = tostring(plate or ''):sub(1, 10)
    MySQL.update.await('UPDATE vehicles SET state = "out" WHERE plate = ? AND owner = ?', { plate, p.characterId })
    TriggerClientEvent('aurora:keys:add', src, plate)
end)

-- Fourrière
RegisterNetEvent('aurora:impound:list', function()
    local src = source
    local p = GetPlayer(src)
    if not p then return end
    local rows = MySQL.query.await([[SELECT i.plate, i.reason, i.fine, v.model, v.label FROM impound i
        LEFT JOIN vehicles v ON v.plate = i.plate WHERE v.owner = ?]], { p.characterId })
    TriggerClientEvent('aurora:impound:menu', src, rows or {})
end)

RegisterNetEvent('aurora:impound:release', function(plate)
    local src = source
    local p = GetPlayer(src)
    plate = tostring(plate or ''):gsub('%s+$', ''):sub(1, 10)
    if not p or plate == '' then return end
    local row = MySQL.single.await([[SELECT i.*, v.owner FROM impound i JOIN vehicles v ON v.plate = i.plate
        WHERE i.plate = ? AND v.owner = ?]], { plate, p.characterId })
    if not row then return end
    if not p:RemoveMoney('bank', row.fine or 0, 'Fourrière ' .. plate) then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Fourrière', text = 'Fonds insuffisants pour payer la fourrière.', type = 'error' })
    end
    MySQL.update.await('DELETE FROM impound WHERE plate = ?', { plate })
    MySQL.update.await('UPDATE vehicles SET state = "stored", garage = "legion" WHERE plate = ?', { plate })
    exports['core-logs']:Log('vehicles', {
        title = 'Fourrière payée',
        description = ('%s [ID %d] a payé %s pour récupérer %s'):format(p:GetName(), src, FormatMoney(row.fine or 0), plate),
        player = { name = p:GetName(), id = src, license = p.license },
    })
    TriggerClientEvent('aurora:client:notify', src, { title = 'Fourrière', text = ('%s récupérable au garage Legion.'):format(plate), type = 'success' })
end)

-- Mise en fourrière (police) : permission validée
RegisterNetEvent('aurora:impound:add', function(plate, reason)
    local src = source
    local officer = GetPlayer(src)
    plate = tostring(plate or ''):gsub('%s+$', ''):sub(1, 10)
    if not officer or plate == '' then return end
    if not officer:HasJobPermission('police.impound') then return end
    MySQL.insert.await('INSERT INTO impound (plate, reason, officer) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE reason = VALUES(reason)', {
        plate, tostring(reason or ''):sub(1, 128), officer:GetName(),
    })
    MySQL.update.await('UPDATE vehicles SET state = "impounded" WHERE plate = ?', { plate })
    exports['core-logs']:Log('vehicles', {
        title = 'Mise en fourrière',
        description = ('%s a mis %s en fourrière (%s)'):format(officer:GetName(), plate, reason or 'n/a'),
        player = { name = officer:GetName(), id = src, license = officer.license },
    })
end)
