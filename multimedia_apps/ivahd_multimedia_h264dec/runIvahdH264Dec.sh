#!/bin/sh

machine_type="`cat /etc/hostname`"

if [ "$machine_type" = "am57xx-evm" ]
then
    filename="/usr/share/ti/video/TearOfSteel-Short-1920x800.mov"

    amixer cset name='Line Playback Switch' On
    amixer cset name='PCM Playback Volume' 127
fi

AUDIO_SINK="alsasink"

if modetest | grep "HDMI"
then
  # HDMI enabled
  if ! modetest | grep "HDMI" | grep "disconnected" > /dev/null
  then
  # HDMI connected, use audio over HDMI
    AUDIO_SINK="$AUDIO_SINK device=hw:1,0"
  fi
fi

if cat /proc/device-tree/model | grep "IDK"
then
    # Use alsasink for IDK which has one audio port (HDMI) only
    AUDIO_SINK="alsasink"
fi

if [ ! -f $filename ]; then
        echo "Video clip not found"
        exit 1
fi

echo ""
echo "Run H.264 Decoding on IVAHD"
echo ""
gst-launch-1.0 filesrc location=$filename ! qtdemux name=demux demux.audio_0 ! queue ! decodebin ! $AUDIO_SINK demux.video_0 ! queue ! h264parse ! ducatih264dec ! kmssink scale=true
