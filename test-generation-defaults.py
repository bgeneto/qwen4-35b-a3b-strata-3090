"""CPU-only tests for the env-to-config overlay."""
import contextlib
import io
import unittest
from serve.container_generation_defaults import apply_env_defaults


class DefaultsTests(unittest.TestCase):
    def apply(self, cfg, env):
        with contextlib.redirect_stdout(io.StringIO()):
            apply_env_defaults(cfg, env)

    def test_empty_is_noop(self):
        cfg = {"sampling": {"temperature": 0.6}, "reasoning_effort": "low"}
        self.apply(cfg, {"STRATA_TEMPERATURE": "", "STRATA_REASONING_EFFORT": " "})
        self.assertEqual(cfg, {"sampling": {"temperature": 0.6}, "reasoning_effort": "low"})

    def test_overlay_zero_alias_and_effort(self):
        cfg = {"sampling": {"repeat_penalty": 1.2, "strata_tune": {"spec_min_p": 0.5}, "top_p": 0.9}}
        self.apply(cfg, {"STRATA_TEMPERATURE": "0", "STRATA_REPETITION_PENALTY": "1.05",
                         "STRATA_TOP_K": "20", "STRATA_REASONING_EFFORT": "off"})
        self.assertEqual(cfg, {"sampling": {"temperature": 0.0, "repetition_penalty": 1.05,
                                           "top_k": 20, "top_p": 0.9, "strata_tune": {"spec_min_p": 0.5}},
                               "reasoning_effort": "none"})

    def test_invalid(self):
        for name, value in [("STRATA_TOP_K", "2.5"), ("STRATA_TEMPERATURE", "nan"),
                            ("STRATA_PRESENCE_PENALTY", "inf"), ("STRATA_REASONING_EFFORT", "bogus")]:
            with self.subTest(name=name), self.assertRaises(SystemExit):
                self.apply({}, {name: value})


if __name__ == "__main__":
    unittest.main()
