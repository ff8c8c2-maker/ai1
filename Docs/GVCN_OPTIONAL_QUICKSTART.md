# Quick Start - GVCN Optional Feature

## 🚀 Cách Chạy Migration

### **Bước 1: Backup Database (QUAN TRỌNG!)**
```sql
-- Tạo backup trước khi migration
BACKUP DATABASE StudentManagementDB 
TO DISK = 'C:\Backup\StudentManagementDB_before_nullable_teacherid.bak'
WITH FORMAT, INIT, NAME = 'Before GVCN Optional Migration';
GO
```

### **Bước 2: Chạy Migration Script**
```powershell
# Mở Azure Data Studio hoặc SQL Server Management Studio
# File → Open → Database/MAKE_TEACHERID_NULLABLE.sql
# Nhấn Execute (F5)
```

**Hoặc dùng sqlcmd:**
```powershell
sqlcmd -S .\SQLEXPRESS -d StudentManagementDB -i "Database\MAKE_TEACHERID_NULLABLE.sql"
```

### **Bước 3: Verify Migration**
```sql
-- Kiểm tra column đã nullable chưa
SELECT 
    c.name AS ColumnName,
    t.name AS DataType,
    c.is_nullable AS IsNullable
FROM sys.columns c
INNER JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('Classes')
    AND c.name = 'TeacherId';

-- Expected: IsNullable = 1
```

### **Bước 4: Build & Run Backend**
```powershell
cd C:\Users\TDG\source\repos\StudentManagementSystem\StudentManagementSystem
dotnet build
dotnet run
```

### **Bước 5: Build & Run Frontend**
```powershell
cd ClientApp
npm install  # Nếu cần
npm start
```

### **Bước 6: Test**
1. Mở browser → http://localhost:4200
2. Login as Admin
3. Quản Lý Lớp Học → Thêm Lớp Học
4. Chọn khoa (không quan tâm có GV hay không)
5. Để trống GVCN
6. Click "Thêm mới"
7. ✅ Thành công!

---

## 🧪 Test Scenarios

### **Test 1: Thêm lớp KHÔNG có GVCN**
```
1. Click "Thêm Lớp Học"
2. Mã Lớp: TEST01
3. Tên Lớp: Test Class No Teacher
4. Khoa: Chọn bất kỳ
5. GVCN: Để trống (hoặc chọn "-- Chọn giáo viên (hoặc để trống) --")
6. Click "Thêm mới"
7. ✅ Expected: Thành công, lớp hiển thị với GVCN = (trống)
```

### **Test 2: Thêm lớp CÓ GVCN**
```
1. Click "Thêm Lớp Học"
2. Mã Lớp: TEST02
3. Tên Lớp: Test Class With Teacher
4. Khoa: Chọn khoa có GV (VD: CNTT)
5. GVCN: Chọn 1 giáo viên
6. Click "Thêm mới"
7. ✅ Expected: Thành công, lớp hiển thị với tên GVCN
```

### **Test 3: Sửa lớp - GÁN GVCN**
```
1. Click Edit trên lớp TEST01 (không có GVCN)
2. Chọn GVCN từ dropdown
3. Click "Cập nhật"
4. ✅ Expected: Thành công, GVCN được gán
```

### **Test 4: Sửa lớp - BỎ GVCN**
```
1. Click Edit trên lớp TEST02 (có GVCN)
2. Chọn "-- Chọn giáo viên (hoặc để trống) --" (option rỗng)
3. Click "Cập nhật"
4. ✅ Expected: Thành công, GVCN bị bỏ
```

### **Test 5: GVCN sai khoa**
```
1. Click "Thêm Lớp Học"
2. Khoa: CNTT (DEPT001)
3. GVCN: Chọn giáo viên thuộc Khoa Kinh Tế (DEPT002)
4. Click "Thêm mới"
5. ❌ Expected: Lỗi "Giáo viên không thuộc khoa đã chọn"
```

---

