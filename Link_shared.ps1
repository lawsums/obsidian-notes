# encoding: utf8
<#
.SYNOPSIS
为 Obsidian 工作区创建统一的配置链接。
将共享配置目录中的所有文件夹创建为符号链接 (Junction)，将所有文件创建为硬链接 (HardLink)。

.DESCRIPTION
此脚本会遍历当前目录下的所有子文件夹（作为 Obsidian Vaults），并排除共享配置目录本身和系统文件夹。
注意：运行此脚本需要管理员权限。
#>

# ----------------------------------------------------
# 配置区域
# ----------------------------------------------------

# 【必填】定义共享配置的源目录。请将所有共享的配置文件夹/文件（如.obsidian, Templates, .vimrc等）放入此目录。
$SharedSourceDir = "E:\Documents\Obsidian"
# 【必填】定义要遍历的目标工作区根目录。默认设置为脚本运行时的当前目录。
$TargetWorkspaceRoot = Get-Location

# ----------------------------------------------------
# 检查管理员权限
# ----------------------------------------------------
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)) {
    Write-Host "----------------------------------------------------"
    Write-Host "错误：本脚本需要管理员权限来创建符号链接和硬链接。" -ForegroundColor Red
    Write-Host "请右键点击本脚本，选择 '以管理员身份运行'。" -ForegroundColor Yellow
    Write-Host "----------------------------------------------------"
    Pause
    exit
}

Write-Host "----------------------------------------------------"
Write-Host "正在为Obsidian工作区创建统一的配置链接..."
Write-Host "共享配置源目录: $($SharedSourceDir)"
Write-Host "----------------------------------------------------"

# 计数器
$totalFilesLinked = 0
$totalDirsLinked = 0
$totalWorkspacesProcessed = 0

# ---------------------------------
# 步骤 1: 检查共享配置源目录是否存在
# ---------------------------------
if (-not (Test-Path $SharedSourceDir)) {
    Write-Host "错误：共享配置源文件夹不存在！" -ForegroundColor Red
    Write-Host "正在为您创建它: $($SharedSourceDir)" -ForegroundColor Yellow
    
    try {
        New-Item -Path $SharedSourceDir -ItemType Directory -Force | Out-Null
        Write-Host "----------------------------------------------------"
        Write-Host "成功创建共享源文件夹。" -ForegroundColor Green
        Write-Host "请将您的配置（例如：.obsidian, Templates, Plugins等）放入此文件夹中，然后重新运行本脚本。" -ForegroundColor Yellow
        Write-Host "----------------------------------------------------"
        Pause
        exit 0
    }
    catch {
        Write-Host "致命错误：无法创建共享源文件夹。请手动检查权限和路径。" -ForegroundColor Red
        Pause
        exit 1
    }
}


# ---------------------------------
# 步骤 2: 遍历当前目录下的所有子文件夹（Vault）
# ---------------------------------
Get-ChildItem -Path $TargetWorkspaceRoot -Directory | ForEach-Object {
    $Vault = $_

    # 排除共享配置文件夹和系统文件夹
    if ($Vault.FullName -ne $SharedSourceDir -and $Vault.Name -ne "System Volume Information") {
        
        Write-Host ""
        Write-Host "========================================"
        Write-Host "正在处理工作区/Vault：$($Vault.Name)"
        Write-Host "========================================"
        $totalWorkspacesProcessed++

        # 遍历共享源目录中的所有内容
        Get-ChildItem -Path $SharedSourceDir -Force | ForEach-Object {
            $SourceItem = $_
            $LinkPath = Join-Path -Path $Vault.FullName -ChildPath $SourceItem.Name
            
            if (-not (Test-Path $LinkPath)) {
                
                # 确定链接类型：目录使用 Junction (符号链接)，文件使用 HardLink (硬链接)
                if ($SourceItem.PSIsContainer) {
                    $LinkType = "Junction"
                    $LinkDescription = "【目录符号链接】"
                } else {
                    $LinkType = "HardLink"
                    $LinkDescription = "【文件硬链接】"
                }

                Write-Host "正在创建链接 $($LinkDescription)：$($SourceItem.Name)..." -NoNewline
                
                try {
                    # 创建链接
                    New-Item -Path $LinkPath -ItemType $LinkType -Target $SourceItem.FullName -ErrorAction Stop | Out-Null
                    Write-Host " ✓ 成功创建" -ForegroundColor Green

                    if ($SourceItem.PSIsContainer) {
                        $totalDirsLinked++
                    } else {
                        $totalFilesLinked++
                    }
                }
                catch {
                    Write-Host " ✗ 失败 ($($_.Exception.Message))" -ForegroundColor Red
                }
            } else {
                Write-Host "跳过：$($SourceItem.Name) 已存在" -ForegroundColor DarkGray
            }
        }
    }
}

Write-Host ""
Write-Host "========================================"
Write-Host "操作完成！"
Write-Host "========================================"
Write-Host "总共处理的 Obsidian 工作区数量: $($totalWorkspacesProcessed)" -ForegroundColor Cyan
Write-Host "创建的文件夹符号链接总数: $($totalDirsLinked)" -ForegroundColor Cyan
Write-Host "创建的文件硬链接总数: $($totalFilesLinked)" -ForegroundColor Cyan
Write-Host ""
Pause

