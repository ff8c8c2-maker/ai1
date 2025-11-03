# 🚀 Hướng Dẫn Clone và Chạy Project

## 📋 Yêu Cầu Hệ Thống

### Phần mềm cần cài:
- ✅ **.NET 8 SDK** - https://dotnet.microsoft.com/download/dotnet/8.0
- ✅ **Node.js 18+** - https://nodejs.org/ (LTS version)
- ✅ **SQL Server** - SQL Server 2019+ hoặc LocalDB
- ✅ **Visual Studio Code** hoặc **Visual Studio 2022**
- ✅ **Git** - https://git-scm.com/downloads

### Kiểm tra đã cài đủ chưa:
```powershell
dotnet --version    # Should show 8.x.x
node --version      # Should show v18+ or v20+
npm --version       # Should show 9+ or 10+
git --version       # Should show 2.x.x
```

---

## 📥 BƯỚC 1: Clone Project từ GitHub

### Option 1: Clone về thư mục mới
```powershell
# Chọn thư mục muốn clone vào (ví dụ: Desktop)
cd Desktop

# Clone project từ GitHub
git clone https://github.com/nguyennmanhninh/Trello.git

# Vào thư mục project
cd Trello
```

### Option 2: Clone vào thư mục cụ thể
```powershell
# Tạo thư mục và clone vào
mkdir C:\Projects
cd C:\Projects
git clone https://github.com/nguyennmanhninh/Trello.git StudentManagementSystem
cd StudentManagementSystem
```

---

## 🗄️ BƯỚC 2: Setup Database

### Option A: Dùng SQL Server (Khuyên dùng)

**1. Kiểm tra SQL Server:**
```powershell
# Check SQL Server đã chạy chưa
Get-Service MSSQLSERVER
# Hoặc
Get-Service MSSQL*
```

**2. Tạo Database:**

Mở **SQL Server Management Studio (SSMS)** hoặc **Azure Data Studio**, chạy:

```sql
-- Tạo database
CREATE DATABASE StudentManagementDB;
GO

-- Kiểm tra
USE StudentManagementDB;
GO
```

**3. Chạy SQL scripts:**

Có 2 file SQL quan trọng trong project:
- `FULL_DATABASE_SETUP.sql` - Tạo tables
- `INSERT_SAMPLE_DATA.sql` - Thêm dữ liệu mẫu

```sql
-- Trong SSMS, File > Open > File...
-- Chọn và chạy lần lượt:
-- 1. FULL_DATABASE_SETUP.sql
-- 2. INSERT_SAMPLE_DATA.sql
```

**Hoặc dùng PowerShell:**
```powershell
# Import script tự động
.\ImportSampleData.ps1
```

### Option B: Dùng LocalDB (Đơn giản hơn)

```powershell
# Kiểm tra LocalDB
sqllocaldb info

# Tạo instance nếu chưa có
sqllocaldb create MSSQLLocalDB
sqllocaldb start MSSQLLocalDB

# Connection string sẽ là:
# Server=(localdb)\\MSSQLLocalDB;Database=StudentManagementDB;Trusted_Connection=True;
```

---

## ⚙️ BƯỚC 3: Cấu Hình Project

### 1. Update Connection String

Mở file `appsettings.Development.json`:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=.\\SQLEXPRESS;Database=StudentManagementDB;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}
```

**Thay đổi theo SQL Server của bạn:**

- **SQL Server thường:** `Server=.\\SQLEXPRESS;...`
- **SQL Server named instance:** `Server=.\\TÊN_INSTANCE;...`
- **LocalDB:** `Server=(localdb)\\MSSQLLocalDB;...`
- **SQL Server Authentication:** `Server=.;Database=StudentManagementDB;User Id=sa;Password=YourPassword;TrustServerCertificate=True;`

### 2. Cấu hình Gemini API (Cho AI Chatbot)

Trong `appsettings.json`:

```json
{
  "Gemini": {
    "ApiKeys": [
      "YOUR_GEMINI_API_KEY_1",
      "YOUR_GEMINI_API_KEY_2",
      "YOUR_GEMINI_API_KEY_3"
    ]
  }
}
```

**Lấy Gemini API Key miễn phí:**
1. Truy cập: https://makersuite.google.com/app/apikey
2. Login Google account
3. Click "Create API Key"
4. Copy key và paste vào config

**Lưu ý:** Miễn phí 15 requests/phút/key. Dùng 3 keys = 45 requests/phút!

---

## 🎯 BƯỚC 4: Restore Dependencies

### 1. Restore Backend (.NET)

```powershell
# Restore NuGet packages
dotnet restore

