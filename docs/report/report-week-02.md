# Báo cáo tiến độ Tuần 2: Infrastructure as Code với AWS CloudFormation Nested Stacks

## 1. Thông tin chung

| Mục | Nội dung |
|---|---|
| Môn học | Cloud Computing, đợt 2, HK1 2026-2027 |
| Đề tài | Infrastructure as Code (IaC) with AWS CloudFormation: Nested Stacks |
| Thời gian báo cáo | 13/12 – 17/12/2026 (Tuần 2) |
| Môi trường | AWS Academy Learner Lab |
| Link Git | `https://github.com/HuyyCter/cfn-nested-stacks.git` |

| Ký hiệu | Họ tên | MSSV |
|---|---|---|
| SV A | Nguyễn Quang Huy | 24110095 |
| SV B | Ngô Phúc Nguyên | 24110112 |

## 2. Tổng quan tiến độ

Mục tiêu tuần 2: có đủ 4 child template cùng `main.yaml`, deploy toàn bộ qua nested stack ở `us-east-1`. Đến ngày 17/12, parent stack và 4 child stack đều đã `CREATE_COMPLETE`.

| User Story | Nội dung | Phụ trách | Trạng thái |
|---|---|---|---|
| US-4.1 | Viết `database.yaml` | SV B | Hoàn thành |
| US-4.2 | Đảm bảo RDS xóa sạch | SV B | Hoàn thành |
| US-5.1 | Viết `compute.yaml` | SV A | Hoàn thành |
| US-5.2 | Cài web app tối thiểu qua UserData | SV A | Hoàn thành |
| US-6.1 | Viết `main.yaml` gọi các child stack | SV A, SV B | Hoàn thành |
| US-6.2 | Deploy toàn bộ qua nested stack ở `us-east-1` | SV A, SV B | Đã deploy `CREATE_COMPLETE` |
| US-6.3 | Review chéo tuần 2 | SV A, SV B | Hoàn thành |

## 3. Kiến trúc & dịch vụ sử dụng

### 3.1. Quan hệ Parent và Child stack

`main.yaml` nhận tham số từ người dùng rồi gọi 4 child stack theo thứ tự phụ thuộc. Thứ tự này được CloudFormation tự suy ra từ `!GetAtt`, không dùng `DependsOn`.

| Bước | Stack | Nhận từ | Trả ra (Outputs) |
|---|---|---|---|
| 1 | `NetworkStack` | `ProjectName`, `Environment`, các CIDR | `VpcId`, `PublicSubnetIds`, `PrivateSubnetIds` |
| 2 | `SecurityStack` | `VpcId` (network), `SshAllowedCidr` | `WebSecurityGroupId`, `DbSecurityGroupId` |
| 3 | `DatabaseStack` | `PrivateSubnetIds` (network), `DbSecurityGroupId` (security), `DBUsername`, `DBPassword` | `DBEndpoint`, `DBPort` |
| 4 | `ComputeStack` | `PublicSubnetIds` (network), `WebSecurityGroupId` (security), `DBEndpoint` (database), `InstanceType` | `InstanceId`, `PublicIP`, `WebURL` |

Parent xuất ra: `WebURL`, `DBEndpoint`, `VpcId`. Template con được lưu trong S3 bucket của `us-east-1` và parent đọc qua `TemplateURL`.

### 3.2. Dịch vụ AWS và lý do chọn

| Dịch vụ | Lý do chọn | Tình trạng |
|---|---|---|
| CloudFormation | Mô tả hạ tầng bằng code, hỗ trợ nested stacks, change set, drift detection | Đang dùng |
| VPC | Mạng riêng, tách public subnet (web) và private subnet (database) | Đang dùng |
| EC2 Security Group | Chỉ mở đúng port cần thiết, database chỉ nhận kết nối từ web server | Đang dùng |
| S3 | Lưu template con để nested stack đọc qua `TemplateURL` | Đang dùng |
| EC2 | Chạy web server (Apache + PHP), dùng `LabInstanceProfile` | Đang dùng |
| RDS | Database MySQL do AWS quản lý, đặt trong private subnet | Đang dùng |
| CloudWatch | Cảnh báo CPU của EC2 | Dự kiến (tuần 3) |

