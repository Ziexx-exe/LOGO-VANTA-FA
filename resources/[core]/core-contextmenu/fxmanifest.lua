fx_version 'cerulean'
game 'gta5'
author 'AURORA'
description 'AURORA — Menu contextuel ALT + clic droit'
version '1.0.0'

ui_page 'html/index.html'
files { 'html/index.html', 'html/ui.css', 'html/app.js' }
client_script 'client.lua'
client_script 'interactions.lua'
server_script '@oxmysql/lib/MySQL.lua'
server_script 'server.lua'
