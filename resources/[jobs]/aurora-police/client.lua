-- ============================================================
-- AURORA Police — Client
-- Uniforme, armurerie, interactions via menu contextuel
-- ============================================================

local Stations = {
    { coords = vector3(441.2, -982.1, 30.7), label = 'Mission Row PD' },
}

local Uniforms = {
    m = { tshirt_1 = 55, tshirt_2 = 0, torso_1 = 55, torso_2 = 0, decals_1 = 0, decals_2 = 0, arms = 41, pants_1 = 25, pants_2 = 0, shoes_1 = 25, shoes_2 = 0 },
    f = { tshirt_1 = 48, tshirt_2 = 0, torso_1 = 48, torso_2 = 0, decals_1 = 0, decals_2 = 0, arms = 44, pants_1 = 34, pants_2 = 0, shoes_1 = 27, shoes_2 = 0 },
}

RegisterCommand('police', function()
    local data = exports['core-framework']:GetPlayerData()
    if not data or data.job.name ~= 'police' then return end
    exports['core-notifications']:Notify({
        title = 'Police — ' .. data.job.gradeLabel,
        text = 'Actions : fouille/menottes via ALT+clic droit — /policecount — grade via le commandant.',
        type = 'info', duration = 8000,
    })
end, false)

-- Tenue via le menu contextuel (provider métier)
exports['core-contextmenu']:RegisterProvider(function(target)
    local data = exports['core-framework']:GetPlayerData()
    if not data or data.job.name ~= 'police' then return nil end
    return {
        { label = 'Police', type = 'header' },
        { label = 'Prendre la tenue', icon = 'cuff', event = 'aurora:police:uniform', data = { on = true } },
        { label = 'Tenue civile', icon = 'cuff', event = 'aurora:police:uniform', data = { on = false } },
    }
end)

RegisterNetEvent('aurora:police:uniform', function(data)
    local ped = PlayerPedId()
    if data.on then
        local skin = exports['core-framework']:GetPlayerData().sex == 'f' and Uniforms.f or Uniforms.m
        SetPedComponentVariation(ped, 8, skin.tshirt_1, skin.tshirt_2, 2)
        SetPedComponentVariation(ped, 11, skin.torso_1, skin.torso_2, 2)
        SetPedComponentVariation(ped, 3, skin.arms, 0, 2)
        SetPedComponentVariation(ped, 4, skin.pants_1, skin.pants_2, 2)
        SetPedComponentVariation(ped, 6, skin.shoes_1, skin.shoes_2, 2)
        exports['core-notifications']:Notify({ title = 'Police', text = 'Tenue enfilée.', type = 'success' })
    else
        ClearPedDecorations(ped)
        exports['core-notifications']:Notify({ title = 'Police', text = 'Tenue civile.', type = 'info' })
    end
end)
