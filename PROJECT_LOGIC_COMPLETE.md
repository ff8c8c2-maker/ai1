# 🎓 Student Management System - Complete Project Logic & Architecture

**Version:** 2.0  
**Last Updated:** 2025-11-04  
**Tech Stack:** ASP.NET Core 8 + Angular 17 + SQL Server

---

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Core Business Logic](#core-business-logic)
3. [Domain Models & Relationships](#domain-models--relationships)
4. [Authentication & Authorization](#authentication--authorization)
5. [GVCN (Homeroom Teacher) Logic](#gvcn-homeroom-teacher-logic)
6. [Key Workflows](#key-workflows)
7. [Database Design](#database-design)
8. [Backend Architecture](#backend-architecture)
9. [Frontend Architecture](#frontend-architecture)
10. [Business Rules & Constraints](#business-rules--constraints)
11. [User Scenarios](#user-scenarios)

---

## 1. Project Overview

### Purpose
Hệ thống quản lý sinh viên toàn diện cho trường đại học, bao gồm:
- Quản lý sinh viên, giáo viên, lớp học, khoa, môn học
- Quản lý điểm số và xếp loại
- Quản lý điểm danh
- Phân quyền theo vai trò (Admin, Teacher, Student)
- Dashboard thống kê

### Core Entities
```
University (Trường)
├── Departments (Khoa)
│   ├── Teachers (Giáo viên)
│   ├── Classes (Lớp học)
│   └── Courses (Môn học)
├── Students (Sinh viên)
├── Grades (Điểm số)
└── Attendance (Điểm danh)
```

---

## 2. Core Business Logic

### 2.1 Entity Lifecycle

#### **Khoa (Department)**
```
CREATE:
  - Tạo khoa với thông tin cơ bản (ID, Code, Name)
  - KHÔNG yêu cầu phải có giáo viên
  - KHÔNG yêu cầu phải có lớp học

READ:
  - Hiển thị danh sách khoa
  - Hiển thị số lượng giáo viên, lớp học, sinh viên thuộc khoa

UPDATE:
  - Chỉnh sửa thông tin khoa

DELETE:
  - Chỉ xóa được nếu không có:
    ✗ Giáo viên thuộc khoa
    ✗ Lớp học thuộc khoa
    ✗ Môn học thuộc khoa
```

#### **Giáo Viên (Teacher)**
```
CREATE:
  - Bắt buộc thuộc một khoa (DepartmentId NOT NULL)
  - Tạo tài khoản User với Role = "Teacher"
  - Có thể tạo giáo viên trước khi có lớp

READ:
  - Admin: Xem tất cả giáo viên
  - Teacher: Chỉ xem được chính mình

UPDATE:
  - Admin: Sửa thông tin bất kỳ giáo viên
  - Teacher: Chỉ sửa thông tin cá nhân (phone, address)
  - KHÔNG cho phép đổi khoa nếu đang là GVCN

DELETE:
  - Chỉ xóa được nếu:
    ✓ Không là GVCN của lớp nào
    ✓ Không dạy môn học nào
```

#### **Lớp Học (Class)**
```
CREATE:
  - Bắt buộc thuộc một khoa (DepartmentId NOT NULL)
  - GVCN là OPTIONAL (TeacherId NULL) ← KEY FEATURE
  - Có thể tạo lớp trước khi có sinh viên
  - Có thể tạo lớp trước khi có GVCN

READ:
  - Admin: Xem tất cả lớp học
  - Teacher: Chỉ xem lớp mình là GVCN hoặc dạy

UPDATE:
  - Admin: Sửa bất kỳ lớp nào
  - Teacher: Chỉ sửa lớp mình là GVCN
  - Có thể gắn/thay đổi/xóa GVCN bất kỳ lúc nào

DELETE:
  - Chỉ xóa được nếu không có sinh viên
```

#### **Sinh Viên (Student)**
```
CREATE:
  - Bắt buộc thuộc một lớp (ClassId NOT NULL)
  - Tạo tài khoản User với Role = "Student"
  - Lớp phải tồn tại trước

READ:
  - Admin: Xem tất cả sinh viên
  - Teacher: Xem sinh viên trong lớp mình dạy/chủ nhiệm
  - Student: Chỉ xem thông tin bản thân

UPDATE:
  - Admin: Sửa bất kỳ sinh viên nào
  - Teacher: Sửa sinh viên trong lớp mình quản lý
  - Student: Chỉ sửa thông tin cá nhân (phone, address)

DELETE:
  - Chỉ xóa được nếu không có điểm số nào
```

#### **Môn Học (Course)**
```
CREATE:
  - Bắt buộc thuộc một khoa (DepartmentId NOT NULL)
  - Bắt buộc có giáo viên phụ trách (TeacherId NOT NULL)
  - Credits: 1-10 tín chỉ

READ:
  - Admin: Xem tất cả môn học
  - Teacher: Xem môn học mình dạy

UPDATE:
  - Admin: Sửa bất kỳ môn học nào
  - KHÔNG cho phép thay đổi nếu đã có sinh viên đăng ký

DELETE:
  - Chỉ xóa được nếu không có điểm số nào
```

#### **Điểm Số (Grade)**
```
CREATE:
  - Bắt buộc có StudentId, CourseId
  - Score: 0-10 (decimal)
  - Auto-calculate Classification

READ:
  - Admin: Xem tất cả điểm
  - Teacher: Xem điểm môn mình dạy
  - Student: Chỉ xem điểm của bản thân

UPDATE:
  - Admin: Sửa bất kỳ điểm nào
  - Teacher: Chỉ sửa điểm môn mình dạy

DELETE:
  - Admin: Có thể xóa
  - Teacher: Có thể xóa điểm môn mình dạy
```

---

## 3. Domain Models & Relationships

### 3.1 Entity Relationship Diagram

```
┌─────────────────┐
│   Departments   │
│  (Khoa)         │
│─────────────────│
│ PK DepartmentId │
│    DepartmentCod│
│    DepartmentNam│
└─────────────────┘
        │
        │ 1:N
        ├───────────────────────┐
        │                       │
        ▼                       ▼
┌─────────────────┐     ┌─────────────────┐
│    Teachers     │     │     Classes     │
│  (Giáo viên)    │     │   (Lớp học)     │
│─────────────────│     │─────────────────│
│ PK TeacherId    │     │ PK ClassId      │
│ FK DepartmentId │◄────│ FK DepartmentId │
│    FullName     │ 0:1 │ FK TeacherId    │ ← NULL allowed!
│    Gender       │     │    ClassName    │
│    ...          │     └─────────────────┘
└─────────────────┘             │
        │                       │ 1:N
        │ 1:N                   ▼
        │               ┌─────────────────┐
        │               │    Students     │
        │               │  (Sinh viên)    │
        │               │─────────────────│
        │               │ PK StudentId    │
        │               │ FK ClassId      │
        │               │    FullName     │
        │               │    ...          │
        │               └─────────────────┘
        │                       │
        ▼                       │
┌─────────────────┐             │
│     Courses     │             │
│   (Môn học)     │             │
│─────────────────│             │
│ PK CourseId     │             │
│ FK DepartmentId │             │
│ FK TeacherId    │             │
│    CourseName   │             │
│    Credits      │             │
└─────────────────┘             │
        │                       │
        │ N:M                   │
        └───────────┬───────────┘
                    ▼
            ┌─────────────────┐
            │     Grades      │
            │   (Điểm số)     │
            │─────────────────│
            │ PK StudentId    │
            │ PK CourseId     │
            │    Score        │
            │    Classificatio│
            └─────────────────┘
```

### 3.2 Key Relationships

| Parent | Child | Type | Constraint | On Delete |
|--------|-------|------|-----------|-----------|
| Department | Teacher | 1:N | REQUIRED | RESTRICT |
| Department | Class | 1:N | REQUIRED | RESTRICT |
| Department | Course | 1:N | REQUIRED | RESTRICT |
| Teacher | Class (GVCN) | 1:N | **OPTIONAL** | SET NULL |
| Teacher | Course | 1:N | REQUIRED | RESTRICT |
| Class | Student | 1:N | REQUIRED | RESTRICT |
| Student | Grade | 1:N | REQUIRED | CASCADE |
| Course | Grade | 1:N | REQUIRED | CASCADE |

---

## 4. Authentication & Authorization

### 4.1 User Model

```csharp
public class User
{
    public string Username { get; set; }      // Unique
    public string PasswordHash { get; set; }  // Hashed
    public string Role { get; set; }          // "Admin", "Teacher", "Student"
    public string? Email { get; set; }        // Optional
}
```

### 4.2 Authentication Flow

```
User Login
    ↓
POST /api/auth/login
    ↓
Validate credentials
    ↓
Get Role from Users table
    ↓
Match with entity table (Teachers/Students)
    ↓
Create Session
    - UserId
    - UserRole
    - EntityId (TeacherId/StudentId)
    ↓
Return JWT Token + Session
```

### 4.3 Role Permissions Matrix

| Feature | Admin | Teacher | Student |
|---------|-------|---------|---------|
| **Students** |
| View All | ✅ | ❌ (Only own classes) | ❌ (Self only) |
| Create | ✅ | ❌ | ❌ |
| Update | ✅ | ✅ (Own classes) | ❌ (Limited fields) |
| Delete | ✅ | ❌ | ❌ |
| **Teachers** |
| View All | ✅ | ❌ (Self only) | ❌ |
| Create | ✅ | ❌ | ❌ |
| Update | ✅ | ❌ (Self, limited) | ❌ |
| Delete | ✅ | ❌ | ❌ |
| **Classes** |
| View All | ✅ | ❌ (Own classes) | ❌ |
| Create | ✅ | ❌ | ❌ |
| Update | ✅ | ✅ (Own classes) | ❌ |
| Delete | ✅ | ❌ | ❌ |
| **Courses** |
| View All | ✅ | ✅ (Own courses) | ❌ |
| Create | ✅ | ❌ | ❌ |
| Update | ✅ | ❌ | ❌ |
| Delete | ✅ | ❌ | ❌ |
| **Grades** |
| View All | ✅ | ❌ (Own courses) | ❌ (Self only) |
| Create | ✅ | ✅ (Own courses) | ❌ |
| Update | ✅ | ✅ (Own courses) | ❌ |
| Delete | ✅ | ✅ (Own courses) | ❌ |
| **Departments** |
| View All | ✅ | ✅ | ✅ |
| Create | ✅ | ❌ | ❌ |
| Update | ✅ | ❌ | ❌ |
| Delete | ✅ | ❌ | ❌ |
| **Dashboard** |
| Statistics | ✅ (All) | ✅ (Own data) | ✅ (Self) |
| **Reports** |
| Export Excel/PDF | ✅ | ✅ (Limited) | ❌ |

---

## 5. GVCN (Homeroom Teacher) Logic

### 5.1 Core Concept

**GVCN = Giáo Viên Chủ Nhiệm (Homeroom Teacher)**

- Mỗi lớp học **CÓ THỂ** có một GVCN
- GVCN **KHÔNG BẮT BUỘC** khi tạo lớp
- GVCN phải **CÙNG KHOA** với lớp học

### 5.2 Why GVCN is Optional?

#### Problem (Before):
```
Scenario: Tạo khoa mới "Khoa AI"

❌ Deadlock:
    - Không thể tạo lớp vì chưa có GVCN
    - Không thể thêm GVCN vì chưa có lớp
    - Stuck! 🔒
```

#### Solution (After):
```
✅ Flexible Workflow:
    1. Tạo khoa "Khoa AI"
    2. Tạo lớp "AI-K21A" (TeacherId = NULL)
    3. Tuyển giáo viên "Nguyễn Văn X" vào khoa AI
    4. Gắn "Nguyễn Văn X" làm GVCN cho lớp "AI-K21A"
```

### 5.3 GVCN Workflow Logic

```
┌─────────────────────────────────────┐
│ Bước 1: Tạo Khoa Mới                │
│ ─────────────────────────            │
│ Input:                              │
│   - DepartmentId: "AI"              │
│   - DepartmentName: "Khoa AI"       │
│                                     │
│ Output:                             │
│   ✅ Department created             │
│   ⚠️ TeacherCount = 0              │
└─────────────────────────────────────┘
                ↓
┌─────────────────────────────────────┐
│ Bước 2: Tạo Lớp (Không có GVCN)     │
│ ─────────────────────────────────   │
│ Input:                              │
│   - ClassId: "AI-K21A"              │
│   - ClassName: "Lớp AI K21"         │
│   - DepartmentId: "AI"              │
│   - TeacherId: NULL ← OPTIONAL!     │
│                                     │
│ Backend Validation:                 │
│   if (TeacherId != NULL) {          │
│     // Validate teacher exists      │
│     // Validate same department     │
│   } else {                          │
│     // Allow NULL                   │
│   }                                 │
│                                     │
│ Output:                             │
│   ✅ Class created with NULL GVCN  │
└─────────────────────────────────────┘
                ↓
┌─────────────────────────────────────┐
│ Bước 3: Thêm Giáo Viên              │
│ ─────────────────────────────────── │
│ Input:                              │
│   - TeacherId: "GV_AI_01"           │
│   - FullName: "Nguyễn Văn X"        │
│   - DepartmentId: "AI" ← MUST MATCH│
│                                     │
│ Backend Validation:                 │
│   - Department must exist           │
│   - TeacherId unique                │
│                                     │
│ Output:                             │
│   ✅ Teacher added to Dept "AI"    │
└─────────────────────────────────────┘
                ↓
┌─────────────────────────────────────┐
│ Bước 4: Gắn GVCN cho Lớp            │
│ ─────────────────────────────────── │
│ Action: Edit Class "AI-K21A"        │
│                                     │
│ Frontend:                           │
│   - Load class data                 │
│   - Filter teachers by DepartmentId │
│   - Dropdown shows: "Nguyễn Văn X"  │
│                                     │
│ Input:                              │
│   - TeacherId: "GV_AI_01"           │
│                                     │
│ Backend Validation:                 │
│   if (TeacherId != NULL) {          │
│     var teacher = GetTeacher();     │
│     if (teacher.DepartmentId !=     │
│         class.DepartmentId) {       │
│       return BadRequest();          │
│     }                               │
│   }                                 │
│                                     │
│ Output:                             │
│   ✅ Class updated                 │
│   ✅ GVCN assigned                 │
└─────────────────────────────────────┘
```

### 5.4 Database Schema

```sql
-- Before Migration
CREATE TABLE Classes (
    ClassId NVARCHAR(10) PRIMARY KEY,
    ClassName NVARCHAR(100) NOT NULL,
    DepartmentId NVARCHAR(10) NOT NULL,
    TeacherId NVARCHAR(10) NOT NULL,  -- ❌ NOT NULL
    FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId)
);

-- After Migration
ALTER TABLE Classes 
ALTER COLUMN TeacherId NVARCHAR(10) NULL;  -- ✅ NULLABLE

ALTER TABLE Classes 
ADD CONSTRAINT FK_Classes_Teachers
FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId)
ON DELETE SET NULL;  -- ✅ Safe deletion
```

### 5.5 Backend Validation Logic

```csharp
// Controllers/API/ClassesController.cs

[HttpPost]
public async Task<IActionResult> CreateClass([FromBody] Class classEntity)
{
    // 1. Validate Department exists
    var department = await _context.Departments
        .FirstOrDefaultAsync(d => d.DepartmentId == classEntity.DepartmentId);
    if (department == null)
        return BadRequest(new { message = "Khoa không tồn tại" });
    
    // 2. TeacherId is OPTIONAL
    if (!string.IsNullOrEmpty(classEntity.TeacherId))
    {
        // Only validate if TeacherId is provided
        var teacher = await _context.Teachers
            .FirstOrDefaultAsync(t => t.TeacherId == classEntity.TeacherId);
        
        if (teacher == null)
            return BadRequest(new { message = "Giáo viên không tồn tại" });
        
        // 3. MUST be same department
        if (teacher.DepartmentId != classEntity.DepartmentId)
            return BadRequest(new { 
                message = "Giáo viên chủ nhiệm phải thuộc cùng khoa với lớp học" 
            });
    }
    
    // 4. Create class (TeacherId can be NULL)
    _context.Classes.Add(classEntity);
    await _context.SaveChangesAsync();
    
    return Ok(new { message = "Thêm lớp học thành công" });
}

[HttpPut("{id}")]
public async Task<IActionResult> UpdateClass(string id, [FromBody] Class classEntity)
{
    var existingClass = await _context.Classes.FindAsync(id);
    if (existingClass == null)
        return NotFound();
    
    // Same validation as Create
    if (!string.IsNullOrEmpty(classEntity.TeacherId))
    {
        var teacher = await _context.Teachers
            .FirstOrDefaultAsync(t => t.TeacherId == classEntity.TeacherId);
        
        if (teacher == null)
            return BadRequest(new { message = "Giáo viên không tồn tại" });
        
        if (teacher.DepartmentId != classEntity.DepartmentId)
            return BadRequest(new { 
                message = "Giáo viên chủ nhiệm phải thuộc cùng khoa" 
            });
    }
    
    // Update (can set to NULL or valid TeacherId)
    existingClass.ClassName = classEntity.ClassName;
    existingClass.DepartmentId = classEntity.DepartmentId;
    existingClass.TeacherId = classEntity.TeacherId;  // Can be NULL
    
    await _context.SaveChangesAsync();
    
    return Ok(new { message = "Cập nhật lớp học thành công" });
}
```

### 5.6 Frontend Logic

```typescript
// components/classes/classes.component.ts

export class ClassesComponent {
  teachers: Teacher[] = [];
  filteredTeachers: Teacher[] = [];
  currentClass: Class = this.getEmptyClass();
  
  ngOnInit(): void {
    this.loadTeachers();  // Load ALL teachers
    this.loadDepartments();
    this.loadClasses();
  }
  
  loadTeachers(): void {
    // Load tất cả giáo viên (sẽ filter sau)
    this.teachersService.getTeachers(1, 100).subscribe({
      next: (response) => {
        this.teachers = response.items;
      }
    });
  }
  
  onDepartmentChange(): void {
    if (this.isModalOpen) {
      // Reset GVCN when department changes
      this.currentClass.teacherId = '';
      
      // Filter teachers by selected department
      if (this.currentClass.departmentId) {
        this.filteredTeachers = this.teachers.filter(
          t => t.departmentId === this.currentClass.departmentId
        );
        
        // Warning if no teachers available
        if (this.filteredTeachers.length === 0) {
          console.warn(
            `⚠️ Khoa ${this.currentClass.departmentId} chưa có giáo viên nào`
          );
        }
      } else {
        this.filteredTeachers = [];
      }
    }
  }
  
  validateForm(): boolean {
    // ... other validations ...
    
    // Teacher validation - NOT REQUIRED
    if (this.currentClass.teacherId && this.currentClass.teacherId !== '') {
      const selectedTeacher = this.teachers.find(
        t => t.teacherId === this.currentClass.teacherId
      );
      
      if (selectedTeacher && 
          selectedTeacher.departmentId !== this.currentClass.departmentId) {
        this.validationErrors.teacherId = 
          'Giáo viên không thuộc khoa đã chọn';
        return false;
      }
    }
    // ✅ No error if teacherId is empty/null
    
    return true;
  }
}
```

```typescript
// services/classes.service.ts

createClass(classData: Class): Observable<any> {
  // Convert empty string to null for nullable field
  const payload = {
    ClassId: classData.classId,
    ClassName: classData.className,
    DepartmentId: classData.departmentId,
    // ✅ Key: Convert empty string to null
    TeacherId: classData.teacherId && classData.teacherId.trim() !== '' 
      ? classData.teacherId 
      : null
  };
  
  return this.http.post(`${this.apiUrl}`, payload);
}
```

### 5.7 UI States

```html
<!-- Dropdown GVCN -->
<select [(ngModel)]="currentClass.teacherId" 
        [disabled]="!currentClass.departmentId">
  <option value="">-- Chọn giáo viên (hoặc để trống) --</option>
  <option *ngFor="let teacher of filteredTeachers" 
          [value]="teacher.teacherId">
    {{ teacher.fullName }} ({{ teacher.teacherId }})
  </option>
</select>

<!-- Dynamic Messages -->
<small *ngIf="!currentClass.departmentId">
  💡 Vui lòng chọn khoa trước
</small>

<small *ngIf="currentClass.departmentId && filteredTeachers.length === 0">
  ⚠️ Khoa này chưa có giáo viên. 
     Bạn có thể thêm lớp trước và gán GVCN sau!
</small>

<small *ngIf="currentClass.departmentId && 
              filteredTeachers.length > 0 && 
              !currentClass.teacherId">
  ✅ Có {{ filteredTeachers.length }} giáo viên. 
     Bạn có thể chọn ngay hoặc gán sau.
</small>
```

---

## 6. Key Workflows

### 6.1 Student Registration Workflow

```
Admin/Teacher Action
    ↓
Navigate to Students Page
    ↓
Click "Thêm Sinh Viên"
    ↓
Fill Form:
  - StudentId (unique)
  - FullName
  - DateOfBirth
  - Gender
  - ClassId (select from dropdown)
  - Username (unique)
  - Password
    ↓
Frontend Validation:
  - All required fields filled
  - ClassId must be selected
  - Username unique (backend check)
    ↓
POST /api/students
    ↓
Backend Validation:
  - Class exists
  - Username unique
  - StudentId unique
    ↓
Create Transaction:
  1. Create User record (Role = "Student")
  2. Create Student record
    ↓
Commit or Rollback
    ↓
Return Success/Error
    ↓
Frontend:
  - Show success message
  - Reload students list
  - Close modal
```

### 6.2 Grade Assignment Workflow

```
Teacher Login
    ↓
Navigate to Grades Page
    ↓
Filter by Course (own courses only)
    ↓
Click "Nhập điểm"
    ↓
Select:
  - Course (from own courses)
  - Student (from course enrollment)
    ↓
Enter Score (0-10, decimal)
    ↓
Frontend Validation:
  - Score between 0-10
  - Student enrolled in course
    ↓
POST /api/grades
    ↓
Backend Validation:
  - Teacher teaches this course
  - Student enrolled in course
  - Score valid range
    ↓
Auto-Calculate Classification:
  - >= 9.0: "Xuất sắc"
  - >= 8.0: "Giỏi"
  - >= 7.0: "Khá"
  - >= 5.0: "Trung bình"
  - >= 4.0: "Yếu"
  - <  4.0: "Kém"
    ↓
Save Grade
    ↓
Return Success
    ↓
Frontend:
  - Show success message
  - Reload grades list
  - Update statistics
```

### 6.3 Class Management Workflow (with GVCN)

```
Admin Action
    ↓
Navigate to Classes Page
    ↓
[Scenario A: Department has teachers]
    ↓
Click "Thêm Lớp Học"
    ↓
Fill Form:
  - ClassId
  - ClassName
  - DepartmentId (select)
      ↓
  Load teachers by department
      ↓
  - TeacherId (OPTIONAL, select from filtered list)
    ↓
Submit
    ↓
Backend: Create with TeacherId or NULL
    ↓
Success!

[Scenario B: Department NO teachers]
    ↓
Click "Thêm Lớp Học"
    ↓
Select DepartmentId
    ↓
Frontend: filteredTeachers = [] (empty)
UI shows: "⚠️ Khoa chưa có giáo viên"
    ↓
Leave TeacherId empty
    ↓
Submit
    ↓
Backend: Create with TeacherId = NULL
    ↓
Success! (Class without GVCN)
    ↓
Later: Add teacher to department
    ↓
Edit Class → Select GVCN
    ↓
Update Class with TeacherId
    ↓
Success! (Class now has GVCN)
```

---

## 7. Database Design

### 7.1 Core Tables

```sql
-- Users Table (Authentication)
CREATE TABLE Users (
    Username NVARCHAR(50) PRIMARY KEY,
    PasswordHash NVARCHAR(255) NOT NULL,
    Role NVARCHAR(20) NOT NULL,  -- "Admin", "Teacher", "Student"
    Email NVARCHAR(100) NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Departments Table
CREATE TABLE Departments (
    DepartmentId NVARCHAR(10) PRIMARY KEY,
    DepartmentCode NVARCHAR(20) NOT NULL UNIQUE,
    DepartmentName NVARCHAR(100) NOT NULL
);

-- Teachers Table
CREATE TABLE Teachers (
    TeacherId NVARCHAR(10) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE,
    Gender BIT,  -- 1 = Male, 0 = Female
    Phone NVARCHAR(15),
    Address NVARCHAR(255),
    Username NVARCHAR(50) NOT NULL UNIQUE,
    Password NVARCHAR(255) NOT NULL,
    DepartmentId NVARCHAR(10) NOT NULL,
    FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId),
    FOREIGN KEY (Username) REFERENCES Users(Username)
);

-- Classes Table
CREATE TABLE Classes (
    ClassId NVARCHAR(10) PRIMARY KEY,
    ClassName NVARCHAR(100) NOT NULL,
    DepartmentId NVARCHAR(10) NOT NULL,
    TeacherId NVARCHAR(10) NULL,  -- ✅ NULLABLE (GVCN optional)
    FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId),
    FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId) 
        ON DELETE SET NULL  -- ✅ Safe deletion
);

-- Students Table
CREATE TABLE Students (
    StudentId NVARCHAR(10) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE,
    Gender BIT,
    Phone NVARCHAR(15),
    Address NVARCHAR(255),
    Username NVARCHAR(50) NOT NULL UNIQUE,
    Password NVARCHAR(255) NOT NULL,
    ClassId NVARCHAR(10) NOT NULL,
    Email NVARCHAR(100) NULL,
    FOREIGN KEY (ClassId) REFERENCES Classes(ClassId),
    FOREIGN KEY (Username) REFERENCES Users(Username)
);

-- Courses Table
CREATE TABLE Courses (
    CourseId NVARCHAR(10) PRIMARY KEY,
    CourseName NVARCHAR(100) NOT NULL,
    Credits INT NOT NULL CHECK (Credits BETWEEN 1 AND 10),
    DepartmentId NVARCHAR(10) NOT NULL,
    TeacherId NVARCHAR(10) NOT NULL,  -- Course must have teacher
    FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId),
    FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId)
);

-- Grades Table
CREATE TABLE Grades (
    StudentId NVARCHAR(10),
    CourseId NVARCHAR(10),
    Score DECIMAL(4,2) CHECK (Score BETWEEN 0 AND 10),
    Classification NVARCHAR(50),  -- Auto-calculated
    PRIMARY KEY (StudentId, CourseId),
    FOREIGN KEY (StudentId) REFERENCES Students(StudentId) 
        ON DELETE CASCADE,
    FOREIGN KEY (CourseId) REFERENCES Courses(CourseId) 
        ON DELETE CASCADE
);

-- Attendance Sessions Table
CREATE TABLE AttendanceSessions (
    SessionId INT PRIMARY KEY IDENTITY(1,1),
    CourseId NVARCHAR(10) NOT NULL,
    SessionDate DATE NOT NULL,
    SessionNumber INT NOT NULL,
    CreatedBy NVARCHAR(50) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (CourseId) REFERENCES Courses(CourseId),
    FOREIGN KEY (CreatedBy) REFERENCES Users(Username)
);

-- Attendance Records Table
CREATE TABLE AttendanceRecords (
    RecordId INT PRIMARY KEY IDENTITY(1,1),
    SessionId INT NOT NULL,
    StudentId NVARCHAR(10) NOT NULL,
    Status NVARCHAR(20) NOT NULL,  -- "Present", "Absent", "Late"
    Note NVARCHAR(255),
    FOREIGN KEY (SessionId) REFERENCES AttendanceSessions(SessionId) 
        ON DELETE CASCADE,
    FOREIGN KEY (StudentId) REFERENCES Students(StudentId)
);
```

### 7.2 Indexes

```sql
-- Performance indexes
CREATE INDEX IX_Teachers_DepartmentId ON Teachers(DepartmentId);
CREATE INDEX IX_Classes_DepartmentId ON Classes(DepartmentId);
CREATE INDEX IX_Classes_TeacherId ON Classes(TeacherId);
CREATE INDEX IX_Students_ClassId ON Students(ClassId);
CREATE INDEX IX_Courses_DepartmentId ON Courses(DepartmentId);
CREATE INDEX IX_Courses_TeacherId ON Courses(TeacherId);
CREATE INDEX IX_Grades_StudentId ON Grades(StudentId);
CREATE INDEX IX_Grades_CourseId ON Grades(CourseId);
CREATE INDEX IX_AttendanceRecords_SessionId ON AttendanceRecords(SessionId);
CREATE INDEX IX_AttendanceRecords_StudentId ON AttendanceRecords(StudentId);
```

---

## 8. Backend Architecture

### 8.1 Project Structure

```
StudentManagementSystem/
├── Controllers/
│   ├── AccountController.cs        # Login/Logout
│   ├── HomeController.cs           # MVC views
│   └── API/
│       ├── AuthController.cs       # JWT auth
│       ├── StudentsController.cs   # Student CRUD
│       ├── TeachersController.cs   # Teacher CRUD
│       ├── ClassesController.cs    # Class CRUD
│       ├── CoursesController.cs    # Course CRUD
│       ├── GradesController.cs     # Grade CRUD
│       ├── DepartmentsController.cs# Department CRUD
│       ├── DashboardController.cs  # Statistics
│       └── AttendanceController.cs # Attendance
├── Models/
│   ├── User.cs
│   ├── Department.cs
│   ├── Teacher.cs
│   ├── Class.cs
│   ├── Student.cs
│   ├── Course.cs
│   ├── Grade.cs
│   ├── AttendanceSession.cs
│   ├── AttendanceRecord.cs
│   └── PaginatedList.cs            # Pagination helper
├── Services/
│   ├── AuthService.cs              # Authentication logic
│   ├── JwtService.cs               # JWT token handling
│   ├── ExportService.cs            # Excel/PDF export
│   └── StatisticsService.cs        # Dashboard stats
├── Data/
│   └── ApplicationDbContext.cs     # EF Core context
├── Filters/
│   └── AuthorizeRoleAttribute.cs   # Custom authorization
└── Views/                          # Razor views (MVC)
```

### 8.2 Controller Pattern

```csharp
[Route("api/[controller]")]
[ApiController]
[AuthorizeRole("Admin", "Teacher")]  // Custom attribute
public class StudentsController : ControllerBase
{
    private readonly ApplicationDbContext _context;
    private readonly IExportService _exportService;
    
    public StudentsController(
        ApplicationDbContext context,
        IExportService exportService)
    {
        _context = context;
        _exportService = exportService;
    }
    
    [HttpGet]
    public async Task<IActionResult> GetStudents(
        [FromQuery] int pageNumber = 1,
        [FromQuery] int pageSize = 10,
        [FromQuery] string? searchTerm = null,
        [FromQuery] string? classId = null)
    {
        // Get user role from session
        var userRole = HttpContext.Session.GetString("UserRole");
        var userId = HttpContext.Session.GetString("UserId");
        
        var query = _context.Students
            .Include(s => s.Class)
            .ThenInclude(c => c.Department)
            .AsQueryable();
        
        // Role-based filtering
        if (userRole == "Teacher")
        {
            // Teacher can only see students in their classes
            var teacherClasses = _context.Classes
                .Where(c => c.TeacherId == userId)
                .Select(c => c.ClassId);
            
            query = query.Where(s => teacherClasses.Contains(s.ClassId));
        }
        
        // Search and filter
        if (!string.IsNullOrWhiteSpace(searchTerm))
        {
            query = query.Where(s => 
                s.FullName.Contains(searchTerm) ||
                s.StudentId.Contains(searchTerm));
        }
        
        if (!string.IsNullOrWhiteSpace(classId))
        {
            query = query.Where(s => s.ClassId == classId);
        }
        
        // Pagination
        var totalCount = await query.CountAsync();
        var students = await query
            .OrderBy(s => s.StudentId)
            .Skip((pageNumber - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();
        
        return Ok(new
        {
            items = students,
            totalCount,
            pageNumber,
            pageSize,
            totalPages = (int)Math.Ceiling(totalCount / (double)pageSize)
        });
    }
    
    [HttpPost]
    [AuthorizeRole("Admin", "Teacher")]
    public async Task<IActionResult> CreateStudent([FromBody] Student student)
    {
        // Validation logic...
        _context.Students.Add(student);
        await _context.SaveChangesAsync();
        return Ok(new { message = "Thêm sinh viên thành công" });
    }
    
    // ... other CRUD methods
}
```

### 8.3 Custom Authorization

```csharp
// Filters/AuthorizeRoleAttribute.cs
public class AuthorizeRoleAttribute : TypeFilterAttribute
{
    public AuthorizeRoleAttribute(params string[] roles) 
        : base(typeof(AuthorizeRoleFilter))
    {
        Arguments = new object[] { roles };
    }
}

public class AuthorizeRoleFilter : IAuthorizationFilter
{
    private readonly string[] _roles;
    
    public AuthorizeRoleFilter(string[] roles)
    {
        _roles = roles;
    }
    
    public void OnAuthorization(AuthorizationFilterContext context)
    {
        var userRole = context.HttpContext.Session.GetString("UserRole");
        
        if (string.IsNullOrEmpty(userRole) || !_roles.Contains(userRole))
        {
            context.Result = new UnauthorizedResult();
        }
    }
}
```

---

## 9. Frontend Architecture

### 9.1 Project Structure

```
ClientApp/src/app/
├── components/
│   ├── layout/
│   │   ├── layout.component.ts
│   │   └── layout.component.html      # Sidebar navigation
│   ├── login/
│   │   ├── login.component.ts
│   │   └── login.component.html
│   ├── dashboard/
│   │   ├── dashboard.component.ts
│   │   └── dashboard.component.html   # Chart.js statistics
│   ├── students/
│   │   ├── students.component.ts
│   │   └── students.component.html
│   ├── teachers/
│   │   ├── teachers.component.ts
│   │   └── teachers.component.html
│   ├── classes/
│   │   ├── classes.component.ts
│   │   └── classes.component.html
│   ├── courses/
│   │   ├── courses.component.ts
│   │   └── courses.component.html
│   ├── grades/
│   │   ├── grades.component.ts
│   │   └── grades.component.html
│   ├── departments/
│   │   ├── departments.component.ts
│   │   └── departments.component.html
│   └── attendance/
│       ├── attendance.component.ts
│       └── attendance.component.html
├── services/
│   ├── auth.service.ts                # Authentication
│   ├── students.service.ts            # Student API calls
│   ├── teachers.service.ts            # Teacher API calls
│   ├── classes.service.ts             # Class API calls
│   ├── courses.service.ts             # Course API calls
│   ├── grades.service.ts              # Grade API calls
│   ├── departments.service.ts         # Department API calls
│   ├── dashboard.service.ts           # Statistics API
│   └── attendance.service.ts          # Attendance API
├── guards/
│   ├── auth.guard.ts                  # Route protection
│   └── role.guard.ts                  # Role-based access
├── interceptors/
│   └── jwt.interceptor.ts             # JWT token injection
├── models/
│   └── models.ts                      # TypeScript interfaces
├── utils/
│   └── error-handler.util.ts          # Centralized error handling
├── app.routes.ts                      # Routing configuration
└── styles.css                         # Global styles
```

### 9.2 Component Pattern

```typescript
// components/students/students.component.ts
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { StudentsService } from '../../services/students.service';
import { ClassesService } from '../../services/classes.service';
import { Student, Class } from '../../models/models';

@Component({
  selector: 'app-students',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './students.component.html'
})
export class StudentsComponent implements OnInit {
  students: Student[] = [];
  classes: Class[] = [];
  currentStudent: Student = this.getEmptyStudent();
  
  // Pagination
  currentPage: number = 1;
  pageSize: number = 10;
  totalCount: number = 0;
  totalPages: number = 0;
  
  // UI State
  isLoading: boolean = false;
  isModalOpen: boolean = false;
  isEditMode: boolean = false;
  
  // Filtering
  searchString: string = '';
  selectedClassId: string = '';
  
  constructor(
    private studentsService: StudentsService,
    private classesService: ClassesService
  ) {}
  
  ngOnInit(): void {
    this.loadStudents();
    this.loadClasses();
  }
  
  loadStudents(): void {
    this.isLoading = true;
    this.studentsService.getStudents(
      this.currentPage,
      this.pageSize,
      this.searchString,
      this.selectedClassId
    ).subscribe({
      next: (response) => {
        // Map PascalCase to camelCase
        this.students = response.items.map((s: any) => ({
          studentId: s.StudentId || s.studentId,
          fullName: s.FullName || s.fullName,
          dateOfBirth: s.DateOfBirth || s.dateOfBirth,
          // ... other mappings
        }));
        this.totalCount = response.totalCount;
        this.totalPages = response.totalPages;
        this.isLoading = false;
      },
      error: (error) => {
        console.error('Error loading students:', error);
        this.isLoading = false;
      }
    });
  }
  
  openAddModal(): void {
    this.isEditMode = false;
    this.currentStudent = this.getEmptyStudent();
    this.isModalOpen = true;
  }
  
  openEditModal(student: Student): void {
    this.isEditMode = true;
    this.currentStudent = { ...student };
    this.isModalOpen = true;
  }
  
  saveStudent(): void {
    if (!this.validateForm()) return;
    
    if (this.isEditMode) {
      this.updateStudent();
    } else {
      this.createStudent();
    }
  }
  
  private createStudent(): void {
    this.studentsService.createStudent(this.currentStudent).subscribe({
      next: () => {
        this.showSuccess('Thêm sinh viên thành công');
        this.loadStudents();
        this.closeModal();
      },
      error: (error) => {
        this.showError(error.error?.message || 'Có lỗi xảy ra');
      }
    });
  }
  
  private updateStudent(): void {
    this.studentsService.updateStudent(
      this.currentStudent.studentId,
      this.currentStudent
    ).subscribe({
      next: () => {
        this.showSuccess('Cập nhật sinh viên thành công');
        this.loadStudents();
        this.closeModal();
      },
      error: (error) => {
        this.showError(error.error?.message || 'Có lỗi xảy ra');
      }
    });
  }
  
  deleteStudent(studentId: string): void {
    if (!confirm('Bạn có chắc chắn muốn xóa sinh viên này?')) return;
    
    this.studentsService.deleteStudent(studentId).subscribe({
      next: () => {
        this.showSuccess('Xóa sinh viên thành công');
        this.loadStudents();
      },
      error: (error) => {
        this.showError(error.error?.message || 'Không thể xóa sinh viên');
      }
    });
  }
  
  validateForm(): boolean {
    // Validation logic...
    return true;
  }
  
  getEmptyStudent(): Student {
    return {
      studentId: '',
      fullName: '',
      dateOfBirth: '',
      gender: true,
      phone: '',
      address: '',
      classId: '',
      username: '',
      password: '',
      email: ''
    };
  }
}
```

### 9.3 Service Pattern

```typescript
// services/students.service.ts
import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { Student } from '../models/models';

@Injectable({
  providedIn: 'root'
})
export class StudentsService {
  private readonly apiUrl = '/api/students';
  
  constructor(private http: HttpClient) {}
  
  getStudents(
    pageNumber: number = 1,
    pageSize: number = 10,
    searchTerm?: string,
    classId?: string
  ): Observable<any> {
    let params = new HttpParams()
      .set('pageNumber', pageNumber.toString())
      .set('pageSize', pageSize.toString());
    
    if (searchTerm) params = params.set('searchTerm', searchTerm);
    if (classId) params = params.set('classId', classId);
    
    return this.http.get(this.apiUrl, { params });
  }
  
  getStudent(id: string): Observable<Student> {
    return this.http.get<Student>(`${this.apiUrl}/${id}`);
  }
  
  createStudent(student: Student): Observable<any> {
    // Map camelCase to PascalCase for backend
    const payload = {
      StudentId: student.studentId,
      FullName: student.fullName,
      DateOfBirth: student.dateOfBirth,
      Gender: student.gender,
      Phone: student.phone,
      Address: student.address,
      ClassId: student.classId,
      Username: student.username,
      Password: student.password,
      Email: student.email
    };
    
    return this.http.post(this.apiUrl, payload);
  }
  
  updateStudent(id: string, student: Student): Observable<any> {
    const payload = {
      StudentId: student.studentId,
      FullName: student.fullName,
      // ... same mapping as createStudent
    };
    
    return this.http.put(`${this.apiUrl}/${id}`, payload);
  }
  
  deleteStudent(id: string): Observable<any> {
    return this.http.delete(`${this.apiUrl}/${id}`);
  }
}
```

---

## 10. Business Rules & Constraints

### 10.1 Validation Rules

#### Student
- `StudentId`: Required, Max 10 chars, Unique
- `FullName`: Required, Max 100 chars
- `DateOfBirth`: Required, Must be <= today
- `Gender`: Required (bool)
- `ClassId`: Required, Must exist
- `Username`: Required, Unique, Max 50 chars
- `Password`: Required (only on create), Min 6 chars
- `Email`: Optional, Valid email format

#### Teacher
- `TeacherId`: Required, Max 10 chars, Unique
- `FullName`: Required, Max 100 chars
- `DepartmentId`: Required, Must exist
- `Username`: Required, Unique
- Cannot change department if assigned as GVCN

#### Class
- `ClassId`: Required, Max 10 chars, Unique
- `ClassName`: Required, Max 100 chars
- `DepartmentId`: Required, Must exist
- `TeacherId`: **Optional**, If provided:
  - Must exist
  - Must belong to same department

#### Course
- `CourseId`: Required, Max 10 chars, Unique
- `CourseName`: Required, Max 100 chars
- `Credits`: Required, 1-10
- `DepartmentId`: Required, Must exist
- `TeacherId`: Required, Must exist

#### Grade
- `StudentId`: Required, Must exist
- `CourseId`: Required, Must exist
- `Score`: Required, 0-10 (decimal)
- `Classification`: Auto-calculated based on score

### 10.2 Delete Constraints

```
Department:
  ✗ Cannot delete if has teachers
  ✗ Cannot delete if has classes
  ✗ Cannot delete if has courses

Teacher:
  ✗ Cannot delete if is GVCN of any class
  ✗ Cannot delete if teaches any course
  ✓ Can delete if not assigned anywhere

Class:
  ✗ Cannot delete if has students
  ✓ Can delete if empty

Student:
  ✗ Cannot delete if has grades
  ✓ Can delete if no grades

Course:
  ✗ Cannot delete if has grades
  ✓ Can delete if no grades assigned

Grade:
  ✓ Admin can delete
  ✓ Teacher can delete (own courses only)
```

### 10.3 Update Constraints

```
Student:
  ✗ Cannot change ClassId if has grades
  ✓ Can update personal info anytime

Teacher:
  ✗ Cannot change DepartmentId if is GVCN
  ✓ Can update personal info anytime

Class:
  ✓ Can change GVCN anytime (even to NULL)
  ✓ Can change department (with validation)

Course:
  ✗ Cannot change teacher if has grades
  ✓ Can update course info if no grades
```

---

## 11. User Scenarios

### 11.1 Admin Scenario: Setup New Department

```
1. Login as Admin
   
2. Create Department
   - Navigate to "Quản lý khoa"
   - Click "Thêm khoa"
   - Fill: DepartmentId="AI", DepartmentName="Khoa AI"
   - Save
   Result: ✅ Department created (0 teachers, 0 classes)

3. Create Class (No GVCN yet)
   - Navigate to "Quản lý lớp học"
   - Click "Thêm lớp học"
   - Fill: ClassId="AI-K21A", ClassName="Lớp AI K21"
   - Select: DepartmentId="AI"
   - Leave: TeacherId empty (NULL)
   - UI shows: "⚠️ Khoa chưa có giáo viên"
   - Save
   Result: ✅ Class created with NULL GVCN

4. Add Teacher
   - Navigate to "Quản lý giáo viên"
   - Click "Thêm giáo viên"
   - Fill: TeacherId="GV_AI_01", FullName="Nguyễn Văn X"
   - Select: DepartmentId="AI" ← Must match!
   - Fill: Username="gv_ai_01", Password="password123"
   - Save
   Result: ✅ Teacher added to Department "AI"

5. Assign GVCN to Class
   - Navigate to "Quản lý lớp học"
   - Find class "AI-K21A"
   - Click "Sửa"
   - Dropdown now shows: "Nguyễn Văn X (GV_AI_01)"
   - Select teacher
   - Save
   Result: ✅ Class now has GVCN!

6. Add Students
   - Navigate to "Quản lý sinh viên"
   - Click "Thêm sinh viên"
   - Fill student info
   - Select: ClassId="AI-K21A"
   - Save
   Result: ✅ Student added to class

7. Create Course
   - Navigate to "Quản lý môn học"
   - Click "Thêm môn học"
   - Fill: CourseId="AI101", CourseName="Nhập môn AI"
   - Select: DepartmentId="AI"
   - Select: TeacherId="GV_AI_01"
   - Credits: 3
   - Save
   Result: ✅ Course created

8. Assign Grades
   - Navigate to "Quản lý điểm"
   - Click "Nhập điểm"
   - Select: Course="AI101"
   - Select: Student from list
   - Enter: Score=8.5
   - Save
   Result: ✅ Grade assigned, Classification="Giỏi"
```

### 11.2 Teacher Scenario: Manage Own Classes

```
1. Login as Teacher (username: gv_ai_01)
   
2. View Dashboard
   - See statistics of own classes only
   - Total students in managed classes
   - Total courses teaching

3. View Students
   - Navigate to "Quản lý sinh viên"
   - See only students in classes where teacher is GVCN
   - Filter by class

4. Update Student Info
   - Click "Sửa" on student
   - Can edit: Phone, Address
   - Cannot edit: StudentId, ClassId
   - Save

5. Manage Grades
   - Navigate to "Quản lý điểm"
   - See only courses teacher is teaching
   - Can add/edit/delete grades for own courses
   
6. View Attendance
   - Navigate to "Điểm danh"
   - Create attendance session for own courses
   - Mark students present/absent/late
```

### 11.3 Student Scenario: View Own Information

```
1. Login as Student (username: sv_ai_001)
   
2. View Dashboard
   - See personal statistics
   - Total courses enrolled
   - Average score
   - Attendance rate

3. View Profile
   - Navigate to "Thông tin cá nhân"
   - See: StudentId, FullName, Class, Department
   - Can edit: Phone, Address
   - Cannot edit: StudentId, ClassId

4. View Grades
   - Navigate to "Điểm số"
   - See grades for all enrolled courses
   - Cannot edit anything

5. View Attendance
   - Navigate to "Điểm danh"
   - See own attendance records
   - Cannot edit
```

---

## 12. Summary & Key Takeaways

### 12.1 Core Principles

1. **Flexible GVCN Assignment**
   - Classes can exist without homeroom teacher
   - GVCN can be assigned/changed/removed anytime
   - Solves new department setup deadlock

2. **Role-Based Access Control**
   - Admin: Full access to all entities
   - Teacher: Limited to own classes/courses
   - Student: View-only, personal data

3. **Data Integrity**
   - Foreign key constraints
   - Cascading deletes where appropriate
   - Validation at both frontend and backend

4. **User Experience**
   - Dynamic UI messages based on state
   - Clear validation errors
   - Pagination for large datasets
   - Export functionality (Excel/PDF)

### 12.2 Technology Stack

**Backend:**
- ASP.NET Core 8 (MVC + Web API)
- Entity Framework Core
- SQL Server
- Session-based + JWT authentication

**Frontend:**
- Angular 17 (Standalone components)
- TypeScript
- Custom CSS (Material Design inspired)
- Chart.js for statistics

**Database:**
- SQL Server Express
- Manual schema management (no EF migrations)
- SQL scripts for setup

### 12.3 Project Status

✅ **Completed Features:**
- Authentication & Authorization
- CRUD for all entities
- GVCN flexible assignment
- Role-based permissions
- Dashboard with statistics
- Grade management with auto-classification
- Attendance management
- Export to Excel/PDF
- Pagination & filtering
- Responsive UI

🚀 **Production Ready:** YES

📚 **Documentation:** Complete (5+ comprehensive docs)

🧪 **Testing:** All core workflows tested and verified

---

**Document Version:** 2.0  
**Last Updated:** 2025-11-04  
**Status:** ✅ Complete and Current  
**Maintained By:** Development Team

---

## End of Document

For specific implementation details, refer to:
- `Docs/GVCN_FEATURE_README.md` - GVCN feature technical details
- `Docs/GVCN_WORKFLOW_GUIDE.md` - Step-by-step workflows
- `.github/copilot-instructions.md` - AI development guide
- `README.md` - Project overview and setup
