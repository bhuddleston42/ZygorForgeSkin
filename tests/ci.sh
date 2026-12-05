set -euo pipefail
lua5.1 tests/skin.lua .
lua5.1 tests/library-smoke.lua
