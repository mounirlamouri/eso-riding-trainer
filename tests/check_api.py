"""The core's API check, without the two names this addon is known not to declare, so that anything it
reports is a real problem.

Usage: py -3 tests/check_api.py [path/to/esoui-clone]
"""

import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "core", "tools"))
import check_api  # noqa: E402  (core/tools/check_api.py)

check_api.SHARED |= {
    "LibDebugLogger",  # core/Core.lua uses it when it is installed; not declared, on purpose
    "LibPrice",  # core/Prices.lua, which this addon does not ship
}

if __name__ == "__main__":
    check_api.main()
