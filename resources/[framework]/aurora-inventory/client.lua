-- ============================================================
-- AURORA Inventaire — Client
-- ============================================================

local isOpen = false

function OpenInventory()
    if isOpen then return end
    TriggerServerEvent('aurora:inventory:open')
end
exports('Open', OpenInventory)

RegisterNetEvent('aurora:inventory:show', function(data)
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'show', data = data })
end)

RegisterNetEvent('aurora:inventory:refresh', function(items)
    if isOpen then
        SendNUIMessage({ action = 'update', data = { items = items } })
    end
end)

RegisterNUICallback('use', function(data, cb)
    if data.item then TriggerServerEvent('aurora:inventory:use', data.item) end
    cb('ok')
end)

RegisterNUICallback('move', function(data, cb)
    TriggerServerEvent('aurora:inventory:move', { item = data.item, amount = tonumber(data.amount) or 1, direction = data.direction })
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    isOpen = false
    SetNuiFocus(false, false)
    TriggerServerEvent('aurora:inventory:close')
    cb('ok')
end)

RegisterCommand('inv', function() OpenInventory() end)
RegisterKeyMapping('inv', 'Ouvrir l\'inventaire', 'keyboard', 'TAB')

CreateThread(function()
    while true do
        if isOpen then
            Wait(0)
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            if IsControlJustPressed(0, 200) then -- ESC
                isOpen = false
                SetNuiFocus(false, false)
                SendNUIMessage({ action = 'close' })
                TriggerServerEvent('aurora:inventory:close')
            end
        else
            Wait(300)
        end
    end
end)

exports('IsOpen', function() return isOpen end)

RegisterNetEvent('aurora:inventory:openClient', function()
    OpenInventory()
end)
