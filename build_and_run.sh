#!/usr/bin/env sh
set -eu

mkdir -p build
odin run src -out:build/odin_sdf_lab
