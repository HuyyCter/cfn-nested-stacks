# Worklog: Infrastructure as Code với AWS CloudFormation Nested Stacks

> **Môn:** Cloud Computing, đợt 2, HK1 2026-2027
> **Yêu cầu:** mỗi sinh viên ≥ 8 giờ/tuần, ghi rõ vai trò, số giờ, việc đã làm và phần có AI hỗ trợ.

---

## Thành viên nhóm

| Ký hiệu | Họ tên | MSSV | Vai trò chính |
|---|---|---|---|
| SV A | | | Network, Compute, Automation (scripts) |
| SV B | | | Security, Database, Monitoring, Docs |

---

## Cách ghi worklog

1. **Cuối mỗi buổi**, ai làm thì người đó thêm 1 dòng vào bảng **Nhật ký chi tiết** của tuần đó. Không để dồn đến cuối tuần.
2. Cột **US** ghi mã User Story trong `project-backlog.md`, ví dụ `US-2.1`. Việc không thuộc US nào thì ghi `Khác`.
3. Cột **Giờ** ghi số giờ thực tế, làm tròn 0.5 (vd `1.5`).
4. Cột **AI hỗ trợ** ghi `Không`, hoặc ghi rõ công cụ + phần được hỗ trợ (vd `Claude: sinh khung UserData, tự sửa lại phần IMDSv2`).
5. Cột **Bằng chứng** ghi mã commit (7 ký tự đầu) hoặc tên file ảnh trong `evidence/`.
6. **Cuối tuần**, tổng hợp giờ vào bảng **Tổng kết tuần** (đúng mẫu đề bài yêu cầu) và điền phần **Kết quả & vướng mắc**.

**Ví dụ một dòng nhật ký:**

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 02/12 | A | US-2.1 | Viết VPC, 4 subnet, IGW trong `network.yaml`; chạy cfn-lint sạch lỗi | 3 | Claude: giải thích `!GetAZs`, tự viết template | `a1b2c3d` |

---

## Tuần 1 (dd/mm – dd/mm): Nền tảng & Network

### Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| | | | | | | |

### Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| SV A | | | |
| SV B | | | |

### Kết quả & vướng mắc
- **US đã xong:**
- **US chưa xong / chuyển sang tuần sau:**
- **Vướng mắc & cách xử lý:**
- **Kế hoạch tuần sau:**

---

## Tuần 2 (dd/mm – dd/mm): Các child template + Parent

### Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| | | | | | | |

### Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| SV A | | | |
| SV B | | | |

### Kết quả & vướng mắc
- **US đã xong:**
- **US chưa xong / chuyển sang tuần sau:**
- **Vướng mắc & cách xử lý:**
- **Kế hoạch tuần sau:**

---

## Tuần 3 (dd/mm – dd/mm): Tích hợp, Monitoring, Multi-region, Change Management

### Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| | | | | | | |

### Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| SV A | | | |
| SV B | | | |

### Kết quả & vướng mắc
- **US đã xong:**
- **US chưa xong / chuyển sang tuần sau:**
- **Vướng mắc & cách xử lý:**
- **Kế hoạch tuần sau:**

---

## Tuần 4 (dd/mm – dd/mm): Kiểm thử tổng thể, Tài liệu, Bàn giao

### Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| | | | | | | |

### Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| SV A | | | |
| SV B | | | |

### Kết quả & vướng mắc
- **US đã xong:**
- **US chưa xong:**
- **Vướng mắc & cách xử lý:**

---

## Tổng hợp 4 tuần

| Sinh viên | Tuần 1 | Tuần 2 | Tuần 3 | Tuần 4 | Tổng giờ |
|---|---|---|---|---|---|
| SV A | | | | | |
| SV B | | | | | |

## Tổng hợp phần có AI hỗ trợ

> Điền ở tuần 4, gom từ cột "AI hỗ trợ" của 4 tuần. Phần này dùng trực tiếp cho mục "AI disclosure" trong báo cáo.

| Thành phần | Công cụ AI | AI hỗ trợ phần nào | Nhóm tự làm / chỉnh sửa phần nào |
|---|---|---|---|
| | | | |