@echo off
echo Membuat keystore...
echo.

REM Password keystore
set PASSWORD=StockBahan2024!
set ALIAS=upload
set KEYSTORE=app\upload-keystore.jks

REM Buat keystore
keytool -genkey -v -keystore %KEYSTORE% -keyalg RSA -keysize 2048 -validity 10000 -alias %ALIAS% -storepass %PASSWORD% -keypass %PASSWORD% -dname "CN=Stock Bahan, OU=Development, O=Stock Bahan App, L=Jakarta, ST=Jakarta, C=ID"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo Keystore berhasil dibuat!
    echo.
    
    REM Buat file key.properties
    (
        echo storePassword=%PASSWORD%
        echo keyPassword=%PASSWORD%
        echo keyAlias=%ALIAS%
        echo storeFile=%KEYSTORE%
    ) > key.properties
    
    echo File key.properties berhasil dibuat!
    echo.
    echo ========================================
    echo PASSWORD KEYSTORE: %PASSWORD%
    echo ========================================
    echo Simpan password ini dengan baik!
    echo.
) else (
    echo.
    echo Error membuat keystore!
    echo.
)

pause

