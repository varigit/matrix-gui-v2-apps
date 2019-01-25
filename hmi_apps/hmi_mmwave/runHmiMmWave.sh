#!/bin/bash

/etc/init.d/weston stop
sleep 1

mmwavegesture_hmi 1 -platform eglfs

/etc/init.d/weston start
sleep 1
