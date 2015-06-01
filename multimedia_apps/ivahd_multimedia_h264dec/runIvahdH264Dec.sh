#!/bin/sh

machine_type="`cat /etc/hostname`"

if [ "$machine_type" = "am57xx-evm" ]
then
    filename="/usr/share/ti/video/ToS-4k-1920_short.mov"
fi

if [ ! -f $filename ]; then
        echo "Video clip not found"
        exit 1
fi

echo ""
echo "Run H.264 Decoding on IVAHD"
echo ""
gst-launch-1.0 playbin uri=file://$filename video-sink="kmssink scale=true" audio-sink=alsasink
