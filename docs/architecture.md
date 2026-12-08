Quyết định `security.yaml` riêng là hợp lý. Nó cũng giải quyết luôn vấn đề phụ thuộc vòng: `DbSG` tham chiếu `WebSG` ngay trong cùng một file, nên `database.yaml` và `compute.yaml` không cần biết nhau về mặt SG. Tôi đã ghi quyết định này vào hồ sơ project (US-1.2).

---

## 1. Tổng quan kiến trúc

Có hai góc nhìn, bạn nên vẽ **cả hai** trên Draw.io (2 trang hoặc 2 sơ đồ):

- **Sơ đồ A, hạ tầng trong 1 region:** những gì thực sự tồn tại trên AWS.
- **Sơ đồ B, quan hệ stack:** parent gọi child nào, output nào truyền đi đâu. Giảng viên đề tài này rất quan tâm sơ đồ B vì nó chứng minh bạn hiểu nested stack (US-1.1 yêu cầu thể hiện điều này).

Cả hai region (`us-east-1`, `us-west-2`) có kiến trúc **giống hệt nhau**. Chỉ cần vẽ 1 region và ghi chú "x2 region".

---

## 2. Sơ đồ A: Hạ tầng trong 1 region

### 2.1. VPC và kế hoạch CIDR

| Thành phần | Giá trị | Ghi chú |
|---|---|---|
| VPC | `10.0.0.0/16` | Trải trên 2 AZ, AZ chọn bằng `!Select [0/1, !GetAZs ""]` |
| Public Subnet 1 | `10.0.1.0/24` (AZ1) | `MapPublicIpOnLaunch: true`, chứa EC2 |
| Public Subnet 2 | `10.0.2.0/24` (AZ2) | Dự phòng, để mở rộng (ALB/ASG nếu GV cho phép) |
| Private Subnet 1 | `10.0.11.0/24` (AZ1) | Chứa RDS |
| Private Subnet 2 | `10.0.12.0/24` (AZ2) | Bắt buộc có để DB Subnet Group đủ 2 AZ |

Quy ước: public dùng dải `.1x`, private dùng dải `.1x` cách nhau (1–2 và 11–12) để nhìn CIDR là biết public hay private.

### 2.2. Định tuyến

| Route Table | Gắn với | Route |
|---|---|---|
| Public Route Table | Public Subnet 1, 2 | `10.0.0.0/16 → local`, `0.0.0.0/0 → Internet Gateway` |
| Private Route Table | Private Subnet 1, 2 | `10.0.0.0/16 → local` (chỉ có vậy) |

- **Internet Gateway** gắn vào VPC qua `AWS::EC2::VPCGatewayAttachment`.
- **Không có NAT Gateway.** Private subnet không ra được Internet, và RDS không cần ra.
- Đề xuất nhỏ: tạo **Private Route Table riêng** (chỉ có route `local`) và gắn tường minh cho 2 private subnet. Nếu không tạo, subnet sẽ rơi về main route table, hoạt động vẫn đúng nhưng sơ đồ và code kém rõ ràng. Bạn quyết định có làm không.

### 2.3. Security Group (trong `security.yaml`)

| SG | Hướng | Giao thức / Port | Nguồn / Đích | Lý do |
|---|---|---|---|---|
| **WebSG** (gắn EC2) | Inbound | TCP 80 | `0.0.0.0/0` | Ai cũng truy cập được web |
| | Inbound | TCP 22 | `SshAllowedCidr` (IP nhóm) | Chỉ nhóm SSH được vào |
| | Outbound | All | `0.0.0.0/0` | Để EC2 tải package, nói chuyện với RDS |
| **DbSG** (gắn RDS) | Inbound | TCP 3306 | **Source SG = WebSG** | Chỉ máy có WebSG mới vào được DB |
| | Outbound | All (mặc định) | | RDS không chủ động gọi ra ngoài |

Điểm mấu chốt: DbSG nhận nguồn là **SG khác** chứ không phải CIDR. So sánh: CIDR giống việc ghi "cho người sống ở khu phố này vào", còn SG giống "chỉ cho người đeo thẻ nhân viên WebSG vào". Máy nào ra đời sau có thẻ là vào được, không cần biết IP. Đây là câu bị hỏi chắc chắn khi vấn đáp.

Về port: tôi đang giả định **MySQL (3306)** vì ghép với Apache + PHP đơn giản nhất. Câu hỏi engine nằm trong US-0.6, nên hãy vẽ 3306 trước, nếu GV yêu cầu PostgreSQL thì đổi sang 5432.

