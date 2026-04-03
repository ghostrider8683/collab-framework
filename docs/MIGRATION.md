# 移植指南

## 快速移植步骤

### 1. 复制框架
```bash
cp -r collab-framework/src ./my-project/.collab
```

### 2. 修改配置
编辑 `.collab/config.json`:
```json
{
  "project_name": "my-project",
  "workspace_root": "/path/to/my-project",
  "max_loops": 12,
  "same_error_limit": 3,
  "worker_timeout": 180
}
```

### 3. 初始化
```bash
python .collab/init.py --job my-job-001
```

### 4. 测试 dry-run
```bash
python .collab/dryrun.py --rounds 3
```

### 5. 开始真实任务
```bash
python .collab/run.py --goal "你的目标"
```

## 目录结构

```
my-project/
├── .collab/
│   ├── config.json           # 项目配置
│   ├── orchestrator_state.json   # 状态机
│   ├── results/              # 结果文件
│   │   ├── my-job-001-1.json
│   │   ├── my-job-001-2.json
│   │   └── ...
│   ├── src/
│   │   ├── orchestrator.py   # A 的实现
│   │   ├── worker.py         # B 的接口
│   │   └── watchdog.py       # 监控逻辑
│   └── templates/
│       ├── worker_task.json  # 任务模板
│       └── worker_result.json # 结果模板
└── ...
```

## 环境要求

- OpenClaw 运行时
- Python 3.8+
- 读写权限

## 常见问题

### Q: 结果文件没生成？
A: 检查 B 是否按协议写文件，路径是否正确。

### Q: 状态不推进？
A: 检查 orchestrator_state.json 是否被正确更新。

### Q: 循环不自动？
A: 检查 A 是否在收到结果后自动 dispatch 下一轮。

## 调试技巧

1. 查看 `.collab/results/` 是否有结果文件
2. 查看 `orchestrator_state.json` 的 state 字段
3. 手动运行 `python .collab/src/watchdog.py` 测试
