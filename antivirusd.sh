#!/bin/bash

# antivirus_scrpt.sh dir malicious_dir interval_secs

# translate inputs
dir="$1"
malicious_dir="$2"
interval_secs="$3"

# make sure the quarantine directory exists
mkdir -p "$malicious_dir" || exit 1

# first scan
shopt -s nullglob # avoid crashing if dir is empty
for f in "$dir"/* ; do
    # *.scr means scan if file extension is .scr
    # the grep sentence flags analysis:
    # -q : 0 -> identical , 1 -> different , 2 -> error (output in silent mode)
    # -E : multiple keywords
    # -i : ignore if upper-case or lower-case

    if [[ "$f" == *.exe || "$f" == *.bat || "$f" == *.scr || "$f" == *.ps1 || "$f" == *.vbs ]] ||  grep -q -E -i "virus|malware|ransomware|worm|trojan" "$f" ; then
        # add file to malicious_dir, delete it from dir only if the copy worked
        if cp "$f" "$malicious_dir"/ && rm "$f"; then
            echo "$f is malicious and it is DELETED"
        fi
    fi
done

ls -l "$dir" > directory-info.last # original directory content

while true; do
    ls -l "$dir" > directory-info.new # check the directory again 
    diff directory-info.new directory-info.last # 0 -> identical , 1 -> different , 2 -> error
    result_diff="$?"
    if [ "$result_diff" -eq 1 ]; then # $? means the result of the diff, -ne means not equall , -eq means equall
        # scan dir
        for f in "$dir"/* ; do
            if [[ "$f" == *.exe || "$f" == *.bat || "$f" == *.scr || "$f" == *.ps1 || "$f" == *.vbs ]] ||  grep -q -E -i "virus|malware|ransomware|worm|trojan" "$f" ; then
                # add file to malicious_dir, delete it from dir only if the copy worked
                if cp "$f" "$malicious_dir"/ && rm "$f"; then
                    echo "$f is malicious and it is DELETED"
                fi
            fi
        done 

        ls -l "$dir" > directory-info.new # update directory content
        cp directory-info.new directory-info.last # make them all the same
        sleep "$interval_secs"      

    elif [ "$result_diff" -eq 0 ]; then # the same
        sleep "$interval_secs"
    else 
        echo "Error"
        break
    fi
done