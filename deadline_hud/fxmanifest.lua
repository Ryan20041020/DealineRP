fx_version 'cerulean'
game 'gta5'

description 'Arkolios - Gothic Survival HUD'
version '2.2.0'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
    -- J'ai retiré la ligne img/*.png pour stopper l'erreur console
}

client_scripts { 
    'config.lua',
    'client.lua' 
}
server_scripts { 'server.lua' }