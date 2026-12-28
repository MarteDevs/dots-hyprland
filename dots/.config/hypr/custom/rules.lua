
-- Desenfoque detrás de la terminal: hyprland/rules.lua se lo quita a todas las ventanas
hl.window_rule({ match = { class = "^kitty$" }, no_blur = false })
