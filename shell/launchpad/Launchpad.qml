import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import qs.services
import qs.widgets

// Launchpad: every app in a grid of pages. Type to search, Enter opens the
// first result, Esc or a click on empty space closes it. Drag an app onto
// the dock to keep it there.
LazyLoader {
    active: ShellState.launchpadOpen

    PanelWindow {
        id: win

        screen: ShellState.screenByName(ShellState.overlayScreen)
        anchors { top: true; bottom: true; left: true; right: true }
        // Stays clear of the menu bar and dock, so the dock is there to drop on.
        exclusionMode: ExclusionMode.Normal
        color: "transparent"

        WlrLayershell.namespace: "feathershell-launchpad"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        BackgroundEffect.blurRegion: Region { item: backdrop }

        // While an app is dragged out, let the pointer through to the dock.
        mask: ShellState.launchpadDragging ? noInput : null
        Region { id: noInput }

        readonly property int columns: width > 1400 ? 7 : width > 1000 ? 6 : 5
        readonly property int rows: height > 800 ? 5 : 4
        readonly property int perPage: columns * rows
        readonly property real iconSize: Math.min(88, Math.max(56, height / 11))

        readonly property bool searching: search.text.trim().length > 0
        readonly property var appList: searching ? Apps.search(search.text) : Apps.all
        readonly property int pageCount: Math.max(1, Math.ceil(appList.length / perPage))
        property int page: 0
        onAppListChanged: page = 0

        function close() { ShellState.launchpadOpen = false; }
        function launch(entry) {
            close();
            Apps.launch(entry);
        }
        function goTo(p) { page = Math.max(0, Math.min(pageCount - 1, p)); }

        Rectangle {
            id: backdrop
            anchors.fill: parent
            color: Theme.dark ? Qt.rgba(0, 0, 0, 0.45) : Qt.rgba(1, 1, 1, 0.25)
            opacity: content.opacity
        }

        Item {
            id: content
            anchors.fill: parent
            opacity: ShellState.launchpadDragging ? 0 : 1
            scale: 1
            Behavior on opacity { NumberAnimation { duration: Theme.anim } }
            Component.onCompleted: openAnim.start()
            ParallelAnimation {
                id: openAnim
                NumberAnimation { target: content; property: "opacity"; from: 0; to: 1; duration: Theme.anim; easing.type: Easing.OutCubic }
                NumberAnimation { target: content; property: "scale"; from: 1.06; to: 1; duration: Theme.anim; easing.type: Easing.OutCubic }
            }

            // Empty space: click closes, horizontal swipe changes page.
            TapHandler { onTapped: win.close() }
            DragHandler {
                id: swipe
                target: null
                yAxis.enabled: false
                onActiveChanged: if (!active) {
                    const dx = translation.x;
                    if (dx < -60) win.goTo(win.page + 1);
                    else if (dx > 60) win.goTo(win.page - 1);
                }
            }
            // Scrolling turns the page. Wheel only: clicks go to the tiles.
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                property real acc: 0
                property real turnedAt: 0
                onWheel: e => {
                    // Mouse wheels send 120 per notch; touchpads send small steps.
                    // One page per gesture: ignore the rest of a swipe for a moment.
                    const now = Date.now();
                    if (now - turnedAt < 400) { turnedAt = now; acc = 0; return; }
                    const d = Math.abs(e.angleDelta.x) > Math.abs(e.angleDelta.y) ? e.angleDelta.x : e.angleDelta.y;
                    acc += d;
                    if (Math.abs(acc) >= 120) {
                        win.goTo(win.page + (acc < 0 ? 1 : -1));
                        acc = 0;
                        turnedAt = now;
                    }
                }
            }

            // Search field
            Rectangle {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                y: 36
                width: 260
                height: 30
                radius: 8
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                border.width: 1
                border.color: Theme.stroke
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 6
                    Icon { name: "search"; size: 16; color: Theme.textDim }
                    TextInput {
                        id: search
                        Layout.fillWidth: true
                        focus: true
                        color: Theme.text
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.textOnAccent
                        font.family: Theme.font
                        font.pixelSize: 14
                        clip: true
                        Text {
                            anchors.fill: parent
                            visible: search.text.length === 0
                            text: "Search"
                            color: Theme.textDim
                            font: search.font
                        }
                        Keys.onEscapePressed: search.text.length ? search.text = "" : win.close()
                        Keys.onReturnPressed: if (win.searching && win.appList.length) win.launch(win.appList[0])
                        Keys.onEnterPressed: if (win.searching && win.appList.length) win.launch(win.appList[0])
                        Keys.onLeftPressed: e => { if (search.text.length) e.accepted = false; else win.goTo(win.page - 1); }
                        Keys.onRightPressed: e => { if (search.text.length) e.accepted = false; else win.goTo(win.page + 1); }
                    }
                }
            }

            // Pages, side by side; only the current one shows.
            Item {
                id: pagesArea
                anchors.top: field.bottom
                anchors.topMargin: 28
                anchors.bottom: dots.top
                anchors.bottomMargin: 16
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: parent.width * 0.08
                anchors.rightMargin: parent.width * 0.08
                clip: true

                Row {
                    id: strip
                    x: -win.page * pagesArea.width
                    Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }

                    Repeater {
                        model: win.pageCount
                        Grid {
                            id: grid
                            required property int index
                            width: pagesArea.width
                            height: pagesArea.height
                            columns: win.columns
                            readonly property real cellW: width / win.columns
                            readonly property real cellH: height / win.rows

                            Repeater {
                                model: win.appList.slice(grid.index * win.perPage, (grid.index + 1) * win.perPage)
                                AppTile {
                                    width: grid.cellW
                                    height: grid.cellH
                                }
                            }
                        }
                    }
                }
            }

            // Page dots
            Row {
                id: dots
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 24
                spacing: 10
                visible: win.pageCount > 1
                Repeater {
                    model: win.pageCount
                    Rectangle {
                        required property int index
                        width: 8; height: 8; radius: 4
                        color: Theme.text
                        opacity: index === win.page ? 0.9 : 0.3
                        TapHandler { onTapped: win.goTo(parent.index) }
                    }
                }
            }

            Label {
                anchors.centerIn: pagesArea
                visible: win.searching && win.appList.length === 0
                text: "No Results"
                color: Theme.textDim
                font.pixelSize: 18
            }
        }

        // One app: click opens it, drag it onto the dock to keep it there.
        component AppTile: Item {
            id: tile
            required property var modelData
            readonly property string iconSource: Quickshell.iconPath(modelData.icon, "application-x-executable")

            Drag.dragType: Drag.Automatic
            Drag.supportedActions: Qt.CopyAction
            Drag.mimeData: ({ "application/x-feathershell-app": tile.modelData.id })
            Drag.imageSource: tile.iconSource
            Drag.imageSourceSize: Qt.size(win.iconSize, win.iconSize)
            Drag.hotSpot: Qt.point(win.iconSize / 2, win.iconSize / 2)
            Drag.active: drag.active
            Drag.onDragStarted: ShellState.launchpadDragging = true
            Drag.onDragFinished: {
                ShellState.launchpadDragging = false;
                win.close();
            }

            DragHandler { id: drag; target: null }
            TapHandler { onTapped: win.launch(tile.modelData) }
            HoverHandler { id: hov }

            Column {
                anchors.centerIn: parent
                spacing: 8
                IconImage {
                    anchors.horizontalCenter: parent.horizontalCenter
                    implicitSize: win.iconSize
                    asynchronous: true
                    source: tile.iconSource
                    scale: hov.hovered ? 1.06 : 1
                    opacity: drag.active ? 0.4 : 1
                    Behavior on scale { NumberAnimation { duration: Theme.animFast } }
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: tile.width - 12
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: tile.modelData.name
                    font.pixelSize: 13
                    color: Theme.text
                    style: Text.Raised
                    styleColor: Theme.dark ? "#60000000" : "transparent"
                }
            }
        }
    }
}
