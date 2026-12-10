-- ============================================================
-- AURORA Context Menu — Interactions client
-- Menottes, escorte, portage, coffre, capot, cartes, fouille
-- ============================================================

local isCuffed = false
local escortTarget = nil
local carryTarget = nil
local beingEscort = nil
local beingCarried = nil

-- ---------- Menotté ----------
RegisterNetEvent('aurora:client:setCuffed', function(state)
    isCuffed = state
    local ped = PlayerPedId()
    if state then
        RequestAnimDict('mp_arresting')
        while not HasAnimDictLoaded('mp_arresting') do Wait(50) end
        TaskPlayAnim(ped, 'mp_arresting', 'idle', 8.0, -8, -1, 49, 0, false, false, false)
        SetEnableHandcuffs(ped, true)
        SetPedCanPlayGestureAnims(ped, false)
    else
        ClearPedTasks(ped)
        SetEnableHandcuffs(ped, false)
    end
end)

CreateThread(function()
    while true do
        local sleep = 800
        if isCuffed then
            sleep = 0
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 22, true)  -- saut
            DisableControlAction(0, 23, true)  -- entrer véhicule
            DisableControlAction(0, 75, true)
            if not IsEntityPlayingAnim(PlayerPedId(), 'mp_arresting', 'idle', 3) then
                TaskPlayAnim(PlayerPedId(), 'mp_arresting', 'idle', 8.0, -8, -1, 49, 0, false, false, false)
            end
        end
        Wait(sleep)
    end
end)

-- ---------- Escorter ----------
RegisterNetEvent('aurora:client:escortStart', function(target)
    escortTarget = target
end)

RegisterNetEvent('aurora:client:escortStop', function()
    escortTarget = nil
    DetachEntity(PlayerPedId(), true, false)
end)

-- Escorte : suivre la position de l'escorteur (OneSync)
RegisterNetEvent('aurora:client:escortPlayer', function(escorterId)
    beingEscort = escorterId
end)

RegisterNetEvent('aurora:client:escortReleased', function()
    beingEscort = nil
end)

CreateThread(function()
    while true do
        local sleep = 900
        if beingEscort then
            local escorter = GetPlayerFromServerId(beingEscort)
            if NetworkIsPlayerActive(escorter) then
                sleep = 0
                local ped = PlayerPedId()
                local coords = GetEntityCoords(GetPlayerPed(escorter))
                local offset = GetOffsetFromEntityInWorldCoords(GetPlayerPed(escorter), 0.45, 0.45, 0.0)
                if #(coords - GetEntityCoords(ped)) > 1.8 then
                    TaskGoToEntity(ped, GetPlayerPed(escorter), -1, 1.2, 1.6, 1073741824, 0)
                else
                    ClearPedTasksImmediately(ped)
                    Wait(500)
                end
            end
        end
        Wait(sleep)
    end
end)

-- ---------- Porter ----------
RegisterNetEvent('aurora:client:carryStart', function(target)
    carryTarget = target
end)

RegisterNetEvent('aurora:client:carryStop', function()
    carryTarget = nil
    ClearPedTasks(PlayerPedId())
end)

RegisterNetEvent('aurora:client:carryPlayer', function(carried)
    if carried then
        beingCarried = true
        local ped = PlayerPedId()
        RequestAnimDict('amb@code_human_in_car_passenger_idles@female@base')
        while not HasAnimDictLoaded('amb@code_human_in_car_passenger_idles@female@base') do Wait(50) end
        TaskPlayAnim(ped, 'amb@code_human_in_car_passenger_idles@female@base', 'base', 8.0, -8, -1, 49, 0, false, false, false)
    else
        beingCarried = nil
        ClearPedTasks(PlayerPedId())
    end
end)

-- ---------- Véhicule ----------
RegisterNetEvent('aurora:client:toggleVehicleLock', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    local state = GetVehicleDoorLockStatus(vehicle)
    if state == 1 or state == 0 then
        SetVehicleDoorsLocked(vehicle, 2)
        PlaySoundFrontend(-1, 'CAR_LOCK_UNLOCK', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
        exports['core-notifications']:Notify({ title = 'Véhicule', text = 'Véhicule verrouillé.', type = 'info' })
    else
        SetVehicleDoorsLocked(vehicle, 1)
        PlaySoundFrontend(-1, 'CAR_LOCK_UNLOCK', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
        exports['core-notifications']:Notify({ title = 'Véhicule', text = 'Véhicule déverrouillé.', type = 'info' })
    end
end)

RegisterNetEvent('aurora:context:trunk', function(data)
    local vehicle = NetworkGetEntityFromNetworkId(data.entity)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    local open = GetVehicleDoorAngleRatio(vehicle, 5) > 0.1
    SetVehicleDoorOpen(vehicle, 5, false, false)
    if open then
        SetVehicleDoorShut(vehicle, 5, false)
    end
    TriggerEvent('aurora:inventory:openTrunk', data.plate, vehicle)
end)

RegisterNetEvent('aurora:context:hood', function(data)
    local vehicle = NetworkGetEntityFromNetworkId(data.entity)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    local open = GetVehicleDoorAngleRatio(vehicle, 4) > 0.1
    SetVehicleDoorOpen(vehicle, 4, false, false)
    if open then
        SetVehicleDoorShut(vehicle, 4, false)
    end
end)

RegisterNetEvent('aurora:context:inspectObject', function(data)
    exports['core-notifications']:Notify({ title = 'Objet', text = 'Rien d\'intéressant ici.', type = 'info' })
end)

-- ---------- Cartes / infos / fouille (NUI réutilise le style commun) ----------
RegisterNetEvent('aurora:client:showIdCard', function(data)
    exports['core-notifications']:Notify({
        title = data.name,
        text = ('Né(e) le %s — %s — %s'):format(data.dob or '?', data.sex == 'm' and 'Homme' or 'Femme', data.job or '?'),
        type = 'info', duration = 6000,
    })
end)

RegisterNetEvent('aurora:client:showPlayerInfo', function(data)
    exports['core-notifications']:Notify({
        title = data.name .. ' [ID ' .. data.serverId .. ']',
        text = ('%s (%s) — %s'):format(data.job, data.gradeLabel, data.gender),
        type = 'info', duration = 6000,
    })
end)

RegisterNetEvent('aurora:client:showSearchResults', function(data)
    local parts = {}
    for _, item in ipairs(data.items or {}) do
        parts[#parts + 1] = ('%s x%d'):format(item.label or item.item, item.amount or 1)
    end
    exports['core-notifications']:Notify({
        title = 'Fouille — ' .. (data.name or '?'),
        text = #parts > 0 and table.concat(parts, ', ') or 'Inventaire vide.',
        type = 'info', duration = 7000,
    })
end)

RegisterNetEvent('aurora:client:inputGiveMoney', function(target)
    local ok, value = exports['core-input']:Show({ title = 'Donner de l\'argent', placeholder = 'Montant', type = 'number' })
    if ok and value then
        TriggerServerEvent('aurora:server:transferToPlayer', target, tonumber(value) or 0)
    end
end)

RegisterNetEvent('aurora:client:showIdNearby', function(data)
    exports['core-notifications']:Notify({
        title = 'Votre identité',
        text = ('%s — %s — %s'):format(data.name, data.job, data.dob or '?'),
        type = 'info', duration = 5000,
    })
end)

exports('IsCuffed', function() return isCuffed end)
