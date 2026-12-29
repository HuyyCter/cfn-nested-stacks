# Báo cáo tiến độ Tuần 3: Infrastructure as Code với AWS CloudFormation Nested Stacks

## 1. Thông tin chung

| Mục | Nội dung |
|---|---|
| Môn học | Cloud Computing, đợt 2, HK1 2026-2027 |
| Đề tài | Infrastructure as Code (IaC) with AWS CloudFormation: Nested Stacks |
| Thời gian báo cáo | 20/12 – 25/12/2026 (Tuần 3) |
| Môi trường | AWS Academy Learner Lab |
| Link Git | `https://github.com/HuyyCter/cfn-nested-stacks.git` |

| Ký hiệu | Họ tên | MSSV |
|---|---|---|
| SV A | Nguyễn Quang Huy | 24110095 |
| SV B | Ngô Phúc Nguyên | 24110112 |

## 2. Tổng quan tiến độ

Mục tiêu tuần 3: web app nói chuyện được với RDS, có CloudWatch Alarm, có script để dựng lại hệ thống, chạy được ở `us-west-2`. Đến ngày 25/12, nhóm đã hoàn thành phần tích hợp, giám sát, tự động hóa và multi-region. Phần change set và drift detection chưa thực hiện, chuyển sang tuần 4.

| User Story | Nội dung | Phụ trách | Trạng thái |
|---|---|---|---|
| US-5.3 | Web app đọc/ghi RDS | SV A | Hoàn thành |
| US-5.4 | Siết bảo mật (kiểm tra SG) | SV A | Hoàn thành |
| US-7.1 | CloudWatch Alarm cho EC2 | SV A | Hoàn thành |
| US-7.2 | Alarm thêm cho RDS | SV B | Hoàn thành |
| US-8.1 | Script upload template lên S3 cả 2 region | SV B | Hoàn thành |
| US-8.2 | Script deploy & delete | SV B | Hoàn thành |
| US-9.1 | Deploy ở `us-west-2` | SV A | Hoàn thành |
| US-9.2 | Kiểm thử xóa → tạo lại từ đầu (làm sớm, tuần 4) | SV A | Hoàn thành |
| US-10.1 | Demo change set | SV A | Chưa làm |
| US-10.2 | Demo drift detection | SV B | Chưa làm |
| US-10.3 | Review chéo tuần 3 | SV A, SV B | Chưa làm |

## 3. Kiến trúc & dịch vụ sử dụng

### 3.1. Tích hợp web app với RDS

- **Web app:** `index.php` kết nối RDS, tạo bảng `visits` nếu chưa có, ghi 1 dòng mỗi lần truy cập và hiển thị 10 dòng mới nhất, cùng với region và instance ID.
- **Truyền cấu hình:** `DBName` được thêm vào `main.yaml` và truyền xuống `DatabaseStack` và `ComputeStack`. `compute.yaml` nhận thêm `DBName`, `DBUsername`, `DBPassword` (đã siết `AllowedPattern`). Endpoint của DB lấy từ Outputs của `DatabaseStack`, mật khẩu không hard-code trong template.
- **UserData:** dùng `!Sub` để chèn tham số, cài thêm `php-mysqli` và `mariadb105`.
- **Chứng minh DB nằm private:** `Test-NetConnection` từ máy cá nhân tới RDS thất bại, trong khi truy vấn `SELECT COUNT(*)` từ EC2 (qua Session Manager) thành công.
- **Security Group:** SSH của `WebSG` chỉ mở cho IP nhóm (`/32`), cổng 3306 của `DbSG` chỉ nhận từ `WebSG`.

### 3.2. Giám sát bằng CloudWatch

| Alarm | Template | Metric | Ngưỡng | Ghi chú |
|---|---|---|---|---|
| `nested-stacks-dev-ec2-cpu-high` | `compute.yaml` | `AWS/EC2` `CPUUtilization` | 70 | Trạng thái `OK` khi kiểm tra |
| `nested-stacks-dev-rds-cpu-high` (`RdsCpuAlarm`) | `database.yaml` | `AWS/RDS` `CPUUtilization` | 80 | Tạo ở mọi môi trường, trạng thái `OK` khi kiểm tra |
| `RdsFreeStorageAlarm` | `database.yaml` | `AWS/RDS` `FreeStorageSpace` | Tham số `FreeStorageAlarmBytes` | Chỉ tạo khi `IsProd` (minh họa Condition) |

