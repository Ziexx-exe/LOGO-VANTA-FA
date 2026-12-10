-- ============================================================
-- AURORA Context Menu — Serveur
-- Validation de toutes les actions sensibles : permission, distance, état
-- ============================================================

local Cuffed = {} -- [source] = true
local Escorting = {} -- [escortedSource] = escortSource
local Carrying = {} -- [carriedSource] = carrierSource

local function GetPlayerFromSource(src)
    return exports['core-framework']:GetPlayer(src)
end

local function ValidateDistance(src, targetSrc, maxDist)
    local p1 = GetPlayerPed(src)
    local p2 = GetPlayerPed(targetSrc)
    if not p1 or not p2 then return false end
    return #(GetEntityCoords(p1) - GetEntityCoords(p2)) <= (maxDist or 4.0)
end

local function Notify(src, data)
    TriggerClientEvent('aurora:client:notify', src, data)
end

-- ------------------------------------------------------------
-- Don / carte d'identité / infos
-- ------------------------------------------------------------
RegisterNetEvent('aurora:context:giveId', function(data)
    local src = source
    local target = tonumber(data.target)
    if not target or not ValidateDistance(src, target, 3.0) then return end
    local p = GetPlayerFromSource(src)
    if not p then return end
    TriggerClientEvent('aurora:client:showIdCard', target, {
        name = p:GetName(), dob = p.dob, sex = p.sex, job = p:GetJob().label, phone = p.phoneNumber,
    })
    Notify(src, { title = 'Carte d\'identité', text = 'Carte montrée.', type = 'success' })
end)

RegisterNetEvent('aurora:context:playerInfo', function(data)
    local src = source
    local target = tonumber(data.target)
    if not target or not ValidateDistance(src, target, 5.0) then return end
    local t = GetPlayerFromSource(target)
    local p = GetPlayerFromSource(src)
    if not t or not p then return end
    TriggerClientEvent('aurora:client:showPlayerInfo', src, {
        name = t:GetName(), job = t:GetJob().label, gradeLabel = t:GetJob().gradeLabel,
        serverId = target, gender = t.sex == 'm' and 'Homme' or 'Femme',
    })
end)

RegisterNetEvent('aurora:context:giveMoney', function(data)
    local src = source
    local target = tonumber(data.target)
    if not target then return end
    -- Le montant est saisi via l'input NUI, puis validé par l'event du framework
    TriggerClientEvent('aurora:client:inputGiveMoney', src, target)
end)

-- ------------------------------------------------------------
-- Menotter (permission police validée côté serveur)
-- ------------------------------------------------------------
RegisterNetEvent('aurora:context:cuff', function(data)
    local src = source
    local target = tonumber(data.target)
    if not target or src == target then return end
    if not ValidateDistance(src, target, 2.5) then
        return Notify(src, { title = 'Trop loin', text = 'Rapproche-toi de la cible.', type = 'error' })
    end
    if not exports['core-framework']:HasPermission(src, 'police.cuff')
        and not GetPlayerFromSource(src):HasJobPermission('police.cuff') then
        exports['core-logs']:Log('illegal', {
            title = 'Tentative non autorisée',
            description = ('ID %d a tenté de menotter sans permission (cible ID %d)'):format(src, target),
            color = 15105570,
            player = { name = GetPlayerName(src) or '?', id = src, license = exports['core-framework']:GetIdentifier(src) },
        })
        return Notify(src, { title = 'Refusé', text = 'Action non autorisée.', type = 'error' })
    end
    local newState = not Cuffed[target]
    Cuffed[target] = newState or nil
    if not newState and Escorting[target] then
        local escorter = Escorting[target]
        Escorting[target] = nil
        TriggerClientEvent('aurora:client:escortStop', escorter, target)
    end
    TriggerClientEvent('aurora:client:setCuffed', target, newState)
    Notify(src, { title = 'Menottes', text = newState and 'Cible menottée.' or 'Cible libérée.', type = 'success' })
    Notify(target, { title = 'Menottes', text = newState and 'Vous êtes menotté !' or 'Vous êtes libéré.', type = newState and 'error' or 'success' })
    exports['core-logs']:Log('jobs', {
        title = newState and 'Menottage' or 'Déménagement des menottes',
        description = ('ID %d %s ID %d'):format(src, newState and 'a menotté' or 'a libéré', target),
        player = { name = GetPlayerName(src) or '?', id = src, license = exports['core-framework']:GetIdentifier(src) },
    })
end)

