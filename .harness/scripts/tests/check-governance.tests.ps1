#Requires -Version 7.0
<#
.SYNOPSIS
  check-governance.ps1 自测：有效样例通过，缺验收与过期豁免失败。
#>
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$testsRoot = $PSScriptRoot
$scriptsRoot = Split-Path -Parent $testsRoot
$checker = Join-Path $scriptsRoot 'check-governance.ps1'
$fixturesRoot = Join-Path $testsRoot 'fixtures'
# 示例变更只存在于夹具中，避免污染项目真实的 changes/index.json
$harnessRoot = Join-Path $fixturesRoot 'sample-harness'
$sampleChangeDir = Join-Path $harnessRoot 'changes' 'CHG-001-示例功能'

if (-not (Test-Path -LiteralPath $checker)) {
    Write-Error "检查器不存在: $checker"
    exit 1
}

$failures = 0

function Assert-ExitCode {
    param(
        [string]$Name,
        [int]$Actual,
        [int]$Expected,
        [string]$Output
    )
    if ($Actual -ne $Expected) {
        Write-Output "[FAIL] $Name : 期望退出码 $Expected，实际 $Actual"
        Write-Output $Output
        $script:failures++
    }
    else {
        Write-Output "[PASS] $Name : 退出码 $Expected"
    }
}

function Assert-OutputContains {
    param(
        [string]$Name,
        [string]$Output,
        [string]$Needle
    )
    if ($Output -notlike "*$Needle*") {
        Write-Output "[FAIL] $Name : 输出未包含「$Needle」"
        Write-Output $Output
        $script:failures++
    }
    else {
        Write-Output "[PASS] $Name : 输出包含「$Needle」"
    }
}

function New-TempHarnessFromSample {
    param([string]$Label)
    $tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("gov-check-" + $Label + "-" + [guid]::NewGuid().ToString('N'))
    $changes = Join-Path $tempRoot 'changes'
    $dest = Join-Path $changes 'CHG-001-示例功能'
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item -Recurse -Force -Path (Join-Path $sampleChangeDir '*') -Destination $dest
    $index = @{
        changes = @(
            @{
                id        = 'CHG-001-example-feature'
                directory = 'CHG-001-示例功能'
                tier      = 'standard'
                status    = 'accepted'
                owner     = '示例 Owner'
                updatedAt = '2026-09-15'
            }
        )
    } | ConvertTo-Json -Depth 8
    Set-Content -LiteralPath (Join-Path $changes 'index.json') -Value $index -Encoding utf8
    return $tempRoot
}

# --- 1. 有效标准样例应通过 ---
$out1 = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $harnessRoot 2>&1 | Out-String
$code1 = $LASTEXITCODE
Assert-ExitCode -Name '有效标准样例' -Actual $code1 -Expected 0 -Output $out1

# --- 2. 删除 acceptance.md 应失败 ---
$tempMissing = New-TempHarnessFromSample -Label 'missing-acc'
try {
    $accPath = Join-Path $tempMissing 'changes' 'CHG-001-示例功能' 'acceptance.md'
    Remove-Item -LiteralPath $accPath -Force
    # 覆盖为 fixture 说明（可选）
    Copy-Item -Force `
        -Path (Join-Path $fixturesRoot 'invalid-missing-acceptance' 'change.json') `
        -Destination (Join-Path $tempMissing 'changes' 'CHG-001-示例功能' 'change.json')
    # fixture 含 _fixtureNote，检查器应忽略额外属性——但 ConvertFrom-Json 会保留；我们的检查器不校验 additionalProperties
    # 实际问题：fixture change.json 有 _fixtureNote，不影响。但 schema 禁止 additionalProperties——检查器当前不跑 schema。
    # 去掉 _fixtureNote 以免将来 schema 校验失败：重新写一份干净的
    $cj = Get-Content -Raw (Join-Path $tempMissing 'changes' 'CHG-001-示例功能' 'change.json') | ConvertFrom-Json
    if ($cj.PSObject.Properties.Name -contains '_fixtureNote') {
        $cj.PSObject.Properties.Remove('_fixtureNote')
        $cj | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $tempMissing 'changes' 'CHG-001-示例功能' 'change.json') -Encoding utf8
    }

    $out2 = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $tempMissing 2>&1 | Out-String
    $code2 = $LASTEXITCODE
    Assert-ExitCode -Name '缺验收报告' -Actual $code2 -Expected 1 -Output $out2
    Assert-OutputContains -Name '缺验收报告原因' -Output $out2 -Needle 'acceptance.md'
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $tempMissing -ErrorAction SilentlyContinue
}

