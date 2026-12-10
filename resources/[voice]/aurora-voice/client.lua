-- ============================================================
-- AURORA Voice — Voix de proximité via Mumble VoIP natif
-- Touche N : pousser pour parler — rôles de distance
-- ============================================================

local currentRange = 'normal'

local Ranges = {
    whisper = { dist = 3.0, label = 'Chuchotement' },
    normal = { dist = 8.0, label = 'Normal' },
    shout = { dist = 20.0, label = 'Fort' },
}

CreateThread(function()
    NetworkSetTalkerProximity(Ranges[currentRange].dist)
    MumbleSetVoiceChannel(PlayerId() + 1)
    while true do
        Wait(0)
        -- Zone 2 : sélection de la distance (majuscules) ; Zone 1 : parler
        if IsControlJustReleased(0, 2) then
            currentRange = currentRange == 'whisper' and 'normal' or (currentRange == 'normal' and 'shout' or 'whisper')
            NetworkSetTalkerProximity(Ranges[currentRange].dist)
            exports['core-notifications']:Notify({
                title = 'Voix', text = ('Distance : %s'):format(Ranges[currentRange].label), type = 'info', duration = 2000, sound = false,
            })
        end
    end
end)

-- Réactivation de Mumble au démarrage de la ressource
AddEventHandler('onClientResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    MumbleSetActive(true)
end)
