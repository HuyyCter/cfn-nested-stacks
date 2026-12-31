# Cost Report: Báo cáo chi phí
 
> **Mục đích:** ghi lại budget Learner Lab đã dùng và chứng minh nhóm có ý thức tối ưu chi phí.
>
> **Phạm vi:** cả nhóm. SV A dùng account `055229077662`, SV B dùng account `100065544572` (mỗi người một Learner Lab riêng).
>
> **Nguồn số liệu:** Learner Lab chỉ hiện "Used $x of $y" tại thời điểm xem và không có lịch sử từng buổi. Số tiền thật trong báo cáo này lấy từ **Console home → Cost and usage** (Cost Explorer) của từng account, có ảnh bằng chứng kèm theo.
 
---
 
## 1. Thông tin budget ban đầu
 
| Mục | SV A | SV B |
|---|---|---|
| Account ID | `055229077662` | `100065544572` |
| Tổng budget được cấp | $50 | $50 |
| Budget đã dùng trước khi bắt đầu project | — (không ghi lại) | $0.00 |
| Ngày bắt đầu ghi | 08/12 (lần deploy đầu tiên) | 09/12 |
 
> Mỗi sinh viên có Learner Lab (và budget) riêng. Ai deploy trên lab của mình thì ghi vào cột của mình.
 
---
 
## 2. Nhật ký chi phí theo buổi
 
| Ngày | SV | Region | Used đầu buổi | Used cuối buổi | Chi trong buổi | Resource đã chạy | Đã xóa stack? | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| 08/12 | A | us-east-1 | $0.00 | $0.00 | $0.00 | Stack `cfn-network-dev` (VPC, 4 subnet, IGW, route table) | ☑ | US-2.2 |
| 09/12 | B | us-east-1 | $0.00 | $0.01 | $0.01 | `network-test`, `security-test` | ☑ | US-3.1 |
| 15/12 | A | us-east-1 | $0.00 | $0.00 | $0.00 | Stack `compute` (EC2) | ☑ | US-5.1, US-5.2 |
| 16/12 | B | us-east-1 | $0.00 | $0.01 | $0.01 | Stack `database` (RDS `db.t3.micro`) cùng 2 stack phụ thuộc là network và security (database cần subnet và DbSG nên phải có sẵn) | ☑ | US-4.1, US-4.2, không còn snapshot |
| 17/12 | A | us-east-1 | $0.00 | $0.00 | $0.00 | Full nested stack qua `main.yaml` (parent + 4 child) | ☑ | US-6.2 |
| 21/12 | B | us-east-1 | $0.00 | $0.01 | $0.01 | 3 stack (network, security, database): RDS `db.t3.micro` + CloudWatch Alarm | ☑ | US-7.2, đã kiểm tra alarm và snapshot rỗng |
| 22/12 | A | us-east-1 | $0.00 | $0.1 | $0.1 | Full nested stack `cfn-nested-dev` | ☑ | US-5.3, US-5.4 |
| 23/12 | A | us-east-1 | $0.1 | $0.1 | $0.1 | Full nested stack `cfn-nested-dev` + alarm EC2 | ☑ | US-7.1 |
| 24/12 | B | us-east-1 | $0.00 | $0.02 | $0.02 | Full nested stack `nested-stacks-dev`: VPC, 2 SG, RDS `db.t3.micro`, EC2 `t3.micro`, 2 alarm | ☑ | US-8.2, parent tạo lúc 19:57:03, compute xong 20:04:10 |
| 25/12 | A | us-east-1, us-west-2 | $0.1 | $0.1 | $0.1 | Full nested stack ở 2 region bằng `deploy.sh` | ☑ | US-9.1, US-9.2 |
| 29/12 | A | us-east-1 | $0.1 | $0.1 | $0.1 | Full nested stack `nested-stacks-dev`; change set đổi EC2 `t3.micro` → `t3.small`; drift detection trên stack Security | ☑ | US-10.1, US-10.2 |

---
 
## 3. Tổng kết chi phí *(tuần 4)*
 