# Build project
dotnet build
```

### 2. Restore Frontend (Angular)

```powershell
# Vào thư mục ClientApp
cd ClientApp

# Install NPM packages
npm install

# Về thư mục gốc
cd ..
```

**Lưu ý:** `npm install` có thể mất 2-5 phút!

---

## 🚀 BƯỚC 5: Chạy Project

### Option 1: Chạy Backend và Frontend cùng lúc (Khuyên dùng)

```powershell
# Chạy cả Backend + Frontend
dotnet run
```

Sau khi chạy:
- Backend: http://localhost:5298
- Frontend: Tự động mở hoặc http://localhost:4200

### Option 2: Chạy riêng Backend và Frontend

**Terminal 1 - Backend:**
```powershell
dotnet run
# Backend chạy tại: http://localhost:5298
```

**Terminal 2 - Frontend (terminal riêng):**
```powershell
cd ClientApp
npm start
# Frontend chạy tại: http://localhost:4200
```

---

## 🧪 BƯỚC 6: Test và Login

### 1. Mở Browser

Truy cập:
- **Angular app:** http://localhost:4200
- **Backend API:** http://localhost:5298/api/swagger

### 2. Test Login

**Tài khoản mẫu** (nếu đã import sample data):

| Username | Password | Role    |
|----------|----------|---------|
| admin    | admin123 | Admin   |
| gv001    | gv001    | Teacher |
| sv001    | sv001    | Student |

### 3. Test AI Chatbot

1. Login với bất kỳ account nào
2. Click icon chat (bottom right)
3. Hỏi: "Làm sao để thêm sinh viên?"
4. Xem AI trả lời với context từ codebase!

---

## 🐛 Xử Lý Lỗi Thường Gặp

### Lỗi 1: Cannot connect to SQL Server

```
❌ Error: A network-related or instance-specific error occurred...
```

**Fix:**
```powershell
# Kiểm tra SQL Server đang chạy
Get-Service MSSQLSERVER

# Start SQL Server nếu chưa chạy
Start-Service MSSQLSERVER

# Hoặc dùng SQL Server Configuration Manager
```

### Lỗi 2: Database không tồn tại

```
❌ Error: Cannot open database "StudentManagementDB"
```

**Fix:**
```sql
-- Tạo database trong SSMS
CREATE DATABASE StudentManagementDB;
GO

-- Chạy FULL_DATABASE_SETUP.sql
```

### Lỗi 3: Port 5298 đã được sử dụng

```
❌ Error: Failed to bind to address http://localhost:5298
```

**Fix:**
```powershell
# Đổi port trong launchSettings.json
# Hoặc kill process đang dùng port 5298
netstat -ano | findstr :5298
taskkill /PID <PID_NUMBER> /F
```

### Lỗi 4: npm install bị lỗi

```
❌ Error: npm ERR! code ELIFECYCLE
```

**Fix:**
```powershell
# Xóa node_modules và package-lock.json
cd ClientApp
Remove-Item node_modules -Recurse -Force
Remove-Item package-lock.json -Force

# Install lại
npm cache clean --force
npm install
```

### Lỗi 5: Angular không compile

```
❌ Error: Error: src/app/...component.ts has errors
```

**Fix:**
```powershell
cd ClientApp

# Xóa cache Angular
Remove-Item .angular -Recurse -Force

