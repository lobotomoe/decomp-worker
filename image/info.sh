#!/bin/bash
# What this machine is, in one call. --json for a program.
set -euo pipefail
built="$(cat /etc/decomp-worker/built)"
cores="$(nproc)"
# /proc/meminfo is the host's: a container on vast.ai is held to its cgroup's
# limit (64 GB on a 94 GB host), and past it the kernel kills processes.
host_memory="$(awk '/MemTotal/ { printf "%d", $2 / 1048576 }' /proc/meminfo)"
limit="$(cat /sys/fs/cgroup/memory.max 2>/dev/null || echo max)"
if [ "$limit" = max ]; then memory=$host_memory; else memory=$(( limit / 1073741824 )); fi
disk="$(df -BG --output=avail / | tail -1 | tr -dc 0-9)"
if [ "${1:-}" = "--json" ]; then
	printf '{"image":"decomp-worker","built":"%s","cores":%s,"memory_gb":%s,"host_memory_gb":%s,"disk_free_gb":%s,"open_files":%s,"wine":"%s"}\n' \
		"$built" "$cores" "$memory" "$host_memory" "$disk" "$(ulimit -n)" "$(wine --version 2>/dev/null)"
	exit 0
fi
echo "decomp-worker built $built: $cores cores, $memory GB memory (host $host_memory GB), $disk GB free, $(ulimit -n) open files"
cat /etc/decomp-worker/AGENTS.md
