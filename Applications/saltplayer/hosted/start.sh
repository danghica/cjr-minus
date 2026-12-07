#!/bin/sh
set -eu
mkdir -p "$SALTPLAYER_HOME"
chown saltplayer:saltplayer "$SALTPLAYER_HOME"
chmod 700 "$SALTPLAYER_HOME"
exec runuser -u saltplayer -- python hosted/app.py
