-- ============================================================
-- AURORA Speedometer — Client (actif uniquement en véhicule)
-- ============================================================

CreateThread(function()
    local inVehicle = false
    while true do
        local sleep = 700
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
            sleep = 100
            if not inVehicle then
                inVehicle = true
                SendNUIMessage({ action = 'show' })
            end
            local speed = math.floor(GetEntitySpeed(veh) * 3.6)
            local fuel = math.floor(GetVehicleFuelLevel(veh))
            local engine = math.max(0, math.floor((GetVehicleEngineHealth(veh) - 400) / 600 * 100))
            local lock = GetVehicleDoorLockStatus(veh) >= 2
            SendNUIMessage({
                action = 'update',
                data = { speed = speed, fuel = fuel, engine = engine, gear = GetVehicleCurrentGear(veh), locked = lock },
            })
        elseif inVehicle then
            inVehicle = false
            SendNUIMessage({ action = 'hide' })
        end
        Wait(sleep)
    end
end)
