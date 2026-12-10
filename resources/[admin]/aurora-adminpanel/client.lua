-- ============================================================
-- AURORA Admin Panel — Client (F4)
-- Menu staff navigable aux flèches (AURORA Menu Engine)
-- + panel avancé à la souris pour les saisies détaillées
-- ============================================================

local panelRequested = false
local OpenStaffMenu
local HandleAction
local onlinePlayers = {}
local targetIndex = 0
local spectateCam = nil

RegisterKeyMapping('aurora_admin', 'Panel admin (F4)', 'keyboard', 'F4')

RegisterCommand('aurora_admin', function()
    if spectateCam then
        TriggerServerEvent('aurora:admin:closeSpectateRelay')
        return
    end
    if exports['core-menu']:IsOpen() then
        exports['core-menu']:Close()
        return
    end
    panelRequested = false
    TriggerServerEvent('aurora:admin:open')
end)

RegisterNetEvent('aurora:admin:data', function(data)
    onlinePlayers = data.players or {}
    if panelRequested then
        panelRequested = false
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'show', data = data })
        return
    end
    if #onlinePlayers == 0 then
        return exports['core-notifications']:Notify({ title = 'Staff', text = 'Aucun joueur en ligne.', type = 'warning' })
    end
    OpenStaffMenu()
end)

local function FindTarget()
    return onlinePlayers[targetIndex + 1]
end