# --- 3. 过期豁免应失败 ---
$tempWaiver = New-TempHarnessFromSample -Label 'expired-waiver'
try {
    Copy-Item -Force `
        -Path (Join-Path $fixturesRoot 'invalid-expired-waiver' 'change.json') `
        -Destination (Join-Path $tempWaiver 'changes' 'CHG-001-示例功能' 'change.json')
    $out3 = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $tempWaiver 2>&1 | Out-String
    $code3 = $LASTEXITCODE
    Assert-ExitCode -Name '过期豁免' -Actual $code3 -Expected 1 -Output $out3
    Assert-OutputContains -Name '过期豁免原因' -Output $out3 -Needle '豁免已过期'
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $tempWaiver -ErrorAction SilentlyContinue
}

# --- 4. 严格档缺回滚与发布批准应失败 ---
$tempStrict = New-TempHarnessFromSample -Label 'strict-miss'
try {
    $strictDir = Join-Path $tempStrict 'changes' 'CHG-002-严格缺回滚'
    New-Item -ItemType Directory -Force -Path (Join-Path $strictDir 'evidence') | Out-Null
    Copy-Item -Force -Path (Join-Path $sampleChangeDir 'summary.md') -Destination $strictDir
    Copy-Item -Force -Path (Join-Path $sampleChangeDir 'test-report.md') -Destination $strictDir
    Copy-Item -Force -Path (Join-Path $sampleChangeDir 'review.md') -Destination $strictDir
    Copy-Item -Force -Path (Join-Path $sampleChangeDir 'acceptance.md') -Destination $strictDir
    Copy-Item -Force -Path (Join-Path $sampleChangeDir 'release.md') -Destination $strictDir
    Copy-Item -Force -Path (Join-Path $sampleChangeDir 'evidence' 'validation-output.txt') -Destination (Join-Path $strictDir 'evidence')
    # 故意不复制 rollback.md
    $strictChange = Get-Content -Raw (Join-Path $fixturesRoot 'invalid-strict-missing-rollback' 'change.json') | ConvertFrom-Json
    if ($strictChange.PSObject.Properties.Name -contains '_fixtureNote') {
        $strictChange.PSObject.Properties.Remove('_fixtureNote')
    }
    $strictChange | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $strictDir 'change.json') -Encoding utf8
    $indexObj = @{
        changes = @(
            @{
                id        = 'CHG-002-strict-sample'
                directory = 'CHG-002-严格缺回滚'
                tier      = 'strict'
                status    = 'released'
                owner     = '示例 Owner'
                updatedAt = '2026-09-15'
            }
        )
    } | ConvertTo-Json -Depth 8
    Set-Content -LiteralPath (Join-Path $tempStrict 'changes' 'index.json') -Value $indexObj -Encoding utf8

    $out4 = & pwsh -NoProfile -File $checker -ChangeId 'CHG-002-strict-sample' -Mode local -HarnessRoot $tempStrict 2>&1 | Out-String
    $code4 = $LASTEXITCODE
    Assert-ExitCode -Name '严格档缺回滚/批准' -Actual $code4 -Expected 1 -Output $out4
    $hasRollbackFail = ($out4 -like '*rollback*') -or ($out4 -like '*发布批准*')
    if (-not $hasRollbackFail) {
        Write-Output '[FAIL] 严格档负例输出未提及 rollback 或发布批准'
        Write-Output $out4
        $script:failures++
    }
    else {
        Write-Output '[PASS] 严格档负例输出包含 rollback 或发布批准失败原因'
    }
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $tempStrict -ErrorAction SilentlyContinue
}

