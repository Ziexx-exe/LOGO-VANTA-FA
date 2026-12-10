-- ============================================================
-- AURORA Activities — Serveur
-- Récolte / traitement / vente — tout validé côté serveur :
-- position, distance, cooldown anti-farm, quantités plafonnées
-- ============================================================

local Cooldowns = {} -- [source..':action'] = timestamp

local Activities = {
    mine = {
        harvest = { item = 'copper', zone = vector3(2945.2, 2795.3, 41.0), label = 'Mine de cuivre', amount = 2, cooldown = 8000 },
        process = { from = 'copper', to = 'steel', zone = vector3(1110.2, -2007.3, 31.0), label = 'Fonderie', amount = 1, cooldown = 10000 },
        sell = { item = 'steel', zone = vector3(-1168.1, -2023.8, 13.2), label = 'Vendeur de métaux', price = 180, cooldown = 6000 },
    },
    lumberjack = {
        harvest = { item = 'wood', zone = vector3(-554.8, 5337.4, 73.6), label = 'Forêt', amount = 2, cooldown = 8000 },
        process = { from = 'wood', to = 'plank', zone = vector3(-700.2, 5802.6, 12.6), label = 'Scierie', amount = 1, cooldown = 10000 },
        sell = { item = 'plank', zone = vector3(1243.6, -2005.4, 52.5), label = 'Chantier', price = 160, cooldown = 6000 },
    },
    fisherman = {
        harvest = { item = 'fish', zone = vector3(3858.9, 4461.8, 2.7), label = 'Zone de pêche', amount = 1, cooldown = 12000 },
        sell = { item = 'fish', zone = vector3(-1839.7, -1194.4, 14.3), label = 'Marché aux poissons', price = 120, cooldown = 6000 },
    },
}

exports('GetActivities', function() return Activities end)

local function CheckCooldown(src, key, ms)
    local now = GetGameTimer()
    local id = src .. ':' .. key
    if Cooldowns[id] and now < Cooldowns[id] then return false end
    Cooldowns[id] = now + ms
    return true
end

local function ValidateZone(src, zone, maxDist)
    return #(GetEntityCoords(GetPlayerPed(src)) - zone) <= (maxDist or 15.0)
end

RegisterNetEvent('aurora:activities:harvest', function(jobName)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local act = Activities[jobName]
    if not act or p.job ~= jobName then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Métier', text = 'Réservé aux employés du métier.', type = 'error' })
    end
    local h = act.harvest
    if not ValidateZone(src, h.zone) then
        exports['core-logs']:Log('illegal', {
            title = 'Récolte hors zone',
            description = ('ID %d a tenté une récolte hors zone (%s)'):format(src, jobName),
            player = { name = GetPlayerName(src) or '?', id = src, license = exports['core-framework']:GetIdentifier(src) },
        })
        return
    end
    if not CheckCooldown(src, 'harvest' .. jobName, h.cooldown) then return end
    exports['aurora-inventory']:AddItem(p.characterId, h.item, h.amount)
    exports['core-logs']:Log('jobs', {
        title = 'Récolte',
        description = ('%s a récolté %s x%d (%s)'):format(p:GetName(), h.item, h.amount, h.label),
        player = { name = p:GetName(), id = src, license = p.license },
    })
end)

RegisterNetEvent('aurora:activities:process', function(jobName)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local act = Activities[jobName]
    local pr = act and act.process
    if not pr or p.job ~= jobName then return end
    if not ValidateZone(src, pr.zone) then return end
    if not CheckCooldown(src, 'process' .. jobName, pr.cooldown) then return end
    if exports['aurora-inventory']:RemoveItem(p.characterId, pr.from, pr.amount) then
        exports['aurora-inventory']:AddItem(p.characterId, pr.to, pr.amount)
        exports['core-logs']:Log('jobs', {
            title = 'Traitement',
            description = ('%s : %s → %s x%d'):format(p:GetName(), pr.from, pr.to, pr.amount),
            player = { name = p:GetName(), id = src, license = p.license },
        })
    end
end)

RegisterNetEvent('aurora:activities:sell', function(jobName)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local act = Activities[jobName]
    local s = act and act.sell
    if not s or p.job ~= jobName then return end
    if not ValidateZone(src, s.zone) then return end
    if not CheckCooldown(src, 'sell' .. jobName, s.cooldown) then return end
    local inv = exports['aurora-inventory']:GetInventory(p.characterId)
    local total = 0
    for _, entry in ipairs(inv) do
        if entry.item == s.item then total = total + entry.amount end
    end
    if total == 0 then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Vente', text = 'Vous n\'avez rien à vendre.', type = 'error' })
    end
    local amount = math.min(total, 20)
    if not exports['aurora-inventory']:RemoveItem(p.characterId, s.item, amount) then return end
    local earned = amount * s.price
    p:AddMoney('bank', earned, ('Vente %s x%d'):format(s.item, amount))
    exports['core-logs']:Log('jobs', {
        title = 'Vente',
        description = ('%s a vendu %s x%d pour %s'):format(p:GetName(), s.item, amount, FormatMoney(earned)),
        player = { name = p:GetName(), id = src, license = p.license },
    })
end)
