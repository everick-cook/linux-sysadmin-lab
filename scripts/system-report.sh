#!/bin/bash
# system-report.sh
# Quick health snapshot of the local Linux host.
# Author: Everick Cook

echo "==================================================="
echo " SYSTEM REPORT"
echo " Generated: $(date)"
echo "==================================================="
echo ""

echo "--- Hostname ---"
hostname
echo ""

echo "--- Uptime ---"
uptime -p
echo ""

echo "--- Disk usage (human-readable) ---"
df -h --output=source,size,used,avail,pcent,target | grep -v tmpfs
echo ""

echo "--- Memory usage ---"
free -h
echo ""

echo "--- Top 5 CPU-using processes ---"
ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -n 6
echo ""

echo "==================================================="
echo " End of report"
echo "==================================================="
