import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property var battery: power.data["Battery"] || {}
    readonly property int percent: battery["Percent"] || 0
    readonly property bool charging: battery["State"] === "Charging"
    readonly property bool low: percent <= 15 && !charging

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: percent + " %"
    toolTipSubText: charging ? "Nabíjí se" : "Na baterii"

    P5Support.DataSource {
        id: power
        engine: "powermanagement"
        connectedSources: ["Battery"]
    }

    fullRepresentation: RowLayout {
        spacing: 5
        Layout.minimumWidth: implicitWidth
        Layout.maximumWidth: implicitWidth

        Item {
            implicitWidth: 20
            implicitHeight: 10

            Rectangle {
                id: body
                width: 18
                height: 10
                radius: 2.5
                color: "transparent"
                border.width: 1
                border.color: Kirigami.Theme.textColor

                Rectangle {
                    x: 2
                    y: 2
                    height: parent.height - 4
                    width: Math.max(1, (parent.width - 4) * root.percent / 100)
                    radius: 1
                    color: root.low ? Kirigami.Theme.negativeTextColor
                         : root.charging ? Kirigami.Theme.positiveTextColor
                         : Kirigami.Theme.textColor
                }
            }

            Rectangle {
                anchors.left: body.right
                anchors.leftMargin: 1
                anchors.verticalCenter: body.verticalCenter
                width: 1.5
                height: 4
                color: Kirigami.Theme.textColor
            }
        }

        Text {
            text: root.percent + " %"
            color: root.low ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            font: Kirigami.Theme.smallFont
        }
    }
}
