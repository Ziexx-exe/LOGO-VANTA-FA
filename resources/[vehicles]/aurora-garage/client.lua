-- ============================================================
-- AURORA Garage — Client
-- Menu via notifications contextuelles + zones E
-- ============================================================

local Garages = {
    { name = 'legion', label = 'Garage Legion Square', coords = vector3(215.8, -810.0, 30.7), spawn = vector4(229.7, -800.1, 30.6, 157.5) },
    { name = 'pillbox', label = 'Garage Pillbox Hill', coords = vector3(-456.7, -604.4, 31.5), spawn = vector4(-448.9, -598.8, 31.3, 68.5) },
}
local Impound = { coords = vector3(409.0, -1622.9, 29.3), label = 'Fourrière' }

local function Normalize(plate) return (plate or ''):gsub('%s+$', '') end

RegisterNetEvent('aurora:garage:menu', function(data)
    local lines = {}
    for _, v in ipairs(data.vehicles or {}) do
        if v.state == 'stored' and v.garage == data.garage then
            lines[#lines + 1] = ('%s — %s'):format(v.label ~= '' and v.label or v.model, v.plate)
        elseif v.state == 'out' then
            lines[#lines + 1] = ('%s (%s) — dehors'):format(v.label ~= '' and v.label or v.model, v.plate)
        end
    end
    exports['core-notifications']:Notify({
        title = 'Garage',
        text = #lines > 0 and table.concat(lines, '\n• ') or 'Aucun véhicule rangé ici.',
        type = 'info', duration = 9000,
    })
    -- Sortie directe du premier véhicule rangé ici (interaction rapide)
    for _, v in ipairs(data.vehicles or {}) do
        if v.state == 'stored' and v.garage == data.garage then
            TriggerServerEvent('aurora:garage:take', v.plate, data.garage)
            break
        end
    end
end)

RegisterNetEvent('aurora:garage:spawn', function(data)
    local coords = nil
    local ped = PlayerPedId()
    for _, g in ipairs(Garages) do
        if #(GetEntityCoords(ped) - g.coords) < 20.0 then coords = g.spawn break end
    end
    coords = coords or Garages[1].spawn
    local model = GetHashKey(data.model)
    if not IsModelInCdimage(model) then
        return exports['core-notifications']:Notify({ title = 'Garage', text = 'Modèle inconnu : ' .. data.model, type = 'error' })
    end
    RequestModel(model)
    local timeout = GetGameTimer() + 8000
    while not HasModelLoaded(model) and GetGameTimer() < timeout do Wait(50) end
    if not HasModelLoaded(model) then return end
    local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, coords.w, true, false)
    SetVehicleNumberPlateText(vehicle, data.plate)
    SetVehicleFuelLevel(vehicle, data.fuel or 100.0)
    SetVehicleEngineHealth(vehicle, data.engine or 1000.0)
    SetModelAsNoLongerNeeded(model)
    SetPedIntoVehicle(ped, vehicle, -1)
    TriggerServerEvent('aurora:garage:taken', data.plate)
end)

RegisterNetEvent('aurora:garage:stored', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if vehicle and DoesEntityExist(vehicle) then
        DeleteVehicle(vehicle)
    end
end)

RegisterNetEvent('aurora:impound:menu', function(rows)
    local lines = {}
    for _, r in ipairs(rows) do
        lines[#lines + 1] = ('%s (%s) — %s%s'):format(r.label ~= '' and r.label or r.model, r.plate, FormatMoney(r.fine or 0), r.reason ~= '' and (' — ' .. r.reason) or '')
    end
    exports['core-notifications']:Notify({
        title = 'Fourrière',
        text = #lines > 0 and table.concat(lines, '\n• ') or 'Aucun véhicule en fourrière.',
        type = 'info', duration = 9000,
    })
    if #rows == 1 then
        TriggerServerEvent('aurora:impound:release', rows[1].plate)
    end
end)

-- Rangement : E devant un garage en véhicule
CreateThread(function()
    while true do
        local sleep = 900
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local inVehicle = IsPedInAnyVehicle(ped, false)
        for _, g in ipairs(Garages) do
            if #(coords - g.coords) < 25.0 then
                sleep = 0
                if #(coords - g.coords) < 6.0 then
                    if inVehicle then
                        exports['core-ui-text']:Show('[E] Ranger le véhicule')
                        if IsControlJustReleased(0, 38) then
                            local vehicle = GetVehiclePedIsIn(ped, false)
                            TriggerServerEvent('aurora:garage:store', {
                                plate = GetVehicleNumberPlateText(vehicle),
                                netId = VehToNet(vehicle),
                                garage = g.name,
                                fuel = GetVehicleFuelLevel(vehicle),
                            })
                        end
                    else
                        exports['core-ui-text']:Show('[E] ' .. g.label)
                        if IsControlJustReleased(0, 38) then
                            TriggerServerEvent('aurora:garage:list', g.name)
                        end
                    end
                end
                break
            end
        end
        if #(coords - Impound.coords) < 20.0 then
            sleep = 0
            if #(coords - Impound.coords) < 5.0 then
                exports['core-ui-text']:Show('[E] Fourrière')
                if IsControlJustReleased(0, 38) then
                    TriggerServerEvent('aurora:impound:list')
                end
            end
        end
        Wait(sleep)
    end
end)

-- Réparation avec kit (utilisé par l'inventaire)
RegisterNetEvent('aurora:vehicles:repairNearest', function()
    local ped = PlayerPedId()
    local vehicle = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 71)
    if not vehicle or not DoesEntityExist(vehicle) then
        return exports['core-notifications']:Notify({ title = 'Réparation', text = 'Aucun véhicule à proximité.', type = 'error' })
    end
    exports['core-progress']:Start('Réparation', 8000, function(done)
        if done then
            SetVehicleEngineHealth(vehicle, 1000.0)
            SetVehicleFixed(vehicle)
            SetVehicleDirtLevel(vehicle, 0.0)
            exports['core-notifications']:Notify({ title = 'Réparation', text = 'Véhicule réparé.', type = 'success' })
        end
    end, true)
end)
