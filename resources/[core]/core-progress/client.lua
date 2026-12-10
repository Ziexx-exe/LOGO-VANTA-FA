-- ============================================================
-- AURORA Progress — Client
-- exports['core-progress']:Start(label, duration, cb)
-- ============================================================

local active = false
local cancelled = false

function StartProgress(label, duration, cb, canCancel)
    if active then return false end
    active = true
    cancelled = false
    SendNUIMessage({ action = 'start', data = { label = label or 'En cours…', duration = duration or 3000 } })
    CreateThread(function()
        local start = GetGameTimer()
        local total = duration or 3000
        while active and GetGameTimer() - start < total do
            Wait(50)
            if cancelled then break end
            DisableControlAction(0, 24, true)  -- attaque
            DisableControlAction(0, 25, true)  -- visée
            DisableControlAction(0, 257, true) -- attaque 2
            if canCancel and IsControlJustPressed(0, 73) then -- X
                cancelled = true
            end
        end
        local ok = not cancelled and GetGameTimer() - start >= total
        SendNUIMessage({ action = 'stop' })
        active = false
        if cb then cb(ok) end
    end)
    return true
end
exports('Start', StartProgress)
exports('IsActive', function() return active end)
exports('Cancel', function() cancelled = true end)