# --- 5. CI 模式输出前缀 ---
$out5 = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode ci -HarnessRoot $harnessRoot 2>&1 | Out-String
$code5 = $LASTEXITCODE
Assert-ExitCode -Name 'CI 模式通过' -Actual $code5 -Expected 0 -Output $out5
$lines = $out5 -split "`r?`n" | Where-Object { $_ -match '^\[(PASS|FAIL|SKIP)\]' }
if ($lines.Count -lt 1) {
    Write-Output '[FAIL] CI 模式无 [PASS]/[FAIL]/[SKIP] 行'
    $script:failures++
}
else {
    Write-Output "[PASS] CI 模式输出前缀稳定（$($lines.Count) 行）"
}

# --- 6. 验收记录内容校验（CHG-129）：占位文件必须在 -StrictAcceptance 下失败 ---
$tempAcc = New-TempHarnessFromSample -Label 'placeholder-acceptance'
try {
    $accPath = Join-Path $tempAcc 'changes' 'CHG-001-示例功能' 'acceptance.md'
    $placeholder = @(
        '# 占位验收',
        '',
        '| 字段 | 内容 |',
        '| --- | --- |',
        '| 验收状态 | 待验收 |',
        '| 验收人 | 用户（项目负责人） |',
        '| 验收要点 | 1. 随便写点什么 |'
    ) -join "`n"
    Set-Content -LiteralPath $accPath -Value $placeholder -Encoding utf8

    # 6a 默认（存量编号 < 129）：放行，但要提示未强制
    $out6a = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $tempAcc 2>&1 | Out-String
    $code6a = $LASTEXITCODE
    Assert-ExitCode -Name '存量占位验收默认放行' -Actual $code6a -Expected 0 -Output $out6a
    Assert-OutputContains -Name '存量占位验收提示 SKIP' -Output $out6a -Needle '内容校验未强制'

    # 6b 强制模式：必须 FAIL，并指出是「待验收」占位
    $out6b = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $tempAcc -StrictAcceptance 2>&1 | Out-String
    $code6b = $LASTEXITCODE
    Assert-ExitCode -Name '占位验收在强制模式下失败' -Actual $code6b -Expected 1 -Output $out6b
    Assert-OutputContains -Name '占位验收失败原因' -Output $out6b -Needle '待验收'
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $tempAcc -ErrorAction SilentlyContinue
}

# --- 7. 判据兼容性与严格度（CHG-129 验收整改）---
function New-HarnessWithAcceptance {
    param([string]$Label, [string]$Content)
    $h = New-TempHarnessFromSample -Label $Label
    Set-Content -LiteralPath (Join-Path $h 'changes' 'CHG-001-示例功能' 'acceptance.md') -Value $Content -Encoding utf8
    return $h
}

$cases = @(
    @{ Name = '加粗标签**验收人**'; Body = "# 验收`n`n结论：通过`n**验收人**：张三`n验收日期：2026-11-01"; Expect = 0 },
    @{ Name = '合列 验收角色 / 日期'; Body = "# 验收`n`n| 项目 | 值 |`n| --- | --- |`n| 结论 | 通过 |`n| 验收角色 / 日期 | acceptance / 2026-11-01 |"; Expect = 0 },
    @{ Name = '验收人写成「无」'; Body = "# 验收`n`n结论：通过`n验收人：无`n2026-11-01"; Expect = 1 },
    @{ Name = '非法日期 2026-13-99'; Body = "# 验收`n`n结论：通过`n验收人：张三`n2026-13-99"; Expect = 1 },
    @{ Name = '否定句「本次未验收通过」'; Body = "# 验收`n`n本次未验收通过`n验收人：张三`n2026-11-01"; Expect = 1 }
)

