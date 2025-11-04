# 🚀 PROMPT SETUP DỰ ÁN STUDENT MANAGEMENT SYSTEM - ĐẦY ĐỦ TỪ ĐẦU

## 📋 OVERVIEW - TỔNG QUAN DỰ ÁN

Tạo một hệ thống quản lý sinh viên full-stack sử dụng **ASP.NET Core 8 Web API + Angular 17** với các tính năng:

### Công Nghệ Sử Dụng:
- **Backend**: ASP.NET Core 8 Web API
- **Frontend**: Angular 17 (Standalone components)
- **Database**: SQL Server 2019+
- **Authentication**: JWT Bearer Token + Session (hybrid)
- **ORM**: Entity Framework Core 8
- **UI/UX**: Custom CSS với Material Design inspiration
- **Charts**: Chart.js
- **AI Chatbot**: Google Gemini API (RAG pattern với codebase scanning)
- **Export**: ClosedXML (Excel), iTextSharp/PDFSharp (PDF)

### Kiến Trúc:
- **Backend**: RESTful API với Controllers, Services (Business Logic), Repository Pattern
- **Frontend**: SPA với Angular 17, Standalone Components, Guards, Interceptors
- **Database**: SQL Server với SQL Scripts (KHÔNG dùng EF Migrations)
- **Authentication**: JWT cho API + Session cho backward compatibility
- **Authorization**: Custom `[AuthorizeRole]` attribute với role-based access

---

## 🔧 BƯỚC 1: SETUP VISUAL STUDIO 2022 PROJECT

### 1.1 Tạo Solution và Backend Project

```bash
# Tạo solution
dotnet new sln -n StudentManagementSystem

# Tạo ASP.NET Core Web API project (không dùng MVC)
dotnet new webapi -n StudentManagementSystem --framework net8.0

# Add project vào solution
dotnet sln add StudentManagementSystem/StudentManagementSystem.csproj
```

### 1.2 Cài đặt NuGet Packages cho Backend

```xml
<!-- StudentManagementSystem.csproj -->
<Project Sdk="Microsoft.NET.Sdk.Web">

  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>

  <ItemGroup>
    <!-- Entity Framework Core -->
    <PackageReference Include="Microsoft.EntityFrameworkCore" Version="8.0.0" />
    <PackageReference Include="Microsoft.EntityFrameworkCore.SqlServer" Version="8.0.0" />
    <PackageReference Include="Microsoft.EntityFrameworkCore.Tools" Version="8.0.0">
      <PrivateAssets>all</PrivateAssets>
      <IncludeAssets>runtime; build; native; contentfiles; analyzers; buildtransitive</IncludeAssets>
    </PackageReference>
    
    <!-- Authentication -->
    <PackageReference Include="Microsoft.AspNetCore.Authentication.JwtBearer" Version="8.0.0" />
    
    <!-- Excel Export -->
    <PackageReference Include="ClosedXML" Version="0.102.0" />
    
    <!-- Swagger -->
    <PackageReference Include="Swashbuckle.AspNetCore" Version="6.5.0" />
    
    <!-- Email Service (optional) -->
    <PackageReference Include="MailKit" Version="4.3.0" />
    
    <!-- SMS Service (optional - Twilio) -->
    <PackageReference Include="Twilio" Version="6.16.1" />
  </ItemGroup>

</Project>
```

### 1.3 Cấu trúc thư mục Backend

Tạo các thư mục sau trong project:

```
StudentManagementSystem/
├── Controllers/
│   ├── API/                 # API Controllers
│   │   ├── AuthController.cs
│   │   ├── DashboardController.cs
│   │   ├── ChatController.cs        # AI Chatbot
│   │   └── AttendanceController.cs
│   └── (các controllers khác nếu cần MVC)
├── Models/
│   ├── Department.cs
│   ├── Teacher.cs
│   ├── Class.cs
│   ├── Student.cs
│   ├── Course.cs
│   ├── Grade.cs
│   ├── User.cs
│   ├── AttendanceSession.cs
│   ├── AttendanceRecord.cs
│   └── ViewModels/          # DTOs cho API
│       ├── LoginRequest.cs
│       ├── RegisterRequest.cs
│       ├── StudentDto.cs
│       └── ...
├── Data/
│   └── ApplicationDbContext.cs
├── Services/
│   ├── Interfaces/
│   │   ├── IAuthService.cs
│   │   ├── IJwtService.cs
│   │   ├── IStatisticsService.cs
│   │   ├── IExportService.cs
│   │   ├── IEmailService.cs
│   │   └── ISmsService.cs
│   ├── AuthService.cs
│   ├── JwtService.cs
│   ├── StatisticsService.cs
│   ├── ExportService.cs
│   ├── EmailService.cs
│   ├── SmsService.cs
│   ├── RagService.cs         # AI RAG Service
│   ├── CodebaseScanner.cs    # Codebase scanning cho chatbot
│   └── AttendanceService.cs
├── Filters/
│   └── AuthorizeRoleAttribute.cs
├── Database/                  # SQL Scripts
│   ├── FULL_DATABASE_SETUP.sql
│   ├── INSERT_SAMPLE_DATA.sql
│   ├── ATTENDANCE_MANAGEMENT_SETUP.sql
│   └── ...
├── Scripts/                   # PowerShell/Batch scripts
│   ├── run.bat
│   ├── ImportSampleData.ps1
│   └── ...
├── Docs/                      # Documentation
│   ├── INDEX.md
│   ├── SETUP_GUIDE.md
│   ├── AI_CHAT_GUIDE.md
│   └── ...
├── ClientApp/                 # Angular Frontend (tạo sau)
├── wwwroot/                   # Static files
├── appsettings.json
├── appsettings.Development.json
└── Program.cs
```

---

## 🔧 BƯỚC 2: SETUP ANGULAR 17 FRONTEND

### 2.1 Tạo Angular Project

