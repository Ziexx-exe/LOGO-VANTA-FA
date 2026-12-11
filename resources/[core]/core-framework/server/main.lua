-- ============================================================
-- AURORA Framework — Serveur
-- ============================================================

local Players = {} -- [source] = objet joueur
local PlayerLicenses = {} -- [source] = license
local PendingCharacters = {} -- [license] = player_id

local function GetIdentifier(source)
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if id:find('license2:') or id:find('license:') then
            return id
        end
    end
    return 'license:unknown'
end

local function GetName(source)
    return (GetPlayerName(source) or 'unknown'):sub(1, 64)
end

-- ------------------------------------------------------------
-- Objet joueur
-- ------------------------------------------------------------
local Player = {}
Player.__index = Player

function Player.new(source, license, character)
    local self = setmetatable({}, Player)
    self.source = source
    self.license = license
    self.characterId = character.id
    self.slot = character.slot
    self.firstname = character.firstname
    self.lastname = character.lastname
    self.dob = character.dob
    self.sex = character.sex
    self.cash = character.cash or 0
    self.bank = character.bank or 0
    self.job = character.job or 'unemployed'
    self.jobGrade = character.job_grade or 0
    self.gang = character.gang or 'none'
    self.gangGrade = character.gang_grade or 0
    self.phoneNumber = character.phone_number
    self.groups = { player = true }
    self.permissions = {}
    return self
end

function Player:GetName()
    return self.firstname .. ' ' .. self.lastname
end

function Player:GetMoney(account)
    if account == 'bank' then return self.bank end
    return self.cash
end

