#!/bin/bash
# Heartbeat: write one timestamped line every 5 seconds.
# Each line goes to stdout (systemd captures it in the journal)
# and is appended to /tmp/heartbeat.log.

while true; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') heartbeat from $(hostname)" | tee -a /tmp/heartbeat.log
  sleep 5
done
