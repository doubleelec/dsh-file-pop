@echo off
setlocal
cd /d "%~dp0.."
for /f "USEBACKQ delims=" %%v in (`node -p "require('./package.json').version"`) do set "VER=%%v"
echo === Publishing @doubleelec/dsh-file-pop@%VER% as alpha ===
npm publish --tag alpha --registry https://registry.npmjs.org --cache .\.npmcache
echo.
echo === Done (exit %ERRORLEVEL%). ===
exit /b %ERRORLEVEL%
