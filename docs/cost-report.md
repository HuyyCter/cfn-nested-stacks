# Cost Report: Báo cáo chi phí

> **Mục đích:** ghi lại budget Learner Lab đã dùng và chứng minh nhóm có ý thức tối ưu chi phí.
>
> **Cách dùng:**
> - **Phần 1–2:** ghi **trong suốt 4 tuần**, mỗi buổi 1 dòng.
> - **Phần 3–6:** viết ở **tuần 4**, dựa trên số liệu đã ghi.
>
> Learner Lab chỉ hiện **budget còn lại** tại thời điểm xem (góc trên trang Learner Lab, mục "Used $x of $y"), không có lịch sử từng buổi. Vì vậy phải tự ghi lúc **bắt đầu** và **kết thúc** mỗi buổi.

---

## 1. Thông tin budget ban đầu

| Mục | SV A | SV B |
|---|---|---|
| Tổng budget được cấp | $ | $ |
| Budget đã dùng trước khi bắt đầu project | $ | $ |
| Ngày bắt đầu ghi | | |

> Mỗi sinh viên có Learner Lab (và budget) riêng. Ai deploy trên lab của mình thì ghi vào cột của mình.

---

## 2. Nhật ký chi phí theo buổi

| Ngày | SV | Region | Used đầu buổi | Used cuối buổi | Chi trong buổi | Resource đã chạy | Thời gian chạy | Đã xóa stack? | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| | | | $ | $ | $ | | | ☐ | |

**Ví dụ:**

| Ngày | SV | Region | Used đầu buổi | Used cuối buổi | Chi trong buổi | Resource đã chạy | Thời gian chạy | Đã xóa stack? | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| 05/12 | A | us-east-1 | $3.20 | $3.45 | $0.25 | Full stack (EC2 t3.micro + RDS db.t3.micro) | ~2h | ☑ | Test nested stack lần đầu |

> Budget Learner Lab thường cập nhật **trễ vài giờ** so với thực tế. Nếu "Used cuối buổi" chưa đổi, ghi lại số đó ở đầu buổi sau.

---

## 3. Tổng kết chi phí *(tuần 4)*

| Mục | SV A | SV B | Tổng nhóm |
|---|---|---|---|
| Tổng đã dùng cho project | $ | $ | $ |
| Số buổi deploy | | | |
| Chi phí trung bình / buổi | $ | $ | $ |
| Buổi tốn nhiều nhất (ngày + lý do) | | | |

**Ảnh bằng chứng:** `evidence/tuan-4/US-11.2_budget-used_<sv>.png` (thấy rõ budget đã dùng + thời gian)

---

## 4. Các quyết định tiết kiệm chi phí *(tuần 4)*

| Quyết định | Thay vì | Lý do / ước tính tiết kiệm |
|---|---|---|
| Không dùng NAT Gateway | NAT Gateway cho private subnet | |
| EC2 `t3.micro` | Instance lớn hơn | |
| RDS `db.t3.micro`, Single-AZ ở `dev` | Multi-AZ mọi lúc | |
| EBS gp3, dung lượng nhỏ | Volume lớn / io1 | |
| RDS không giữ backup, không tạo snapshot khi xóa | Snapshot mặc định khi xóa stack | |
| Xóa stack sau mỗi buổi | Để resource chạy qua đêm | |
| | | |

---

## 5. Sự cố chi phí *(nếu có)*

Ghi lại các lần lỡ để resource chạy lâu, quên xóa, snapshot sót... và cách xử lý. Phần này thể hiện nhóm có theo dõi thật, không bắt buộc phải có sự cố.

| Ngày | Sự cố | Ảnh hưởng ($) | Cách xử lý / phòng tránh |
|---|---|---|---|
| | | | |

---

## 6. Kiểm tra dọn sạch cuối đợt *(tuần 4)*

Sau khi xóa stack lần cuối, kiểm tra **từng region** không còn resource tính tiền:

| Resource | us-east-1 | us-west-2 |
|---|---|---|
| CloudFormation stack (parent + nested) | ☐ | ☐ |
| EC2 instance | ☐ | ☐ |
| EBS volume | ☐ | ☐ |
| Elastic IP | ☐ | ☐ |
| RDS instance | ☐ | ☐ |
| RDS snapshot (manual + automated) | ☐ | ☐ |
| VPC do stack tạo | ☐ | ☐ |
| CloudWatch Alarm | ☐ | ☐ |
| S3 bucket template *(giữ lại hay xóa — ghi rõ)* | ☐ | ☐ |

**Ảnh bằng chứng:** `evidence/tuan-4/US-9.2_cleanup_<region>.png`