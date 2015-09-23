#!/bin/sh

machine_type="`cat /etc/hostname`"

echo ""
echo "Run VIP, VPE, Ducati MPEG4 Encode, Ducati MPEG4 Decode and Display"
echo ""

gst-launch-1.0 -e v4l2src device=/dev/video1 num-buffers=1000 io-mode=4 ! 'video/x-raw, format=(string)YUY2, width=(int)640, height=(int)480' ! vpe num-input-buffers=8 ! 'video/x-raw, format=(string)NV12, width=(int)800, height=(int)480' ! videoparse width=800 height=480 format=nv12 framerate=30 !  queue max-size-buffers=8 ! ducatimpeg4enc bitrate=4000 rate-preset=1 ! queue max-size-buffers=8 !  mpeg4videoparse ! ducatimpeg4dec ! kmssink
