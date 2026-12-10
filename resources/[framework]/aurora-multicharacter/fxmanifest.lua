fx_version 'cerulean'
game 'gta5'
author 'AURORA'
description 'AURORA — Multicharactère'
version '1.0.0'

ui_page 'html/index.html'
files { 'html/index.html', 'html/ui.css', 'html/app.js' }
client_script 'client.lua'
server_script '@oxmysql/lib/MySQL.lua'
server_script 'server.lua'
shared_script '../../[core]/core-framework/shared/config.lua'
