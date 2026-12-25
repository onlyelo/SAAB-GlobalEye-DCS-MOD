@echo off
rem Fabrique mod\bin\GlobalEyeFM.dll (modele de vol) et efm\build\banc.exe (essais hors jeu).
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul
cd /d "%~dp0.."
if not exist efm\build mkdir efm\build
if not exist mod\bin mkdir mod\bin
set OPT=/nologo /std:c++17 /O2 /EHsc /MT /utf-8 /fp:precise /Fo:efm\build\
if "%1"=="banc" goto banc
cl %OPT% /LD /I"G:\DCS World\API\include" efm\src\dcs.cpp /Fe:mod\bin\GlobalEyeFM.dll /link /IMPLIB:efm\build\dcs.lib || exit /b 1
if "%1"=="dll" exit /b 0
:banc
cl %OPT% efm\banc\banc.cpp /Fe:efm\build\banc.exe || exit /b 1
