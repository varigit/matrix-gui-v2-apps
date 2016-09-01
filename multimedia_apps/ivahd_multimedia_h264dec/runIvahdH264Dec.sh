#!/bin/sh

machine_type="`cat /etc/hostname`"

filename="/usr/share/ti/video/TearOfSteel-Short-1920x800.mov"

AUDIO_SINK="alsasink"

if cat /proc/device-tree/model | grep "IDK"
then
  if modetest | grep "HDMI" | grep "disconnected" > /dev/null
  then
    # Use audio fakesink for IDK when HDMI is disconnected
    AUDIO_SINK="fakesink"
  fi
else
  if modetest | grep "HDMI"
  then
    # HDMI enabled
    if ! modetest | grep "HDMI" | grep "disconnected" > /dev/null
    then
      # HDMI connected, use audio over HDMI
      AUDIO_CARD=$(aplay -l | grep -i hdmi | grep -i -o 'card [0-9]*' | grep -o [0-9])
    else
      AUDIO_CARD=$(aplay -l | grep -i -v hdmi | grep -i -o 'card [0-9]*' | grep -o [0-9])
      amixer cset -c $AUDIO_CARD name='Line Playback Switch' On
      amixer cset -c $AUDIO_CARD name='PCM Playback Volume' 127
    fi
  fi
  AUDIO_SINK="$AUDIO_SINK device=hw:$AUDIO_CARD,0"
fi

if [ ! -f $filename ]; then
        echo "Video clip not found"
        exit 1
fi

echo ""
echo "Run H.264 Decoding on IVAHD"
echo ""
gst-launch-1.0 playbin uri=file://$filename audio-sink="$AUDIO_SINK" video-sink="kmssink scale=true"
