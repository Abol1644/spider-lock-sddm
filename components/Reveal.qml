import QtQuick
import QtQuick.Effects

// Spider Lock: scale + blur entrance animation for any item.
Item {
    id: r
    property Item target: null
    property int delay: 0
    property int duration: 480
    property real blurValue: 0
    visible: false

    Component {
        id: fx
        MultiEffect {
            blurEnabled: true
            blurMax: 48
            blur: r.blurValue
            autoPaddingEnabled: true
        }
    }

    function play() {
        if (!target)
            return;
        anim.stop();
        target.opacity = 0;
        target.scale = 0.7;
        blurValue = 1;
        target.layer.effect = fx;
        target.layer.enabled = true;
        anim.start();
    }

    SequentialAnimation {
        id: anim
        PauseAnimation { duration: r.delay }
        ParallelAnimation {
            NumberAnimation { target: r.target; property: "opacity"; to: 1; duration: r.duration; easing.type: Easing.OutCubic }
            NumberAnimation { target: r.target; property: "scale"; to: 1; duration: r.duration; easing.type: Easing.OutBack }
            NumberAnimation { target: r; property: "blurValue"; to: 0; duration: r.duration; easing.type: Easing.OutCubic }
        }
        ScriptAction { script: { if (r.target) r.target.layer.enabled = false; } }
    }
}
