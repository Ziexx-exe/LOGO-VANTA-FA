-- ============================================================
-- AURORA Multicharactère — Client
-- ============================================================

local sessionStarted = false

RegisterNetEvent('aurora:chars:receive', function(data)
    if sessionStarted then return end
    SendNUIMessage({ action = 'show', data = data })
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(false)
    DoScreenFadeOut(0)
end)

RegisterNUICallback('select', function(data, cb)
    sessionStarted = true
    SetNuiFocus(false, false)
    TriggerServerEvent('aurora:chars:select', tonumber(data.id))
    cb('ok')
end)

RegisterNUICallback('create', function(data, cb)
    TriggerServerEvent('aurora:chars:create', data)
    cb('ok')
end)

RegisterNUICallback('delete', function(data, cb)
    TriggerServerEvent('aurora:chars:delete', tonumber(data.id))
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

-- Requête initiale des personnages dès l'activation du joueur
CreateThread(function()
    while not NetworkIsPlayerActive(PlayerId()) do Wait(100) end
    Wait(1000)
    TriggerServerEvent('aurora:chars:request')
end)
