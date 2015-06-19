#!/bin/sh

machine_type="`cat /etc/hostname`"

if [ "$machine_type" = "am57xx-evm" ]
then
    filename="/usr/share/ti/video/TearOfSteel-Short-1920x800.mov"

    amixer cset name='Line Playback Switch' On
    amixer cset name='PCM Playback Volume' 127
fi

if [ ! -f $filename ]; then
        echo "Video clip not found"
        exit 1
fi

echo ""
echo "Run H.264 Decoding on IVAHD"
echo ""
gst-launch-1.0 playbin uri=file://$filename video-sink="kmssink scale=true" audio-sink=alsasink
