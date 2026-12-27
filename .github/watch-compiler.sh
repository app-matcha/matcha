#!/bin/bash
# Temporary: stops a compiler process that hangs or eats the runner's memory, so that it prints where it was.
while sleep 10; do
  date
  ps -axo pid=,rss=,time=,comm= | grep swift-frontend | sort -k2 -rn | head -4
  ps -axo pid=,rss=,time=,comm= | grep swift-frontend | while read -r pid rss time _; do
    minutes=${time%%:*}
    if [ "$rss" -gt 4000000 ] || [ "$minutes" -ge 4 ]; then
      echo "stopping $pid rss=$rss time=$time"
      sample "$pid" 2 -mayDie 2>/dev/null | head -80
      kill -ABRT "$pid"
    fi
  done
done
