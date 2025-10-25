#!/bin/bash

if [ ${1,,} = Manav ]; then
	echo Welcome Boss!
elif [ ${1,,} = help ]; then
	echo No worries just type your name as the argument
else 
	echo Who da fuk is u?
fi

