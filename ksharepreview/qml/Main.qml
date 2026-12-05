// SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
// Copyright © 2026 MarleyS439. All rights reserved.
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami

Kirigami.ApplicationWindow {
    id: root
    title: l10n.tr("KSharePreview — Link & Metadata Preview")
    width: 620
    height: 680
    minimumWidth: 500
    minimumHeight: 460

    property int currentTab: 0
    property string tagQuery: ""
    property string pendingSaveImageUrl: ""

    Connections {
        target: backend
        function onStatusMessage(msg, isError) {
            root.showPassiveNotification(msg, isError ? "long" : "short");
        }
    }

    FileDialog {
        id: saveImgDialog
        title: l10n.tr("Save Image")
        fileMode: FileDialog.SaveFile
        defaultSuffix: "png"
        nameFilters: [l10n.tr("Images (*.png *.jpg *.jpeg *.webp *.ico)"), l10n.tr("All files (*)")]
        onAccepted: backend.saveImageToFile(root.pendingSaveImageUrl, selectedFile.toString())
    }

    pageStack.initialPage: Kirigami.Page {
        title: "KSharePreview"
        padding: Kirigami.Units.largeSpacing

        actions: [
            Kirigami.Action {
                text: l10n.tr("Copy JSON")
                icon.name: "edit-copy"
                enabled: backend.hasData
                onTriggered: backend.copyMetadataJson()
            },
            Kirigami.Action {
                text: l10n.tr("Open Link")
                icon.name: "internet-web-browser"
                enabled: backend.hasData
                onTriggered: backend.openExternalUrl(backend.metadata.final_url || "")
            }
        ]

        ColumnLayout {
            anchors.fill: parent
            spacing: Kirigami.Units.mediumSpacing

            // URL input bar
            Kirigami.AbstractCard {
                Layout.fillWidth: true
                contentItem: ColumnLayout {
                    spacing: Kirigami.Units.smallSpacing
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing

                        Controls.TextField {
                            id: urlField
                            Layout.fillWidth: true
                            text: backend.initialUrl
                            placeholderText: l10n.tr("Paste or type a URL (e.g. https://example.com)")
                            selectByMouse: true
                            onAccepted: backend.fetchUrl(text)
                        }

                        Controls.Button {
                            text: l10n.tr("Paste")
                            icon.name: "edit-paste"
                            onClicked: {
                                var txt = backend.pasteFromClipboard();
                                if (txt.length > 0) {
                                    urlField.text = txt;
                                    backend.fetchUrl(txt);
                                }
                            }
                        }

                        Controls.Button {
                            text: backend.loading ? l10n.tr("Fetching…") : l10n.tr("Analyze")
                            icon.name: "edit-find"
                            highlighted: true
                            enabled: !backend.loading
                            onClicked: backend.fetchUrl(urlField.text)
                        }

                        Controls.BusyIndicator {
                            running: backend.loading
                            visible: backend.loading
                            implicitWidth: 24
                            implicitHeight: 24
                        }
                    }

                    RowLayout {
                        visible: backend.recentUrls.length > 0
                        Layout.fillWidth: true
                        spacing: 6
                        Controls.Label {
                            text: l10n.tr("Recent:")
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            opacity: 0.7
                        }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 6
                            Repeater {
                                model: backend.recentUrls
                                delegate: Controls.ToolButton {
                                    text: modelData.replace(/^https?:\/\//, "").slice(0, 34) + (modelData.length > 42 ? "…" : "")
                                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                                    onClicked: {
                                        urlField.text = modelData;
                                        backend.fetchUrl(modelData);
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Main tabs
            Controls.TabBar {
                id: mainTabs
                Layout.fillWidth: true
                currentIndex: root.currentTab
                onCurrentIndexChanged: root.currentTab = currentIndex
                Controls.TabButton { text: l10n.tr("Preview") }
                Controls.TabButton { text: l10n.tr("Banners & Images (%1)").arg((backend.metadata.images || []).length) }
                Controls.TabButton { text: l10n.tr("Metadata (%1)").arg((backend.metadata.tags || []).length) }
            }

            // Empty state
            Kirigami.PlaceholderMessage {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !backend.hasData && !backend.loading
                icon.name: "globe"
                text: l10n.tr("Paste a link above to preview it")
                explanation: l10n.tr("See how the link looks when shared (OpenGraph, Twitter/X Cards) and download its banners and metadata.")
            }

            // Content
            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: backend.hasData
                currentIndex: root.currentTab

                // TAB 0: Preview (large card + compact card)
                Controls.ScrollView {
                    id: previewScroll
                    clip: true
                    contentWidth: availableWidth

                    GridLayout {
                        id: previewGrid
                        // Social cards are narrow: keep a realistic width and, on wide
                        // windows, show the two cards side by side
                        readonly property bool wide: previewScroll.availableWidth >= Kirigami.Units.gridUnit * 50
                        width: Math.min(previewScroll.availableWidth, Kirigami.Units.gridUnit * (wide ? 62 : 36))
                        x: (previewScroll.availableWidth - width) / 2
                        flow: GridLayout.TopToBottom
                        rows: wide ? 2 : 4
                        rowSpacing: Kirigami.Units.largeSpacing
                        columnSpacing: Kirigami.Units.largeSpacing * 2

                        Kirigami.Heading { level: 3; text: l10n.tr("Large Card (X / Discord / Telegram)"); Layout.fillWidth: true }

                        Kirigami.AbstractCard {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop
                            Layout.horizontalStretchFactor: 34
                            contentItem: ColumnLayout {
                                spacing: Kirigami.Units.smallSpacing

                                Rectangle {
                                    Layout.fillWidth: true
                                    // og:image recommended ratio is 1.91:1 (1200 x 630)
                                    Layout.preferredHeight: Math.round(width / 1.91)
                                    radius: 6
                                    clip: true
                                    color: Kirigami.Theme.alternateBackgroundColor

                                    Image {
                                        id: largeBannerImg
                                        anchors.fill: parent
                                        source: backend.metadata.banner_url || ""
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }

                                    Controls.Label {
                                        anchors.centerIn: parent
                                        visible: !backend.metadata.banner_url || largeBannerImg.status === Image.Error
                                        text: l10n.tr("No banner image (og:image / twitter:image)")
                                        opacity: 0.65
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    Image {
                                        source: backend.metadata.favicon_url || ""
                                        Layout.preferredWidth: 16
                                        Layout.preferredHeight: 16
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                        visible: status === Image.Ready
                                    }
                                    Controls.Label {
                                        text: (backend.metadata.site_name || backend.metadata.domain || "").toUpperCase()
                                        textFormat: Text.PlainText
                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                        font.bold: true
                                        opacity: 0.7
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Controls.Label {
                                        visible: !!(backend.metadata.card_type)
                                        text: backend.metadata.card_type || ""
                                        textFormat: Text.PlainText
                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                        opacity: 0.6
                                    }
                                }

                                Kirigami.Heading {
                                    level: 3
                                    text: backend.metadata.title || ""
                                    textFormat: Text.PlainText
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                Controls.Label {
                                    visible: !!(backend.metadata.description)
                                    text: backend.metadata.description || ""
                                    textFormat: Text.PlainText
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 3
                                    elide: Text.ElideRight
                                    opacity: 0.85
                                    Layout.fillWidth: true
                                }

                                Controls.Label {
                                    text: backend.metadata.final_url || ""
                                    textFormat: Text.PlainText
                                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                                    color: Kirigami.Theme.linkColor
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        Kirigami.Heading { level: 3; text: l10n.tr("Compact Card (WhatsApp / Slack / LinkedIn)"); Layout.fillWidth: true }

                        Kirigami.AbstractCard {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop
                            Layout.horizontalStretchFactor: 26
                            contentItem: RowLayout {
                                spacing: Kirigami.Units.mediumSpacing

                                Rectangle {
                                    visible: !!(backend.metadata.theme_color)
                                    Layout.preferredWidth: 4
                                    Layout.fillHeight: true
                                    radius: 2
                                    color: backend.metadata.theme_color || Kirigami.Theme.highlightColor
                                }

                                Rectangle {
                                    Layout.preferredWidth: 96
                                    Layout.preferredHeight: 96
                                    radius: 6
                                    clip: true
                                    color: Kirigami.Theme.alternateBackgroundColor
                                    Image {
                                        anchors.fill: parent
                                        source: backend.metadata.banner_url || backend.metadata.favicon_url || ""
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Controls.Label {
                                        text: backend.metadata.domain || ""
                                        textFormat: Text.PlainText
                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                        opacity: 0.7
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Controls.Label {
                                        text: backend.metadata.title || ""
                                        textFormat: Text.PlainText
                                        font.bold: true
                                        wrapMode: Text.WordWrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Controls.Label {
                                        visible: !!(backend.metadata.description)
                                        text: backend.metadata.description || ""
                                        textFormat: Text.PlainText
                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                        wrapMode: Text.WordWrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                        opacity: 0.8
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }
                    }
                }

                // TAB 1: Banners & Images
                Controls.ScrollView {
                    id: imagesScroll
                    clip: true
                    contentWidth: availableWidth

                    ColumnLayout {
                        width: imagesScroll.availableWidth
                        spacing: Kirigami.Units.mediumSpacing

                        Kirigami.PlaceholderMessage {
                            Layout.fillWidth: true
                            visible: (backend.metadata.images || []).length === 0
                            text: l10n.tr("No images found at this URL")
                        }

                        Repeater {
                            model: backend.metadata.images || []
                            delegate: Kirigami.AbstractCard {
                                Layout.fillWidth: true
                                contentItem: RowLayout {
                                    spacing: Kirigami.Units.mediumSpacing

                                    Rectangle {
                                        Layout.preferredWidth: 160
                                        Layout.preferredHeight: 96
                                        radius: 6
                                        clip: true
                                        color: Kirigami.Theme.alternateBackgroundColor
                                        Image {
                                            id: itemImg
                                            anchors.fill: parent
                                            source: modelData.url
                                            fillMode: Image.PreserveAspectFit
                                            asynchronous: true
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 4
                                        Controls.Label {
                                            text: modelData.label + " (" + modelData.tag + ")"
                                            textFormat: Text.PlainText
                                            font.bold: true
                                        }
                                        Controls.Label {
                                            text: itemImg.sourceSize.width > 0 ? (itemImg.sourceSize.width + " × " + itemImg.sourceSize.height + " px") : l10n.tr("Loading dimensions…")
                                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            opacity: 0.75
                                        }
                                        Controls.Label {
                                            text: modelData.url
                                            textFormat: Text.PlainText
                                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            elide: Text.ElideMiddle
                                            opacity: 0.8
                                            Layout.fillWidth: true
                                        }
                                        RowLayout {
                                            spacing: 6
                                            Controls.Button {
                                                text: l10n.tr("Copy URL")
                                                icon.name: "edit-copy"
                                                flat: true
                                                onClicked: backend.copyText(modelData.url, l10n.tr("Image URL"))
                                            }
                                            Controls.Button {
                                                text: l10n.tr("Save Image…")
                                                icon.name: "document-save"
                                                flat: true
                                                onClicked: {
                                                    root.pendingSaveImageUrl = modelData.url;
                                                    saveImgDialog.open();
                                                }
                                            }
                                            Controls.Button {
                                                text: l10n.tr("Open")
                                                icon.name: "internet-web-browser"
                                                flat: true
                                                onClicked: backend.openExternalUrl(modelData.url)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // TAB 2: Metadata
                ColumnLayout {
                    spacing: Kirigami.Units.smallSpacing

                    Controls.TextField {
                        Layout.fillWidth: true
                        placeholderText: l10n.tr("Filter metadata (e.g. og:, twitter:, title, description)…")
                        onTextChanged: root.tagQuery = text.trim().toLowerCase()
                    }

                    Controls.ScrollView {
                        id: metaScroll
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        contentWidth: availableWidth

                        ColumnLayout {
                            width: metaScroll.availableWidth
                            spacing: 6

                            Repeater {
                                model: (backend.metadata.tags || []).filter(function(t) {
                                    if (!root.tagQuery) return true;
                                    return (t.key + " " + t.value + " " + t.group).toLowerCase().indexOf(root.tagQuery) >= 0;
                                })
                                delegate: Kirigami.AbstractCard {
                                    Layout.fillWidth: true
                                    contentItem: RowLayout {
                                        spacing: Kirigami.Units.mediumSpacing
                                        ColumnLayout {
                                            Layout.fillWidth: false
                                            Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                                            Layout.maximumWidth: Kirigami.Units.gridUnit * 12
                                            Layout.alignment: Qt.AlignTop
                                            spacing: 2
                                            Controls.Label {
                                                text: modelData.group
                                                textFormat: Text.PlainText
                                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                                color: Kirigami.Theme.highlightColor
                                                font.bold: true
                                            }
                                            Controls.Label {
                                                text: modelData.key
                                                textFormat: Text.PlainText
                                                font.bold: true
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                        }
                                        Controls.Label {
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignVCenter
                                            horizontalAlignment: Text.AlignLeft
                                            text: modelData.value
                                            textFormat: Text.PlainText
                                            wrapMode: Text.WordWrap
                                            opacity: 0.9
                                        }
                                        Controls.ToolButton {
                                            icon.name: "edit-copy"
                                            Controls.ToolTip.visible: hovered
                                            Controls.ToolTip.text: l10n.tr("Copy value")
                                            onClicked: backend.copyText(modelData.value, modelData.key)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
