# Quick Start Script

## For Agent (when user says "启用协作机制")

```python
# 1. Check if .collab exists
if not exists(".collab"):
    print("协作机制未初始化，请先复制框架")
    return

# 2. Load config
config = load_json(".collab/config.json")

# 3. Initialize state
state = load_json(".collab/templates/orchestrator_state.json")
state.job_id = generate_job_id()
state.state = "INIT"
save_json(".collab/orchestrator_state.json", state)

# 4. Run dry-run first
print("先运行3轮dry-run验证...")
run_dryrun()

# 5. If dry-run passes, start real work
print("Dry-run通过，开始真实任务...")
run_orchestrator()
```

## User Commands

| 命令 | 动作 |
|------|------|
| "启用协作机制" | 初始化并运行dry-run |
| "开始任务: [目标]" | 启动真实协作 |
| "查看状态" | 读取orchestrator_state.json |
| "强制停止" | 状态设为ABORTED |

## File Checklist

启动前检查:
- [ ] .collab/config.json 存在
- [ ] .collab/orchestrator_state.json 可写
- [ ] .collab/results/ 目录存在
- [ ] 项目路径正确
