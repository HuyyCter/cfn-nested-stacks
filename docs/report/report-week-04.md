# Báo cáo tiến độ Tuần 4: Infrastructure as Code với AWS CloudFormation Nested Stacks

## 1. Thông tin chung

| Mục | Nội dung |
|---|---|
| Môn học | Cloud Computing, đợt 2, HK1 2026-2027 |
| Đề tài | Infrastructure as Code (IaC) with AWS CloudFormation: Nested Stacks |
| Thời gian báo cáo | 27/12 – 31/12/2026 (Tuần 4) |
| Môi trường | AWS Academy Learner Lab |
| Link Git | `https://github.com/HuyyCter/cfn-nested-stacks.git` |

| Ký hiệu | Họ tên | MSSV |
|---|---|---|
| SV A | Nguyễn Quang Huy | 24110095 |
| SV B | Ngô Phúc Nguyên | 24110112 |

## 2. Tổng quan tiến độ

Mục tiêu tuần 4: kiểm thử tổng thể, hoàn thiện tài liệu và bàn giao. Đến ngày 31/12, nhóm đã hoàn thành demo change set và drift detection, tài liệu tham số, báo cáo chi phí và dọn dẹp tài nguyên ở cả 2 region. File báo cáo cuối đã được viết.

| User Story | Nội dung | Phụ trách | Trạng thái |
|---|---|---|---|
| US-10.1 | Demo change set | SV A | Hoàn thành |
| US-10.2 | Demo drift detection | SV A | Hoàn thành |
| US-10.3 | Review chéo tuần 3 | SV A, SV B | Hoàn thành |
| US-11.1 | Viết `docs/parameters.md` | SV B | Hoàn thành |
| US-11.2 | Báo cáo chi phí | SV B | Hoàn thành |
| US-11.3 | Hoàn thiện README và sơ đồ cuối | SV A | Hoàn thành |
| US-12.1 | Viết báo cáo cuối | SV A, SV B | Đã có file `final-project-report.docx` |
| US-12.2 | Quay video demo ≤ 10 phút | SV A, SV B | Hoàn thành |
| US-12.3 | Chuẩn bị vấn đáp | SV A, SV B | Hoàn thành |
| US-12.4 | Rà checklist cuối | SV A, SV B | Hoàn thành |
| US-12.5 | Kiểm tra và chụp bằng chứng dọn dẹp ở 2 region | SV A | Hoàn thành |

## 3. Kiến trúc & dịch vụ sử dụng

### 3.1. Change management

- **Change set:** deploy `nested-stacks-dev` ở `us-east-1`, tạo change set trên parent stack, đổi parameter `InstanceType` từ `t3.micro` sang `t3.small`, rồi xem preview và JSON changes trước khi execute. Preview báo `WebServer` có `Replacement: True`, vì khi preview nested stack, CloudFormation chưa tính được giá trị của `SubnetId`, `SecurityGroupIds` và `UserData`. Sau khi execute change set, nhóm chụp ảnh trạng thái trước và sau (EC2 `t3.micro` → `t3.small`, trang web).
- **Drift detection:** thêm tay rule TCP 8080 vào `WebSG` trên Console, chạy drift detection trên **stack con Security** (không chạy trên parent). Kết quả stack `DRIFTED`, resource `WebSG` ở trạng thái `MODIFIED`, xem được Expected và Actual. Sau khi xóa rule và chạy lại, stack về `IN_SYNC`.

### 3.2. Chi phí

Theo Console home và Cost and usage, chi phí tháng 12 của nhóm là **US$0.05**, trong đó RDS chiếm US$0.04. Số liệu và nhật ký "Used" từng buổi được ghi trong `docs/cost-report.md`.

Các biện pháp tiết kiệm đã áp dụng trong thiết kế: không dùng NAT Gateway, dùng `t3.micro` cho EC2 và `db.t3.micro` cho RDS, có script `delete.sh` để xóa stack sau mỗi buổi làm việc.

### 3.3. Dọn dẹp tài nguyên

Nhóm kiểm tra và chụp bằng chứng ở cả `us-east-1` và `us-west-2`: không còn stack CloudFormation, EC2, EBS, Elastic IP, RDS và snapshot, VPC, CloudWatch Alarm. 

### 3.4. Tài liệu

- `docs/parameters.md` mô tả 46 parameter của 5 template: kiểu, giá trị default, giá trị cho phép, ý nghĩa, nguồn (người dùng nhập, parent truyền xuống hoặc dùng default), cùng bảng luồng truyền parameter và các lưu ý cho vấn đáp. Một script đối chiếu trên repo thật cho kết quả 46 parameter, 0 lỗi.
- `docs/cost-report.md` ghi chi phí, quyết định tiết kiệm và sự cố.
- Báo cáo cuối: `docs/report/final-project-report.docx`.