### 3.3. Tự động hóa và multi-region

| Script | Chức năng |
|---|---|
| `scripts/upload-templates.sh` | Chạy `cfn-lint` trước, lỗi thì dừng. Upload 5 template lên bucket của cả 2 region |
| `scripts/deploy.sh` | Đọc `parameters/dev-<region>.json`, nhận mật khẩu DB qua biến môi trường `DB_PASSWORD`, gắn tag `Project` + `Owner`, chờ `CREATE_COMPLETE`, in bảng Outputs, xóa file chứa mật khẩu khi kết thúc |
| `scripts/delete.sh` | Xóa stack, chờ `DELETE_COMPLETE`, kiểm tra không còn RDS snapshot |

Cùng một bộ template được deploy ở `us-east-1` và `us-west-2`, chỉ đổi region và file parameters (`dev-us-east-1.json`, `dev-us-west-2.json`). Trang web ở mỗi region hiển thị đúng region, instance ID và dữ liệu từ RDS.

## 4. Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 21/12 | B | US-7.2 | Thêm CloudWatch Alarm cho RDS vào `database.yaml`: `RdsCpuAlarm` (`CPUUtilization`, tạo ở mọi môi trường) và `RdsFreeStorageAlarm` (`FreeStorageSpace`, chỉ tạo khi `IsProd`); thêm parameter `CpuAlarmThreshold` và `FreeStorageAlarmBytes`; chạy `cfn-lint` | 2.5 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | 38b8b76 |
| 21/12 | B | US-7.2 | Deploy `network-test`, `security-test`, `database-test` ở us-east-1: CREATE_COMPLETE; kiểm tra alarm `nested-stacks-dev-rds-cpu-high` (`AWS/RDS`, `CPUUtilization`, ngưỡng 80, trạng thái OK) trên Console và bằng CLI; chụp ảnh | 0.5 | Claude: hướng dẫn lệnh deploy và cách kiểm tra, tự thực hiện | evidence/week-03/US-7.2_stacks-create-complete_us-east-1.png<br>evidence/week-03/US-7.2_rds-alarm_us-east-1.png<br>evidence/week-03/US-7.2_rds-alarm-detail_us-east-1.png<br>evidence/week-03/US-7.2_rds-alarm-cli_us-east-1.png<br>evidence/week-03/US-7.2_database-resources_us-east-1.png |
| 22/12 | A | US-5.3 | Phân tích các phần cần làm cho US-5.3 và US-5.4, đối chiếu với `compute.yaml`, `database.yaml`, `main.yaml` | 0.5 | Claude: phân tích trình tự và các cấu hình con | |
| 22/12 | A | US-5.3 | Thêm parameter `DBName`, `DBUsername`, `DBPassword` vào `compute.yaml`, thêm `DBName` vào `main.yaml` và truyền xuống `DatabaseStack`, `ComputeStack`, siết `AllowedPattern` của `DBPassword` | 1 | Claude: gợi ý code từng phần và giải thích, tự gõ lại | c1b880c |
| 22/12 | A | US-5.3 | Sửa UserData: dùng `!Sub`, cài `php-mysqli` và `mariadb105` | 0.25 | Claude: gợi ý code từng phần và tự gõ lại | c1b880c |
| 22/12 | A | US-5.3 | Viết lại `index.php`: kết nối RDS, tạo bảng `visits` nếu chưa có, ghi 1 dòng mỗi lần truy cập, hiển thị 10 dòng mới nhất | 2.5 | Claude: gợi ý code, giải thích, chạy thử trang PHP với MariaDB cục bộ | c1b880c |
| 22/12 | A | US-5.3 | Deploy `cfn-nested-dev` ở us-east-1 qua Console bằng `main.yaml`: `CREATE_COMPLETE`, mở `WebURL` thấy region, instance ID và bảng lượt truy cập từ RDS | 0.5 | | evidence/week-03/US-5.3_web-page-db_us-east-1.png |
| 22/12 | A | US-5.3 | Chứng minh DB nằm private: `Test-NetConnection` từ máy cá nhân thất bại, truy vấn `SELECT COUNT(*)` từ EC2 qua Session Manager thành công | 0.25 | Claude: hướng dẫn cách kiểm tra, tự thực hiện | evidence/week-03/US-5.3_db-not-reachable_us-east-1.png<br>evidence/week-03/US-5.3_rds-not-public_us-east-1.png<br>evidence/week-03/US-5.3_db-query-from-ec2_us-east-1.png |
| 22/12 | A | US-5.4 | Kiểm tra và chụp inbound rule của `WebSG` (SSH chỉ từ IP nhóm `/32`) và `DbSG` (cổng 3306 chỉ từ `WebSG`) | 0.25 | | evidence/week-03/US-5.4_web-sg-inbound_us-east-1.png<br>evidence/week-03/US-5.4_db-sg-inbound_us-east-1.png |
| 23/12 | A | US-7.1 | Thêm CloudWatch Alarm cho EC2 vào `compute.yaml` | 1.5 | Claude: gợi ý code từng phần và giải thích ánh xạ từ Console sang CloudFormation, tự gõ lại | 571263c |
| 23/12 | A | US-7.1 | Deploy `cfn-nested-dev` ở us-east-1, chụp ảnh alarm `nested-stacks-dev-ec2-cpu-high` (ngưỡng 70, trạng thái OK) | 0.5 | | evidence/week-03/US-7.1_compute-resources_us-east-1.png<br>evidence/week-03/US-7.1_ec2-alarm_us-east-1.png<br>evidence/week-03/US-7.1_ec2-alarm-cli_us-east-1.png<br>evidence/week-03/US-7.1_ec2-alarm-detail_us-east-1.png |
| 23/12 | B | US-8.1 | Đọc, đối chiếu với AC và chép `scripts/upload-templates.sh` vào repo | 0.5 | Claude: viết script và comment; tự đọc, đối chiếu | 42dec66 |
| 23/12 | B | US-8.1 | Chạy thử trên Learner Lab, gỡ 3 lỗi (không tìm thấy `cfn-lint`, tham số `--ignore-checks` nuốt đường dẫn file, ký tự CR trong Account ID); upload 5 template lên 2 bucket, kiểm tra bằng `aws s3 ls` | 0.5 | Claude: giải thích lỗi và sửa script, tự chạy và kiểm tra kết quả | evidence/week-03/US-8.1_upload-templates_us-east-1.png<br>evidence/week-03/US-8.1_upload-templates_us-west-2.png |
| 24/12 | B | US-8.2 | Viết `scripts/deploy.sh`, nhận password qua biến môi trường `DB_PASSWORD`, gắn tag `Project` + `Owner`, chờ `CREATE_COMPLETE`, in bảng Outputs; xóa file merged chứa password khi kết thúc | 1 | Claude: gợi ý code từng phần và giải thích, tự gõ lại | 49ccf20 |
| 24/12 | B | US-8.2 | Viết `scripts/delete.sh`: xóa stack, chờ `DELETE_COMPLETE`, kiểm tra không còn RDS snapshot | 1 | Claude: gợi ý code từng phần và giải thích, tự gõ lại | 49ccf20 |
| 24/12 | B | US-8.2 | Tạo `parameters/dev-us-east-1.json`, đối chiếu 6 parameter với `main.yaml` (kiểu, giá trị hợp lệ, parameter bắt buộc), thêm `.gitignore` cho file chứa password | 1 | Claude: viết parameters và comment; tự đọc, đối chiếu và chép vào repo | 49ccf20 |
| 24/12 | B | US-8.2 | Debug khi chạy thử `deploy.sh` và `delete.sh` trên Learner Lab (bash trên Windows, pager của AWS CLI, lỗi parameter) | 1 | | |
| 24/12 | B | US-8.2 | Deploy parent `nested-stacks-dev` ở us-east-1: parent và 4 nested stack `CREATE_COMPLETE`, kiểm tra Outputs, mở `WebURL` thấy region, instance ID và dữ liệu từ RDS, chụp ảnh | 1 | Claude: hướng dẫn lệnh deploy và cách chụp bằng chứng, tự thực hiện | evidence/week-03/US-8.2_deploy_us-east-1.png<br>evidence/week-03/US-8.2_stacks-create-complete_us-east-1.png<br>evidence/week-03/US-8.2_weburl_us-east-1.png |
| 25/12 | A | US-9.1 | Tạo key pair `vockey` ở us-west-2; cập nhật `SshAllowedCidr` thành IP `/32` và tag `Owner` trong `dev-us-east-1.json`, `dev-us-west-2.json` | 0.5 | Claude: phân tích điểm cần xử lý trước khi deploy và hướng dẫn tạo key pair, tự thực hiện | 8581a73 |
| 25/12 | A | US-9.1 | Chạy `upload-templates.sh`: `cfn-lint` đạt, upload 5 template lên bucket ở us-east-1 và us-west-2 | 0.25 | Claude: hướng dẫn lệnh chạy, tự thực hiện | evidence/week-03/US-9.1_upload-template_2-regions.png |
| 25/12 | A | US-9.1 | Chạy `deploy.sh` ở us-east-1 và us-west-2: parent + 4 child stack `CREATE_COMPLETE`, mở `WebURL` thấy đúng region, instance ID và bảng lượt truy cập từ RDS, chụp ảnh | 0.5 | Claude: hướng dẫn lệnh deploy | evidence/week-03/US-9.1_deploy-script_us-east-1.png<br>evidence/week-03/US-9.1_deploy-script_us-west-2.png<br>evidence/week-03/US-9.1_stacks-complete_us-east-1.png<br>evidence/week-03/US-9.1_stacks-complete_us-west-2.png<br>evidence/week-03/US-9.1_outputs_us-east-1.png<br>evidence/week-03/US-9.1_outputs_us-west-2.png<br>evidence/week-03/US-9.1_web-page_us-east-1.png<br>evidence/week-03/US-9.1_web-page_us-west-2.png |
| 25/12 | A | US-9.2 | Chạy `delete.sh` ở us-east-1 và us-west-2: `DELETE_COMPLETE`, kiểm tra trên CloudFormation Console parent và 4 child stack đã xóa | 0.25 | Claude: hướng dẫn lệnh xóa | evidence/week-03/US-9.2_delete-script_us-east-1.png<br>evidence/week-03/US-9.2_delete-script_us-west-2.png<br>evidence/week-03/US-9.2_stacks-deleted_us-east-1.png<br>evidence/week-03/US-9.2_stacks-deleted_us-west-2.png |

