# 动态协作启动脚本
# 交互式配置角色、模型、任务

param(
    [string]$ProjectPath = "",
    [string]$WorkflowTemplate = ""
)

# 读取框架配置
$FrameworkConfig = Get-Content "$PSScriptRoot\..\config\dynamic_framework.json" | ConvertFrom-Json

Write-Host "=== 动态协作框架 v2.0 ===" -ForegroundColor Cyan
Write-Host ""

# 1. 选择工作流模板
if (-not $WorkflowTemplate) {
    Write-Host "可用工作流模板:" -ForegroundColor Yellow
    $templates = $FrameworkConfig.workflow_templates.PSObject.Properties
    $i = 1
    foreach ($t in $templates) {
        Write-Host "  $i. $($t.Value.name) - $($t.Value.roles -join ', ')"
        $i++
    }
    Write-Host ""
    $selection = Read-Host "选择模板 (1-$($templates.Count))"
    $WorkflowTemplate = $templates[$selection - 1].Name
}

$Template = $FrameworkConfig.workflow_templates.$WorkflowTemplate
Write-Host "已选择: $($Template.name)" -ForegroundColor Green
Write-Host ""

# 2. 配置每个角色
$RoleConfigs = @{}
foreach ($roleId in $Template.roles) {
    $RoleDef = $FrameworkConfig.role_definitions.$roleId
    Write-Host "--- 配置角色: $($RoleDef.name) ---" -ForegroundColor Yellow
    
    # 显示可用模型
    Write-Host "可用模型:"
    $models = $FrameworkConfig.available_models
    for ($i = 0; $i -lt $models.Count; $i++) {
        $m = $models[$i]
        $marker = if ($m.id -eq $RoleDef.default_model) { " (默认)" } else { "" }
        Write-Host "  $($i+1). $($m.name)$marker - $($m.strengths -join ', ')"
    }
    
    # 选择模型
    $modelSelection = Read-Host "选择模型 (1-$($models.Count), 默认使用 $($RoleDef.default_model))"
    if ([string]::IsNullOrWhiteSpace($modelSelection)) {
        $SelectedModel = $RoleDef.default_model
    } else {
        $SelectedModel = $models[$modelSelection - 1].id
    }
    
    $RoleConfigs[$roleId] = @{
        role_id = $roleId
        role_name = $RoleDef.name
        model = $SelectedModel
        description = $RoleDef.description
    }
    
    Write-Host "已配置: $($RoleDef.name) -> $SelectedModel" -ForegroundColor Green
    Write-Host ""
}

# 3. 输入任务信息
$JobName = Read-Host "任务名称 (如: index_factory优化)"
$JobId = "collab-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
$ContextSummary = Read-Host "任务描述/目标"

# 4. 生成状态文件
$StateFile = ".collab/orchestrator_state.json"
$State = Get-Content "$PSScriptRoot\..\templates\dynamic_orchestrator_state.json" | ConvertFrom-Json

$State.job_id = $JobId
$State.job_name = $JobName
$State.workflow_template = $WorkflowTemplate
$State.state = "READY"
$State.context_summary = $ContextSummary
$State.created_at = (Get-Date -Format "o")
$State.updated_at = (Get-Date -Format "o")

# 配置编排者
$State.roles.orchestrator.role_id = "orchestrator"
$State.roles.orchestrator.role_name = $RoleConfigs["orchestrator"].role_name
$State.roles.orchestrator.model = $RoleConfigs["orchestrator"].model

# 保存状态
$StateDir = ".collab"
if (-not (Test-Path $StateDir)) { New-Item -ItemType Directory -Path $StateDir }
$State | ConvertTo-Json -Depth 10 | Set-Content $StateFile

# 5. 生成会话命名配置
Write-Host ""
Write-Host "=== 协作配置完成 ===" -ForegroundColor Cyan
Write-Host "Job ID: $JobId"
Write-Host "工作流: $($Template.name)"
Write-Host ""
Write-Host "角色配置:"
foreach ($roleId in $RoleConfigs.Keys) {
    $r = $RoleConfigs[$roleId]
    Write-Host "  $($r.role_name): $($r.model)"
}
Write-Host ""
Write-Host "会话命名规则:"
Write-Host "  编排者: orch-$JobId-R{轮数}"
Write-Host "  执行者: exec-$JobId-R{轮数}"
Write-Host "  审查者: revw-$JobId-R{轮数}"
Write-Host ""
Write-Host "状态文件: $StateFile"
Write-Host ""
Write-Host "现在可以启动协作了！"
Write-Host "在飞书中对 coding_manager 说: 启动协作 $JobId"
