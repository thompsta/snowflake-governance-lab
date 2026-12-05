import pytest

from governance.scorecard import evaluate_asset

STANDARD = {"standard": {"id": "META-STD-001", "requirements": [
    {"id": "description", "field": "description", "operator": "non_empty"},
    {"id": "owner", "field": "owner", "operator": "non_empty"},
]}}


def test_pass_and_fail():
    r = evaluate_asset(STANDARD, {"evidence": {"description": "yes", "owner": ""}})
    assert r["counts"] == {"PASS": 1, "FAIL": 1, "UNKNOWN": 0}
    assert r["assessed_compliance_pct"] == 50


def test_missing_is_unknown():
    r = evaluate_asset(STANDARD, {"evidence": {}})
    assert r["counts"]["UNKNOWN"] == 2
    assert r["assessed_compliance_pct"] is None
    assert r["coverage_pct"] == 0


def test_bad_rule():
    with pytest.raises(ValueError, match="Unsupported operator"):
        evaluate_asset({"standard": {"id": "a", "requirements": [
            {"id": "x", "field": "x", "operator": "contains"}
        ]}}, {"evidence": {"x": "hello"}})