RegisterNetEvent('aurora:context:releaseSelf', function()
    local src = source
    if Cuffed[src] then
        Cuffed[src] = nil
        TriggerClientEvent('aurora:client:setCuffed', src, false)
    end
end)

-- ------------------------------------------------------------
-- Fouille (permission police)
-- ------------------------------------------------------------
RegisterNetEvent('aurora:context:search', function(data)
    local src = source
    local target = tonumber(data.target)
    if not target or src == target then return end
    if not ValidateDistance(src, target, 2.5) then
        return Notify(src, { title = 'Trop loin', text = 'Rapproche-toi de la cible.', type = 'error' })
    end
    local officer = GetPlayerFromSource(src)
    if not officer or not officer:HasJobPermission('police.search') then
        exports['core-logs']:Log('illegal', {
            title = 'Fouille non autorisée',
            description = ('ID %d a tenté de fouiller ID %d sans permission'):format(src, target),
            color = 15105570,
            player = { name = GetPlayerName(src) or '?', id = src, license = exports['core-framework']:GetIdentifier(src) },
        })
        return Notify(src, { title = 'Refusé', text = 'Action non autorisée.', type = 'error' })
    end
    local inventory = exports['aurora-inventory']:GetInventory(exports['core-framework']:GetCharacterId(target))
    local t = GetPlayerFromSource(target)
    exports['core-logs']:Log('inventory', {
        title = 'Fouille',
        description = ('ID %d a fouillé %s [ID %d] — %d objet(s) trouvé(s)'):format(src, t and t:GetName() or '?', target, inventory and #inventory or 0),
        player = { name = officer:GetName(), id = src, license = officer.license },
    })
    TriggerClientEvent('aurora:client:showSearchResults', src, { target = target, items = inventory or {}, name = t and t:GetName() or 'Inconnu' })
end)

-- ------------------------------------------------------------
-- Escorter
-- ------------------------------------------------------------
RegisterNetEvent('aurora:context:escort', function(data)
    local src = source
    local target = tonumber(data.target)
    if not target or src == target then return end
    if not ValidateDistance(src, target, 2.5) then return end
    if not GetPlayerFromSource(src):HasJobPermission('police.cuff') then return end
    if not Cuffed[target] then
        return Notify(src, { title = 'Impossible', text = 'La cible doit être menottée.', type = 'error' })
    end
    if Escorting[target] then
        local old = Escorting[target]
        Escorting[target] = nil
        TriggerClientEvent('aurora:client:escortStop', old, target)
        if old == src then
            return Notify(src, { title = 'Escort', text = 'Escorte terminée.', type = 'info' })
        end
    end
    Escorting[target] = src
    TriggerClientEvent('aurora:client:escortStart', src, target)
    TriggerClientEvent('aurora:client:escortPlayer', target, src)
    Notify(src, { title = 'Escort', text = 'Escorte en cours.', type = 'success' })
end)

-- ------------------------------------------------------------
-- Porter
-- ------------------------------------------------------------
RegisterNetEvent('aurora:context:carry', function(data)
    local src = source
    local target = tonumber(data.target)
    if not target or src == target then return end
    if not ValidateDistance(src, target, 2.5) then return end
    if Carrying[target] then
        local old = Carrying[target]
        Carrying[target] = nil
        TriggerClientEvent('aurora:client:carryStop', old, target)
        TriggerClientEvent('aurora:client:carryPlayer', target, false)
        if old == src then return end
    end
    Carrying[target] = src
    TriggerClientEvent('aurora:client:carryStart', src, target)
    TriggerClientEvent('aurora:client:carryPlayer', target, true)
end)

-- Nettoyage
AddEventHandler('playerDropped', function()
    local src = source
    Cuffed[src] = nil
    if Escorting[src] then Escorting[src] = nil end
    for target, escorter in pairs(Escorting) do
        if escorter == src then
            Escorting[target] = nil
            TriggerClientEvent('aurora:client:escortStop', target, src)
        end
    end
    for target, carrier in pairs(Carrying) do
        if carrier == src then
            Carrying[target] = nil
            TriggerClientEvent('aurora:client:carryPlayer', target, false)
        end
    end
end)

RegisterNetEvent('aurora:context:lockVehicle', function(data)
    local src = source
    local netId = tonumber(data.entity)
    if not netId then return end
    local entity = NetworkGetEntityFromNetworkId(netId)
    if not entity or not DoesEntityExist(entity) then return end
    local ped = GetPlayerPed(src)
    if #(GetEntityCoords(ped) - GetEntityCoords(entity)) > 12.0 then return end
    TriggerClientEvent('aurora:client:toggleVehicleLock', src, netId)
end)
