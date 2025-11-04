# Database - Data Integrity Rules

## 🔒 Quy Tắc Toàn Vẹn Dữ Liệu

Tài liệu này mô tả các **constraint** và **quy tắc nghiệp vụ** quan trọng trong database.

---

## 📋 Mối Quan Hệ Ràng Buộc (Foreign Keys)

### **1. Teachers → Departments**
```sql
CONSTRAINT FK_Teachers_Departments 
FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId)
```

**Quy tắc:**
- ✅ Giáo viên **phải thuộc** 1 khoa
- ❌ Không thể thêm giáo viên với `DepartmentId` không tồn tại
- ⚠️ Không thể xóa khoa nếu còn giáo viên

---

### **2. Classes → Departments**
```sql
CONSTRAINT FK_Classes_Departments 
FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId)
```

**Quy tắc:**
- ✅ Lớp học **phải thuộc** 1 khoa
- ❌ Không thể thêm lớp với `DepartmentId` không tồn tại
- ⚠️ Không thể xóa khoa nếu còn lớp học

---

### **3. Classes → Teachers** ⚠️ **QUAN TRỌNG**
```sql
CONSTRAINT FK_Classes_Teachers 
FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId)
```

**Quy tắc:**
- ✅ Lớp học **phải có** 1 GVCN (giáo viên chủ nhiệm)
- ❌ Không thể thêm lớp với `TeacherId` không tồn tại
- ⚠️ Không thể xóa giáo viên nếu còn làm GVCN
- 🔥 **GVCN phải thuộc cùng khoa với lớp học** (business rule)

---

### **4. Students → Classes**
```sql
CONSTRAINT FK_Students_Classes 
FOREIGN KEY (ClassId) REFERENCES Classes(ClassId)
```

**Quy tắc:**
- ✅ Sinh viên **phải thuộc** 1 lớp
- ❌ Không thể thêm sinh viên với `ClassId` không tồn tại
- ⚠️ Không thể xóa lớp nếu còn sinh viên

---

### **5. Courses → Departments**
```sql
CONSTRAINT FK_Courses_Departments 
FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId)
```

**Quy tắc:**
- ✅ Môn học **phải thuộc** 1 khoa
- ❌ Không thể thêm môn học với `DepartmentId` không tồn tại

---

### **6. Courses → Teachers**
```sql
CONSTRAINT FK_Courses_Teachers 
FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId)
```

**Quy tắc:**
- ✅ Môn học **phải có** 1 giáo viên giảng dạy
- ❌ Không thể thêm môn học với `TeacherId` không tồn tại
- ⚠️ Không thể xóa giáo viên nếu còn dạy môn học

---

### **7. Grades → Students + Courses** (Composite Key)
```sql
CONSTRAINT FK_Grades_Students 
FOREIGN KEY (StudentId) REFERENCES Students(StudentId)

CONSTRAINT FK_Grades_Courses 
FOREIGN KEY (CourseId) REFERENCES Courses(CourseId)
```

**Quy tắc:**
- ✅ Điểm **phải có** cả sinh viên và môn học
- ❌ Không thể thêm điểm với `StudentId` hoặc `CourseId` không tồn tại
- ⚠️ Không thể xóa sinh viên/môn học nếu còn điểm

---

## 🚨 Các Trường Hợp Lỗi Thường Gặp

### **Lỗi 1: Thêm lớp cho khoa không có giáo viên**

**Tình huống:**
```sql
-- Khoa Kinh Tế chưa có giáo viên nào
INSERT INTO Classes (ClassId, ClassName, DepartmentId, TeacherId)
VALUES ('CL001', 'Kinh tế K65', 'DEPT003', 'GV001'); -- GV001 thuộc DEPT001 (CNTT)
```

**Lỗi:**
- ❌ GVCN không thuộc khoa của lớp → Vi phạm business rule
- Frontend đã block: Validation ở `validateForm()`
- Backend cần thêm validation

**Giải pháp:**
1. Thêm giáo viên vào Khoa Kinh Tế trước
2. Sau đó mới thêm lớp với GVCN thuộc Khoa Kinh Tế

