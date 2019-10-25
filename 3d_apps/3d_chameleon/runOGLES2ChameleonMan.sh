#!/bin/sh

OGLESDIR=""
OGLESAPP="OGLES2ChameleonMan"

#Check if DISPLAY is set.  If so we assume we are running in WAYLAND
#and will call the Wayland version of the demos if they exist.
if [ "$DISPLAY" == "" ]
then
    OGLESDIR="/usr/bin/SGX/demos/DRM"
else
    OGLESDIR="/usr/bin/SGX/demos/Wayland"
fi

if [ -e "$OGLESDIR/$OGLESAPP" ]
then
    cd $OGLESDIR
    ./$OGLESAPP $1 | grep -i "error" >/dev/null
    if [ "$?" = "0" ]
    then
        echo "Failed to run $OGLESDIR/$OGLESAPP"
        exit 1
    fi
else
    echo "Could not find $OGLESDIR/$OGLESAPP"
    exit 1
fi

echo "Test Completed"
