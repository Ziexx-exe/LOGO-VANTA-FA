-- ============================================================
-- AURORA Context Menu — Client
-- ALT + clic droit → menu contextuel dynamique
-- ============================================================

local isOpen = false
local currentTarget = nil
local Providers = {} -- extensions dynamiques (métiers, gangs, objets…)

-- Raycast depuis la caméra pour détecter la cible
local function RaycastFromCamera()
    local ped = PlayerPedId()
    local camCoords = GetGameplayCamCoord()
    local direction = GetGameplayCamRot(2)
    local dirVector = RotToDir(direction)
    local destination = camCoords + dirVector * 8.0
    local handle = StartExpensiveSynchronousShapeTestLosProbe(camCoords, destination, -1, ped, 4)
    local _, hit, endCoords, _, entity = GetShapeTestResult(handle)
    return hit == 1, endCoords, entity
end

function RotToDir(rot)
    local z = math.rad(rot.z)
    local x = math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

local function GetTargetPlayer(entity)
    if DoesEntityExist(entity) and IsEntityAPed(entity) and IsPedAPlayer(entity) then
        local targetId = NetworkGetPlayerIndexFromPed(entity)
        if targetId ~= PlayerId() then return NetworkGetPlayerIndexFromPed(entity) end
    end
    return nil
end

local function BuildItems(target)
    local items = {}
    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)

    if target.type == 'player' then
        local ped = GetPlayerPed(target.id)
        local name = GetPlayerName(target.id) or 'Joueur'
        items[#items + 1] = { label = 'Interagir avec ' .. name, type = 'header' }
        items[#items + 1] = { label = 'Donner une carte d\'identité', icon = 'id', event = 'aurora:context:giveId', data = { target = target.id } }
        items[#items + 1] = { label = 'Consulter les informations', icon = 'info', event = 'aurora:context:playerInfo', data = { target = target.id } }
        items[#items + 1] = { label = 'Donner de l\'argent', icon = 'cash', event = 'aurora:context:giveMoney', data = { target = target.id } }
        items[#items + 1] = { label = 'Menotter / Démenotter', icon = 'cuff', event = 'aurora:context:cuff', data = { target = target.id }, permission = 'police.cuff' }
        items[#items + 1] = { label = 'Fouiller', icon = 'search', event = 'aurora:context:search', data = { target = target.id }, permission = 'police.search' }
        items[#items + 1] = { label = 'Escorter / Relâcher', icon = 'escort', event = 'aurora:context:escort', data = { target = target.id }, permission = 'police.cuff' }
        items[#items + 1] = { label = 'Porter', icon = 'carry', event = 'aurora:context:carry', data = { target = target.id } }
    elseif target.type == 'vehicle' then
        local plate = GetVehicleNumberPlateText(target.entity)
        items[#items + 1] = { label = 'Véhicule — ' .. plate:sub(1, 8), type = 'header' }
        items[#items + 1] = { label = 'Verrouiller / Déverrouiller', icon = 'lock', event = 'aurora:context:lockVehicle', data = { entity = VehToNet(target.entity) } }
        items[#items + 1] = { label = 'Ouvrir le coffre', icon = 'trunk', event = 'aurora:context:trunk', data = { plate = plate, entity = VehToNet(target.entity) } }
        items[#items + 1] = { label = 'Ouvrir le capot', icon = 'hood', event = 'aurora:context:hood', data = { entity = VehToNet(target.entity) } }
    elseif target.type == 'object' then
        items[#items + 1] = { label = 'Objet à proximité', type = 'header' }
        items[#items + 1] = { label = 'Inspecter', icon = 'search', event = 'aurora:context:inspectObject', data = { entity = ObjToNet(target.entity) } }
    end

    -- Providers dynamiques (métiers, gangs, custom)
    for _, provider in ipairs(Providers) do
        local extra = provider(target)
        if extra then
            for _, item in ipairs(extra) do items[#items + 1] = item end
        end
    end
    return items
end

local function OpenMenu()
    if isOpen then return end
    local hit, endCoords, entity = RaycastFromCamera()
    if not hit then return end

    local targetType, targetId, targetEntity = nil, nil, 0
    local targetPlayer = GetTargetPlayer(entity)
    if targetPlayer then
        targetType, targetId, targetEntity = 'player', targetPlayer, entity
    elseif DoesEntityExist(entity) and IsEntityAVehicle(entity) then
        targetType, targetEntity = 'vehicle', entity
    elseif DoesEntityExist(entity) and not IsEntityAPed(entity) then
        targetType, targetEntity = 'object', entity
    end
    if not targetType then return end

    local items = BuildItems({ type = targetType, id = targetId, entity = targetEntity, coords = endCoords })
    if #items == 0 then return end

    currentTarget = { type = targetType, id = targetId, entity = targetEntity }
    isOpen = true
    SetNuiFocus(true, true)
    SetCursorLocation(0.5, 0.5)
    SendNUIMessage({ action = 'open', data = { items = items } })
end

local function CloseMenu()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- Détection ALT + clic droit (boucle légère : ne s'active qu'à la pression)
CreateThread(function()
    while true do
        Wait(0)
        if IsControlPressed(0, 19) and IsDisabledControlJustPressed(0, 25) then -- ALT + RMB
            OpenMenu()
        end
    end
end)

RegisterNUICallback('select', function(data, cb)
    CloseMenu()
    local item = data.item
    if item and item.event then
        if item.permission and not exports['core-framework']:HasPermission(item.permission) then
            exports['core-notifications']:Notify({ title = 'Accès refusé', text = 'Permission insuffisante.', type = 'error' })
        else
            TriggerEvent(item.event, item.data or {})
        end
    end
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    CloseMenu()
    cb('ok')
end)

-- API pour les autres ressources
exports('RegisterProvider', function(fn)
    if type(fn) == 'function' then Providers[#Providers + 1] = fn end
end)
exports('Open', function(items)
    if isOpen then return end
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', data = { items = items or {} } })
end)
exports('Close', CloseMenu)
exports('IsOpen', function() return isOpen end)
