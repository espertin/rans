@echo off
title Instalador Automatico - LockBit 5.0 PoC para TCC
color 0A

echo ============================================================
echo    INSTALADOR AUTOMATICO - LOCKBIT 5.0 PoC
echo    TCC - Ambiente de Testes
echo ============================================================
echo.

echo [1/6] Verificando administrador...
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Executando como administrador...
    powershell Start-Process -FilePath "%0" -Verb RunAs
    exit /b
)
echo [+] Modo administrador OK!
echo.

echo [2/6] Verificando winget (Microsoft Package Manager)...
winget --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] winget nao encontrado. Baixando e instalando...
    powershell -Command "Invoke-WebRequest -Uri 'https://aka.ms/getwinget' -OutFile '%temp%\winget.msixbundle'"
    powershell -Command "Add-AppxPackage -Path '%temp%\winget.msixbundle'"
    echo [+] winget instalado!
) else (
    echo [+] winget ja instalado!
)
echo.

echo [3/6] Verificando G++ Compiler...
g++ --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] G++ nao encontrado. Instalando MinGW...
    echo Isso pode levar alguns minutos. Aguarde...
    
    REM Tenta instalar via winget
    winget install -e --id GnuWin32.GnuWin32 --silent --accept-package-agreements 2>nul
    winget install -e --id MSYS2.MSYS2 --silent --accept-package-agreements 2>nul
    
    REM Adiciona ao PATH do sistema
    setx PATH "%PATH%;C:\msys64\ucrt64\bin;C:\MinGW\bin" /M
    
    echo [+] MinGW instalado!
) else (
    echo [+] G++ ja instalado!
)
echo.

echo [4/6] Aguardando instalacao finalizar...
timeout /t 3 /nobreak >nul
echo.

echo [5/6] Compilando os arquivos .cpp...
echo.

REM Compila stage1 (loader)
if exist "lockbit5_stage1.cpp" (
    echo [+] Compilando lockbit5_stage1.cpp -^> loader.exe
    g++ lockbit5_stage1.cpp -o loader.exe -luser32 2>nul
    if exist "loader.exe" (
        echo     OK! loader.exe criado
    ) else (
        echo     Falha na compilacao do stage1
    )
) else (
    echo [!] lockbit5_stage1.cpp nao encontrado
)

REM Compila stage2 (ransomware)
if exist "lockbit5_stage2.cpp" (
    echo [+] Compilando lockbit5_stage2.cpp -^> stage2.exe
    g++ lockbit5_stage2.cpp -o stage2.exe -ladvapi32 -luser32 2>nul
    if exist "stage2.exe" (
        echo     OK! stage2.exe criado
    ) else (
        echo     Falha na compilacao do stage2
    )
) else (
    echo [!] lockbit5_stage2.cpp nao encontrado
)

REM Compila decrypt tool
if exist "decrypt_tool.cpp" (
    echo [+] Compilando decrypt_tool.cpp -^> decrypt.exe
    g++ decrypt_tool.cpp -o decrypt.exe 2>nul
    if exist "decrypt.exe" (
        echo     OK! decrypt.exe criado
    ) else (
        echo     Falha na compilacao do decrypt
    )
) else (
    echo [!] decrypt_tool.cpp nao encontrado
)

echo.
echo [6/6] Configurando ambiente...
echo.

REM Cria um arquivo de execucao rapida
echo @echo off > executar_demo.bat
echo echo ======================================== >> executar_demo.bat
echo echo   EXECUTANDO DEMO DO LOCKBIT 5.0 >> executar_demo.bat
echo echo ======================================== >> executar_demo.bat
echo echo. >> executar_demo.bat
echo echo [*] Modo DEBUG ativado >> executar_demo.bat
echo echo [*] Pressione qualquer tecla para iniciar... >> executar_demo.bat
echo pause ^>nul >> executar_demo.bat
echo stage2.exe -d -k >> executar_demo.bat
echo pause >> executar_demo.bat
echo [+] executar_demo.bat criado!

echo.
echo ============================================================
echo    INSTALACAO CONCLUIDA!
echo ============================================================
echo.
echo ARQUIVOS GERADOS:
dir *.exe 2>nul
echo.
echo ============================================================
echo    PROXIMOS PASSOS:
echo ============================================================
echo.
echo 1. Execute: preparar_vitima.bat     (para criar arquivos de teste)
echo 2. Execute: executar_demo.bat       (para rodar o ransomware)
echo 3. Execute: restaurar_vitima.bat    (para limpar e resetar)
echo.
echo ============================================================
echo    IMPORTANTE:
echo ============================================================
echo - Execute em AMBIENTE ISOLADO (VM ou PC sem dados reais)
echo - Nao compartilhe os arquivos .exe gerados
echo - Use apenas para fins academicos
echo.
pause