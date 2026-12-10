-- ============================================================
-- AURORA Shops — Client
-- ============================================================

local ShopPoints = {
    { name = 'grocery', label = 'Épicerie 24/7', coords = vector3(24.4, -1346.7, 29.5) },
    { name = 'grocery', label = 'Épicerie Sandy Shores', coords = vector3(1728.8, 6415.3, 35.0) },
}

local function BuyFlow(shopName)
    local ok, value = exports['core-input']:Show({
        title = 'Boutique',
        subtitle = 'Format : item quantité (ex : water 2)',
        placeholder = 'water 2',
    })
    if not ok or not value then return end
    local item, qty = value:match('^(%S+)%s+(%d+)$')
    if not item then item, qty = value:match('^(%S+)$'), '1' end
    if item and qty then
        TriggerServerEvent('aurora:shop:buy', shopName, item:lower(), tonumber(qty))
    end
end

CreateThread(function()
    while true do
        local sleep = 900
        local coords = GetEntityCoords(PlayerPedId())
        for _, shop in ipairs(ShopPoints) do
            if #(coords - shop.coords) < 25.0 then
                sleep = 0
                if #(coords - shop.coords) < 2.5 then
                    exports['core-ui-text']:Show('[E] ' .. shop.label)
                    if IsControlJustReleased(0, 38) then
                        BuyFlow(shop.name)
                    end
                end
                break
            end
        end
        Wait(sleep)
    end
end)
