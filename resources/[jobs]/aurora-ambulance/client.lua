-- ============================================================
-- AURORA Ambulance — Client
-- La réanimation serveur est dans aurora-death (permission ems.revive)
-- ============================================================

local Hospitals = {
    { coords = vector3(307.2, -600.3, 43.3), label = 'Hôpital Central' },
}

RegisterCommand('ems', function()
    local data = exports['core-framework']:GetPlayerData()
    if not data or data.job.name ~= 'ambulance' then return end
    exports['core-notifications']:Notify({
        title = 'EMS — ' .. data.job.gradeLabel,
        text = 'Commande : /revive (joueur à proximité) —permission vérifiée côté serveur.',
        type = 'info', duration = 8000,
    })
end, false)

-- Provider contextuel : soigner un joueur (bandage métier, gratuit)
exports['core-contextmenu']:RegisterProvider(function(target)
    local data = exports['core-framework']:GetPlayerData()
    if not data or data.job.name ~= 'ambulance' then return nil end
    if target.type ~= 'player' then return nil end
    return {
        { label = 'EMS', type = 'header' },
        { label = 'Soigner (petit soin)', icon = 'info', event = 'aurora:ems:healPlayer', data = { target = target.id } },
    }
end)

RegisterNetEvent('aurora:ems:healPlayer', function(data)
    TriggerServerEvent('aurora:ems:healRequest', data.target)
end)
