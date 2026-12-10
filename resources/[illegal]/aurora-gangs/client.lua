-- ============================================================
-- AURORA Gangs — Client
-- ============================================================

RegisterCommand('gang', function()
    TriggerServerEvent('aurora:gangs:info')
end, false)
