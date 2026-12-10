-- ============================================================
-- AURORA Logs — Serveur
-- Toutes les autres ressources loggent via exports['core-logs']:Log(type, data)
-- ============================================================

local Queue = {}
local queueSize = 0

local function SendEmbed(webhook, payload)
    PerformHttpRequest(webhook, function(status)
        if status ~= 200 and status ~= 204 then
            print(('[core-logs] Webhook a répondu %s'):format(status))
        end
    end, 'POST', json.encode(payload), { ['Content-Type'] = 'application/json' })
end

-- Log public : appelé par toutes les ressources (serveur uniquement)
exports('Log', function(logType, data)
    data = data or {}
    local color = LogConfig.Colors[logType] or LogConfig.Colors.commands
    local embed = {
        title = data.title or 'Log',
        description = data.description or '',
        color = data.color or color,
        footer = { text = ('AURORA • %s'):format(os.date('%d/%m/%Y %H:%M:%S')) },
    }
    if data.player then
        embed.fields = embed.fields or {}
        embed.fields[#embed.fields + 1] = { name = 'Joueur', value = ('%s — ID %d\n`%s`'):format(data.player.name or '?', data.player.id or 0, data.player.license or '?'), inline = true }
    end
    if data.fields then
        embed.fields = embed.fields or {}
        for _, f in ipairs(data.fields) do
            embed.fields[#embed.fields + 1] = f
        end
    end
    local mention = LogConfig.MentionRoles[logType]
    local payload = {
        username = LogConfig.BotName,
        embeds = { embed },
        allowed_mentions = { parse = {} },
    }
    if mention then payload.content = mention end

    local webhook = LogConfig.Webhooks[logType]
    if webhook and not webhook:find('CHANGE_ME') then
        SendEmbed(webhook, payload)
    elseif LogConfig.LogEmpty then
        print(('[core-logs] [%s] %s — %s'):format(logType, embed.title, embed.description))
    end
    Queue[#Queue + 1] = { logType = logType, title = embed.title, description = embed.description }
    queueSize = queueSize + 1
end)

-- Persistance locale (fichier) : filet de sécurité si Discord est indisponible
CreateThread(function()
    while true do
        Wait(60000)
        if queueSize > 0 then
            local out = {}
            for _, e in ipairs(Queue) do
                out[#out + 1] = ('[%s] [%s] %s — %s'):format(os.date('%Y-%m-%d %H:%M:%S'), e.logType, e.title, e.description)
            end
            local path = ('../../logs/%s.log'):format(os.date('%Y-%m-%d'))
            local file = io.open(path, 'a')
            if file then
                file:write(table.concat(out, '\n') .. '\n')
                file:close()
            end
            Queue, queueSize = {}, 0
        end
    end
end)

-- Commande console pour tester
RegisterCommand('logtest', function(source)
    if source ~= 0 then return end
    exports['core-logs']:Log('critical', { title = 'Test', description = 'Webhook OK' })
end, true)