### 2.4. Compute

| Thành phần | Cấu hình |
|---|---|
| EC2 | Amazon Linux 2023 (AMI lấy qua SSM parameter), `t3.micro` ở dev, đặt trong Public Subnet 1 |
| Instance profile | `LabInstanceProfile` (có sẵn, không tạo IAM) |
| EBS | gp3, 8 GB |
| UserData | Cài Apache + PHP, trang web hiển thị region + instance ID, đọc/ghi RDS |
| CloudWatch Alarm | `CPUUtilization` của EC2 > 70% (lấy từ parameter `CpuAlarmThreshold`) |

### 2.5. Database

| Thành phần | Cấu hình |
|---|---|
| DB Subnet Group | Gồm Private Subnet 1 + 2 |
| RDS instance | MySQL, `db.t3.micro`, gp3 20 GB, `PubliclyAccessible: false`, gắn DbSG |
| Dev | Single-AZ, `BackupRetentionPeriod: 0` |
| Prod (Condition `IsProd`) | `MultiAZ: true`, standby nằm ở Private Subnet 2 |
| Xóa | `DeletionPolicy: Delete`, không để lại snapshot |

### 2.6. Thành phần nằm ngoài VPC

- **S3 bucket template**, tạo thủ công, mỗi region 1 bucket, chứa 5 file template. Bạn đã tạo ở US-0.3, nên vẽ nó **ngoài stack** (nét đứt) để thể hiện nó không bị xóa theo stack.
- **CloudWatch**, là dịch vụ cấp region, nhận metric từ EC2 (và RDS nếu làm US-7.2).

### 2.7. Luồng truy cập (vẽ bằng mũi tên đánh số)

1. Người dùng → Internet → IGW → EC2 (cổng 80)
2. Nhóm → EC2 (cổng 22, chỉ từ `SshAllowedCidr`)
3. EC2 → RDS (cổng 3306, đi trong VPC, qua kiểm soát của DbSG)
4. Internet → RDS: **bị chặn** (không có route, không có public IP, DbSG không cho)

### Mermaid, Sơ đồ A

```mermaid
flowchart TB
    User(["Người dùng<br/>(Internet)"])
    Admin(["Nhóm quản trị<br/>SshAllowedCidr"])

    subgraph REGION["AWS Region: us-east-1 / us-west-2 (kiến trúc giống nhau)"]
        direction TB
        S3[("S3 Bucket Template<br/>tạo thủ công, ngoài stack")]
        CW["CloudWatch<br/>Alarm CPU EC2"]

        subgraph VPC["VPC 10.0.0.0/16"]
            direction TB
            IGW["Internet Gateway"]
            PubRT["Public Route Table<br/>0.0.0.0/0 → IGW"]
            PriRT["Private Route Table<br/>chỉ có route local"]

            subgraph AZ1["Availability Zone 1"]
                direction TB
                subgraph PUB1["Public Subnet 1 — 10.0.1.0/24"]
                    subgraph WSG["WebSG: 80 từ Internet, 22 từ SshAllowedCidr"]
                        EC2["EC2 Web Server<br/>t3.micro + LabInstanceProfile<br/>Apache + PHP"]
                    end
                end
                subgraph PRI1["Private Subnet 1 — 10.0.11.0/24"]
                    subgraph DSG["DbSG: 3306 chỉ từ WebSG"]
                        RDS[("RDS MySQL<br/>db.t3.micro")]
                    end
                end
            end

            subgraph AZ2["Availability Zone 2"]
                direction TB
                PUB2["Public Subnet 2 — 10.0.2.0/24<br/>(dự phòng)"]
                subgraph PRI2["Private Subnet 2 — 10.0.12.0/24"]
                    RDSSB["RDS Standby<br/>chỉ khi Environment = prod"]
                end
            end
        end
    end

    User -->|"1. HTTP 80"| IGW
    Admin -->|"2. SSH 22"| IGW
    IGW --> PubRT
    PubRT --- PUB1
    PubRT --- PUB2
    IGW --> EC2
    EC2 -->|"3. MySQL 3306"| RDS
    RDS -.->|"đồng bộ (prod)"| RDSSB
    PriRT --- PRI1
    PriRT --- PRI2
    EC2 -.->|"metric CPU"| CW
    S3 -.->|"TemplateURL khi deploy"| VPC
```

