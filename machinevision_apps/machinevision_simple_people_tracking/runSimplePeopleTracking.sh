#!/bin/sh

machine_type="`cat /etc/hostname`"
echo "Simple People Tracking TOF demo started!"
SimplePeopleTracking -w 160 -h 120 -f 30
