-- ============================================================
-- AURORA Téléphone — Client
-- ============================================================

local isOpen = false

function OpenPhone()
    if isOpen then return end
    isOpen = true
    TriggerServerEvent('aurora:phone:load')
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })
end
exports('Open', OpenPhone)

RegisterNetEvent('aurora:phone:open', function() OpenPhone() end)

RegisterNetEvent('aurora:phone:data', function(data)
    SendNUIMessage({ action = 'data', data = data })
end)

RegisterNetEvent('aurora:phone:newMessage', function(msg)
    exports['core-notifications']:Notify({
        title = 'Message — ' .. (msg.from or '?'),
        text = msg.message,
        type = 'info', duration = 5000, sound = true,
    })
end)

RegisterNUICallback('addContact', function(data, cb)
    TriggerServerEvent('aurora:phone:addContact', data)
    cb('ok')
end)

RegisterNUICallback('removeContact', function(data, cb)
    TriggerServerEvent('aurora:phone:removeContact', data.id)
    cb('ok')
end)

RegisterNUICallback('sendMessage', function(data, cb)
    TriggerServerEvent('aurora:phone:sendMessage', data)
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    isOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterKeyMapping('aurora_phone', 'Téléphone (F1)', 'keyboard', 'F1')
RegisterCommand('aurora_phone', function() OpenPhone() end)
