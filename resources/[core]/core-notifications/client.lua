-- ============================================================
-- AURORA Notifications — Client
-- ============================================================

local function Notify(options)
    options = options or {}
    SendNUIMessage({
        action = 'notify',
        data = {
            title = options.title or 'Information',
            text = options.text or '',
            type = options.type or 'info',
            duration = options.duration or 4000,
            sound = options.sound ~= false,
        },
    })
end
exports('Notify', Notify)

RegisterNetEvent('aurora:client:notify', function(data)
    Notify(data)
end)

RegisterNetEvent('aurora:client:notifySuccess', function(text, title)
    Notify({ title = title or 'Succès', text = text, type = 'success' })
end)

RegisterNetEvent('aurora:client:notifyError', function(text, title)
    Notify({ title = title or 'Erreur', text = text, type = 'error' })
end)

RegisterNUICallback('sound', function(data, cb)
    if type(data.sound) == 'string' and #data.sound < 64 then
        PlaySoundFrontend(-1, data.sound, 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
    cb('ok')
end)