| Mục | SV A | SV B | Tổng nhóm |
|---|---|---|---|
| Tổng đã dùng cho project (tháng 12/2026) | **US$0.10** (dự báo cuối tháng US$0.17) | **US$0.05** (dự báo cuối tháng US$0.06) | **≈ US$0.15** (dự báo ≈ US$0.23) |
| Số ngày có deploy | 7 | 4 | 11 |
| Chi phí trung bình / ngày deploy | ≈ US$0.014 (= 0.10 ÷ 7) | ≈ US$0.0125 (= 0.05 ÷ 4) | ≈ US$0.014 (= 0.15 ÷ 11) |
| Buổi tốn nhiều nhất (ngày + lý do) | **29/12 (≈ US$0.04)** do chạy full nested stack để test change set (có dùng `t3.small`) và drift detection; dịch vụ tốn nhất theo Cost Explorer là **RDS** | **24/12 (US$0.02)**: chạy full nested stack gồm EC2, RDS, VPC; dịch vụ tốn nhất theo Cost Explorer là **RDS** | RDS |
 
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
 
**Ảnh bằng chứng:**
- Theo service: `evidence/week-04/US-11.2_cost-and-usage_us-east-1-A.png`, `evidence/week-04/US-11.2_cost-and-usage_us-east-1-B.png`
- Theo ngày (SV A): `evidence/week-04/US-11.2_cost-daily_A.png`

## 4. Các quyết định tiết kiệm chi phí *(tuần 4)*
 
| Quyết định | Thay vì | Lý do / ước tính tiết kiệm |
|---|---|---|
| Không dùng NAT Gateway (`network.yaml` không có NAT, private subnet không có route ra Internet) | NAT Gateway cho private subnet | NAT Gateway tính tiền theo giờ chạy và theo dung lượng dữ liệu qua nó. Database không cần ra Internet nên bỏ được hẳn khoản này |
| EC2 `t3.micro` làm mặc định, chỉ cho chọn đến `t3.medium` | Instance lớn hơn | Instance nhỏ nhất đủ chạy web app PHP, và `AllowedValues` ngăn chọn nhầm loại đắt |
| RDS `db.t3.micro` ở `dev`, `db.t3.small` ở `prod`; `MultiAZ` chỉ bật khi `IsProd` (Mappings + Condition) | Multi-AZ ở mọi môi trường | Multi-AZ chạy thêm một bản sao nên tăng gần gấp đôi chi phí instance RDS; chỉ cần ở prod |
| EBS `gp3` 8 GB, `DeleteOnTermination: true` (EC2); RDS `gp3` 20 GB | Volume lớn hơn, `io1`, để volume mồ côi sau khi xóa | Dung lượng nhỏ và volume tự xóa cùng instance, không để lại volume tính tiền |
| RDS `BackupRetentionPeriod: 0`, `DeleteAutomatedBackups: true`, `DeletionPolicy: Delete` | Snapshot mặc định khi xóa stack | Xóa stack là RDS mất hẳn, không còn snapshot. Đã kiểm tra `describe-db-snapshots` trả về rỗng sau mỗi lần xóa |
| Public IP tự cấp (`MapPublicIpOnLaunch`), không dùng Elastic IP | Elastic IP | Không có Elastic IP để quên giải phóng. Public IPv4 tự cấp vẫn bị tính tiền theo giờ, nên cần xóa stack sau khi dùng |
| Alarm RDS lưu trữ chỉ tạo ở `prod` (Condition `IsProd`); alarm không gắn SNS | Alarm cho mọi môi trường, thêm SNS | Giảm số alarm ở dev và không thêm dịch vụ SNS |
| Xóa stack sau mỗi buổi, có `scripts/delete.sh` (xóa, chờ `DELETE_COMPLETE`, kiểm tra snapshot) | Để resource chạy qua đêm | RDS và EC2 tính tiền theo giờ nên xóa ngay sau khi chụp bằng chứng là cách tiết kiệm lớn nhất |
 
---
 
## 5. Kiểm tra dọn sạch cuối đợt *(tuần 4)*
 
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
| S3 bucket template | Giữ lại | Giữ lại |

Tài nguyên được xóa ngay sau khi chụp bằng chứng, không giữ qua ngày. Chỉ giữ lại bucket S3 chứa template (us-east-1 và us-west-2) để dùng cho các lần deploy sau.

**Ảnh bằng chứng:** `evidence/week-04/US-12.5_cleanup-* (19 ảnh)`