## 📊 Kiểm Tra Database

### **Query 1: Lớp không có GVCN**
```sql
SELECT 
    ClassId,
    ClassName,
    DepartmentId,
    TeacherId
FROM Classes
WHERE TeacherId IS NULL;
```

### **Query 2: Lớp có GVCN**
```sql
SELECT 
    c.ClassId,
    c.ClassName,
    c.DepartmentId,
    c.TeacherId,
    t.FullName AS TeacherName
FROM Classes c
INNER JOIN Teachers t ON c.TeacherId = t.TeacherId;
```

### **Query 3: Giáo viên và số lớp làm GVCN**
```sql
SELECT 
    t.TeacherId,
    t.FullName,
    t.DepartmentId,
    COUNT(c.ClassId) AS ClassCount
FROM Teachers t
LEFT JOIN Classes c ON t.TeacherId = c.TeacherId
GROUP BY t.TeacherId, t.FullName, t.DepartmentId
ORDER BY ClassCount DESC;
```

---

## 🔄 Rollback (Nếu Cần)

Nếu có vấn đề, rollback bằng script sau:

```sql
-- ROLLBACK_TEACHERID_REQUIRED.sql
USE StudentManagementDB;
GO

-- Step 1: Set default value for NULL records
UPDATE Classes
SET TeacherId = 'GV001'  -- Hoặc giáo viên default nào đó
WHERE TeacherId IS NULL;

-- Step 2: Drop FK
ALTER TABLE Classes DROP CONSTRAINT FK_Classes_Teachers;

-- Step 3: Make column NOT NULL
ALTER TABLE Classes ALTER COLUMN TeacherId NVARCHAR(10) NOT NULL;

-- Step 4: Re-create FK
ALTER TABLE Classes
ADD CONSTRAINT FK_Classes_Teachers
FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId)
ON UPDATE CASCADE;
GO
```

---

## ⚠️ Common Issues

### **Issue 1: "Cannot insert NULL"**
**Cause:** Migration chưa chạy  
**Fix:** Chạy `MAKE_TEACHERID_NULLABLE.sql`

### **Issue 2: Frontend vẫn báo lỗi "GVCN là bắt buộc"**
**Cause:** Frontend chưa rebuild  
**Fix:**
```powershell
cd ClientApp
npm run build
```

### **Issue 3: Backend validation vẫn reject NULL**
**Cause:** Backend chưa rebuild  
**Fix:**
```powershell
dotnet clean
dotnet build
```

### **Issue 4: Database FK constraint conflict**
**Cause:** Có lớp với TeacherId không tồn tại  
**Fix:**
```sql
-- Tìm lớp có TeacherId invalid
SELECT c.* 
FROM Classes c
LEFT JOIN Teachers t ON c.TeacherId = t.TeacherId
WHERE c.TeacherId IS NOT NULL 
  AND t.TeacherId IS NULL;

-- Set NULL cho các lớp này
UPDATE Classes
SET TeacherId = NULL
WHERE TeacherId NOT IN (SELECT TeacherId FROM Teachers);
```

---

## 📝 Checklist

Trước khi deploy production:

- [ ] Backup database
- [ ] Chạy migration script
- [ ] Verify column nullable
- [ ] Test thêm lớp không có GVCN
- [ ] Test thêm lớp có GVCN
- [ ] Test sửa lớp gán GVCN
- [ ] Test sửa lớp bỏ GVCN
- [ ] Test validation GVCN sai khoa
- [ ] Test xóa GV đang làm GVCN
- [ ] Test report/dashboard (lọc lớp không GVCN)
- [ ] Update documentation
- [ ] Thông báo users về thay đổi

---

## 📞 Support

Nếu gặp vấn đề:
1. Check terminal logs (backend + frontend)
2. Check browser console (F12)
3. Check database với queries ở trên
4. Tham khảo `GVCN_OPTIONAL_IMPLEMENTATION.md`

---

**Ready to go!** 🚀
