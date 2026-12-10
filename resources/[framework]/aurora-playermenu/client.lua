-- ============================================================
-- AURORA Player Menu — Client (F5)
-- Menu navigable aux flèches (AURORA Menu Engine)
-- ============================================================

RegisterKeyMapping('aurora_playermenu', 'Menu joueur (F5)', 'keyboard', 'F5')

local GiveMoneyNearby
local OpenReport
local currentEmote = nil

local EMOTES = {
    { value = 'saluer',  label = 'Saluer',    anim = { dict = 'mp_ped_interaction', name = 'handshake_guy_a' } },
    { value = 'fumer',   label = 'Fumer',     anim = { dict = 'amb@world_human_smoking@male@male_a@base', name = 'base' } },
    { value = 'boire',   label = 'Boire',     anim = { dict = 'amb@world_human_drinking@coffee@male@base', name = 'base' } },
    { value = 'telephoner', label = 'Téléphoner', anim = { dict = 'cellphone@', name = 'cellphone_text_read_base' } },
    { value = 'penche',  label = 'Être penché', anim = { dict = 'amb@world_human_leaning@male@wall@back@base', name = 'base' } },
    { value = 'musique', label = 'Danser',    anim = { dict = 'anim@amb@nightclub@dancers@crowddance_groups@hi_intensity', name = 'hi_dance_facedj_17' } },
}

RegisterCommand('aurora_playermenu', function()
    if exports['core-menu']:IsOpen() then return end
    local data = exports['core-framework']:GetPlayerData()
    if not data then return end

    local emoteValues, emoteIndex = {}, 0
    for i, e in ipairs(EMOTES) do
        emoteValues[#emoteValues + 1] = e.label
        if e.value == currentEmote then emoteIndex = i - 1 end
    end

    exports['core-menu']:Open({
        title = 'Menu Joueur',
        kicker = 'AURORA',
        subtitle = data.name .. ' — ' .. data.job.label,
        items = {
            { id = 'identity',  label = 'Carte d\'identité',   icon = '🪪', desc = 'Présente ton identité aux joueurs proches : nom, date de naissance et métier.' },
            { id = 'inventory', label = 'Inventaire',          icon = '🎒', desc = 'Ouvre ton inventaire : objets, armes et équipement.', },
            { id = 'bank',      label = 'Banque',              icon = '🏦', desc = 'Consulte ton compte : solde, virements et factures en attente.' },
            { id = 'phone',     label = 'Téléphone',           icon = '📱', desc = 'Messagerie, contacts, appels et services.' },
            { id = 'giveMoney', label = 'Donner de l\'argent', icon = '💵', desc = 'Transfère du cash au joueur le plus proche (3 m maximum).' },
            { id = 'report',    label = 'Faire un report',     icon = '🛡️', desc = 'Envoie un message au staff. Utilise-le uniquement en cas de problème sérieux.' },
            { type = 'separator', label = 'Animations' },
            { id = 'emote',     label = 'Jouer une animation', icon = '🎬', type = 'list', values = emoteValues, index = emoteIndex, keepOpen = true, desc = 'Choisis une animation avec ◀ ▶ puis valide avec Entrée.' },
            { id = 'stopAnim',  label = 'Annuler l\'animation', icon = '✖', danger = true, desc = 'Stoppe immédiatement l\'animation en cours.' },
        },
        onSelect = function(item, value)
            if item.id == 'identity' then
                ExecuteCommand('id')
            elseif item.id == 'inventory' then
                TriggerEvent('aurora:inventory:openClient')
            elseif item.id == 'bank' then
                TriggerEvent('aurora:bank:openClient')
            elseif item.id == 'phone' then
                TriggerEvent('aurora:phone:open')
            elseif item.id == 'giveMoney' then
                GiveMoneyNearby()
            elseif item.id == 'report' then
                OpenReport()
            elseif item.id == 'emote' then
                for _, e in ipairs(EMOTES) do
                    if e.label == value then
                        currentEmote = e.value
                        ClearPedTasks(PlayerPedId())
                        RequestAnimDict(e.anim.dict)
                        local timeout = GetGameTimer() + 3000
                        while not HasAnimDictLoaded(e.anim.dict) and GetGameTimer() < timeout do Wait(10) end
                        if HasAnimDictLoaded(e.anim.dict) then
                            TaskPlayAnim(PlayerPedId(), e.anim.dict, e.anim.name, 8.0, -8.0, -1, 49, 0, false, false, false)
                        end
                        break
                    end
                end
            elseif item.id == 'stopAnim' then
                currentEmote = nil
                ClearPedTasks(PlayerPedId())
                StopAnimTask(PlayerPedId(), '', '', 1.0)
            end
        end,
    })
end)

GiveMoneyNearby = function()
    local closest = GetClosestPlayer()
    if closest == -1 or #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(GetPlayerPed(closest))) > 3.0 then
        return exports['core-notifications']:Notify({ title = 'Erreur', text = 'Aucun joueur à proximité.', type = 'error' })
    end
    local ok, value = exports['core-input']:Show({ title = 'Donner de l\'argent', placeholder = 'Montant', type = 'number' })
    if ok and value then
        TriggerServerEvent('aurora:server:transferToPlayer', GetPlayerServerId(closest), tonumber(value) or 0)
    end
end

OpenReport = function()
    local ok, value = exports['core-input']:Show({ title = 'Report', placeholder = 'Décris ton problème' })
    if ok and value and #value > 2 then
        TriggerServerEvent('aurora:reports:create', value)
    end
end

RegisterNetEvent('aurora:playermenu:giveMoney', GiveMoneyNearby)
RegisterNetEvent('aurora:playermenu:report', OpenReport)
