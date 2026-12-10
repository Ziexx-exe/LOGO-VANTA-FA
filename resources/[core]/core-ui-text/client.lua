-- ============================================================
-- AURORA UI Text — affichage de texte contextuel natif
-- exports['core-ui-text']:Show('[E] Action') / Hide()
-- ============================================================

local active = false

function ShowText(text)
    active = true
    CreateThread(function()
        while active do
            Wait(0)
            SetTextComponentFormat('STRING')
            AddTextComponentString(text)
            DisplayHelpTextFromStringLabel(0, 0, 1, -1)
        end
    end)
end
exports('Show', ShowText)

function HideText()
    active = false
end
exports('Hide', HideText)
