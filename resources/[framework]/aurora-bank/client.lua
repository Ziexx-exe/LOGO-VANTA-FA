-- ============================================================
-- AURORA Banque — Client
-- ============================================================

local isOpen = false

local function Open()
    if isOpen then return end
    TriggerServerEvent('aurora:bank:open')
end

RegisterNetEvent('aurora:bank:show', function(data)
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'show', data = data })
end)

RegisterNUICallback('deposit', function(data, cb)
    TriggerServerEvent('aurora:bank:deposit', tonumber(data.amount))
    cb('ok')
end)

RegisterNUICallback('withdraw', function(data, cb)
    TriggerServerEvent('aurora:bank:withdraw', tonumber(data.amount))
    cb('ok')
end)

RegisterNUICallback('payBill', function(data, cb)
    TriggerServerEvent('aurora:bank:payBill', tonumber(data.id))
    cb('ok')
end)

RegisterNUICallback('transfer', function(data, cb)
    local ok, value = exports['core-input']:Show({ title = 'Virement', subtitle = 'ID du personnage destinataire', placeholder = 'Ex : 3', type = 'number' })
    if ok and value then
        TriggerServerEvent('aurora:bank:transfer', tonumber(value), tonumber(data.amount))
    end
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    isOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

-- Zones de banque / ATM (config compacte)
local Zones = {
    { coords = vector3(149.0, -1040.5, 29.4), label = 'Banque Maze Bank', atm = false },
    { coords = vector3(-1212.9, -330.9, 37.8), label = 'Banque Fleeca', atm = false },
    { coords = vector3(295.8, -896.3, 29.2),  label = 'ATM Legion', atm = true },
}
exports('GetZones', function() return Zones end)

CreateThread(function()
    while true do
        local sleep = 900
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        for _, zone in ipairs(Zones) do
            if #(coords - zone.coords) < 25.0 then
                sleep = 0
                if #(coords - zone.coords) < 1.8 then
                    local text = zone.atm and '[E] Utiliser l\'ATM' or ('[E] %s'):format(zone.label)
                    exports['core-ui-text']:Show(text)
                    if IsControlJustReleased(0, 38) then Open() end
                end
                break
            end
        end
        Wait(sleep)
    end
end)

RegisterCommand('bank', function() Open() end)

RegisterNetEvent('aurora:bank:openClient', function()
    Open()
end)
