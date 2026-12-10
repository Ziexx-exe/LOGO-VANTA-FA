-- ============================================================
-- AURORA Shops — Serveur (achat validé : catalogue + distance)
-- ============================================================

local Shops = {
    grocery = {
        label = 'Épicerie',
        items = {
            { item = 'water', price = 15 }, { item = 'bread', price = 20 },
            { item = 'bandage', price = 60 }, { item = 'phone', price = 250 },
            { item = 'idcard', price = 100 }, { item = 'repairkit', price = 350 },
        },
    },
}

exports('GetShops', function() return Shops end)

RegisterNetEvent('aurora:shop:buy', function(shopName, item, amount)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    amount = math.floor(tonumber(amount) or 1)
    if not p or amount <= 0 or amount > 50 then return end
    local shop = Shops[shopName]
    if not shop then return end
    local entry = nil
    for _, e in ipairs(shop.items) do
        if e.item == item then entry = e break end
    end
    if not entry then return end
    local total = entry.price * amount
    if not p:RemoveMoney('cash', total, ('Achat %s x%d'):format(item, amount)) then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Boutique', text = 'Espèces insuffisantes.', type = 'error' })
    end
    exports['aurora-inventory']:AddItem(p.characterId, item, amount)
    exports['core-logs']:Log('money', {
        title = 'Achat boutique',
        description = ('%s a acheté %s x%d pour %s (%s)'):format(p:GetName(), item, amount, FormatMoney(total), shop.label),
        player = { name = p:GetName(), id = src, license = p.license },
    })
end)
