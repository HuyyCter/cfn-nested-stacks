# Worklog: Infrastructure as Code với AWS CloudFormation Nested Stacks

> **Môn:** Cloud Computing, đợt 2, HK1 2026-2027
> **Yêu cầu:** mỗi sinh viên ≥ 8 giờ/tuần, ghi rõ vai trò, số giờ, việc đã làm và phần có AI hỗ trợ.

---

## Thành viên nhóm

| Ký hiệu | Họ tên | MSSV | Vai trò chính |
|---|---|---|---|
| SV A | Nguyễn Quang Huy | 24110095 | Network, Compute, Automation (scripts) |
| SV B | Ngô Phúc Nguyên | 24110112 | Security, Database, Monitoring, Docs |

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

## Tuần 1 (06/12 – 10/12): Nền tảng & Network

### Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 06/12 | A | US-0.2 | Cài AWS CLI v2 (winget/msi) và cfn-lint (uv); copy credentials Learner Lab; chạy `aws sts get-caller-identity` ra đúng Account ID | 1 | Claude: hướng dẫn các bước cài đặt và xử lý lỗi, tự thực hiện | evidence/week-01/US-0.2_sts-identity.png |
| 06/12 | A | US-0.1 | Tạo repo GitHub, `.gitignore`, `README.md`, push cấu trúc thư mục, mời SV B | 0.5 | Claude: giải thích `.gitkeep` và nội dung `.gitignore`, tự thực hiện | b1a3795 |
| 06/12 | A | US-0.3 | Tạo 2 bucket S3 (us-east-1, us-west-2) bằng Console, bật Block Public Access, gắn tag | 1 | Claude: hướng dẫn các bước tạo, tự thực hiện | evidence/week-01/US-0.3_s3-bucket-list.png |
| 07/12 | A | US-1.2 | Chốt tách `security.yaml` riêng để tránh phụ thuộc vòng giữa database và compute. Phân tích architecture và vẽ diagram | 1 | | |
| 07/12 | A | US-1.3 | Học YAML, khung template, các hàm nội tại (`!Ref`, `!GetAtt`, `!Sub`, `!Join`, `!Select`, `!GetAZs`, `!FindInMap`, `!If`) | 2 | Claude: giải thích khái niệm và ra câu hỏi tự kiểm tra, tự đọc và trả lời | |
| 08/12 | A | US-2.1 | Viết `network.yaml` theo từng phần: Parameters, VPC, IGW + Attachment, 4 Subnet, Public/Private Route Table, Outputs; chạy `cfn-lint` sạch lỗi | 3 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | 19b1d87 |
| 08/12 | A | US-2.2 | Deploy `cfn-network-dev` ở us-east-1: `CREATE_COMPLETE` 14 resource, kiểm tra Outputs và Resource map, chụp ảnh, xóa stack thành công | 0.5 | Claude: hướng dẫn các bước deploy và đối chiếu kết quả, tự thực hiện | evidence/week-01/US-2.2_network-create-complete_us-east-1.png |
| 08/12 | B | US-0.2 | Cài AWS CLI v2 (winget/msi) và cfn-lint (uv); copy credentials Learner Lab; chạy `aws sts get-caller-identity` ra đúng Account ID | 0.5 | Gemini: hướng dẫn các bước cài đặt và xử lý lỗi, tự thực hiện | evidence/week-01/US-0.2_sts-identity.png |
| 08/12 | B | US-0.3 | Tạo 2 bucket S3 (us-east-1, us-west-2) bằng Console, bật Block Public Access, gắn tag | 1 | Gemini: hướng dẫn các bước tạo, tự thực hiện | evidence/week-01/US-0.3_s3-bucket-list.png |
| 08/12 | B | US-0.4 | Đọc quy ước đặt tên và tag vào README | 0.5 | Gemini: Tóm tắt và chỉ ý chính | 4fccb48 |
| 08/12 | B | US-1.3 | Học YAML, khung template, các hàm nội tại (`!Ref`, `!GetAtt`, `!Sub`, `!Join`, `!Select`, `!GetAZs`, `!FindInMap`, `!If`) | 2 | Claude: giải thích khái niệm và ra câu hỏi tự kiểm tra, tự đọc và trả lời | |
| 08/12 | B | US-3.1 | Tạo `security.yaml` gồm `WebSG`, `DbSG`, Parameters và Outputs theo yêu cầu US-3.1 | 3 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | 5c171cc |
| 08/12 | B | US-3.1 | Chạy `cfn-lint`, deploy `network-test` và `security-test` ở us-east-1 (`CREATE_COMPLETE`), kiểm tra Outputs và inbound rules, chụp ảnh | 1 | Claude: hướng dẫn lệnh deploy và cách kiểm tra, tự thực hiện | evidence/week-01/US-3.1_security-create-complete_us-east-1.png |

### Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| Nguyễn Quang Huy | Network, môi trường & Git | Cài công cụ, tạo repo, tạo S3 bucket, quy ước tên/tag, worklog, chốt tách security.yaml, học CloudFormation, viết và deploy network.yaml | 9 |
| Ngô Phúc Nguyên | Security | Cài công cụ, tạo S3 bucket, đọc quy ước, worklog, học CloudFormation, viết và deploy thử security.yaml | 8 |
| **Tổng** | | | **17** |

### Kết quả & vướng mắc
- **US đã xong:** US-0.1, US-0.2, US-0.3, US-0.4, US-0.5, US-1.2, US-1.3, US-2.1, US-2.2, US-3.1
- **US chưa xong / chuyển sang tuần sau:** US-0.6 (chưa hỏi giảng viên), US-1.1 (nếu chưa vẽ xong sơ đồ), US-2.3 (review chéo với SV B)
- **Vướng mắc & cách xử lý:** Chốt thêm Private Route Table riêng để cấu hình tường minh, giống cách làm trên Console (14 resource thay vì 12).
- **Kế hoạch tuần sau:**

---

## Tuần 2 (13/12 - 17/12): Các child template + Parent

### Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 15/12 | A | US-5.1 | Viết `compute.yaml` (Parameters, EC2, Outputs), chạy `cfn-lint` | 4 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | d95ed31 |
| 15/12 | A | US-5.2 | Viết UserData cài và bật Apache + PHP. Viết trang `index.php` lấy region + instance ID bằng IMDSv2 | 2 | Claude: gợi ý code, giải thích | d95ed31 |
| 15/12 | A | US-5.1 | Deploy `compute.yaml` ở us-east-1: `CREATE_COMPLETE`, kiểm tra Outputs, chụp ảnh, xóa stack thành công | 1 | Claude: hướng dẫn lệnh deploy, tự thực hiện | US-5.1_compute-create-complete_us-east-1.png<br>US-5.1_compute-outputs_us-east-1.png<br>US-5.1_compute-ec2-instance.png |
| 15/12 | A | US-5.2 | Mở `WebURL`, trang hiển thị đúng region + instance ID | 0 | | US-5.2_web-page_us-east-1.png |
| 16/12 | B | US-4.1 | Viết `database.yaml`: Parameters, Mappings `EnvConfig`, Conditions `IsProd`, DB Subnet Group, RDS MySQL (`db.t3.micro`, gp3 20 GB, `PubliclyAccessible: false`), Outputs `DBEndpoint` và `DBPort`; chạy `cfn-lint` | 4 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | de7dc08 |
| 16/12 | B | US-4.2 | Cấu hình RDS xóa sạch: `DeletionPolicy` và `UpdateReplacePolicy: Delete`, `DeleteAutomatedBackups: true`, `BackupRetentionPeriod: 0`, `DeletionProtection: false` | 1.5 | Claude: gợi ý cấu hình, tự kiểm tra bằng CLI | US-4.1_rds-describe-cli_us-east-1.png<br>US-4.2_rds-no-snapshot-manual_us-east-1.png<br>US-4.2_rds-no-snapshot-system_us-east-1.png |
| 16/12 | B | US-4.1 | Deploy `database.yaml` ở us-east-1: `CREATE_COMPLETE`, kiểm tra Outputs, chụp ảnh, xóa stack thành công | 1 | Claude: hướng dẫn lệnh deploy, tự thực hiện | US-4.1_stacks-create-complete_us-east-1.png<br>US-4.1_database-outputs_us-east-1.png<br>US-4.1_rds-summary_us-east-1.png<br>US-4.1_rds-config_us-east-1.png<br>US-4.1_rds-security-group-rules_us-east-1.png<br>US-4.1_rds-subnet-group_us-east-1.png |
| 16/12 | B | US-6.3 | Đọc `compute.yaml` của SV A, đối chiếu Parameters với Outputs của `security.yaml` và `database.yaml` | 1 | Claude: tóm tắt điểm cần đối chiếu, tự đọc | |
| 16/12 | A | US-6.1 | Viết phần đầu `main.yaml`: Viết Header và `NetworkStack` và `ComputeStack`, Outputs `VpcId`; đối chiếu tên Parameters/Outputs với `network.yaml` và `compute.yaml`; chạy `cfn-lint` | 1 | Claude: phân tích cấu trúc, gợi ý code từng phần và giải thích, tự gõ lại và chạy cfn-lint | 9cc0828 |
| 16/12 | B | US-6.1 | Bổ sung vào `main.yaml`: `SecurityStack` và `DatabaseStack`; đối chiếu `DBUsername`, `DBPassword`, `Owner` giữa main và `database.yaml`, `security.yaml`; chạy `cfn-lint` | 0.5 | Claude: gợi ý code, giải thích thứ tự tạo suy ra từ `!GetAtt`, tự gõ lại và chạy cfn-lint | 646e325 |
| 17/12 | A | US-6.3 | Đọc `database.yaml` của SV B, đối chiếu Parameters/Outputs với `DatabaseStack` trong `main.yaml` và với `compute.yaml` (`DBEndpoint`); giải thích lại Mappings `EnvConfig`, Condition `IsProd`, `DeletionPolicy` | 0.5 | Claude: tóm tắt điểm cần đối chiếu, tự đọc | |
| 17/12 | A | US-6.2 | Upload 4 child template lên bucket us-east-1; deploy `main.yaml` qua nested stack: parent + 4 child `CREATE_COMPLETE` | 0 | | US-6.2_s3-templates-uploaded_us-east-1.png<br>US-6.2_stack-list-nested-complete_us-east-1.png<br>US-6.2_parent-outputs_us-east-1.png |

### Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| Nguyễn Quang Huy | Compute, Parent stack | Viết và deploy `compute.yaml` (EC2, UserData); viết `main.yaml` phần Parameters, `NetworkStack`, `ComputeStack`, Outputs; deploy toàn bộ qua nested stack; review chéo `database.yaml` | 8.5 |
| Ngô Phúc Nguyên | Database, Security | Viết và deploy `database.yaml` (Mappings, Conditions, RDS xóa sạch); bổ sung `SecurityStack`, `DatabaseStack` vào `main.yaml`; review chéo `compute.yaml` | 8 |
| **Tổng** | | | **16.5** |

### Kết quả & vướng mắc
- **US đã xong:** US-4.1, US-4.2, US-5.1, US-5.2, US-6.1, US-6.2
- **US chưa xong / chuyển sang tuần sau:** US-5.3 (UserData chưa dùng `DBEndpoint`); chuyển tiếp từ tuần 1 nếu còn: US-0.6, US-1.1, US-2.3
- **Vướng mắc & cách xử lý:**
  - Tạo stack trên Console hiện 2 ô capabilities (`CAPABILITY_AUTO_EXPAND`) dù template không có IAM: nested stack khiến CloudFormation chưa biết nội dung child nên hỏi trước. Tick cả 2 ô; khi dùng CLI phải thêm `--capabilities CAPABILITY_AUTO_EXPAND`.
  - Tag `Owner` lệch: `security.yaml` và `database.yaml` default `nguyennp`, còn `network.yaml` và `compute.yaml` default `huynq`. Xử lý: main nhận `Owner` một lần và truyền xuống cả 4 child.
  - `cfn-lint` còn 2 warning, 0 lỗi: W2001 `DBEndpoint` chưa dùng trong `compute.yaml` (tự hết ở US-5.3); W1011 khuyên dùng dynamic reference cho `DBPassword` (đang dùng `NoEcho`, chưa kiểm tra Learner Lab có cho Secrets Manager không, dự kiến xử lý ở tuần 3).