---

### **Lỗi 2: Xóa giáo viên đang làm GVCN**

**Tình huống:**
```sql
DELETE FROM Teachers WHERE TeacherId = 'GV001';
-- GV001 đang làm GVCN của lớp CL001
```

**Lỗi:**
```
The DELETE statement conflicted with the REFERENCE constraint "FK_Classes_Teachers".
```

**Giải pháp:**
1. Xóa hoặc chuyển GVCN cho các lớp của GV001
2. Sau đó mới xóa giáo viên

---

### **Lỗi 3: Xóa khoa còn giáo viên/lớp**

**Tình huống:**
```sql
DELETE FROM Departments WHERE DepartmentId = 'DEPT001';
-- DEPT001 còn 10 giáo viên và 5 lớp
```

**Lỗi:**
```
The DELETE statement conflicted with the REFERENCE constraint "FK_Teachers_Departments".
```

**Giải pháp:**
1. Chuyển tất cả giáo viên sang khoa khác
2. Chuyển tất cả lớp sang khoa khác (hoặc xóa lớp)
3. Sau đó mới xóa khoa

---

## ✅ Quy Trình Thêm Dữ Liệu Đúng

### **Thêm Lớp Học Mới:**
```
1. Đảm bảo Khoa đã tồn tại
   ↓
2. Đảm bảo Khoa đã có ít nhất 1 Giáo Viên
   ↓
3. Chọn Giáo Viên thuộc Khoa đó làm GVCN
   ↓
4. Thêm Lớp Học
```

### **Xóa Giáo Viên:**
```
1. Kiểm tra GV có đang làm GVCN không?
   ↓
2. Nếu có → Chuyển GVCN cho các lớp sang GV khác
   ↓
3. Kiểm tra GV có đang dạy môn học nào không?
   ↓
4. Nếu có → Chuyển môn học sang GV khác
   ↓
5. Xóa Giáo Viên
```

### **Xóa Khoa:**
```
1. Kiểm tra Khoa có giáo viên không?
   ↓
2. Nếu có → Chuyển GV sang khoa khác hoặc xóa GV
   ↓
3. Kiểm tra Khoa có lớp học không?
   ↓
4. Nếu có → Chuyển lớp sang khoa khác hoặc xóa lớp
   ↓
5. Kiểm tra Khoa có môn học không?
   ↓
6. Nếu có → Chuyển môn học sang khoa khác hoặc xóa môn học
   ↓
7. Xóa Khoa
```

---

## 🔍 Query Kiểm Tra Dữ Liệu

### **Kiểm tra khoa nào chưa có giáo viên:**
```sql
SELECT d.DepartmentId, d.DepartmentName, COUNT(t.TeacherId) AS TeacherCount
FROM Departments d
LEFT JOIN Teachers t ON d.DepartmentId = t.DepartmentId
GROUP BY d.DepartmentId, d.DepartmentName
HAVING COUNT(t.TeacherId) = 0;
```

### **Kiểm tra lớp nào có GVCN không thuộc khoa:**
```sql
SELECT c.ClassId, c.ClassName, c.DepartmentId AS ClassDept, 
       t.TeacherId, t.FullName, t.DepartmentId AS TeacherDept
FROM Classes c
INNER JOIN Teachers t ON c.TeacherId = t.TeacherId
WHERE c.DepartmentId <> t.DepartmentId;
-- Kết quả phải rỗng (0 rows) nếu dữ liệu đúng
```

### **Kiểm tra giáo viên nào đang làm GVCN:**
```sql
SELECT t.TeacherId, t.FullName, COUNT(c.ClassId) AS ClassCount
FROM Teachers t
LEFT JOIN Classes c ON t.TeacherId = c.TeacherId
GROUP BY t.TeacherId, t.FullName
HAVING COUNT(c.ClassId) > 0;
```

### **Kiểm tra khoa nào có nhiều lớp nhất:**
```sql
SELECT d.DepartmentId, d.DepartmentName, COUNT(c.ClassId) AS ClassCount
FROM Departments d
LEFT JOIN Classes c ON d.DepartmentId = c.DepartmentId
GROUP BY d.DepartmentId, d.DepartmentName
ORDER BY ClassCount DESC;
```

