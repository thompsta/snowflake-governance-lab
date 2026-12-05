"""Evaluate synthetic JSON evidence against a YAML standard."""
import json
from pathlib import Path

import yaml

from governance.scorecard import evaluate_asset


def main() -> None:
    standard = yaml.safe_load(Path("config/governance/metadata.yaml").read_text())
    assets = json.loads(Path("examples/metadata-evidence.json").read_text())
    print(json.dumps([evaluate_asset(standard, asset) for asset in assets], indent=2))


if __name__ == "__main__":
    main()
