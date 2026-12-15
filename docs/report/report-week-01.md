# Báo cáo tiến độ Tuần 1: Infrastructure as Code với AWS CloudFormation Nested Stacks

## 1. Thông tin chung

| Mục | Nội dung |
|---|---|
| Môn học | Cloud Computing, đợt 2, HK1 2026-2027 |
| Đề tài | Infrastructure as Code (IaC) with AWS CloudFormation: Nested Stacks |
| Thời gian báo cáo | 06/12 – 10/12/2026 (Tuần 1) |
| Môi trường | AWS Academy Learner Lab |
| Link Git | https://github.com/HuyyCter/cfn-nested-stacks.git |

| Ký hiệu | Họ tên | MSSV |
|---|---|---|
| SV A | Nguyễn Quang Huy | 24110095 |
| SV B | Ngô Phúc Nguyên | 24110112 |

## 2. Tổng quan tiến độ

| User Story | Nội dung | Phụ trách | Trạng thái |
|---|---|---|---|
| US-0.1 | Tạo repo Git và cấu trúc thư mục | SV A | Hoàn thành |
| US-0.2 | Cài AWS CLI, cfn-lint | SV A, SV B | Hoàn thành |
| US-0.3 | Tạo S3 bucket chứa template ở 2 region | SV A, SV B | Hoàn thành |
| US-0.4 | Quy ước đặt tên và tag | SV A, SV B | Hoàn thành |
| US-0.5 | Worklog tuần | SV A, SV B | Hoàn thành |
| US-1.1 | Sơ đồ kiến trúc v1 | SV A | Hoàn thành |
| US-1.2 | Chốt vị trí đặt Security Group | SV A | Hoàn thành |
| US-1.3 | Học cú pháp CloudFormation | SV A, SV B | Hoàn thành |
| US-2.1 | Viết `network.yaml` | SV A | Hoàn thành |
| US-2.2 | Deploy `network.yaml` độc lập | SV A | Hoàn thành |
| US-2.3 | Review chéo tuần 1 | SV A, SV B | Hoàn thành |
| US-3.1 | Viết `security.yaml` (kế hoạch tuần 2, làm sớm) | SV B | Hoàn thành |

## 3. Kiến trúc & dịch vụ sử dụng

### 3.1. Mô tả kiến trúc
 
Kiến trúc giống nhau ở cả `us-east-1` và `us-west-2`. Sơ đồ kiến trúc được lưu trong thư mục `evidence/`.
 
- **Mạng:** VPC `10.0.0.0/16` trải trên 2 AZ, gồm 2 public subnet (`10.0.1.0/24`, `10.0.2.0/24`) và 2 private subnet (`10.0.11.0/24`, `10.0.12.0/24`).
- **Định tuyến:** Public subnet đi ra Internet qua Internet Gateway. Private subnet chỉ có route nội bộ, không dùng NAT Gateway.
- **Bảo mật:** `WebSG` mở port 80 cho mọi nguồn và port 22 chỉ cho IP của nhóm (`SshAllowedCidr`). `DbSG` chỉ mở port 3306 cho nguồn là `WebSG`.
- **Compute:** EC2 `t3.micro` (Amazon Linux 2023) đặt ở Public Subnet 1, dùng `LabInstanceProfile`, ổ gp3 8 GB, chạy Apache + PHP. CloudWatch Alarm theo dõi CPU.
- **Database:** RDS MySQL `db.t3.micro`, gp3 20 GB, đặt trong private subnet và không công khai. Môi trường `dev` chạy Single-AZ, `prod` bật Multi-AZ.
- **Ngoài VPC:** mỗi region có 1 S3 bucket chứa template, tạo thủ công ngoài stack.
- **Luồng truy cập:** Người dùng → Internet Gateway → EC2 → RDS. Từ Internet không truy cập trực tiếp được vào RDS.

### 3.2. Dịch vụ AWS và lý do chọn

| Dịch vụ | Lý do chọn | Tình trạng |
|---|---|---|
| CloudFormation | Mô tả hạ tầng bằng code, hỗ trợ nested stacks, change set, drift detection | Đang dùng |
| VPC | Mạng riêng, tách public subnet (web) và private subnet (database) | Đang dùng |
| EC2 Security Group | Chỉ mở đúng port cần thiết, database chỉ nhận kết nối từ web server | Đang dùng |
| S3 | Lưu template con để nested stack đọc qua `TemplateURL` | Đang dùng |
| EC2 | Chạy web server, dùng `LabInstanceProfile` | Dự kiến |
| RDS | Database được AWS quản lý, đặt trong private subnet | Dự kiến |
| CloudWatch | Cảnh báo CPU của EC2 | Dự kiến |

**Quyết định thiết kế:**
- Tách `security.yaml` riêng để tránh phụ thuộc vòng giữa database và compute.
- Không dùng NAT Gateway để tiết kiệm budget.

### 3.3. Kế hoạch tag

| Key | Value |
|---|---|
| `Project` | `nested-stacks` |
| `Owner` | Tên người deploy |
| `Environment` | `dev` hoặc `prod` |

## 4. Nhật ký chi tiết

