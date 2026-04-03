# Index Factory Round 6 Failure & Recovery

## Failure History

### Attempt 1 (Kimi)
- Status: TIMEOUT
- Output: Stopped at analysis phase
- Result file: NOT CREATED

### Attempt 2 (Kimi retry)
- Status: TIMEOUT
- Output: Stopped at debugging
- Result file: NOT CREATED

### Attempt 3 (DeepSeek)
- Status: TIMEOUT
- Output: Ran WRONG tests (Round 3 instead of Round 6)
- Result file: NOT CREATED

## Root Cause Analysis
1. **No forced result persistence** - relied only on announce
2. **No watchdog** - A didn't detect B failures
3. **Task too large** - multiple file changes in one round
4. **No auto-retry** - each failure required manual intervention

## Recovery: Enhanced Framework

### Added Mechanisms
1. **Forced result files** - B must write to .collab/results/
2. **Watchdog monitoring** - A polls for results
3. **Auto-retry** - timeout triggers retry with counter
4. **Task splitting** - support finish-only tasks
5. **3-round dry-run** - verify before real work

### Verification
- 3-round dry-run: PASSED
- Auto-loop without human: CONFIRMED
- Result file persistence: CONFIRMED

## Lesson
Don't skip dry-run verification. The 3-round test caught issues that would have caused Round 6 to fail again.
