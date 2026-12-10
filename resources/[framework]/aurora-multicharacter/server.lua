-- ============================================================
-- AURORA Multicharactère — Serveur
-- ============================================================

local function GetIdentifier(source)
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if id:find('license2:') or id:find('license:') then return id end
    end
end

local function SendCharacters(src)
    local license = GetIdentifier(src)
    if not license then return end
    MySQL.query([[
        SELECT c.id, c.slot, c.firstname, c.lastname, c.dob, c.sex, c.job, c.job_grade, c.is_dead
        FROM characters c JOIN players p ON p.id = c.player_id
        WHERE p.license = ? ORDER BY c.slot
    ]], { license }, function(chars)
        local playerRow = MySQL.single.await('SELECT id FROM players WHERE license = ?', { license })
        TriggerClientEvent('aurora:chars:receive', src, {
            characters = chars or {},
            maxSlots = Config.MaxCharacters,
            playerId = playerRow and playerRow.id,
        })
    end)
end

RegisterNetEvent('aurora:chars:request', function()
    local src = source
    local license = GetIdentifier(src)
    if not license then return DropPlayer(src, 'Identifiant introuvable.') end
    SendCharacters(src)
end)

RegisterNetEvent('aurora:chars:create', function(data)
    local src = source
    local license = GetIdentifier(src)
    if not license or type(data) ~= 'table' then return end
    local firstname = tostring(data.firstname or ''):match('^%s*(.-)%s*$')
    local lastname = tostring(data.lastname or ''):match('^%s*(.-)%s*$')
    local dob = tostring(data.dob or '')
    local sex = data.sex == 'f' and 'f' or 'm'
    local height = math.floor(tonumber(data.height) or 180)
    if #firstname < 2 or #lastname < 2 or #firstname > 32 or #lastname > 32 then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Erreur', text = 'Prénom/nom invalide (2-32 caractères).', type = 'error' })
    end
    if not dob:match('^%d%d%d%d%-%d%d%-%d%d$') then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Erreur', text = 'Date de naissance invalide (AAAA-MM-JJ).', type = 'error' })
    end
    if height < 140 or height > 220 then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Erreur', text = 'Taille invalide (140-220 cm).', type = 'error' })
    end
    local playerRow = MySQL.single.await('SELECT id FROM players WHERE license = ?', { license })
    if not playerRow then return end
    local count = MySQL.scalar.await('SELECT COUNT(*) FROM characters WHERE player_id = ?', { playerRow.id })
    if count >= Config.MaxCharacters then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Erreur', text = 'Nombre maximum de personnages atteint.', type = 'error' })
    end
    local phone = Config.PhonePrefix .. tostring(math.random(10000000, 99999999)):sub(1, 8)
    local id = MySQL.insert.await([[
        INSERT INTO characters (player_id, slot, firstname, lastname, dob, sex, height, cash, bank, phone_number)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]], { playerRow.id, count + 1, firstname, lastname, dob, sex, height, Config.StartingCash, Config.StartingBank, phone })
    MySQL.insert('INSERT INTO bank_accounts (character_id, iban, balance) VALUES (?, ?, ?)', {
        id, ('AUR%s%s'):format(playerRow.id, os.time() % 1000000), Config.StartingBank,
    })
    exports['core-logs']:Log('characters', {
        title = 'Personnage créé',
        description = ('%s %s créé par %s'):format(firstname, lastname, license),
        color = 3066993,
        player = { name = firstname .. ' ' .. lastname, id = src, license = license },
    })
    TriggerClientEvent('aurora:client:notify', src, { title = 'Succès', text = 'Personnage créé !', type = 'success' })
    SendCharacters(src)
end)

RegisterNetEvent('aurora:chars:delete', function(characterId)
    local src = source
    local license = GetIdentifier(src)
    local playerRow = MySQL.single.await('SELECT id FROM players WHERE license = ?', { license })
    if not playerRow then return end
    local charRow = MySQL.single.await('SELECT player_id, firstname, lastname FROM characters WHERE id = ?', { characterId })
    if not charRow or charRow.player_id ~= playerRow.id then return end
    MySQL.update.await('DELETE FROM characters WHERE id = ?', { characterId })
    exports['core-logs']:Log('characters', {
        title = 'Personnage supprimé',
        description = ('%s %s (ID %s) supprimé par %s'):format(charRow.firstname, charRow.lastname, characterId, license),
        color = 15158332,
        player = { name = GetPlayerName(src) or '?', id = src, license = license },
    })
    SendCharacters(src)
end)

RegisterNetEvent('aurora:chars:select', function(characterId)
    local src = source
    local license = GetIdentifier(src)
    local playerRow = MySQL.single.await('SELECT id FROM players WHERE license = ?', { license })
    if not playerRow then return end
    local charRow = MySQL.single.await('SELECT * FROM characters WHERE id = ? AND player_id = ?', { characterId, playerRow.id })
    if not charRow then return DropPlayer(src, 'Personnage invalide.') end
    TriggerEvent('aurora:server:characterSelected', characterId, src)
    local position = charRow.position and json.decode(charRow.position) or nil
    local spawn = position and { x = position.x, y = position.y, z = position.z, h = position.h } or Config.DefaultSpawn
    TriggerClientEvent('aurora:client:startSession', src, spawn)
end)
