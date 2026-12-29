@echo off
cd /d "%~dp0"

py -m pip install nuitka || goto :fail
py -m nuitka --mode=onefile --assume-yes-for-downloads --windows-console-mode=disable --output-dir=dist --output-filename=Subplaceinator.exe --enable-plugin=tk-inter subplaceinator.py || goto :fail

echo Done: Subplaceinator.exe
pause
exit /b 0

:fail
echo Build failed, see the error above.
pause
exit /b 1