
-- Desenfoque detrás de la terminal: hyprland/rules.lua se lo quita a todas las ventanas
hl.window_rule({ match = { class = "^kitty$" }, no_blur = false })

-- Ventanita flotante de Chrome (Meet): trae su propia sombra invisible y el borde quedaba separado de ella.
-- Con opacidad 1, Hyprland la cree opaca y deja la página vieja alrededor; 0.999 no se nota y lo evita
hl.window_rule({ match = { class = "^google-chrome$", float = true, initial_title = "negative:.*Google Chrome$" }, border_size = 0, no_shadow = true, opacity = 0.999 })
