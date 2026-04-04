# Dynamic Collaboration Framework v2.0

> **Adaptive Multi-Agent Orchestration System for Complex Software Engineering Tasks**

[![Version](https://img.shields.io/badge/Version-2.0-blue.svg)](https://github.com/ghostrider8683/collab-framework)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

[English](#english) | [中文](#中文)

---

<a name="english"></a>
## English

### Overview

Dynamic Collaboration Framework (DCF) v2.0 is an enterprise-grade multi-agent orchestration system that automates complex software engineering workflows through adaptive role allocation, intelligent model selection, and state-driven execution patterns.

Built on OpenClaw's agent runtime, DCF v2.0 enables teams to leverage multiple AI models in coordinated workflows, with each agent specializing in specific aspects of the software development lifecycle.

### Core Capabilities

#### 1. Dynamic Role Topology

Unlike static multi-agent systems with fixed roles, DCF v2.0 instantiates roles on-demand:

| Role | Responsibility | Optimal Model |
|------|---------------|---------------|
| **Orchestrator** | Strategic planning, task decomposition, quality evaluation | Kimi K2.5 |
| **Executor** | Implementation, testing, optimization | DeepSeek R1 |
| **Reviewer** | Code quality audit, security analysis | GPT-4o |
| **Architect** | System design, technical decision-making | Kimi K2.5 |

#### 2. Intelligent Model Routing

Matches task characteristics to model capabilities:

- **Reasoning-intensive tasks** → DeepSeek R1
- **Long-context analysis** → Kimi K2.5  
- **Code generation** → DeepSeek R1 / DeepSeek V3
- **Quality assurance** → GPT-4o

#### 3. Deterministic State Management

Event-sourced state persistence ensures fault tolerance and auditability:

```
INIT → READY → DISPATCHING → EXECUTING → EVALUATING → [COMPLETED/RETRY/FAILED]
```

Every state transition is persisted to disk, enabling recovery from interruptions.

#### 4. Observable Execution

Structured artifacts for every collaboration:

```
.collab/
├── orchestrator_state.json
├── results/{job_id}-R{round}-{role}.json
└── logs/execution_trace.{timestamp}.log
```

### Session Naming Convention

Semantic identifiers for observability:

```
{role}-{project}-{timestamp}-R{round}

Example: orch-idxf-20240404-121530-R3
```

### Quick Start

```powershell
# Initialize collaboration
.\scripts\init_collab.ps1 -Workflow performance_optimization

# Launch (in chat interface)
启动协作 {job_id}
```

### Protocol

See [AGENT_PROTOCOL.md](AGENT_PROTOCOL.md) for detailed message schemas.

---

<a name="中文"></a>
## 中文

### 概述

Dynamic Collaboration Framework (DCF) v2.0 是一个企业级多智能体编排系统，通过自适应角色分配、智能模型选择和状态驱动执行模式，自动化复杂的软件工程工作流。

基于 OpenClaw 智能体运行时构建，DCF v2.0 使团队能够在协调工作流中利用多个 AI 模型，每个智能体专注于软件开发生命周期的特定方面。

### 核心能力

#### 1. 动态角色拓扑

与具有固定角色的静态多智能体系统不同，DCF v2.0 按需实例化角色：

| 角色 | 职责 | 最优模型 |
|------|------|----------|
| **编排者 (Orchestrator)** | 战略规划、任务分解、质量评估 | Kimi K2.5 |
| **执行者 (Executor)** | 实现、测试、优化 | DeepSeek R1 |
| **审查者 (Reviewer)** | 代码质量审计、安全分析 | GPT-4o |
| **架构师 (Architect)** | 系统设计、技术决策 | Kimi K2.5 |

#### 2. 智能模型路由

将任务特征与模型能力相匹配：

- **推理密集型任务** → DeepSeek R1
- **长上下文分析** → Kimi K2.5
- **代码生成** → DeepSeek R1 / DeepSeek V3
- **质量保证** → GPT-4o

#### 3. 确定性状态管理

事件溯源状态持久化确保容错性和可审计性：

```
初始化 → 就绪 → 分配中 → 执行中 → 评估中 → [完成/重试/失败]
```

每个状态转换都持久化到磁盘，支持从中断中恢复。

#### 4. 可观察执行

每次协作的结构化产物：

```
.collab/
├── orchestrator_state.json          # 当前系统状态
├── results/{job_id}-R{round}-{role}.json  # 角色特定交付物
└── logs/execution_trace.{timestamp}.log   # 完整执行历史
```

### 会话命名规范

用于可观察性的语义标识符：

```
{角色}-{项目}-{时间戳}-R{轮数}

示例: orch-idxf-20240404-121530-R3
```

### 快速开始

```powershell
# 初始化协作
.\scripts\init_collab.ps1 -Workflow performance_optimization

# 启动（在聊天界面中）
启动协作 {job_id}
```

### 协议规范

详细的 JSON 消息格式参见 [AGENT_PROTOCOL.md](AGENT_PROTOCOL.md)。

---

## License

MIT License