| Ngày | SV | US | Công việc | Giờ | AI hỗ trợ | Bằng chứng |
|---|---|---|---|---|---|---|
| 06/12 | A | US-0.2 | Cài AWS CLI v2 (winget/msi) và cfn-lint (uv); copy credentials Learner Lab; chạy `aws sts get-caller-identity` ra đúng Account ID | 1 | Claude: hướng dẫn các bước cài đặt và xử lý lỗi, tự thực hiện | evidence/week-01/US-0.2_sts-identity.png |
| 06/12 | A | US-0.1 | Tạo repo GitHub, `.gitignore`, `README.md`, push cấu trúc thư mục, mời SV B | 0.5 | Claude: giải thích `.gitkeep` và nội dung `.gitignore`, tự thực hiện | b1a3795 |
| 06/12 | A | US-0.3 | Tạo 2 bucket S3 (us-east-1, us-west-2) bằng Console, bật Block Public Access, gắn tag | 1 | Claude: hướng dẫn các bước tạo, tự thực hiện | evidence/week-01/US-0.3_s3-bucket-list.png |
| 07/12 | A | US-1.2 | Chốt tách `security.yaml` riêng để tránh phụ thuộc vòng giữa database và compute. Phân tích architecture và vẽ diagram | 1 | | evidence/week-01/architecture.png |
| 07/12 | A | US-1.3 | Học YAML, khung template, các hàm nội tại (`!Ref`, `!GetAtt`, `!Sub`, `!Join`, `!Select`, `!GetAZs`, `!FindInMap`, `!If`) | 2 | Claude: giải thích khái niệm và ra câu hỏi tự kiểm tra, tự đọc và trả lời | |
| 08/12 | A | US-2.1 | Viết `network.yaml` theo từng phần: Parameters, VPC, IGW + Attachment, 4 Subnet, Public/Private Route Table, Outputs; chạy `cfn-lint` sạch lỗi | 3 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | 19b1d87 |
| 08/12 | A | US-2.2 | Deploy `cfn-network-dev` ở us-east-1: `CREATE_COMPLETE` 14 resource, kiểm tra Outputs và Resource map, chụp ảnh, xóa stack thành công | 0.5 | Claude: hướng dẫn các bước deploy và đối chiếu kết quả, tự thực hiện | evidence/week-01/US-2.2_network-create-complete_us-east-1.png |
| 08/12 | B | US-0.2 | Cài AWS CLI v2 (winget/msi) và cfn-lint (uv); copy credentials Learner Lab; chạy `aws sts get-caller-identity` ra đúng Account ID | 0.5 | Gemini: hướng dẫn các bước cài đặt và xử lý lỗi, tự thực hiện | evidence/week-01/US-0.2_sts-identity.png |
| 08/12 | B | US-0.3 | Tạo 2 bucket S3 (us-east-1, us-west-2) bằng Console, bật Block Public Access, gắn tag | 1 | Gemini: hướng dẫn các bước tạo, tự thực hiện | evidence/week-01/US-0.3_s3-bucket-list.png |
| 08/12 | B | US-0.4 | Đọc quy ước đặt tên và tag vào README | 0.5 | Gemini: Tóm tắt và chỉ ý chính | 4fccb48 |
| 08/12 | B | US-1.3 | Học YAML, khung template, các hàm nội tại (`!Ref`, `!GetAtt`, `!Sub`, `!Join`, `!Select`, `!GetAZs`, `!FindInMap`, `!If`) | 2 | Claude: giải thích khái niệm và ra câu hỏi tự kiểm tra, tự đọc và trả lời | |
| 08/12 | B | US-3.1 | Tạo `security.yaml` gồm `WebSG`, `DbSG`, Parameters và Outputs theo yêu cầu US-3.1 | 3 | Claude: gợi ý code từng phần và giải thích ánh xạ từ thao tác Console sang CloudFormation, tự gõ lại và chạy cfn-lint | 5c171cc |
| 08/12 | B | US-3.1 | Chạy `cfn-lint`; deploy `network-test` và `security-test` ở us-east-1 (`CREATE_COMPLETE`); kiểm tra Outputs và inbound rules; chụp ảnh | 1 | Claude: hướng dẫn lệnh deploy và cách kiểm tra, tự thực hiện | evidence/week-01/US-3.1_security-create-complete_us-east-1.png |

## 5. Tổng kết tuần

| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| Nguyễn Quang Huy | Network, môi trường & Git | Cài công cụ, tạo repo, tạo S3 bucket, chốt tách `security.yaml`, phân tích kiến trúc, học CloudFormation, viết và deploy `network.yaml` | 9 |
| Ngô Phúc Nguyên | Security | Cài công cụ, tạo S3 bucket, đọc quy ước tên/tag, học CloudFormation, viết và deploy thử `security.yaml` | 8 |
| **Tổng** | | | **17** |

## 6. Kế hoạch tuần 2
 
Trong tuần 2, nhóm hoàn thiện các template còn lại và ghép thành nested stack. Cụ thể, nhóm viết `database.yaml` để tạo DB Subnet Group và RDS MySQL (cấu hình để xóa stack không để lại snapshot), viết `compute.yaml` để tạo EC2 và cài web server qua UserData, sau đó viết `main.yaml` làm parent stack gọi 4 child template và truyền Outputs giữa chúng. Mục tiêu cuối tuần là deploy thành công toàn bộ hệ thống ở `us-east-1`, truy cập được trang web, rồi review chéo giữa hai thành viên.
 
| User Story | Công việc | Phụ trách |
|---|---|---|
| US-4.1 | Viết `database.yaml` | SV B |
| US-4.2 | Đảm bảo RDS xóa sạch | SV B |
| US-5.1 | Viết `compute.yaml` | SV A |
| US-5.2 | Cài web app tối thiểu qua UserData | SV A |
| US-6.1 | Viết `main.yaml` gọi các child stack | SV A, SV B |
| US-6.2 | Deploy toàn bộ qua nested stack ở `us-east-1` | SV A, SV B |
| US-6.3 | Review chéo tuần 2 | SV A, SV B |