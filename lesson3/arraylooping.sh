#!/bin/bash

list=(one two three four five)
echo $list
echo ${list[@]}

for item in ${list[@]}; do echo -n $item | wc -c; done