```bash
# Trong thư mục StudentManagementSystem/
cd StudentManagementSystem

# Tạo Angular project với Angular 17
ng new ClientApp --routing --style=css --standalone

# Chọn:
# - Would you like to add Angular routing? Yes
# - Which stylesheet format would you like to use? CSS
# - Do you want to enable Server-Side Rendering (SSR)? No
```

### 2.2 Cài đặt NPM Packages

```bash
cd ClientApp

# Install dependencies
npm install chart.js@^4.5.1
npm install animate.css@^4.1.1
npm install aos@^2.3.4
npm install marked@^15.0.12
npm install highlight.js@^11.11.1
npm install --save-dev @types/marked@^5.0.2
npm install tailwindcss@^3.4.18 postcss@^8.5.6 autoprefixer@^10.4.21 --save-dev

# Initialize Tailwind (optional)
npx tailwindcss init
```

### 2.3 Cấu trúc thư mục Angular

```
ClientApp/
├── src/
│   ├── app/
│   │   ├── components/
│   │   │   ├── layout/
│   │   │   │   ├── layout.component.ts
│   │   │   │   ├── layout.component.html
│   │   │   │   └── layout.component.css
│   │   │   ├── login/
│   │   │   │   ├── login.component.ts
│   │   │   │   ├── login.component.html
│   │   │   │   └── login.component.css
│   │   │   ├── register/
│   │   │   ├── dashboard/
│   │   │   ├── students/
│   │   │   │   ├── students-list.component.ts
│   │   │   │   └── student-form.component.ts
│   │   │   ├── teachers/
│   │   │   ├── classes/
│   │   │   ├── courses/
│   │   │   ├── grades/
│   │   │   ├── departments/
│   │   │   ├── attendance/       # Điểm danh
│   │   │   └── ai-rag-chat/      # AI Chatbot
│   │   │       ├── ai-rag-chat.component.ts
│   │   │       ├── ai-rag-chat.component.html
│   │   │       └── ai-rag-chat.component.css
│   │   ├── services/
│   │   │   ├── auth.service.ts
│   │   │   ├── students.service.ts
│   │   │   ├── teachers.service.ts
│   │   │   ├── classes.service.ts
│   │   │   ├── courses.service.ts
│   │   │   ├── grades.service.ts
│   │   │   ├── departments.service.ts
│   │   │   ├── dashboard.service.ts
│   │   │   ├── attendance.service.ts
│   │   │   └── ai-chat.service.ts
│   │   ├── guards/
│   │   │   ├── auth.guard.ts
│   │   │   └── role.guard.ts
│   │   ├── interceptors/
│   │   │   └── jwt.interceptor.ts
│   │   ├── models/
│   │   │   └── models.ts          # All TypeScript interfaces
│   │   ├── app.routes.ts          # Angular 17 routing
│   │   ├── app.config.ts          # Angular 17 config
│   │   └── app.component.ts
│   ├── assets/
│   │   ├── images/
│   │   └── icons/
│   ├── styles.css                 # Global styles
│   ├── index.html
│   └── main.ts
├── angular.json
├── package.json
├── tsconfig.json
├── proxy.conf.json                # Proxy cho dev server
└── README.md
```

### 2.4 Cấu hình Proxy cho Angular Dev Server

**proxy.conf.json:**
```json
{
  "/api": {
    "target": "http://localhost:5298",
    "secure": false,
    "changeOrigin": true,
    "logLevel": "debug"
  }
}
```

**angular.json (update start script):**
```json
{
  "projects": {
    "ClientApp": {
      "architect": {
        "serve": {
          "options": {
            "proxyConfig": "proxy.conf.json"
          }
        }
      }
    }
  }
}
```

---

## 🗄️ BƯỚC 3: DATABASE SETUP

### 3.1 Connection String

**appsettings.Development.json:**
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=.\\SQLEXPRESS;Database=StudentManagementDB;Trusted_Connection=True;TrustServerCertificate=True;"
  },
  "Jwt": {
    "SecretKey": "YourVerySecureSecretKeyMinimum32Characters!!!",
    "Issuer": "StudentManagementSystem",
    "Audience": "StudentManagementSystemClient",
    "ExpiresInHours": 24
  },
  "Gemini": {
    "ApiKeys": [
      "YOUR_GEMINI_API_KEY_1",
      "YOUR_GEMINI_API_KEY_2",
      "YOUR_GEMINI_API_KEY_3"
    ]
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  }
}
```

### 3.2 Database Schema

**FULL_DATABASE_SETUP.sql:**
```sql
-- Create Database
CREATE DATABASE StudentManagementDB;
GO

USE StudentManagementDB;
GO

-- 1. Departments Table (Khoa)
CREATE TABLE Departments (
    DepartmentId NVARCHAR(10) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(MAX),
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE()
);

-- 2. Teachers Table (Giáo viên)
CREATE TABLE Teachers (
    TeacherId NVARCHAR(10) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) UNIQUE,
    Phone NVARCHAR(15),
    DateOfBirth DATE,
    Gender BIT, -- 1: Male, 0: Female
    Address NVARCHAR(MAX),
    DepartmentId NVARCHAR(10),
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId) ON DELETE SET NULL
);

-- 3. Classes Table (Lớp học)
CREATE TABLE Classes (
    ClassId NVARCHAR(10) PRIMARY KEY,
    ClassName NVARCHAR(50) NOT NULL UNIQUE,
    DepartmentId NVARCHAR(10),
    TeacherId NVARCHAR(10) NULL, -- Giáo viên chủ nhiệm (optional)
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId) ON DELETE SET NULL,
    FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId) ON DELETE SET NULL
);

-- 4. Students Table (Sinh viên)
CREATE TABLE Students (
    StudentId NVARCHAR(10) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) UNIQUE,
    Phone NVARCHAR(15),
    DateOfBirth DATE,
    Gender BIT, -- 1: Male, 0: Female
    Address NVARCHAR(MAX),
    ClassId NVARCHAR(10),
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (ClassId) REFERENCES Classes(ClassId) ON DELETE SET NULL
);

