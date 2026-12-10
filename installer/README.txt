Codex Windows x64 单文件安装器
==============================

版本：rust-v0.175.0（2026-12-09，openai/codex 官方 GitHub Release）
适用：Windows 10 / 11，64 位 Intel/AMD（x86_64）。不支持 32 位系统。

使用方法
--------
双击 Codex-Windows-x64-Setup.exe，等待解压和安装完成。

安装器会：
1. 校验 codex.exe 的 SHA-256；
2. 复制到 %LOCALAPPDATA%\Programs\Codex\codex.exe；
3. 把该目录加入当前用户 PATH（不修改系统 PATH）；
4. 在桌面和开始菜单创建「Codex App」快捷方式；
5. 已有旧版 codex.exe 会自动备份为 codex.exe.bak.<时间戳>。

安装完成后，重新打开终端，运行：

    codex app

也可以直接双击桌面上的「Codex App」。

静默安装
--------
Codex-Windows-x64-Setup.exe /S

注意：静默模式不显示最后的暂停提示。

卸载
----
1. 删除 %LOCALAPPDATA%\Programs\Codex
2. 删除桌面和开始菜单的「Codex App」快捷方式
3. 系统属性 → 环境变量 → 用户变量 Path → 删除 %LOCALAPPDATA%\Programs\Codex
