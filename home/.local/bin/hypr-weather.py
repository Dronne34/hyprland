
#!/usr/bin/env python3
import urllib.request
import json
import time

# Coordonate Vaslui (le poți schimba pentru orice oraș)
LAT = 46.6407
LON = 27.7276

BASE = "https://" + "api.open-meteo" + ".com/v1/forecast"
URL = (
    f"{BASE}?latitude={LAT}&longitude={LON}"
    "&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m"
    "&daily=weather_code,temperature_2m_max,temperature_2m_min"
    "&timezone=auto&forecast_days=3"
)

WMO_CODES = {
    0: ("☀️", "#f9e2af", "Senin"),
    1: ("🌤️", "#f9e2af", "Predominant senin"),
    2: ("⛅", "#fab387", "Parțial noros"),
    3: ("☁️", "#bac2de", "Noros"),
    45: ("🌫️", "#a6adc8", "Ceață"),
    48: ("🌫️", "#a6adc8", "Ceață cu chiciură"),
    51: ("🌦️", "#89b4fa", "Burniță ușoară"),
    53: ("🌦️", "#89b4fa", "Burniță"),
    55: ("🌦️", "#89b4fa", "Burniță deasă"),
    61: ("🌧️", "#74c7ec", "Ploaie ușoară"),
    63: ("🌧️", "#74c7ec", "Ploaie"),
    65: ("🌧️", "#74c7ec", "Ploaie abundentă"),
    71: ("🌨️", "#cdd6f4", "Ninsoare ușoară"),
    73: ("❄️", "#cdd6f4", "Ninsoare"),
    75: ("❄️", "#cdd6f4", "Ninsoare abundentă"),
    77: ("❄️", "#cdd6f4", "Fulgi de zăpadă"),
    80: ("🌦️", "#74c7ec", "Averse de ploaie"),
    81: ("🌧️", "#74c7ec", "Averse moderate"),
    82: ("🌧️", "#74c7ec", "Averse puternice"),
    85: ("🌨️", "#cdd6f4", "Averse de ninsoare"),
    86: ("❄️", "#cdd6f4", "Viscol / ninsoare"),
    95: ("⛈️", "#f38ba8", "Furtună"),
    96: ("⛈️", "#f38ba8", "Furtună cu grindină"),
    99: ("⛈️", "#f38ba8", "Furtună puternică")
}

for attempt in range(4):
    try:
        req = urllib.request.urlopen(URL, timeout=10)
        data = json.loads(req.read().decode("utf-8"))

        curr = data["current"]
        temp = round(curr["temperature_2m"])
        feels = round(curr["apparent_temperature"])
        wind = round(curr["wind_speed_10m"])
        code = curr["weather_code"]

        icon, color, desc = WMO_CODES.get(code, ("\U000f0590", "#cdd6f4", "Necunoscut"))

        daily = data["daily"]
        forecast_lines = [
            f"<b>Vaslui: {desc}</b>",
            f"Temperatura: {temp}°C (se simte ca {feels}°C)",
            f"Vânt: {wind} km/h\n"
        ]
        for i in range(len(daily["time"])):
            date_str = daily["time"][i]
            d_min = round(daily["temperature_2m_min"][i])
            d_max = round(daily["temperature_2m_max"][i])
            d_code = daily["weather_code"][i]
            d_icon, _, d_desc = WMO_CODES.get(d_code, ("\U000f0590", "", ""))
            forecast_lines.append(f"{date_str}: {d_icon} {d_min}° / {d_max}°C ({d_desc})")

        output = {
            "text": f"<span color='{color}' size='15000'>{icon}</span> {temp}°C",
            "tooltip": "\n".join(forecast_lines),
            "class": "weather"
        }
        print(json.dumps(output))
        break

    except Exception as e:
        if attempt < 3:
            time.sleep(3)
        else:
            output = {
                "text": "<span color='#f38ba8' size='15000'>\U000f0590</span> !",
                "tooltip": f"Eroare meteo: {str(e)}",
                "class": "error"
            }



            print(json.dumps(output))
