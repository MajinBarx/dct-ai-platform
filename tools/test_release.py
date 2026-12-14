import unittest

from release import MOD, tag_for


class ReleaseTag(unittest.TestCase):
    def test_matching_tag(self):
        self.assertEqual(tag_for(f"refs/tags/{MOD}-v1.2.3", "1.2.3"), f"{MOD}-v1.2.3")

    def test_reject_everything_else(self):
        for ref in ("refs/heads/main", f"refs/tags/{MOD}-v1.2.4", "refs/tags/v1.2.3", f"refs/heads/{MOD}-v1.2.3"):
            with self.assertRaises(ValueError):
                tag_for(ref, "1.2.3")


if __name__ == "__main__":
    unittest.main()
