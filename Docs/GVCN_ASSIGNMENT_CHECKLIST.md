# ✅ GVCN Assignment Checklist

## Quick Reference for Assigning Homeroom Teacher (GVCN)

---

### 📋 Scenario: New Department Without Teachers

**Problem:** Cannot add class because no teachers in department yet.

**Solution:** Create class first (TeacherId = NULL) → Add teacher → Assign GVCN later

---

## 🚀 3-Step Process

### ☑️ Step 1: Create Class Without GVCN
```
Page: Quản Lý Lớp Học
Action: Click "Thêm Lớp Học"
Fill:
  - Mã Lớp: 006
  - Tên Lớp: Lớp Khoa 1111
  - Khoa: 1111
  - GVCN: [Leave Empty] ← OK!
Click: "Thêm lớp học"
Result: ✅ Class created with TeacherId = NULL
```

### ☑️ Step 2: Add Teacher to Department
```
Page: Quản Lý Giáo Viên
Action: Click "Thêm Giáo Viên"
Fill:
  - Mã GV: gv_new
  - Họ tên: Nguyễn Văn X
  - Khoa: 1111 ← IMPORTANT: Same department!
  - [Other fields...]
Click: "Thêm giáo viên"
Result: ✅ Teacher added to department 1111
```

### ☑️ Step 3: Assign GVCN to Class
```
Page: Quản Lý Lớp Học
Action: Find class "006", click "✏️ Sửa"
Select: GVCN = "Nguyễn Văn X (gv_new)" ← Now available!
Click: "Cập nhật"
Result: ✅ Class now has GVCN
```

---

## 🎯 Key Points

| Feature | Status | Description |
|---------|--------|-------------|
| **TeacherId Nullable** | ✅ | Can create class without GVCN |
| **Add Teacher Anytime** | ✅ | No dependency on class existence |
| **Edit Class to Assign** | ✅ | Update GVCN via Edit form |
| **Auto Filter by Dept** | ✅ | Only shows teachers from same department |
| **Validation** | ✅ | Cannot assign teacher from different department |

---

## ⚠️ Important Notes

1. **Teacher must belong to same department as class**
   - Frontend: Dropdown auto-filters by department
   - Backend: API validates department match

2. **No need to reload page**
   - Component loads all teachers on init
   - If teacher list not updated: Refresh page (F5)

3. **Warning messages**
   - No teachers: "⚠️ Khoa này chưa có giáo viên..."
   - Has teachers: "✅ Có X giáo viên..."

---

## 🧪 Quick Test

```sql
-- Verify TeacherId is nullable
SELECT c.name, c.is_nullable 
FROM sys.columns c
WHERE c.object_id = OBJECT_ID('Classes') AND c.name = 'TeacherId';
-- Expected: is_nullable = 1

-- Check class without GVCN
SELECT * FROM Classes WHERE ClassId = '006';
-- Expected: TeacherId = NULL (initially)

-- Check after assigning GVCN
SELECT c.*, t.FullName 
FROM Classes c 
LEFT JOIN Teachers t ON c.TeacherId = t.TeacherId
WHERE c.ClassId = '006';
-- Expected: TeacherId = 'gv_new', FullName = 'Nguyễn Văn X'
```

---

## 📁 Related Files

### Backend
- `Models/Class.cs` - TeacherId is nullable
- `Controllers/API/ClassesController.cs` - Validation logic
- `Controllers/API/TeachersController.cs` - Teacher CRUD

### Frontend
- `components/classes/classes.component.ts` - Filter logic
- `components/classes/classes.component.html` - UI with warnings
- `components/teachers/teachers.component.ts` - Add teacher
- `services/classes.service.ts` - API calls with null conversion

### Database
- `Database/MAKE_TEACHERID_NULLABLE.sql` - Migration script
- `Database/TEST_GVCN_WORKFLOW.sql` - Test script

### Documentation
- `Docs/GVCN_WORKFLOW_GUIDE.md` - Full guide
- `Docs/GVCN_ASSIGNMENT_CHECKLIST.md` - This file

---

## ✅ Status: Production Ready

- [x] Database migration completed
- [x] Backend validation implemented
- [x] Frontend UI updated with warnings
- [x] Test scripts created
- [x] Documentation completed
- [x] Tested and verified

---

**Last Updated:** 2025-11-04  
**Version:** 1.0