- **Kế hoạch tuần sau:** US-5.3 (web app đọc/ghi RDS), US-5.4, US-7.1 (CloudWatch Alarm), US-8.1/8.2 (scripts), US-9.1 (deploy `us-west-2`), US-10.1/10.2 (change set, drift); cân nhắc đổi `DBPassword` sang Secrets Manager/SSM.

---

## Tuần 3 (20/12 - 25/12): Tích hợp, Monitoring, Multi-region, Change Management

### Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 21/12 | B | US-7.2 | Thêm CloudWatch Alarm cho RDS vào `database.yaml`: `RdsCpuAlarm` (`CPUUtilization`, tạo ở mọi môi trường) và `RdsFreeStorageAlarm` (`FreeStorageSpace`, chỉ tạo khi `IsProd`); thêm parameter `CpuAlarmThreshold` và `FreeStorageAlarmBytes`; chạy `cfn-lint` | 2.5 | Claude:  gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | 38b8b76 |
| 21/12 | B | US-7.2 | Deploy `network-test`, `security-test`, `database-test` ở us-east-1: CREATE_COMPLETE; kiểm tra alarm `nested-stacks-dev-rds-cpu-high` (`AWS/RDS`, `CPUUtilization`, ngưỡng 80, trạng thái OK) trên Console và bằng CLI; chụp ảnh | 0.5 | Claude: hướng dẫn lệnh deploy và cách kiểm tra, tự thực hiện | evidence/week-03/US-7.2_stacks-create-complete_us-east-1.png, evidence/week-03/US-7.2_rds-alarm_us-east-1.png, evidence/week-03/US-7.2_rds-alarm-detail_us-east-1.png, evidence/week-03/US-7.2_rds-alarm-cli_us-east-1.png, evidence/week-03/US-7.2_database-resources_us-east-1.png |
| 22/12 | A | US-5.3 | Phân tích các phần cần làm cho US-5.3 và US-5.4, đối chiếu với `compute.yaml`, `database.yaml`, `main.yaml` | 0.5 | Claude: phân tích trình tự và các cấu hình con | |
| 22/12 | A | US-5.3 | Thêm parameter `DBName`, `DBUsername`, `DBPassword` vào `compute.yaml`, thêm `DBName` vào `main.yaml` và truyền xuống `DatabaseStack`, `ComputeStack`, siết `AllowedPattern` của `DBPassword` | 1 | Claude: gợi ý code từng phần và giải thích, tự gõ lại | c1b880c |
| 22/12 | A | US-5.3 | Sửa UserData: dùng `!Sub`, cài `php-mysqli` và `mariadb105` | 0.25 | Claude: gợi ý code từng phần và tự gõ lại | c1b880c |
| 22/12 | A | US-5.3 | Viết lại `index.php`: kết nối RDS, tạo bảng `visits` nếu chưa có, ghi 1 dòng mỗi lần truy cập, hiển thị 10 dòng mới nhất | 2.5 | Claude: gợi ý code, giải thích, chạy thử trang PHP với MariaDB cục bộ | c1b880c |
| 22/12 | A | US-5.3 | Deploy `cfn-nested-dev` ở us-east-1 qua Console bằng `main.yaml`: `CREATE_COMPLETE`, mở `WebURL` thấy region, instance ID và bảng lượt truy cập từ RDS | 0.5 | | evidence/week-03/US-5.3_web-page-db_us-east-1.png |
| 22/12 | A | US-5.3 | Chứng minh DB nằm private: `Test-NetConnection` từ máy cá nhân thất bại, truy vấn `SELECT COUNT(*)` từ EC2 qua Session Manager thành công | 0.25 | Claude: hướng dẫn cách kiểm tra, tự thực hiện | evidence/week-03/US-5.3_db-not-reachable_us-east-1.png, evidence/week-03/US-5.3_db-query-from-ec2_us-east-1.png |
| 22/12 | A | US-5.4 | Kiểm tra và chụp inbound rule của `WebSG` (SSH chỉ từ IP nhóm `/32`) và `DbSG` (cổng 3306 chỉ từ `WebSG`) | 0.25 | | evidence/week-03/US-5.4_web-sg-inbound_us-east-1.png, evidence/week-03/US-5.4_db-sg-inbound_us-east-1.png |
| 23/12 | A | US-7.1 | Thêm CloudWatch Alarm cho EC2 vào `compute.yaml` | 1.5 | Claude: gợi ý code từng phần và giải thích ánh xạ từ Console sang CloudFormation, tự gõ lại  | 571263c |
| 23/12 | A | US-7.1 | Deploy `cfn-nested-dev` ở us-east-1, chụp ảnh alarm `nested-stacks-dev-ec2-cpu-high` (ngưỡng 70, trạng thái OK) | 0.5 | | evidence/week-03/US-7.1_compute-resources_us-east-1.png, evidence/week-03/US-7.1_ec2-alarm_us-east-1.png, evidence/week-03/US-7.1_ec2-alarm-cli_us-east-1.png, evidence/week-03/US-7.1_ec2-alarm-detail_us-east-1.png |
| 23/12 | B | US-8.1 | Đọc, đối chiếu với AC và chép `scripts/upload-templates.sh` vào repo | 0.5 | Claude: viết script và comment; tự đọc, đối chiếu | 42dec66 |
| 23/12 | B | US-8.1 | Chạy thử trên Learner Lab, gỡ 3 lỗi (không tìm thấy `cfn-lint`, tham số `--ignore-checks` nuốt đường dẫn file, ký tự CR trong Account ID); upload 5 template lên 2 bucket, kiểm tra bằng `aws s3 ls` | 0.5 | Claude: giải thích lỗi và sửa script, tự chạy và kiểm tra kết quả | evidence/week-03/US-8.1_upload-templates_us-east-1.png, evidence/week-03/US-8.1_upload-templates_us-west-2.png |
| 24/12 | B | US-8.2 | Viết `scripts/deploy.sh`, nhận password qua biến môi trường `DB_PASSWORD`, gắn tag `Project` + `Owner`, chờ `CREATE_COMPLETE`, in bảng Outputs; xóa file merged chứa password khi kết thúc | 1 | Claude: gợi ý code từng phần và giải thích, tự gõ lại | 49ccf20 |
| 24/12 | B | US-8.2 | Viết `scripts/delete.sh`: xóa stack, chờ `DELETE_COMPLETE`, kiểm tra không còn RDS snapshot | 1 | Claude: gợi ý code từng phần và giải thích, tự gõ lại | 49ccf20 |
| 24/12 | B | US-8.2 | Tạo `parameters/dev-us-east-1.json`, đối chiếu 6 parameter với `main.yaml` (kiểu, giá trị hợp lệ, parameter bắt buộc), thêm `.gitignore` cho file chứa password | 1 | Claude: viết parameters và comment; tự đọc, đối chiếu và chép vào repo | 49ccf20 |
| 24/12 | B | US-8.2 | Debug khi chạy thử `deploy.sh` và `delete.sh` trên Learner Lab (bash trên Windows, pager của AWS CLI, lỗi parameter) | 1 |  | |
| 24/12 | B | US-8.2 | Deploy parent `nested-stacks-dev` ở us-east-1: parent và 4 nested stack `CREATE_COMPLETE`, kiểm tra Outputs, mở `WebURL` thấy region, instance ID và dữ liệu từ RDS, chụp ảnh | 1 | Claude: hướng dẫn lệnh deploy và cách chụp bằng chứng, tự thực hiện | evidence/week-03/US-8.2_deploy_us-east-1.png, evidence/week-03/US-8.2_stacks-create-complete_us-east-1.png, evidence/week-03/US-8.2_weburl_us-east-1.png |
| 25/12 | A | US-9.1 | Tạo key pair `vockey` ở us-west-2; cập nhật `SshAllowedCidr` thành IP `/32` và tag `Owner` trong `dev-us-east-1.json`, `dev-us-west-2.json` | 0.5 | Claude: phân tích điểm cần xử lý trước khi deploy và hướng dẫn tạo key pair, tự thực hiện | 8581a73 |
| 25/12 | A | US-9.1 | Chạy `upload-templates.sh`: `cfn-lint` đạt, upload 5 template lên bucket ở us-east-1 và us-west-2 | 0.25 | Claude: hướng dẫn lệnh chạy, tự thực hiện | evidence/week-03/US-9.1_upload-template_2-regions.png |
| 25/12 | A | US-9.1 | Chạy `deploy.sh` ở us-east-1 và us-west-2: parent + 4 child stack `CREATE_COMPLETE`, mở `WebURL` thấy đúng region, instance ID và bảng lượt truy cập từ RDS, chụp ảnh | 0.5 | Claude: hướng dẫn lệnh deploy | evidence/week-03/US-9.1_deploy-script_us-east-1.png, evidence/week-03/US-9.1_deploy-script_us-west-2.png, evidence/week-03/US-9.1_stacks-complete_us-east-1.png, evidence/week-03/US-9.1_stacks-complete_us-west-2.png, evidence/week-03/US-9.1_outputs_us-east-1.png, evidence/week-03/US-9.1_outputs_us-west-2.png, evidence/week-03/US-9.1_web-page_us-east-1.png, evidence/week-03/US-9.1_web-page_us-west-2.png |
| 25/12 | A | US-9.2 | Chạy `delete.sh` ở us-east-1 và us-west-2: `DELETE_COMPLETE`, kiểm tra trên CloudFormation Console parent và 4 child stack đã xóa | 0.25 | Claude: hướng dẫn lệnh xóa | evidence/week-03/US-9.2_delete-script_us-east-1.png, evidence/week-03/US-9.2_delete-script_us-west-2.png, evidence/week-03/US-9.2_stacks-deleted_us-east-1.png, evidence/week-03/US-9.2_stacks-deleted_us-west-2.png |

### Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| Nguyễn Quang Huy | Compute, tích hợp, multi-region | Chuyển web app sang đọc/ghi RDS (`index.php`, UserData, parameters DB), chứng minh DB private, kiểm tra Security Group, thêm CloudWatch Alarm cho EC2, deploy và xóa nested stack ở 2 region bằng script | 8.75 |
| Ngô Phúc Nguyên | Monitoring, Automation | Thêm alarm cho RDS (CPU, dung lượng trống), viết và chạy `upload-templates.sh`, `deploy.sh`, `delete.sh`, tạo `parameters/dev-us-east-1.json` và `parameters/dev-us-west-2.json`, deploy nested stack bằng script | 9 |
| **Tổng** | | | **17.75** |

### Kết quả & vướng mắc
- **US đã xong:** US-7.2
- **US chưa xong / chuyển sang tuần sau:**
- **Vướng mắc & cách xử lý:**
- **Kế hoạch tuần sau:**

---

## Tuần 4 (27/12 - 31/12): Kiểm thử tổng thể, Tài liệu, Bàn giao

### Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 28/12 | B | US-11.1 | Đọc 5 template (`network`, `security`, `database`, `compute`, `main`), viết `docs/parameters.md` gồm 46 parameter: kiểu, default, allowed, ý nghĩa, nguồn (người dùng / parent / default), bảng luồng truyền parameter và mục lưu ý khi vấn đáp | 2 |  | docs/parameters.md |
| 29/12 | B | US-11.1 | Chạy script đối chiếu trên repo thật (46 parameter, 0 lỗi), tick checklist mục 8, commit, push nhánh `feature/US-11.1-parameters-doc`, mở Pull Request cho SV A review.  | 2 |  | 2ae2a36 |
| 29/12 – 30/12 | B | US-11.2 | Lấy số liệu chi phí từ Console home và Cost and usage (tháng 12: US$0.05, RDS US$0.04), điền `docs/cost-report.md`: nhật ký Used từng buổi, quyết định tiết kiệm, sự cố, tổng hợp cột SV A từ ảnh nhóm trưởng cung cấp | 0.5 |  | evidence/week-04/US-11.2_cost-and-usage_us-east-1-A.png, evidence/week-04/US-11.2_cost-and-usage_us-east-1-B.png |
| 29/12 | A | US-10.1 | Deploy `nested-stacks-dev` ở us-east-1, tạo change set đổi `InstanceType` `t3.micro` → `t3.small` trên parent stack, xem preview và JSON changes (`WebServer` báo `Replacement: True` do `SubnetId`, `SecurityGroupIds`, `UserData` chưa tính được lúc preview nested stack), execute change set, chụp ảnh trước và sau | 1.5 | Claude: hướng dẫn các bước trên Console, giải thích kết quả preview, tự thực hiện | evidence/week-03/US-10.1_before_stacks-complete_us-east-1.png, evidence/week-03/US-10.1_before_parameters_us-east-1.png, evidence/week-03/US-10.1_before_ec2-t3micro_us-east-1.png, evidence/week-03/US-10.1_before_web-page_us-east-1.png, evidence/week-03/US-10.1_changeset-parent_us-east-1.png, evidence/week-03/US-10.1_changeset-compute_us-east-1.png, evidence/week-03/US-10.1_after_update-complete_us-east-1.png, evidence/week-03/US-10.1_after_parameters_us-east-1.png, evidence/week-03/US-10.1_after_ec2-t3small_us-east-1.png, evidence/week-03/US-10.1_after_web-page_us-east-1.png |
| 29/12 | A | US-10.2 | Thêm tay rule TCP 8080 vào WebSG, chạy drift detection trên stack con Security (`DRIFTED`, `WebSG` `MODIFIED`), xem Expected và Actual, xóa rule và chạy lại drift detection ra `IN_SYNC` | 0.5 | Claude: hướng dẫn các bước trên Console, tự thực hiện | evidence/week-03/US-10.2_add-rule-8080_us-east-1.png, evidence/week-03/US-10.2_drifted_us-east-1.png, evidence/week-03/US-10.2_drift-details_us-east-1.png, evidence/week-03/US-10.2_remove-rule-8080_us-east-1.png, evidence/week-03/US-10.2_in-sync_us-east-1.png |
| 29/12 - 31/12 | A | US-12.1 | Viết báo cáo | 8 | Claude: Dùng AI dựng khung sườn | docs/report/final-project-report.docx |
| 30/12 - 31/12 | B | US-12.1 | Viết báo cáo | 6 | | docs/report/final-project-report.docx |
| 31/12 | A | US-12.5 | Kiểm tra và chụp bằng chứng dọn dẹp ở us-east-1 và us-west-2: CloudFormation, EC2, EBS, Elastic IP, RDS và snapshot, VPC, CloudWatch Alarm, S3 bucket giữ lại | 0.5 | | evidence/week-04/US-12.5_cleanup-* (19 ảnh) |

### Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| Nguyễn Quang Huy | Change management, dọn dẹp, báo cáo | Demo change set (đổi `InstanceType`) và drift detection (rule 8080 trên `WebSG`), kiểm tra và chụp bằng chứng dọn dẹp ở 2 region, viết báo cáo cuối | 10.5 |
| Ngô Phúc Nguyên | Tài liệu, chi phí, báo cáo | Viết `docs/parameters.md` (46 parameter), viết `docs/cost-report.md`, viết báo cáo cuối | 10.5 |
| **Tổng** | | | **21** |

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