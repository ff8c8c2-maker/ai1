# Debug Mode Usage Guide - Quick Start

## 🎯 Mục đích

Tài liệu này hướng dẫn nhanh cách sử dụng **Debug Mode** trong Student Management System để debug lỗi CRUD operations.

---

## 🚀 Quick Start (3 bước)

### Bước 1: Bật Debug Mode

Mở browser console (F12) và chạy:

```javascript
enableDebug();
```

**Output:**
```
🐛 Debug mode enabled. Errors will trigger debugger breakpoint.
```

### Bước 2: Thử nghiệm lỗi

Trong ứng dụng, thực hiện các thao tác có thể gây lỗi:

- ✏️ Thêm sinh viên với mã SV đã tồn tại
- 🗑️ Xóa sinh viên có điểm
- 📶 Ngắt kết nối mạng rồi load danh sách
- 📝 Nhập dữ liệu không hợp lệ (VD: số điện thoại có chữ)

### Bước 3: Debug tại breakpoint

Khi có lỗi:
1. **Code tự động dừng** tại dòng `debugger;` trong ErrorHandler
2. **Console hiển thị** thông tin lỗi chi tiết với màu đỏ
3. **Inspect variables** trong Debugger panel của browser

---

## 📊 Console Commands Reference

| Command | Mục đích | Output |
|---------|----------|--------|
| `enableDebug()` | Bật breakpoint tự động | 🐛 Debug mode enabled |
| `disableDebug()` | Tắt breakpoint | 🐛 Debug mode disabled |
| `getErrors()` | Xem lịch sử 10 lỗi gần nhất | Array of ErrorDetails |
| `clearErrors()` | Xóa lịch sử lỗi | 🗑️ All stored errors cleared |

---

## 🔍 Error Details Structure

Mỗi lỗi được log với thông tin sau:

```typescript
{
  message: "Mã sinh viên đã tồn tại",           // User-friendly message
  statusCode: 400,                               // HTTP status
  endpoint: "/api/students",                     // API endpoint
  method: "POST",                                // HTTP method
  componentName: "StudentsComponent",            // Component gây lỗi
  operationType: "CREATE",                       // CREATE/READ/UPDATE/DELETE/EXPORT
  timestamp: "2024-01-15T10:30:45.123Z",        // Thời gian
  requestData: { studentId: "SV001", ... },     // Request payload
  stackTrace: "HttpErrorResponse {...}"         // Stack trace
}
```

---

## 📝 Console Output Examples

### Success Operation
```
✅ SUCCESS: CREATE - StudentsComponent
Loaded 25 students (Page 1/3)
{ totalCount: 73, queryParams: {...} }
```

### Error Operation (với debug mode enabled)
```
🔴 ERROR: CREATE - StudentsComponent
├─ Message: Mã sinh viên đã tồn tại
├─ Status: 400 (Bad Request)
├─ Endpoint: /api/students
├─ Method: POST
├─ Timestamp: 2024-01-15T10:30:45.123Z
├─ Request Data: { studentId: 'SV001', fullName: 'Nguyễn Văn A', ... }
└─ Stack: HttpErrorResponse {...}

⏸️ [Debugger paused at line 45 in error-handler.util.ts]
```

---

## 🧪 Testing Scenarios

### Scenario 1: Duplicate StudentId

**Steps:**
1. `enableDebug()`
2. Thêm sinh viên mới với StudentId = "SV001" (đã tồn tại)
3. Click "Lưu"

**Expected:**
- ⏸️ Debugger dừng tại ErrorHandler
- 🔴 Console log màu đỏ
- 📊 Error details hiển thị: statusCode 400, message "Mã sinh viên đã tồn tại"

### Scenario 2: Network Error

**Steps:**
1. `enableDebug()`
2. Mở DevTools → Network tab → Chọn "Offline"
3. Load danh sách sinh viên

**Expected:**
- ⏸️ Debugger dừng
- 🔴 Console: "Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng."
- 📊 statusCode = 0 (network error)

### Scenario 3: Validation Error

**Steps:**
1. `enableDebug()`
2. Thêm sinh viên mới, để trống "Họ tên"
3. Click "Lưu"

**Expected:**
- ⏸️ Debugger dừng
- 🔴 Console: "Họ tên là bắt buộc"
- 📊 requestData contains invalid data

---

## 🔧 Advanced Usage

### Analyze Error Patterns

```javascript
// Get all errors
const errors = getErrors();

// Filter by operation type
const createErrors = errors.filter(e => e.operationType === 'CREATE');
console.log('CREATE errors:', createErrors.length);

// Filter by component
const studentErrors = errors.filter(e => e.componentName === 'StudentsComponent');
console.log('Students component errors:', studentErrors);

// Find 404 errors
const notFoundErrors = errors.filter(e => e.statusCode === 404);
console.log('Not found errors:', notFoundErrors);
```

### Export Error Report

```javascript
// Get errors as JSON
const errors = getErrors();
const report = JSON.stringify(errors, null, 2);

// Copy to clipboard (in console)
copy(report);

// Or download as file
const blob = new Blob([report], { type: 'application/json' });
const url = URL.createObjectURL(blob);
const a = document.createElement('a');
a.href = url;
a.download = `error-report-${Date.now()}.json`;
a.click();
```

---

## 💡 Tips & Best Practices

### Development Phase
✅ **Enable debug mode** khi phát triển feature mới:
```javascript
enableDebug();
```

✅ **Check errors** sau mỗi test run:
```javascript
getErrors();
```

### Production Debugging
✅ **Tạm thời enable** để reproduce bug:
```javascript
enableDebug();
// Reproduce bug
getErrors();  // Capture error details
disableDebug();
```

✅ **Export error report** để gửi cho developer:
```javascript
copy(JSON.stringify(getErrors(), null, 2));
```

### Performance
❌ **DON'T leave debug mode enabled** trong production lâu dài  
❌ **DON'T commit** code với `enableDebug()` trong source

---

## 📚 Related Documentation

- [ERROR_HANDLING_IMPLEMENTATION.md](./ERROR_HANDLING_IMPLEMENTATION.md) - Full implementation guide
- [AI Development Guide](../copilot-instructions.md) - Project guidelines
- [Chrome DevTools Debugging](https://developer.chrome.com/docs/devtools/javascript/) - Official docs

---

## 🆘 Troubleshooting

### Q: enableDebug() không hoạt động
**A:** Reload lại trang, ErrorHandler utility có thể chưa được load

### Q: getErrors() trả về empty array
**A:** Chưa có lỗi nào xảy ra hoặc đã clear history, thử trigger một lỗi

### Q: Debugger không pause
**A:** 
1. Check DevTools đã mở chưa (F12)
2. Verify debug mode: `localStorage.getItem('DEBUG_MODE')` should return "true"
3. Check "Disable breakpoints" trong DevTools không được bật

### Q: Console output không có màu
**A:** Một số browser console không support styled console.log, nhưng breakpoint vẫn hoạt động

---

**Last Updated**: 2024-01-15  
**Version**: 1.0  
**Status**: ✅ Active (Students & Teachers components)
