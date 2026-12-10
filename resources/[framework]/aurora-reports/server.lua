-- ============================================================
-- AURORA Reports — Serveur
-- ============================================================

RegisterNetEvent('aurora:reports:create', function(reason)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    reason = tostring(reason or ''):sub(1, 255)
    if not p or #reason < 3 then return end
    local id = MySQL.insert.await('INSERT INTO reports (reporter_license, reporter_name, reason) VALUES (?, ?, ?)', {
        p.license, p:GetName(), reason,
    })
    exports['core-logs']:Log('admin', {
        title = ('Nouveau report #%s'):format(id),
        description = ('%s [ID %d] : %s'):format(p:GetName(), src, reason),
        player = { name = p:GetName(), id = src, license = p.license },
    })
    -- Notifier le staff en ligne
    for _, target in ipairs(GetPlayers()) do
        local t = exports['core-framework']:GetPlayer(tonumber(target))
        if t and t:HasPermission('admin.warn') then
            TriggerClientEvent('aurora:reports:new', tonumber(target), { id = id, reporter = p:GetName(), reason = reason })
        end
    end
    TriggerClientEvent('aurora:client:notify', src, { title = 'Report', text = 'Ton report a été envoyé au staff.', type = 'success' })
end)

-- Claim / fermeture (staff uniquement, vérifié côté serveur)
RegisterNetEvent('aurora:reports:claim', function(reportId)
    local src = source
    if not exports['core-framework']:HasPermission(src, 'admin.warn') then return end
    reportId = tonumber(reportId)
    if not reportId then return end
    local staff = exports['core-framework']:GetPlayer(src)
    MySQL.update.await('UPDATE reports SET status = "claimed", staff = ? WHERE id = ? AND status = "open"', { staff:GetName(), reportId })
    exports['core-logs']:Log('admin', {
        title = 'Report claim',
        description = ('Report #%d pris en charge par %s'):format(reportId, staff:GetName()),
        player = { name = staff:GetName(), id = src, license = staff.license },
    })
end)

RegisterNetEvent('aurora:reports:close', function(reportId)
    local src = source
    if not exports['core-framework']:HasPermission(src, 'admin.warn') then return end
    reportId = tonumber(reportId)
    if not reportId then return end
    MySQL.update.await('UPDATE reports SET status = "closed" WHERE id = ?', { reportId })
end)

RegisterCommand('reports', function(source)
    if source == 0 or not exports['core-framework']:HasPermission(source, 'admin.warn') then return end
    local rows = MySQL.query.await('SELECT id, reporter_name, reason, status FROM reports WHERE status != "closed" ORDER BY id DESC LIMIT 15', {})
    TriggerClientEvent('aurora:reports:openPanel', source, rows)
end)
