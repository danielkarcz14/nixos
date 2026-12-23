import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Sensors.Sensor {
        id: temperature
        sensorId: "cpu/all/averageTemperature"
        updateRateLimit: 2000
    }

    Sensors.Sensor {
        id: memory
        sensorId: "memory/physical/used"
        updateRateLimit: 2000
    }

    fullRepresentation: RowLayout {
        spacing: Kirigami.Units.largeSpacing
        Layout.minimumWidth: implicitWidth
        Layout.maximumWidth: implicitWidth

        Text {
            text: "CPU " + Math.round(temperature.value || 0) + " °C"
            color: Kirigami.Theme.textColor
            font: Kirigami.Theme.smallFont
        }

        Text {
            text: "RAM " + ((memory.value || 0) / 1073741824).toLocaleString(Qt.locale("cs_CZ"), "f", 1) + " GB"
            color: Kirigami.Theme.textColor
            font: Kirigami.Theme.smallFont
        }
    }
}
