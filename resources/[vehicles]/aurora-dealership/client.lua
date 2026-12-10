-- ============================================================
-- AURORA Dealership — Client
-- ============================================================

local Dealer = { coords = vector3(-56.8, -1096.6, 26.4), label = 'Concession Premium' }
local Catalog = {}
local testVehicle = nil

local function Normalize(plate) return (plate or ''):gsub('%s+$', '') end

RegisterNetEvent('aurora:dealer:catalogData', function(data)
    Catalog = data or {}
    local lines = {}
    for _, c in ipairs(Catalog) do
        lines[#lines + 1] = ('%s (%s) — %s'):format(c.label, c.category, FormatMoney(c.price))
    end
    exports['core-notifications']:Notify({
        title = 'Concession',
        text = 'Catalogue : ' .. table.concat(lines, ' • '),
        type = 'info', duration = 12000,
    })
end)

RegisterNetEvent('aurora:dealer:testdriveEnd', function()
    if testVehicle and DoesEntityExist(testVehicle) then
        DeleteVehicle(testVehicle)
        testVehicle = nil
    end
end)

-- Essai routier : le client demande un modèle temporaire
local function TestDrive(model)
    if testVehicle and DoesEntityExist(testVehicle) then DeleteVehicle(testVehicle) end
    local hash = GetHashKey(model)
    if not IsModelInCdimage(hash) then return end
    RequestModel(hash)
    local timeout = GetGameTimer() + 8000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(50) end
    if not HasModelLoaded(hash) then return end
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    testVehicle = CreateVehicle(hash, coords.x, coords.y, coords.z, GetEntityHeading(ped), true, false)
    SetVehicleNumberPlateText(testVehicle, 'TEST0001')
    SetPedIntoVehicle(ped, testVehicle, -1)
    exports['core-notifications']:Notify({ title = 'Essai', text = 'Essai en cours — le véhicule disparaîtra à l\'achat.', type = 'info' })
end

RegisterCommand('dealer', function()
    local ped = PlayerPedId()
    if #(GetEntityCoords(ped) - Dealer.coords) > 20.0 then
        return exports['core-notifications']:Notify({ title = 'Concession', text = 'Rends-toi à la concession.', type = 'error' })
    end
    TriggerServerEvent('aurora:dealer:catalog')
end, false)

CreateThread(function()
    while true do
        local sleep = 900
        local coords = GetEntityCoords(PlayerPedId())
        if #(coords - Dealer.coords) < 25.0 then
            sleep = 0
            if #(coords - Dealer.coords) < 8.0 then
                exports['core-ui-text']:Show('[E] Concession — /dealer pour le catalogue')
                if IsControlJustReleased(0, 38) then
                    TriggerServerEvent('aurora:dealer:catalog')
                end
            end
        end
        Wait(sleep)
    end
end)