# Build lại
npm run build
```

### Lỗi 6: Gemini API không hoạt động

```
❌ Error: Gemini API rate limit exceeded
```

**Fix:**
```json
// Thêm nhiều API keys trong appsettings.json
{
  "Gemini": {
    "ApiKeys": [
      "KEY_1",
      "KEY_2",
      "KEY_3"  // Tạo thêm keys miễn phí
    ]
  }
}
```

---

## 📚 Cấu Trúc Project Sau Khi Clone

```
StudentManagementSystem/
├── Controllers/              # API Controllers
│   ├── AccountController.cs
│   ├── StudentsController.cs
│   ├── TeachersController.cs
│   └── API/
│       └── ChatController.cs # AI Chatbot API
├── Services/
│   ├── RagService.cs        # RAG pipeline
│   ├── CodebaseScanner.cs   # 📂 PHASE 1: Full codebase scanning
│   ├── AuthService.cs
│   └── ExportService.cs
├── Models/                  # Data models
├── Data/
│   └── ApplicationDbContext.cs
├── ClientApp/               # Angular 17 frontend
│   ├── src/
│   │   └── app/
│   │       ├── components/
│   │       │   ├── ai-rag-chat/  # AI Chatbot UI
│   │       │   ├── students/
│   │       │   ├── teachers/
│   │       │   └── dashboard/
│   │       └── services/
│   ├── package.json
│   └── angular.json
├── appsettings.json         # ⚙️ Cấu hình chính
├── appsettings.Development.json
├── Program.cs
├── FULL_DATABASE_SETUP.sql  # 🗄️ Database schema
├── INSERT_SAMPLE_DATA.sql   # 📊 Sample data
└── README.md
```

---

## 🎯 Checklist Sau Khi Clone

- [ ] Đã clone project từ GitHub
- [ ] Đã cài .NET 8 SDK
- [ ] Đã cài Node.js 18+
- [ ] Đã cài SQL Server hoặc LocalDB
- [ ] Đã tạo database `StudentManagementDB`
- [ ] Đã chạy `FULL_DATABASE_SETUP.sql`
- [ ] Đã chạy `INSERT_SAMPLE_DATA.sql`
- [ ] Đã update Connection String trong `appsettings.Development.json`
- [ ] Đã thêm Gemini API Keys (optional - cho AI chatbot)
- [ ] Đã chạy `dotnet restore`
- [ ] Đã chạy `npm install` trong `ClientApp/`
- [ ] Đã chạy `dotnet build` thành công
- [ ] Đã chạy `dotnet run` và mở được http://localhost:5298
- [ ] Đã test login với account mẫu
- [ ] Đã test AI chatbot (nếu có API key)

---

## 🚀 Quick Start (TL;DR)

```powershell
# Clone project
git clone https://github.com/nguyennmanhninh/Trello.git
cd Trello

# Setup database (trong SSMS - chạy 2 file SQL)
# 1. FULL_DATABASE_SETUP.sql
# 2. INSERT_SAMPLE_DATA.sql

# Update appsettings.Development.json với Connection String của bạn

# Restore dependencies
dotnet restore
cd ClientApp
npm install
cd ..

# Chạy project
dotnet run

# Mở browser: http://localhost:5298
# Login: admin / admin123
```

---

## 📞 Hỗ Trợ

**Nếu gặp vấn đề:**
1. Check lại tất cả bước trong checklist
2. Xem phần "Xử Lý Lỗi Thường Gặp" phía trên
3. Check console logs (Backend + Frontend)
4. Đọc file README.md và SETUP_GUIDE.md trong project

**Documentation đầy đủ:**
- `README.md` - Tổng quan project
- `SETUP_GUIDE.md` - Hướng dẫn setup chi tiết
- `AI_CHATBOT_README.md` - Hướng dẫn AI chatbot
- `PHASE1_QUICK_REFERENCE.md` - Phase 1 features

---

## ✨ Tính Năng Chính

### 1. Quản Lý Sinh Viên
- ✅ CRUD sinh viên (Admin, Teacher)
- ✅ Phân quyền theo role
- ✅ Export Excel/PDF
- ✅ Tìm kiếm, lọc, phân trang

### 2. Quản Lý Giáo Viên
- ✅ CRUD giáo viên (Admin only)
- ✅ Gán giáo viên chủ nhiệm
- ✅ Phân công môn học

### 3. Quản Lý Lớp & Khóa Học
- ✅ Tạo lớp, phân khoa
- ✅ Thêm môn học
- ✅ Gán giảng viên

### 4. Quản Lý Điểm
- ✅ Nhập điểm (Teacher)
- ✅ Xem điểm (Student)
- ✅ Phân loại tự động (Xuất sắc, Giỏi, Khá, etc.)

### 5. Dashboard & Thống Kê
- ✅ Chart.js visualizations
- ✅ Thống kê theo khoa
- ✅ Top sinh viên
- ✅ Báo cáo chi tiết

### 6. AI RAG Chatbot 🤖✨
- ✅ **Phase 1: Full Codebase Scanning** (NEW!)
  - Scan 300-400 files trong project
  - Vietnamese → English keyword mapping
  - Smart relevance scoring
  - 5-minute file cache
- ✅ Google Gemini integration (FREE!)
- ✅ Response caching (1 hour TTL)
- ✅ API key rotation (3 keys = 45 requests/min)
- ✅ Follow-up questions
- ✅ Code syntax highlighting
- ✅ Source code references

---

**🎉 Chúc bạn setup thành công và coding vui vẻ! 🚀**
