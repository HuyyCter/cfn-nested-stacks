# Parameter Documentation (D5)
 
> **Mục đích:** mô tả **mọi** parameter của mọi template, để người deploy biết cần truyền giá trị gì và giảng viên kiểm tra được deliverable D5.
>
> **Cách cập nhật:** viết xong (hoặc sửa) template nào thì cập nhật ngay bảng của template đó. Không để dồn đến tuần 4.
>
> **Trạng thái:** đã đối chiếu với template thật ngày 28/12/2026 (46 parameter trong 5 template). **Template là nguồn sự thật, file này phải khớp với template.**
 
---
 
## Quy ước các cột
 
| Cột | Ý nghĩa |
|---|---|
| **Tên** | Tên parameter đúng như trong template |
| **Kiểu** | `Type` trong template (vd `String`, `Number`, `AWS::EC2::VPC::Id`) |
| **Default** | Giá trị mặc định. Ghi `—` nếu không có (bắt buộc truyền) |
| **Allowed** | `AllowedValues` / `AllowedPattern` / `MinLength`... Ghi `—` nếu không giới hạn |
| **Ý nghĩa** | Parameter dùng để làm gì |
| **Nguồn** | `Người dùng` = nhập khi deploy · `Parent` = `main.yaml` tự truyền xuống (từ parameter của parent hoặc từ output của child khác) · `Default` = parent không truyền, template dùng giá trị mặc định |
 
Ký hiệu pattern dùng trong các bảng:
 
- **CIDR** = `^(\d{1,3}\.){3}\d{1,3}/\d{1,2}$`
- **Tên DB/User** = `^[a-zA-Z][a-zA-Z0-9]*$` (bắt đầu bằng chữ cái, chỉ gồm chữ và số)
 
---
 
## Cách nhập giá trị khi deploy
 
Người dùng chỉ làm việc với `main.yaml`. Các child template luôn được `main.yaml` truyền giá trị xuống.
 
| Giá trị | Nhập ở đâu |
|---|---|
| `ProjectName`, `Environment`, `Owner`, `InstanceType`, `DBUsername`, `SshAllowedCidr` | File `parameters/<env>-<region>.json` (ví dụ `dev-us-east-1.json`), được `scripts/deploy.sh` đọc |
| `TemplateBucket` | **Không** ghi trong file JSON. `deploy.sh` tự tính theo Account ID: `<project>-cfn-templates-<accountid>-<region>` |
| `DBPassword` | **Không** commit lên Git. Nhập khi chạy `deploy.sh` (hoặc đặt biến môi trường `DB_PASSWORD`). Script ghép vào file tạm `parameters/.merged.local.json` rồi xóa |
| `DBName` | Có `Default` (`appdb`) nên thường không cần ghi; muốn đổi thì thêm vào file JSON |
 
---
 
## 1. `main.yaml` (Parent)
 
Đây là các parameter **người dùng nhập** khi deploy (9 parameter).
 
| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | `nested-stacks` | — | Tên dự án, dùng đặt tên resource và tag `Project` | Người dùng |
| `Environment` | String | `dev` | `dev`, `prod` | Môi trường deploy, dùng đặt tên resource và tag `Environment` | Người dùng |
| `Owner` | String | `huynq` | — | Người deploy stack, dùng cho tag `Owner` | Người dùng |
| `TemplateBucket` | String | — | Pattern `^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$` (tên bucket S3 hợp lệ, không có tiền tố `s3://`) | Bucket S3 theo region chứa các child template, dùng ghép `TemplateURL` | Người dùng (do script tự tính) |
| `InstanceType` | String | `t3.micro` | `t3.micro`, `t3.small`, `t3.medium` | Loại instance EC2, truyền xuống `compute` | Người dùng |
| `DBName` | String | `appdb` | Tên DB/User, dài 1 đến 64 ký tự | Tên database ban đầu, truyền cho cả `database` và `compute` | Người dùng |
| `DBUsername` | String | `admin` | Tên DB/User, dài 1 đến 16 ký tự | Tên master user của RDS, truyền cho `database` và `compute` | Người dùng |
| `DBPassword` | String (**NoEcho**) | — | Chỉ chữ và số `^[a-zA-Z0-9]+$`, dài 8 đến 41 ký tự | Mật khẩu master của RDS, truyền cho `database` và `compute` | Người dùng (nhập khi chạy, không commit) |
| `SshAllowedCidr` | String | — | CIDR | Dải IP được phép SSH vào web server, truyền xuống `security` | Người dùng |
 
---
 
## 2. `network.yaml`
 
8 parameter. Ba parameter đầu do parent truyền, năm parameter CIDR parent **không** truyền nên luôn dùng `Default`.
 
| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | `nested-stacks` | — | Tên dự án, dùng đặt tên resource và tag `Project` | Parent (`ProjectName`) |
| `Environment` | String | `dev` | `dev`, `prod` | Môi trường, dùng đặt tên resource và tag `Environment` | Parent (`Environment`) |
| `Owner` | String | `huynq` | — | Người deploy, dùng cho tag `Owner` | Parent (`Owner`) |
| `VpcCidr` | String | `10.0.0.0/16` | CIDR | Dải CIDR của VPC | Default |
| `PublicSubnet1Cidr` | String | `10.0.1.0/24` | CIDR | CIDR của Public Subnet 1 (AZ1, đặt EC2 web server) | Default |
| `PublicSubnet2Cidr` | String | `10.0.2.0/24` | CIDR | CIDR của Public Subnet 2 (AZ2, để dành về sau) | Default |
| `PrivateSubnet1Cidr` | String | `10.0.11.0/24` | CIDR | CIDR của Private Subnet 1 (AZ1, đặt RDS) | Default |
| `PrivateSubnet2Cidr` | String | `10.0.12.0/24` | CIDR | CIDR của Private Subnet 2 (AZ2, bắt buộc để DB Subnet Group trải 2 AZ) | Default |
 
---
 
## 3. `security.yaml`
 
5 parameter. SG được tách ra file riêng (quyết định ở US-1.2).
 
| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | `nested-stacks` | — | Tên dự án, dùng đặt tên resource và tag `Project` | Parent (`ProjectName`) |
| `Environment` | String | `dev` | `dev`, `prod` | Môi trường, dùng đặt tên resource và tag `Environment` | Parent (`Environment`) |
| `Owner` | String | `nguyennp` | — | Người deploy, dùng cho tag `Owner` | Parent (`Owner`) |
| `VpcId` | AWS::EC2::VPC::Id | — | — | VPC chứa 2 security group | Parent (output `VpcId` của `network`) |
| `SshAllowedCidr` | String | — | CIDR | Dải IP được phép SSH (cổng 22) vào web server | Parent (`SshAllowedCidr`) |
 
---
 
## 4. `database.yaml`
 
10 parameter. Hai parameter alarm (US-7.2) parent **không** truyền nên luôn dùng `Default`.
 
| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | `nested-stacks` | — | Tên dự án, dùng đặt tên resource và tag `Project` | Parent (`ProjectName`) |
| `Environment` | String | `dev` | `dev`, `prod` | Môi trường, chọn dòng trong `EnvConfig` và điều kiện `IsProd` | Parent (`Environment`) |
| `Owner` | String | `nguyennp` | — | Người deploy, dùng cho tag `Owner` | Parent (`Owner`) |
| `PrivateSubnetIds` | List\<AWS::EC2::Subnet::Id\> | — | — | 2 private subnet (2 AZ) cho DB Subnet Group | Parent (output `PrivateSubnetIds` của `network`) |
| `DbSecurityGroupId` | AWS::EC2::SecurityGroup::Id | — | — | Security group của database (chỉ nhận kết nối từ WebSG) | Parent (output `DbSecurityGroupId` của `security`) |
| `DBName` | String | `appdb` | Tên DB/User, dài 1 đến 64 ký tự | Tên database ban đầu | Parent (`DBName`) |
| `DBUsername` | String | `admin` | Tên DB/User, dài 1 đến 16 ký tự | Tên master user | Parent (`DBUsername`) |
| `DBPassword` | String (**NoEcho**) | — | Chỉ chữ và số, dài 8 đến 41 ký tự | Mật khẩu master (không commit lên Git) | Parent (`DBPassword`) |
| `CpuAlarmThreshold` | Number | `80` | 1 đến 100 | Ngưỡng CPU (%) để alarm RDS CPU kêu | Default |
| `FreeStorageAlarmBytes` | Number | `2147483648` | Từ 0 trở lên | Ngưỡng dung lượng trống (byte) để alarm lưu trữ kêu (2 GiB trên 20 GiB). Chỉ dùng khi `IsProd` | Default |
 
---
 
## 5. `compute.yaml`
 
14 parameter. `KeyName`, `LatestAmiId`, `CpuAlarmThreshold` và `CpuAlarmPeriod` parent **không** truyền nên luôn dùng `Default`.
 
| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | `nested-stacks` | — | Tên dự án, dùng đặt tên resource và tag `Project` | Parent (`ProjectName`) |
| `Environment` | String | `dev` | `dev`, `prod` | Môi trường, dùng đặt tên resource và tag `Environment` | Parent (`Environment`) |
| `Owner` | String | `huynq` | — | Người deploy, dùng cho tag `Owner` | Parent (`Owner`) |
| `PublicSubnetIds` | List\<AWS::EC2::Subnet::Id\> | — | — | Public subnet, EC2 đặt ở subnet đầu tiên | Parent (output `PublicSubnetIds` của `network`) |
| `WebSecurityGroupId` | AWS::EC2::SecurityGroup::Id | — | — | Security group của web server | Parent (output `WebSecurityGroupId` của `security`) |
| `DBEndpoint` | String | — | — | Địa chỉ RDS mà web app kết nối tới | Parent (output `DBEndpoint` của `database`) |
| `DBName` | String | — | Tên DB/User, dài 1 đến 64 ký tự | Tên database mà web app kết nối (khớp với `database`) | Parent (`DBName`) |
| `DBUsername` | String | — | Tên DB/User, dài 1 đến 16 ký tự | User mà web app dùng để đăng nhập DB | Parent (`DBUsername`) |
| `DBPassword` | String (**NoEcho**) | — | Chỉ chữ và số, dài 8 đến 41 ký tự | Mật khẩu mà web app dùng để đăng nhập DB | Parent (`DBPassword`) |
| `InstanceType` | String | `t3.micro` | `t3.micro`, `t3.small`, `t3.medium` | Loại instance EC2 | Parent (`InstanceType`) |
| `KeyName` | AWS::EC2::KeyPair::KeyName | `vockey` | — | Key pair có sẵn dùng để SSH | Default |
| `LatestAmiId` | AWS::SSM::Parameter::Value\<AWS::EC2::Image::Id\> | `/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64` | — | AMI Amazon Linux 2023 mới nhất, lấy từ SSM nên không hard-code AMI ID | Default |
| `CpuAlarmThreshold` | Number | `70` | 1 đến 100 | Ngưỡng CPU (%) để alarm EC2 CPU kêu | Default |
| `CpuAlarmPeriod` | Number | `300` | `300`, `600`, `900` | Độ dài mỗi chu kỳ đánh giá của alarm EC2 (giây). Basic monitoring gửi dữ liệu mỗi 300 giây | Default |
 
---
 
## 6. Luồng truyền parameter qua nested stack
 
Bảng này cho thấy một giá trị đi từ đâu đến đâu. Dùng để giải thích khi vấn đáp.
 
| Giá trị | Sinh ra ở | Truyền vào |
|---|---|---|
| `VpcId` | Output `network` | `security` |
| `PublicSubnetIds` | Output `network` | `compute` |
| `PrivateSubnetIds` | Output `network` | `database` |
| `WebSecurityGroupId` | Output `security` | `compute` |
| `DbSecurityGroupId` | Output `security` | `database` |
| `DBEndpoint` | Output `database` | `compute` |
| `ProjectName`, `Environment`, `Owner` | Parameter `main` | Tất cả 4 child |
| `SshAllowedCidr` | Parameter `main` | `security` |
| `InstanceType` | Parameter `main` | `compute` |
| `DBName`, `DBUsername`, `DBPassword` | Parameter `main` | `database` và `compute` |
| `TemplateBucket` | Parameter `main` | Không truyền xuống, chỉ dùng ghép `TemplateURL` của 4 child |
 
Thứ tự tạo stack suy ra từ các `!GetAtt`: `network` → `security` → `database` → `compute`.
 
---
 
## 7. Lưu ý khi dùng và khi vấn đáp
 
- **Giá trị `Owner` mặc định khác nhau** giữa các file (`huynq` ở `main`, `network`, `compute`; `nguyennp` ở `security`, `database`). Không gây lỗi vì parent luôn truyền `Owner` xuống mọi child, nên giá trị thực tế là giá trị người dùng nhập ở `main`.
- **`CpuAlarmThreshold` xuất hiện ở hai template** với default khác nhau: `80` ở `database` (alarm RDS), `70` ở `compute` (alarm EC2). Parent không truyền nên không đổi được từ file parameter; muốn đổi phải sửa `Default` trong template hoặc thêm dòng truyền ở `main.yaml`.
- **`SshAllowedCidr` chỉ kiểm tra định dạng CIDR**, không cấm `0.0.0.0/0`. Khi demo nên dùng `<IP của nhóm>/32` (US-5.4).
- **`DBPassword` chỉ nhận chữ và số** (8 đến 41 ký tự). Ký tự đặc biệt sẽ bị `AllowedPattern` từ chối ngay khi tạo stack.
- **`DBName` ở `compute`** không có `Default` để buộc giá trị luôn đến từ parent, nhờ vậy luôn khớp với database thật.
 
---
 
## 8. Checklist đối chiếu (rà ở tuần 4)
 
- [x] Liệt kê tên parameter thật của từng template, so với bảng ở trên, không thiếu không thừa:
  ```bash
  cfn-lint templates/*.yaml   # đảm bảo template hợp lệ trước
  for f in templates/*.yaml; do echo "== $f"; \
    python3 -c "import sys,yaml; yaml.SafeLoader.add_multi_constructor('!', lambda l,s,n: None); \
    print('\n'.join(yaml.safe_load(open('$f')).get('Parameters',{}).keys()))"; done
  ```
- [x] Mọi ô **Default**, **Allowed**, **Ý nghĩa** đã điền (hoặc ghi `—`)
- [x] Parameter có `NoEcho` được đánh dấu rõ
- [x] Bảng mục 6 khớp với `main.yaml`
 
