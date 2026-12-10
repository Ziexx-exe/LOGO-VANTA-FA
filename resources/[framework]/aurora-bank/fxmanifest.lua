fx_version 'cerulean'
game 'gta5'
author 'AURORA'
description 'AURORA — Banque & ATM'
version '1.0.0'

ui_page 'html/index.html'
files { 'html/index.html', 'html/ui.css', 'html/app.js' }
client_script 'client.lua'
shared_script '@core-framework/shared/config.lua'
server_script '@oxmysql/lib/MySQL.lua'
server_script 'server.lua'
