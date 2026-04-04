# 动态协作框架使用示例

## 示例 1: 代码优化协作

### 步骤 1: 初始化
```powershell
PS> .\collab-framework\scripts\init_collab.ps1

=== 动态协作框架 v2.0 ===

可用工作流模板:
  1. 代码优化流程 - orchestrator, executor
  2. 代码审查流程 - orchestrator, executor, reviewer
  3. 架构设计流程 - architect, orchestrator, executor

选择模板 (1-3): 1
已选择: 代码优化流程

--- 配置角色: 编排者 ---
可用模型:
  1. Kimi K2.5 (默认) - 长文本, 中文, 推理
  2. DeepSeek R1 - 代码, 数学, 推理
  3. DeepSeek V3 - 通用, 快速
  4. GPT-4o - 通用, 多模态
  5. GPT-4o Mini - 快速, 低成本

选择模型 (1-5, 默认使用 moonshot/kimi-k2.5): 1
已配置: 编排者 -> moonshot/kimi-k2.5

--- 配置角色: 执行者 ---
可用模型:
  ...

选择模型 (1-5, 默认使用 deepseek/deepseek-reasoner): 2
已配置: 执行者 -> deepseek/deepseek-reasoner

任务名称 (如: index_factory优化): index_factory性能优化
任务描述/目标: 优化数据库查询性能，减少卡顿

=== 协作配置完成 ===
Job ID: collab-20240404-121530
工作流: 代码优化流程

角色配置:
  编排者: moonshot/kimi-k2.5
  执行者: deepseek/deepseek-reasoner

会话命名规则:
  编排者: orch-collab-20240404-121530-R{轮数}
  执行者: exec-collab-20240404-121530-R{轮数}

现在可以启动协作了！
在飞书中对 coding_manager 说: 启动协作 collab-20240404-121530
```

### 步骤 2: 在飞书中启动

**用户**: 启动协作 collab-20240404-121530

**coding_manager (A/编排者)**:
```
收到！启动协作 collab-20240404-121530

配置确认:
- 工作流: 代码优化流程
- 第1轮角色分配:
  * 编排者 (我): 分析现状，制定优化计划
  * 执行者 (B): 实施代码修改

启动第1轮...
[创建子会话: exec-collab-20240404-121530-R1]
```

### 步骤 3: 协作进行

**Round 1**:
- A 分析代码，制定计划
- A spawn B (exec-collab-20240404-121530-R1, DeepSeek R1)
- B 执行优化
- B announce 完成
- A 评估结果 → 决定继续

**Round 2**:
- A spawn B (exec-collab-20240404-121530-R2, DeepSeek R1)
- B 执行下一轮优化
- ...

### 步骤 4: 完成

**coding_manager (A)**:
```
协作完成！

总结:
- 共执行 5 轮
- 优化内容:
  1. 数据库索引优化
  2. 查询缓存实现
  3. 连接池改进
- 性能提升: 查询速度提升 10x

结果文件:
- .collab/results/collab-20240404-121530-R1-executor.json
- .collab/results/collab-20240404-121530-R2-executor.json
- ...
```

## 示例 2: 带审查的代码开发

### 配置
- 编排者: Kimi K2.5
- 执行者: DeepSeek R1
- 审查者: GPT-4o

### 流程
```
Round 1:
  A: 分配任务给 B
  B (exec-xxx-R1): 实现代码
  A: 收到结果
  C (revw-xxx-R1): 审查代码
  A: 综合评估

Round 2:
  B (exec-xxx-R2): 根据审查意见修改
  C (revw-xxx-R2): 再次审查
  ...
```

## 示例 3: 架构设计

### 配置
- 架构师: Kimi K2.5 (架构决策)
- 编排者: Kimi K2.5 (协调)
- 执行者: DeepSeek R1 (原型实现)

### 流程
```
Round 1:
  Architect: 设计整体架构
  A: 分配实现任务
  B: 实现核心原型
  
Round 2:
  Architect: 评审原型，调整设计
  B: 完善实现
  ...
```

## 查看会话状态

在飞书中:
```
用户: 检查协作 collab-20240404-121530

A: 
当前状态: RUNNING (第3轮)
活跃会话:
- orch-collab-20240404-121530-R3 (编排者)
- exec-collab-20240404-121530-R3 (执行者, 运行中)

历史:
- R1: 完成, 优化了数据库索引
- R2: 完成, 实现了查询缓存

预计: 还需 1-2 轮完成
```
