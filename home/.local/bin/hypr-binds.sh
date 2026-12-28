#!/usr/bin/env bash

if pkill -x wofi; then
  exit 0
fi

CHOICE=$(python3 - <<'PY' | wofi --dmenu --insensitive --allow-markup --prompt "Hyprland Keybinds:" --width 1200 --height 900 --hide-scroll
import re, os, html

files = [
    os.path.expanduser("~/.config/hypr/binds.lua"),
    os.path.expanduser("~/.config/hypr/pertag.lua"),
]

last_comment = ""
for path in files:
    if not os.path.exists(path):
        continue
    with open(path) as f:
        for line in f:
            s = line.strip()
            if s.startswith("--"):
                last_comment = s.lstrip("- ").strip()
                continue
            m = re.match(r'^hl\.bind\(\s*([^,]+?)\s*,\s*(.+)', s)
            if m:
                key_raw, action_raw = m.group(1), m.group(2)
                key = key_raw.replace('mainMod .. "', 'ALT').replace('mainMod', 'ALT').replace('"', '').replace(' .. ', ' ').strip()
                key = re.sub(r'\s+', ' ', key)

                cmd_m = re.search(r'hl\.dsp\.exec_cmd\(\s*"(.+?)"\s*\)', action_raw)
                exec_str = cmd_m.group(1) if cmd_m else ""

                act_clean = re.sub(r'\)\s*(,\s*\{.*\})?$', '', action_raw)
                act_clean = act_clean.replace('hl.dsp.exec_cmd(', '').replace('hl.dsp.', '').replace('function()', 'Funcție Lua')

                desc = last_comment if last_comment else act_clean
                if len(desc) > 45:
                    desc = desc[:42] + "..."

                raw_cmd = exec_str if exec_str else act_clean
                short_cmd = raw_cmd if len(raw_cmd) <= 38 else raw_cmd[:35] + "..."

                k_esc = html.escape(f"{key:<22}")
                d_esc = html.escape(desc)
                c_esc = html.escape(short_cmd)

                print(f"<tt><b>{k_esc}</b></tt> <i>{d_esc}</i>  <span color='gray'>[{c_esc}]</span>")
                last_comment = ""
PY
)

[ -z "$CHOICE" ] && exit 0

CMD=$(printf "%s" "$CHOICE" | sed -n "s/.*<span color='gray'>\[\(.*\)\]<\/span>.*/\1/p")

if [[ -n "$CMD" && "$CMD" != "Funcție Lua" && "$CMD" != window.* && "$CMD" != focus* && "$CMD" != exit* && "$CMD" != *... ]]; then
  setsid -f sh -c "$CMD" >/dev/null 2>&1
fi
