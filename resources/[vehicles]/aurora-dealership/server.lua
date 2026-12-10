-- ============================================================
-- AURORA Dealership — Serveur
-- ============================================================

local Catalog = {
    { model = 'blista',  label = 'Blista',  price = 15000,  category = 'Compacte' },
    { model = 'sultan',  label = 'Sultan',  price = 35000,  category = 'Sportive' },
    { model = 'comet2',  label = 'Comet',   price = 95000,  category = 'Sportive' },
    { model = 'granger', label = 'Granger', price = 55000,  category = 'SUV' },
    { model = 'bison',   label = 'Bison',   price = 45000,  category = 'Utilitaire' },
    { model = 'ztype',   label = 'Z-Type',  price = 500000, category = 'Luxe' },
}

exports('GetCatalog', function() return Catalog end)

RegisterNetEvent('aurora:dealer:catalog', function()
    TriggerClientEvent('aurora:dealer:catalogData', source, Catalog)
end)

RegisterNetEvent('aurora:dealer:buy', function(model)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local entry = nil
    for _, c in ipairs(Catalog) do
        if c.model == tostring(model) then entry = c break end
    end
    if not entry then return end
    if not p:RemoveMoney('bank', entry.price, ('Achat %s'):format(entry.label)) then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Concession', text = 'Fonds insuffisants.', type = 'error' })
    end
    local plate = ('AUR%s'):format(math.random(10000, 99999))
    MySQL.insert.await('INSERT INTO vehicles (plate, owner, model, label, garage, state) VALUES (?, ?, ?, ?, "legion", "stored")', {
        plate, p.characterId, entry.model, entry.label,
    })
    MySQL.insert('INSERT INTO vehicle_keys (character_id, plate) VALUES (?, ?)', { p.characterId, plate })
    exports['core-logs']:Log('vehicles', {
        title = 'Achat véhicule',
        description = ('%s [ID %d] a acheté %s (%s) — plaque %s'):format(p:GetName(), src, entry.label, FormatMoney(entry.price), plate),
        player = { name = p:GetName(), id = src, license = p.license },
    })
    TriggerClientEvent('aurora:client:notify', src, { title = 'Concession', text = ('%s acheté ! Plaque : %s (garage Legion)'):format(entry.label, plate), type = 'success', duration = 8000 })
    TriggerClientEvent('aurora:dealer:testdriveEnd', src)
end)
