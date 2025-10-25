#!/bin/bash

echo Please enter your name : 
read nm

case $nm in 
	Manav | Sagar )
		echo Welcome!
		;;
	help)
		echo type your name
		;;
	*)
		echo $nm ? Who da fuk is u? 
		;;
esac

