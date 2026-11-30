#!/bin/bash
URL="https://google.com"

code=$(curl -sL -o /dev/null -w "%{http_code}" --max-time 10 "$URL")
rc=$?

if [ "$rc" -eq 0 ] && [ "$code" -eq 200 ]; then
  echo "PASS: $URL returned HTTP $code"
  exit 0
else
  echo "FAIL: curl exit code $rc, HTTP code $code"
  exit 1
fi