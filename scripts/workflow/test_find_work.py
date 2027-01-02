#!/usr/bin/env python3
"""Lightweight tests for find_work helpers (no gh network)."""

import sys
import unittest
from pathlib import Path
from unittest import mock

REPO_ROOT = Path(__file__).resolve().parents[2]

import importlib.util

_spec = importlib.util.spec_from_file_location(
    "find_work", REPO_ROOT / "scripts/workflow/find_work.py"
)
assert _spec and _spec.loader
fw = importlib.util.module_from_spec(_spec)
fw.__name__ = "find_work"
sys.modules["find_work"] = fw
_spec.loader.exec_module(fw)


class PrefetchGitRefsTests(unittest.TestCase):
    def setUp(self) -> None:
        fw._GIT_FETCHED_REFS.clear()

    @mock.patch.object(fw, "subprocess")
    def test_batches_large_ref_sets(self, subprocess_mod: mock.Mock) -> None:
        run_mock = subprocess_mod.run
        branches = [f"cursor/branch-{i}" for i in range(95)]
        fw.prefetch_git_refs(branches)
        self.assertGreaterEqual(run_mock.call_count, 2)
        first_args = run_mock.call_args_list[0][0][0]
        self.assertEqual(first_args[0], "git")
        self.assertEqual(first_args[1], "fetch")
        self.assertIn(fw.DEFAULT_BRANCH, first_args)

    @mock.patch.object(fw, "subprocess")
    def test_skips_repeat_prefetch(self, subprocess_mod: mock.Mock) -> None:
        run_mock = subprocess_mod.run
        fw.prefetch_git_refs(["cursor/a"])
        fw.prefetch_git_refs(["cursor/a", "cursor/b"])
        self.assertEqual(run_mock.call_count, 2)


class ClassifyPrepTests(unittest.TestCase):
    def test_changes_requested_needs_prep(self) -> None:
        pr = fw.PullRequest(
            number=1,
            title="[W1-1] test",
            url="http://example",
            is_draft=False,
            base_ref=fw.DEFAULT_BRANCH,
            head_ref="cursor/test",
        )
        pr.enrichment_ok = True
        pr.mergeable = "MERGEABLE"
        pr.merge_state = "CLEAN"
        pr.review_decision = "CHANGES_REQUESTED"
        self.assertEqual(pr.classify_prep(), "needs_prep")


class ParseDraftIdTests(unittest.TestCase):
    def test_compact_test_infra_id(self) -> None:
        self.assertEqual(fw.parse_draft_id("[T21] Build cfg"), "T21")

    def test_hyphenated_wave_id(self) -> None:
        self.assertEqual(fw.parse_draft_id("[W3-04] security"), "W3-04")

    def test_epic_title_not_parsed(self) -> None:
        self.assertIsNone(fw.parse_draft_id("[Epic] Wave 3"))


class ImplementsIssueTests(unittest.TestCase):
    def test_docs_paren_filing_pr_does_not_implement_body_issue_refs(self) -> None:
        pr = fw.PullRequest(
            number=1581,
            title="docs(rust-migration): Wave 3 tranche 19 — W3-183..W3-193",
            url="http://example",
            is_draft=False,
            base_ref=fw.DEFAULT_BRANCH,
            head_ref="cursor/wave3-tranche19-issue-drafts",
        )
        pr.enrich({}, "W3-183 #1570 and W3-184 #1571 filed.")
        self.assertFalse(pr.implements_issue(1570, "W3-183"))
        self.assertFalse(pr.implements_issue(1571, "W3-184"))

    def test_docs_filing_pr_does_not_implement_body_issue_refs(self) -> None:
        pr = fw.PullRequest(
            number=1267,
            title="docs: Wave 4 tranche 4 issue specs (W4-14..W4-19)",
            url="http://example",
            is_draft=False,
            base_ref=fw.DEFAULT_BRANCH,
            head_ref="cursor/next-work-item-skill-968c",
        )
        pr.enrich({}, "Filing #1261 and #1265 for W4-14 / W4-18.")
        self.assertFalse(pr.implements_issue(1261, "W4-14"))
        self.assertFalse(pr.implements_issue(1265, "W4-18"))

    def test_open_pr_title_bracket_compact_id(self) -> None:
        pr = fw.PullRequest(
            number=1970,
            title="[T21 PR3] Share Rust cfg allowlist",
            url="http://example",
            is_draft=False,
            base_ref=fw.DEFAULT_BRANCH,
            head_ref="cursor/t21-pr3-rust-cfg-parity-required",
        )
        pr.enrich({}, "")
        self.assertIn("T21", pr.draft_ids)
        self.assertTrue(pr.implements_issue(1899, "T21"))

    def test_docs_filing_pr_matches_title_bracket_id(self) -> None:
        pr = fw.PullRequest(
            number=99,
            title="docs: [W4-14] spec only",
            url="http://example",
            is_draft=False,
            base_ref=fw.DEFAULT_BRANCH,
            head_ref="cursor/spec",
        )
        pr.enrich({}, "")
        self.assertTrue(pr.implements_issue(1261, "W4-14"))


