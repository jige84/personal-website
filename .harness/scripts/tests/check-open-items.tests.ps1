#Requires -Version 7.0
<#
  自测：欠账台账校验脚本（CHG-131）。
  只验证结构与逾期判定，不跑项目构建。
#>
$ErrorActionPreference = 'Stop'
$script:failures = 0

$here = Split-Path -Parent $PSCommandPath
$checker = Join-Path (Split-Path -Parent $here) 'check-open-items.ps1'

function Assert-ExitCode {
    param([string]$Name, [int]$Actual, [int]$Expected, [string]$Output)
    if ($Actual -eq $Expected) { Write-Output "[PASS] $Name : 退出码 $Actual" }
    else {
        Write-Output "[FAIL] $Name : 期望 $Expected，实际 $Actual"
        Write-Output $Output
        $script:failures++
    }
}

function Assert-OutputContains {
    param([string]$Name, [string]$Output, [string]$Needle)
    if ($Output -like "*$Needle*") { Write-Output "[PASS] $Name : 输出包含「$Needle」" }
    else {
        Write-Output "[FAIL] $Name : 输出未包含「$Needle」"
        Write-Output $Output
        $script:failures++
    }
}

function New-TempHarness {
    param([string]$Label, [string]$ItemsJson)
    $dir = Join-Path ([System.IO.Path]::GetTempPath()) ("oi-check-$Label-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path (Join-Path $dir 'changes') | Out-Null
    Set-Content -LiteralPath (Join-Path $dir 'changes' 'index.json') -Value '{"changes":[{"id":"CHG-900-probe","directory":"CHG-900-probe","tier":"light","status":"open","owner":"x","updatedAt":"2026-11-01"}]}' -Encoding utf8
    Set-Content -LiteralPath (Join-Path $dir 'open-items.json') -Value $ItemsJson -Encoding utf8
    return $dir
}

$baseItem = @'
{
  "id": "OI-900",
  "changeId": "CHG-900-probe",
  "item": "示例欠账",
  "owner": "测试",
  "raisedAt": "2026-11-01",
  "dueAt": "2099-01-01",
  "status": "open",
  "closedAt": null,
  "closedBy": null,
  "evidence": null
}
'@

# --- 1. 正常台账应通过 ---
$ok = New-TempHarness -Label 'ok' -ItemsJson ('{"items":[' + $baseItem + ']}')
try {
    $out1 = & pwsh -NoProfile -File $checker -HarnessRoot $ok 2>&1 | Out-String
    Assert-ExitCode -Name '正常台账' -Actual $LASTEXITCODE -Expected 0 -Output $out1
}
finally { Remove-Item -Recurse -Force -LiteralPath $ok -ErrorAction SilentlyContinue }

# --- 2. 逾期未关闭应失败 ---
$expired = $baseItem.Replace('"dueAt": "2099-01-01"', '"dueAt": "2020-01-01"')
$h2 = New-TempHarness -Label 'overdue' -ItemsJson ('{"items":[' + $expired + ']}')
try {
    $out2 = & pwsh -NoProfile -File $checker -HarnessRoot $h2 2>&1 | Out-String
    Assert-ExitCode -Name '逾期欠账' -Actual $LASTEXITCODE -Expected 1 -Output $out2
    Assert-OutputContains -Name '逾期提示' -Output $out2 -Needle '逾期欠账'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h2 -ErrorAction SilentlyContinue }

# --- 3. 已关闭但缺证据应失败 ---
$closed = $baseItem.Replace('"status": "open"', '"status": "closed"')
$h3 = New-TempHarness -Label 'closed' -ItemsJson ('{"items":[' + $closed + ']}')
try {
    $out3 = & pwsh -NoProfile -File $checker -HarnessRoot $h3 2>&1 | Out-String
    Assert-ExitCode -Name '关闭无证据' -Actual $LASTEXITCODE -Expected 1 -Output $out3
    Assert-OutputContains -Name '关闭无证据原因' -Output $out3 -Needle '已关闭但缺证据'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h3 -ErrorAction SilentlyContinue }

# --- 4. 关联变更未登记应失败 ---
$badChange = $baseItem.Replace('"changeId": "CHG-900-probe"', '"changeId": "CHG-999-nope"')
$h4 = New-TempHarness -Label 'badchange' -ItemsJson ('{"items":[' + $badChange + ']}')
try {
    $out4 = & pwsh -NoProfile -File $checker -HarnessRoot $h4 2>&1 | Out-String
    Assert-ExitCode -Name '关联变更未登记' -Actual $LASTEXITCODE -Expected 1 -Output $out4
    Assert-OutputContains -Name '关联变更原因' -Output $out4 -Needle '未在 index.json 登记'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h4 -ErrorAction SilentlyContinue }

# --- 5. 未启用台账应 SKIP 通过 ---
$h5 = New-TempHarness -Label 'none' -ItemsJson '{"items":[]}'
try {
    Remove-Item -LiteralPath (Join-Path $h5 'open-items.json') -Force
    $out5 = & pwsh -NoProfile -File $checker -HarnessRoot $h5 2>&1 | Out-String
    Assert-ExitCode -Name '未启用台账' -Actual $LASTEXITCODE -Expected 0 -Output $out5
    Assert-OutputContains -Name '未启用提示' -Output $out5 -Needle '未启用欠账台账'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h5 -ErrorAction SilentlyContinue }

# --- 6. 索引缺失时不得假绿灯（必须 FAIL）---
$h6 = New-TempHarness -Label 'noindex' -ItemsJson ('{"items":[' + $baseItem + ']}')
try {
    Remove-Item -LiteralPath (Join-Path $h6 'changes' 'index.json') -Force
    $out6 = & pwsh -NoProfile -File $checker -HarnessRoot $h6 2>&1 | Out-String
    Assert-ExitCode -Name '索引缺失' -Actual $LASTEXITCODE -Expected 1 -Output $out6
    Assert-OutputContains -Name '索引缺失原因' -Output $out6 -Needle '无法校验关联变更'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h6 -ErrorAction SilentlyContinue }

# --- 7. 关闭证据写成占位词应失败 ---
$fakeEv = $baseItem.Replace('"status": "open"', '"status": "closed"').Replace('"closedAt": null', '"closedAt": "2026-11-01"').Replace('"closedBy": null', '"closedBy": "张三"').Replace('"evidence": null', '"evidence": "无"')
$h7 = New-TempHarness -Label 'fakeev' -ItemsJson ('{"items":[' + $fakeEv + ']}')
try {
    $out7 = & pwsh -NoProfile -File $checker -HarnessRoot $h7 2>&1 | Out-String
    Assert-ExitCode -Name '证据写成占位词' -Actual $LASTEXITCODE -Expected 1 -Output $out7
    Assert-OutputContains -Name '占位词原因' -Output $out7 -Needle '证据写成占位词'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h7 -ErrorAction SilentlyContinue }

# --- 8. -AsOf 非法日期应给出 FAIL 与 Summary，而不是抛堆栈 ---
$h8 = New-TempHarness -Label 'asof' -ItemsJson ('{"items":[' + $baseItem + ']}')
try {
    $out8 = & pwsh -NoProfile -File $checker -HarnessRoot $h8 -AsOf '昨天' 2>&1 | Out-String
    Assert-ExitCode -Name '非法 AsOf' -Actual $LASTEXITCODE -Expected 1 -Output $out8
    Assert-OutputContains -Name '非法 AsOf 提示' -Output $out8 -Needle '-AsOf 不是合法日期'
    Assert-OutputContains -Name '非法 AsOf 仍有 Summary' -Output $out8 -Needle 'Summary:'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h8 -ErrorAction SilentlyContinue }

# --- 9. id 形态不合规应失败 ---
$badId = $baseItem.Replace('"id": "OI-900"', '"id": "BAD-1"')
$h9 = New-TempHarness -Label 'badid' -ItemsJson ('{"items":[' + $badId + ']}')
try {
    $out9 = & pwsh -NoProfile -File $checker -HarnessRoot $h9 2>&1 | Out-String
    Assert-ExitCode -Name 'id 形态' -Actual $LASTEXITCODE -Expected 1 -Output $out9
    Assert-OutputContains -Name 'id 形态原因' -Output $out9 -Needle '形态应为 OI-NNN'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h9 -ErrorAction SilentlyContinue }

# --- 10. 索引结构异常（缺 changes 数组）应 FAIL 且走专用提示 ---
$h10 = New-TempHarness -Label 'emptyindex' -ItemsJson ('{"items":[' + $baseItem + ']}')
try {
    Set-Content -LiteralPath (Join-Path $h10 'changes' 'index.json') -Value '{"changes":[]}' -Encoding utf8
    $out10 = & pwsh -NoProfile -File $checker -HarnessRoot $h10 2>&1 | Out-String
    Assert-ExitCode -Name '空索引' -Actual $LASTEXITCODE -Expected 1 -Output $out10
    Assert-OutputContains -Name '空索引原因' -Output $out10 -Needle '没有任何变更'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h10 -ErrorAction SilentlyContinue }

# --- 11. 关闭证据为自由文本应 FAIL（不能两个字就关账）---
$freeText = $baseItem.Replace('"status": "open"', '"status": "closed"').Replace('"closedAt": null', '"closedAt": "2026-11-01"').Replace('"closedBy": null', '"closedBy": "张三"').Replace('"evidence": null', '"evidence": "已确认"')
$h11 = New-TempHarness -Label 'freetext' -ItemsJson ('{"items":[' + $freeText + ']}')
try {
    $out11 = & pwsh -NoProfile -File $checker -HarnessRoot $h11 2>&1 | Out-String
    Assert-ExitCode -Name '自由文本证据' -Actual $LASTEXITCODE -Expected 1 -Output $out11
    Assert-OutputContains -Name '自由文本原因' -Output $out11 -Needle '不接受自由文本'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h11 -ErrorAction SilentlyContinue }

# --- 12. 关闭证据指向真实存在的绝对路径应 PASS ---
$realFile = Join-Path ([System.IO.Path]::GetTempPath()) ('oi-evidence-' + [guid]::NewGuid().ToString('N') + '.txt')
Set-Content -LiteralPath $realFile -Value 'evidence' -Encoding utf8
$absEv = $baseItem.Replace('"status": "open"', '"status": "closed"').Replace('"closedAt": null', '"closedAt": "2026-11-01"').Replace('"closedBy": null', '"closedBy": "张三"').Replace('"evidence": null', ('"evidence": "' + ($realFile -replace '\\', '\\\\') + '"'))
$h12 = New-TempHarness -Label 'absev' -ItemsJson ('{"items":[' + $absEv + ']}')
try {
    $out12 = & pwsh -NoProfile -File $checker -HarnessRoot $h12 2>&1 | Out-String
    Assert-ExitCode -Name '绝对路径证据存在' -Actual $LASTEXITCODE -Expected 0 -Output $out12
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $h12 -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $realFile -Force -ErrorAction SilentlyContinue
}

# --- 13. 非法日期（2026-99-99 / 2026-13-45）应报错但不能中止整份报告 ---
$badDate = $baseItem.Replace('"dueAt": "2099-01-01"', '"dueAt": "2026-13-45"')
$h13 = New-TempHarness -Label 'baddate' -ItemsJson ('{"items":[' + $badDate + ']}')
try {
    $out13 = & pwsh -NoProfile -File $checker -HarnessRoot $h13 2>&1 | Out-String
    Assert-ExitCode -Name '非法 dueAt' -Actual $LASTEXITCODE -Expected 1 -Output $out13
    Assert-OutputContains -Name '非法 dueAt 原因' -Output $out13 -Needle '不是真实日期'
    Assert-OutputContains -Name '非法 dueAt 仍有 Summary' -Output $out13 -Needle 'Summary:'
}
finally { Remove-Item -Recurse -Force -LiteralPath $h13 -ErrorAction SilentlyContinue }

Write-Output ""
if ($script:failures -gt 0) {
    Write-Output "自测失败: $($script:failures) 项"
    exit 1
}
Write-Output '自测全部通过'
exit 0
