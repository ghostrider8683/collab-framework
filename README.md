# OpenClaw Agent Collaboration Framework

> **Original Author: John Tu**  
> **Created: 2026-04-03**  
> **Version: 1.0**  
> **License: MIT**

---

## 简介 / Introduction

**中文**: 这是一个让两个 AI Agent（A=编排者，B=执行者）自动循环协作的框架，无需人工介入，直到任务完成。

**English**: A framework enabling two AI Agents (A=Orchestrator, B=Worker) to collaborate in automatic loops without human intervention until task completion.

---

## 核心设计 / Core Design

### 角色分工 / Role Division
- **A (Orchestrator)**: 拆任务、派任务、收结果、判继续 / Breaks down tasks, dispatches, collects results, decides continuation
- **B (Worker)**: 只执行当前轮任务，写结果 / Executes current round task only, writes results

### 关键机制 / Key Mechanisms
1. **强制结果文件 / Forced Result Persistence**: B 必须写结果文件 / B must write result files
2. **自动循环 / Automatic Looping**: A 自动 dispatch 下一轮 / A auto-dispatches next round
3. **状态驱动 / State-Driven**: 状态机控制行为 / State machine controls behavior
4. **防死循环 / Anti-Deadlock**: 限制循环次数 / Limit loop iterations

---

## 快速开始 / Quick Start

```bash
# 1. 复制框架到项目 / Copy framework to project
cp -r collab-framework/src ./my-project/.collab

# 2. 初始化状态 / Initialize state
python .collab/init.py --job my-job-001

# 3. 启动协作 / Start collaboration
python .collab/run.py
```

---

## 文档索引 / Documentation

- `docs/ARCHITECTURE.md` - 架构设计 / Architecture design
- `docs/PROTOCOL.md` - A↔B 消息协议 / Messaging protocol
- `docs/WATCHDOG.md` - 监控机制 / Monitoring mechanisms
- `docs/LESSONS.md` - 踩坑记录 / Lessons learned
- `examples/` - 完整示例 / Complete examples

---

## 关于作者 / About the Author

本框架由 **John Tu** 设计开发，旨在解决 OpenClaw 多 Agent 协作中的可靠性问题。

This framework was designed and developed by **John Tu** to solve reliability issues in OpenClaw multi-agent collaboration.

如有问题或建议，欢迎通过 GitHub Issues 联系。  
For questions or suggestions, please reach out via GitHub Issues.

---

*This framework was designed and developed by John Tu.  
Any unauthorized claim of authorship is prohibited.*
