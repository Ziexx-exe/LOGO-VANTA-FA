-- ============================================================
-- AURORA Drugs — Client
-- ============================================================

local ZoneList = {
    { event = 'aurora:drugs:harvest', zone = vector3(2224.9, 5577.2, 53.9), label = 'Récolter',  progress = 6000 },
    { event = 'aurora:drugs:process', zone = vector3(2442.7, 4968.4, 43.7), label = 'Conditionner', progress = 5000 },
    { event = 'aurora:drugs:sell',    zone = vector3(-1172.1, -1571.6, 4.7), label = 'Vendre',   progress = 3000 },
}

CreateThread(function()
    while true do
        local sleep = 900
        local coords = GetEntityCoords(PlayerPedId())
        for _, z in ipairs(ZoneList) do
            if #(coords - z.zone) < 30.0 then
                sleep = 0
                if #(coords - z.zone) < 4.0 then
                    exports['core-ui-text']:Show('[E] ' .. z.label)
                    if IsControlJustReleased(0, 38) then
                        local ped = PlayerPedId()
                        TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_GARDENER_PLANT', 0, true)
                        exports['core-progress']:Start(z.label, z.progress, function(done)
                            ClearPedTasks(ped)
                            if done then TriggerServerEvent(z.event) end
                        end, true)
                    end
                end
                break
            end
        end
        Wait(sleep)
    end
end)
