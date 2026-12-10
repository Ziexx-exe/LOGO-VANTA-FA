-- ============================================================
-- AURORA Police — Serveur
-- Recrutement / grades réservés aux responsables (police.boss)
-- ============================================================

RegisterNetEvent('aurora:police:setGrade', function(targetId, grade)
    local src = source
    local boss = exports['core-framework']:GetPlayer(src)
    if not boss or not boss:HasJobPermission('police.boss') then return end
    targetId = tonumber(targetId)
    grade = math.floor(tonumber(grade) or 0)
    local target = exports['core-framework']:GetPlayer(targetId)
    if not target or target.job ~= 'police' then return end
    if grade < 0 or grade > 4 then return end
    if exports['core-framework']:SetJob(targetId, 'police', grade) then
        exports['core-logs']:Log('jobs', {
            title = 'Grade police modifié',
            description = ('%s a promu %s au grade %d'):format(boss:GetName(), target:GetName(), grade),
            player = { name = boss:GetName(), id = src, license = boss.license },
        })
    end
end)

RegisterCommand('policecount', function(source)
    local count = exports['core-framework']:CountJobPlayers('police')
    if source == 0 then print(('Police en ligne : %d'):format(count)) end
end, false)
