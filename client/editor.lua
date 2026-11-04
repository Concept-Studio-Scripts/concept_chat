-- Chat editor (/editchat): theme and colours, style, tabs, place, size, fade, rows and width, with the real chat as the preview.
-- Works like concept_ui's /editui: "Save for me" keeps it on this PC, "Save for everyone" (admins) goes to
-- the server's chat_settings.json. Esc or Cancel drops the changes.

local C = CC.Client
local editing = false
local admin = false

local function stop()
    if not editing then return end
    editing = false
    SetNuiFocus(false, false)
    C.applySettings() -- drop the preview
end

local function notice(text)
    C.addMessage({ args = { '^5' .. text } })
end

RegisterNetEvent('concept_chat:openEditor', function(isAdmin)
    if editing or not C.isActive() or IsPauseMenuActive() then return end
    if IsNuiFocused() and not C.isOpen() then return end -- another script's window has the mouse
    editing = true
    admin = isAdmin == true
    C.setOpen(false)
    SetNuiFocus(true, true)
    C.send('editor', {
        show = true,
        settings = C.effective(),
        -- Reset goes back to config.lua for admins, to the server's defaults for players
        base = admin and C.defaults() or C.serverLook(),
        admin = admin,
        personal = Config.PlayerSettings ~= false,
        text = CC.Text.editor,
        tabs = CC.Text.tabs,
    })
    CreateThread(function()
        while editing do
            Wait(250)
            if IsPauseMenuActive() then
                C.send('editor', { show = false })
                stop()
            end
        end
    end)
end)

RegisterNUICallback('editorSave', function(data, cb)
    cb({})
    if not editing then return end
    local s = CC.CleanSettings(type(data) == 'table' and data.settings)
    editing = false
    SetNuiFocus(false, false)
    local tx = CC.Text.editor or {}
    if data.scope == 'all' then
        if not admin then return C.applySettings() end
        -- the server checks the permission again, then sends the new defaults to everyone
        C.setPlayerSettings(nil)
        TriggerServerEvent('concept_chat:saveSettings', s)
        return
    end
    if Config.PlayerSettings == false then return C.applySettings() end
    -- same as the server's defaults: keep following them
    C.setPlayerSettings(not CC.SameSettings(s, C.serverLook()) and s or nil)
    notice(tx.savedMine or 'Chat settings saved for you.')
end)

RegisterNUICallback('editorClose', function(_, cb)
    cb({})
    stop()
end)

RegisterNetEvent('concept_chat:editorSaved', function()
    notice((CC.Text.editor or {}).saved or 'Chat settings saved for everyone.')
end)

-- the page reloaded (a resolution change): it starts without the editor
C.onPageReload = function()
    if editing then
        editing = false
        SetNuiFocus(false, false)
    end
end

C.isEditing = function() return editing end
