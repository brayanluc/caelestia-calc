pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property string locale: {
        const envs = [
            Quickshell.env("LC_ALL"),
            Quickshell.env("LC_MESSAGES"),
            Quickshell.env("LANG"),
            Quickshell.env("LANGUAGE")
        ]
        for (let i = 0; i < envs.length; i++) {
            const v = envs[i]
            if (v !== undefined && v !== null && v.length > 0) {
                return v.split(":")[0].toLowerCase()
            }
        }
        return (Qt.locale().name || "en").toLowerCase()
    }

    readonly property bool isPt: locale.startsWith("pt")

    readonly property var strings: ({
        en: {
            copy: "Copy",
            copied: "Copied",
            history: "History",
            clear: "Clear",
            historyLimit: "History limit",
            emptyTitle: "No calculations yet",
            emptyHint: "Press = to save",
            error: "Error"
        },
        pt: {
            copy: "Copiar",
            copied: "Copiado",
            history: "Histórico",
            clear: "Limpar",
            historyLimit: "Limite salvo",
            emptyTitle: "Sem cálculos ainda",
            emptyHint: "Pressione = para salvar",
            error: "Erro"
        }
    })

    function t(key) {
        const dict = isPt ? strings.pt : strings.en
        return dict[key] !== undefined ? dict[key] : key
    }
}
