Config = {}

Config.Multicharacter = true
Config.MaxCharacters = 3
Config.StartingCash = 500
Config.StartingBank = 5000
Config.SalaryInterval = 15 * 60 * 1000
Config.SaveInterval = 5 * 60 * 1000
Config.MoneyFormat = '$%s'
Config.DefaultSpawn = vector4(-269.4, -955.3, 31.2, 205.8)
Config.PhonePrefix = '555'

Config.Groups = {
    player = { label = 'Joueur', permissions = {} },
    moderator = { label = 'Modérateur', permissions = { 'admin.spectate', 'admin.kick', 'admin.warn', 'admin.goto', 'admin.bring', 'admin.freeze' } },
    admin = { label = 'Administrateur', permissions = { '*' } },
}

Config.Jobs = {
    unemployed = { label = 'Sans emploi', whitelisted = false, grades = { { label = 'Citoyen', salary = 300 } } },
    police = { label = 'Police', whitelisted = true, grades = {
        { label = 'Cadet', salary = 1200, permissions = {} },
        { label = 'Agent', salary = 1400, permissions = { 'police.search', 'police.cuff' } },
        { label = 'Sergent', salary = 1600, permissions = { 'police.search', 'police.cuff', 'police.impound' } },
        { label = 'Lieutenant', salary = 1900, permissions = { 'police.search', 'police.cuff', 'police.impound', 'police.boss' } },
        { label = 'Commandant', salary = 2300, permissions = { 'police.search', 'police.cuff', 'police.impound', 'police.boss' } },
    } },
    ambulance = { label = 'Ambulancier', whitelisted = true, grades = {
        { label = 'Secouriste', salary = 1100, permissions = {} },
        { label = 'Paramedic', salary = 1400, permissions = { 'ems.revive' } },
        { label = 'Chef médical', salary = 1800, permissions = { 'ems.revive', 'ems.boss' } },
    } },
    mechanic = { label = 'Mécanicien', whitelisted = false, grades = {
        { label = 'Apprenti', salary = 900, permissions = {} },
        { label = 'Mécanicien', salary = 1100, permissions = { 'mechanic.repair' } },
        { label = 'Patron', salary = 1500, permissions = { 'mechanic.repair', 'mechanic.boss' } },
    } },
    miner = { label = 'Mineur', whitelisted = false, grades = { { label = 'Employé', salary = 600, permissions = {} } } },
    lumberjack = { label = 'Bûcheron', whitelisted = false, grades = { { label = 'Employé', salary = 600, permissions = {} } } },
    fisherman = { label = 'Pêcheur', whitelisted = false, grades = { { label = 'Employé', salary = 600, permissions = {} } } },
    fueler = { label = 'Pompiste', whitelisted = false, grades = { { label = 'Employé', salary = 700, permissions = {} } } },
}

Config.Gangs = {
    none = { label = 'Aucun', grades = { { label = 'Membre', salary = 0 } } },
    ballas = { label = 'Ballas', grades = { { label = 'Recrue', salary = 0 }, { label = 'Membre', salary = 0 }, { label = 'Chef', salary = 0 } } },
    families = { label = 'Families', grades = { { label = 'Recrue', salary = 0 }, { label = 'Membre', salary = 0 }, { label = 'Chef', salary = 0 } } },
    vagos = { label = 'Los Vagos', grades = { { label = 'Recrue', salary = 0 }, { label = 'Membre', salary = 0 }, { label = 'Chef', salary = 0 } } },
}

function FormatMoney(n)
    local s = tostring(math.floor(n))
    local out = s:reverse():gsub('(%d%d%d)', '%1 '):reverse():gsub('^%s+', '')
    return Config.MoneyFormat:format(out)
end
