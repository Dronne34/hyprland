#!/usr/bin/env bash
layout=$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.tiledLayout // empty')

case "$layout" in
    monocle)
        echo '{"text": "M", "tooltip": "Layout: Monocle", "class": "monocle"}'
        ;;
    dwindle)
        echo '{"text": "D", "tooltip": "Layout: Dwindle (Fibonacci)", "class": "dwindle"}'
        ;;
    *)
        echo '{"text": "", "class": "master"}'
        ;;
esac
