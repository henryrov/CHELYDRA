#!/bin/sh

PCB_WD=$(pwd)/chelydra_pcb
HDL_WD=$(pwd)/chelydra_hdl

cd ./chelydra_pcb
find ./ -type f | xargs sed -i "s#\${PCB_WD}#${PCB_WD}#g"
cd ../chelydra_hdl
find ./ -type f | xargs sed -i "s#\${HDL_WD}#${HDL_WD}#g"
