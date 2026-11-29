#!/bin/bash
# Fetches what the test tools need: official Factorio prototype data (2.1.x) and flib.
set -e
cd "$(dirname "$0")/.."
[ -d factorio-data ] || git clone --depth 1 https://github.com/wube/factorio-data.git
mkdir -p deps
[ -d deps/flib ] || git clone --depth 1 https://github.com/factoriolib/flib.git deps/flib
# big-heat-furnace needs finely-crafted-graphics only for image paths -> a stub is enough for the data-stage test
mkdir -p deps/finely-crafted-graphics
echo '{"name":"finely-crafted-graphics","version":"0.0.1","factorio_version":"2.1"}' > deps/finely-crafted-graphics/info.json
pip install lupa