-- 5. Courses Table (Môn học)
CREATE TABLE Courses (
    CourseId NVARCHAR(10) PRIMARY KEY,
    CourseName NVARCHAR(100) NOT NULL,
    Credits INT CHECK (Credits >= 1 AND Credits <= 10),
    DepartmentId NVARCHAR(10),
    TeacherId NVARCHAR(10),
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId) ON DELETE SET NULL,
    FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId) ON DELETE SET NULL
);

-- 6. Grades Table (Điểm số)
CREATE TABLE Grades (
    GradeId INT IDENTITY(1,1) PRIMARY KEY,
    StudentId NVARCHAR(10) NOT NULL,
    CourseId NVARCHAR(10) NOT NULL,
    Score DECIMAL(4,2) CHECK (Score >= 0 AND Score <= 10),
    Classification NVARCHAR(20), -- Xuất sắc, Giỏi, Khá, Trung bình, Yếu, Kém
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (StudentId) REFERENCES Students(StudentId) ON DELETE CASCADE,
    FOREIGN KEY (CourseId) REFERENCES Courses(CourseId) ON DELETE CASCADE,
    UNIQUE(StudentId, CourseId) -- Mỗi sinh viên chỉ có 1 điểm cho mỗi môn
);

-- 7. Users Table (Authentication)
CREATE TABLE Users (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(MAX) NOT NULL,
    Role NVARCHAR(20) NOT NULL CHECK (Role IN ('Admin', 'Teacher', 'Student')),
    RefId NVARCHAR(10), -- TeacherId hoặc StudentId
    Email NVARCHAR(100),
    Phone NVARCHAR(15),
    IsEmailVerified BIT DEFAULT 0,
    EmailVerificationToken NVARCHAR(MAX),
    EmailVerificationExpiry DATETIME2,
    PasswordResetToken NVARCHAR(MAX),
    PasswordResetExpiry DATETIME2,
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE()
);

-- 8. Attendance Sessions Table (Phiên điểm danh)
CREATE TABLE AttendanceSessions (
    SessionId INT IDENTITY(1,1) PRIMARY KEY,
    ClassId NVARCHAR(10) NOT NULL,
    CourseId NVARCHAR(10) NOT NULL,
    SessionDate DATE NOT NULL,
    SessionTime NVARCHAR(50),
    TeacherId NVARCHAR(10) NOT NULL,
    Notes NVARCHAR(MAX),
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (ClassId) REFERENCES Classes(ClassId) ON DELETE CASCADE,
    FOREIGN KEY (CourseId) REFERENCES Courses(CourseId) ON DELETE CASCADE,
    FOREIGN KEY (TeacherId) REFERENCES Teachers(TeacherId) ON DELETE NO ACTION
);

-- 9. Attendance Records Table (Bản ghi điểm danh)
CREATE TABLE AttendanceRecords (
    RecordId INT IDENTITY(1,1) PRIMARY KEY,
    SessionId INT NOT NULL,
    StudentId NVARCHAR(10) NOT NULL,
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Present', 'Absent', 'Late', 'Excused')),
    Notes NVARCHAR(MAX),
    MarkedAt DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (SessionId) REFERENCES AttendanceSessions(SessionId) ON DELETE CASCADE,
    FOREIGN KEY (StudentId) REFERENCES Students(StudentId) ON DELETE CASCADE,
    UNIQUE(SessionId, StudentId)
);

-- Create Indexes for performance
CREATE INDEX IX_Students_ClassId ON Students(ClassId);
CREATE INDEX IX_Teachers_DepartmentId ON Teachers(DepartmentId);
CREATE INDEX IX_Classes_DepartmentId ON Classes(DepartmentId);
CREATE INDEX IX_Classes_TeacherId ON Classes(TeacherId);
CREATE INDEX IX_Courses_DepartmentId ON Courses(DepartmentId);
CREATE INDEX IX_Courses_TeacherId ON Courses(TeacherId);
CREATE INDEX IX_Grades_StudentId ON Grades(StudentId);
CREATE INDEX IX_Grades_CourseId ON Grades(CourseId);
CREATE INDEX IX_Users_Username ON Users(Username);
CREATE INDEX IX_Users_Role ON Users(Role);
CREATE INDEX IX_AttendanceSessions_ClassId ON AttendanceSessions(ClassId);
CREATE INDEX IX_AttendanceSessions_CourseId ON AttendanceSessions(CourseId);
CREATE INDEX IX_AttendanceRecords_SessionId ON AttendanceRecords(SessionId);
CREATE INDEX IX_AttendanceRecords_StudentId ON AttendanceRecords(StudentId);

PRINT 'Database setup completed successfully!';
```

### 3.3 Sample Data

**INSERT_SAMPLE_DATA.sql:**
```sql
USE StudentManagementDB;
GO

-- 1. Insert Departments
INSERT INTO Departments (DepartmentId, DepartmentName, Description) VALUES
('CNTT', N'Công Nghệ Thông Tin', N'Khoa Công Nghệ Thông Tin'),
('KTPM', N'Kỹ Thuật Phần Mềm', N'Khoa Kỹ Thuật Phần Mềm'),
('KHMT', N'Khoa Học Máy Tính', N'Khoa Khoa Học Máy Tính');

-- 2. Insert Teachers
INSERT INTO Teachers (TeacherId, FullName, Email, Phone, DateOfBirth, Gender, DepartmentId) VALUES
('GV001', N'Nguyễn Văn A', 'nguyenvana@university.edu.vn', '0901234567', '1980-01-15', 1, 'CNTT'),
('GV002', N'Trần Thị B', 'tranthib@university.edu.vn', '0902234567', '1985-03-20', 0, 'KTPM'),
('GV003', N'Lê Văn C', 'levanc@university.edu.vn', '0903234567', '1978-07-10', 1, 'KHMT');

