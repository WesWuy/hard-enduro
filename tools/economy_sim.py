#!/usr/bin/env python3
"""
economy_sim.py v0 — coarse median-player progression simulation.

REPORT ONLY. This tool never writes to config/tuning.json and never changes a
price. Sequencing principle 3 (10_MILESTONES.md) requires tuning changes to be
their own PR with human approval; a simulated economy is evidence for that
decision, not the decision.

Model (07_PROGRESSION.md section 4.3):
  outcome mix         55% clean / 30% one crash / 15% two crashes
  attempt cycle       8 minutes per attempt-clear, including retries
  trial length        180 s of scoring time
  credits             max(min_credits_per_completed_trial, round(score * credits_per_point))

Unlock interpretation, stated explicitly because `part_tierN_total` is
ambiguous in tuning.json:
  part_tierN_total  = the cost of upgrading ALL FOUR categories to tier N on
                      ONE bike, so a fully upgraded bike = sum of the three
                      tier totals.
  bikes             = prices.bike_200_250 + prices.bike_300
  full unlock       = both bikes + three fully upgraded bikes
This assumption is printed with the numbers so a reader can re-read the result
against a different one.

Usage:
    python tools/economy_sim.py            # report
    python tools/economy_sim.py --check    # CI mode: same report, always exit 0
                                           #   (report-only by design)
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TUNING = ROOT / "config" / "tuning.json"

OUTCOMES = [
    ("clean", 0.55, 0, 0),
    ("one crash", 0.30, 1, 2),
    ("two crashes", 0.15, 2, 4),
]
ATTEMPT_MINUTES = 8.0
TRIAL_SECONDS = 180.0


def credits_for(score, econ):
    raw = score * econ["credits_per_point"]
    return max(int(econ["min_credits_per_completed_trial"]), int(round(raw)))


def simulate(tuning, price_multiplier=1.0):
    sc = tuning["scoring"]
    econ = tuning["economy"]
    prices = {k: v * price_multiplier for k, v in econ["prices"].items()}

    rows = []
    expected = 0.0
    for name, share, crashes, dabs in OUTCOMES:
        elapsed = TRIAL_SECONDS + crashes * sc["checkpoint_reset_penalty_s"]
        score = (
            sc["base_points"]
            - elapsed * sc["time_weight"]
            - dabs * sc["dab_penalty"]
            - crashes * sc["crash_penalty"]
        )
        if crashes == 0 and dabs == 0:
            score += sc["clean_run_bonus"]
        score = max(score, 0)
        credits = credits_for(score, econ)
        expected += share * credits
        rows.append((name, share, score, credits))

    per_hour = expected * (60.0 / ATTEMPT_MINUTES)

    bike_250 = prices["bike_200_250"]
    bike_300 = prices["bike_300"]
    upgrades = prices["part_tier1_total"] + prices["part_tier2_total"] + prices["part_tier3_total"]
    full = bike_250 + bike_300 + 3 * upgrades

    return {
        "rows": rows,
        "expected_credits": expected,
        "credits_per_hour": per_hour,
        "costs": {
            "250cc": bike_250,
            "300cc": bike_300,
            "upgrades_per_bike": upgrades,
            "full_unlock": full,
        },
        "hours": {
            "250cc": bike_250 / per_hour,
            "300cc": (bike_250 + bike_300) / per_hour,
            "full_unlock": full / per_hour,
        },
    }


def verdict(hours, target_range):
    lo, hi = target_range
    if lo <= hours <= hi:
        return "HITS"
    return "TOO SLOW" if hours > hi else "TOO FAST"


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("--check", action="store_true", help="CI mode (always exit 0)")
    args = ap.parse_args()

    tuning = json.loads(TUNING.read_text(encoding="utf-8"))
    base = simulate(tuning)
    econ = tuning["economy"]

    print("=" * 84)
    print("ECONOMY SIMULATION v0 — REPORT ONLY, NO PRICE CHANGE APPLIED")
    print("=" * 84)
    print(
        f"inputs: credits_per_point={econ['credits_per_point']}, "
        f"floor={econ['min_credits_per_completed_trial']}, "
        f"attempt cycle={ATTEMPT_MINUTES:g} min, trial={TRIAL_SECONDS:g} s"
    )

    print("\nOUTCOME MODEL")
    print(f"   {'outcome':<14} {'share':>6} {'score':>8} {'credits':>8}")
    for name, share, score, credits in base["rows"]:
        print(f"   {name:<14} {share * 100:>5.0f}% {score:>8.0f} {credits:>8d}")
    print(f"   {'expected':<14} {'':>6} {'':>8} {base['expected_credits']:>8.1f}  per attempt")
    print(f"\n   credits per hour: {base['credits_per_hour']:,.0f}")

    print("\nHEADLINE (placeholder prices, multiplier 1.00x)")
    costs = base["costs"]
    hours = base["hours"]
    hdr = f"   {'milestone':<14} {'cost (cr)':>10} {'hours':>8} {'target':>12} {'verdict':>10}"
    print(hdr)
    for label, key, target_key in (
        ("250cc", "250cc", "target_hours_to_250cc"),
        ("300cc", "300cc", "target_hours_to_300cc"),
        ("full unlock", "full_unlock", "target_hours_total_unlock"),
    ):
        target = econ[target_key]
        v = verdict(hours[key], target)
        print(
            f"   {label:<14} {costs[key]:>10,.0f} {hours[key]:>8.1f} "
            f"{target[0]:>5.0f}-{target[1]:<6.0f} {v:>10}"
        )

    print("\n   interpretation: part_tierN_total = all 4 categories at tier N on ONE bike;")
    print(f"   full unlock = both bikes + 3 fully upgraded bikes = {costs['full_unlock']:,.0f} cr")

    print("\nPRICE SENSITIVITY (multiplier on all prices)")
    print(f"   {'mult':>6} {'250cc h':>9} {'300cc h':>9} {'full h':>9}   verdict (full unlock)")
    for mult in (0.4, 0.5, 0.6, 0.8, 1.0, 1.2, 1.4):
        sim = simulate(tuning, mult)
        v = verdict(sim["hours"]["full_unlock"], econ["target_hours_total_unlock"])
        mark = "  <== placeholder" if mult == 1.0 else ""
        print(
            f"   {mult:>6.2f} {sim['hours']['250cc']:>9.1f} {sim['hours']['300cc']:>9.1f} "
            f"{sim['hours']['full_unlock']:>9.1f}   {v}{mark}"
        )

    # Structural check: a uniform multiplier scales every milestone equally, so
    # it can only satisfy the three targets if the target ratios match the price
    # ratios. Report that explicitly rather than leaving it to be noticed.
    t250 = econ["target_hours_to_250cc"]
    tfull = econ["target_hours_total_unlock"]
    actual_ratio = costs["full_unlock"] / costs["250cc"]
    target_ratio_lo = tfull[0] / t250[1]
    target_ratio_hi = tfull[1] / t250[0]
    print("\nSTRUCTURAL NOTE — can one multiplier fix everything?")
    print(f"   full-unlock : 250cc cost ratio   = {actual_ratio:>6.2f}x")
    print(
        f"   ratio implied by targets         = {target_ratio_lo:>6.2f}x - {target_ratio_hi:.2f}x"
    )
    if actual_ratio > target_ratio_hi:
        print("   => NO uniform multiplier satisfies all three targets.")
        print("      The price STRUCTURE is wrong, not the scale. Upgrades dominate:")
        print(
            f"      parts {costs['upgrades_per_bike'] * 3:,.0f} cr "
            f"({100 * costs['upgrades_per_bike'] * 3 / costs['full_unlock']:.0f}% of full unlock) "
            f"vs bikes {costs['250cc'] + costs['300cc']:,.0f} cr"
        )
        print("      Reprice the structure; do not scale it. That is a human decision.")
    else:
        print("   => A uniform multiplier in range is plausible; see the table.")

    print("\n" + "=" * 84)
    print("VERDICT: the placeholder economy is reported above. Repricing is a human")
    print("decision requiring its own PR (sequencing principle 3). This tool exits 0.")
    print("=" * 84)
    return 0


if __name__ == "__main__":
    sys.exit(main())
