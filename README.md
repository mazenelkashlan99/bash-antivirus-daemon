# Simple Antivirus Daemon

A small antivirus written in Bash. It watches a directory, moves files that look malicious into quarantine, and lets you review them afterwards.

Lab 2 for **CC373: Operating Systems**, Computer and Communication Engineering, Faculty of Engineering, Alexandria University.

## Overview

| File | Purpose |
| --- | --- |
| `antivirusd.sh` | Daemon that monitors a directory and quarantines malicious files |
| `restore.sh` | Interactive tool to restore or permanently delete quarantined files |
| `Makefile` | Shortcuts for running both scripts, plus the setup step |
| `testdir/` | Sample files for trying the project |

### Folder hierarchy

```text
.
├── antivirusd.sh
├── restore.sh
├── Makefile
├── README.md
├── LICENSE
├── .gitignore
└── testdir/
    ├── bad.exe
    ├── hello.txt
    ├── message.txt
    ├── normal.sh
    ├── random_file.dat
    ├── ransom5.ps1
    ├── research.txt
    ├── setup.exe
    ├── suspicious.exe
    ├── trojan2.bat
    ├── update.bat
    └── virus.exe
```

The sample files are harmless: they are either empty or contain a line of plain text.

These are created when the project runs and are not committed:

- `malicious_dir/`: the quarantine directory
- `directory-info.last` and `directory-info.new`: directory snapshots used to detect changes

## Prerequisites

- Ubuntu or another Linux distribution
- Bash, `grep`, and `diff`, which come with Ubuntu
- `make`

Install `make` with:

```bash
sudo apt update
sudo apt install make
```

## Usage

Run all commands from the project folder. Do not run the daemon and the restore tool at the same time.

### 1. Make the scripts executable

```bash
chmod +x antivirusd.sh restore.sh
```

### 2. Run the antivirus

```bash
make daemon
```

Plain `make` does the same. It creates `malicious_dir` if needed, then checks `testdir` every 5 seconds. Press `Ctrl+C` to stop it.

Output on the sample files:

```text
testdir/bad.exe is malicious and it is DELETED
testdir/message.txt is malicious and it is DELETED
testdir/ransom5.ps1 is malicious and it is DELETED
...
```

To see it react to a change, add a file from a second terminal while it runs:

```bash
echo "this is a worm" > testdir/new.txt
```

### 3. Review quarantined files

```bash
make restore
```

Pick a file by its number, then choose an action:

| Input | Action |
| --- | --- |
| `1` | Restore the file to the monitored directory (false positive) |
| `2` | Permanently delete the file |
| `3` | Leave it in quarantine and return to the list |

The tool exits when the quarantine is empty. Press `Ctrl+C` or `Ctrl+D` to leave earlier.

### Running the scripts directly

Use this to choose your own directories and interval. The daemon creates the quarantine directory if it does not exist.

```bash
./antivirusd.sh <dir> <malicious_dir> <interval-secs>
./restore.sh <dir> <malicious_dir>
```

### Resetting the sample files

The daemon removes flagged files from `testdir`. To get the committed versions back:

```bash
git restore testdir
```

## How it works

1. The daemon scans the directory once when it starts.
2. It saves the output of `ls -l` to `directory-info.last`.
3. At every interval it saves a new listing to `directory-info.new` and compares the two with `diff`.
4. If they differ, it prints the difference, scans the directory again, and updates `directory-info.last`. If they match, it waits for the next interval.

Each malicious file is reported in the terminal, copied to the quarantine directory, and removed from the monitored directory. If the copy fails, the original is left in place.

## Detection rules

A file is malicious if it matches **either** rule:

| Rule | Values |
| --- | --- |
| Extension | `.exe` `.bat` `.vbs` `.scr` `.ps1` |
| Content (case-insensitive) | `virus` `trojan` `malware` `worm` `ransomware` |

Both lists are hardcoded in the `if` condition inside the scan loops of `antivirusd.sh`. The condition appears **twice**, so any change must be made in both places:

- the first scan, before the `while` loop
- the scan inside the `while` loop, which runs when a change is detected

The `[[ ... ]]` part of the condition holds the extensions, and the `grep` pattern holds the keywords.

## Limitations

- Only files directly inside the monitored directory are scanned, not subdirectories.
- A restored file is flagged again on the next scan, because there is no whitelist.

## License

Released under the BSD 3-Clause License. See [LICENSE](LICENSE).
