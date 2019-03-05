cd /usr/share/ti/tidl/examples/ssd_multibox
if cat /proc/device-tree/model | grep "AM574"
then
  ./ssd_multibox -p 40 -d 1 -e 2 -f 1000 -i ./clips/pexels_videos_3623.mp4
fi

