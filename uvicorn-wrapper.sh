#!/bin/sh
set -e

# Wrapper to handle cases where the platform launches `uvicorn ... --port $PORT`
# without shell expansion. This script converts the call to `python -m uvicorn`
# and uses eval so `$PORT` is expanded from the environment.

# If the first arg is literally 'uvicorn', drop it (platform may call full path)
if [ "$1" = "uvicorn" ]; then
  shift
fi

cmd="python -m uvicorn $*"
eval "exec $cmd"