OpenStaffMenu = function()
    local names = {}
    for _, p in ipairs(onlinePlayers) do
        names[#names + 1] = ('[%d] %s — %s'):format(p.id, p.name, p.job)
    end

    exports['core-menu']:Open({
        title = 'Staff',
        kicker = 'ADMINISTRATION',
        subtitle = #onlinePlayers .. ' joueur(s) en ligne',
        items = {
            { type = 'separator', label = 'Cible' },
            { id = 'target', label = 'Joueur ciblé', icon = '🎯', type = 'list', values = names, index = targetIndex, keepOpen = true, desc = 'Sélectionne le joueur avec ◀ ▶. Toutes les actions ci-dessous s\'appliquent à cette cible.' },
            { type = 'separator', label = 'Déplacement' },
            { id = 'goto',     label = 'Téléporter vers', icon = '➡️', desc = 'Te téléporte sur la position du joueur ciblé.' },
            { id = 'bring',    label = 'Ramener',         icon = '⬅️', desc = 'Ramène le joueur ciblé sur ta position.' },
            { id = 'spectate', label = 'Spectate',        icon = '👁️', desc = 'Observe le joueur en direct. F4 pour arrêter le spectate.' },
            { type = 'separator', label = 'Soin' },
            { id = 'heal',     label = 'Heal + Revive',   icon = '❤️', desc = 'Soigne entièrement et réanime le joueur ciblé.' },
            { id = 'freeze',   label = 'Freeze',          icon = '🧊', desc = 'Fige ou libère le joueur ciblé.' },
            { type = 'separator', label = 'Économie' },
            { id = 'money',    label = 'Donner / retirer de l\'argent', icon = '💰', desc = 'Saisis un montant (négatif pour retirer), puis choisis cash ou banque.' },
            { type = 'separator', label = 'Sanctions' },
            { id = 'warn',      label = 'Warn',       icon = '⚠️', desc = 'Avertit le joueur (enregistré dans son historique).' },
            { id = 'kick',      label = 'Kick',       icon = '🚪', danger = true, desc = 'Expulse le joueur du serveur après saisie d\'une raison.' },
            { id = 'ban',       label = 'Ban',        icon = '⛔', danger = true, desc = 'Bannit le joueur : durée puis raison demandées.' },
            { id = 'sanctions', label = 'Historique', icon = '📋', desc = 'Affiche l\'historique des sanctions du joueur ciblé.' },
            { type = 'separator', label = 'Divers' },
            { id = 'panel',    label = 'Panel avancé (souris)', icon = '🖥️', desc = 'Ouvre le panel complet à la souris : argent, permissions, détails du joueur.' },
        },
        onChange = function(item, _, index)
            if item.id == 'target' then targetIndex = index or 0 end
        end,
        onSelect = function(item)
            local target = FindTarget()
            HandleAction(item.id, target)
        end,
    })
end

HandleAction = function(action, target)
    if action == 'panel' then
        panelRequested = true
        TriggerServerEvent('aurora:admin:open')
        return
    end
    if action == 'target' then return end
    if not target then
        return exports['core-notifications']:Notify({ title = 'Staff', text = 'Sélectionne d\'abord un joueur.', type = 'warning' })
    end

    if action == 'goto' or action == 'bring' or action == 'spectate' or action == 'heal' or action == 'freeze' then
        TriggerServerEvent('aurora:admin:action', action, target.id, {})
        return
    end

    if action == 'money' then
        local ok, value = exports['core-input']:Show({ title = 'Montant (négatif pour retirer)', placeholder = 'Ex : 5000 ou -2000', type = 'number' })
        if not ok or not value then return end
        local amount = tonumber(value) or 0
        if amount == 0 then
            return exports['core-notifications']:Notify({ title = 'Erreur', text = 'Montant invalide.', type = 'error' })
        end
        CreateThread(function()
            local chosen = nil
            exports['core-menu']:Open({
                title = 'Compte',
                kicker = 'ADMINISTRATION',
                subtitle = 'Montant : ' .. amount,
                items = {
                    { id = 'cash', label = 'Cash',      icon = '💵', desc = 'Applique le montant sur l\'argent liquide du joueur.' },
                    { id = 'bank', label = 'Banque',    icon = '🏦', desc = 'Applique le montant sur le compte bancaire du joueur.' },
                },
                onSelect = function(item)
                    chosen = item.id
                end,
            })
            while chosen == nil and exports['core-menu']:IsOpen() do Wait(50) end
            if chosen then
                TriggerServerEvent('aurora:admin:action', 'money', target.id, { amount = amount, account = chosen })
            end
        end)
        return
    end

    if action == 'warn' or action == 'kick' or action == 'ban' then
        CreateThread(function()
            local duration = 24
            if action == 'ban' then
                local okDur, valDur = exports['core-input']:Show({ title = 'Durée du ban (heures)', placeholder = '24 (0 = permanent)', type = 'number' })
                if not okDur then return end
                duration = tonumber(valDur) or 24
            end
            local okReason, reason = exports['core-input']:Show({ title = 'Raison', placeholder = 'Motif de la sanction' })
            if not okReason or not reason or #reason < 2 then
                return exports['core-notifications']:Notify({ title = 'Erreur', text = 'Raison trop courte.', type = 'error' })
            end
            TriggerServerEvent('aurora:admin:action', action, target.id, { reason = reason, duration = duration })
        end)
        return
    end

    if action == 'sanctions' then
        TriggerServerEvent('aurora:admin:sanctions', target.id)
        return
    end
end

RegisterNetEvent('aurora:admin:sanctionsData', function(rows)
    if not rows or #rows == 0 then
        return exports['core-notifications']:Notify({ title = 'Sanctions', text = 'Aucune sanction enregistrée.', type = 'info' })
    end
    local lines = {}
    for i, s in ipairs(rows) do
        if i <= 5 then
            lines[#lines + 1] = ('%s : %s (%s)'):format(s.type, s.reason or '?', s.staff or '?')
        end
    end
    exports['core-notifications']:Notify({
        title = 'Sanctions (' .. #rows .. ')',
        text = table.concat(lines, '  |  '),
        type = 'info',
        duration = 12000,
    })
end)

RegisterNUICallback('action', function(data, cb)
    TriggerServerEvent('aurora:admin:action', data.action, tonumber(data.target), data.value)
    cb('ok')
end)

RegisterNUICallback('sanctions', function(data, cb)
    TriggerServerEvent('aurora:admin:sanctions', data.license)
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeSpectate' })
    cb('ok')
end)

-- Téléportations
RegisterNetEvent('aurora:admin:goto', function(targetId)
    local targetPed = GetPlayerPed(GetPlayerFromServerId(targetId))
    local coords = GetEntityCoords(targetPed)
    SetEntityCoords(PlayerPedId(), coords.x + 1.0, coords.y, coords.z, false, false, false)
end)

RegisterNetEvent('aurora:admin:bring', function(targetId)
    TriggerServerEvent('aurora:admin:bringRequest', targetId)
end)

RegisterNetEvent('aurora:admin:doBring', function(coords)
    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z, false, false, false)
end)

-- Spectate
RegisterNetEvent('aurora:admin:spectate', function(targetId)
    local player = GetPlayerFromServerId(targetId)
    local targetPed = GetPlayerPed(player)
    DoScreenFadeOut(300)
    Wait(350)
    local coords = GetEntityCoords(targetPed)
    spectateCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamCoord(spectateCam, coords.x, coords.y, coords.z + 1.5)
    SetCamRot(spectateCam, -20.0, 0.0, GetEntityHeading(targetPed), 2)
    SetCamActive(spectateCam, true)
    RenderScriptCams(true, false, 0, true, true)
    SpectatePlayer(player, true)
    SetNuiFocus(false, false)
    DoScreenFadeIn(300)
    exports['core-notifications']:Notify({ title = 'Spectate', text = 'Spectate actif — F4 pour arrêter.', type = 'info' })
end)

RegisterNetEvent('aurora:admin:closeSpectate', function()
    if spectateCam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(spectateCam, false)
        spectateCam = nil
        SpectatePlayer(PlayerId(), false)
        exports['core-notifications']:Notify({ title = 'Spectate', text = 'Spectate terminé.', type = 'info' })
    end
end)

-- Freeze
RegisterNetEvent('aurora:admin:freeze', function(state)
    FreezeEntityPosition(PlayerPedId(), state)
    exports['core-notifications']:Notify({ title = 'Admin', text = state and 'Vous êtes figé.' or 'Vous êtes libéré.', type = 'info' })
end)
