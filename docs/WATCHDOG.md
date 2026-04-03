# Watchdog 监控机制

## 为什么需要
OpenClaw 的 subagent 机制是 push-based，announce 可能丢。需要主动监控确保可靠性。

## 设计

### 轮询模式 (MVP)
```python
def watch_for_result(job_id, iteration, timeout=180):
    start = time.now()
    result_file = f".collab/results/{job_id}-{iteration}.json"
    
    while time.now() - start < timeout:
        # 检查 1: 结果文件是否出现
        if file_exists(result_file):
            return read_json(result_file)
        
        # 检查 2: B 进程是否还在
        if not worker_process_alive():
            return {"status": "failed", "error": "worker crashed"}
        
        # 等待 30 秒再检查
        sleep(30)
    
    # 超时
    return {"status": "timeout"}
```

### 检查点
1. **结果文件存在？** → 读取并返回
2. **B 进程存活？** → 崩溃则判失败
3. **超时？** → 判超时，触发重试

## 超时策略

| 场景 | 超时时间 | 动作 |
|------|----------|------|
| 简单任务 | 90 秒 | 重试 |
| 复杂任务 | 180-300 秒 | 重试或 finish-only |
| 编译/测试 | 600 秒 | 评估部分结果 |

## 与 announce 的关系

```
watchdog (主)
    ↓ 轮询检查结果文件
announce (辅)
    ↓ 提示可以去检查文件了
```

announce 只是优化，不能替代 watchdog。

## 实现要点

1. **不要 sleep 太久**: 30 秒一次足够
2. **不要 sleep 太短**: 避免频繁检查
3. **超时后必须决策**: 重试还是失败
4. **记录检查历史**: 便于调试
