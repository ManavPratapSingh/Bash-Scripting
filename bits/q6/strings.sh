#!/bin/bash

FILE="paragraph.txt"

# Check no of arguments
if [ $# -eq 0 ]; then
  echo "Usage:"
  echo "./strings.sh words              → count no of words"
  echo "./strings.sh lines              → count no of lines"
  echo "./strings.sh lookup <text>      → count occurrences of <text>"
  echo "./strings.sh replace <old> <new>→ replace all <old> with <new>"
  exit 1
fi

# Handle commands
if [ "$1" = "words" ]; then
  wc -w < "$FILE"

elif [ "$1" = "lines" ]; then
  wc -l < "$FILE"

elif [ "$1" = "lookup" ] && [ $# -eq 2 ]; then
  grep -o -w "$2" "$FILE" | wc -l

elif [ "$1" = "replace" ] && [ $# -eq 3 ]; then
  sed -i "s/\b$2\b/$3/g" "$FILE"
  echo "All occurrences of '$2' replaced with '$3'."

else
  echo "Invalid usage or arguments."
  echo "Use './strings.sh' with no args to see help."
fi

