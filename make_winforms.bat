@echo off
if exist winforms.exe goto DONE
odin build builder -out:winforms.exe
if not %errorlevel% equ 0 goto FAILED
echo winforms.exe is compiled successfully! Now you can run your source files with winforms!
set "WINFORMS_DIR=%~dp0"
powershell -NoProfile -Command "$d=$env:WINFORMS_DIR.TrimEnd('\'); $p=[Environment]::GetEnvironmentVariable('Path','User'); foreach ($e in $p -split ';') { if ($e.Trim().TrimEnd('\') -ieq $d) { exit 0 } }; exit 1"
if not errorlevel 1 goto ALREADYINPATH
echo.
echo Do you want to add winforms.exe to PATH, so you can use it from any folder?
echo [Y] Yes - add to PATH, shared mode
echo [N] No - use copy mode, copy winforms folder into each project
choice /C YN /M "Add to PATH"
if errorlevel 2 goto DONE
if errorlevel 1 goto ADDPATH
goto DONE

:ALREADYINPATH
echo winforms.exe folder is already in PATH. You can use it from any folder: winforms C:\AppA\app.odin -run
goto DONE

:ADDPATH
powershell -NoProfile -Command "$d=$env:WINFORMS_DIR.TrimEnd('\'); $p=[Environment]::GetEnvironmentVariable('Path','User'); foreach ($e in $p -split ';') { if ($e.Trim().TrimEnd('\') -ieq $d) { exit 0 } }; if ($p) { $p=$p.TrimEnd(';')+';'+$env:WINFORMS_DIR } else { $p=$env:WINFORMS_DIR }; [Environment]::SetEnvironmentVariable('Path', $p, 'User')"
echo Added to PATH. Close and reopen cmd, then use: winforms C:\AppA\app.odin -run
goto DONE

:FAILED
echo Failed to compile winforms.exe. Check the errors above.
goto DONE

:DONE
