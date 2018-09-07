cd /usr/share/ti/tidl/examples/classification

./tidl_classification -g 2 -d 1 -e 1 -l ./imagenet.txt -s ./classlist.txt -i ./clips/test2.mp4 -c ./stream_config_j11_v2.txt & pid=$!

{ sleep 3600; kill $pid; }