class DecidePathTests(unittest.TestCase):
    def test_path_c_when_no_open_children(self) -> None:
        decision = fw.decide_path(
            {"needs_prep": []},
            {
                "pathCGap": True,
                "pathCReason": "no_open_children",
            },
        )
        self.assertEqual(decision["path"], "C")
        self.assertEqual(decision["reason"], "no_open_children")

    def test_path_c_not_blocked_by_chain_head_inflight(self) -> None:
        """Merge-ready in-flight PRs must not prevent Path C drafting."""
        decision = fw.decide_path(
            {"needs_prep": []},
            {
                "pathCGap": True,
                "pathCReason": "no_ready_issue",
                "chainHeadInFlight": {
                    "number": 1483,
                    "draftId": "W3-168",
                    "pr": {"number": 1494},
                },
            },
        )
        self.assertEqual(decision["path"], "C")
        self.assertEqual(decision["reason"], "no_ready_issue")

    def test_path_c_gap_when_only_inflight_open_child(self) -> None:
        issue = fw.Issue(
            number=1483,
            title="[W3-168] test",
            state="OPEN",
            body="",
            draft_id="W3-168",
            blocked_by=[],
            lane="rtw_debug_rest",
            spec_path="wave3-168.md",
        )
        pr = fw.PullRequest(
            number=1494,
            title="[W3-168 PR1] test",
            url="http://example/pr/1494",
            is_draft=False,
            base_ref=fw.DEFAULT_BRANCH,
            head_ref="cursor/w3-168",
        )
        pr.enrichment_ok = True
        pr.mergeable = "MERGEABLE"
        pr.merge_state = "CLEAN"
        report = fw.analyze_issues([issue], [pr], {}, None)
        self.assertTrue(report["pathCGap"])
        self.assertEqual(report["pathCReason"], "no_ready_issue")
        self.assertIsNotNone(report["chainHeadInFlight"])
        self.assertIsNone(report["selected"])

    def test_t21_inflight_selects_path_c_not_path_b(self) -> None:
        issue = fw.Issue(
            number=1899,
            title="[T21] Build: generate rustc --cfg",
            state="OPEN",
            body="",
            draft_id="T21",
            blocked_by=[],
            lane=None,
            spec_path=None,
        )
        pr = fw.PullRequest(
            number=1970,
            title="[T21 PR3] Share Rust cfg allowlist",
            url="http://example/pr/1970",
            is_draft=False,
            base_ref=fw.DEFAULT_BRANCH,
            head_ref="cursor/t21-pr3-rust-cfg-parity-required",
        )
        pr.enrichment_ok = True
        pr.mergeable = "MERGEABLE"
        pr.merge_state = "CLEAN"
        report = fw.analyze_issues([issue], [pr], {1899: "T21"}, None)
        self.assertTrue(report["pathCGap"])
        self.assertEqual(report["pathCReason"], "no_ready_issue")
        self.assertIsNotNone(report["chainHeadInFlight"])
        self.assertIsNone(report["selected"])


class DepSatisfactionTests(unittest.TestCase):
    def test_open_pr_without_issue_map_row(self) -> None:
        """Title draft IDs satisfy deps when ISSUE-MAP has not caught up."""
        dep = fw.Issue(
            number=1982,
            title="[W4-64] Translate hal_intf.c — chip_rftype",
            state="OPEN",
            body="",
            draft_id="W4-64",
            blocked_by=[],
            lane="hal_intf",
            spec_path=None,
        )
        pr = fw.PullRequest(
            number=1988,
            title="[W4-64 PR1] Port rtw_chip_rftype_to_hal_rftype to Rust",
            url="http://example/pr/1988",
            is_draft=False,
            base_ref=fw.DEFAULT_BRANCH,
            head_ref="cursor/w4-64-chip-rftype-a9932ac3",
        )
        pr.enrich({}, "")
        issues_by_num = {1982: dep}
        prs = [pr]
        info = fw.dep_satisfaction(1982, issues_by_num, prs, {})
        self.assertTrue(info["satisfied"])
        self.assertEqual(info["via"], "open_pr")
        self.assertEqual(info["draftId"], "W4-64")

    def test_crate_lane_ranks_first_over_higher_dependent_count(self) -> None:
        """Crate-first policy: ready C-* leads even when a W issue unblocks more children."""
        crate = fw.Issue(
            number=2400,
            title="[C-02] Extract ieee80211-ie crate",
            state="OPEN",
            body="",
            draft_id="C-02",
            blocked_by=[],
            lane="rtw_ieee80211",
            spec_path=None,
        )
        wave = fw.Issue(
            number=1484,
            title="[W3-169] test",
            state="OPEN",
            body="",
            draft_id="W3-169",
            blocked_by=[],
            lane="rtw_debug_rest",
            spec_path=None,
        )
        # Two blocked W children give the wave issue dependentCount=2;
        # one blocked crate child gives C-02 dependentCount=1.
        crate_child = fw.Issue(
            number=2401,
            title="[C-04] publish readiness",
            state="OPEN",
            body="",
            draft_id="C-04",
            blocked_by=[2400],
            lane=None,
            spec_path=None,
        )
        wave_child_a = fw.Issue(
            number=1485,
            title="[W3-170] test a",
            state="OPEN",
            body="",
            draft_id="W3-170",
            blocked_by=[1484],
            lane="rtw_debug_rest",
            spec_path=None,
        )
        wave_child_b = fw.Issue(
            number=1486,
            title="[W3-171] test b",
            state="OPEN",
            body="",
            draft_id="W3-171",
            blocked_by=[1484],
            lane="rtw_debug_rest",
            spec_path=None,
        )
        report = fw.analyze_issues(
            [crate, wave, crate_child, wave_child_a, wave_child_b], [], {}, None
        )
        self.assertIsNotNone(report["selected"])
        self.assertEqual(report["selected"]["draftId"], "C-02")
        self.assertEqual(report["readyCount"], 2)


if __name__ == "__main__":
    unittest.main()