-- 3. Insert Users for Teachers and Admin
INSERT INTO Users (Username, PasswordHash, Role, RefId, Email) VALUES
('admin', 'AQAAAAIAAYagAAAAEBxZ8sZxHj9vR8sN...', 'Admin', NULL, 'admin@university.edu.vn'),
('gv001', 'HASHED_PASSWORD', 'Teacher', 'GV001', 'nguyenvana@university.edu.vn'),
('gv002', 'HASHED_PASSWORD', 'Teacher', 'GV002', 'tranthib@university.edu.vn');

-- 4. Insert Classes
INSERT INTO Classes (ClassId, ClassName, DepartmentId, TeacherId) VALUES
('CNTT01', N'Công Nghệ Thông Tin 01', 'CNTT', 'GV001'),
('KTPM01', N'Kỹ Thuật Phần Mềm 01', 'KTPM', 'GV002');

-- 5. Insert Students
INSERT INTO Students (StudentId, FullName, Email, Phone, DateOfBirth, Gender, ClassId) VALUES
('SV001', N'Phạm Văn D', 'phamvand@student.edu.vn', '0904234567', '2002-05-12', 1, 'CNTT01'),
('SV002', N'Hoàng Thị E', 'hoangthie@student.edu.vn', '0905234567', '2002-08-25', 0, 'CNTT01'),
('SV003', N'Nguyễn Văn F', 'nguyenvanf@student.edu.vn', '0906234567', '2003-01-30', 1, 'KTPM01');

-- 6. Insert Users for Students
INSERT INTO Users (Username, PasswordHash, Role, RefId, Email) VALUES
('sv001', 'HASHED_PASSWORD', 'Student', 'SV001', 'phamvand@student.edu.vn'),
('sv002', 'HASHED_PASSWORD', 'Student', 'SV002', 'hoangthie@student.edu.vn'),
('sv003', 'HASHED_PASSWORD', 'Student', 'SV003', 'nguyenvanf@student.edu.vn');

-- 7. Insert Courses
INSERT INTO Courses (CourseId, CourseName, Credits, DepartmentId, TeacherId) VALUES
('CS101', N'Lập Trình Cơ Bản', 4, 'CNTT', 'GV001'),
('CS102', N'Cấu Trúc Dữ Liệu', 4, 'CNTT', 'GV001'),
('SE101', N'Phân Tích Thiết Kế Hệ Thống', 3, 'KTPM', 'GV002');

-- 8. Insert Grades
INSERT INTO Grades (StudentId, CourseId, Score, Classification) VALUES
('SV001', 'CS101', 8.5, N'Giỏi'),
('SV001', 'CS102', 7.0, N'Khá'),
('SV002', 'CS101', 9.0, N'Xuất sắc'),
('SV003', 'SE101', 6.5, N'Trung bình');

PRINT 'Sample data inserted successfully!';
```

---

## 💻 BƯỚC 4: BACKEND CODE - MODELS

### 4.1 ApplicationDbContext.cs

```csharp
using Microsoft.EntityFrameworkCore;
using StudentManagementSystem.Models;

namespace StudentManagementSystem.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options)
        {
        }

        public DbSet<Department> Departments { get; set; }
        public DbSet<Teacher> Teachers { get; set; }
        public DbSet<Class> Classes { get; set; }
        public DbSet<Student> Students { get; set; }
        public DbSet<Course> Courses { get; set; }
        public DbSet<Grade> Grades { get; set; }
        public DbSet<User> Users { get; set; }
        public DbSet<AttendanceSession> AttendanceSessions { get; set; }
        public DbSet<AttendanceRecord> AttendanceRecords { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Configure relationships
            modelBuilder.Entity<Student>()
                .HasOne(s => s.Class)
                .WithMany(c => c.Students)
                .HasForeignKey(s => s.ClassId)
                .OnDelete(DeleteBehavior.SetNull);

            modelBuilder.Entity<Grade>()
                .HasOne(g => g.Student)
                .WithMany(s => s.Grades)
                .HasForeignKey(g => g.StudentId)
                .OnDelete(DeleteBehavior.Cascade);

            modelBuilder.Entity<Grade>()
                .HasOne(g => g.Course)
                .WithMany(c => c.Grades)
                .HasForeignKey(g => g.CourseId)
                .OnDelete(DeleteBehavior.Cascade);

            // Unique constraint for Grades
            modelBuilder.Entity<Grade>()
                .HasIndex(g => new { g.StudentId, g.CourseId })
                .IsUnique();

            // Configure decimal precision
            modelBuilder.Entity<Grade>()
                .Property(g => g.Score)
                .HasPrecision(4, 2);
        }
    }
}
```

### 4.2 Models (Examples)

**Student.cs:**
```csharp
using System.ComponentModel.DataAnnotations;

namespace StudentManagementSystem.Models
{
    public class Student
    {
        [Key]
        [StringLength(10)]
        public string StudentId { get; set; } = string.Empty;

        [Required(ErrorMessage = "Họ tên là bắt buộc")]
        [StringLength(100)]
        public string FullName { get; set; } = string.Empty;

        [EmailAddress]
        [StringLength(100)]
        public string? Email { get; set; }

        [Phone]
        [StringLength(15)]
        public string? Phone { get; set; }

        [DataType(DataType.Date)]
        public DateTime? DateOfBirth { get; set; }

        public bool Gender { get; set; } // true = Male, false = Female

        public string? Address { get; set; }

        [StringLength(10)]
        public string? ClassId { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public DateTime UpdatedAt { get; set; } = DateTime.Now;

        // Navigation properties
        public virtual Class? Class { get; set; }
        public virtual ICollection<Grade> Grades { get; set; } = new List<Grade>();
    }
}
```

**Teacher.cs, Class.cs, Course.cs, Grade.cs, Department.cs, User.cs** - Tương tự cấu trúc

---

## 💻 BƯỚC 5: BACKEND CODE - SERVICES

### 5.1 IAuthService và AuthService

**IAuthService.cs:**
```csharp
using StudentManagementSystem.Models;

namespace StudentManagementSystem.Services
{
    public interface IAuthService
    {
        Task<User?> ValidateUserAsync(string username, string password);
        Task<bool> RegisterUserAsync(string username, string password, string role, string? refId, string? email);
        string HashPassword(string password);
        bool VerifyPassword(string password, string passwordHash);
    }
}
```

**AuthService.cs:**
```csharp
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using StudentManagementSystem.Data;
using StudentManagementSystem.Models;

namespace StudentManagementSystem.Services
{
    public class AuthService : IAuthService
    {
        private readonly ApplicationDbContext _context;
        private readonly IPasswordHasher<User> _passwordHasher;

