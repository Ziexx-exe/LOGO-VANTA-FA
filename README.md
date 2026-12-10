# AURORA — Base FiveM RP Premium

Base FiveM complète avec **framework personnalisé**, interfaces modernes unifiées, menu contextuel, logs Discord, panel admin, et SQL cohérent.

## Structure

```
aurora-base/
├── server.cfg          # Configuration serveur prête (remplace <CHANGE_ME_*>)
├── sql/install.sql     # Base de données complète
├── design/ui.css       # Design system partagé (source de vérité visuelle)
├── logs/               # Dossier logs serveur
└── resources/
    ├── [core]          # framework, notifications, context-menu, logs, progress, input
    ├── [framework]     # multicharactère, identité, inventaire, banque, téléphone, ...
    ├── [standalone]    # spawn, map, interaction
    ├── [ui]            # HUD, speedometer
    ├── [vehicles]      # clés, garage, concession, fuel
    ├── [jobs]          # métiers + activités récolte/traitement/vente
    ├── [illegal]       # gangs + activités illégales
    ├── [admin]         # panel admin + sanctions
    └── [voice]         # voix de proximité
```

## Installation

1. **Prérequis** : serveur FiveM (artifact récent), **oxmysql**, MariaDB/MySQL.
2. Crée la base : `mysql -u root -p < sql/install.sql`
3. Copie `resources/` dans ton serveur, mets `server.cfg` à la racine et remplace les `<CHANGE_ME_*>`.
4. Configure les webhooks Discord dans `resources/[core]/core-logs/config.lua` (côté serveur uniquement, jamais exposés au client).
5. Démarre le serveur. La base OneSync Infinity est déjà configurée.

## Framework — exports principaux (serveur)

```lua
local player = exports['core-framework']:GetPlayer(source)   -- objet joueur
player.cash, player.bank                                     -- argent
exports['core-framework']:AddMoney(source, 'cash', 500, 'raison')
exports['core-framework']:RemoveMoney(source, 'bank', 200, 'raison')
exports['core-framework']:GetPlayerJob(source)               -- { name, grade, label }
exports['core-framework']:HasPermission(source, 'admin.kick')
```

## Côté client

```lua
exports['core-notifications']:Notify({ title = 'Titre', text = 'Message', type = 'success', duration = 4000, sound = true })
exports['core-progress']:Start('Nom', 3000, function() print('ok') end)
exports['core-contextmenu']:Open({ items = { {label='Fouiller', event='police:search'} } })
```

## Contrôles

| Touche | Action |
|---|---|
| ALT + clic droit | Menu contextuel |
| TAB | Inventaire |
| T | Chat |
| F1 | Téléphone |
| F4 | Menu administration (permis requis) |
| F5 | Menu joueur |
| L | Verrouiller / déverrouiller le véhicule |

## Sécurité

- Toutes les actions sensibles (argent, admin, fouille, menus) sont **validées côté serveur** (distance, permissions, état).
- Les webhooks Discord vivent uniquement côté serveur.
- Aucun événement sensible n'est exécutable sans vérification serveur.

## Redémarrage auto

Un cron commenté dans `server.cfg` montre comment redémarrer les ressources UI chaque nuit.
