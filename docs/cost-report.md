# Cost Report: Báo cáo chi phí
 
> **Mục đích:** ghi lại budget Learner Lab đã dùng và chứng minh nhóm có ý thức tối ưu chi phí.
>
> **Phạm vi:** cả nhóm. SV A dùng account `055229077662`, SV B dùng account `100065544572` (mỗi người một Learner Lab riêng). Số buổi deploy của SV A do nhóm trưởng ghi.
>
> **Nguồn số liệu:** Learner Lab chỉ hiện "Used $x of $y" tại thời điểm xem và không có lịch sử từng buổi. Số tiền thật trong báo cáo này lấy từ **Console home → Cost and usage** (Cost Explorer) của từng account, có ảnh bằng chứng kèm theo.
 
---
 
## 1. Thông tin budget ban đầu
 
| Mục | SV A | SV B |
|---|---|---|
| Account ID | `055229077662` | `100065544572` |
| Tổng budget được cấp | $50 | $50 |
| Budget đã dùng trước khi bắt đầu project | $0.00 (Used đầu buổi 09/12) | $0.00 (Used đầu buổi 09/12) |
| Ngày bắt đầu ghi | 09/12 (buổi đầu tiên có ghi nhận) | 09/12 (buổi đầu tiên có ghi nhận) |
 
> Mỗi sinh viên có Learner Lab (và budget) riêng. Ai deploy trên lab của mình thì ghi vào cột của mình.
 
---
 
## 2. Nhật ký chi phí theo buổi
 
SV B ghi "Used" trên trang Learner Lab ở đầu và cuối mỗi buổi. Ở cả 4 buổi, "Used đầu buổi" đều là $0.00, tức bộ đếm trên trang Lab bắt đầu lại từ 0 ở mỗi session, nên "Chi trong buổi" = Used cuối − Used đầu. Tổng 4 buổi: 0.01 + 0.01 + 0.01 + 0.02 = **US$0.05**, khớp với số tổng tháng 12 trên Cost Explorer ở mục 3. Nhật ký buổi của SV A do nhóm trưởng ghi riêng.
 