        public AuthService(ApplicationDbContext context)
        {
            _context = context;
            _passwordHasher = new PasswordHasher<User>();
        }

        public async Task<User?> ValidateUserAsync(string username, string password)
        {
            var user = await _context.Users
                .FirstOrDefaultAsync(u => u.Username == username);

            if (user == null) return null;

            var result = _passwordHasher.VerifyHashedPassword(user, user.PasswordHash, password);
            return result == PasswordVerificationResult.Success ? user : null;
        }

        public async Task<bool> RegisterUserAsync(string username, string password, string role, string? refId, string? email)
        {
            if (await _context.Users.AnyAsync(u => u.Username == username))
                return false;

            var user = new User
            {
                Username = username,
                PasswordHash = HashPassword(password),
                Role = role,
                RefId = refId,
                Email = email,
                CreatedAt = DateTime.Now
            };

            _context.Users.Add(user);
            await _context.SaveChangesAsync();
            return true;
        }

        public string HashPassword(string password)
        {
            return _passwordHasher.HashPassword(null!, password);
        }

        public bool VerifyPassword(string password, string passwordHash)
        {
            var result = _passwordHasher.VerifyHashedPassword(null!, passwordHash, password);
            return result == PasswordVerificationResult.Success;
        }
    }
}
```

### 5.2 JwtService

**IJwtService.cs và JwtService.cs:**
```csharp
using Microsoft.IdentityModel.Tokens;
using StudentManagementSystem.Models;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;

namespace StudentManagementSystem.Services
{
    public interface IJwtService
    {
        string GenerateToken(User user);
    }

    public class JwtService : IJwtService
    {
        private readonly IConfiguration _configuration;

        public JwtService(IConfiguration configuration)
        {
            _configuration = configuration;
        }

        public string GenerateToken(User user)
        {
            var claims = new[]
            {
                new Claim(ClaimTypes.NameIdentifier, user.UserId.ToString()),
                new Claim(ClaimTypes.Name, user.Username),
                new Claim(ClaimTypes.Role, user.Role),
                new Claim("RefId", user.RefId ?? ""),
                new Claim(ClaimTypes.Email, user.Email ?? "")
            };

            var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(
                _configuration["Jwt:SecretKey"] ?? "YourVerySecureSecretKeyMinimum32Characters!!!"));
            var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

            var token = new JwtSecurityToken(
                issuer: _configuration["Jwt:Issuer"],
                audience: _configuration["Jwt:Audience"],
                claims: claims,
                expires: DateTime.Now.AddHours(Convert.ToDouble(_configuration["Jwt:ExpiresInHours"] ?? "24")),
                signingCredentials: creds
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }
    }
}
```

### 5.3 RagService (AI Chatbot)

**RagService.cs (simplified version):**
```csharp
using System.Text;
using System.Text.Json;

namespace StudentManagementSystem.Services
{
    public class RagService
    {
        private readonly HttpClient _httpClient;
        private readonly IConfiguration _configuration;
        private readonly IWebHostEnvironment _env;
        private int _currentKeyIndex = 0;
        private readonly object _keyRotationLock = new object();

        public RagService(HttpClient httpClient, IConfiguration configuration, IWebHostEnvironment env)
        {
            _httpClient = httpClient;
            _configuration = configuration;
            _env = env;
        }

        public async Task<string> GetAnswerAsync(string question, List<string>? conversationHistory = null)
        {
            try
            {
                // 1. Scan codebase to find relevant files
                var relevantFiles = await ScanCodebaseAsync(question);
                
                // 2. Build context from relevant files
                var context = BuildContext(relevantFiles);
                
                // 3. Build prompt with conversation history
                var prompt = BuildPrompt(question, context, conversationHistory);
                
                // 4. Call Gemini API
                var response = await CallGeminiApiAsync(prompt);
                
                return response;
            }
            catch (Exception ex)
            {
                return $"Xin lỗi, đã có lỗi xảy ra: {ex.Message}";
            }
        }

        private async Task<List<string>> ScanCodebaseAsync(string question)
        {
            // Implement codebase scanning logic
            // Return list of relevant file paths
            return new List<string>();
        }

        private string BuildContext(List<string> relevantFiles)
        {
            var contextBuilder = new StringBuilder();
            // Read and combine relevant files
            return contextBuilder.ToString();
        }

        private string BuildPrompt(string question, string context, List<string>? history)
        {
            var promptBuilder = new StringBuilder();
            promptBuilder.AppendLine("You are an AI assistant for a Student Management System.");
            promptBuilder.AppendLine("Context from codebase:");
            promptBuilder.AppendLine(context);
            
            if (history != null && history.Any())
            {
                promptBuilder.AppendLine("\nConversation history:");
                foreach (var msg in history)
                {
                    promptBuilder.AppendLine(msg);
                }
            }
            
            promptBuilder.AppendLine($"\nUser question: {question}");
            return promptBuilder.ToString();
        }

        private async Task<string> CallGeminiApiAsync(string prompt)
        {
            var apiKey = GetNextApiKey();
            var url = $"https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key={apiKey}";
            
            var requestBody = new
            {
                contents = new[]
                {
                    new
                    {
                        parts = new[] { new { text = prompt } }
                    }
                }
            };

            var json = JsonSerializer.Serialize(requestBody);
            var content = new StringContent(json, Encoding.UTF8, "application/json");
            
            var response = await _httpClient.PostAsync(url, content);
            var responseBody = await response.Content.ReadAsStringAsync();
            
            // Parse and return response
            return ParseGeminiResponse(responseBody);
        }

