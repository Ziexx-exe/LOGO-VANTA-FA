-- ============================================================
-- AURORA Player Menu — Client (F5)
-- Réutilise le menu contextuel pour une identité visuelle unique
-- ============================================================

RegisterKeyMapping('aurora_playermenu', 'Menu joueur (F5)', 'keyboard', 'F5')

RegisterCommand('aurora_playermenu', function()
    local data = exports['core-framework']:GetPlayerData()
    if not data then return end
    exports['core-contextmenu']:Open({
        { label = data.name .. ' — ' .. data.job.label, type = 'header' },
        { label = 'Inventaire', icon = 'trunk', event = 'aurora:inventory:openClient' },
        { label = 'Banque', icon = 'cash', event = 'aurora:bank:openClient' },
        { label = 'Téléphone', icon = 'info', event = 'aurora:phone:open' },
        { label = 'Donner de l\'argent (proche)', icon = 'cash', event = 'aurora:playermenu:giveMoney' },
        { label = 'Faire un report', icon = 'search', event = 'aurora:playermenu:report' },
        { label = 'Annuler animation', icon = 'info', event = 'aurora:emotes:play', data = { name = 'c' } },
    })
end)

RegisterNetEvent('aurora:playermenu:giveMoney', function()
    local closest = GetClosestPlayer()
    if closest == -1 or #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(GetPlayerPed(closest))) > 3.0 then
        return exports['core-notifications']:Notify({ title = 'Erreur', text = 'Aucun joueur à proximité.', type = 'error' })
    end
    local ok, value = exports['core-input']:Show({ title = 'Donner de l\'argent', placeholder = 'Montant', type = 'number' })
    if ok and value then
        TriggerServerEvent('aurora:server:transferToPlayer', GetPlayerServerId(closest), tonumber(value) or 0)
    end
end)

RegisterNetEvent('aurora:playermenu:report', function()
    local ok, value = exports['core-input']:Show({ title = 'Report', placeholder = 'Décris ton problème' })
    if ok and value and #value > 2 then
        TriggerServerEvent('aurora:reports:create', value)
    end
end)
