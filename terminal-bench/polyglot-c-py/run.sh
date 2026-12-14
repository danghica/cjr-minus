#!/bin/bash
set -eu
exec "$(dirname "$0")/../run-polyglot.sh" polyglot-c-py
