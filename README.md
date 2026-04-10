# log-archive.sh

A CLI tool to compress and archive logs from any directory, with timestamped filenames and an activity log for auditing.

---

## Usage

```bash
./log-archive.sh <log-directory>
```

**Examples:**
```bash
./log-archive.sh /var/log
./log-archive.sh /home/user/app/logs
```

---

## Features

- Accepts any log directory as a CLI argument
- Compresses logs into a `.tar.gz` file with a timestamped name
- Stores archives in `~/log_archives/`
- Logs every archive operation (date, time, source, size) to an activity file
- Displays the last 5 archive operations on each run
- Graceful error handling for missing directories and permission issues

---

## Output Format

Archives are named using the date and time of creation:

```
logs_archive_20240816_100648.tar.gz
```

Activity is logged to `~/log_archives/archive_activity.log`:

```
[2024-08-16 10:06:48] Archived '/var/log' -> '~/log_archives/logs_archive_20240816_100648.tar.gz' | Files: 42 | Size: 1.3M
```

---

## Requirements

- Linux / macOS (any Unix-based system)
- Bash 4+
- `tar` — available on all Unix systems by default

---

## Setup

```bash
chmod +x log-archive.sh
sudo ./log-archive.sh /var/log
```

> `sudo` is recommended when archiving system directories like `/var/log`.

---

## Project Reference

This project is part of the [roadmap.sh](https://roadmap.sh) curriculum:
👉 https://roadmap.sh/projects/log-archive-tool

---

## License

MIT — free to use, modify, and distribute.
