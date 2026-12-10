-- ============================================================
-- AURORA Vehicle Keys — Client
-- ============================================================

local keys = {} -- [plate] = true

local function Normalize(plate) return (plate or ''):gsub('%s+$', '') end

RegisterNetEvent('aurora:keys:add', function(plate)
    keys[Normalize(plate)] = true
end)

RegisterNetEvent('aurora:keys:sync', function(list)
    keys = {}
    for _, plate in ipairs(list or {}) do keys[Normalize(plate)] = true end
end)

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    Wait(1000)
    TriggerServerEvent('aurora:keys:load')
end)

RegisterNetEvent('aurora:keys:load', function() end)

exports('HasKey', function(plate)
    return keys[Normalize(plate)] or false
end)

exports('AddKey', function(plate)
    keys[Normalize(plate)] = true
    TriggerServerEvent('aurora:keys:grantOnPurchase', plate)
end)

-- Verrouillage avec la touche L (léger : vérifie d'abord la présence d'un véhicule)
CreateThread(function()
    while true do
        local sleep = 700
        if IsControlPressed(0, 182) then -- L
            sleep = 0
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local vehicle = GetClosestVehicle(coords, 8.0, 0, 71)
            if DoesEntityExist(vehicle) and not IsPedInAnyVehicle(ped, false) then
                local plate = GetVehicleNumberPlateText(vehicle)
                if exports['aurora-vehiclekeys']:HasKey(plate) then
                    local state = GetVehicleDoorLockStatus(vehicle)
                    SetVehicleDoorsLocked(vehicle, (state == 1 or state == 0) and 2 or 1)
                    PlaySoundFrontend(-1, 'CAR_LOCK_UNLOCK', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
                    Wait(800)
                end
            end
        end
        Wait(sleep)
    end
end)
