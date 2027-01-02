
#!/usr/bin/env python3
import imaplib
import email
from email.header import decode_header
import json
import os
import subprocess
import time

IMAP_SERVER = "imap." + "gmail.com"
EMAIL = "@gmail.com"
PASSWORD = "****"
STATE_FILE = "/tmp/hypr_mail_count"
SOUND_FILE = "/usr/share/sounds/freedesktop/stereo/complete.oga"
ICON_FILE = os.path.expanduser("~/.local/share/icons/gmail.png")

def decode_mime_words(s):
    if not s:
        return ""
    decoded_fragments = decode_header(s)
    result = ""
    for fragment, encoding in decoded_fragments:
        if isinstance(fragment, bytes):
            result += fragment.decode(encoding or "utf-8", errors="ignore")
        else:
            result += fragment
    return result

# Reîncearcă de 4 ori la interval de 3 secunde (util după trezirea din suspend)
for attempt in range(4):
    try:
        mail = imaplib.IMAP4_SSL(IMAP_SERVER, timeout=10)
        mail.login(EMAIL, PASSWORD)
        mail.select("inbox")

        status, response = mail.search(None, 'UNSEEN')
        unread_ids = response[0].split()
        unread_count = len(unread_ids)

        last_count = None
        if os.path.exists(STATE_FILE):
            with open(STATE_FILE, "r") as f:
                try:
                    last_count = int(f.read().strip())
                except ValueError:
                    last_count = None

        with open(STATE_FILE, "w") as f:
            f.write(str(unread_count))

        if last_count is not None and unread_count > last_count:
            new_emails = unread_count - last_count
            latest_id = unread_ids[-1]
            
            _, msg_data = mail.fetch(latest_id, '(BODY.PEEK[HEADER.FIELDS (SUBJECT FROM)])')
            raw_header = msg_data[0][1]
            msg = email.message_from_bytes(raw_header)
            
            subject = decode_mime_words(msg.get("Subject", "Fără subiect"))
            sender = decode_mime_words(msg.get("From", "Expeditor necunoscut"))

            title = f"Email nou ({new_emails})" if new_emails > 1 else "Email nou pe Gmail"
            body = f"<b>De la:</b> {sender}\n<b>Subiect:</b> {subject}"

            cmd = ["notify-send", "-a", "Gmail"]
            if os.path.exists(ICON_FILE):
                cmd.extend(["-i", ICON_FILE])
            cmd.extend([title, body])
            subprocess.run(cmd)

            if os.path.exists(SOUND_FILE):
                subprocess.Popen(["paplay", SOUND_FILE])

        mail.logout()

        if unread_count > 0:
            output = {
                "text": f"<span color='#f38ba8' size='15000'>\U000f01ee</span> {unread_count}",
                "tooltip": f"Ai {unread_count} emailuri necitite",
                "class": "unread"
            }
        else:
            output = {
                "text": "<span color='#a6adc8' size='15000'>\U000f01ee</span> 0",
                "tooltip": "Niciun email nou",
                "class": "read"
            }

        print(json.dumps(output))
        break  # A reușit, ieșim din buclă

    except Exception as e:
        if attempt < 3:
            time.sleep(3)  # Așteaptă 3 secunde ca să se reconecteze internetul
        else:
            output = {
                "text": "<span color='#f38ba8' size='15000'>\U000f01ee</span> !",
                "tooltip": f"Eroare: {str(e)}",
                "class": "error"
            }
            print(json.dumps(output))
