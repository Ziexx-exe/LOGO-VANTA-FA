-- ============================================================
-- AURORA Inventaire — Serveur (autorité unique)
-- owner = "char:<characterId>" | "trunk:<plate>"
-- ============================================================

local Inventories = {} -- [owner] = { { item, amount, label, weight }, ... }
local Items = {} -- catalogue

local function OwnerForCharacter(characterId) return ('char:%d'):format(characterId) end

local function LoadItems()
    if not MySQL then
        print('^1[aurora-inventory] MySQL est nil : le resource oxmysql est absent ou non démarré. Installe oxmysql et garde `ensure oxmysql` avant `ensure [framework]` dans server.cfg.^0')
        return
    end
    local rows = MySQL.query.await('SELECT name, label, weight, stackable, usable FROM items')
    for _, row in ipairs(rows or {}) do
        Items[row.name] = row
    end
end
CreateThread(function() LoadItems() end)

local function LoadInventory(owner)
    if Inventories[owner] then return Inventories[owner] end
    local rows = MySQL.query.await('SELECT item, amount FROM inventories WHERE owner = ?', { owner })
    local inv = {}
    for _, row in ipairs(rows or {}) do
        local def = Items[row.item]
        inv[#inv + 1] = {
            item = row.item,
            label = def and def.label or row.item,
            weight = def and def.weight or 100,
            usable = def and def.usable or false,
            amount = row.amount,
        }
    end
    Inventories[owner] = inv
    return inv
end

local function SaveInventory(owner)
    local inv = Inventories[owner]
    if not inv then return end
    MySQL.update.await('DELETE FROM inventories WHERE owner = ?', { owner })
    for _, entry in ipairs(inv) do
        if entry.amount > 0 then
            MySQL.insert('INSERT INTO inventories (owner, item, amount) VALUES (?, ?, ?)', { owner, entry.item, entry.amount })
        end
    end
end

-- ------------------------------------------------------------
-- API exports
-- ------------------------------------------------------------
exports('GetInventory', function(owner)
    if type(owner) == 'number' then owner = OwnerForCharacter(owner) end
    return LoadInventory(owner)
end)

