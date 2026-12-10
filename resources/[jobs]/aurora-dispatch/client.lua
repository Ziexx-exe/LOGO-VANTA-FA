-- ============================================================
-- AURORA Dispatch — Client
-- ============================================================

RegisterNetEvent('aurora:dispatch:alert', function(alert)
    exports['core-notifications']:Notify({
        title = 'DISPATCH — ' .. alert.title,
        text = alert.text,
        type = 'warning',
        duration = 9000,
    })
    if alert.coords then
        SetNewWaypoint(alert.coords.x, alert.coords.y)
    end
end)

RegisterCommand('112', function(_, args)
    TriggerServerEvent('aurora:dispatch:police', table.concat(args, ' '))
end, false)
