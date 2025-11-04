-- ============================================
-- Script: Make TeacherId Nullable in Classes Table
-- Purpose: Allow classes without assigned homeroom teacher (GVCN)
-- Date: 2025-11-03
-- ============================================

USE StudentManagementDB;
GO

PRINT '========================================';
PRINT 'Starting TeacherId Nullable Migration';
PRINT '========================================';
PRINT '';

-- Step 1: Check current constraint
PRINT 'Step 1: Checking current foreign key constraint...';
SELECT 
    fk.name AS ConstraintName,
    OBJECT_NAME(fk.parent_object_id) AS TableName,
    COL_NAME(fk.parent_object_id, fkc.parent_column_id) AS ColumnName,
    OBJECT_NAME(fk.referenced_object_id) AS ReferencedTable
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc 
    ON fk.object_id = fkc.constraint_object_id
WHERE OBJECT_NAME(fk.parent_object_id) = 'Classes'
    AND COL_NAME(fk.parent_object_id, fkc.parent_column_id) = 'TeacherId';
GO

-- Step 2: Drop existing foreign key constraint
PRINT '';
PRINT 'Step 2: Dropping FK_Classes_Teachers constraint...';
IF EXISTS (
    SELECT 1 FROM sys.foreign_keys 
    WHERE name = 'FK_Classes_Teachers' 
    AND parent_object_id = OBJECT_ID('Classes')
)
BEGIN
    ALTER TABLE Classes DROP CONSTRAINT FK_Classes_Teachers;
    PRINT '✅ Constraint dropped successfully';
END
ELSE
BEGIN
    PRINT '⚠️ Constraint FK_Classes_Teachers not found';
END
GO

-- Step 3: Alter column to allow NULL
PRINT '';
PRINT 'Step 3: Altering TeacherId column to allow NULL...';
ALTER TABLE Classes
ALTER COLUMN TeacherId NVARCHAR(10) NULL;
PRINT '✅ Column altered to allow NULL';
GO

-- Step 4: Re-create foreign key constraint (with NULL allowed)
PRINT '';
PRINT 'Step 4: Re-creating FK_Classes_Teachers constraint...';
ALTER TABLE Classes
ADD CONSTRAINT FK_Classes_Teachers
FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId)
ON UPDATE CASCADE
ON DELETE SET NULL;  -- ✅ When teacher deleted, set TeacherId to NULL instead of blocking
PRINT '✅ Constraint re-created with ON DELETE SET NULL';
GO

-- Step 5: Verify changes
PRINT '';
PRINT 'Step 5: Verifying changes...';
SELECT 
    c.name AS ColumnName,
    t.name AS DataType,
    c.max_length AS MaxLength,
    c.is_nullable AS IsNullable
FROM sys.columns c
INNER JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('Classes')
    AND c.name = 'TeacherId';
GO

-- Step 6: Check if any classes currently have NULL TeacherId
PRINT '';
PRINT 'Step 6: Checking classes without GVCN...';
SELECT 
    ClassId,
    ClassName,
    DepartmentId,
    TeacherId
FROM Classes
WHERE TeacherId IS NULL OR TeacherId = '';

DECLARE @NullTeacherCount INT;
SELECT @NullTeacherCount = COUNT(*) 
FROM Classes 
WHERE TeacherId IS NULL OR TeacherId = '';

PRINT 'Classes without GVCN: ' + CAST(@NullTeacherCount AS NVARCHAR(10));
GO

-- Step 7: Summary
PRINT '';
PRINT '========================================';
PRINT 'Migration Completed Successfully!';
PRINT '========================================';
PRINT '';
PRINT 'Summary:';
PRINT '- TeacherId column is now NULLABLE';
PRINT '- FK constraint updated with ON DELETE SET NULL';
PRINT '- Classes can be created without GVCN';
PRINT '- GVCN can be assigned later';
PRINT '';
PRINT 'Next Steps:';
PRINT '1. Test adding class without teacher';
PRINT '2. Test assigning teacher to existing class';
PRINT '3. Update backend validation (done in C#)';
PRINT '4. Update frontend validation (done in TypeScript)';
GO
