#!/bin/sh

yes /usr/share/ti/pointclouds/example_point_cloud.xyz | point_cloud_viewer & pid=$! 
{ sleep 60; kill $pid; } 
