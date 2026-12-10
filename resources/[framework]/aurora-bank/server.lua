-- ============================================================
-- AURORA Banque — Serveur
-- ============================================================

local function GetPlayer(src) return exports['core-framework']:GetPlayer(src) end

exports('LogTransaction', function(characterId, txType, amount, balanceAfter, label)
    MySQL.insert('INSERT INTO bank_transactions (character_id, type, amount, balance_after, label) VALUES (?, ?, ?, ?, ?)', {
        characterId, txType, amount, balanceAfter, (label or ''):sub(1, 128),
    })
end)

local function GetHistory(characterId)
    return MySQL.query.await('SELECT type, amount, balance_after, label, created_at FROM bank_transactions WHERE character_id = ? ORDER BY id DESC LIMIT 25', { characterId })
end

local function OpenBank(src)
    local p = GetPlayer(src)
    if not p then return end
    TriggerClientEvent('aurora:bank:show', src, {
        balance = p.bank,
        cash = p.cash,
        history = GetHistory(p.characterId),
        bills = MySQL.query.await('SELECT id, sender_name, amount, reason FROM bills WHERE character_id = ? AND paid = 0', { p.characterId }),
    })
end

-- Points de banque (zones client qui déclenchent l'ouverture)
RegisterNetEvent('aurora:bank:open', function()
    local src = source
    OpenBank(src)
end)

RegisterNetEvent('aurora:bank:deposit', function(amount)
    local src = source
    local p = GetPlayer(src)
    amount = math.floor(tonumber(amount) or 0)
    if not p or amount <= 0 or amount > 500000 then return end
    if not p:RemoveMoney('cash', amount, 'Dépôt banque') then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Banque', text = 'Espèces insuffisantes.', type = 'error' })
    end
    p:AddMoney('bank', amount, 'Dépôt banque')
    exports['aurora-bank']:LogTransaction(p.characterId, 'deposit', amount, p.bank, 'Dépôt')
    exports['core-logs']:Log('money', {
        title = 'Dépôt',
        description = ('%s [ID %d] a déposé %s'):format(p:GetName(), src, FormatMoney(amount)),
        player = { name = p:GetName(), id = src, license = p.license },
    })
    OpenBank(src)
end)

RegisterNetEvent('aurora:bank:withdraw', function(amount)
    local src = source
    local p = GetPlayer(src)
    amount = math.floor(tonumber(amount) or 0)
    if not p or amount <= 0 or amount > 500000 then return end
    if not p:RemoveMoney('bank', amount, 'Retrait banque') then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Banque', text = 'Solde insuffisant.', type = 'error' })
    end
    p:AddMoney('cash', amount, 'Retrait banque')
    exports['aurora-bank']:LogTransaction(p.characterId, 'withdraw', -amount, p.bank, 'Retrait')
    exports['core-logs']:Log('money', {
        title = 'Retrait',
        description = ('%s [ID %d] a retiré %s'):format(p:GetName(), src, FormatMoney(amount)),
        player = { name = p:GetName(), id = src, license = p.license },
    })
    OpenBank(src)
end)

RegisterNetEvent('aurora:bank:transfer', function(targetCharId, amount)
    local src = source
    local p = GetPlayer(src)
    amount = math.floor(tonumber(amount) or 0)
    local t = exports['core-framework']:GetPlayerByCharacter(tonumber(targetCharId))
    if not t then
        -- Accepte aussi l'ID serveur du joueur
        local targetSrc = tonumber(targetCharId)
        if targetSrc and exports['core-framework']:IsLoaded(targetSrc) then
            local charId = exports['core-framework']:GetCharacterId(targetSrc)
            t = exports['core-framework']:GetPlayerByCharacter(charId)
        end
    end
    if not p or not t or amount <= 0 or amount > 500000 then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Banque', text = 'Destinataire introuvable ou montant invalide.', type = 'error' })
    end
    if not p:RemoveMoney('bank', amount, ('Virement à %s'):format(t:GetName())) then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Banque', text = 'Solde insuffisant.', type = 'error' })
    end
    t:AddMoney('bank', amount, ('Virement de %s'):format(p:GetName()))
    exports['aurora-bank']:LogTransaction(p.characterId, 'transfer', -amount, p.bank, ('Virement → %s'):format(t:GetName()))
    exports['aurora-bank']:LogTransaction(t.characterId, 'transfer', amount, t.bank, ('Virement ← %s'):format(p:GetName()))
    TriggerClientEvent('aurora:client:notify', tonumber(src), { title = 'Virement', text = ('%s envoyés à %s'):format(FormatMoney(amount), t:GetName()), type = 'success' })
    exports['core-logs']:Log('money', {
        title = 'Virement',
        description = ('%s [ID %d] → %s [ID %d] : %s'):format(p:GetName(), src, t:GetName(), t.source, FormatMoney(amount)),
        player = { name = p:GetName(), id = src, license = p.license },
    })
    OpenBank(src)
end)

-- Factures
RegisterNetEvent('aurora:bank:payBill', function(billId)
    local src = source
    local p = GetPlayer(src)
    billId = tonumber(billId)
    if not p or not billId then return end
    local bill = MySQL.single.await('SELECT * FROM bills WHERE id = ? AND character_id = ? AND paid = 0', { billId, p.characterId })
    if not bill then return end
    if not p:RemoveMoney('bank', bill.amount, ('Facture %s'):format(bill.reason)) then
        return TriggerClientEvent('aurora:client:notify', src, { title = 'Facture', text = 'Solde insuffisant.', type = 'error' })
    end
    MySQL.update.await('UPDATE bills SET paid = 1 WHERE id = ?', { billId })
    exports['aurora-bank']:LogTransaction(p.characterId, 'bill', -bill.amount, p.bank, ('Facture %s'):format(bill.reason))
    TriggerClientEvent('aurora:client:notify', src, { title = 'Facture', text = ('Facture de %s payée.'):format(FormatMoney(bill.amount)), type = 'success' })
    OpenBank(src)
end)

-- Création de facture (sociétés / joueurs) : export public
exports('CreateBill', function(characterId, senderName, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 or amount > 500000 then return false end
    MySQL.insert('INSERT INTO bills (character_id, sender_type, sender_name, amount, reason) VALUES (?, ?, ?, ?, ?)', {
        characterId, 'society', (senderName or 'État'):sub(1, 64), amount, (reason or ''):sub(1, 128),
    })
    local src = exports['core-framework']:GetPlayerByCharacter(characterId)
    if src then
        TriggerClientEvent('aurora:client:notify', src, { title = 'Nouvelle facture', text = ('%s : %s'):format(senderName or 'État', FormatMoney(amount)), type = 'warning' })
    end
    return true
end)
