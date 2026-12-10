-- ============================================================
-- AURORA Chat — Client
-- ============================================================

local open = false

RegisterNetEvent('aurora:chat:message', function(msg)
    SendNUIMessage({ action = 'message', data = msg })
end)

RegisterNUICallback('send', function(data, cb)
    open = false
    SetNuiFocus(false, false)
    local text = tostring(data.text or '')
    local kind = 'global'
    if text:sub(1, 4) == '/me ' then kind, text = 'me', text:sub(5)
    elseif text:sub(1, 4) == '/do ' then kind, text = 'do', text:sub(5)
    elseif text:sub(1, 5) == '/ooc ' then kind, text = 'ooc', text:sub(6)
    elseif text:sub(1, 4) == '/sp ' then
        TriggerServerEvent('aurora:reports:create', text:sub(5))
        cb('ok')
        return
    end
    TriggerServerEvent('aurora:chat:send', { kind = kind, text = text })
    cb('ok')
end)

RegisterNUICallback('focusRelease', function(_, cb)
    open = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterKeyMapping('aurora_chat_open', 'Ouvrir le chat', 'keyboard', 'T')

RegisterCommand('aurora_chat_open', function()
    if open then return end
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })
end)

RegisterCommand('ooc', function(_, args)
    TriggerServerEvent('aurora:chat:send', { kind = 'ooc', text = table.concat(args, ' ') })
end)
RegisterCommand('me', function(_, args)
    TriggerServerEvent('aurora:chat:send', { kind = 'me', text = table.concat(args, ' ') })
end)
RegisterCommand('do', function(_, args)
    TriggerServerEvent('aurora:chat:send', { kind = 'do', text = table.concat(args, ' ') })
end)
RegisterCommand('sp', function(_, args)
    TriggerServerEvent('aurora:reports:create', table.concat(args, ' '))
end)
