@echo off
setlocal
cd /d "%~dp0.."
echo === Promoting the current alpha version to latest ===
for /f "USEBACKQ delims=" %%v in (`npm view @doubleelec/dsh-file-pop dist-tags.alpha --registry https://registry.npmjs.org`) do set "ALPHA=%%v"
if "%ALPHA%"=="" (
  echo Could not read the alpha dist-tag. Aborting.
  exit /b 1
)
echo alpha = %ALPHA%
npm dist-tag add @doubleelec/dsh-file-pop@%ALPHA% latest --registry https://registry.npmjs.org
echo.
echo === Done (exit %ERRORLEVEL%). ===
exit /b %ERRORLEVEL%