exports('AddItem', function(characterId, item, amount)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 or not Items[item] then return false end
    local owner = OwnerForCharacter(characterId)
    local inv = LoadInventory(owner)
    for _, entry in ipairs(inv) do
        if entry.item == item then
            entry.amount = entry.amount + amount
            SaveInventory(owner)
            local src = exports['core-framework']:GetPlayerByCharacter(characterId)
            if src then
                TriggerClientEvent('aurora:inventory:refresh', src, inv)
                TriggerClientEvent('aurora:client:notify', src, { title = 'Inventaire', text = ('+%d %s'):format(amount, entry.label), type = 'success' })
            end
            return true
        end
    end
    local def = Items[item]
    inv[#inv + 1] = { item = item, label = def.label, weight = def.weight, usable = def.usable == 1, amount = amount }
    SaveInventory(owner)
    local src = exports['core-framework']:GetPlayerByCharacter(characterId)
    if src then
        TriggerClientEvent('aurora:inventory:refresh', src, inv)
        TriggerClientEvent('aurora:client:notify', src, { title = 'Inventaire', text = ('+%d %s'):format(amount, def.label), type = 'success' })
    end
    return true
end)

exports('RemoveItem', function(characterId, item, amount)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    local owner = OwnerForCharacter(characterId)
    local inv = LoadInventory(owner)
    for i, entry in ipairs(inv) do
        if entry.item == item then
            if entry.amount < amount then return false end
            entry.amount = entry.amount - amount
            if entry.amount <= 0 then table.remove(inv, i) end
            SaveInventory(owner)
            local src = exports['core-framework']:GetPlayerByCharacter(characterId)
            if src then TriggerClientEvent('aurora:inventory:refresh', src, inv) end
            return true
        end
    end
    return false
end)

exports('HasItem', function(characterId, item, amount)
    amount = amount or 1
    local inv = exports['aurora-inventory']:GetInventory(characterId)
    for _, entry in ipairs(inv) do
        if entry.item == item and entry.amount >= amount then return true end
    end
    return false
end)

exports('GetItems', function() return Items end)

-- ------------------------------------------------------------
-- Ouverture d'inventaire (joueur, coffre)
-- ------------------------------------------------------------
local OpenSessions = {} -- [source] = { owner = ... }

RegisterNetEvent('aurora:inventory:open', function()
    local src = source
    local characterId = exports['core-framework']:GetCharacterId(src)
    if not characterId then return end
    local owner = OwnerForCharacter(characterId)
    OpenSessions[src] = { owner = owner }
    TriggerClientEvent('aurora:inventory:show', src, {
        title = 'Inventaire',
        items = LoadInventory(owner),
        other = nil,
    })
end)

RegisterNetEvent('aurora:inventory:openTrunk', function(plate)
    local src = source
    if not plate or type(plate) ~= 'string' then return end
    plate = plate:gsub('%s+$', '')
    local owner = ('trunk:%s'):format(plate)
    OpenSessions[src] = { owner = owner }
    TriggerClientEvent('aurora:inventory:show', src, {
        title = 'Coffre — ' .. plate,
        items = LoadInventory(OwnerForCharacter(exports['core-framework']:GetCharacterId(src))),
        other = LoadInventory(owner),
    })
end)

AddEventHandler('playerDropped', function()
    local src = source
    local session = OpenSessions[src]
    if session then SaveInventory(session.owner) end
    OpenSessions[src] = nil
end)

RegisterNetEvent('aurora:inventory:close', function()
    local src = source
    local session = OpenSessions[src]
    if session then SaveInventory(session.owner) end
    OpenSessions[src] = nil
end)

-- Transfert entre inventaires (joueur ↔ coffre) : validé par session ouverte
RegisterNetEvent('aurora:inventory:move', function(data)
    local src = source
    local session = OpenSessions[src]
    if not session then return end
    local item = tostring(data.item or '')
    local amount = math.floor(tonumber(data.amount) or 1)
    local direction = data.direction -- 'in' (vers coffre) | 'out' (vers joueur)
    if not Items[item] or amount <= 0 or amount > 500 then return end
    local characterId = exports['core-framework']:GetCharacterId(src)
    if not characterId then return end
    local charOwner = OwnerForCharacter(characterId)
    local from = direction == 'in' and charOwner or session.owner
    local to = direction == 'in' and session.owner or charOwner
    local invFrom = LoadInventory(from)
    for i, entry in ipairs(invFrom) do
        if entry.item == item and entry.amount >= amount then
            entry.amount = entry.amount - amount
            if entry.amount <= 0 then table.remove(invFrom, i) end
            SaveInventory(from)
            local invTo = LoadInventory(to)
            local found = false
            for _, e in ipairs(invTo) do
                if e.item == item then
                    e.amount = e.amount + amount
                    found = true
                    break
                end
            end
            if not found then
                local def = Items[item]
                invTo[#invTo + 1] = { item = item, label = def.label, weight = def.weight, usable = def.usable == 1, amount = amount }
            end
            SaveInventory(to)
            exports['core-logs']:Log('inventory', {
                title = 'Transfert d\'objet',
                description = ('%s x%d : %s → %s'):format(item, amount, from, to),
                player = { name = GetPlayerName(src) or '?', id = src, license = exports['core-framework']:GetIdentifier(src) },
            })
            local playerInv = LoadInventory(charOwner)
            local otherInv = session.owner == charOwner and nil or LoadInventory(session.owner)
            TriggerClientEvent('aurora:inventory:show', src, {
                title = session.title or 'Inventaire',
                items = playerInv,
                other = otherInv,
            })
            return
        end
    end
end)

-- Utilisation d'un objet
RegisterNetEvent('aurora:inventory:use', function(item)
    local src = source
    local characterId = exports['core-framework']:GetCharacterId(src)
    if not characterId or not exports['aurora-inventory']:HasItem(characterId, item, 1) then return end
    TriggerEvent('aurora:items:use', src, item)
end)

-- ============================================================
-- Objets utilisables (validés : l'objet est retiré côté serveur)
-- ============================================================
RegisterNetEvent('aurora:items:use', function(src, item)
    local characterId = exports['core-framework']:GetCharacterId(src)
    if not characterId then return end
    if item == 'water' or item == 'bread' then
        if not exports['aurora-inventory']:RemoveItem(characterId, item, 1) then return end
        TriggerClientEvent('aurora:client:restoreHealth', src, 25)
        TriggerClientEvent('aurora:client:notify', src, { title = 'Consommation', text = 'Vous vous sentez mieux.', type = 'success' })
    elseif item == 'bandage' then
        if not exports['aurora-inventory']:RemoveItem(characterId, item, 1) then return end
        TriggerClientEvent('aurora:client:restoreHealth', src, 50)
        TriggerClientEvent('aurora:client:notify', src, { title = 'Soin', text = 'Vous avez utilisé un bandage.', type = 'success' })
    elseif item == 'repairkit' then
        exports['aurora-inventory']:RemoveItem(characterId, item, 1)
        TriggerClientEvent('aurora:vehicles:repairNearest', src)
    elseif item == 'phone' then
        TriggerClientEvent('aurora:phone:open', src)
    elseif item == 'idcard' then
        TriggerClientEvent('aurora:client:showIdNearby', src, { name = 'identité', job = '', dob = '' })
    end
end)
