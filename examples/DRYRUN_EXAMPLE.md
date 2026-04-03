# 3-Round Dry-Run Example

This example demonstrates the complete 3-round auto-loop verification.

## Round 1
**Task**: Create test_round1.txt with content "round1"

**Result**: SUCCESS
- File created: test_round1.txt
- Result file: .collab/results/idxf-dryrun-3rounds-1.json

## Round 2
**Task**: Read round1, create test_round2.txt with "round1round2"

**Result**: SUCCESS
- File created: test_round2.txt
- Content verified: "round1round2"
- Result file: .collab/results/idxf-dryrun-3rounds-2.json

## Round 3
**Task**: Read round1+round2, create test_round3.txt with "round1round2round3"

**Result**: SUCCESS
- File created: test_round3.txt
- Final accumulated: "round1round2round3"
- Result file: .collab/results/idxf-dryrun-3rounds-3.json

## Verification Checklist
- [x] A auto-advances iteration (1→2→3)
- [x] B reads previous state
- [x] Result files persisted (3 files)
- [x] Complete loop without human intervention
- [x] State file correctly updated

## Key Insight
Round 1 initially failed (timeout), but framework's retry mechanism worked:
1. Detected timeout via watchdog
2. Retried with simplified task
3. Success on retry
4. Continued to rounds 2 and 3

This proves the framework's resilience.
