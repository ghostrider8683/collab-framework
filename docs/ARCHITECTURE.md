# 架构设计

## 问题背景
原始方案的问题：
1. 依赖 announce 回调，结果可能丢
2. A 傻等 B，B 停了也不知道
3. 没有持久化，无法恢复
4. 飞书 bot 对聊不是可靠协作链

## 解决方案

### 1. 强制结果持久化
```
B 完成任务
    ↓
写结果到 .collab/results/<job_id>-<iteration>.json
    ↓
返回（announce 只是辅助）
```

### 2. Watchdog 监控
```
A spawn B
    ↓
启动 watchdog（轮询检查）
    ↓
每 30 秒检查：B 还在？结果文件有了？
    ↓
超时或崩溃 → 自动重试或判失败
```

### 3. 状态机驱动
```
INIT → DISPATCHING → WAITING_WORKER → EVALUATING
                                        ↓
                    ←←← RETRYING ←←←←←←┘
                                        ↓
                            COMPLETED / FAILED / ABORTED
```

### 4. 自动循环
```
A dispatch 第 1 轮
    ↓
B 执行 → 写结果文件
    ↓
A 读结果 → 判继续 → dispatch 第 2 轮
    ↓
...循环直到完成或失败
```

## 数据流

### A → B (worker_task)
```json
{
  "type": "worker_task",
  "job_id": "xxx",
  "iteration": 1,
  "goal": "当前轮目标",
  "instructions": ["步骤1", "步骤2"]
}
```

### B → A (worker_result)
```json
{
  "type": "worker_result",
  "job_id": "xxx",
  "iteration": 1,
  "status": "success|failed",
  "summary": "...",
  "changes": [...],
  "tests": {...}
}
```

### 状态文件 (orchestrator_state.json)
```json
{
  "job_id": "xxx",
  "state": "WAITING_WORKER",
  "iteration": 2,
  "max_loops": 12,
  "same_error_count": 0
}
```

## 容错设计

| 故障场景 | 处理策略 |
|----------|----------|
| B 超时 | 重试，same_error_count++ |
| B 崩溃 | 重试 |
| 结果文件缺失 | 重试 |
| 同错 3 次 | 判 FAILED |
| 无进展 2 次 | 判 FAILED |
| 达到 max_loops | 判 FAILED |

## 与 OpenClaw 集成

```python
# A 的核心逻辑
def run_orchestrator():
    state = load_state()
    while state.state not in [COMPLETED, FAILED]:
        if state.state == DISPATCHING:
            task = build_worker_task(state)
            spawn_worker(task)  # sessions_spawn
            state.state = WAITING_WORKER
            save_state(state)
        
        elif state.state == WAITING_WORKER:
            result = watch_for_result(state)  # 轮询检查
            if result:
                state.state = EVALUATING
                save_state(state)
        
        elif state.state == EVALUATING:
            decision = evaluate_result(result)
            if decision == CONTINUE:
                state.iteration += 1
                state.state = DISPATCHING
            elif decision == RETRY:
                state.state = DISPATCHING
            else:
                state.state = COMPLETED if success else FAILED
            save_state(state)
```
