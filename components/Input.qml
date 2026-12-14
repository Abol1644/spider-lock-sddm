import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Item {
    id: input

    signal accepted

    property string placeholder: ""
    property alias input: textField
    property bool isPassword: false
    property bool splitBorderRadius: false
    property alias text: textField.text
    property string icon: ""
    property bool enabled: true
    property int inputMethodHints: Qt.ImhNone

    width: Config.passwordInputWidth * Config.automaticScale(Screen.devicePixelRatio)
    height: Config.passwordInputHeight * Config.automaticScale(Screen.devicePixelRatio)

    TextField {
        id: textField
        anchors.fill: parent
        inputMethodHints: input.inputMethodHints
        // Spider Lock: hide native dots for passwords; animated ones are drawn below
        color: input.isPassword ? "transparent" : Config.passwordInputContentColor
        enabled: input.enabled
        echoMode: input.isPassword ? TextInput.Password : TextInput.Normal
        passwordCharacter: Config.passwordInputMaskedCharacter
        activeFocusOnTab: true
        selectByMouse: true
        verticalAlignment: TextField.AlignVCenter
        font.family: Config.passwordInputFontFamily
        font.pixelSize: Math.max(8, Config.passwordInputFontSize * Config.automaticScale(Screen.devicePixelRatio))
        background: Rectangle {
            anchors.fill: parent
            color: Config.passwordInputBackgroundColor
            opacity: Config.passwordInputBackgroundOpacity
            topLeftRadius: Config.passwordInputBorderRadiusLeft * Config.automaticScale(Screen.devicePixelRatio)
            bottomLeftRadius: Config.passwordInputBorderRadiusLeft * Config.automaticScale(Screen.devicePixelRatio)
            topRightRadius: input.splitBorderRadius ? Config.passwordInputBorderRadiusRight * Config.automaticScale(Screen.devicePixelRatio) : Config.passwordInputBorderRadiusLeft * Config.automaticScale(Screen.devicePixelRatio)
            bottomRightRadius: input.splitBorderRadius ? Config.passwordInputBorderRadiusRight * Config.automaticScale(Screen.devicePixelRatio) : Config.passwordInputBorderRadiusLeft * Config.automaticScale(Screen.devicePixelRatio)
        }
        leftPadding: placeholderLabel.x
        rightPadding: 10
        onAccepted: input.accepted()

        Rectangle {
            anchors.fill: parent
            border.width: Config.passwordInputBorderSize * Config.automaticScale(Screen.devicePixelRatio)
            border.color: Config.passwordInputBorderColor
            color: "transparent"
            topLeftRadius: Config.passwordInputBorderRadiusLeft * Config.automaticScale(Screen.devicePixelRatio)
            bottomLeftRadius: Config.passwordInputBorderRadiusLeft * Config.automaticScale(Screen.devicePixelRatio)
            topRightRadius: input.splitBorderRadius ? Config.passwordInputBorderRadiusRight * Config.automaticScale(Screen.devicePixelRatio) : Config.passwordInputBorderRadiusLeft * Config.automaticScale(Screen.devicePixelRatio)
            bottomRightRadius: input.splitBorderRadius ? Config.passwordInputBorderRadiusRight * Config.automaticScale(Screen.devicePixelRatio) : Config.passwordInputBorderRadiusLeft * Config.automaticScale(Screen.devicePixelRatio)
        }

        Row {
            anchors.fill: parent
            spacing: 0
            leftPadding: Config.passwordInputDisplayIcon ? 2 : 10

            Rectangle {
                id: iconContainer
                color: "transparent"
                visible: Config.passwordInputDisplayIcon
                height: parent.height
                width: height

                Image {
                    id: icon
                    source: input.icon
                    anchors.centerIn: parent
                    width: Math.max(1, Config.passwordInputIconSize * Config.automaticScale(Screen.devicePixelRatio))
                    height: width
                    sourceSize: Qt.size(width, height)
                    fillMode: Image.PreserveAspectFit
                    opacity: input.enabled ? 1.0 : 0.3
                    Behavior on opacity {
                        enabled: Config.enableAnimations
                        NumberAnimation {
                            duration: 250
                        }
                    }

                    MultiEffect {
                        source: parent
                        anchors.fill: parent
                        colorization: 1
                        colorizationColor: Config.passwordInputContentColor
                    }
                }
            }

            Text {
                id: placeholderLabel
                anchors {
                    verticalCenter: parent.verticalCenter
                }
                padding: 0
                visible: textField.text.length === 0 && (!textField.preeditText || textField.preeditText.length === 0)
                text: input.placeholder
                color: Config.passwordInputContentColor
                font.pixelSize: Math.max(8, textField.font.pixelSize || 12)
                font.family: textField.font.family || "sans-serif"
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: textField.verticalAlignment
                font.italic: true
            }
        }

        // Spider Lock: scale + blur animated password characters
        Item {
            x: textField.leftPadding
            width: textField.width - textField.leftPadding - textField.rightPadding
            height: parent.height
            clip: true
            visible: input.isPassword

            Row {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: width > parent.width ? parent.right : undefined
                spacing: 2

                // Incremental model: only new characters animate, existing dots are kept
                ListModel { id: dotModel }
                Connections {
                    target: textField
                    function onTextChanged() {
                        var n = input.isPassword ? textField.text.length : 0;
                        if (n === 0) { dotModel.clear(); return; }
                        while (dotModel.count > n) dotModel.remove(dotModel.count - 1);
                        while (dotModel.count < n) dotModel.append({});
                    }
                }

                Repeater {
                    model: dotModel
                    delegate: Text {
                        id: dot
                        property real blurAmt: 1
                        text: Config.passwordInputMaskedCharacter
                        color: Config.passwordInputContentColor
                        font: textField.font
                        scale: 0.2
                        opacity: 0
                        layer.enabled: blurAmt > 0.01
                        layer.effect: MultiEffect {
                            blurEnabled: true
                            blurMax: 24
                            blur: dot.blurAmt
                            autoPaddingEnabled: true
                        }
                        Component.onCompleted: appear.start()

                        ParallelAnimation {
                            id: appear
                            NumberAnimation { target: dot; property: "scale"; to: 1; duration: 260; easing.type: Easing.OutBack }
                            NumberAnimation { target: dot; property: "opacity"; to: 1; duration: 200 }
                            NumberAnimation { target: dot; property: "blurAmt"; to: 0; duration: 300; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }
        }
    }
}
