# 📘 HƯỚNG DẪN QUY TRÌNH SỬ DỤNG HỆ THỐNG

## 🎯 **Quy trình thêm dữ liệu đúng thứ tự**

### **Nguyên tắc:** Phải tạo dữ liệu theo thứ tự phụ thuộc (Dependencies)

```
┌─────────────────────────────────────────────────────────┐
│  BƯỚC 1: DEPARTMENT (Khoa)                              │
│  ├─ Không phụ thuộc vào bảng nào                        │
│  └─ Tạo trước tiên                                      │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  BƯỚC 2: TEACHER (Giáo viên)                            │
│  ├─ Phụ thuộc: Department                               │
│  └─ Phải chọn Khoa khi tạo giáo viên                    │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  BƯỚC 3: CLASS (Lớp học)                                │
│  ├─ Phụ thuộc: Department + Teacher                     │
│  └─ Phải chọn Khoa và Giáo viên chủ nhiệm               │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  BƯỚC 4: COURSE (Môn học)                               │
│  ├─ Phụ thuộc: Department + Teacher                     │
│  └─ Phải chọn Khoa và Giảng viên phụ trách              │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  BƯỚC 5: STUDENT (Sinh viên)                            │
│  ├─ Phụ thuộc: Class                                    │
│  └─ Phải chọn Lớp học                                   │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  BƯỚC 6: GRADE (Điểm)                                   │
│  ├─ Phụ thuộc: Student + Course                         │
│  └─ Phải có sinh viên và môn học                        │
└─────────────────────────────────────────────────────────┘
```

---

## 📋 **CHI TIẾT TỪNG BƯỚC**

### **BƯỚC 1: Thêm Khoa (Department)** 🏢

**Trang:** Quản Lý Khoa  
**Thông tin cần điền:**
- ✅ Mã Khoa (VD: DEPT001)
- ✅ Tên Khoa (VD: Công nghệ thông tin)
- ✅ Mã Khoa (Code) (VD: CNTT)

**Lưu ý:**
- Không phụ thuộc vào bảng nào khác
- Tạo trước tiên
- Mã Khoa phải duy nhất

**Ví dụ:**
```
Mã Khoa:    DEPT001
Tên Khoa:   Công nghệ thông tin
Code:       CNTT
```

---

### **BƯỚC 2: Thêm Giáo Viên (Teacher)** 👨‍🏫

**Trang:** Quản Lý Giáo Viên  
**Thông tin cần điền:**
- ✅ Mã Giáo Viên (VD: GV001)
- ✅ Họ và Tên
- ✅ Ngày Sinh
- ✅ Giới Tính
- ✅ Số Điện Thoại
- ✅ Địa Chỉ
- ✅ **Khoa** ⚠️ **BẮT BUỘC CHỌN**
- ✅ Tên Đăng Nhập
- ✅ Mật Khẩu

**Lưu ý:**
- ⚠️ **PHẢI CHỌN KHOA** trước khi lưu
- Nếu chưa có khoa → Quay lại Bước 1 tạo khoa trước
- Username phải duy nhất

**Ví dụ:**
```
Mã GV:      GV001
Họ tên:     Nguyễn Văn A
Ngày sinh:  01/01/1985
Giới tính:  Nam
SĐT:        0123456789
Địa chỉ:    Hà Nội
Khoa:       DEPT001 - Công nghệ thông tin  ⚠️ QUAN TRỌNG
Username:   gv001
Password:   ********
```

---

### **BƯỚC 3: Thêm Lớp Học (Class)** 🏫

**Trang:** Quản Lý Lớp Học  
**Thông tin cần điền:**
- ✅ Mã Lớp (VD: CL001)
- ✅ Tên Lớp (VD: Công nghệ thông tin K65)
- ✅ **Khoa** ⚠️ **CHỌN TRƯỚC**
- ✅ **Giáo Viên Chủ Nhiệm** ⚠️ **CHỌN SAU**

**Quy trình:**
1. Chọn Khoa từ dropdown
2. Hệ thống tự động filter danh sách Giáo viên thuộc khoa đó
3. Chọn Giáo viên chủ nhiệm
4. Lưu

