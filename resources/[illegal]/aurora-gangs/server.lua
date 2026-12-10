-- ============================================================
-- AURORA Gangs — Serveur
-- ============================================================

RegisterNetEvent('aurora:gangs:info', function()
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local def = Config.Gangs[p.gang] or { label = 'Aucun' }
    TriggerClientEvent('aurora:client:notify', src, {
        title = 'Gang — ' .. def.label,
        text = ('Membre de rang %d'):format(p.gangGrade + 1),
        type = 'info',
    })
end)

RegisterNetEvent('aurora:gangs:setMember', function(targetId, gang, grade)
    local src = source
    local boss = exports['core-framework']:GetPlayer(src)
    if not boss or boss.gang == 'none' or boss.gangGrade < 2 then return end -- grade chef requis
    targetId = tonumber(targetId)
    if not targetId or not Config.Gangs[gang] or gang == 'none' then return end
    local target = exports['core-framework']:GetPlayer(targetId)
    if not target then return end
    grade = math.max(0, math.min(2, math.floor(tonumber(grade) or 0)))
    target.gang = gang
    target.gangGrade = grade
    MySQL.update('UPDATE characters SET gang = ?, gang_grade = ? WHERE id = ?', { gang, grade, target.characterId })
    target:Sync()
    exports['core-logs']:Log('illegal', {
        title = 'Gestion de gang',
        description = ('%s a recruté %s dans %s (grade %d)'):format(boss:GetName(), target:GetName(), gang, grade),
        color = 15105570,
        player = { name = boss:GetName(), id = src, license = boss.license },
    })
end)
