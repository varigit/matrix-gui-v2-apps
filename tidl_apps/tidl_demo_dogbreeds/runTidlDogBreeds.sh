cd /usr/share/ti/tidl/examples/classification

if cat /proc/device-tree/model | grep "AM574"
then
  ./tidl_classification -g 2 -d 1 -e 2 -l ./toydogsnet.txt -s ./toydogsclasses.txt -i ./clips/toydogs_854x480.mp4 -c ./stream_config_toydogs.txt
else
  numdsp=2
  if cat /proc/device-tree/model | grep "AM571"
  then
    numdsp=1
  fi
  echo "NUMDSPs is $numdsp"
  ./tidl_classification -g 1 -d $numdsp -e 0 -l ./toydogsnet.txt -s ./toydogsclasses.txt -i ./clips/toydogs_854x480.mp4 -c ./stream_config_toydogs.txt
fi
