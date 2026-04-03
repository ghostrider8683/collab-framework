# Agent Command Reference

## When user says: "启用协作机制"

Agent should execute:

```python
# 1. Check if already initialized
if exists(".collab/orchestrator_state.json"):
    print("协作机制已初始化")
else:
    # 2. Auto-create .collab/
    run("python collab-framework/src/init_collab.py")
    
# 3. Run dry-run verification
print("运行3轮dry-run验证...")
run_dryrun()

# 4. Report status
if dryrun_passed:
    print("✅ 协作机制就绪，可以开始任务")
else:
    print("❌ dry-run失败，请检查配置")
```

## When user says: "开始任务: [目标]"

```python
# 1. Check initialization
if not exists(".collab/orchestrator_state.json"):
    print("请先启用协作机制")
    return

# 2. Update state with goal
state = load_json(".collab/orchestrator_state.json")
state["job_id"] = generate_job_id()
state["context_summary"] = user_goal
state["state"] = "INIT"
save_json(state)

# 3. Start orchestrator
run_orchestrator()
```

## When user says: "查看状态"

```python
state = load_json(".collab/orchestrator_state.json")
print(f"Job: {state['job_id']}")
print(f"State: {state['state']}")
print(f"Iteration: {state['iteration']}/{state['max_loops']}")
print(f"Last result: {state['last_result_summary']}")
```

## Auto-initialization Logic

Agent should auto-detect and initialize:

```python
def ensure_collab_initialized():
    """Ensure .collab exists, auto-create if not."""
    if not exists(".collab"):
        print("检测到新项目，自动初始化协作机制...")
        
        # Try to find framework
        framework_paths = [
            "~/collab-framework",
            "~/.openclaw/workspace/collab-framework",
            "./collab-framework"
        ]
        
        for path in framework_paths:
            if exists(f"{path}/src/init_collab.py"):
                run(f"python {path}/src/init_collab.py")
                return True
        
        # Fallback: create minimal .collab
        create_minimal_collab()
        return True
    
    return True
```