## 5. Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| Nguyễn Quang Huy | Compute, tích hợp, multi-region | Chuyển web app sang đọc/ghi RDS (`index.php`, UserData, parameters DB), chứng minh DB private, kiểm tra Security Group, thêm CloudWatch Alarm cho EC2, deploy và xóa nested stack ở 2 region bằng script | 8.75 |
| Ngô Phúc Nguyên | Monitoring, Automation | Thêm alarm cho RDS (CPU, dung lượng trống), viết và chạy `upload-templates.sh`, `deploy.sh`, `delete.sh`, tạo `parameters/dev-us-east-1.json` và `parameters/dev-us-west-2.json`, deploy nested stack bằng script | 9 |
| **Tổng** | | | **17.75** |

## 6. Kế hoạch tuần 4

Tuần 4 tập trung kiểm thử tổng thể, tài liệu và bàn giao. Về kỹ thuật, nhóm làm nốt phần chưa xong của tuần 3: demo change set (đổi `InstanceType` từ `t3.micro` sang `t3.small`, tạo change set với `--include-nested-stacks`) và demo drift detection. Về tài liệu, nhóm viết `docs/parameters.md`, báo cáo chi phí.

| User Story | Công việc | Phụ trách |
|---|---|---|
| US-10.1 | Demo change set (tồn từ tuần 3) | SV A |
| US-10.2 | Demo drift detection (tồn từ tuần 3) | SV B |
| US-10.3 | Review chéo tuần 3 (tồn từ tuần 3) | SV A, SV B |
| US-9.2 | Kiểm thử xóa → tạo lại từ đầu ở cả 2 region | SV A, SV B |
| US-11.1 | Viết `docs/parameters.md` | SV B |
| US-11.2 | Báo cáo chi phí | SV B |
| US-11.3 | Hoàn thiện README và sơ đồ cuối | SV A |
| US-12.1 | Viết báo cáo cuối | SV A, SV B |
| US-12.2 | Quay video demo ≤ 10 phút | SV A, SV B |
| US-12.3 | Chuẩn bị vấn đáp | SV A, SV B |
| US-12.4 | Rà checklist cuối | SV A, SV B |