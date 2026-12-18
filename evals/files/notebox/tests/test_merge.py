import unittest

from sync.merge import merge


class MergeTests(unittest.TestCase):
    def test_conflict_keeps_both(self):
        self.assertEqual(merge({"a": "1"}, {"a": "2"}), {"a": "1", "a.conflict": "2"})
