hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

-- Abrir apps: Super + Alt + letra
for _, app in ipairs({
    { "C", "google-chrome", "Chrome" },
    { "V", "com.microsoft.VSCode", "VS Code" },
    { "D", "discord", "Discord" },
    { "O", "obsidian", "Obsidian" },
    { "J", "steam", "Steam (juegos)" },
    { "I", "com.anthropic.Claude", "Claude (IA)" },
}) do
    hl.bind("SUPER + ALT + " .. app[1], hl.dsp.exec_cmd("gtk-launch " .. app[2]), { description = "App: " .. app[3] })
end
