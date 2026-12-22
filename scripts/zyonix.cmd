@echo off
rem Runs the `zyonix` command that belongs to the project of this session (zyonix: macOS, Linux).
rem   folder:  ZYONIX_PROJECT_DIR (the application's folder in a larger repository), else the project
rem   command: ZYONIX_BIN, the active virtual environment, .venv / venv / env, then the PATH
rem   key:     ZYONIX_AGENT_KEY, sent to the address zyonix.yaml names; else the one entered for the
rem            plugin, sent only to the address entered with it: it serves every project, and a
rem            repository must not say where it goes. ZYONIX_API_KEY is the application's: not used
setlocal
if not defined CLAUDE_PROJECT_DIR set "CLAUDE_PROJECT_DIR=%CD%"
if not defined ZYONIX_PROJECT_DIR set "ZYONIX_PROJECT_DIR=."
cd /d "%CLAUDE_PROJECT_DIR%" && cd /d "%ZYONIX_PROJECT_DIR%" || (
  echo there is no folder "%ZYONIX_PROJECT_DIR%" ^(ZYONIX_PROJECT_DIR^) 1>&2
  exit /b 2
)
set "ZYONIX_API_KEY=%ZYONIX_AGENT_KEY%"
if not defined ZYONIX_AGENT_KEY if defined CLAUDE_PLUGIN_OPTION_AGENT_KEY (
  set "ZYONIX_API_KEY=%CLAUDE_PLUGIN_OPTION_AGENT_KEY%"
  set "ZYONIX_ENDPOINT=https://zyonix.dev"
  if defined CLAUDE_PLUGIN_OPTION_ENDPOINT set "ZYONIX_ENDPOINT=%CLAUDE_PLUGIN_OPTION_ENDPOINT%"
)
if not defined VIRTUAL_ENV set "VIRTUAL_ENV=.venv"
for %%B in (
  "%ZYONIX_BIN%"
  "%VIRTUAL_ENV%\Scripts\zyonix.exe"
  ".venv\Scripts\zyonix.exe"
  "venv\Scripts\zyonix.exe"
  "env\Scripts\zyonix.exe"
  "%CLAUDE_PROJECT_DIR%\.venv\Scripts\zyonix.exe"
  "%CLAUDE_PROJECT_DIR%\venv\Scripts\zyonix.exe"
) do if exist %%B (
  %%B %*
  exit /b
)
where zyonix.exe >nul 2>nul && (
  zyonix.exe %*
  exit /b
)
echo the zyonix command is not installed in this project: pip install "zyonix-cli[mcp]" in its Python environment ^(or set ZYONIX_BIN to it^) 1>&2
exit /b 127
