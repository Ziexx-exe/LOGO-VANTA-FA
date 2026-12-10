-- ============================================================
-- AURORA HUD — Client (optimisé : 1 tick/s hors véhicule)
-- ============================================================

local hudVisible = true

RegisterNetEvent('aurora:client:playerDataLoaded', function(data)
    SendNUIMessage({ action = 'money', data = { cash = data.cash, bank = data.bank } })
    SendNUIMessage({ action = 'identity', data = { name = data.name, job = data.job.label } })
end)

RegisterNetEvent('aurora:client:playerDataUpdated', function(_, data)
    SendNUIMessage({ action = 'money', data = { cash = data.cash, bank = data.bank } })
end)

RegisterCommand('hud', function()
    hudVisible = not hudVisible
    SendNUIMessage({ action = 'toggle', data = { visible = hudVisible } })
end, false)

-- Santé / armure : mise à jour 1×/s
CreateThread(function()
    while true do
        Wait(1000)
        local ped = PlayerPedId()
        SendNUIMessage({
            action = 'vitals',
            data = {
                health = math.max(0, (GetEntityHealth(ped) - 100)) / 100,
                armor = GetPedArmour(ped) / 100,
                stamina = 1.0 - GetPlayerSprintStaminaRemaining(PlayerId()) / 100,
            },
        })
    end
end)
