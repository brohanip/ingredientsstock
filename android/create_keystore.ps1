# Script untuk membuat keystore dan key.properties
# Password: StockBahan2024!

$keystorePath = "app\upload-keystore.jks"
$keyPropertiesPath = "key.properties"
$password = "StockBahan2024!"
$alias = "upload"

Write-Host "Membuat keystore..." -ForegroundColor Green

# Buat keystore dengan password yang sudah ditentukan
$keytoolArgs = @(
    "-genkey",
    "-v",
    "-keystore", $keystorePath,
    "-keyalg", "RSA",
    "-keysize", "2048",
    "-validity", "10000",
    "-alias", $alias,
    "-storepass", $password,
    "-keypass", $password,
    "-dname", "CN=Stock Bahan, OU=Development, O=Stock Bahan App, L=Jakarta, ST=Jakarta, C=ID"
)

& keytool $keytoolArgs

if ($LASTEXITCODE -eq 0) {
    Write-Host "Keystore berhasil dibuat!" -ForegroundColor Green
    
    # Buat file key.properties
    $propertiesContent = @"
storePassword=$password
keyPassword=$password
keyAlias=$alias
storeFile=$keystorePath
"@
    
    $propertiesContent | Out-File -FilePath $keyPropertiesPath -Encoding UTF8 -NoNewline
    
    Write-Host "File key.properties berhasil dibuat!" -ForegroundColor Green
    Write-Host ""
    Write-Host "PASSWORD KEYSTORE: $password" -ForegroundColor Yellow
    Write-Host "Simpan password ini dengan baik!" -ForegroundColor Yellow
} else {
    Write-Host "Error membuat keystore!" -ForegroundColor Red
}

