cd /usr/share/ti/tidl/examples/segmentation
if cat /proc/device-tree/model | grep "AM574"
then
  ./segmentation -i ./clips/traffic_pixabay_298.mp4 -f 2000 -w 720
fi
