-- ============================================================
-- AURORA Fuel — Client
-- Consommation progressive + stations-service
-- ============================================================

local Stations = {
    vector3(49.4, 2778.8, 58.0), vector3(263.9, 2606.5, 44.9), vector3(1039.9, 2671.1, 39.5),
    vector3(1207.3, -1402.6, 35.2), vector3(-724.6, -935.2, 19.2), vector3(-2093.4, -320.3, 13.1),
    vector3(2005.1, 3774.0, 32.4), vector3(178.0, 3018.9, 42.9),
}
local refueling = false

CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            sleep = 2500
            local veh = GetVehiclePedIsIn(ped, false)
            if GetPedInVehicleSeat(veh, -1) == ped then
                local rpm = GetVehicleCurrentRpm(veh)
                local speed = GetEntitySpeed(veh)
                local fuel = GetVehicleFuelLevel(veh)
                if fuel > 0.0 then
                    local consumption = (0.05 + rpm * 0.45 + speed * 0.008) * 0.12
                    SetVehicleFuelLevel(veh, math.max(0.0, fuel - consumption))
                    sleep = 1000
                end
            end
        end
        Wait(sleep)
    end
end)

CreateThread(function()
    while true do
        local sleep = 900
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local nearStation = false
        for _, s in ipairs(Stations) do
            if #(coords - s) < 25.0 then
                nearStation = true
                sleep = 0
                if #(coords - s) < 5.0 and not refueling then
                    local veh = GetClosestVehicle(coords, 5.0, 0, 71)
                    if DoesEntityExist(veh) then
                        exports['core-ui-text']:Show('[E] Faire le plein ($2/L)')
                        if IsControlJustReleased(0, 38) then StartRefuel(veh) end
                    end
                end
                break
            end
        end
        if not nearStation then sleep = 900 end
        Wait(sleep)
    end
end)

function StartRefuel(vehicle)
    if refueling then return end
    refueling = true
    local fuel = GetVehicleFuelLevel(vehicle)
    local needed = math.ceil(100.0 - fuel)
    if needed <= 0 then
        refueling = false
        return exports['core-notifications']:Notify({ title = 'Station', text = 'Réservoir plein.', type = 'info' })
    end
    local ok, value = exports['core-input']:Show({
        title = 'Faire le plein', subtitle = ('Prix : $2/L — manquant : %d L'):format(needed),
        placeholder = 'Litres (max ' .. needed .. ')', type = 'number',
    })
    refueling = false
    if not ok or not value then return end
    local liters = math.min(needed, math.floor(tonumber(value) or 0))
    if liters <= 0 then return end
    TriggerServerEvent('aurora:fuel:pay', liters, VehToNet(vehicle))
end

RegisterNetEvent('aurora:fuel:refuel', function(liters, netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    exports['core-progress']:Start('Refuellement', math.min(10000, liters * 350), function(done)
        if done then
            SetVehicleFuelLevel(vehicle, math.min(100.0, GetVehicleFuelLevel(vehicle) + liters))
            exports['core-notifications']:Notify({ title = 'Station', text = ('%d L ajoutés.'):format(liters), type = 'success' })
        end
    end)
end)
