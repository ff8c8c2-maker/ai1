# Run Database Migration Script
# Purpose: Make TeacherId nullable in Classes table
# Date: 2025-11-03

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "GVCN Optional Migration Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$ServerInstance = ".\SQLEXPRESS"  # Change if needed
$Database = "StudentManagementDB"
$ScriptPath = ".\Database\MAKE_TEACHERID_NULLABLE.sql"

Write-Host "Configuration:" -ForegroundColor Yellow
Write-Host "  Server: $ServerInstance" -ForegroundColor White
Write-Host "  Database: $Database" -ForegroundColor White
Write-Host "  Script: $ScriptPath" -ForegroundColor White
Write-Host ""

# Check if script exists
if (-Not (Test-Path $ScriptPath)) {
    Write-Host "❌ ERROR: Script file not found!" -ForegroundColor Red
    Write-Host "   Expected: $ScriptPath" -ForegroundColor Red
    exit 1
}

# Confirm before proceeding
Write-Host "⚠️  WARNING: This will modify the database schema!" -ForegroundColor Yellow
Write-Host "   - TeacherId column will be changed to NULLABLE" -ForegroundColor Yellow
Write-Host "   - Foreign key constraint will be recreated" -ForegroundColor Yellow
Write-Host ""
$confirm = Read-Host "Do you want to proceed? (yes/no)"

if ($confirm -ne "yes") {
    Write-Host "❌ Migration cancelled by user." -ForegroundColor Red
    exit 0
}

Write-Host ""
Write-Host "🔄 Running migration script..." -ForegroundColor Cyan

try {
    # Check if sqlcmd is available
    $sqlcmdPath = Get-Command sqlcmd -ErrorAction SilentlyContinue
    
    if ($sqlcmdPath) {
        Write-Host "   Using sqlcmd..." -ForegroundColor Gray
        
        # Run with sqlcmd
        $output = & sqlcmd -S $ServerInstance -d $Database -i $ScriptPath -b 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Migration completed successfully!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Output:" -ForegroundColor Cyan
            Write-Host $output -ForegroundColor White
        } else {
            Write-Host "❌ Migration failed!" -ForegroundColor Red
            Write-Host $output -ForegroundColor Red
            exit 1
        }
    } else {
        Write-Host "   sqlcmd not found. Using Invoke-Sqlcmd..." -ForegroundColor Gray
        
        # Try using SQL Server PowerShell module
        if (-Not (Get-Module -ListAvailable -Name SqlServer)) {
            Write-Host "⚠️  SqlServer PowerShell module not installed." -ForegroundColor Yellow
            Write-Host "   Installing now..." -ForegroundColor Yellow
            Install-Module -Name SqlServer -Scope CurrentUser -Force -AllowClobber
        }
        
        Import-Module SqlServer
        
        # Run script
        Invoke-Sqlcmd -ServerInstance $ServerInstance -Database $Database -InputFile $ScriptPath -Verbose
        
        Write-Host "✅ Migration completed successfully!" -ForegroundColor Green
    }
    
    # Verify changes
    Write-Host ""
    Write-Host "🔍 Verifying changes..." -ForegroundColor Cyan
    
    $verifyQuery = @"
SELECT 
    c.name AS ColumnName,
    t.name AS DataType,
    c.max_length AS MaxLength,
    CASE WHEN c.is_nullable = 1 THEN 'YES' ELSE 'NO' END AS IsNullable
FROM sys.columns c
INNER JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('Classes')
    AND c.name = 'TeacherId';
"@
    
    if ($sqlcmdPath) {
        $result = & sqlcmd -S $ServerInstance -d $Database -Q $verifyQuery -h -1
    } else {
        $result = Invoke-Sqlcmd -ServerInstance $ServerInstance -Database $Database -Query $verifyQuery
    }
    
    Write-Host $result -ForegroundColor White
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Migration Process Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next Steps:" -ForegroundColor Yellow
    Write-Host "1. Build backend: dotnet build" -ForegroundColor White
    Write-Host "2. Build frontend: cd ClientApp && npm run build" -ForegroundColor White
    Write-Host "3. Test the application" -ForegroundColor White
    Write-Host "4. See GVCN_OPTIONAL_QUICKSTART.md for test scenarios" -ForegroundColor White
    Write-Host ""
    
} catch {
    Write-Host "❌ ERROR: Migration failed!" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