        private string GetNextApiKey()
        {
            lock (_keyRotationLock)
            {
                var apiKeys = _configuration.GetSection("Gemini:ApiKeys").Get<string[]>() ?? Array.Empty<string>();
                if (apiKeys.Length == 0)
                    throw new InvalidOperationException("No Gemini API keys configured");
                
                var key = apiKeys[_currentKeyIndex];
                _currentKeyIndex = (_currentKeyIndex + 1) % apiKeys.Length;
                return key;
            }
        }

        private string ParseGeminiResponse(string responseBody)
        {
            // Parse JSON response and extract text
            return "Response from Gemini";
        }
    }
}
```

---

## 💻 BƯỚC 6: BACKEND CODE - CONTROLLERS

### 6.1 AuthController (API)

```csharp
using Microsoft.AspNetCore.Mvc;
using StudentManagementSystem.Models.ViewModels;
using StudentManagementSystem.Services;

namespace StudentManagementSystem.Controllers.API
{
    [Route("api/[controller]")]
    [ApiController]
    public class AuthController : ControllerBase
    {
        private readonly IAuthService _authService;
        private readonly IJwtService _jwtService;

        public AuthController(IAuthService authService, IJwtService jwtService)
        {
            _authService = authService;
            _jwtService = jwtService;
        }

        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginRequest request)
        {
            var user = await _authService.ValidateUserAsync(request.Username, request.Password);
            
            if (user == null)
                return Unauthorized(new { success = false, message = "Tên đăng nhập hoặc mật khẩu không đúng" });

            var token = _jwtService.GenerateToken(user);

            // Also set session for backward compatibility
            HttpContext.Session.SetString("UserId", user.RefId ?? user.UserId.ToString());
            HttpContext.Session.SetString("UserRole", user.Role);
            HttpContext.Session.SetString("Username", user.Username);

            return Ok(new
            {
                success = true,
                token,
                user = new
                {
                    userId = user.RefId ?? user.UserId.ToString(),
                    username = user.Username,
                    role = user.Role,
                    email = user.Email
                }
            });
        }

        [HttpPost("register")]
        public async Task<IActionResult> Register([FromBody] RegisterRequest request)
        {
            var result = await _authService.RegisterUserAsync(
                request.Username,
                request.Password,
                request.Role,
                request.RefId,
                request.Email
            );

            if (!result)
                return BadRequest(new { success = false, message = "Tên đăng nhập đã tồn tại" });

            return Ok(new { success = true, message = "Đăng ký thành công" });
        }

        [HttpPost("logout")]
        public IActionResult Logout()
        {
            HttpContext.Session.Clear();
            return Ok(new { success = true, message = "Đăng xuất thành công" });
        }
    }
}
```

### 6.2 Custom Authorization Attribute

**AuthorizeRoleAttribute.cs:**
```csharp
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace StudentManagementSystem.Filters
{
    public class AuthorizeRoleAttribute : Attribute, IAuthorizationFilter
    {
        private readonly string[] _roles;

        public AuthorizeRoleAttribute(params string[] roles)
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
}
```

---

## 🎨 BƯỚC 7: FRONTEND CODE - ANGULAR

### 7.1 App Config (Angular 17)

**app.config.ts:**
```typescript
import { ApplicationConfig, importProvidersFrom } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { routes } from './app.routes';
import { jwtInterceptor } from './interceptors/jwt.interceptor';

export const appConfig: ApplicationConfig = {
  providers: [
    provideRouter(routes),
    provideHttpClient(
      withInterceptors([jwtInterceptor])
    )
  ]
};
```

### 7.2 Routes

**app.routes.ts:**
```typescript
import { Routes } from '@angular/router';
import { authGuard } from './guards/auth.guard';
import { roleGuard } from './guards/role.guard';

export const routes: Routes = [
  { path: 'login', loadComponent: () => import('./components/login/login.component').then(m => m.LoginComponent) },
  { path: 'register', loadComponent: () => import('./components/register/register.component').then(m => m.RegisterComponent) },
  {
    path: '',
    loadComponent: () => import('./components/layout/layout.component').then(m => m.LayoutComponent),
    canActivate: [authGuard],
    children: [
      { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
      { path: 'dashboard', loadComponent: () => import('./components/dashboard/dashboard.component').then(m => m.DashboardComponent) },
      {
        path: 'students',
        canActivate: [roleGuard],
        data: { roles: ['Admin', 'Teacher'] },
        loadComponent: () => import('./components/students/students-list.component').then(m => m.StudentsListComponent)
      },
      {
        path: 'teachers',
        canActivate: [roleGuard],
        data: { roles: ['Admin'] },
        loadComponent: () => import('./components/teachers/teachers-list.component').then(m => m.TeachersListComponent)
      },
      // ... more routes
    ]
  },
  { path: '**', redirectTo: 'dashboard' }
];
```

### 7.3 Auth Service

**auth.service.ts:**
```typescript
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, BehaviorSubject, tap } from 'rxjs';
import { Router } from '@angular/router';

export interface User {
  userId: string;
  username: string;
  role: string;
  email?: string;
}

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly API_URL = '/api/auth';
  private currentUserSubject = new BehaviorSubject<User | null>(null);
  public currentUser$ = this.currentUserSubject.asObservable();

  constructor(private http: HttpClient, private router: Router) {
    // Load user from localStorage on init
    const userStr = localStorage.getItem('currentUser');
    if (userStr) {
      this.currentUserSubject.next(JSON.parse(userStr));
    }
  }

  login(username: string, password: string): Observable<any> {
    return this.http.post<any>(`${this.API_URL}/login`, { username, password })
      .pipe(
        tap(response => {
          if (response.success && response.token) {
            localStorage.setItem('token', response.token);
            localStorage.setItem('currentUser', JSON.stringify(response.user));
            this.currentUserSubject.next(response.user);
          }
        })
      );
  }

  logout(): void {
    this.http.post(`${this.API_URL}/logout`, {}).subscribe();
    localStorage.removeItem('token');
    localStorage.removeItem('currentUser');
    this.currentUserSubject.next(null);
    this.router.navigate(['/login']);
  }

  isAuthenticated(): boolean {
    return !!localStorage.getItem('token');
  }

  getCurrentUser(): User | null {
    return this.currentUserSubject.value;
  }

  hasRole(roles: string[]): boolean {
    const user = this.getCurrentUser();
    return user ? roles.includes(user.role) : false;
  }
}
```

### 7.4 JWT Interceptor

**jwt.interceptor.ts:**
```typescript
import { HttpInterceptorFn } from '@angular/common/http';

