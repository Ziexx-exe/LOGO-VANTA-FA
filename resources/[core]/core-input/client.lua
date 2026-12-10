-- ============================================================
-- AURORA Input — Client
-- local ok, value = exports['core-input']:Show({ title = 'Montant', placeholder = '0', type = 'number' })
-- ============================================================

local pending = nil

function ShowInput(options)
    if pending then return false, nil end
    pending = promise.new()
    options = options or {}
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        data = {
            title = options.title or 'Saisie',
            subtitle = options.subtitle or '',
            placeholder = options.placeholder or '',
            type = options.type or 'text',
            max = options.max or 256,
            button = options.button or 'Valider',
        },
    })
    local result = Citizen.Await(pending)
    return result.ok, result.value
end
exports('Show', ShowInput)

RegisterNUICallback('submit', function(data, cb)
    if pending then
        local value = tostring(data.value or ''):sub(1, 256)
        PromiseResolve(pending, { ok = value ~= '', value = value })
        pending = nil
    end
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    if pending then
        PromiseResolve(pending, { ok = false, value = nil })
        pending = nil
    end
    SetNuiFocus(false, false)
    cb('ok')
end)
