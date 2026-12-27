#!/bin/sh
cd /opt/bgutil/server
deno run --allow-env --allow-net --allow-ffi=. --allow-read=. src/main.ts &
cd /app
exec python3 reclip.py
