#!/bin/sh
set -e

# If no args provided, start uvicorn on $PORT (with default 8000)
if [ "$#" -eq 0 ]; then
  exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}
fi

# Otherwise evaluate the passed command so environment variables like $PORT
# are expanded even if the platform passed them literally (e.g. "$PORT").
cmd="$*"
eval "exec $cmd"
