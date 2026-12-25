-- Пользовательские бинды Hyprland (подключается из hyprland.lua после dms/binds.lua).
--   dms/binds.lua      — дефолты DMS (`dms setup binds`), руками не править (перезаписывается).
--   dms/binds-user.lua — твои бинды и правки из GUI DMS (сохраняются при обновлениях).
--
-- Какие бинды здесь лучше править РУКАМИ, а не через GUI DMS:
--   - SUPER+C, SUPER+CTRL+F, SUPER+R, SUPER+SHIFT+S (Lua-функции)
--   - SUPER+[0-9], SUPER+CTRL+[0-9], SUPER+SHIFT+[0-9] (цикл for i = 1, 10)
-- GUI DMS при правке дописывает override/unbind в конец файла, а не меняет функцию/цикл.
-- Простые бинды (exec_cmd, focus, layout, XF86* и т.д.) можно спокойно менять в GUI.
-- Примечание: в Hyprland после ручной правки файла для обновления списка в GUI нужен `dms restart`.

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Core Applications (adapted from Niri)
hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd("dolphin"))
hl.bind(mainMod .. " + B",         hl.dsp.exec_cmd("yandex-browser-stable"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("~/Telegram/Telegram"))
hl.bind("XF86Calculator",          hl.dsp.exec_cmd("kcalc"))
hl.bind("F9",                      hl.dsp.exec_cmd("~/.config/hypr/scripts/wayland-ocr.sh"))

-- DMS Shell Integrations (Dux Shell)
hl.bind(mainMod .. " + space",          hl.dsp.exec_cmd("dms ipc call spotlight toggle"))
hl.bind(mainMod .. " + V",              hl.dsp.exec_cmd("dms ipc call clipboard toggle"))
hl.bind(mainMod .. " + N",              hl.dsp.exec_cmd("dms ipc call notifications toggle"))
hl.bind(mainMod .. " + SHIFT + N",      hl.dsp.exec_cmd("dms ipc call notepad toggle"))
hl.bind(mainMod .. " + M",              hl.dsp.exec_cmd("dms ipc call processlist focusOrToggle"))
hl.bind(mainMod .. " + X",              hl.dsp.exec_cmd("dms ipc call powermenu toggle"))
hl.bind(mainMod .. " + Y",              hl.dsp.exec_cmd("dms ipc call wallpaperCarousel toggle"))
hl.bind(mainMod .. " + SHIFT + right",  hl.dsp.exec_cmd("dms ipc call wallpaperCarousel cycleNext"))
hl.bind(mainMod .. " + SHIFT + left",   hl.dsp.exec_cmd("dms ipc call wallpaperCarousel cyclePrevious"))
hl.bind(mainMod .. " + ALT + L",        hl.dsp.exec_cmd("dms ipc call lock lock"))
hl.bind(mainMod .. " + O",              hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"))
hl.bind(mainMod .. " + SHIFT + Escape", hl.dsp.exec_cmd("dms ipc call hypr toggleBinds"))

-- Screenshots (interactive region, full screen, window)
-- `~` без кавычек: exec_cmd передаёт строку в sh, поэтому путь раскрывается shell'ом.
hl.bind("Print",              hl.dsp.exec_cmd("dms screenshot -d ~/Pictures/Screenshots"))
hl.bind("CTRL + Print",       hl.dsp.exec_cmd("dms screenshot full -d ~/Pictures/Screenshots"))
hl.bind("CTRL + ALT + Print", hl.dsp.exec_cmd("dms screenshot window -d ~/Pictures/Screenshots"))

-- Window Actions
hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
-- Править руками (Lua-функция), не через GUI DMS
hl.bind(mainMod .. " + C", function ()
    local win = hl.get_active_window()
    if not win then return end
    if win.floating then
        hl.dispatch(hl.dsp.window.center())
    else
        hl.dispatch(hl.dsp.layout("center"))
    end
end)
hl.bind(mainMod .. " + T",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen())
-- Maximize column to edges (like Niri maximize-window-to-edges, 100% column width)
-- Править руками (Lua-функция), не через GUI DMS
hl.bind(mainMod .. " + CTRL + F", function ()
    local win = hl.get_active_window()
    if not win then return end

    -- If window was in modal fullscreen, turn it off first
    if win.fullscreen and win.fullscreen ~= 0 then
        hl.dispatch(hl.dsp.window.fullscreen())
    end

    local mon = hl.get_active_monitor()
    local mon_w = (mon and mon.width) or 1920
    local win_w = (win.size and win.size.x) or 0

    if win_w > mon_w * 0.75 then
        hl.dispatch(hl.dsp.layout("colresize 0.5"))
    else
        hl.dispatch(hl.dsp.layout("colresize 1.0"))
    end
end)
hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("hyprctl dispatch dpms off"))
hl.bind("CTRL + ALT + Delete",     hl.dsp.exit())

-- Cycle preset column widths (like Niri switch-preset-column-width: 0.5 -> 0.33333 -> 0.66667)
-- Править руками (Lua-функция), не через GUI DMS
hl.bind(mainMod .. " + R", function ()
    local win = hl.get_active_window()
    if not win then return end
    local mon = hl.get_active_monitor()
    local mon_w = (mon and mon.width) or 1920
    local win_w = (win.size and win.size.x) or 0
    local ratio = win_w / mon_w

    if ratio < 0.42 then
        -- Currently ~0.33333 -> switch to 0.5
        hl.dispatch(hl.dsp.layout("colresize 0.5"))
    elseif ratio > 0.58 then
        -- Currently ~0.66667 (or 1.0) -> switch to 0.33333
        hl.dispatch(hl.dsp.layout("colresize 0.33333"))
    else
        -- Currently ~0.5 -> switch to 0.66667
        hl.dispatch(hl.dsp.layout("colresize 0.66667"))
    end
end)

-- Focus Navigation (Arrows & Vim keys)
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L",     hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + J",     hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + K",     hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + Tab",   hl.dsp.focus({ workspace = "previous" }))

