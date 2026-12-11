-- ============================================================
-- AURORA Menu Engine — Client
-- API : exports['core-menu']:Open({ ... }) / Close() / IsOpen()
-- Navigation : flèches ▲▼◀▶ + Entrée + Retour arrière
-- ============================================================

local isOpen = false
local onSelect = nil
local onChange = nil
local currentItems = {}

local function SetOpen(state)
    isOpen = state
    SetNuiFocus(state, state)
    if not state then
        currentItems = {}
        onSelect = nil
        onChange = nil
    end
end

--- Ouvre un menu navigable aux flèches.
-- cfg = {
--   title = 'MENU JOUEUR', kicker = 'AURORA', subtitle = 'texte secondaire',
--   items = {
--     { id='x', label='...', icon='✦', desc='...', type='button'|'list'|'toggle'|'slider'|'separator',
--       values={...}, index=1, min=0, max=100, step=1, value=0, danger=true, disabled=true, keepOpen=true },
--   },
--   onSelect = function(item, value) end,
--   onChange = function(item, value) end,
-- }
exports('Open', function(cfg)
    if isOpen then return end
    if type(cfg) ~= 'table' or type(cfg.items) ~= 'table' or #cfg.items == 0 then return end
    onSelect = type(cfg.onSelect) == 'function' and cfg.onSelect or nil
    onChange = type(cfg.onChange) == 'function' and cfg.onChange or nil
    currentItems = cfg.items
    SetOpen(true)
    SendNUIMessage({
        action = 'open',
        title = cfg.title,
        kicker = cfg.kicker,
        subtitle = cfg.subtitle,
        items = cfg.items,
    })
end)

exports('Close', function()
    if not isOpen then return end
    SetOpen(false)
    SendNUIMessage({ action = 'close' })
end)

exports('IsOpen', function() return isOpen end)

RegisterNUICallback('select', function(data, cb)
    local item = type(data.item) == 'table' and data.item or nil
    local cbFn = onSelect
    if item and item.keepOpen then
        if cbFn then
            CreateThread(function() cbFn(item, data.value) end)
        end
    else
        SetOpen(false)
        SendNUIMessage({ action = 'close' })
        if cbFn and item then
            CreateThread(function() cbFn(item, data.value) end)
        end
    end
    cb('ok')
end)

RegisterNUICallback('change', function(data, cb)
    if onChange and type(data.id) == 'string' then
        for _, it in ipairs(currentItems) do
            if it.id == data.id then
                CreateThread(function() onChange(it, data.value, data.index) end)
                break
            end
        end
    end
    cb('ok')
end)

RegisterNUICallback('back', function(data, cb)
    local level = tonumber(data and data.level) or 0
    if level == 0 then
        SetOpen(false)
    end
    cb('ok')
end)