foreach ($c in $cases) {
    $h = New-HarnessWithAcceptance -Label 'compat' -Content $c.Body
    try {
        $out = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $h -StrictAcceptance 2>&1 | Out-String
        Assert-ExitCode -Name $c.Name -Actual $LASTEXITCODE -Expected $c.Expect -Output $out
    }
    finally {
        Remove-Item -Recurse -Force -LiteralPath $h -ErrorAction SilentlyContinue
    }
}

# --- 8. 占位值绕过（CHG-129 第三轮整改）---
$bypassCases = @(
    @{ Name = '空值验收人+换行'; Body = "# 验收`n`n结论：通过`n验收人：`n- 结论：通过`n2026-11-01"; Expect = 1 },
    @{ Name = '验收人（待定）'; Body = "# 验收`n`n结论：通过`n验收人：（待定）`n2026-11-01"; Expect = 1 },
    @{ Name = '验收人暂无数据'; Body = "# 验收`n`n结论：通过`n验收人：暂无数据`n2026-11-01"; Expect = 1 },
    @{ Name = '验收人 N/A（未指定）'; Body = "# 验收`n`n结论：通过`n验收人：N/A（未指定）`n2026-11-01"; Expect = 1 },
    @{ Name = '否定句「不能视为验收通过」'; Body = "# 验收`n`n不能视为验收通过`n验收人：张三`n2026-11-01"; Expect = 1 }
)
foreach ($c in $bypassCases) {
    $h = New-HarnessWithAcceptance -Label 'bypass' -Content $c.Body
    try {
        $out = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $h -StrictAcceptance 2>&1 | Out-String
        Assert-ExitCode -Name $c.Name -Actual $LASTEXITCODE -Expected $c.Expect -Output $out
    }
    finally {
        Remove-Item -Recurse -Force -LiteralPath $h -ErrorAction SilentlyContinue
    }
}