---

## 3. Sơ đồ B: Quan hệ Parent → Child

### 3.1. Thứ tự và dữ liệu truyền

Parent `main.yaml` nhận tham số từ người dùng rồi gọi 4 child theo thứ tự phụ thuộc:

| Bước | Stack | Nhận từ | Trả ra (Outputs) |
|---|---|---|---|
| 1 | `NetworkStack` | `ProjectName`, `Environment`, các CIDR | `VpcId`, `PublicSubnetIds`, `PrivateSubnetIds` |
| 2 | `SecurityStack` | `VpcId` (network), `SshAllowedCidr` | `WebSecurityGroupId`, `DbSecurityGroupId` |
| 3 | `DatabaseStack` | `PrivateSubnetIds` (network), `DbSecurityGroupId` (security), `DBUsername`, `DBPassword` | `DBEndpoint`, `DBPort` |
| 4 | `ComputeStack` | `PublicSubnetIds` (network), `WebSecurityGroupId` (security), `DBEndpoint` (database), `InstanceType` | `InstanceId`, `PublicIP`, `WebURL` |

Parent xuất ra: `WebURL`, `DBEndpoint`, `VpcId`.

Thứ tự này **không cần `DependsOn`** vì CloudFormation tự suy ra từ `!GetAtt`. Ví dụ `DatabaseStack` dùng `!GetAtt NetworkStack.Outputs.PrivateSubnetIds` nên nó tự chờ Network xong.

### Mermaid, Sơ đồ B

```mermaid
flowchart LR
    Params(["Tham số người dùng<br/>ProjectName, Environment, Owner,<br/>TemplateBucket, InstanceType,<br/>DBUsername, DBPassword, SshAllowedCidr"])
    S3[("S3 Bucket<br/>chứa 4 child template")]

    subgraph PARENT["main.yaml — Parent Stack"]
        direction LR
        N["NetworkStack<br/>network.yaml<br/>VPC, 4 subnet, IGW, route table"]
        S["SecurityStack<br/>security.yaml<br/>WebSG, DbSG"]
        D["DatabaseStack<br/>database.yaml<br/>DB Subnet Group, RDS"]
        C["ComputeStack<br/>compute.yaml<br/>EC2, UserData, CW Alarm"]
    end

    Out(["Outputs của Parent<br/>WebURL, DBEndpoint, VpcId"])

    Params --> PARENT
    S3 -.->|"TemplateURL"| N
    S3 -.->|"TemplateURL"| S
    S3 -.->|"TemplateURL"| D
    S3 -.->|"TemplateURL"| C

    N -->|"VpcId"| S
    N -->|"PrivateSubnetIds"| D
    N -->|"PublicSubnetIds"| C
    S -->|"DbSecurityGroupId"| D
    S -->|"WebSecurityGroupId"| C
    D -->|"DBEndpoint"| C

    C --> Out
    D --> Out
    N --> Out
```

---

## 4. Gợi ý khi vẽ lại trên Draw.io

- Dùng bộ icon **AWS Architecture Icons** có sẵn trong Draw.io (More Shapes → AWS 19 hoặc mới nhất).
- Vẽ lồng nhau đúng chuẩn AWS: Region → VPC → AZ → Subnet. Subnet public viền **xanh lá**, private viền **xanh dương** (màu theo chuẩn AWS).
- Security Group vẽ bằng khung viền **cam/đỏ nét đứt** bao quanh EC2 và RDS, ghi rule ngay cạnh khung.
- Bucket S3 và CloudWatch vẽ bên ngoài VPC.
- Mũi tên đánh số 1→4 theo mục 2.7 và có chú thích cổng.
- Sơ đồ B đặt trên trang thứ 2 của cùng file `architecture.drawio`, xuất cả hai ra PNG.

Thứ cần bạn chốt trước khi vẽ bản cuối:
1. Có tạo Private Route Table riêng không (tôi đề xuất có).
2. Engine DB: MySQL hay PostgreSQL (đang giả định MySQL, vì US-0.6 chưa hỏi nên chưa chắc).
3. Public Subnet 2 để trống dự phòng, hay bỏ hẳn? Đề bài ghi rõ 4 subnet nên tôi giữ nguyên.

Sau khi bạn vẽ xong, đưa ảnh cho tôi xem thì tôi sẽ đối chiếu với kiến trúc này. Việc kế tiếp theo backlog là US-2.1, viết `network.yaml`.