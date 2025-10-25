#!/bin/bash

INPUT_FILE="paragraph.txt"
BEGIN_FILE="beginning.txt"
END_FILE="ending.txt"

# Check if an option is passed
if [ $# -eq 0 ]; then
  echo " 1 : Words beginning with a vowel → beginning.txt"
  echo " 2 : Words ending with a vowel → ending.txt"
  echo " 3 : Words beginning and ending with the same letter (printed on screen)"
  exit 1
fi

# Process words
for word in $(tr -cs '[:alnum:]' '[\n*]' < "$INPUT_FILE"); do
  lower_word=$(echo "$word" | tr '[:upper:]' '[:lower:]')
  first_letter=${lower_word:0:1}
  last_letter=${lower_word: -1}

  case "$1" in
    1)
      [[ "$first_letter" =~ [aeiou] ]] && echo "$word" >> "$BEGIN_FILE"
      ;;
    2)
      [[ "$last_letter" =~ [aeiou] ]] && echo "$word" >> "$END_FILE"
      ;;
    3)
      if [[ "$first_letter" == "$last_letter" ]]; then
        echo "$word"
      fi
      ;;
    *)
      echo "Invalid option. Use 1, 2, or 3."
      exit 1
      ;;
  esac
done