# --- 9. 回归：合法否定叙述必须 PASS、语义否定与「待*」必须 FAIL（第四轮验收补）---
$regress = @(
    @{ Name = '合法：未发现阻塞项，验收通过'; Body = "# 验收`n`n未发现阻塞项，验收通过`n验收人：张三`n2026-11-01"; Expect = 0 },
    @{ Name = '语义否定：不能视为验收通过'; Body = "# 验收`n`n不能视为验收通过`n验收人：张三`n2026-11-01"; Expect = 1 },
    @{ Name = '占位：验收人：待补'; Body = "# 验收`n`n结论：通过`n验收人：待补`n2026-11-01"; Expect = 1 }
)
foreach ($c in $regress) {
    $h = New-HarnessWithAcceptance -Label 'regress' -Content $c.Body
    try {
        $out = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $h -StrictAcceptance 2>&1 | Out-String
        Assert-ExitCode -Name $c.Name -Actual $LASTEXITCODE -Expected $c.Expect -Output $out
    }
    finally {
        Remove-Item -Recurse -Force -LiteralPath $h -ErrorAction SilentlyContinue
    }
}
# --- 10. 存量豁免：登记 gate=acceptance_content 且未过期 → SKIP；过期 → FAIL ---
$hW = New-HarnessWithAcceptance -Label 'waiver-acc' -Content "# 占位`n`n| 验收状态 | 待验收 |"
try {
    $cjW = Get-Content -Raw (Join-Path $hW 'changes' 'CHG-001-示例功能' 'change.json') | ConvertFrom-Json
    $cjW.approval.waivers = @([pscustomobject]@{
        gate = 'acceptance_content'; reason = '历史格式'; approver = '用户（项目负责人）'
        approvedAt = '2026-11-01'; expiresAt = '2099-12-31'
    })
    $cjW | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $hW 'changes' 'CHG-001-示例功能' 'change.json') -Encoding utf8
    $outW = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $hW -StrictAcceptance 2>&1 | Out-String
    Assert-ExitCode -Name '存量豁免（未过期）放行' -Actual $LASTEXITCODE -Expected 0 -Output $outW
    Assert-OutputContains -Name '存量豁免提示' -Output $outW -Needle '验收内容豁免'

    $cjW2 = Get-Content -Raw (Join-Path $hW 'changes' 'CHG-001-示例功能' 'change.json') | ConvertFrom-Json
    $cjW2.approval.waivers[0].expiresAt = '2020-01-01'
    $cjW2 | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $hW 'changes' 'CHG-001-示例功能' 'change.json') -Encoding utf8
    $outW2 = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $hW -StrictAcceptance 2>&1 | Out-String
    Assert-ExitCode -Name '存量豁免过期后恢复 FAIL' -Actual $LASTEXITCODE -Expected 1 -Output $outW2
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $hW -ErrorAction SilentlyContinue
}
# 7f. 编号 >= 129 时**默认**就强制（不需要 -StrictAcceptance）
$h129 = New-HarnessWithAcceptance -Label 'gate129' -Content "# 占位`n`n| 验收状态 | 待验收 |"
try {
    $cj = Get-Content -Raw (Join-Path $h129 'changes' 'CHG-001-示例功能' 'change.json') | ConvertFrom-Json
    $cj.id = 'CHG-129-content-gate-probe'
    $cj | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $h129 'changes' 'CHG-001-示例功能' 'change.json') -Encoding utf8
    $idx = Get-Content -Raw (Join-Path $h129 'changes' 'index.json') | ConvertFrom-Json
    $idx.changes[0].id = 'CHG-129-content-gate-probe'
    $idx | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $h129 'changes' 'index.json') -Encoding utf8

    $out129 = & pwsh -NoProfile -File $checker -ChangeId 'CHG-129-content-gate-probe' -Mode local -HarnessRoot $h129 2>&1 | Out-String
    $code129 = $LASTEXITCODE
    Assert-ExitCode -Name '编号>=129 默认强制' -Actual $code129 -Expected 1 -Output $out129
    Assert-OutputContains -Name '编号>=129 命中占位' -Output $out129 -Needle '待验收'
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $h129 -ErrorAction SilentlyContinue
}

# 7g. 分界可由 governance-config.json 覆盖为 1（母版场景）
$hCfg = New-HarnessWithAcceptance -Label 'gatecfg' -Content "# 占位`n`n| 验收状态 | 待验收 |"
try {
    New-Item -ItemType Directory -Force -Path (Join-Path $hCfg 'scripts') | Out-Null
    '{"acceptanceContentGateFrom": 1}' | Set-Content -LiteralPath (Join-Path $hCfg 'scripts' 'governance-config.json') -Encoding utf8
    $outCfg = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $hCfg 2>&1 | Out-String
    Assert-ExitCode -Name '配置覆盖分界为 1' -Actual $LASTEXITCODE -Expected 1 -Output $outCfg
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $hCfg -ErrorAction SilentlyContinue
}

