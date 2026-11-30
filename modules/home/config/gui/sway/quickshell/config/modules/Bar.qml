pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland

import qs.components
import qs.components.controlGroup
import qs.components.ui
import qs.data

Scope {
    Variants {
        model: Quickshell.screens // one bar per screen

        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }

            // the window is bigger than the bar (`body`) so the glow has room, the space around it
            // is the margin; only the bar itself reserves space and takes input
            implicitHeight: Theme.barMargin + Theme.barHeight + Theme.glowPad
            exclusiveZone: Theme.barMargin + Theme.barHeight
            mask: Region { item: body }
            color: "transparent"
            WlrLayershell.namespace: "quickshell-bar"

            // x of the cursor while it is over the bar (-1 otherwise), see BarPopup.bridgeHovered
            readonly property real hoverX: barHover.hovered ? barHover.point.position.x : -1
            HoverHandler { id: barHover }

            // keep-awake, toggled by the "Awake" tile in the control popup
            IdleInhibitor {
                window: bar
                enabled: ShellState.idleInhibit
            }

            Rectangle {
                id: body
                anchors { top: parent.top; left: parent.left; right: parent.right; margins: Theme.barMargin }
                height: Theme.barHeight
                radius: Theme.radius
                color: Theme.base

                Glow { }

                Workspaces {
                    monitorName: bar.modelData.name
                    anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
                }

                Clock {
                    anchors.centerIn: parent
                }

                // tray | volume, network, notifications, battery (click for the control popup)
                RowLayout {
                    anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
                    spacing: 18

                    Tray { id: tray }
                    Separator { vertical: true; visible: tray.visible }
                    ControlGroup { }
                }
            }
        }
    }
}
