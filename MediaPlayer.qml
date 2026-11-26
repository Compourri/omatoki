import QtQuick
import Model.js as Model
import qs.Commons
import qs.Ui
import Quickshell.Services.Mpris

// Omatoki MediaPlayer – MPRIS integration and playback controls
// Artwork, track metadata, and playback controls in a compact, responsive layout.

Column {
    id: root
    Layout.fillWidth: true
    Layout.fillHeight: true
    property var player: {
        var vals = Mpris.players.values
        for (var i = 0; i < vals.length; i++) {
            if (vals[i].trackTitle && vals[i].trackTitle !== "") return vals[i]
        }
        return vals.length > 0 ? vals[0] : null
    }

    // Height is content-driven: the taller of artwork or metadata
    Layout.minimumHeight: Math.max(artwork.implicitHeight, mediaMeta.implicitHeight)
    Layout.preferredHeight: Math.max(artwork.implicitHeight, mediaMeta.implicitHeight)
    Layout.maximumHeight: Math.max(artwork.implicitHeight, mediaMeta.implicitHeight) + Style.space(40)

    // Artwork – size is now a proportional percentage of the panel width,
    // ensuring it never becomes disproportionately small when the panel
    // is resized smaller, and never unreasonably large when larger.
    Item {
        id: artwork
        Layout.minimumWidth: 40; Layout.preferredWidth: 60; Layout.maximumWidth: 80
        Layout.fillWidth: true
        Layout.maximumWidth: Math.max(Style.space(40), Math.min(Style.space(60), parent.width * 0.18))
        Layout.fillHeight: true
        Layout.minimumHeight: 40; Layout.preferredHeight: 60; Layout.maximumHeight: 80
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        radius: Style.cornerRadius
        color: Qt.rgba(root.contentForeground.r, root.contentForeground.g, root.contentForeground.b, 0.08)
        clip: true

        SizedImage {
            anchors.fill: parent
            anchors.margins: Style.space(2)
            crop: true
            url: player && player.trackArtUrl ? player.trackArtUrl : ""
            visible: url !== ""
        }
        Text {
            anchors.centerIn: parent
            visible: !player || !player.trackArtUrl
            text: "󰝚"
            color: root.contentForeground
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.displayLarge
        }
    }

    // Metadata column – sits between artwork and controls
    Column {
        id: mediaMeta
        Layout.fillWidth: true
        Layout.minimumWidth: 80
        Layout.preferredWidth: 120
        Layout.maximumWidth: 160
        Layout.topMargin: Style.space(8)
        Layout.bottomMargin: Style.space(8)
        Layout.verticalChain: StereoChain
        spacing: Style.space(3)

        // Track title – uses the full available width with elision
        Text {
            Layout.fillWidth: true
            Layout.minimumWidth: 80
            Layout.preferredWidth: 140
            Layout.maximumWidth: 180
            elide: Text.ElideRight
            text: player ? (player.trackTitle || "No media") : ""
            color: root.contentForeground
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.subtitle
            font.bold: true
        }

        // Track artist – directly below the title
        Text {
            Layout.fillWidth: true
            Layout.minimumWidth: 80
            Layout.preferredWidth: 140
            Layout.maximumWidth: 180
            elide: Text.ElideRight
            text: player ? (player.trackArtist || player.identity || "") : ""
            color: Qt.darker(root.contentForeground, 1.4)
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.bodySmall
        }
    }

    // Controls on the right edge, vertically centered
    Row {
        Layout.fillWidth: true
        Layout.minimumHeight: Style.space(44)
        Layout.preferredHeight: Style.space(44)
        Layout.maximumHeight: Style.space(44)
        Layout.verticalAlignment: Text.AlignVCenter
        Layout.leftMargin: Style.space(16)
        Layout.rightMargin: Style.space(16)
        spacing: Style.space(18)

        PanelActionButton {
            iconText: "󰒮"
            tooltipText: "Previous track"
            foreground: root.contentForeground
            fontFamily: root.contentFontFamily
            fontSize: Style.space(24)
            onClicked: { var p = player; if (p && p.canGoPrevious) p.previous() }
        }

        Rectangle {
            Layout.minimumWidth: Style.space(44); Layout.preferredWidth: Style.space(44); Layout.maximumWidth: Style.space(44)
            Layout.minimumHeight: Style.space(44); Layout.preferredHeight: Style.space(44); Layout.maximumHeight: Style.space(44)
            Layout.maximumWidth: Style.space(44)
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Style.space(22)
            color: playMouse.containsMouse ? Style.hoverFillFor(root.contentForeground, Commons.Color.accent) : "transparent"
            border.width: 1
            border.color: Style.normalBorderFor(root.contentForeground, Commons.Color.accent)

            Text {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.verticalAlignment: Text.AlignVCenter
                Layout.horizontalAlignment: Text.AlignHCenter
                text: player && player.playbackState === Mpris.Playing ? "󰏤" : "󰐊"
                color: root.contentForeground
                font.family: root.contentFontFamily
                font.pixelSize: Style.space(20)
            }
            MouseArea {
                id: playMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                enabled: { var p = player; return !!p && !!(p.canTogglePlaying || p.canPlay || p.canPause) }
                onClicked: { var p = player; if (p && (p.canTogglePlaying || p.canPlay || p.canPause)) p.togglePlaying() }
            }
        }

        PanelActionButton {
            iconText: "󰒭"
            tooltipText: "Next track"
            foreground: root.contentForeground
            fontFamily: root.contentFontFamily
            fontSize: Style.space(24)
            onClicked: { var p = player; if (p && p.canGoNext) p.next() }
        }
    }
}