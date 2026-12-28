@echo off
rem Fabrique mod\bin\GlobalEyeCamera.dll (vraie camera) et camera\build\banc.exe (essais hors jeu, sans lancer DCS).
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul 2>nul
cd /d "%~dp0.."
if not exist camera\build mkdir camera\build
if not exist mod\bin mkdir mod\bin
set OPT=/nologo /std:c++17 /O2 /W4 /EHsc /MT /utf-8 /fp:precise /Fo:camera\build\
if "%1"=="banc" goto banc
cl %OPT% /LD camera\src\camera.cpp /Fe:mod\bin\GlobalEyeCamera.dll /link /IMPLIB:camera\build\camera.lib || exit /b 1
if "%1"=="dll" exit /b 0
:banc
cl %OPT% camera\banc\banc.cpp /Fe:camera\build\banc.exe || exit /b 1
