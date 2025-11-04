# ⚠️ QUAN TRỌNG: PHẢI CHẠY MIGRATION!

## 🐛 Vấn Đề Hiện Tại

**Lỗi:** `500 Internal Server Error` khi thêm lớp không có GVCN

**Root Cause:** Database chưa được update - `TeacherId` vẫn là `NOT NULL`

---

## ✅ GIẢI PHÁP: Chạy Migration Script

### **Cách 1: PowerShell (RECOMMENDED)**

```powershell
# Mở PowerShell tại thư mục project
cd C:\Users\TDG\source\repos\StudentManagementSystem\StudentManagementSystem

# Chạy migration
sqlcmd -S .\SQLEXPRESS -d StudentManagementDB -i "Database\MAKE_TEACHERID_NULLABLE.sql"
```

### **Cách 2: Azure Data Studio hoặc SSMS**

1. Mở **Azure Data Studio** hoặc **SQL Server Management Studio**
2. Connect to `.\SQLEXPRESS`
3. File → Open → `Database\MAKE_TEACHERID_NULLABLE.sql`
4. Nhấn **Execute** (F5)

### **Cách 3: VS Code SQL Extension**

1. Mở file `Database\MAKE_TEACHERID_NULLABLE.sql`
2. Right click → **Execute Query**
3. Chọn connection `.\SQLEXPRESS`

---

## 🔍 Verify Migration Thành Công

Sau khi chạy migration, kiểm tra:

```sql
-- Check TeacherId is nullable
SELECT 
    c.name AS ColumnName,
    c.is_nullable AS IsNullable
FROM sys.columns c
WHERE c.object_id = OBJECT_ID('Classes')
    AND c.name = 'TeacherId';

-- Expected: IsNullable = 1 (TRUE)
```

---

## 🧪 Test Sau Migration

```sql
-- Test insert with NULL TeacherId
INSERT INTO Classes (ClassId, ClassName, DepartmentId, TeacherId)
VALUES ('TEST_NULL', 'Test Null Teacher', 'DEPT001', NULL);

-- Check result
SELECT * FROM Classes WHERE ClassId = 'TEST_NULL';

-- Clean up
DELETE FROM Classes WHERE ClassId = 'TEST_NULL';
```

**Expected:** ✅ Insert thành công, không có lỗi

---

## 🚀 Sau Khi Chạy Migration

### **Bước 1: Khởi động lại backend**

```powershell
# Stop dotnet (Ctrl+C)
# Chạy lại
dotnet run
```

### **Bước 2: Refresh frontend**

```powershell
# Browser: Ctrl + Shift + R (hard refresh)
```

### **Bước 3: Test lại**

1. Quản Lý Lớp Học → Thêm Lớp Học
2. Chọn khoa không có GV
3. Để trống GVCN
4. Submit

**Expected:** ✅ **"Thêm lớp học thành công"**

---

## ⚠️ Nếu Không Chạy Migration

```
❌ Database: TeacherId NOT NULL
❌ Backend: Gửi NULL value
❌ SQL Server: Constraint violation
❌ Result: 500 Internal Server Error
```

---

## ✅ Sau Khi Chạy Migration

```
✅ Database: TeacherId NULL
✅ Backend: Gửi NULL value
✅ SQL Server: Accept NULL
✅ Result: 201 Created - Success!
```

---

**🎯 MIGRATION LÀ BẮT BUỘC! Không có migration = không work!** 🚀
