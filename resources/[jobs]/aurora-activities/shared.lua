-- ============================================================
-- AURORA Activities — Partagé (client + serveur)
-- Source unique des zones d'activité par métier
-- ============================================================

Activities = {
    mine = {
        harvest = { item = 'copper', zone = vector3(2945.2, 2795.3, 41.0), label = 'Mine de cuivre', amount = 2, cooldown = 8000 },
        process = { from = 'copper', to = 'steel', zone = vector3(1110.2, -2007.3, 31.0), label = 'Fonderie', amount = 1, cooldown = 10000 },
        sell = { item = 'steel', zone = vector3(-1168.1, -2023.8, 13.2), label = 'Vendeur de métaux', price = 180, cooldown = 6000 },
    },
    lumberjack = {
        harvest = { item = 'wood', zone = vector3(-554.8, 5337.4, 73.6), label = 'Forêt', amount = 2, cooldown = 8000 },
        process = { from = 'wood', to = 'plank', zone = vector3(-700.2, 5802.6, 12.6), label = 'Scierie', amount = 1, cooldown = 10000 },
        sell = { item = 'plank', zone = vector3(1243.6, -2005.4, 52.5), label = 'Chantier', price = 160, cooldown = 6000 },
    },
    fisherman = {
        harvest = { item = 'fish', zone = vector3(3858.9, 4461.8, 2.7), label = 'Zone de pêche', amount = 1, cooldown = 12000 },
        sell = { item = 'fish', zone = vector3(-1839.7, -1194.4, 14.3), label = 'Marché aux poissons', price = 120, cooldown = 6000 },
    },
}
