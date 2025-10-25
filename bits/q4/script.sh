#!/bin/bash

EMAIL_FILE="emails.txt"
VALID_EMAIL_FILE="valid_emails.txt"
VALID_EMAIL_REGEX='^[a-zA-Z0-9]+@[a-zA-Z]+\.\com$'

while true; do
    echo
    echo "==== Email Menu ===="
    echo "1. Add email"
    echo "2. Get valid emails"
    echo "3. Exit"
    read -p "Choose an option [1-3]: " choice

    case "$choice" in
        1)
            read -p "Enter email to add: " email
            echo "$email" >> "$EMAIL_FILE"
            echo "Email added to $EMAIL_FILE."
            ;;
        2)
            if [[ ! -f "$EMAIL_FILE" ]]; then
                echo "No email file found. Please add some emails first."
            else
                > "$VALID_EMAIL_FILE"
                while IFS= read -r email; do
                    if [[ "$email" =~ $VALID_EMAIL_REGEX ]]; then
                        echo "$email" >> "$VALID_EMAIL_FILE"
                    fi
                done < "$EMAIL_FILE"
                echo "Valid emails saved to $VALID_EMAIL_FILE."
            fi
            ;;
        3)
            echo "Exiting..."
            break
            ;;
        *)
            echo "Invalid option. Please choose 1, 2, or 3."
            ;;
    esac
done