# --- 11. v1.4 证据哈希：严格档缺 outputSha256 必失败；补齐通过；篡改后再次失败 ---
function New-StrictHarness {
    param([string]$Label, [string]$Id = 'CHG-001-strict-hash')
    $h = New-TempHarnessFromSample -Label $Label
    $dir = Join-Path $h 'changes' 'CHG-001-示例功能'
    Copy-Item -Force -Path (Join-Path $sampleChangeDir 'rollback.md') -Destination $dir
    $cj = Get-Content -Raw (Join-Path $dir 'change.json') | ConvertFrom-Json
    $cj.id = $Id
    $cj.tier = 'strict'
    $cj | Add-Member -NotePropertyName security -NotePropertyValue ([pscustomobject]@{
            sensitiveDataChecked = $true
            permissionChecked    = $true
            evidencePath         = 'evidence/security/secrets-scan.txt'
        }) -Force
    $cj | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $dir 'change.json') -Encoding utf8
    $idx = Get-Content -Raw (Join-Path $h 'changes' 'index.json') | ConvertFrom-Json
    $idx.changes[0].id = $Id
    $idx.changes[0].tier = 'strict'
    $idx | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $h 'changes' 'index.json') -Encoding utf8
    $securityDir = Join-Path $dir 'evidence' 'security'
    New-Item -ItemType Directory -Force -Path $securityDir | Out-Null
    foreach ($file in @('secrets-scan.txt', 'deps-audit.txt', 'permission-matrix.md', 'data-leak-check.md')) {
        "命令：test`n结论：不适用，验证夹具无接口、依赖和敏感数据。" | Set-Content -LiteralPath (Join-Path $securityDir $file) -Encoding utf8
    }
    $rulesDir = Join-Path $h 'rules'
    New-Item -ItemType Directory -Force -Path $rulesDir | Out-Null
    '| 步骤名 | 命令 | 守卫 |`n| --- | --- | --- |`n| 单测 | node tests/run-tests.mjs | exit_code == 0 |`n| 治理校验 | pwsh check-governance.ps1 | exit_code == 0 |' |
        Set-Content -LiteralPath (Join-Path $rulesDir '确定性步骤表.md') -Encoding utf8
    return $h
}

$hHash = New-StrictHarness -Label 'strict-hash'
try {
    $hashDir = Join-Path $hHash 'changes' 'CHG-001-示例功能'
    $goodHash = (Get-FileHash -LiteralPath (Join-Path $hashDir 'evidence' 'validation-output.txt') -Algorithm SHA256).Hash.ToLowerInvariant()

    # 11a 缺 outputSha256 且缺 cost → 必须 FAIL，并点名缺什么
    $out11a = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-strict-hash' -Mode local -HarnessRoot $hHash 2>&1 | Out-String
    Assert-ExitCode -Name '严格档缺证据哈希' -Actual $LASTEXITCODE -Expected 1 -Output $out11a
    Assert-OutputContains -Name '缺哈希的失败原因' -Output $out11a -Needle 'outputSha256'
    Assert-OutputContains -Name '缺成本账的失败原因' -Output $out11a -Needle 'cost'

    # 11b 补上正确哈希与成本账 → 必须通过
    $cj11 = Get-Content -Raw (Join-Path $hashDir 'change.json') | ConvertFrom-Json
    $cj11.verification.commands[0] | Add-Member -NotePropertyName outputSha256 -NotePropertyValue $goodHash -Force
    $cj11 | Add-Member -NotePropertyName cost -NotePropertyValue ([pscustomobject]@{
            modelCalls        = 3
            wallClockMinutes  = 25
            measurementSource = 'DSH 用量面板'
            inputTokens       = $null
            outputTokens      = $null
        }) -Force
    $cj11 | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $hashDir 'change.json') -Encoding utf8
    $out11b = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-strict-hash' -Mode local -HarnessRoot $hHash 2>&1 | Out-String
    Assert-ExitCode -Name '严格档哈希+成本齐全' -Actual $LASTEXITCODE -Expected 0 -Output $out11b

    # 11c 把哈希改错一个字符 → 必须 FAIL，且指出不匹配
    $cj11c = Get-Content -Raw (Join-Path $hashDir 'change.json') | ConvertFrom-Json
    $cj11c.verification.commands[0].outputSha256 = ('0' * 64)
    $cj11c | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $hashDir 'change.json') -Encoding utf8
    $out11c = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-strict-hash' -Mode local -HarnessRoot $hHash 2>&1 | Out-String
    Assert-ExitCode -Name '证据哈希被篡改' -Actual $LASTEXITCODE -Expected 1 -Output $out11c
    Assert-OutputContains -Name '篡改的失败原因' -Output $out11c -Needle '证据哈希不匹配'

    # 11d 成本账写负数 → 必须 FAIL
    $cj11d = Get-Content -Raw (Join-Path $hashDir 'change.json') | ConvertFrom-Json
    $cj11d.verification.commands[0].outputSha256 = $goodHash
    $cj11d.cost.wallClockMinutes = -5
    $cj11d.cost.measurementSource = '未测'
    $cj11d | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $hashDir 'change.json') -Encoding utf8
    $out11d = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-strict-hash' -Mode local -HarnessRoot $hHash 2>&1 | Out-String
    Assert-ExitCode -Name '成本账写负数与未测' -Actual $LASTEXITCODE -Expected 1 -Output $out11d
    Assert-OutputContains -Name '负数的失败原因' -Output $out11d -Needle '不能为负'
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $hHash -ErrorAction SilentlyContinue
}