export const jwtInterceptor: HttpInterceptorFn = (req, next) => {
  const token = localStorage.getItem('token');
  
  if (token) {
    req = req.clone({
      setHeaders: {
        Authorization: `Bearer ${token}`
      }
    });
  }
  
  return next(req);
};
```

### 7.5 Auth Guard

**auth.guard.ts:**
```typescript
import { inject } from '@angular/core';
import { Router, CanActivateFn } from '@angular/router';
import { AuthService } from '../services/auth.service';

export const authGuard: CanActivateFn = (route, state) => {
  const authService = inject(AuthService);
  const router = inject(Router);

  if (authService.isAuthenticated()) {
    return true;
  }

  router.navigate(['/login'], { queryParams: { returnUrl: state.url } });
  return false;
};
```

### 7.6 Login Component

**login.component.ts:**
```typescript
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterModule } from '@angular/router';
import { AuthService } from '../../services/auth.service';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule],
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.css']
})
export class LoginComponent {
  username = '';
  password = '';
  errorMessage = '';
  isLoading = false;

  constructor(private authService: AuthService, private router: Router) {}

  onSubmit(): void {
    if (!this.username || !this.password) {
      this.errorMessage = 'Vui lòng nhập đầy đủ thông tin';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    this.authService.login(this.username, this.password).subscribe({
      next: (response) => {
        if (response.success) {
          this.router.navigate(['/dashboard']);
        }
      },
      error: (error) => {
        this.isLoading = false;
        this.errorMessage = error.error?.message || 'Đăng nhập thất bại';
      },
      complete: () => {
        this.isLoading = false;
      }
    });
  }
}
```

---

## 🎨 BƯỚC 8: STYLING & THEME

### 8.1 Global Styles

**styles.css:**
```css
/* CSS Variables */
:root {
  /* Primary Colors */
  --primary-500: #3b82f6;
  --primary-600: #2563eb;
  --primary-700: #1d4ed8;
  
  /* Success/Error */
  --success-500: #10b981;
  --error-500: #ef4444;
  --warning-500: #f59e0b;
  
  /* Neutrals */
  --gray-50: #f9fafb;
  --gray-100: #f3f4f6;
  --gray-200: #e5e7eb;
  --gray-300: #d1d5db;
  --gray-400: #9ca3af;
  --gray-500: #6b7280;
  --gray-600: #4b5563;
  --gray-700: #374151;
  --gray-800: #1f2937;
  --gray-900: #111827;
  
  /* Spacing */
  --spacing-xs: 0.25rem;
  --spacing-sm: 0.5rem;
  --spacing-md: 1rem;
  --spacing-lg: 1.5rem;
  --spacing-xl: 2rem;
  
  /* Border Radius */
  --radius-sm: 0.25rem;
  --radius-md: 0.5rem;
  --radius-lg: 0.75rem;
  --radius-xl: 1rem;
  
  /* Shadows */
  --shadow-sm: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
  --shadow-md: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
  --shadow-lg: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
}

* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
  font-size: 14px;
  line-height: 1.6;
  color: var(--gray-800);
  background-color: var(--gray-50);
}

/* Button Styles */
.btn {
  padding: 0.5rem 1rem;
  border: none;
  border-radius: var(--radius-md);
  font-size: 0.875rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s;
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}

.btn-primary {
  background-color: var(--primary-500);
  color: white;
}

.btn-primary:hover {
  background-color: var(--primary-600);
  transform: translateY(-1px);
  box-shadow: var(--shadow-md);
}

.btn-success {
  background-color: var(--success-500);
  color: white;
}

.btn-error {
  background-color: var(--error-500);
  color: white;
}

/* Card Styles */
.card {
  background: white;
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-sm);
  padding: var(--spacing-lg);
  margin-bottom: var(--spacing-md);
}

.card-header {
  font-size: 1.25rem;
  font-weight: 600;
  margin-bottom: var(--spacing-md);
  color: var(--gray-900);
}

/* Table Styles */
.table {
  width: 100%;
  border-collapse: collapse;
  background: white;
  border-radius: var(--radius-md);
  overflow: hidden;
}

.table thead {
  background-color: var(--gray-100);
}

.table th,
.table td {
  padding: 0.75rem 1rem;
  text-align: left;
  border-bottom: 1px solid var(--gray-200);
}

.table tbody tr:hover {
  background-color: var(--gray-50);
}

/* Form Styles */
.form-group {
  margin-bottom: var(--spacing-md);
}

.form-label {
  display: block;
  margin-bottom: var(--spacing-xs);
  font-weight: 500;
  color: var(--gray-700);
}

.form-control {
  width: 100%;
  padding: 0.5rem 0.75rem;
  border: 1px solid var(--gray-300);
  border-radius: var(--radius-md);
  font-size: 0.875rem;
  transition: border-color 0.2s;
}

.form-control:focus {
  outline: none;
  border-color: var(--primary-500);
  box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
}

.error-text {
  color: var(--error-500);
  font-size: 0.75rem;
  margin-top: var(--spacing-xs);
}

/* Utility Classes */
.text-center { text-align: center; }
.text-right { text-align: right; }
.mb-1 { margin-bottom: var(--spacing-sm); }
.mb-2 { margin-bottom: var(--spacing-md); }
.mt-2 { margin-top: var(--spacing-md); }
.p-2 { padding: var(--spacing-md); }

