-- ============================================================
-- AURORA Map — Blips (créés une seule fois, zéro boucle)
-- ============================================================

CreateThread(function()
    local blips = {
        { coords = vector3(149.0, -1040.5, 29.4), sprite = 108, color = 38, label = 'Banque' },
        { coords = vector3(-1212.9, -330.9, 37.8), sprite = 108, color = 38, label = 'Banque Fleeca' },
        { coords = vector3(24.4, -1346.7, 29.5), sprite = 52, color = 2, label = 'Épicerie 24/7' },
        { coords = vector3(1728.8, 6415.3, 35.0), sprite = 52, color = 2, label = 'Épicerie 24/7' },
        { coords = vector3(215.8, -810.0, 30.7), sprite = 357, color = 26, label = 'Garage Legion' },
        { coords = vector3(-456.7, -604.4, 31.5), sprite = 357, color = 26, label = 'Garage Pillbox' },
        { coords = vector3(409.0, -1622.9, 29.3), sprite = 68, color = 17, label = 'Fourrière' },
        { coords = vector3(-56.8, -1096.6, 26.4), sprite = 326, color = 5, label = 'Concession' },
        { coords = vector3(298.6, -584.4, 43.3), sprite = 153, color = 1, label = 'Hôpital' },
        { coords = vector3(441.2, -982.1, 30.7), sprite = 60, color = 29, label = 'Mission Row PD' },
        { coords = vector3(-347.3, -133.4, 39.0), sprite = 446, color = 4, label = 'Mécanicien' },
    }
    for _, b in ipairs(blips) do
        local blip = AddBlipForCoord(b.coords.x, b.coords.y, b.coords.z)
        SetBlipSprite(blip, b.sprite)
        SetBlipColour(blip, b.color)
        SetBlipScale(blip, 0.75)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(b.label)
        EndTextCommandSetBlipName(blip)
    end
end)