---

## 🛡️ Backend Validation Cần Thêm

### **ClassesController.cs - Create/Update:**
```csharp
// ✅ Kiểm tra GVCN thuộc khoa của lớp
var teacher = await _context.Teachers.FindAsync(classData.TeacherId);
if (teacher == null)
{
    return BadRequest("Giáo viên không tồn tại");
}

if (teacher.DepartmentId != classData.DepartmentId)
{
    return BadRequest("Giáo viên chủ nhiệm phải thuộc cùng khoa với lớp học");
}
```

### **TeachersController.cs - Delete:**
```csharp
// ✅ Kiểm tra giáo viên có đang làm GVCN không
var classCount = await _context.Classes.CountAsync(c => c.TeacherId == teacherId);
if (classCount > 0)
{
    return BadRequest($"Không thể xóa giáo viên đang làm GVCN của {classCount} lớp học");
}

// ✅ Kiểm tra giáo viên có đang dạy môn học không
var courseCount = await _context.Courses.CountAsync(c => c.TeacherId == teacherId);
if (courseCount > 0)
{
    return BadRequest($"Không thể xóa giáo viên đang giảng dạy {courseCount} môn học");
}
```

### **DepartmentsController.cs - Delete:**
```csharp
// ✅ Kiểm tra khoa có giáo viên không
var teacherCount = await _context.Teachers.CountAsync(t => t.DepartmentId == deptId);
if (teacherCount > 0)
{
    return BadRequest($"Không thể xóa khoa còn {teacherCount} giáo viên");
}

// ✅ Kiểm tra khoa có lớp không
var classCount = await _context.Classes.CountAsync(c => c.DepartmentId == deptId);
if (classCount > 0)
{
    return BadRequest($"Không thể xóa khoa còn {classCount} lớp học");
}

// ✅ Kiểm tra khoa có môn học không
var courseCount = await _context.Courses.CountAsync(c => c.DepartmentId == deptId);
if (courseCount > 0)
{
    return BadRequest($"Không thể xóa khoa còn {courseCount} môn học");
}
```

---

## 📊 Tóm Tắt Ràng Buộc

| Entity | Required Fields | Foreign Keys | Deletable? |
|--------|----------------|--------------|------------|
| **Departments** | DepartmentId, DepartmentName | - | ❌ Nếu còn Teachers/Classes/Courses |
| **Teachers** | TeacherId, FullName, DepartmentId | DepartmentId → Departments | ❌ Nếu còn Classes/Courses |
| **Classes** | ClassId, ClassName, DepartmentId, TeacherId | DepartmentId → Departments<br>TeacherId → Teachers | ❌ Nếu còn Students |
| **Students** | StudentId, FullName, ClassId | ClassId → Classes | ❌ Nếu còn Grades |
| **Courses** | CourseId, CourseName, DepartmentId, TeacherId | DepartmentId → Departments<br>TeacherId → Teachers | ❌ Nếu còn Grades |
| **Grades** | StudentId, CourseId, Score | StudentId → Students<br>CourseId → Courses | ✅ Luôn xóa được |

---

## ⚠️ Business Rules (Không có trong DB Constraints)

### **Rule 1: GVCN phải thuộc cùng khoa với lớp**
- Database **không enforce** rule này qua constraint
- Phải validate ở **frontend** (TypeScript)
- Phải validate ở **backend** (C#)

### **Rule 2: Môn học phải do giáo viên thuộc cùng khoa giảng dạy**
- Tương tự Rule 1
- Cần validate cả 2 tầng frontend/backend

### **Rule 3: Sinh viên chỉ được học môn học của khoa/lớp mình**
- Hiện tại chưa enforce
- Có thể thêm validation sau

---

**Last Updated:** 2025-11-03  
**Author:** AI Assistant  
**Related Docs:** `CLASSES_DEPARTMENT_TEACHER_LOGIC.md`, `FULL_DATABASE_SETUP.sql`
