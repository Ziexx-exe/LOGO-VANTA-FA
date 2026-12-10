-- ============================================================
-- AURORA Emotes — Client
-- /e <emote> — /e c pour annuler
-- ============================================================

local Emotes = {
    { name = 'saluer',   dict = 'anim@mp_player_intsalute',       anim = 'male_var_01',            label = 'Saluer' },
    { name = 'salut',    dict = 'anim@mp_player_intsalute',       anim = 'male_var_02',            label = 'Salut militaire' },
    { name = 'fumer',    dict = 'amb@world_human_smoking@male@male_a@base', anim = 'base',         label = 'Fumer' },
    { name = 'boire',    dict = 'amb@world_human_drinking@coffee@male@base', anim = 'base',        label = 'Boire un café' },
    { name = 'assis',    dict = 'anim@amb@board_room@supervising@', anim = 'base',                 label = 'S\'asseoir' },
    { name = 'muscle',   dict = 'amb@code_human_cross_road_idles@male@base', anim = 'base',        label = 'Bras croisés' },
    { name = 'photo',    dict = 'anim@amb@photography@',          anim = 'photography_01',         label = 'Prendre une photo' },
    { name = 'peindre',  dict = 'amb@code_human_wander_painting@male@base', anim = 'base',         label = 'Peindre' },
    { name = 'nettoyer', dict = 'amb@world_human_janitor@male@idle_a', anim = 'idle_a',            label = 'Nettoyer' },
    { name = 'mediter',  dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', anim = 'meditate',     label = 'Méditer' },
    { name = 'danser1',  dict = 'anim@amb@casino@bored@male@idle@base', anim = 'base',              label = 'Danser (1)' },
    { name = 'danser2',  dict = 'anim@anim_group_moods@facial@clipsearch@gen_f_yelling@', anim = 'idle_a', label = 'Danser (2)' },
    { name = 'accroupi', dict = 'amb@code_human_crouch_idles@male@idle_a', anim = 'idle_a',        label = 'S\'accroupir' },
    { name = 'porter',   dict = 'anim@heists@box_carry@',         anim = 'idle',                   label = 'Porter une caisse' },
}

local current = nil

function PlayEmote(dict, anim)
    local ped = PlayerPedId()
    current = anim
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do Wait(50) end
    if not HasAnimDictLoaded(dict) then return end
    TaskPlayAnim(ped, dict, anim, 8.0, -8.0, -1, 49, 0, false, false, false)
end

function CancelEmote()
    current = nil
    ClearPedTasks(PlayerPedId())
end

RegisterCommand('e', function(_, args)
    local emote = args[1] and args[1]:lower()
    if not emote then
        local names = {}
        for _, e in ipairs(Emotes) do names[#names + 1] = e.name end
        return exports['core-notifications']:Notify({ title = 'Emotes', text = table.concat(names, ', '), type = 'info', duration = 8000 })
    end
    if emote == 'c' then return CancelEmote() end
    for _, e in ipairs(Emotes) do
        if e.name == emote then return PlayEmote(e.dict, e.anim) end
    end
    exports['core-notifications']:Notify({ title = 'Emotes', text = 'Emote inconnue : ' .. emote, type = 'error' })
end, false)

-- Emotes rapides dans le menu contextuel (cible joueur)
exports['core-contextmenu']:RegisterProvider(function(target)
    if target.type ~= 'player' then return nil end
    return {
        { label = 'Animations', type = 'header' },
        { label = 'Saluer', icon = 'info', event = 'aurora:emotes:play', data = { name = 'saluer' } },
        { label = 'Bras croisés', icon = 'info', event = 'aurora:emotes:play', data = { name = 'muscle' } },
        { label = 'Annuler l\'animation', icon = 'info', event = 'aurora:emotes:play', data = { name = 'c' } },
    }
end)

RegisterNetEvent('aurora:emotes:play', function(data)
    local name = data and data.name
    if not name then return end
    if name == 'c' then return CancelEmote() end
    for _, e in ipairs(Emotes) do
        if e.name == name then return PlayEmote(e.dict, e.anim) end
    end
end)
