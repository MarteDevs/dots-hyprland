import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.services
import qs.modules.common

// Enciende o apaga ~/.local/bin/compartir-audio: el sonido de una aplicación junto a la pantalla compartida en Meet
QuickToggleModel {
    name: "Audio en llamada"
    toggled: Pipewire.nodes.values.some(node => node.name === "audio_del_pc")
    statusText: toggled ? "Compartiendo" : "Apagado"
    icon: "speaker_phone"
    tooltipText: "Compartir el sonido de una aplicación en la llamada"

    mainAction: () => {
        GlobalStates.sidebarRightOpen = false; // El menú para elegir la aplicación necesita el teclado
        Quickshell.execDetached([`${Quickshell.env("HOME")}/.local/bin/compartir-audio`]);
    }
}
