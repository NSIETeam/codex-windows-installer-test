# Codex Windows x64 installer test

Builds a single-file Windows installer for OpenAI Codex and tests it on a GitHub Actions `windows-latest` runner.

The installer embeds:

- official `codex-x86_64-pc-windows-msvc.exe` from `openai/codex` release `rust-v0.175.0`
- `install.ps1` (hash check, per-user install, PATH update, shortcuts)
- `install.cmd` (double-click entry point, optional `/S` silent mode)

Workflow: `.github/workflows/windows-test.yml`

It verifies:

- downloaded Codex SHA-256 matches the official release digest
- the built installer exits 0 in silent mode
- installed binary exists and matches the same SHA-256
- the install directory is present in the user PATH
- the desktop shortcut exists
- `codex --version` reports `0.175.0`

## Run

```powershell
gh workflow run windows-test.yml
gh run watch
```

## Installer usage

```text
Codex-Windows-x64-Setup.exe        # interactive, pauses at the end
Codex-Windows-x64-Setup.exe /S     # silent
```
