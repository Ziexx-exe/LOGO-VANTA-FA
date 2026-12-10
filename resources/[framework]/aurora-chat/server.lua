-- ============================================================
-- AURORA Chat — Serveur
-- Canal global + commandes RP (/me /do /ooc) — tout est filtré et loggé
-- ============================================================

local Sanitize = function(text)
    text = tostring(text or ''):gsub('<', '&lt;'):gsub('>', '&gt;')
    return text:sub(1, 160)
end

local function SendToAll(kind, author, text, color)
    TriggerClientEvent('aurora:chat:message', -1, { kind = kind, author = author, text = text, color = color })
end

RegisterNetEvent('aurora:chat:send', function(data)
    local src = source
    local p = exports['core-framework']:GetPlayer(src)
    if not p then return end
    local kind = tostring(data.kind or 'global')
    local text = Sanitize(data.text)
    if #text == 0 then return end

    if kind == 'me' then
        SendToAll('me', ('%s [ID %d]'):format(p:GetName(), src), ('* %s %s'):format(p:GetName(), text), '#a78bfa')
        exports['core-logs']:Log('commands', { title = '/me', description = ('%s : %s'):format(p:GetName(), text) })
    elseif kind == 'do' then
        SendToAll('do', ('%s [ID %d]'):format(p:GetName(), src), ('* %s'):format(text), '#f0abfc')
        exports['core-logs']:Log('commands', { title = '/do', description = ('%s : %s'):format(p:GetName(), text) })
    elseif kind == 'ooc' then
        SendToAll('ooc', ('%s [ID %d]'):format(GetPlayerName(src) or '?', src), text, '#94a3b8')
        exports['core-logs']:Log('commands', { title = '/ooc', description = ('%s : %s'):format(GetPlayerName(src), text) })
    else
        SendToAll('global', ('%s [ID %d]'):format(p:GetName(), src), text, '#e2e8f0')
    end
end)

RegisterNetEvent('aurora:chat:command', function(cmd, args)
    local src = source
    if type(cmd) ~= 'string' or #cmd > 20 then return end
    exports['core-logs']:Log('commands', {
        title = 'Commande chat',
        description = ('/%s %s par ID %d'):format(cmd, tostring(args or ''), src),
        player = { name = GetPlayerName(src) or '?', id = src, license = exports['core-framework']:GetIdentifier(src) },
    })
end)
