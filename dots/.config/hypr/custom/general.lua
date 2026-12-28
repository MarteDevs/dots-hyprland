

-- Keyboard: latam everywhere, US only on the external Evision AK820
hl.config({ input = { kb_layout = "latam", numlock_by_default = true, accel_profile = "flat" } })
for _, name in ipairs({ "evision-ak820", "evision-ak820-keyboard" }) do
    hl.device({ name = name, kb_layout = "us" })
end

-- Monitors: automatic scale, as in the previous CachyOS config
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Portátil: escala 1.25 (se ve más pequeño que con 1.5)
hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1.25 })

-- Animaciones tipo Mac: arrancan rápido y frenan con suavidad, sin rebote
hl.curve("macSuave", { type = "bezier", points = {{0.32, 0.72}, {0, 1}} })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 1.8, bezier = "macSuave", style = "popin 85%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.2, bezier = "macSuave" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "macSuave", style = "popin 90%" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.2, bezier = "macSuave" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2.2, bezier = "macSuave", style = "slide" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "macSuave", style = "slide" })

-- Borde de la ventana activa: se ve de un vistazo dónde se escribe (el color sale del fondo, plantilla de matugen)
hl.config({ general = { border_size = 2 } })
