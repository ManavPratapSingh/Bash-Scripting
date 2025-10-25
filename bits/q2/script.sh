#!/bin/bash

TODO_FILE="todo.txt"
MAX_SERIALS=8

# Ensure the file exists
touch "$TODO_FILE"

option="$1"
shift

case "$option" in
    "" )
        # Show tasks not completed
        awk '$NF != 2' "$TODO_FILE"
        ;;

    display )
        echo "S.No | Task                                        | Status"
        echo "--------------------------------------------------------------"
        awk '
        {
            status = ($NF == 0 ? "Not Started" : ($NF == 1 ? "Doing" : "Complete"));
            task = "";
            for (i = 2; i < NF; i++) {
                task = task $i " ";
            }
            task = task $(NF-1);
            printf "%-6s| %-45s| %s\n", $1, task, status;
        }' "$TODO_FILE"
        ;;

    add )
        if [ $# -eq 0 ]; then
            echo "Error: No task provided."
            exit 1
        fi

        if [ -s "$TODO_FILE" ]; then
            serial=$(awk 'END {print $1 + 1}' "$TODO_FILE")
        else
            serial=1
        fi

        task="$*"
        echo "$serial $task 0" >> "$TODO_FILE"
        echo "Task added: [$serial] $task"
        ;;

    todo )
        awk '$NF == 0' "$TODO_FILE"
        ;;

    doing )
        awk '$NF == 1' "$TODO_FILE"
        ;;

    complete )
        awk '$NF == 2' "$TODO_FILE"
        ;;

    mark_complete )
        if [ $# -eq 0 ] || [ $# -gt $MAX_SERIALS ]; then
            echo "Error: Please provide 1 to $MAX_SERIALS serial numbers."
            exit 1
        fi

        for id in "$@"; do
            if ! [[ "$id" =~ ^[0-9]+$ ]]; then
                echo "Invalid serial number: $id"
                continue
            fi

            awk -v sid="$id" '{
                if ($1 == sid) $NF = 2;
                print;
            }' "$TODO_FILE" > tmp && mv tmp "$TODO_FILE"
        done

        echo "Marked as complete: $*"
        ;;

    delete )
        if [ $# -eq 0 ] || [ $# -gt $MAX_SERIALS ]; then
            echo "Error: Please provide 1 to $MAX_SERIALS serial numbers."
            exit 1
        fi

        for id in "$@"; do
            if ! [[ "$id" =~ ^[0-9]+$ ]]; then
                echo "Invalid serial number: $id"
                continue
            fi

            awk -v sid="$id" '$1 != sid' "$TODO_FILE" > tmp && mv tmp "$TODO_FILE"
        done

        echo "Deleted serial numbers: $*"
        ;;

    * )
        echo "Invalid command."
        echo
        echo "Usage:"
        echo "  ./todolist.sh                        # Show tasks not completed"
        echo "  ./todolist.sh display                # Show all tasks with status"
        echo "  ./todolist.sh add <task>            # Add a task"
        echo "  ./todolist.sh todo                  # Show tasks not started"
        echo "  ./todolist.sh doing                 # Show tasks in progress"
        echo "  ./todolist.sh complete              # Show completed tasks"
        echo "  ./todolist.sh mark_complete <ids>   # Mark tasks complete (up to 8)"
        echo "  ./todolist.sh delete <ids>          # Delete tasks (up to 8)"
        exit 1
        ;;
esac

