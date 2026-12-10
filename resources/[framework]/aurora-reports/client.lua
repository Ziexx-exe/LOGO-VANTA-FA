-- ============================================================
-- AURORA Reports — Client
-- ============================================================

RegisterCommand('report', function(_, args)
    local reason = table.concat(args, ' ')
    if #reason < 3 then
        return exports['core-notifications']:Notify({ title = 'Report', text = 'Décris ton problème : /report <raison>', type = 'error' })
    end
    TriggerServerEvent('aurora:reports:create', reason)
end, false)

RegisterNetEvent('aurora:reports:new', function(report)
    exports['core-notifications']:Notify({
        title = ('Report #%d — %s'):format(report.id, report.reporter),
        text = report.reason,
        type = 'warning',
        duration = 8000,
    })
end)

RegisterNetEvent('aurora:reports:openPanel', function(reports)
    -- Affiché via notifications structurées (léger et sans NUI dédiée)
    for _, r in ipairs(reports) do
        exports['core-notifications']:Notify({
            title = ('Report #%d [%s]'):format(r.id, r.status),
            text = ('%s : %s'):format(r.reporter_name, r.reason),
            type = 'info',
            duration = 6000,
        })
    end
end)
