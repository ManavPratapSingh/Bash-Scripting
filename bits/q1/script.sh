#!/bin/bash

file="fruitlist.txt"

if [ $# -eq 0 ]; then
	while read -r name vit price qty; do
		total=$((price*qty))
		echo "$name $total"
	done < "$file"
elif [ $# -eq 1 ]; then
	arg="$1"
	if [[ "$arg" =~ ^[A-Za-z]$ ]]; then
		total=0 fruits=""
		while read -r name vit price qty; do
			if [[ "$vit" == "$arg" ]]; then
				fruits="$fruits $name"
				ftot=$((price * qty))
				total=$((total + ftot))
			fi
		done < "$file"
		fruits=$(echo "$fruits" | sed 's/^ //')
		echo "$fruits $total"
	elif [[ "$arg" =~ ^[0-9]+$ ]]; then
		while read -r name vit price qty; do
			if [ "$price" -le "$arg" ]; then
				echo "$name"
			fi
		done < "$file"
	else 
		found=0
		lowarg=$(echo "$arg" | tr '[:upper:]' '[:lower:]')
		while read -r name vit price qty; do 
			lowname=$(echo "$name" | tr '[:upper:]' '[:lower:]')
			if [ "$lowarg" = "$lowname" ]; then
				found=1
				echo "$vit $price"
			fi
		done < "$file"
		[ $found -eq 0 ] && echo "fruit not found"
	fi
else 
	echo "Error: Arguments more than expected!"
fi