**Lưu ý:**
- ⚠️ **PHẢI CHỌN KHOA TRƯỚC** → Dropdown giáo viên mới hiển thị
- Nếu dropdown Giáo viên rỗng sau khi chọn khoa:
  - ❌ **Nghĩa là chưa có giáo viên nào trong khoa này**
  - ✅ **Giải pháp:** Quay lại Bước 2, thêm giáo viên cho khoa đó
- Giáo viên chủ nhiệm PHẢI thuộc cùng khoa với lớp học

**Ví dụ:**
```
Mã Lớp:     CL001
Tên Lớp:    Công nghệ thông tin K65

Bước 1: Chọn Khoa
    → DEPT001 - Công nghệ thông tin

Bước 2: Hệ thống hiển thị giáo viên
    → GV001 - Nguyễn Văn A (thuộc DEPT001)
    → GV002 - Trần Thị B (thuộc DEPT001)
    
Bước 3: Chọn GVCN
    → GV001 - Nguyễn Văn A
```

**Trường hợp lỗi thường gặp:**

❌ **Lỗi 1: Dropdown Giáo viên bị rỗng**
```
Bước 1: Chọn Khoa → DEPT002 - Kinh tế
Bước 2: Dropdown GVCN → Rỗng (không có giáo viên nào)

→ Nguyên nhân: Chưa có giáo viên thuộc khoa DEPT002
→ Giải pháp: 
   1. Đóng modal "Thêm Lớp Học"
   2. Vào "Quản Lý Giáo Viên"
   3. Thêm giáo viên mới với Khoa = DEPT002
   4. Quay lại thêm lớp học
```

❌ **Lỗi 2: Chọn sai giáo viên khác khoa**
```
Lớp học: CL001 - Khoa CNTT (DEPT001)
GVCN:    GV005 - Khoa Kinh tế (DEPT002)  ❌ SAI

→ Hệ thống đã filter tự động, không thể chọn sai
```

---

### **BƯỚC 4: Thêm Môn Học (Course)** 📚

**Trang:** Quản Lý Môn Học  
**Thông tin cần điền:**
- ✅ Mã Môn Học (VD: CS101)
- ✅ Tên Môn Học (VD: Lập trình C++)
- ✅ Số Tín Chỉ (1-10)
- ✅ **Khoa** ⚠️ **CHỌN TRƯỚC**
- ✅ **Giảng Viên** ⚠️ **CHỌN SAU**

**Quy trình:** (Tương tự Lớp Học)
1. Chọn Khoa
2. Hệ thống filter Giảng viên thuộc khoa
3. Chọn Giảng viên phụ trách
4. Lưu

**Lưu ý:**
- Giảng viên PHẢI thuộc cùng khoa với môn học
- Số tín chỉ: 1-10

---

### **BƯỚC 5: Thêm Sinh Viên (Student)** 🎓

**Trang:** Quản Lý Sinh Viên  
**Thông tin cần điền:**
- ✅ Mã Sinh Viên (VD: SV001)
- ✅ Họ và Tên
- ✅ Ngày Sinh
- ✅ Giới Tính
- ✅ Số Điện Thoại
- ✅ Địa Chỉ
- ✅ **Lớp Học** ⚠️ **BẮT BUỘC**
- ✅ Tên Đăng Nhập
- ✅ Mật Khẩu

**Lưu ý:**
- PHẢI chọn lớp học (đã tạo ở Bước 3)
- Nếu không có lớp học → Quay lại Bước 3

---

### **BƯỚC 6: Thêm Điểm (Grade)** 📊

**Trang:** Quản Lý Điểm  
**Thông tin cần điền:**
- ✅ **Sinh Viên** ⚠️
- ✅ **Môn Học** ⚠️
- ✅ Điểm (0-10)
- ✅ Xếp loại (tự động)

**Lưu ý:**
- PHẢI có sinh viên (Bước 5) và môn học (Bước 4)
- Một sinh viên chỉ có 1 điểm cho 1 môn học

