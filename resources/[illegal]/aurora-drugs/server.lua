-- ============================================================
-- AURORA Drugs — Serveur
-- Récolte / emballage / vente illégale — zones validées + logs
-- ============================================================

local Zones = {
    harvest = { zone = vector3(2224.9, 5577.2, 53.9), item = 'weed', amount = 2, cooldown = 15000 },
    process = { zone = vector3(2442.7, 4968.4, 43.7), from = 'weed', to = 'weed_baggie', amount = 1, cooldown = 12000 },
    sell = { zone = vector3(-1172.1, -1571.6, 4.7), item = 'weed_baggie', price = 95, cooldown = 8000 },
}
local Cooldowns = {}

local function CheckCooldown(src, key, ms)
    local now = GetGameTimer()
    local id = src .. ':' .. key
    if Cooldowns[id] and now < Cooldowns[id] then return false end
    Cooldowns[id] = now + ms
    return true
end

RegisterNetEvent('aurora:drugs:harvest', function()
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local z = Zones.harvest
    if #(GetEntityCoords(GetPlayerPed(src)) - z.zone) > 20.0 then
        exports['core-logs']:Log('illegal', {
            title = 'Récolte hors zone (cannabis)',
            description = ('ID %d hors zone de récolte'):format(src),
            color = 15105570,
            player = { name = GetPlayerName(src) or '?', id = src, license = exports['core-framework']:GetIdentifier(src) },
        })
        return
    end
    if not CheckCooldown(src, 'dharvest', z.cooldown) then return end
    exports['aurora-inventory']:AddItem(p.characterId, z.item, z.amount)
    exports['core-logs']:Log('illegal', {
        title = 'Récolte cannabis',
        description = ('%s a récolté %s x%d'):format(p:GetName(), z.item, z.amount),
        color = 15105570,
        player = { name = p:GetName(), id = src, license = p.license },
    })
end)

RegisterNetEvent('aurora:drugs:process', function()
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local z = Zones.process
    if #(GetEntityCoords(GetPlayerPed(src)) - z.zone) > 20.0 then return end
    if not CheckCooldown(src, 'dprocess', z.cooldown) then return end
    if exports['aurora-inventory']:RemoveItem(p.characterId, z.from, z.amount) then
        exports['aurora-inventory']:AddItem(p.characterId, z.to, z.amount)
        exports['core-logs']:Log('illegal', {
            title = 'Conditionnement cannabis',
            description = ('%s : %s → %s'):format(p:GetName(), z.from, z.to),
            color = 15105570,
            player = { name = p:GetName(), id = src, license = p.license },
        })
    end
end)

RegisterNetEvent('aurora:drugs:sell', function()
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local z = Zones.sell
    if #(GetEntityCoords(GetPlayerPed(src)) - z.zone) > 20.0 then return end
    if not CheckCooldown(src, 'dsell', z.cooldown) then return end
    local inv = exports['aurora-inventory']:GetInventory(p.characterId)
    local total = 0
    for _, entry in ipairs(inv) do
        if entry.item == z.item then total = total + entry.amount end
    end
    if total == 0 then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Vente', text = 'Rien à vendre.', type = 'error' })
    end
    local amount = math.min(total, 10)
    if not exports['aurora-inventory']:RemoveItem(p.characterId, z.item, amount) then return end
    local earned = amount * z.price
    p:AddMoney('cash', earned, 'Vente illégale')
    exports['core-logs']:Log('illegal', {
        title = 'Vente illégale',
        description = ('%s a vendu %s x%d pour %s (cash)'):format(p:GetName(), z.item, amount, FormatMoney(earned)),
        color = 15105570,
        player = { name = p:GetName(), id = src, license = p.license },
    })
end)