| Ngày | SV | Region | Used đầu buổi | Used cuối buổi | Chi trong buổi | Resource đã chạy | Đã xóa stack? | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| 09/12 | B | us-east-1 | $0.00 | $0.01 | $0.01 | `security-test` (2 Security Group) | ☑ | US-3.1 |
| 16/12 | B | us-east-1 | $0.00 | $0.01 | $0.01 | Stack `database` (RDS `db.t3.micro`) cùng 2 stack phụ thuộc là network và security (database cần subnet và DbSG nên phải có sẵn) | ☑ | US-4.1, US-4.2, không còn snapshot |
| 21/12 | B | us-east-1 | $0.00 | $0.01 | $0.01 | 3 stack (network, security, database): RDS `db.t3.micro` + CloudWatch Alarm | ☑ | US-7.2, đã kiểm tra alarm và snapshot rỗng |
| 24/12 | B | us-east-1 | $0.00 | $0.02 | $0.02 | Full nested stack `nested-stacks-dev`: VPC, 2 SG, RDS `db.t3.micro`, EC2 `t3.micro`, 2 alarm | ☑ | US-8.2, parent tạo lúc 19:57:03, compute xong 20:04:10 |
| [CẦN ĐIỀN: nhóm trưởng ghi] | A | us-east-1, us-west-2 | — | — | — | [CẦN ĐIỀN] | [CẦN ĐIỀN] | US-9.1, US-9.2 (deploy ở cả hai region, theo PR #12) |
 
> Budget Learner Lab thường cập nhật **trễ vài giờ** so với thực tế. Cost Explorer cũng có thể trễ đến khoảng một ngày.
 
---
 
## 3. Tổng kết chi phí *(tuần 4)*
 
| Mục | SV A | SV B | Tổng nhóm |
|---|---|---|---|
| Tổng đã dùng cho project (tháng 12/2026) | **US$0.10** (dự báo cuối tháng US$0.17) | **US$0.05** (dự báo cuối tháng US$0.06) | **≈ US$0.15** (dự báo ≈ US$0.23) |
| Số buổi deploy | [CẦN ĐIỀN: nhóm trưởng ghi] | 4 | [CẦN ĐIỀN] |
| Chi phí trung bình / buổi | [CẦN ĐIỀN] | ≈ US$0.0125 (= 0.05 ÷ 4) | [CẦN ĐIỀN] |
| Buổi tốn nhiều nhất (ngày + lý do) | [CẦN ĐIỀN: nhóm trưởng ghi]; dịch vụ tốn nhất theo Cost Explorer là **RDS** | **24/12 (US$0.02)**: chạy full nested stack gồm EC2, RDS, VPC; dịch vụ tốn nhất theo Cost Explorer là **RDS** | RDS |
 
**Chi tiết theo dịch vụ (tháng 12/2026):**
 
| Dịch vụ | SV A | SV B |
|---|---|---|
| Relational Database Service (RDS) | US$0.05 | US$0.04 |
| EC2 - Compute | US$0.03 | US$0.00 |
| Virtual Private Cloud | US$0.01 | US$0.00 |
| CloudWatch | US$0.00 | US$0.00 |
| EC2 - Other | US$0.00 | — |
| S3 | — | US$0.00 |
| Others | US$0.00 | US$0.00 |
| **Tổng tháng hiện tại** | **US$0.10** | **US$0.05** |
 
**Lưu ý đọc số liệu:**
- Số lấy từ Console home → Cost and usage của từng account, **đo ở hai thời điểm khác nhau** (SV B đo ngày 29/12/2026 lúc 20:46; SV A: [CẦN ĐIỀN: ngày giờ đo]), nên tổng nhóm chỉ là số gần đúng.
- Số này là tổng cả tháng 12 của cả account (mọi buổi test), không phải riêng một stack. Các tháng trước (cột tháng 8, 9 trong biểu đồ của SV A) là các lần dùng Lab khác, không tính vào project.
- Tổng các dòng dịch vụ có thể nhỏ hơn tổng tháng vì mỗi dòng được làm tròn (ví dụ SV A: 0.05 + 0.03 + 0.01 = 0.09, tổng 0.10).
- Các dòng US$0.00 là làm tròn của những khoản dưới 0.005 đô, không phải miễn phí.
- Dữ liệu Cost Explorer có thể chưa gồm những giờ cuối. Trang Learner Lab hiện `0 of 50` sau khi End Lab vì bộ đếm tính theo từng session, nên số "Used" ở mục 2 được ghi lúc từng buổi; cộng lại vẫn khớp Cost Explorer (US$0.05).
- Chi phí trung bình mỗi buổi chỉ là số gần đúng vì tổng tháng gồm cả những lần chạy lệnh ngoài các buổi đã liệt kê.
- Dấu `—` nghĩa là dịch vụ không xuất hiện trong ảnh của người đó.
 
## 4. Các quyết định tiết kiệm chi phí *(tuần 4)*
 
| Quyết định | Thay vì | Lý do / ước tính tiết kiệm |
|---|---|---|
| Không dùng NAT Gateway (`network.yaml` không có NAT, private subnet không có route ra Internet) | NAT Gateway cho private subnet | NAT Gateway tính tiền theo giờ chạy và theo dung lượng dữ liệu qua nó. Database không cần ra Internet nên bỏ được hẳn khoản này |
| EC2 `t3.micro` làm mặc định, chỉ cho chọn đến `t3.medium` | Instance lớn hơn | Instance nhỏ nhất đủ chạy web app PHP, và `AllowedValues` ngăn chọn nhầm loại đắt |
| RDS `db.t3.micro` ở `dev`, `db.t3.small` ở `prod`; `MultiAZ` chỉ bật khi `IsProd` (Mappings + Condition) | Multi-AZ ở mọi môi trường | Multi-AZ chạy thêm một bản sao nên tăng gần gấp đôi chi phí instance RDS; chỉ cần ở prod |
| EBS `gp3` 8 GB, `DeleteOnTermination: true` (EC2); RDS `gp3` 20 GB | Volume lớn hơn, `io1`, để volume mồ côi sau khi xóa | Dung lượng nhỏ và volume tự xóa cùng instance, không để lại volume tính tiền |
| RDS `BackupRetentionPeriod: 0`, `DeleteAutomatedBackups: true`, `DeletionPolicy: Delete` | Snapshot mặc định khi xóa stack | Xóa stack là RDS mất hẳn, không còn snapshot. Đã kiểm tra `describe-db-snapshots` trả về rỗng sau mỗi lần xóa |
| Public IP tự cấp (`MapPublicIpOnLaunch`), không dùng Elastic IP | Elastic IP | Không có Elastic IP để quên giải phóng |
| Alarm RDS lưu trữ chỉ tạo ở `prod` (Condition `IsProd`); alarm không gắn SNS | Alarm cho mọi môi trường, thêm SNS | Giảm số alarm ở dev và không thêm dịch vụ SNS |
| Xóa stack sau mỗi buổi, có `scripts/delete.sh` (xóa, chờ `DELETE_COMPLETE`, kiểm tra snapshot) | Để resource chạy qua đêm | RDS và EC2 tính tiền theo giờ nên xóa ngay sau khi chụp bằng chứng là cách tiết kiệm lớn nhất |
 
---
 
## 5. Sự cố chi phí *(nếu có)*
 
| Ngày | Sự cố | Ảnh hưởng ($) | Cách xử lý / phòng tránh |
|---|---|---|---|
| 09/12 | Stack `security-test` lỗi `ROLLBACK_COMPLETE` do biến `$vpc` rỗng | Không tốn tiền (chỉ có Security Group, không có resource tính giờ) | Xóa stack lỗi, lấy lại `$vpc`, kiểm tra `echo $vpc`, deploy lại |
 
---
 
## 6. Kiểm tra dọn sạch cuối đợt *(tuần 4)*
 
Sau khi xóa stack lần cuối, kiểm tra **từng region** không còn resource tính tiền:
 
| Resource | us-east-1 | us-west-2 |
|---|---|---|
| CloudFormation stack (parent + nested) | ☑ | ☑ |
| EC2 instance | ☑ | ☑ |
| EBS volume | ☑ | ☑ |
| Elastic IP | ☑ | ☑ |
| RDS instance | ☑ | ☑ |
| RDS snapshot (manual + automated) | ☑ | ☑ |
| VPC do stack tạo | ☑ | ☑ |
| CloudWatch Alarm | ☑ | ☑ |
| S3 bucket template *(giữ lại hay xóa — ghi rõ)* | ☑ | ☑ |
 

 