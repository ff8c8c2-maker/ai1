-- Check if TeacherId column is nullable
USE StudentManagementDB;
GO

-- Check column nullability
SELECT 
    c.name AS ColumnName,
    t.name AS DataType,
    c.max_length AS MaxLength,
    c.is_nullable AS IsNullable,
    CASE 
        WHEN c.is_nullable = 1 THEN '✅ NULL'
        ELSE '❌ NOT NULL'
    END AS NullabilityStatus
FROM sys.columns c
INNER JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('Classes')
    AND c.name = 'TeacherId';
GO

-- Check foreign key constraint
SELECT 
    fk.name AS ConstraintName,
    OBJECT_NAME(fk.parent_object_id) AS TableName,
    COL_NAME(fk.parent_object_id, fkc.parent_column_id) AS ColumnName,
    OBJECT_NAME(fk.referenced_object_id) AS ReferencedTable,
    delete_referential_action_desc AS OnDelete
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc 
    ON fk.object_id = fkc.constraint_object_id
WHERE OBJECT_NAME(fk.parent_object_id) = 'Classes'
    AND COL_NAME(fk.parent_object_id, fkc.parent_column_id) = 'TeacherId';
GO

-- Test insert with NULL TeacherId
BEGIN TRY
    INSERT INTO Classes (ClassId, ClassName, DepartmentId, TeacherId)
    VALUES ('TEST_NULL', 'Test Null Teacher', 'DEPT001', NULL);
    
    PRINT '✅ Insert with NULL TeacherId succeeded';
    
    -- Clean up
    DELETE FROM Classes WHERE ClassId = 'TEST_NULL';
END TRY
BEGIN CATCH
    PRINT '❌ Insert with NULL TeacherId failed';
    PRINT 'Error: ' + ERROR_MESSAGE();
END CATCH
GO
