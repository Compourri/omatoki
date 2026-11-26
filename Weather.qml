import QtQuick
import Model.js as Model
import qs.Commons
import qs.Ui

// Omatoki Weather – Current conditions and 4-day forecast
// Side-by-side layout at 585px reference width, compact responsive columns.
// NO stacking breakpoint below 620px – use internal spacing adjustments first.

Column {
    id: root
    Layout.fillWidth: true
    Layout.fillHeight: true

    // ---- Current conditions (left side) ----
    Row {
        id: wCurrent
        // wCurrent is the first child in the weather row; its width is
        // determined by the parent weatherSection width minus any gap/rule.
        x: 0
        Layout.minimumWidth: parent.width
        Layout.preferredWidth: parent.width
        Layout.maximumWidth: parent.width
        spacing: Style.space(14)

        // Location label – always visible when no editing in progress
        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 2
            text: root.label || "—"
            color: root.contentForeground
            font.family: root.contentFontFamily
            font.pixelSize: 48
        }

        // Current conditions column – holds location + temp + feels-like etc.
        Column {
            id: currentCol
            Layout.fillWidth: true
            Layout.minimumWidth: 140
            Layout.preferredWidth: 180
            Layout.maximumWidth: 220
            spacing: Style.space(3)

            // Location row – click to search / set location
            Row {
                visible: !root.editingLocation
                Layout.minimumWidth: currentCol.width
                Layout.preferredWidth: currentCol.width - Style.space(24)
                Layout.maximumWidth: currentCol.width - Style.space(12)
                spacing: Style.space(6)
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: root.startEditingLocation() }
                Text { anchors.verticalCenter: parent.verticalCenter; text: ""; color: Qt.darker(root.contentForeground, 1.4); font.family: root.contentFontFamily; font.pixelSize: Style.font.body }
                Text { id: locLabel; anchors.verticalCenter: parent.verticalCenter; text: root.reportLocation !== "" ? root.reportLocation.toUpperCase() : "SET LOCATION"; color: Qt.darker(root.contentForeground, 1.4); font.family: root.contentFontFamily; font.pixelSize: Style.font.bodySmall; font.letterSpacing: 1 }
            }

            // Editing location field row
            Row {
                visible: root.editingLocation
                Layout.fillWidth: true
                Layout.minimumHeight: Math.max(locationField.height, clearLocBtn.height)
                Layout.preferredHeight: Math.max(locationField.height, clearLocBtn.height)
                Layout.maximumHeight: Math.max(locationField.height, clearLocBtn.height)
                spacing: Style.space(6)
                TextField {
                    id: locationField
                    Layout.fillWidth: true
                    Layout.minimumWidth: Style.space(120)
                    Layout.preferredWidth: Style.space(170)
                    Layout.maximumWidth: Style.space(200)
                    anchors.verticalCenter: parent.verticalCenter
                    placeholderText: "Search city"
                    foreground: root.contentForeground
                    font.family: root.contentFontFamily
                    onTextChanged: if (root.editingLocation && !root.savingLocation) geocodeDebounce.restart()
                    Keys.onPressed: function(e) {
                        if (e.key === Qt.Key_Escape) { root.cancelEditingLocation(); e.accepted = true }
                        else if (e.key === Qt.Key_Down) { if (root.suggestionIndex < root.locationSuggestions.length - 1) root.suggestionIndex++; e.accepted = true }
                        else if (e.key === Qt.Key_Up) { if (root.suggestionIndex > 0) root.suggestionIndex--; e.accepted = true }
                        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { root.commitLocation(); e.accepted = true }
                    }
                }
                Rectangle {
                    id: clearLocBtn
                    Layout.minimumWidth: Style.space(18); Layout.preferredWidth: Style.space(18); Layout.maximumWidth: Style.space(18)
                    Layout.minimumHeight: Style.space(18); Layout.preferredHeight: Style.space(18); Layout.maximumHeight: Style.space(18)
                    anchors.verticalCenter: parent.verticalCenter
                    radius: Math.min(4, Style.cornerRadius)
                    color: !root.savingLocation && clearLocArea.containsMouse ? Style.hoverFillFor(root.contentForeground, Commons.Color.accent) : "transparent"
                    Text { anchors.centerIn: parent; text: root.savingLocation ? "󰦖" : "✕"; color: Qt.darker(root.contentForeground, 1.4); font.family: root.contentFontFamily; font.pixelSize: Style.font.bodySmall; RotationAnimator on rotation { running: root.savingLocation; from: 0; to: 360; duration: 800; loops: Animation.Infinite } }
                    MouseArea { id: clearLocArea; anchors.fill: parent; enabled: !root.savingLocation; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clearLocation() }
                }
            }

            // Temperature + feels-like + wind + humidity
            Row {
                Layout.fillWidth: true
                Layout.minimumHeight: Math.max(tempText.implicitHeight, 0)
                Layout.preferredHeight: tempText.implicitHeight
                Layout.maximumHeight: tempText.implicitHeight + Style.space(12)
                spacing: Style.space(4)
                Text { id: tempText; text: root.reportTempNum || "—"; color: root.contentForeground; font.family: root.contentFontFamily; font.pixelSize: 40; font.bold: true }
                Text { anchors.top: parent.top; anchors.topMargin: Style.space(6); text: root.tempUnit; color: root.contentForeground; font.family: root.contentFontFamily; font.pixelSize: Style.font.title }
            }

            Row {
                Layout.fillWidth: true
                Layout.minimumHeight: Math.max(root.contentForeground, 0)
                Layout.preferredHeight: Style.space(14)
                Layout.maximumHeight: Style.space(14) + Style.space(4)
                spacing: Style.space(14)
                Text { text: "Feels like " + root.reportFeels; color: Qt.darker(root.contentForeground, 1.5); font.family: root.contentFontFamily; font.pixelSize: Style.font.bodySmall }
                Text { visible: root.weatherSection.showMeta; text: "Wind " + root.reportWind; color: Qt.darker(root.contentForeground, 1.5); font.family: root.contentFontFamily; font.pixelSize: Style.font.bodySmall }
                Text { visible: root.weatherSection.showMeta; text: "Humidity " + root.reportHumidity; color: Qt.darker(root.contentForeground, 1.5); font.family: root.contentFontFamily; font.pixelSize: Style.font.bodySmall }
            }

            // Elide-only status text when forecast is still fetching
            Text {
                visible: !root.current
                text: "Fetching forecast…"
                color: Qt.darker(root.contentForeground, 1.5)
                font.family: root.contentFontFamily
                font.pixelSize: Style.font.bodySmall
                font.italic: true
            }
        }
    }

    // ---- Forecast (right side) – side-by-side, NO stacking below 620px ----
    Row {
        id: fcRow
        Layout.fillWidth: true
        Layout.minimumHeight: 0
        Layout.preferredHeight: 0
        Layout.maximumHeight: 10000  // effectively unlimited, content-driven
        spacing: Style.space(Style.space(18))  // gap between current and forecast

        // Per-forecast-day column – compact even distribution
        // 4 forecast days, each gets roughly equal width within fcRow
        Repeater {
            model: root.forecastDays
            Column {
                Layout.fillWidth: true
                Layout.minimumWidth: 56
                Layout.preferredWidth: 64
                Layout.maximumWidth: 80
                spacing: Style.space(4)

                // Day name label – centered above the icon + temps
                Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: root.dayName(modelData.date); color: Qt.darker(root.contentForeground, 1.4); font.family: root.contentFontFamily; font.pixelSize: Style.font.bodySmall; font.letterSpacing: 1; font.bold: true }
                // Day icon – centered, larger than body text
                Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: root.dayIcon(modelData); color: root.contentForeground; font.family: root.contentFontFamily; font.pixelSize: Style.font.displayLarge }
                // Min / max temperatures row
                Item {
                    Layout.fillWidth: true
                    Layout.minimumHeight: fcTemps.implicitHeight
                    Layout.preferredHeight: fcTemps.implicitHeight
                    Layout.maximumHeight: fcTemps.implicitHeight + Style.space(4)
                    Row {
                        id: fcTemps
                        Layout.horizontalCenter: parent.Layout.horizontalCenter
                        Layout.spacing: Style.space(6)
                        Text { text: root.bareTempForDay(modelData, "max"); color: root.contentForeground; font.family: root.contentFontFamily; font.pixelSize: Style.font.subtitle }
                        Text { text: root.bareTempForDay(modelData, "min"); color: Qt.darker(root.contentForeground, 1.5); font.family: root.contentFontFamily; font.pixelSize: Style.font.subtitle }
                    }
                }
            }
        }
    }

    // ---- Thin rule between current and forecast when side-by-side ----
    Rectangle {
        visible: !root.weatherSection.stacked && root.weatherSection.hasForecast
        Layout.x: wCurrent.width + fcRow.spacing
        Layout.y: Math.round((root.height - Style.spacing.hairline) / 2)
        Layout.width: Style.spacing.hairline
        Layout.height: Math.max(wCurrent.height, Model.weatherSection.hasForecast ? Model.wForecast.height : 0) - Style.space(12)
        color: root.contentForeground
        opacity: 0.15
    }
}