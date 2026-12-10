-- ============================================================
-- AURORA Activities — Client
-- Zones d'activité (E pour agir, progression, animations)
-- ============================================================

local Activities = exports['aurora-activities']:GetActivities()

CreateThread(function()
    while true do
        local sleep = 900
        local coords = GetEntityCoords(PlayerPedId())
        local data = exports['core-framework']:GetPlayerData()
        if data then
            for jobName, act in pairs(Activities) do
                if data.job.name == jobName then
                    for kind, info in pairs(act) do
                        if #(coords - info.zone) < 30.0 then
                            sleep = 0
                            if #(coords - info.zone) < 4.0 then
                                local verb = kind == 'harvest' and 'Récolter' or (kind == 'process' and 'Transformer' or 'Vendre')
                                exports['core-ui-text']:Show('[E] ' .. verb .. ' — ' .. info.label)
                                if IsControlJustReleased(0, 38) then
                                    local anim = kind == 'harvest' and 'anim@gangops@facility@servers@bodysearch@' or 'amb@prop_human_parking_meter@male@base'
                                    local animName = kind == 'harvest' and 'player_search' or 'base'
                                    local ped = PlayerPedId()
                                    TaskStartScenarioInPlace(ped, kind == 'harvest' and 'WORLD_HUMAN_HAMMERING' or 'PROP_HUMAN_BUM_BIN', 0, true)
                                    exports['core-progress']:Start(verb, kind == 'sell' and 2000 or 5000, function(done)
                                        ClearPedTasks(ped)
                                        if done then
                                            TriggerServerEvent('aurora:activities:' .. kind, jobName)
                                        end
                                    end)
                                end
                            end
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)
