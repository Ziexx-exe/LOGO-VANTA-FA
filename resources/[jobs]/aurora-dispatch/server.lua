-- ============================================================
-- AURORA Dispatch — Serveur
-- Envoie les alertes aux services compétents
-- ============================================================

local function NotifyJob(job, title, text, coords)
    for _, id in ipairs(GetPlayers()) do
        local p = exports['core-framework']:GetPlayer(tonumber(id))
        if p and p.job == job then
            TriggerClientEvent('aurora:dispatch:alert', tonumber(id), { title = title, text = text, coords = coords })
        end
    end
    exports['core-logs']:Log('jobs', {
        title = 'Dispatch — ' .. title,
        description = text,
    })
end

exports('Dispatch', NotifyJob)

-- Alertes automatiques
AddEventHandler('baseevents:onPlayerDied', function()
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    NotifyJob('ambulance', 'Appel d\'urgence', ('%s est inconscient — position transmise.'):format(p:GetName()), { x = coords.x, y = coords.y, z = coords.z })
end)

RegisterNetEvent('aurora:dispatch:police', function(reason)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local coords = GetEntityCoords(GetPlayerPed(src))
    NotifyJob('police', 'Appel police', ('%s : %s'):format(p:GetName(), tostring(reason or ''):sub(1, 120)), { x = coords.x, y = coords.y, z = coords.z })
    TriggerClientEvent('aurora:client:notify', src, { title = 'Dispatch', text = 'Police alertée.', type = 'success' })
end)
