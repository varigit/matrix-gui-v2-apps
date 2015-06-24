#!/bin/sh

machine_type="`cat /etc/hostname`"

filename="/usr/share/ti/video/TearOfSteel-Short-1280x720.265"

if [ ! -f $filename ]; then
        echo "Video clip not found"
        exit 1
fi
echo ""
echo "Running HEVC ARM Decoder"
echo ""

cd /usr/share/ti/examples/h265vdec/
h265vdec_pp Testparams.cfg
cd -
