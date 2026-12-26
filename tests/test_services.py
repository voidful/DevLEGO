"""Offline checks. Only the read-only planner is executed."""
import itertools
import os
from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
SERVICES = [
    ("ENABLE_CODE_SERVER", "Code Server", 38001),
    ("ENABLE_JUPYTER_LAB", "JupyterLab", 38002),
    ("ENABLE_JUPYTER_NOTEBOOK", "Jupyter Notebook", 38003),
    ("ENABLE_TTYD", "ttyd", 38004),
]


def plan(*args, **flags):
    return subprocess.run(
        ["bash", str(ROOT / "services.sh"), *args],
        env={"PATH": os.environ["PATH"], **flags},
        capture_output=True, text=True, timeout=5,
    )


class ServiceTests(unittest.TestCase):
    def test_every_combination(self):
        for values in itertools.product(("false", "true"), repeat=len(SERVICES)):
            flags = {item[0]: value for item, value in zip(SERVICES, values)}
            with self.subTest(flags=flags):
                result = plan(**flags)
                self.assertEqual(result.returncode, 0, result.stderr)
                lines = [" ".join(row.split()) for row in result.stdout.splitlines()]
                for (key, name, port) in SERVICES:
                    status = f"on {port}" if flags[key] == "true" else "off -"
                    self.assertIn(f"{name} {status}", lines)
                self.assertIn("SSH off - (sshd is not started)", lines)
                self.assertIn("0 host ports", result.stdout)

    def test_presets_and_defaults(self):
        all_on = plan(**{s[0]: "true" for s in SERVICES})
        self.assertEqual(plan().stdout, all_on.stdout)
        self.assertEqual(plan("--minimal", ENABLE_TTYD="true").stdout,
                         plan(**{s[0]: "false" for s in SERVICES}).stdout)

    def test_invalid_switch_and_unused_keys(self):
        self.assertNotEqual(plan("--bad").returncode, 0)
        result = plan(ENABLE_TTYD="flase", OPENAI_API_KEY="unused-test-value")
        self.assertEqual(result.returncode, 2)
        self.assertIn("ENABLE_TTYD", result.stderr)
        self.assertNotIn("unused-test-value", result.stdout + result.stderr)

    def test_same_defaults_in_compose_and_builder(self):
        compose = (ROOT / "docker-compose.yml").read_text()
        builder = (ROOT / "docs" / "builder.html").read_text()
        for key, _, port in SERVICES:
            self.assertIn(key + "=${" + key + ":-true}", compose)
            self.assertIn(f"'{key}', {port}]", builder)