function Player:AddMoney(account, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    if account == 'bank' then
        self.bank = self.bank + amount
        exports['aurora-bank']:LogTransaction(self.characterId, 'other', amount, self.bank, reason or 'Crédit')
    else
        self.cash = self.cash + amount
    end
    exports['core-logs']:Log('money', {
        title = 'Argent ajouté',
        description = ('%s [ID %d] a reçu %s (%s) — %s'):format(self:GetName(), self.source, FormatMoney(amount), account, reason or 'n/a'),
        color = 5760711,
        player = { name = self:GetName(), id = self.source, license = self.license },
    })
    self:Sync()
    return true
end

function Player:RemoveMoney(account, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    if self:GetMoney(account) < amount then return false end
    if account == 'bank' then
        self.bank = self.bank - amount
        exports['aurora-bank']:LogTransaction(self.characterId, 'other', -amount, self.bank, reason or 'Débit')
    else
        self.cash = self.cash - amount
    end
    exports['core-logs']:Log('money', {
        title = 'Argent retiré',
        description = ('%s [ID %d] a perdu %s (%s) — %s'):format(self:GetName(), self.source, FormatMoney(amount), account, reason or 'n/a'),
        color = 15548997,
        player = { name = self:GetName(), id = self.source, license = self.license },
    })
    self:Sync()
    return true
end

function Player:SetJob(job, grade)
    if not Config.Jobs[job] then return false end
    grade = grade or 0
    if not Config.Jobs[job].grades[grade + 1] then return false end
    self.job = job
    self.jobGrade = grade
    MySQL.update('UPDATE characters SET job = ?, job_grade = ? WHERE id = ?', { job, grade, self.characterId })
    self:Sync()
    return true
end

function Player:GetJob()
    local def = Config.Jobs[self.job]
    local grade = def and def.grades[self.jobGrade + 1] or { label = 'Inconnu', salary = 0 }
    return {
        name = self.job,
        label = def and def.label or self.job,
        grade = self.jobGrade,
        gradeLabel = grade.label,
        salary = grade.salary,
        permissions = grade.permissions or {},
    }
end

function Player:HasJobPermission(perm)
    local job = self:GetJob()
    for _, p in ipairs(job.permissions) do
        if p == perm then return true end
    end
    return false
end

function Player:GetGroup()
    return self.group or 'player'
end

function Player:HasPermission(perm)
    if self.permissions['*'] then return true end
    if self.permissions[perm] then return true end
    local prefix = perm:match('^(%w+)%.')
    return self.permissions[prefix .. '.*'] or false
end

function Player:Sync()
    local data = {
        name = self:GetName(),
        cash = self.cash,
        bank = self.bank,
        job = self:GetJob(),
        gang = self.gang,
        gangGrade = self.gangGrade,
        phoneNumber = self.phoneNumber,
        characterId = self.characterId,
        group = self:GetGroup(),
        sex = self.sex,
        dob = self.dob,
    }
    TriggerClientEvent('aurora:client:playerDataLoaded', self.source, data)
    TriggerEvent('aurora:server:playerDataUpdated', self.source, data)
end

function Player:Save()
    MySQL.update('UPDATE characters SET cash = ?, bank = ?, job = ?, job_grade = ?, gang = ?, gang_grade = ?, last_played = CURRENT_TIMESTAMP WHERE id = ?', {
        self.cash, self.bank, self.job, self.jobGrade, self.gang, self.gangGrade, self.characterId,
    })
end

-- ------------------------------------------------------------
-- Accès framework
-- ------------------------------------------------------------
local function GetPlayer(source)
    return Players[source]
end

exports('GetPlayer', GetPlayer)
exports('GetPlayerByCharacter', function(characterId)
    for _, p in pairs(Players) do
        if p.characterId == characterId then return p end
    end
    return nil
end)
exports('GetPlayerJob', function(source)
    local p = Players[source]
    return p and p:GetJob() or nil
end)
exports('AddMoney', function(source, account, amount, reason)
    local p = Players[source]
    return p and p:AddMoney(account, amount, reason) or false
end)
exports('RemoveMoney', function(source, account, amount, reason)
    local p = Players[source]
    return p and p:RemoveMoney(account, amount, reason) or false
end)
exports('GetMoney', function(source, account)
    local p = Players[source]
    return p and p:GetMoney(account) or 0
end)
exports('SetJob', function(source, job, grade)
    local p = Players[source]
    return p and p:SetJob(job, grade) or false
end)
exports('HasPermission', function(source, perm)
    local p = Players[source]
    return p and p:HasPermission(perm) or false
end)
exports('GetIdentifier', function(source)
    return PlayerLicenses[source] or GetIdentifier(source)
end)
exports('GetCharacterId', function(source)
    local p = Players[source]
    return p and p.characterId or nil
end)
exports('IsLoaded', function(source)
    return Players[source] ~= nil
end)

-- Vérification de permission pour un event réseau
function FrameworkGuard(source, perm)
    local p = Players[source]
    if not p then return false end
    return p:HasPermission(perm)
end
exports('FrameworkGuard', FrameworkGuard)

-- ------------------------------------------------------------
-- Connexion : vérification ban + upsert du compte
-- ------------------------------------------------------------
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local source = source
    deferrals.defer()
    Wait(0)
    deferrals.update('AURORA — vérification en cours…')
    local license = GetIdentifier(source)
    if not license or license == 'license:unknown' then
        deferrals.done('Identifiant de jeu introuvable. Redémarre ton launcher.')
        return
    end
    MySQL.single('SELECT type, reason, expires_at FROM sanctions WHERE license = ? AND type = "ban" AND (expires_at IS NULL OR expires_at > NOW()) ORDER BY id DESC LIMIT 1', { license }, function(row)
        if row then
            local expiry = row.expires_at and ("jusqu'au " .. tostring(row.expires_at)) or 'définitif'
            deferrals.done(('Banni (%s) — Raison : %s'):format(expiry, row.reason or 'non précisée'))
            exports['core-logs']:Log('admin', {
                title = 'Tentative de connexion bannie',
                description = ('%s (%s) — %s'):format(name, license, row.reason or 'n/a'),
                color = 15548997,
            })
        else
            MySQL.update('INSERT INTO players (license, name) VALUES (?, ?) ON DUPLICATE KEY UPDATE name = VALUES(name), last_seen = CURRENT_TIMESTAMP', { license, name:sub(1, 64) }, function()
                deferrals.done()
            end)
        end
    end)
end)

AddEventHandler('playerDropped', function()
    local source = source
    local p = Players[source]
    if p then
        p:Save()
        Players[source] = nil
        PlayerLicenses[source] = nil
        exports['core-logs']:Log('connection', {
            title = 'Déconnexion',
            description = ('%s [ID %d] a quitté le serveur'):format(p:GetName(), source),
            color = 10038562,
            player = { name = p:GetName(), id = source, license = p.license },
        })
    else
        local license = PlayerLicenses[source] or GetIdentifier(source)
        exports['core-logs']:Log('connection', {
            title = 'Déconnexion (non chargé)',
            description = ('ID %d (%s) a quitté avant le chargement'):format(source, license),
            color = 10038562,
        })
    end
end)

-- ------------------------------------------------------------
-- Sélection de personnage
-- ------------------------------------------------------------
RegisterNetEvent('aurora:server:characterSelected', function(characterId)
    local source = source
    if Players[source] then return end
    local license = GetIdentifier(source)
    MySQL.single('SELECT c.*, p.id AS pid FROM characters c JOIN players p ON p.id = c.player_id WHERE c.id = ? AND p.license = ?', { characterId, license }, function(character)
        if not character then
            DropPlayer(source, 'Personnage invalide.')
            return
        end
        local groupsRow = MySQL.single.await('SELECT `groups` FROM players WHERE id = ?', { character.player_id })
        local p = Player.new(source, license, character)
        local groupNames = {}
        for g in (groupsRow and groupsRow.groups or 'player'):gmatch('[^,]+') do
            groupNames[#groupNames + 1] = g:match('^%s*(.-)%s*$')
        end
        p.group = groupNames[1] or 'player'
        local perms = {}
        for _, gname in ipairs(groupNames) do
            local gdef = Config.Groups[gname]
            if gdef then
                for _, perm in ipairs(gdef.permissions) do perms[perm] = true end
            end
        end
        p.permissions = perms
        Players[source] = p
        PlayerLicenses[source] = license
        p:Sync()
        exports['core-logs']:Log('connection', {
            title = 'Connexion',
            description = ('%s [ID %d] a rejoint le serveur (%s)'):format(p:GetName(), source, license),
            color = 5760711,
            player = { name = p:GetName(), id = source, license = license },
        })
    end)
end)

RegisterNetEvent('aurora:server:playerSpawned', function()
    local source = source
    local p = Players[source]
    if not p then return end
    TriggerEvent('aurora:server:playerSpawn', source, p)
end)

RegisterNetEvent('aurora:server:savePosition', function(coords, heading)
    local source = source
    local p = Players[source]
    if not p then return end
    if type(coords) ~= 'table' then return end
    local x, y, z = tonumber(coords.x), tonumber(coords.y), tonumber(coords.z)
    local h = tonumber(heading) or 0
    if not x or not y or not z or math.abs(x) > 10000 or math.abs(y) > 10000 or z > 2000 or z < -200 then return end
    MySQL.update('UPDATE characters SET position = ? WHERE id = ?', { json.encode({ x = x, y = y, z = z, h = h }), p.characterId })
end)

-- ------------------------------------------------------------
-- Transfert d'argent joueur → joueur (validé serveur)
-- ------------------------------------------------------------
RegisterNetEvent('aurora:server:transferToPlayer', function(targetId, amount)
    local source = source
    local p, t = Players[source], Players[tonumber(targetId)]
    amount = math.floor(tonumber(amount) or 0)
    if not p or not t or source == tonumber(targetId) then return end
    if amount <= 0 or amount > 1000000 then return end
    local src = GetPlayerPed(source)
    local dst = GetPlayerPed(tonumber(targetId))
    if #(GetEntityCoords(src) - GetEntityCoords(dst)) > 5.0 then
        TriggerClientEvent('aurora:client:notify', source, { title = 'Erreur', text = 'Joueur trop loin.', type = 'error' })
        return
    end
    if not p:RemoveMoney('cash', amount, 'Don à ' .. t:GetName()) then
        TriggerClientEvent('aurora:client:notify', source, { title = 'Erreur', text = 'Fonds insuffisants.', type = 'error' })
        return
    end
    t:AddMoney('cash', amount, 'Don de ' .. p:GetName())
    TriggerClientEvent('aurora:client:notify', source, { title = 'Don', text = ('Vous avez donné %s'):format(FormatMoney(amount)), type = 'success' })
    TriggerClientEvent('aurora:client:notify', tonumber(targetId), { title = 'Don reçu', text = ('%s vous a donné %s'):format(p:GetName(), FormatMoney(amount)), type = 'success' })
end)

-- ------------------------------------------------------------
-- Paie automatique
-- ------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(Config.SalaryInterval)
        for source, p in pairs(Players) do
            local job = p:GetJob()
            if job.salary and job.salary > 0 then
                p:AddMoney('bank', job.salary, ('Salaire %s'):format(job.label))
                TriggerClientEvent('aurora:client:notify', source, {
                    title = 'Salaire', text = ('%s reçu (%s)'):format(FormatMoney(job.salary), job.label), type = 'success',
                })
            end
        end
    end
end)

-- ------------------------------------------------------------
-- Sauvegarde périodique
-- ------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(Config.SaveInterval)
        for _, p in pairs(Players) do p:Save() end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, p in pairs(Players) do p:Save() end
end)

-- Commande d'identité rapide
RegisterCommand('id', function(source)
    local p = Players[source]
    if not p then return end
    TriggerClientEvent('aurora:client:showIdNearby', source, {
        name = p:GetName(), dob = p.dob, sex = p.sex, job = p:GetJob().label, characterId = p.characterId,
    })
end, false)

-- Groupes déclarés depuis server.cfg (console uniquement)
RegisterCommand('add_aurora_group', function(source, _, _, rawArgs)
    if source ~= 0 then return end
    local group = rawArgs[1]
    local label = rawArgs[2]
    if not group or not label then
        print('^3Usage : add_aurora_group <groupe> <libellé>^0')
        return
    end
    if not Config.Groups[group] then
        Config.Groups[group] = { label = label, permissions = {} }
    else
        Config.Groups[group].label = label
    end
    print(('^2[core-framework] Groupe "%s" (%s) enregistré.^0'):format(group, label))
end, true)

-- Utilitaire : nombre de joueurs avec un métier
exports('CountJobPlayers', function(job)
    local count = 0
    for _, p in pairs(Players) do
        if p.job == job then count = count + 1 end
    end
    return count
end)
