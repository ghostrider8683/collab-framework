# OpenClaw Agent Collaboration Framework

> **Original Author: John Tu**  
> **Created: 2026-04-03**  
> **Version: 1.0**  
> **License: MIT**

---

## One-Sentence Summary

A framework enabling two AI Agents (A=Orchestrator, B=Worker) to collaborate in automatic loops without human intervention until task completion.

## Core Design

### Role Division
- **A (Orchestrator)**: Breaks down tasks, dispatches, collects results, decides continuation
- **B (Worker)**: Executes current round task only, writes results, does not message Feishu directly

### Key Mechanisms
1. **Forced Result Persistence**: B must write to `.collab/results/<job_id>-<iteration>.json`
2. **Automatic Looping**: A auto-dispatches next round based on results
3. **State-Driven**: `orchestrator_state.json` controls behavior
4. **Anti-Deadlock**: max_loops / same_error_limit / no_progress_limit

## Quick Start

```bash
# 1. Copy framework to project
cp -r collab-framework/src ./my-project/.collab

# 2. Initialize state
python .collab/init.py --job my-job-001

# 3. Start collaboration
python .collab/run.py
```

## Documentation
- `docs/ARCHITECTURE.md` - Architecture design
- `docs/PROTOCOL.md` - A↔B messaging protocol
- `docs/WATCHDOG.md` - Monitoring mechanisms
- `docs/LESSONS.md` - Lessons learned
- `examples/` - Complete examples

## About the Author

This framework was designed and developed by **John Tu** to solve reliability issues in OpenClaw multi-agent collaboration.

For questions or suggestions, please reach out via GitHub Issues.

---
*This framework was designed and developed by John Tu.  
Any unauthorized claim of authorship is prohibited.*
