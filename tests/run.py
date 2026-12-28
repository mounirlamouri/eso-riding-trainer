"""Riding Trainer's tests: its logic, and the whole addon against a fake client.

Usage: py -3 tests/run.py   (needs lupa: py -3 -m pip install lupa; and the core submodule:
git submodule update --init)
"""

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "core", "testing"))
import harness  # noqa: E402
import check_localization  # noqa: E402

SUITES = [("RidingTrainer", ["tests/fake_text.lua", "Namespace.lua", "Localization/en.lua", "Logic.lua"],
           ["tests/logic_test.lua"])]
SIMS = [("RidingTrainer", "tests/sim_setup.lua", "tests/sim_riding.lua"),
        ("RidingTrainer", "tests/sim_setup_fr.lua", "tests/sim_french.lua"),
        ("RidingTrainer", "tests/sim_setup_es.lua", "tests/sim_spanish.lua"),
        ("RidingTrainer", "tests/sim_setup_ru.lua", "tests/sim_russian.lua"),
        ("RidingTrainer", "tests/sim_setup_zh.lua", "tests/sim_chinese.lua"),
        ("RidingTrainer", "tests/sim_setup_de.lua", "tests/sim_german.lua"),
        ("RidingTrainer", "tests/sim_setup_jp.lua", "tests/sim_japanese.lua")]

if __name__ == "__main__":
    os.chdir(ROOT)  # the simulation loads the addon again for each login
    harness.main(harness.Repo(ROOT), suites=SUITES, sims=SIMS,
                 extra_checks=[check_localization.check])
