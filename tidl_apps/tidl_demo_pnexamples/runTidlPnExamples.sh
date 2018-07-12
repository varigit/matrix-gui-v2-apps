cd /usr/share/ti/tidl/examples/classification

./tidl_classification -n 2 -t d -l ./imagenet.txt -s ./classlist.txt -i ./clips/test2.mp4 -c ./stream_config_j11_v2.txt & pid=$!
{ sleep 90; kill $pid; }