/* Responsive */
@media (max-width: 768px) {
  .card {
    padding: var(--spacing-md);
  }
  
  .table {
    font-size: 0.75rem;
  }
  
  .table th,
  .table td {
    padding: 0.5rem;
  }
}
```

---

## 🚀 BƯỚC 9: CHẠY VÀ TEST PROJECT

### 9.1 Script để chạy nhanh

**run.bat:**
```batch
@echo off
echo ========================================
echo   Student Management System
echo   Starting Backend + Frontend
echo ========================================

echo.
echo [1/3] Starting Backend (ASP.NET Core)...
start "Backend" cmd /k "dotnet run"

timeout /t 5 /nobreak > nul

echo.
echo [2/3] Starting Frontend (Angular)...
cd ClientApp
start "Frontend" cmd /k "npm start"
cd ..

echo.
echo [3/3] Done!
echo.
echo Backend:  http://localhost:5298
echo Frontend: http://localhost:4200
echo Swagger:  http://localhost:5298/api/swagger
echo.
echo Press any key to exit...
pause > nul
```

### 9.2 Checklist Test

1. **Database:**
   - [ ] Database đã tạo thành công
   - [ ] Tables đã có đầy đủ
   - [ ] Sample data đã import

2. **Backend:**
   - [ ] `dotnet run` không có lỗi
   - [ ] Swagger UI mở được tại `/api/swagger`
   - [ ] API `/api/auth/login` hoạt động
   - [ ] JWT token được generate

3. **Frontend:**
   - [ ] `npm start` không có lỗi
   - [ ] App mở tại `http://localhost:4200`
   - [ ] Login page hiển thị đúng
   - [ ] Login thành công với account mẫu
   - [ ] Dashboard hiển thị sau khi login
   - [ ] Navigation menu hoạt động

4. **Integration:**
   - [ ] Frontend gọi được Backend API
   - [ ] JWT interceptor hoạt động
   - [ ] Role-based access hoạt động
   - [ ] Logout và redirect về login

---

## 📚 BƯỚC 10: DOCUMENTATION

Tạo các file documentation:

1. **README.md** - Tổng quan project
2. **SETUP_GUIDE.md** - Hướng dẫn setup chi tiết
3. **API_DOCUMENTATION.md** - API endpoints
4. **DATABASE_SCHEMA.md** - Database schema
5. **DEPLOYMENT_GUIDE.md** - Hướng dẫn deploy
6. **TROUBLESHOOTING.md** - Xử lý lỗi thường gặp

---

## 🎯 TÍNH NĂNG BỔ SUNG (OPTIONAL)

### 1. AI Chatbot với RAG Pattern
- Gemini API integration
- Codebase scanning
- Conversation history
- Source code references

### 2. Attendance Management
- Tạo phiên điểm danh
- Điểm danh sinh viên
- Báo cáo thống kê

### 3. Email Verification
- Verify email khi đăng ký
- Reset password qua email

### 4. Export/Import
- Export Excel/PDF
- Import Excel

### 5. Advanced Statistics
- Chart.js visualizations
- Dashboard với thống kê

---

## ✅ CHECKLIST HOÀN THÀNH DỰ ÁN

### Backend:
- [ ] Project ASP.NET Core 8 Web API
- [ ] Entity Framework Core setup
- [ ] Database schema (SQL scripts)
- [ ] Models (Student, Teacher, Class, Course, Grade, etc.)
- [ ] ApplicationDbContext
- [ ] Services (Auth, JWT, Statistics, Export, RAG)
- [ ] API Controllers
- [ ] Custom Authorization attribute
- [ ] JWT Authentication
- [ ] Session support
- [ ] CORS configuration
- [ ] Swagger documentation

### Frontend:
- [ ] Angular 17 project (standalone components)
- [ ] App routing
- [ ] Auth guard và role guard
- [ ] JWT interceptor
- [ ] Auth service
- [ ] Layout component với navigation
- [ ] Login/Register components
- [ ] Dashboard component
- [ ] CRUD components (Students, Teachers, etc.)
- [ ] AI Chatbot component
- [ ] Attendance management
- [ ] Chart.js integration
- [ ] Custom CSS theme
- [ ] Responsive design

### Database:
- [ ] SQL Server setup
- [ ] FULL_DATABASE_SETUP.sql
- [ ] INSERT_SAMPLE_DATA.sql
- [ ] Test accounts

### Testing:
- [ ] Backend API test
- [ ] Frontend UI test
- [ ] Authentication flow test
- [ ] Authorization test
- [ ] CRUD operations test
- [ ] Export functions test
- [ ] AI Chatbot test

### Documentation:
- [ ] README.md
- [ ] SETUP_GUIDE.md
- [ ] HOW_TO_CLONE_AND_RUN.md
- [ ] API documentation
- [ ] Database schema doc
- [ ] Troubleshooting guide

### Deployment:
- [ ] Production configuration
- [ ] IIS/Azure deployment guide
- [ ] Environment variables setup

---

## 🎉 KẾT LUẬN

Với prompt này, bạn có thể tái tạo hoàn toàn dự án Student Management System từ đầu trên máy khác với:

1. **Backend**: ASP.NET Core 8 Web API đầy đủ
2. **Frontend**: Angular 17 với Standalone Components
3. **Database**: SQL Server với SQL scripts
4. **Authentication**: JWT + Session hybrid
5. **Authorization**: Role-based với custom attribute
6. **AI Features**: Gemini RAG Chatbot
7. **UI/UX**: Custom CSS theme với Material Design
8. **Documentation**: Đầy đủ và chi tiết

**Thời gian ước tính setup:** 2-4 giờ (nếu làm theo đúng các bước)

**Lưu ý quan trọng:**
- Không dùng EF Migrations, chỉ dùng SQL Scripts
- Sử dụng `[AuthorizeRole]` attribute thay vì `[Authorize(Roles="...")]`
- PascalCase mapping trong Angular
- JWT + Session hybrid authentication
- Gemini API keys (free 15 req/min per key)

---

**Good luck! 🚀**