# --- 12. 存量兼容：governance-config 里两档设为 0 时，严格档缺哈希/成本也必须放行 ---
$hOff = New-StrictHarness -Label 'gates-off'
try {
    New-Item -ItemType Directory -Force -Path (Join-Path $hOff 'scripts') | Out-Null
    '{"acceptanceContentGateFrom":129,"evidenceHashGateFrom":0,"costGateFrom":0}' |
        Set-Content -LiteralPath (Join-Path $hOff 'scripts' 'governance-config.json') -Encoding utf8
    $outOff = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-strict-hash' -Mode local -HarnessRoot $hOff 2>&1 | Out-String
    Assert-ExitCode -Name '存量项目关闭两档门禁后放行' -Actual $LASTEXITCODE -Expected 0 -Output $outOff
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $hOff -ErrorAction SilentlyContinue
}

# --- 13. 轻量档不强制成本账（防误伤） ---
$hLight = New-TempHarnessFromSample -Label 'lightweight-cost'
try {
    $lightDir = Join-Path $hLight 'changes' 'CHG-001-示例功能'
    $cjL = Get-Content -Raw (Join-Path $lightDir 'change.json') | ConvertFrom-Json
    $cjL.tier = 'lightweight'
    $cjL | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $lightDir 'change.json') -Encoding utf8
    $idxL = Get-Content -Raw (Join-Path $hLight 'changes' 'index.json') | ConvertFrom-Json
    $idxL.changes[0].tier = 'lightweight'
    $idxL | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $hLight 'changes' 'index.json') -Encoding utf8
    $outL = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $hLight 2>&1 | Out-String
    Assert-ExitCode -Name '轻量档不强制成本账' -Actual $LASTEXITCODE -Expected 0 -Output $outL
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $hLight -ErrorAction SilentlyContinue
}

# --- 14. 项目定制模板未改写必须 FAIL（OI-v14-01）；改写成真值后 PASS ---
$hTpl = New-TempHarnessFromSample -Label 'unfilled-template'
try {
    New-Item -ItemType Directory -Force -Path (Join-Path $hTpl 'rules') | Out-Null
    $tplPath = Join-Path $hTpl 'rules' '项目定制.md'
    "# 项目定制规则（通用空白模板）`n`n<!-- TEMPLATE:UNFILLED -->`n`n## 1. 档位`n" |
        Set-Content -LiteralPath $tplPath -Encoding utf8
    $outTpl = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $hTpl 2>&1 | Out-String
    Assert-ExitCode -Name '项目定制模板未改写' -Actual $LASTEXITCODE -Expected 1 -Output $outTpl
    Assert-OutputContains -Name '未改写模板的失败原因' -Output $outTpl -Needle 'TEMPLATE:UNFILLED'

    '# 项目定制规则（本项目）`n`n## 1. 档位`nstandard`n' |
        Set-Content -LiteralPath $tplPath -Encoding utf8
    $outTpl2 = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-example-feature' -Mode local -HarnessRoot $hTpl 2>&1 | Out-String
    Assert-ExitCode -Name '项目定制改写后放行' -Actual $LASTEXITCODE -Expected 0 -Output $outTpl2
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $hTpl -ErrorAction SilentlyContinue
}

