"""Compute compliance strictly from normalized evidence."""

from collections.abc import Mapping
from typing import Any


def evaluate_asset(standard: Mapping[str, Any], asset: Mapping[str, Any]) -> dict:
    definition = standard["standard"]
    rules = definition["requirements"]
    if not rules:
        raise ValueError("No requirements")
    evidence = asset.get("evidence", {})
    results = []
    for rule in rules:
        if rule["operator"] != "non_empty":
            raise ValueError("Unsupported operator")
        field = rule["field"]
        if field not in evidence or evidence[field] is None:
            status = "UNKNOWN"
        elif isinstance(evidence[field], str) and not evidence[field].strip():
            status = "FAIL"
        elif isinstance(evidence[field], (list, dict, tuple, set)) and not evidence[field]:
            status = "FAIL"
        else:
            status = "PASS"
        results.append({"id": rule["id"], "status": status})
    counts = {key: sum(row["status"] == key for row in results)
              for key in ("PASS", "FAIL", "UNKNOWN")}
    assessed = counts["PASS"] + counts["FAIL"]
    return {
        "asset": asset.get("name", "unknown"),
        "standard_id": definition["id"],
        "results": results,
        "counts": counts,
        "assessed_compliance_pct": round(100 * counts["PASS"] / assessed, 1) if assessed else None,
        "coverage_pct": round(100 * assessed / len(rules), 1),
    }
