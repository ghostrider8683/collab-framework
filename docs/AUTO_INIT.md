# Auto-Initialization Design

## Goal
Agent automatically creates `.collab/` when user says "启用协作机制" or starts first task.

## Detection Logic

```python
def should_auto_init():
    """Check if .collab needs to be created."""
    # Case 1: User explicitly requests
    if user_said("启用协作机制"):
        return True
    
    # Case 2: First task in new project
    if not exists(".collab") and user_said_any([
        "开始任务", "优化代码", "修复bug", 
        "开发功能", "跑测试", "提交代码"
    ]):
        return True
    
    return False
```

## Initialization Flow

```
Detect need
    ↓
Check for framework
    ↓
Found? → Run init_collab.py
Not found? → Create minimal .collab/
    ↓
Run dry-run verification
    ↓
Pass? → Ready for real work
Fail? → Report issue
```

## Framework Discovery

Agent searches in order:
1. `~/collab-framework/` (用户主目录)
2. `~/.openclaw/workspace/collab-framework/` (OpenClaw工作区)
3. `./collab-framework/` (当前目录)
4. Environment variable: `$COLLAB_FRAMEWORK_PATH`

## Minimal Fallback

If framework not found, create minimal structure:

```
.collab/
├── orchestrator_state.json   # 空状态
├── config.json               # 默认配置
└── results/                  # 空目录
```

This allows basic operation without full framework.

## User Experience

| 场景 | Agent 行为 |
|------|-----------|
| 新项目，用户说"启用协作机制" | 自动初始化 → dry-run → 就绪 |
| 新项目，用户直接说"开始任务" | 检测 → 提示初始化 → 用户确认 → 初始化 |
| 已有.collab的项目 | 直接使用，不重复初始化 |
| 框架找不到 | 创建最小结构 → 提示用户完整框架位置 |
