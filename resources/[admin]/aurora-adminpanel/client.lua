-- ============================================================
-- AURORA Admin Panel — Client
-- ============================================================

local isOpen = false

RegisterKeyMapping('aurora_admin', 'Panel admin (F4)', 'keyboard', 'F4')

RegisterCommand('aurora_admin', function()
    if isOpen then return end
    TriggerServerEvent('aurora:admin:open')
end)

RegisterNetEvent('aurora:admin:data', function(data)
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'show', data = data })
end)

RegisterNetEvent('aurora:admin:sanctionsData', function(rows)
    SendNUIMessage({ action = 'sanctions', data = rows })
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
    isOpen = false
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
local spectateCam = nil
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
    exports['core-notifications']:Notify({ title = 'Spectate', text = 'Spectate actif — F4 pour fermer.', type = 'info' })
end)

RegisterNetEvent('aurora:admin:closeSpectate', function()
    if spectateCam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(spectateCam, false)
        spectateCam = nil
        SpectatePlayer(PlayerId(), false)
    end
end)

-- Freeze
local frozen = false
RegisterNetEvent('aurora:admin:freeze', function(state)
    frozen = state
    FreezeEntityPosition(PlayerPedId(), state)
    exports['core-notifications']:Notify({ title = 'Admin', text = state and 'Vous êtes figé.' or 'Vous êtes libéré.', type = 'info' })
end)
