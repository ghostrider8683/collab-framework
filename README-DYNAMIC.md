# 动态协作框架 v2.0

支持多角色、动态模型选择、清晰会话标识的协作系统。

## 核心特性

### 1. 动态角色定义
不再局限于 A(编排者) 和 B(执行者)，可以定义任意角色：
- **编排者 (orchestrator)**: 任务分解、分配、评估
- **执行者 (executor)**: 代码实现、测试
- **审查者 (reviewer)**: 代码审查、质量检查
- **架构师 (architect)**: 架构设计、技术决策
- 可扩展更多角色...

### 2. 模型自由选择
启动协作前，为每个角色选择最适合的模型：
- Kimi K2.5 (长文本、中文、推理)
- DeepSeek R1 (代码、数学、推理)
- DeepSeek V3 (通用、快速)
- GPT-4o (通用、多模态)
- GPT-4o Mini (快速、低成本)

### 3. 清晰会话标识
会话标签格式: `{角色缩写}-{JobId}-R{轮数}`

示例:
- `orch-idxf-20240404-120000-R3` (编排者，第3轮)
- `exec-idxf-20240404-120000-R3` (执行者，第3轮)
- `revw-idxf-20240404-120000-R2` (审查者，第2轮)

## 快速开始

### 1. 初始化协作

```powershell
# 交互式配置
.\collab-framework\scripts\init_collab.ps1

# 或指定参数
.\collab-framework\scripts\init_collab.ps1 `
    -ProjectPath "D:\Projects\my_project" `
    -WorkflowTemplate "code_optimization"
```

### 2. 按提示配置

脚本会引导你：
1. 选择工作流模板
2. 为每个角色选择模型
3. 输入任务名称和描述

### 3. 启动协作

在飞书中对 coding_manager 说:
```
启动协作 {JobId}
```

## 工作流模板

### code_optimization (代码优化)
角色: 编排者 + 执行者
流程: 自动循环，直到连续2轮无改进

### code_review (代码审查)
角色: 编排者 + 执行者 + 审查者
流程: 固定3轮，审查者每轮检查

### architecture_design (架构设计)
角色: 架构师 + 编排者 + 执行者
流程: 自动循环，直到设计完成

## 自定义角色

编辑 `collab-framework/config/dynamic_framework.json`:

```json
"role_definitions": {
  "my_custom_role": {
    "name": "自定义角色",
    "description": "角色描述",
    "default_model": "moonshot/kimi-k2.5",
    "capabilities": ["capability1", "capability2"]
  }
}
```

## 状态文件

`.collab/orchestrator_state.json` 包含:
- Job ID 和名称
- 当前状态和轮数
- 所有角色的配置
- Worker 执行历史

## 结果文件

`.collab/results/{JobId}-R{Round}-{WorkerRole}.json`

## 与 OpenClaw 集成

```python
# A (编排者) 启动 Worker
sessions_spawn(
    task=worker_task_prompt,
    model=worker_model,  # 动态选择
    mode="run",
    runtime="subagent",
    label=f"{role_abbr}-{job_id}-R{round}"
)
```

## 故障排除

### Worker 超时
- 检查 `worker_timeout_seconds` 配置
- 查看 `.collab/logs/` 日志

### 结果文件缺失
- 确认 Worker 有写权限
- 检查 Worker 是否崩溃

### 会话标签混乱
- 确保使用正确的命名格式
- 检查 `orchestrator_state.json`
