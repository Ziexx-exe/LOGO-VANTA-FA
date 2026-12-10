-- ============================================================
-- AURORA Admin Panel — Serveur
-- TOUTES les actions : permission vérifiée + log Discord + BDD
-- ============================================================

local function Guard(src, perm)
    if not exports['core-framework']:HasPermission(src, perm) then
        exports['core-logs']:Log('illegal', {
            title = 'Tentative admin non autorisée',
            description = ('ID %d a tenté l\'action %s sans permission'):format(src, perm),
            color = 15105570,
            player = { name = GetPlayerName(src) or '?', id = src, license = exports['core-framework']:GetIdentifier(src) },
        })
        return false
    end
    return true
end

local function AdminLog(staffName, staffSrc, action, targetName, targetLicense, details)
    MySQL.insert('INSERT INTO admin_actions (staff, target_license, action, details) VALUES (?, ?, ?, ?)', {
        staffName, targetLicense, action, (details or ''):sub(1, 255),
    })
    exports['core-logs']:Log('admin', {
        title = action,
        description = ('%s → %s : %s'):format(staffName, targetName or 'serveur', details or ''),
        player = { name = staffName, id = staffSrc, license = exports['core-framework']:GetIdentifier(staffSrc) },
    })
end

RegisterNetEvent('aurora:admin:open', function()
    local src = source
    if not Guard(src, 'admin.spectate') then return end
    local players = {}
    for _, id in ipairs(GetPlayers()) do
        local p = exports['core-framework']:GetPlayer(tonumber(id))
        if p then
            players[#players + 1] = {
                id = tonumber(id),
                name = p:GetName(),
                job = p:GetJob().label,
                cash = p.cash,
                bank = p.bank,
                group = p:GetGroup(),
                license = p.license,
            }
        else
            players[#players + 1] = { id = tonumber(id), name = GetPlayerName(id) or 'inconnu', job = '—', cash = 0, bank = 0, group = '—', license = '—' }
        end
    end
    TriggerClientEvent('aurora:admin:data', src, { players = players })
end)

RegisterNetEvent('aurora:admin:action', function(action, targetId, value)
    local src = source
    local staff = exports['core-framework']:GetPlayer(src)
    if not staff then return end
    targetId = tonumber(targetId)
    local target = targetId and exports['core-framework']:GetPlayer(targetId) or nil
    local targetName = target and target:GetName() or (targetId and ('ID ' .. targetId) or '—')
    local targetLicense = target and target.license or (targetId and exports['core-framework']:GetIdentifier(targetId) or '—')

    if action == 'kick' then
        if not Guard(src, 'admin.kick') then return end
        DropPlayer(targetId, ('Kické par %s — %s'):format(staff:GetName(), tostring(type(value) == 'table' and value.reason or value or '')))
        AdminLog(staff:GetName(), src, 'Kick', targetName, targetLicense, value)

    elseif action == 'ban' then
        if not Guard(src, 'admin.ban') then return end
        local duration = tonumber(value.duration) or 0 -- 0 = permanent
        local expires = duration > 0 and os.date('%Y-%m-%d %H:%M:%S', os.time() + duration * 3600) or nil
        MySQL.insert('INSERT INTO sanctions (license, player_name, type, reason, staff, expires_at) VALUES (?, ?, "ban", ?, ?, ?)', {
            targetLicense, targetName, tostring(value.reason or ''), staff:GetName(), expires,
        })
        DropPlayer(targetId, ('Banni par %s — %s'):format(staff:GetName(), tostring(value.reason or '')))
        AdminLog(staff:GetName(), src, 'Ban', targetName, targetLicense, ('%s (%s)'):format(value.reason or '', expires or 'permanent'))

    elseif action == 'warn' then
        if not Guard(src, 'admin.warn') then return end
        MySQL.insert('INSERT INTO sanctions (license, player_name, type, reason, staff) VALUES (?, ?, "warn", ?, ?)', {
            targetLicense, targetName, tostring(value.reason or ''), staff:GetName(),
        })
        TriggerClientEvent('aurora:client:notify', targetId, { title = 'Avertissement', text = tostring(value.reason or ''), type = 'warning', duration = 10000 })
        AdminLog(staff:GetName(), src, 'Warn', targetName, targetLicense, value.reason)

    elseif action == 'goto' then
        if not Guard(src, 'admin.goto') then return end
        TriggerClientEvent('aurora:admin:goto', src, targetId)

    elseif action == 'bring' then
        if not Guard(src, 'admin.bring') then return end
        TriggerClientEvent('aurora:admin:bring', src, targetId)

    elseif action == 'spectate' then
        if not Guard(src, 'admin.spectate') then return end
        TriggerClientEvent('aurora:admin:spectate', src, targetId)

    elseif action == 'heal' then
        if not Guard(src, 'admin.heal') then return end
        TriggerClientEvent('aurora:client:heal', targetId)
        TriggerClientEvent('aurora:ems:revived', targetId)
        AdminLog(staff:GetName(), src, 'Heal', targetName, targetLicense, '')

    elseif action == 'revive' then
        if not Guard(src, 'admin.heal') then return end
        TriggerClientEvent('aurora:ems:revived', targetId)
        AdminLog(staff:GetName(), src, 'Revive', targetName, targetLicense, '')

    elseif action == 'money' then
        if not Guard(src, 'admin.money') then return end
        local amount = math.floor(tonumber(value.amount) or 0)
        if amount == 0 or math.abs(amount) > 10000000 then return end
        local account = value.account == 'bank' and 'bank' or 'cash'
        if amount > 0 then
            target:AddMoney(account, amount, 'Admin ' .. staff:GetName())
        else
            target:RemoveMoney(account, -amount, 'Admin ' .. staff:GetName())
        end
        AdminLog(staff:GetName(), src, 'Money', targetName, targetLicense, ('%s %s (%s)'):format(amount > 0 and '+' or '', amount, account))

    elseif action == 'freeze' then
        if not Guard(src, 'admin.freeze') then return end
        TriggerClientEvent('aurora:admin:freeze', targetId, value and value.state or true)
        AdminLog(staff:GetName(), src, 'Freeze', targetName, targetLicense, tostring(value and value.state))

    elseif action == 'permissions' then
        if not Guard(src, 'admin.permissions') then return end
        local group = tostring(value.group or '')
        if not Config.Groups[group] then return end
        -- Mise à jour en BDD du premier groupe du joueur
        local licenseParts = { targetLicense:match('^license2:(.*)$') or targetLicense:match('^license:(.*)$') or targetLicense }
        MySQL.update.await('UPDATE players SET `groups` = ? WHERE license = ?', { group, targetLicense })
        -- Rechargement immédiat si en ligne : déconnexion/logic simple → on notifie
        if target then
            TriggerClientEvent('aurora:client:notify', targetId, { title = 'Permissions', text = ('Groupe mis à jour : %s (reconnecte-toi pour appliquer)'):format(Config.Groups[group].label), type = 'info', duration = 10000 })
        end
        AdminLog(staff:GetName(), src, 'Permissions', targetName, targetLicense, group)

    else
        exports['core-logs']:Log('illegal', {
            title = 'Action admin inconnue',
            description = ('ID %d → %s'):format(src, tostring(action)),
            color = 15105570,
        })
    end
end)

RegisterNetEvent('aurora:admin:sanctions', function(target)
    local src = source
    if not Guard(src, 'admin.warn') then return end
    local license = target
    if type(target) == 'number' then
        license = exports['core-framework']:GetIdentifier(target) or '—'
    end
    local rows = MySQL.query.await('SELECT type, reason, staff, expires_at, created_at FROM sanctions WHERE license = ? ORDER BY id DESC LIMIT 25', { license })
    TriggerClientEvent('aurora:admin:sanctionsData', src, rows or {})
end)

-- Unban (console ou staff)
RegisterCommand('unban', function(source, args)
    local license = args[1]
    if not license then return end
    if source ~= 0 and not Guard(source, 'admin.ban') then return end
    MySQL.update.await('DELETE FROM sanctions WHERE license = ? AND type = "ban"', { license })
    print(('AURORA : %s débanni.'):format(license))
end, false)

-- Bring : le serveur relais la position (le client ne choisit pas les coordonnées d'autrui)
RegisterNetEvent('aurora:admin:bringRequest', function(targetId)
    local src = source
    if not Guard(src, 'admin.bring') then return end
    targetId = tonumber(targetId)
    local coords = GetEntityCoords(GetPlayerPed(src))
    TriggerClientEvent('aurora:admin:doBring', targetId, { x = coords.x + 1.0, y = coords.y, z = coords.z })
    local staff = exports['core-framework']:GetPlayer(src)
    AdminLog(staff:GetName(), src, 'Bring', 'ID ' .. targetId, '—', '')
end)

RegisterNetEvent('aurora:admin:closeSpectateRelay', function()
    local src = source
    if not Guard(src, 'admin.spectate') then return end
    TriggerClientEvent('aurora:admin:closeSpectate', src)
end)