---

## 🐛 **XỬ LÝ LỖI THƯỜNG GẶP**

### ❌ **"Không có giáo viên nào trong khoa này!"**

**Nguyên nhân:**
- Chưa có giáo viên thuộc khoa bạn chọn
- Hoặc giáo viên chưa được gán khoa

**Giải pháp:**
1. Mở trang **Quản Lý Giáo Viên**
2. Kiểm tra giáo viên có thuộc khoa không
3. Nếu chưa có:
   - Nhấn **Thêm Giáo Viên**
   - Điền thông tin
   - ⚠️ **CHỌN KHOA** (quan trọng!)
   - Lưu
4. Quay lại trang Lớp Học và thử lại

---

### ❌ **"Dropdown Giáo viên bị disable"**

**Nguyên nhân:**
- Chưa chọn Khoa

**Giải pháp:**
- Chọn Khoa trước → Dropdown Giáo viên sẽ tự động enable

---

### ❌ **"Không thể xóa giáo viên"**

**Nguyên nhân:**
- Giáo viên đang được gán cho lớp học hoặc môn học

**Giải pháp:**
1. Xóa tất cả lớp học của giáo viên đó
2. Xóa tất cả môn học của giáo viên đó
3. Sau đó mới xóa giáo viên

---

## 🔍 **DEBUG MODE - Dành cho Developer**

Nếu gặp lỗi khi chọn Khoa/Giáo viên:

1. Mở **DevTools** (F12)
2. Chuyển sang tab **Console**
3. Chọn Khoa trong form
4. Xem log:

```javascript
🔍 Filtering teachers for department: DEPT001
📋 All teachers: [
  { id: 'GV001', name: 'Nguyễn Văn A', deptId: 'DEPT001' },
  { id: 'GV002', name: 'Trần Thị B', deptId: 'DEPT002' },
  { id: 'GV003', name: 'Lê Văn C', deptId: 'DEPT001' }
]
✅ Filtered teachers: [
  { id: 'GV001', name: 'Nguyễn Văn A', deptId: 'DEPT001' },
  { id: 'GV003', name: 'Lê Văn C', deptId: 'DEPT001' }
]
```

Nếu **Filtered teachers** rỗng → Không có giáo viên thuộc khoa đó

---

## 📊 **RELATIONSHIP DIAGRAM**

```
Department (Khoa)
    ↓
    ├─→ Teacher (Giáo viên) ─→ Classes (GVCN)
    │                      └─→ Courses (Giảng viên)
    │
    ├─→ Class (Lớp học) ─→ Student (Sinh viên)
    │
    └─→ Course (Môn học) ─→ Grade (Điểm) ←─ Student
```

**Quy tắc:**
- ⚠️ **Không thể xóa Department** nếu còn Teacher/Class/Course
- ⚠️ **Không thể xóa Teacher** nếu còn làm GVCN hoặc giảng viên môn học
- ⚠️ **Không thể xóa Class** nếu còn Student
- ⚠️ **Không thể xóa Student** nếu còn Grade
- ⚠️ **Không thể xóa Course** nếu còn Grade

---

## ✅ **CHECKLIST TRƯỚC KHI THÊM LỚP HỌC**

- [ ] Đã có Khoa trong hệ thống
- [ ] Đã có Giáo viên thuộc Khoa đó
- [ ] Kiểm tra Giáo viên có `DepartmentId` chính xác
- [ ] Mở DevTools console để xem log (nếu cần debug)

---

## 🆘 **HỖ TRỢ**

Nếu vẫn gặp vấn đề:
1. Mở DevTools Console (F12)
2. Nhấn `Ctrl + Shift + I` để reload trang
3. Chụp ảnh lỗi console và gửi cho admin
4. Báo cáo với đầy đủ thông tin:
   - Khoa đã chọn
   - Số lượng giáo viên trong danh sách
   - Log console

---

**Tài liệu được tạo:** 2025-01-03  
**Phiên bản:** 1.0  
**Dành cho:** Admin, Teacher (role-based access)
