#!/bin/bash

# restore.sh dir malicious_dir
dir="$1"
malicious_dir="$2"

# check if malicious_dir is empty
# wc -l — counts the number of lines received as ls malicious _dir is an input.
file_number=$(ls "$malicious_dir" | wc -l)
if [ "$file_number" -eq 0 ]; then 
    echo "No malicious files to review."
    exit 0 # for exiting
fi

while true; do    
    # if no files available -> break
    file_number=$(ls "$malicious_dir" | wc -l)
    if [ "$file_number" -eq 0 ]; then 
        echo "No malicious files to review."
        break
    fi

    # list all files by index in malicious_dir
    # save original dir path to go to malicious_dir
    original_dir=$(pwd)

    # if the directory has no files, the script treats it as “zero files”
    shopt -u failglob
    shopt -s nullglob

    # change pwd by cd
    cd "$malicious_dir"
    files=( * )
    total=${#files[@]} # # -> count number of files
    i=0
    echo "total : $total"
    for i in "${!files[@]}"; do # indices of the files array,
        echo "index $((i + 1)) : ${files[i]}"
    done

    cd "$original_dir" # return to original directory

    echo -n "Select index of wanted file : "
    read file_index || break # stop when there is no more input
    if (( file_index >= 1 && file_index <= $total )); then
        echo "File requested : ${files[$((file_index-1))]}"
        echo "Input 1 : Restore this file back into dir (it was a false positive)"
        echo "Input 2 : Permanently delete this file from $malicious_dir (it was genuinely malicious)"
        echo "Input 3: Leave this file as-is and go back to the list"
        echo -n "Enter Input : "
        read user_input || break
        if [ "$user_input" -eq 1 ]; then
            # delete the quarantined copy only if the restore worked
            if cp "$malicious_dir"/"${files[$((file_index-1))]}" "$dir"/; then
                rm "$malicious_dir"/"${files[$((file_index-1))]}"
                echo "Restored ${files[$((file_index-1))]} to $dir."
            else
                echo "Could not restore ${files[$((file_index-1))]}, it is still in $malicious_dir."
            fi
        elif [ "$user_input" -eq 2 ]; then
            rm "$malicious_dir"/"${files[$((file_index-1))]}"
            echo "${files[$((file_index-1))]} permanently deleted."
        elif [ "$user_input" -eq 3 ]; then
            echo "${files[$((file_index-1))]} left as it is"
        else
            echo "Select correct input"
        fi
    else
        echo "Select correct value of index"
    fi 
done