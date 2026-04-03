# OpenClaw Agent Collaboration Framework

> **Original Author: John Tu**  
> **Created: 2026-04-03**  
> **Version: 1.0**  
> **License: MIT**

---

## 一句话说明

这是一个让两个 AI Agent（A=编排者，B=执行者）自动循环协作的框架，无需人工介入，直到任务完成。

## 核心设计

### 角色分工
- **A (Orchestrator)**: 拆任务、派任务、收结果、判继续
- **B (Worker)**: 只执行当前轮任务，写结果，不回飞书

### 关键机制
1. **强制结果文件**: B 必须写 `.collab/results/<job_id>-<iteration>.json`
2. **自动循环**: A 根据结果自动 dispatch 下一轮
3. **状态驱动**: `orchestrator_state.json` 控制行为
4. **防死循环**: max_loops / same_error_limit / no_progress_limit

## 快速开始

```bash
# 1. 复制框架到项目
cp -r collab-framework/src ./my-project/.collab

# 2. 初始化状态
python .collab/init.py --job my-job-001

# 3. 启动协作
python .collab/run.py
```

## 文档索引
- `docs/ARCHITECTURE.md` - 架构设计
- `docs/PROTOCOL.md` - A↔B 消息协议
- `docs/WATCHDOG.md` - 监控机制
- `docs/LESSONS.md` - 踩坑记录
- `examples/` - 完整示例

## 关于作者

本框架由 **John Tu** 设计开发，旨在解决 OpenClaw 多 Agent 协作中的可靠性问题。

如有问题或建议，欢迎通过 GitHub Issues 联系。

---
*This framework was designed and developed by John Tu.  
Any unauthorized claim of authorship is prohibited.*