### 3.3. Quyết định thiết kế bổ sung trong tuần 2

- **Database:** dùng Mappings `EnvConfig` (dev/prod → instance class) và Condition `IsProd` để bật Multi-AZ chỉ ở môi trường `prod`.
- **Xóa sạch RDS:** `DeletionPolicy` và `UpdateReplacePolicy: Delete`, `DeleteAutomatedBackups: true`, `BackupRetentionPeriod: 0`, `DeletionProtection: false`, để xóa stack không để lại snapshot và không tốn budget.
- **Compute:** AMI lấy qua SSM Parameter, trang web lấy region và instance ID bằng IMDSv2.
- **Mật khẩu database:** `DBPassword` dùng `NoEcho: true` và không commit lên Git.

## 4. Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 15/12 | A | US-5.1 | Viết `compute.yaml` (Parameters, EC2, Outputs), chạy `cfn-lint` | 4 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | d95ed31 |
| 15/12 | A | US-5.2 | Viết UserData cài và bật Apache + PHP. Viết trang `index.php` lấy region + instance ID bằng IMDSv2 | 2 | Claude: gợi ý code, giải thích | d95ed31 |
| 15/12 | A | US-5.1 | Deploy `compute.yaml` ở us-east-1: `CREATE_COMPLETE`, kiểm tra Outputs, chụp ảnh, xóa stack thành công | 1 | Claude: hướng dẫn lệnh deploy, tự thực hiện | evidence/week-02/US-5.1_compute-create-complete_us-east-1.png<br>evidence/week-02/US-5.1_compute-outputs_us-east-1.png<br>evidence/week-02/US-5.1_compute-ec2-instance.png |
| 15/12 | A | US-5.2 | Mở `WebURL`, trang hiển thị đúng region + instance ID | 0 | | evidence/week-02/US-5.2_web-page_us-east-1.png |
| 16/12 | B | US-4.1 | Viết `database.yaml`: Parameters, Mappings `EnvConfig`, Conditions `IsProd`, DB Subnet Group, RDS MySQL (`db.t3.micro`, gp3 20 GB, `PubliclyAccessible: false`), Outputs `DBEndpoint` và `DBPort`; chạy `cfn-lint` | 4 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | de7dc08 |
| 16/12 | B | US-4.2 | Cấu hình RDS xóa sạch: `DeletionPolicy` và `UpdateReplacePolicy: Delete`, `DeleteAutomatedBackups: true`, `BackupRetentionPeriod: 0`, `DeletionProtection: false` | 1.5 | Claude: gợi ý cấu hình, tự kiểm tra bằng CLI | evidence/week-02/US-4.1_rds-describe-cli_us-east-1.png<br>evidence/week-02/US-4.2_rds-no-snapshot-manual_us-east-1.png<br>evidence/week-02/US-4.2_rds-no-snapshot-system_us-east-1.png |
| 16/12 | B | US-4.1 | Deploy `database.yaml` ở us-east-1: `CREATE_COMPLETE`, kiểm tra Outputs, chụp ảnh, xóa stack thành công | 1 | Claude: hướng dẫn lệnh deploy, tự thực hiện | evidence/week-02/US-4.1_stacks-create-complete_us-east-1.png<br>evidence/week-02/US-4.1_database-outputs_us-east-1.png<br>evidence/week-02/US-4.1_rds-summary_us-east-1.png<br>evidence/week-02/US-4.1_rds-config_us-east-1.png<br>evidence/week-02/US-4.1_rds-security-group-rules_us-east-1.png<br>evidence/week-02/US-4.1_rds-subnet-group_us-east-1.png |
| 16/12 | B | US-6.3 | Đọc `compute.yaml` của SV A, đối chiếu Parameters với Outputs của `security.yaml` và `database.yaml` | 1 | Claude: tóm tắt điểm cần đối chiếu, tự đọc | |
| 16/12 | A | US-6.1 | Viết phần đầu `main.yaml`: Viết Header và `NetworkStack` và `ComputeStack`, Outputs `VpcId`; đối chiếu tên Parameters/Outputs với `network.yaml` và `compute.yaml`; chạy `cfn-lint` | 1 | Claude: phân tích cấu trúc, gợi ý code từng phần và giải thích, tự gõ lại và chạy cfn-lint | 9cc0828 |
| 16/12 | B | US-6.1 | Bổ sung vào `main.yaml`: `SecurityStack` và `DatabaseStack`; đối chiếu `DBUsername`, `DBPassword`, `Owner` giữa main và `database.yaml`, `security.yaml`; chạy `cfn-lint` | 0.5 | Claude: gợi ý code, giải thích thứ tự tạo suy ra từ `!GetAtt`, tự gõ lại và chạy cfn-lint | 646e325 |
| 17/12 | A | US-6.3 | Đọc `database.yaml` của SV B, đối chiếu Parameters/Outputs với `DatabaseStack` trong `main.yaml` và với `compute.yaml` (`DBEndpoint`); giải thích lại Mappings `EnvConfig`, Condition `IsProd`, `DeletionPolicy` | 0.5 | Claude: tóm tắt điểm cần đối chiếu, tự đọc | |
| 17/12 | A | US-6.2 | Upload 4 child template lên bucket us-east-1; deploy `main.yaml` qua nested stack: parent + 4 child `CREATE_COMPLETE` | 0 | | evidence/week-02/US-6.2_s3-templates-uploaded_us-east-1.png<br>evidence/week-02/US-6.2_stack-list-nested-complete_us-east-1.png<br>evidence/week-02/US-6.2_parent-outputs_us-east-1.png |

