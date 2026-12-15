@echo off
setlocal

set "PARSER_OPTIONS="
if /I "%~1"=="no-prompt" (
    set "PARSER_OPTIONS=--no-prompt"
    shift
)

if "%~1"=="" (
    echo Usage: run.bat [no-prompt] ^<source.rice^>
    exit /b 2
)

set "SOURCE=%~f1"
pushd "%~dp0"

if not exist "%SOURCE%" (
    echo Cannot find source file "%SOURCE%".
    popd
    exit /b 2
)

where gcc >nul 2>nul
if errorlevel 1 (
    echo gcc not found in PATH. Install GCC ^(see README.txt^); refusing to use possibly stale executables.
    popd
    exit /b 2
)

gcc -std=c11 -Wall -Wextra -pedantic lexer.c -o lexer.exe
if errorlevel 1 (
    popd
    exit /b 1
)

gcc -std=c11 -Wall -Wextra -pedantic parser.c -o parser.exe
if errorlevel 1 (
    popd
    exit /b 1
)

lexer.exe "%SOURCE%"
set "LEXER_RESULT=%ERRORLEVEL%"

parser.exe ".\Symbol Table.txt" --parse-tree %PARSER_OPTIONS%
set "RESULT=%ERRORLEVEL%"
popd

if not "%LEXER_RESULT%"=="0" (
    if "%RESULT%"=="0" exit /b %LEXER_RESULT%
)
exit /b %RESULT%
