-- ============================================================
-- AURORA Logs — Configuration des webhooks Discord
-- ⚠️ Fichier chargé CÔTÉ SERVEUR UNIQUEMENT.
--    Ne jamais copier ces webhooks dans un script client.
-- Crée un webhook par catégorie dans ton serveur Discord :
--  Salon → Intégrations → Webhooks → Nouveau webhook → Copier l'URL
-- ============================================================
LogConfig = {}

LogConfig.BotName = 'AURORA Logs'
LogConfig.LogEmpty = true -- logger même sans webhook défini (console seulement)

LogConfig.Webhooks = {
    connection = '<CHANGE_ME_WEBHOOK_CONNEXIONS>',
    characters = '<CHANGE_ME_WEBHOOK_PERSONNAGES>',
    money = '<CHANGE_ME_WEBHOOK_BANQUE>',
    inventory = '<CHANGE_ME_WEBHOOK_INVENTAIRES>',
    vehicles = '<CHANGE_ME_WEBHOOK_VEHICULES>',
    admin = '<CHANGE_ME_WEBHOOK_ADMINISTRATION>',
    commands = '<CHANGE_ME_WEBHOOK_COMMANDES>',
    jobs = '<CHANGE_ME_WEBHOOK_METIERS>',
    illegal = '<CHANGE_ME_WEBHOOK_ILLEGAL>',
    death = '<CHANGE_ME_WEBHOOK_MORT>',
    critical = '<CHANGE_ME_WEBHOOK_CRITIQUE>',
}

LogConfig.Colors = {
    connection = 5760711,   -- violet
    characters = 3066993,   -- vert
    money = 15844367,       -- or
    inventory = 3447003,    -- bleu
    vehicles = 10181046,    -- violet clair
    admin = 15158332,       -- rouge
    commands = 9807270,     -- gris
    jobs = 3066993,
    illegal = 15105570,     -- orange
    death = 10038562,
    critical = 16711680,
}

LogConfig.MentionRoles = {
    -- type = '@&role_id' (optionnel)
}
