# 动态协作执行脚本
# 由 A (编排者) 调用，支持多角色动态分配

param(
    [Parameter(Mandatory=$true)]
    [string]$JobId,
    
    [Parameter(Mandatory=$true)]
    [string]$Round,
    
    [Parameter(Mandatory=$true)]
    [string]$WorkerRole,
    
    [string]$TaskFile = ""
)

# 读取状态
$StateFile = ".collab/orchestrator_state.json"
if (-not (Test-Path $StateFile)) {
    Write-Error "状态文件不存在: $StateFile"
    exit 1
}

$State = Get-Content $StateFile | ConvertFrom-Json

# 获取角色配置
$RoleConfig = $State.roles.workers | Where-Object { $_.role_id -eq $WorkerRole -and $_.round -eq $Round }
if (-not $RoleConfig) {
    # 创建新的 worker 配置
    $FrameworkConfig = Get-Content "$PSScriptRoot\..\config\dynamic_framework.json" | ConvertFrom-Json
    $RoleDef = $FrameworkConfig.role_definitions.$WorkerRole
    
    $RoleConfig = @{
        worker_id = "${WorkerRole}-R${Round}"
        role_id = $WorkerRole
        role_name = $RoleDef.name
        model = $RoleDef.default_model
        round = [int]$Round
        status = "starting"
        session_key = ""
        started_at = (Get-Date -Format "o")
    }
    
    $State.roles.workers += $RoleConfig
}

# 生成会话标签
$SessionLabel = "$($WorkerRole.Substring(0,4))-$JobId-R$Round"

# 读取任务
if (-not $TaskFile) {
    $TaskFile = ".collab/tasks/${JobId}-R${Round}.json"
}
$Task = Get-Content $TaskFile | ConvertFrom-Json

# 构建任务提示
$TaskPrompt = @"
你现在的角色是: $($RoleConfig.role_name) ($WorkerRole)
使用模型: $($RoleConfig.model)

任务信息:
- Job ID: $JobId
- 轮数: $Round
- 目标: $($Task.assignment.goal)

上下文:
$($Task.collaboration_context.handoff_notes)

具体要求:
$($Task.assignment.instructions -join "`n")

约束条件:
- 允许路径: $($Task.assignment.constraints.allowed_paths -join ', ')
- 禁止话题: $($Task.assignment.constraints.forbidden_topics -join ', ')
- 最大时间: $($Task.assignment.constraints.max_time_minutes) 分钟

输出要求:
- 结果写入: $($Task.output.result_file)
- 格式: $($Task.output.format)
- 必须包含字段: $($Task.output.required_fields -join ', ')

重要:
- 只执行当前轮次的任务
- 不改变总体目标
- 不直接向飞书发结果
- 完成后必须写结果文件
"@

Write-Host "启动 Worker: $SessionLabel" -ForegroundColor Cyan
Write-Host "角色: $($RoleConfig.role_name)" -ForegroundColor Green
Write-Host "模型: $($RoleConfig.model)" -ForegroundColor Green
Write-Host ""

# 输出用于 sessions_spawn 的参数
@{
    job_id = $JobId
    round = $Round
    worker_role = $WorkerRole
    session_label = $SessionLabel
    model = $RoleConfig.model
    task_prompt = $TaskPrompt
    result_file = $Task.output.result_file
} | ConvertTo-Json -Depth 5
