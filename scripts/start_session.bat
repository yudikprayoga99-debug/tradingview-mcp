@echo off
REM One-click launcher: starts TradingView with CDP debugging, then opens Claude Code.
REM Usage: scripts\start_session.bat
REM Or double-click from a desktop shortcut pointed at this file.

setlocal
cd /d "%~dp0.."

echo ============================================
echo  Starting TradingView (debug mode)...
echo ============================================
call scripts\launch_tv_debug.bat
if errorlevel 1 (
    echo.
    echo [!] TradingView did not confirm CDP readiness.
    echo     Claude Code will still open - once inside, ask it to
    echo     run "tv_launch" to retry ^(handles MSIX/Access-denied cases^).
    echo.
)

echo.
echo ============================================
echo  Starting Claude Code...
echo ============================================
claude

endlocal
