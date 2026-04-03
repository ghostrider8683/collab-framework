#!/usr/bin/env python3
"""
Auto-initialize .collab directory for new projects.
Run this when agent receives "启用协作机制" command.

Author: John Tu
Created: 2026-04-03
Framework: OpenClaw Agent Collaboration Framework v1.0
License: MIT

This module is part of the OpenClaw Agent Collaboration Framework,
designed to solve reliability issues in multi-agent collaboration.
"""

import os
import json
import sys
from datetime import datetime

def init_collab(project_root=None):
    """Initialize .collab directory in project."""
    
    # 1. Determine project root
    if project_root is None:
        project_root = os.getcwd()
    
    collab_dir = os.path.join(project_root, ".collab")
    results_dir = os.path.join(collab_dir, "results")
    
    # 2. Create directories
    os.makedirs(results_dir, exist_ok=True)
    print(f"Created: {results_dir}")
    
    # 3. Create initial state file
    state = {
        "job_id": "",
        "state": "INIT",
        "iteration": 0,
        "max_loops": 12,
        "same_error_limit": 3,
        "no_progress_limit": 2,
        "worker_timeout_seconds": 180,
        "active_worker": None,
        "seen_result_ids": [],
        "last_error_code": "",
        "same_error_count": 0,
        "no_progress_count": 0,
        "context_summary": "",
        "last_result_summary": "",
        "history": []
    }
    
    state_file = os.path.join(collab_dir, "orchestrator_state.json")
    with open(state_file, 'w', encoding='utf-8') as f:
        json.dump(state, f, indent=2, ensure_ascii=False)
    print(f"Created: {state_file}")
    
    # 4. Create config file
    config = {
        "project_name": os.path.basename(project_root),
        "workspace_root": project_root,
        "collab_version": "1.0",
        "initialized_at": datetime.now().isoformat(),
        "max_loops": 12,
        "same_error_limit": 3,
        "no_progress_limit": 2,
        "worker_timeout": 180,
        "models": {
            "orchestrator": "moonshot/kimi-k2.5",
            "worker": "deepseek/deepseek-reasoner"
        }
    }
    
    config_file = os.path.join(collab_dir, "config.json")
    with open(config_file, 'w', encoding='utf-8') as f:
        json.dump(config, f, indent=2, ensure_ascii=False)
    print(f"Created: {config_file}")
    
    # 5. Create .gitignore
    gitignore_content = """# Collab framework runtime files
results/*.json
!results/.gitkeep
orchestrator_state.json
*.log
"""
    gitignore_file = os.path.join(collab_dir, ".gitignore")
    with open(gitignore_file, 'w', encoding='utf-8') as f:
        f.write(gitignore_content)
    print(f"Created: {gitignore_file}")
    
    # 6. Create .gitkeep in results
    gitkeep_file = os.path.join(results_dir, ".gitkeep")
    with open(gitkeep_file, 'w') as f:
        pass
    
    print(f"\n✅ .collab initialized successfully in {project_root}")
    print(f"\nNext steps:")
    print(f"  1. Run dry-run: python .collab/dryrun.py")
    print(f"  2. Start real task: python .collab/run.py --goal 'your goal'")
    
    return collab_dir

if __name__ == "__main__":
    if len(sys.argv) > 1:
        init_collab(sys.argv[1])
    else:
        init_collab()