## 5. Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| Nguyễn Quang Huy | Compute, Parent stack | Viết và deploy `compute.yaml` (EC2, UserData); viết `main.yaml` phần Parameters, `NetworkStack`, `ComputeStack`, Outputs; deploy toàn bộ qua nested stack; review chéo `database.yaml` | 8.5 |
| Ngô Phúc Nguyên | Database, Security | Viết và deploy `database.yaml` (Mappings, Conditions, RDS xóa sạch); bổ sung `SecurityStack`, `DatabaseStack` vào `main.yaml`; review chéo `compute.yaml` | 8 |
| **Tổng** | | | **16.5** |

## 6. Kế hoạch tuần 3

Tuần 3 tập trung tích hợp, giám sát và tự động hóa. Về tích hợp, SV A cho web app đọc/ghi dữ liệu vào RDS (cài driver DB qua UserData, tạo bảng, ghi lượt truy cập và hiển thị danh sách), còn SV B siết lại bảo mật và liệt kê port đang mở vào README. Về giám sát, SV B thêm CloudWatch Alarm cho CPU của EC2 trong `compute.yaml` và alarm cho RDS trong `database.yaml`. Về tự động hóa, SV A viết các script `upload-templates.sh`, `deploy.sh`, `delete.sh` cùng các file `parameters/*.json` (mật khẩu DB không commit lên Git). Sau đó cả nhóm deploy cùng bộ template ở `us-west-2`, rồi demo change set (SV A) và drift detection (SV B). 

| User Story | Công việc | Phụ trách |
|---|---|---|
| US-5.3 | Web app đọc/ghi RDS | SV A |
| US-5.4 | Siết bảo mật, liệt kê port trong README | SV B |
| US-7.1 | CloudWatch Alarm cho EC2 | SV B |
| US-7.2 | Alarm thêm cho RDS | SV B |
| US-8.1 | Script upload template lên S3 cả 2 region | SV A |
| US-8.2 | Script deploy và delete | SV A |
| US-9.1 | Deploy ở `us-west-2` | SV A, SV B |
| US-10.1 | Demo change set | SV A |
| US-10.2 | Demo drift detection | SV B |
| US-10.3 | Review chéo tuần 3 | SV A, SV B |