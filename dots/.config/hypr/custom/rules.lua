
-- Desenfoque detrás de la terminal: hyprland/rules.lua se lo quita a todas las ventanas
hl.window_rule({ match = { class = "^kitty$" }, no_blur = false })

-- Ventanita flotante de Chrome (Meet): trae su propia sombra invisible y el borde quedaba separado de ella.
-- Con opacidad 1, Hyprland la cree opaca y deja la página vieja alrededor; 0.999 no se nota y lo evita
hl.window_rule({ match = { class = "^google-chrome$", float = true, initial_title = "negative:.*Google Chrome$" }, border_size = 0, no_shadow = true, opacity = 0.999 })

-- Barrita «… está compartiendo …» de Chrome: su botón «Ocultar» pide minimizar y Hyprland lo ignora sin avisar.
-- Se abre ya guardada; para verla: hyprctl dispatch 'hl.dsp.workspace.toggle_special("compartir")'
hl.window_rule({ match = { title = ".*está compartiendo (una ventana|tu pantalla).*" }, float = true, workspace = "special:compartir silent" })
