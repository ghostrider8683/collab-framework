# A↔B 消息协议

## A → B: worker_task

### 必需字段
| 字段 | 类型 | 说明 |
|------|------|------|
| type | string | "worker_task" |
| job_id | string | 唯一任务标识 |
| iteration | int | 当前轮次 |
| goal | string | 本轮目标 |
| instructions | array | 具体步骤 |
| reply_format | string | "worker_result_json_only" |
| channel_announce | string | "forbidden" |

### 示例
```json
{
  "type": "worker_task",
  "job_id": "my-project-001",
  "iteration": 1,
  "goal": "修复循环导入问题",
  "context_summary": "上一轮发现 gui 和 core 循环导入",
  "instructions": [
    "修改 core/pipeline_controller.py，延迟导入 gui",
    "修改 gui/__init__.py，移除自动导入",
    "运行测试验证修复",
    "提交 git commit"
  ],
  "constraints": {
    "allowed_paths": ["/project/path"],
    "forbidden_topics": ["GUI美化", "架构重构"]
  }
}
```

## B → A: worker_result

### 必需字段
| 字段 | 类型 | 说明 |
|------|------|------|
| type | string | "worker_result" |
| result_id | string | 唯一结果标识 |
| job_id | string | 对应任务 |
| iteration | int | 对应轮次 |
| status | string | "success" / "failed" / "timeout" / "error" |
| summary | string | 结果摘要 |
| changes | array | 改了哪些文件 |
| tests | object | 测试结果 |
| written_at | string | ISO 时间戳 |

### 示例（成功）
```json
{
  "type": "worker_result",
  "result_id": "my-project-001-it1-r1",
  "job_id": "my-project-001",
  "iteration": 1,
  "status": "success",
  "summary": "修复完成，测试通过",
  "changes": ["core/pipeline_controller.py", "gui/__init__.py"],
  "tests": {
    "smoke_test": "passed",
    "unit_test": "passed"
  },
  "artifacts": ["commit: abc123"],
  "error_code": "",
  "error_detail": "",
  "written_at": "2026-04-03T15:30:00+08:00"
}
```

### 示例（失败）
```json
{
  "type": "worker_result",
  "result_id": "my-project-001-it1-r1",
  "job_id": "my-project-001",
  "iteration": 1,
  "status": "failed",
  "summary": "测试未通过，发现新的循环导入",
  "changes": ["core/pipeline_controller.py"],
  "tests": {
    "smoke_test": "failed"
  },
  "artifacts": [],
  "error_code": "IMPORT_CYCLE",
  "error_detail": "gui.main_window 仍然反向导入 core",
  "written_at": "2026-04-03T15:30:00+08:00"
}
```

## 结果文件位置

B 必须将结果写入：
```
.collab/results/<job_id>-<iteration>.json
```

示例：
```
.collab/results/my-project-001-1.json
.collab/results/my-project-001-2.json
```

## 协议约束

### B 必须遵守
1. 只执行当前 iteration 的任务
2. 不改变总体目标
3. 不直接向飞书发结果
4. 必须写结果文件
5. 成功失败都必须回传 JSON

### A 必须遵守
1. 根据结果文件推进，不只是 announce
2. 实现 watchdog 监控
3. 维护状态机
4. 实现重试和失败判定
5. 只有终态才回飞书
