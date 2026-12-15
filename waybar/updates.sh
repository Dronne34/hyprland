#!/usr/bin/env bash

updates=$(checkupdates 2>/dev/null)
count=$(echo "$updates" | sed '/^$/d' | wc -l)

if [ "$count" -gt 0 ]; then
    # Construiește tooltip-ul cu primele 20 de pachete, separate prin \n valid pentru JSON
    tooltip=$(echo "$updates" | head -n 20 | awk '{printf "%s\\n", $0}' | sed 's/\\n$//')
    printf '{"text":"%s","tooltip":"%s"}\n' "$count" "$tooltip"
else
    # Returnează text gol ca modulul să se ascundă când nu sunt update-uri
    printf '{"text":"","tooltip":""}\n'
fi