-- Move Windows / Swap Columns (Arrows & Vim keys)
-- Left/Right: swap columns (like Niri move-column-left/right) instead of consume
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.layout("swapcol l"))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.layout("swapcol r"))
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + CTRL + H",     hl.dsp.layout("swapcol l"))
hl.bind(mainMod .. " + CTRL + L",     hl.dsp.layout("swapcol r"))
hl.bind(mainMod .. " + CTRL + J",     hl.dsp.window.move({ workspace = "+1" }))
hl.bind(mainMod .. " + CTRL + K",     hl.dsp.window.move({ workspace = "-1" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + CTRL + [0-9] (Niri style) or mainMod + SHIFT + [0-9]
-- Править руками (цикл for), не через GUI DMS
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + CTRL + " .. key,  hl.dsp.window.move({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special())

-- Править руками (Lua-функция), не через GUI DMS
hl.bind(mainMod .. " + SHIFT + S", function ()
    local win = hl.get_active_window()
    if not win then return end
    local ws = win.workspace
    if ws and (ws.special or (ws.id and ws.id < 0) or (ws.name and string.find(ws.name, "special"))) then
        -- Window is inside scratchpad: return it back to current regular workspace
        local mon = hl.get_active_monitor()
        local target_ws = (mon and mon.active_workspace and mon.active_workspace.id and mon.active_workspace.id > 0) and mon.active_workspace.id or 1
        hl.dispatch(hl.dsp.window.move({ workspace = target_ws }))
    else
        -- Window is on regular workspace: send it to special
        hl.dispatch(hl.dsp.window.move({ workspace = "special" }))
    end
end)

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move window across workspaces with mainMod + CTRL + scroll (from Niri)
hl.bind(mainMod .. " + CTRL + mouse_down", hl.dsp.window.move({ workspace = "+1" }))
hl.bind(mainMod .. " + CTRL + mouse_up",   hl.dsp.window.move({ workspace = "-1" }))

-- Scroll horizontally through windows (columns) with mainMod + SHIFT + scroll (from Niri)
hl.bind(mainMod .. " + SHIFT + mouse_down", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + mouse_up",   hl.dsp.focus({ direction = "left" }))

-- Move column left/right with mainMod + CTRL + SHIFT + scroll (from Niri)
hl.bind(mainMod .. " + CTRL + SHIFT + mouse_down", hl.dsp.layout("swapcol r"))
hl.bind(mainMod .. " + CTRL + SHIFT + mouse_up",   hl.dsp.layout("swapcol l"))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 10%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 10%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +10%"),                         { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 10%-"),                         { locked = true, repeating = true })

-- Media player controls (playerctl)
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.bind("XF86PowerOff",   hl.dsp.exec_cmd("dms ipc call powermenu toggle"), { locked = true })
