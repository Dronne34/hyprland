#!/bin/bash

mkdir -p output

for song in *.mp3 *.flac *.m4a; do
    [ -e "$song" ] || continue
    
    ext="${song##*.}"
    tmp_cover="/tmp/cover_resize_temp.jpg"
    
    # 1. Extrage, decupează centrul (fără benzi negre) și redimensionează la 256x256
    ffmpeg -y -i "$song" -an -vf "scale=256:256:force_original_aspect_ratio=increase,crop=256:256" "$tmp_cover" -loglevel error
    
    # 2. Dacă melodia a avut o copertă, o reintegrează fără să recodeze sunetul
    if [ -f "$tmp_cover" ]; then
        if [ "$ext" = "mp3" ]; then
            ffmpeg -y -i "$song" -i "$tmp_cover" -map 0:a -map 1:v -c:a copy -id3v2_version 3 -metadata:s:v title="Album cover" -metadata:s:v comment="Cover (front)" "output/$song" -loglevel error
        elif [ "$ext" = "flac" ]; then
            ffmpeg -y -i "$song" -i "$tmp_cover" -map 0:a -map 1:v -c:a copy -disposition:v attached_pic "output/$song" -loglevel error
        else
            # Pentru m4a / mp4
            ffmpeg -y -i "$song" -i "$tmp_cover" -map 0:a -map 1:v -c:a copy -c:v mjpeg -disposition:v attached_pic "output/$song" -loglevel error
        fi
        
        echo "Actualizat: output/$song"
        rm -f "$tmp_cover"
    else
        echo "Ignorat (nu are copertă încorporată): $song"
    fi
done
