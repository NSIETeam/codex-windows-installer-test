Codex Windows x64 单文件安装器
==============================

版本：rust-v0.175.0（2026-12-09，openai/codex 官方 GitHub Release）
适用：Windows 10 / 11，64 位 Intel/AMD（x86_64）。不支持 32 位系统。

这是什么东西
------------
官方 GitHub Release 里的 codex-x86_64-pc-windows-msvc.exe 是 Codex CLI，
也就是命令行 / 终端界面（TUI），不是图形桌面版。
本安装器只是给它加了一个自解压外壳，并自动完成"放到 PATH + 建快捷方式"。

也就是说：装完你得到的是终端里的 codex，不是一个带窗口的 App。

关于桌面版（重要）
------------------
`codex app` 不是"启动内置 GUI"，它只是一个跳板：
  1. 先查系统里有没有安装 MSIX 桌面版（AppID 形如 OpenAI.Codex_*!App）；
  2. 有 → 用 codex://threads/new?path=... 深链打开桌面版；
  3. 没有 → 直接打开微软的安装器下载页（get.microsoft.com/installer/download/9PLM9XGG6VKS）。

所以桌面版无法绕开微软渠道。要图形界面只能走官方唯一入口：
  https://apps.microsoft.com/detail/9plm9xgg6vks
  winget install --id 9PLM9XGG6VKS -s msstore

安装器会检测桌面版是否存在：存在才创建「Codex 桌面版」快捷方式，
不存在就只创建「Codex CLI」快捷方式，不给你留死链接。

使用方法
--------
双击 Codex-Windows-x64-Setup.exe，等待解压和安装完成。

安装器会：
1. 校验 codex.exe 的 SHA-256；
2. 复制到 %LOCALAPPDATA%\Programs\Codex\codex.exe；
3. 把该目录加入当前用户 PATH（不修改系统 PATH）；
4. 在桌面和开始菜单创建「Codex CLI」快捷方式（终端 TUI）；
   若系统已装 MSIX 桌面版，额外创建「Codex 桌面版」；
5. 已有旧版 codex.exe 会自动备份为 codex.exe.bak.<时间戳>。

安装完成后，重新打开终端，运行：

    codex            启动终端 TUI
    codex --version  查看版本
    codex app        打开桌面版工作区（需已装 MSIX 桌面版）

静默安装
--------
Codex-Windows-x64-Setup.exe /S

注意：静默模式不显示最后的暂停提示。

卸载
----
1. 删除 %LOCALAPPDATA%\Programs\Codex
2. 删除桌面和开始菜单的「Codex CLI」/「Codex 桌面版」快捷方式
3. 系统属性 → 环境变量 → 用户变量 Path → 删除 %LOCALAPPDATA%\Programs\Codex
