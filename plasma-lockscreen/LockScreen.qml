// Spider Lock - Plasma lock screen (kscreenlocker)
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls
import QtQuick.Effects

Item {
    id: root
    // Properties/signals kscreenlocker expects
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()
    property bool viewVisible: false

    implicitWidth: 800
    implicitHeight: 600
    focus: true

    property bool active: false
    property real bgOffset: active ? width / 4 : 0
    Behavior on bgOffset { NumberAnimation { duration: 700; easing.type: Easing.InOutCubic } }

    FontLoader { id: hasklig; source: "Hasklig-Medium.ttf" }

    onClearPassword: pw.text = ""

    function activate(firstChar) {
        if (!active) {
            active = true;
            avatarR.play(); nameR.play(); fieldR.play(); msgR.play();
        }
        authenticator.startAuthenticating();
        if (firstChar) pw.text += firstChar;
        pw.forceActiveFocus();
    }
    function deactivate() {
        active = false;
        pw.text = "";
        root.forceActiveFocus();
    }

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0) return;
            root.notification = "Unlocking failed";
            pw.text = "";
            shake.start();
            msgTimer.restart();
            authenticator.startAuthenticating();
        }
        function onSucceeded() {
            authenticator.stopAuthenticating();
            Qt.quit();
        }
    }

    Timer { // keeps the PAM backend alive while the prompt is shown
        interval: 1000; repeat: true
        running: root.active && !authenticator.unlocked
        onTriggered: authenticator.startAuthenticating()
    }
    Timer { id: idleTimer; interval: 15000; running: root.active && pw.text.length === 0; onTriggered: root.deactivate() }
    Timer { id: msgTimer; interval: 3000; onTriggered: root.notification = "" }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) { root.deactivate(); event.accepted = true; return; }
        var t = event.text;
        var printable = t && t.length === 1 && t.charCodeAt(0) >= 32 && t.charCodeAt(0) !== 127;
        root.activate(printable ? t : "");
        event.accepted = true;
    }
    MouseArea { anchors.fill: parent; onClicked: root.activate("") }

    // ---- Wallpaper ----
    Rectangle { anchors.fill: parent; color: "black" }
    Image {
        anchors.fill: parent
        source: "spider.png"
        fillMode: Image.PreserveAspectCrop
        cache: true; mipmap: true
        transform: Translate { x: root.bgOffset }
    }

    // ---- "Press any key" hint under the spider logo ----
    Text {
        id: hint
        text: "Press any key"
        color: "white"
        font.family: hasklig.name
        font.pixelSize: 15
        font.letterSpacing: 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.height * 0.19
        transform: Translate { x: root.bgOffset }
        property real pulse: 0.8
        property real m: 1 // morph progress: 1 = sharp, 0 = blurred/hidden
        opacity: (root.active ? 0.9 : pulse) * m
        scale: 0.7 + 0.3 * m
        layer.enabled: m < 0.999
        layer.effect: MultiEffect { blurEnabled: true; blurMax: 40; blur: 1 - hint.m; autoPaddingEnabled: true }
        SequentialAnimation on pulse {
            running: !root.active
            loops: Animation.Infinite
            NumberAnimation { to: 0.3; duration: 1400; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.8; duration: 1400; easing.type: Easing.InOutSine }
        }
        SequentialAnimation {
            id: morph
            property string nextText: ""
            NumberAnimation { target: hint; property: "m"; to: 0; duration: 220; easing.type: Easing.InCubic }
            ScriptAction { script: hint.text = morph.nextText }
            NumberAnimation { target: hint; property: "m"; to: 1; duration: 380; easing.type: Easing.OutBack }
        }
        Connections {
            target: root
            function onActiveChanged() {
                morph.stop();
                morph.nextText = root.active ? "Welcome" : "Press any key";
                morph.start();
            }
        }
    }

    // ---- Reveal component: scale + blur entrance ----
    component Reveal: Item {
        id: rv
        property int delay: 0
        property real p: 0
        opacity: p
        scale: 0.7 + 0.3 * p
        layer.enabled: p < 0.999
        layer.effect: MultiEffect { blurEnabled: true; blurMax: 48; blur: 1 - rv.p; autoPaddingEnabled: true }
        function play() { anim.stop(); p = 0; anim.start(); }
        SequentialAnimation {
            id: anim
            PauseAnimation { duration: rv.delay }
            NumberAnimation { target: rv; property: "p"; to: 1; duration: 480; easing.type: Easing.OutBack }
        }
    }

    // ---- Login column, centred in the left half ----
    Column {
        id: column
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -root.width / 4
        spacing: 12
        visible: root.active || opacity > 0
        opacity: root.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Reveal {
            id: avatarR; delay: 0
            width: 225; height: 225
            anchors.horizontalCenter: parent.horizontalCenter
            Image {
                id: avatarImg
                anchors.fill: parent
                source: (typeof kscreenlocker_userImage !== "undefined" && kscreenlocker_userImage !== "") ? "file://" + kscreenlocker_userImage : "profile.png"
                onStatusChanged: if (status === Image.Error) source = "profile.png"
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(300, 300)
                visible: false
                layer.enabled: true
            }
            Rectangle { id: avatarMask; anchors.fill: parent; radius: width / 2; visible: false; layer.enabled: true }
            MultiEffect { anchors.fill: parent; source: avatarImg; maskEnabled: true; maskSource: avatarMask }
        }

        Reveal {
            id: nameR; delay: 120
            width: nameText.width; height: nameText.height
            anchors.horizontalCenter: parent.horizontalCenter
            Text {
                id: nameText
                text: typeof kscreenlocker_userName !== "undefined" ? kscreenlocker_userName : ""
                color: "white"
                font.family: "RedHatDisplay"
                font.pixelSize: 20
                font.weight: Font.Bold
            }
        }

        Reveal {
            id: fieldR; delay: 240
            width: 220 + 5 + 33; height: 33
            anchors.horizontalCenter: parent.horizontalCenter

            Item {
                id: fieldRow
                anchors.fill: parent
                SequentialAnimation {
                    id: shake
                    loops: 2
                    NumberAnimation { target: fieldRow; property: "x"; to: -10; duration: 50 }
                    NumberAnimation { target: fieldRow; property: "x"; to: 10; duration: 100 }
                    NumberAnimation { target: fieldRow; property: "x"; to: 0; duration: 50 }
                }

                TextField {
                    id: pw
                    width: 220; height: 33
                    echoMode: TextInput.Password
                    color: "transparent"
                    selectionColor: "transparent"
                    font.family: hasklig.name
                    font.pixelSize: 13
                    leftPadding: 16; rightPadding: 16
                    verticalAlignment: TextInput.AlignVCenter
                    background: Rectangle { radius: 16.5; color: Qt.rgba(1, 1, 1, 0.15) }
                    Keys.onEscapePressed: root.deactivate()
                    onAccepted: if (text.length > 0) authenticator.respond(text)
                    onTextChanged: {
                        idleTimer.restart();
                        var n = text.length;
                        if (n === 0) { dotModel.clear(); return; }
                        while (dotModel.count > n) dotModel.remove(dotModel.count - 1);
                        while (dotModel.count < n) dotModel.append({});
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        x: pw.leftPadding
                        visible: pw.text.length === 0
                        text: "Password"
                        color: "white"; opacity: 0.7
                        font.family: hasklig.name
                        font.pixelSize: 13
                        font.italic: true
                    }

                    Item {
                        x: pw.leftPadding
                        width: pw.width - pw.leftPadding - pw.rightPadding
                        height: parent.height
                        clip: true
                        ListModel { id: dotModel }
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.right: width > parent.width ? parent.right : undefined
                            spacing: 2
                            Repeater {
                                model: dotModel
                                delegate: Text {
                                    id: dot
                                    property real b: 1
                                    text: "●"
                                    color: "white"
                                    font.pixelSize: 13
                                    scale: 0.2; opacity: 0
                                    layer.enabled: b > 0.01
                                    layer.effect: MultiEffect { blurEnabled: true; blurMax: 24; blur: dot.b; autoPaddingEnabled: true }
                                    Component.onCompleted: appear.start()
                                    ParallelAnimation {
                                        id: appear
                                        NumberAnimation { target: dot; property: "scale"; to: 1; duration: 260; easing.type: Easing.OutBack }
                                        NumberAnimation { target: dot; property: "opacity"; to: 1; duration: 200 }
                                        NumberAnimation { target: dot; property: "b"; to: 0; duration: 300; easing.type: Easing.OutCubic }
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    x: 225; width: 33; height: 33; radius: 16.5
                    color: Qt.rgba(1, 1, 1, btn.containsMouse ? 0.30 : 0.15)
                    Behavior on color { ColorAnimation { duration: 150 } }
                    scale: btn.pressed ? 0.9 : (btn.containsMouse ? 1.08 : 1.0)
                    Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                    Image {
                        id: arrowIcon
                        anchors.centerIn: parent
                        width: 18; height: 18
                        source: "arrow-right.svg"
                        sourceSize: Qt.size(36, 36)
                        visible: false
                    }
                    MultiEffect {
                        anchors.fill: arrowIcon
                        source: arrowIcon
                        colorization: 1
                        colorizationColor: "white"
                    }
                    MouseArea { id: btn; anchors.fill: parent; hoverEnabled: true; onClicked: if (pw.text.length > 0) authenticator.respond(pw.text) }
                }
            }
        }

        Reveal {
            id: msgR; delay: 360
            width: 258; height: 20
            anchors.horizontalCenter: parent.horizontalCenter
            Text {
                anchors.centerIn: parent
                text: root.notification
                color: "#ff6b6b"
                font.family: hasklig.name
                font.pixelSize: 12
            }
        }
    }

    Component.onCompleted: root.forceActiveFocus()
}
