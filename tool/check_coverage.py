#!/usr/bin/env python3
"""Fail if line coverage of the critical packages is below the threshold.

Usage: python3 tool/check_coverage.py [lcov.info] [min_percent]

Missing files or empty data count as a failure, so the gate can never pass
just because nothing was measured.
"""
import sys

CRITICAL = ("lib/features/dashboard/", "lib/features/widgets/core/", "lib/features/widgets/data/")


def main() -> int:
    path = sys.argv[1] if len(sys.argv) > 1 else "coverage/lcov.info"
    minimum = float(sys.argv[2]) if len(sys.argv) > 2 else 40.0

    total = hit = 0
    critical = False
    try:
        with open(path, encoding="utf-8") as report:
            for line in report:
                if line.startswith("SF:"):
                    source = line[3:].strip().replace("\\", "/")
                    critical = source.startswith(CRITICAL)
                elif critical and line.startswith("DA:"):
                    total += 1
                    hit += int(line[3:].split(",")[1]) > 0
    except OSError as error:
        print(f"Cannot read coverage report: {error}", file=sys.stderr)
        return 1

    if total == 0:
        print(f"No coverage data for {CRITICAL} in {path}", file=sys.stderr)
        return 1

    percent = 100 * hit / total
    print(f"Critical packages: {percent:.1f}% ({hit}/{total}), minimum {minimum:g}%")
    if percent < minimum:
        print("Coverage is below the minimum", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
