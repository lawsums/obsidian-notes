@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo 正在为Obsidian工作区创建统一的配置符号链接...

:: 公共配置目录
set "obsidianConfig=E:\Documents\Obsidian\.obsidian"
set "vimrcConfig=E:\Documents\Obsidian\.obsidian.vimrc"
set "excalidrawConfig=E:\Documents\Obsidian\Excalidraw"
set "pluginsConfig=E:\Documents\Obsidian\Plugins"
set "templatesConfig=E:\Documents\Obsidian\Templates"
set "configsConfig=E:\Documents\Obsidian\Configs"
set "dairiesConfig=E:\Documents\Obsidian\Dairies"

:: 检查目标文件夹/文件是否存在
if not exist "%obsidianConfig%" (
    echo 错误：Obsidian配置文件夹不存在！
    echo 请检查路径：%obsidianConfig%
    pause
    exit /b 1
)

if not exist "%vimrcConfig%" (
    echo 错误：Vimrc配置文件不存在！
    echo 请检查路径：%vimrcConfig%
    pause
    exit /b 1
)

if not exist "%excalidrawConfig%" (
    echo 错误：Excalidraw文件夹不存在！
    echo 请检查路径：%excalidrawConfig%
    pause
    exit /b 1
)

if not exist "%pluginsConfig%" (
    echo 错误：Plugins文件夹不存在！
    echo 请检查路径：%pluginsConfig%
    pause
    exit /b 1
)

if not exist "%templatesConfig%" (
    echo 错误：Templates文件夹不存在！
    echo 请检查路径：%templatesConfig%
    pause
    exit /b 1
)

if not exist "%configsConfig%" (
    echo 错误：Configs文件夹不存在！
    echo 请检查路径：%configsConfig%
    pause
    exit /b 1
)

if not exist "%dairiesConfig%" (
    echo 错误：Dairies文件夹不存在！
    echo 请检查路径：%dairiesConfig%
    pause
    exit /b 1
)

:: 计数器
set obsidianCount=0
set vimrcCount=0
set excalidrawCount=0
set pluginsCount=0
set templatesCount=0
set configsCount=0
set dairiesCount=0

:: 遍历当前目录下的所有子文件夹
for /d %%i in (*) do (
    :: 排除config文件夹和系统文件夹
    if /i not "%%~nxi"=="config" if /i not "%%~nxi"=="System Volume Information" (
        
        :: 为.obsidian创建符号链接
        if not exist "%%i\.obsidian" (
            echo 正在为 %%i 创建.obsidian符号链接...
            mklink /j "%%i\.obsidian" "%obsidianConfig%" >nul 2>&1
            if !errorlevel! equ 0 (
                echo  ✓ 成功创建.obsidian链接
                set /a obsidianCount+=1
            ) else (
                echo  ✗ 创建.obsidian链接失败
            )
        ) else (
            echo 跳过 %%i（已存在.obsidian文件夹或链接）
        )
        
        :: 为.obsidian.vimrc创建符号链接
        if not exist "%%i\.obsidian.vimrc" (
            echo 正在为 %%i 创建.obsidian.vimrc符号链接...
            mklink /h "%%i\.obsidian.vimrc" "%vimrcConfig%" >nul 2>&1
            if !errorlevel! equ 0 (
                echo  ✓ 成功创建.obsidian.vimrc链接
                set /a vimrcCount+=1
            ) else (
                echo  ✗ 创建.obsidian.vimrc链接失败
            )
        ) else (
            echo 跳过 %%i（已存在.obsidian.vimrc文件或链接）
        )
        
        :: 为Excalidraw创建符号链接
        if not exist "%%i\Excalidraw" (
            echo 正在为 %%i 创建Excalidraw符号链接...
            mklink /j "%%i\Excalidraw" "%excalidrawConfig%" >nul 2>&1
            if !errorlevel! equ 0 (
                echo  ✓ 成功创建Excalidraw链接
                set /a excalidrawCount+=1
            ) else (
                echo  ✗ 创建Excalidraw链接失败
            )
        ) else (
            echo 跳过 %%i（已存在Excalidraw文件夹或链接）
        )
        
        :: 为Plugins创建符号链接
        if not exist "%%i\Plugins" (
            echo 正在为 %%i 创建Plugins符号链接...
            mklink /j "%%i\Plugins" "%pluginsConfig%" >nul 2>&1
            if !errorlevel! equ 0 (
                echo  ✓ 成功创建Plugins链接
                set /a pluginsCount+=1
            ) else (
                echo  ✗ 创建Plugins链接失败
            )
        ) else (
            echo 跳过 %%i（已存在Plugins文件夹或链接）
        )
        
        :: 为Templates创建符号链接
        if not exist "%%i\Templates" (
            echo 正在为 %%i 创建Templates符号链接...
            mklink /j "%%i\Templates" "%templatesConfig%" >nul 2>&1
            if !errorlevel! equ 0 (
                echo  ✓ 成功创建Templates链接
                set /a templatesCount+=1
            ) else (
                echo  ✗ 创建Templates链接失败
            )
        ) else (
            echo 跳过 %%i（已存在Templates文件夹或链接）
        )
        
        :: 为Configs创建符号链接
        if not exist "%%i\Configs" (
            echo 正在为 %%i 创建Configs符号链接...
            mklink /j "%%i\Configs" "%configsConfig%" >nul 2>&1
            if !errorlevel! equ 0 (
                echo  ✓ 成功创建Configs链接
                set /a configsCount+=1
            ) else (
                echo  ✗ 创建Configs链接失败
            )
        ) else (
            echo 跳过 %%i（已存在Configs文件夹或链接）
        )
        
        :: 为Dairies创建符号链接
        if not exist "%%i\Dairies" (
            echo 正在为 %%i 创建Dairies符号链接...
            mklink /j "%%i\Dairies" "%dairiesConfig%" >nul 2>&1
            if !errorlevel! equ 0 (
                echo  ✓ 成功创建Dairies链接
                set /a dairiesCount+=1
            ) else (
                echo  ✗ 创建Dairies链接失败
            )
        ) else (
            echo 跳过 %%i（已存在Dairies文件夹或链接）
        )
        
        echo.
    )
)

echo.
echo 操作完成！
echo 共创建了 %obsidianCount% 个.obsidian符号链接
echo 共创建了 %vimrcCount% 个.obsidian.vimrc符号链接
echo 共创建了 %excalidrawCount% 个Excalidraw符号链接
echo 共创建了 %pluginsCount% 个Plugins符号链接
echo 共创建了 %templatesCount% 个Templates符号链接
echo 共创建了 %configsCount% 个Configs符号链接
echo 共创建了 %dairiesCount% 个Dairies符号链接
pause

