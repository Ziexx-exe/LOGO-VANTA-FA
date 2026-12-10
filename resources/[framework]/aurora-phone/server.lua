-- ============================================================
-- AURORA Téléphone — Serveur
-- ============================================================

local function GetPlayer(src) return exports['core-framework']:GetPlayer(src) end

local function SendPhoneData(src)
    local p = GetPlayer(src)
    if not p then return end
    TriggerClientEvent('aurora:phone:data', src, {
        number = p.phoneNumber,
        contacts = MySQL.query.await('SELECT id, name, number FROM phone_contacts WHERE character_id = ?', { p.characterId }),
        messages = MySQL.query.await([[
            SELECT m.id, m.from_number, m.to_number, m.message, m.created_at,
                   CASE WHEN m.from_number = ? THEN 'out' ELSE 'in' END AS direction
            FROM phone_messages m
            WHERE m.from_number = ? OR m.to_number = ?
            ORDER BY m.id DESC LIMIT 50
        ]], { p.phoneNumber, p.phoneNumber, p.phoneNumber }),
    })
end

RegisterNetEvent('aurora:phone:load', function()
    SendPhoneData(source)
end)

RegisterNetEvent('aurora:phone:addContact', function(data)
    local src = source
    local p = GetPlayer(src)
    if not p or type(data) ~= 'table' then return end
    local name = tostring(data.name or ''):sub(1, 64)
    local number = tostring(data.number or ''):gsub('%D', ''):sub(1, 12)
    if #name < 1 or #number < 4 then return end
    MySQL.insert('INSERT INTO phone_contacts (character_id, name, number) VALUES (?, ?, ?)', { p.characterId, name, number })
    SendPhoneData(src)
end)

RegisterNetEvent('aurora:phone:removeContact', function(contactId)
    local src = source
    local p = GetPlayer(src)
    contactId = tonumber(contactId)
    if not p or not contactId then return end
    MySQL.update.await('DELETE FROM phone_contacts WHERE id = ? AND character_id = ?', { contactId, p.characterId })
    SendPhoneData(src)
end)

RegisterNetEvent('aurora:phone:sendMessage', function(data)
    local src = source
    local p = GetPlayer(src)
    if not p or type(data) ~= 'table' then return end
    local to = tostring(data.to or ''):gsub('%D', ''):sub(1, 12)
    local message = tostring(data.message or ''):sub(1, 512)
    if #to < 4 or #message == 0 then return end
    MySQL.insert('INSERT INTO phone_messages (from_number, to_number, message) VALUES (?, ?, ?)', { p.phoneNumber, to, message })
    for _, target in ipairs(GetPlayers()) do
        local t = GetPlayer(tonumber(target))
        if t and t.phoneNumber == to then
            TriggerClientEvent('aurora:phone:newMessage', tonumber(target), { from = p.phoneNumber, message = message })
            SendPhoneData(tonumber(target))
            break
        end
    end
    SendPhoneData(src)
end)