## 4. Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 28/12 | B | US-11.1 | Đọc 5 template (`network`, `security`, `database`, `compute`, `main`), viết `docs/parameters.md` gồm 46 parameter: kiểu, default, allowed, ý nghĩa, nguồn (người dùng / parent / default), bảng luồng truyền parameter và mục lưu ý khi vấn đáp | 2 | | docs/parameters.md |
| 29/12 | B | US-11.1 | Chạy script đối chiếu trên repo thật (46 parameter, 0 lỗi), tick checklist mục 8, commit, push nhánh `feature/US-11.1-parameters-doc`, mở Pull Request cho SV A review | 2 | | 2ae2a36 |
| 29/12 – 30/12 | B | US-11.2 | Lấy số liệu chi phí từ Console home và Cost and usage (tháng 12: US$0.05, RDS US$0.04), điền `docs/cost-report.md`: nhật ký Used từng buổi, quyết định tiết kiệm, sự cố, tổng hợp cột SV A từ ảnh nhóm trưởng cung cấp | 0.5 | | evidence/week-04/US-11.2_cost-and-usage_us-east-1-A.png<br>evidence/week-04/US-11.2_cost-and-usage_us-east-1-B.png |
| 29/12 | A | US-10.1 | Deploy `nested-stacks-dev` ở us-east-1, tạo change set đổi `InstanceType` `t3.micro` → `t3.small` trên parent stack, xem preview và JSON changes (`WebServer` báo `Replacement: True` do `SubnetId`, `SecurityGroupIds`, `UserData` chưa tính được lúc preview nested stack), execute change set, chụp ảnh trước và sau | 1.5 | Claude: hướng dẫn các bước trên Console, giải thích kết quả preview, tự thực hiện | evidence/week-03/US-10.1_before_stacks-complete_us-east-1.png<br>evidence/week-03/US-10.1_before_parameters_us-east-1.png<br>evidence/week-03/US-10.1_before_ec2-t3micro_us-east-1.png<br>evidence/week-03/US-10.1_before_web-page_us-east-1.png<br>evidence/week-03/US-10.1_changeset-parent_us-east-1.png<br>evidence/week-03/US-10.1_changeset-compute_us-east-1.png<br>evidence/week-03/US-10.1_after_update-complete_us-east-1.png<br>evidence/week-03/US-10.1_after_parameters_us-east-1.png<br>evidence/week-03/US-10.1_after_ec2-t3small_us-east-1.png<br>evidence/week-03/US-10.1_after_web-page_us-east-1.png |
| 29/12 | A | US-10.2 | Thêm tay rule TCP 8080 vào WebSG, chạy drift detection trên stack con Security (`DRIFTED`, `WebSG` `MODIFIED`), xem Expected và Actual, xóa rule và chạy lại drift detection ra `IN_SYNC` | 0.5 | Claude: hướng dẫn các bước trên Console, tự thực hiện | evidence/week-03/US-10.2_add-rule-8080_us-east-1.png<br>evidence/week-03/US-10.2_drifted_us-east-1.png<br>evidence/week-03/US-10.2_drift-details_us-east-1.png<br>evidence/week-03/US-10.2_remove-rule-8080_us-east-1.png<br>evidence/week-03/US-10.2_in-sync_us-east-1.png |
| 29/12 – 31/12 | A | US-12.1 | Viết báo cáo | 8 | Claude: dùng AI dựng khung sườn | docs/report/final-project-report.docx |
| 30/12 – 31/12 | B | US-12.1 | Viết báo cáo | 6 | | docs/report/final-project-report.docx |
| 31/12 | A | US-12.5 | Kiểm tra và chụp bằng chứng dọn dẹp ở us-east-1 và us-west-2: CloudFormation, EC2, EBS, Elastic IP, RDS và snapshot, VPC, CloudWatch Alarm, S3 bucket giữ lại | 0.5 | | evidence/week-04/US-12.5_cleanup-* (19 ảnh) |

## 5. Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| Nguyễn Quang Huy | Change management, dọn dẹp, báo cáo | Demo change set (đổi `InstanceType`) và drift detection (rule 8080 trên `WebSG`), kiểm tra và chụp bằng chứng dọn dẹp ở 2 region, viết báo cáo cuối | 10.5 |
| Ngô Phúc Nguyên | Tài liệu, chi phí, báo cáo | Viết `docs/parameters.md` (46 parameter), viết `docs/cost-report.md`, viết báo cáo cuối | 10.5 |
| **Tổng** | | | **21** |