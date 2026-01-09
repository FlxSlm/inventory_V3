# setup-database.ps1
# Simpan di: C:\xampp\htdocs\InventoryProject\

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  INVENTORY PROJECT DATABASE SETUP    " -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan

# 1. Check if XAMPP MySQL is running
Write-Host "`n[1] Checking MySQL Service..." -ForegroundColor Yellow
try {
    $mysqlProcess = Get-Process -Name "mysqld" -ErrorAction SilentlyContinue
    if ($mysqlProcess) {
        Write-Host "   ✅ MySQL is running (PID: $($mysqlProcess.Id))" -ForegroundColor Green
    } else {
        Write-Host "   ❌ MySQL is NOT running" -ForegroundColor Red
        Write-Host "   Please start MySQL from XAMPP Control Panel" -ForegroundColor Yellow
        pause
        exit 1
    }
} catch {
    Write-Host "   ⚠️ Could not check MySQL status" -ForegroundColor Red
}

# 2. Create database
Write-Host "`n[2] Creating database 'inventory_project'..." -ForegroundColor Yellow
try {
    # Using mysql command to create database
    & "C:\xampp\mysql\bin\mysql.exe" -u root -e "CREATE DATABASE IF NOT EXISTS inventory_project CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
    Write-Host "   ✅ Database created successfully" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Failed to create database: $_" -ForegroundColor Red
}

# 3. Verify database exists
Write-Host "`n[3] Verifying database..." -ForegroundColor Yellow
try {
    $result = & "C:\xampp\mysql\bin\mysql.exe" -u root -e "SHOW DATABASES LIKE 'inventory_project';" -N
    if ($result -match "inventory_project") {
        Write-Host "   ✅ Database verified: $result" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Database not found" -ForegroundColor Red
    }
} catch {
    Write-Host "   ❌ Verification failed: $_" -ForegroundColor Red
}

# 4. Create backup folder
Write-Host "`n[4] Setting up backup folder..." -ForegroundColor Yellow
$backupPath = "C:\xampp\htdocs\InventoryProject\database_backup"
if (-not (Test-Path $backupPath)) {
    New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
    Write-Host "   ✅ Created: $backupPath" -ForegroundColor Green
} else {
    Write-Host "   ✅ Backup folder already exists" -ForegroundColor Green
}

# 5. Test Laravel connection
Write-Host "`n[5] Testing Laravel database connection..." -ForegroundColor Yellow
try {
    Push-Location "C:\xampp\htdocs\InventoryProject\laravel_backend"
    
    # Clear cache first
    & "C:\xampp\php\php.exe" artisan config:clear 2>&1 | Out-Null
    & "C:\xampp\php\php.exe" artisan cache:clear 2>&1 | Out-Null
    
    # Test connection
    $dbTest = & "C:\xampp\php\php.exe" artisan db:show 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Laravel connected to database" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Laravel connection failed" -ForegroundColor Red
        Write-Host "   Error: $dbTest" -ForegroundColor Red
    }
    
    Pop-Location
} catch {
    Write-Host "   ❌ Test failed: $_" -ForegroundColor Red
}

# 6. Summary
Write-Host "`n" + "="*50 -ForegroundColor Cyan
Write-Host "DATABASE SETUP SUMMARY" -ForegroundColor Cyan
Write-Host "="*50 -ForegroundColor Cyan

Write-Host "`n📊 Database Location:" -ForegroundColor Yellow
Write-Host "   MySQL Server: C:\xampp\mysql\data\inventory_project\" -ForegroundColor Gray

Write-Host "`n📁 Project Structure:" -ForegroundColor Yellow
Write-Host "   Laravel Backend: C:\xampp\htdocs\InventoryProject\laravel_backend\" -ForegroundColor Gray
Write-Host "   Database Backups: C:\xampp\htdocs\InventoryProject\database_backup\" -ForegroundColor Gray
Write-Host "   This Script: C:\xampp\htdocs\InventoryProject\setup-database.ps1" -ForegroundColor Gray

Write-Host "`n🚀 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Install Laravel Sanctum: composer require laravel/sanctum" -ForegroundColor White
Write-Host "   2. Run migrations: php artisan migrate" -ForegroundColor White
Write-Host "   3. Start server: php artisan serve --port=8000" -ForegroundColor White

Write-Host "`n" + "="*50 -ForegroundColor Cyan
pause