# --- 15. 严格档安全证据：布尔声明不能替代四类实际证据 ---
$hSecurity = New-StrictHarness -Label 'strict-security-evidence'
try {
    $securityDir = Join-Path $hSecurity 'changes' 'CHG-001-示例功能'
    Remove-Item -LiteralPath (Join-Path $securityDir 'evidence' 'security' 'secrets-scan.txt') -Force
    $securityHash = (Get-FileHash -LiteralPath (Join-Path $securityDir 'evidence' 'validation-output.txt') -Algorithm SHA256).Hash.ToLowerInvariant()
    $securityChange = Get-Content -Raw (Join-Path $securityDir 'change.json') | ConvertFrom-Json
    $securityChange.verification.commands[0] | Add-Member -NotePropertyName outputSha256 -NotePropertyValue $securityHash -Force
    $securityChange | Add-Member -NotePropertyName cost -NotePropertyValue ([pscustomobject]@{ modelCalls = 1; wallClockMinutes = 1; measurementSource = 'test' }) -Force
    $securityChange | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $securityDir 'change.json') -Encoding utf8
    $outSecurity = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-strict-hash' -Mode local -HarnessRoot $hSecurity 2>&1 | Out-String
    Assert-ExitCode -Name '严格档缺安全证据文件' -Actual $LASTEXITCODE -Expected 1 -Output $outSecurity
    Assert-OutputContains -Name '缺安全证据失败原因' -Output $outSecurity -Needle '安全证据文件不存在'
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $hSecurity -ErrorAction SilentlyContinue
}

# --- 16. 严格档确定性步骤：模板占位不得通过 ---
$hSteps = New-StrictHarness -Label 'strict-deterministic-steps'
try {
    $stepsDir = Join-Path $hSteps 'changes' 'CHG-001-示例功能'
    $stepsHash = (Get-FileHash -LiteralPath (Join-Path $stepsDir 'evidence' 'validation-output.txt') -Algorithm SHA256).Hash.ToLowerInvariant()
    $stepsChange = Get-Content -Raw (Join-Path $stepsDir 'change.json') | ConvertFrom-Json
    $stepsChange.verification.commands[0] | Add-Member -NotePropertyName outputSha256 -NotePropertyValue $stepsHash -Force
    $stepsChange | Add-Member -NotePropertyName cost -NotePropertyValue ([pscustomobject]@{ modelCalls = 1; wallClockMinutes = 1; measurementSource = 'test' }) -Force
    $stepsChange | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $stepsDir 'change.json') -Encoding utf8
    $sec = Join-Path $stepsDir 'evidence' 'security'
    New-Item -ItemType Directory -Force -Path $sec | Out-Null
    foreach ($file in @('secrets-scan.txt', 'deps-audit.txt', 'permission-matrix.md', 'data-leak-check.md')) {
        "命令：test`n结论：不适用，验证夹具无接口、依赖和敏感数据。" | Set-Content -LiteralPath (Join-Path $sec $file) -Encoding utf8
    }
    $rules = Join-Path $hSteps 'rules'
    New-Item -ItemType Directory -Force -Path $rules | Out-Null
    '| 步骤名 | 命令 | 守卫 |`n| --- | --- | --- |`n| 单测 | `<填入>` | exit_code == 0 |`n| 治理校验 | pwsh check-governance.ps1 | exit_code == 0 |' |
        Set-Content -LiteralPath (Join-Path $rules '确定性步骤表.md') -Encoding utf8
    $outSteps = & pwsh -NoProfile -File $checker -ChangeId 'CHG-001-strict-hash' -Mode local -HarnessRoot $hSteps 2>&1 | Out-String
    Assert-ExitCode -Name '严格档确定性步骤含占位' -Actual $LASTEXITCODE -Expected 1 -Output $outSteps
    Assert-OutputContains -Name '步骤表占位失败原因' -Output $outSteps -Needle '确定性步骤表仍含模板占位'
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $hSteps -ErrorAction SilentlyContinue
}

Write-Output ""
if ($failures -gt 0) {

    Write-Output "自测失败: $failures 项"
    exit 1
}
Write-Output '自测全部通过'
exit 0
