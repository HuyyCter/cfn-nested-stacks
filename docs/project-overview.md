# Project Overview: Infrastructure as Code với AWS CloudFormation Nested Stacks

> **Mục đích file này:** mô tả đầy đủ đề tài để thành viên nhóm và các AI hỗ trợ (ChatGPT, Claude, Amazon Q...) đọc là hiểu ngay project cần làm gì, có những ràng buộc nào và nộp những gì.
>
> **Quy ước đọc:**
> - Mục **[YÊU CẦU]** chép và diễn giải lại từ đề bài. Đây là phần **bắt buộc**, không được thay đổi.
> - Mục **[ĐỀ XUẤT]** là gợi ý kỹ thuật để hiện thực yêu cầu. Nhóm có thể điều chỉnh, và khi đã chốt thì cập nhật lại file này.
> - Mục **[CẦN XÁC NHẬN]** gồm các điểm đề bài chưa nói rõ, cần hỏi giảng viên.

---

## 1. Thông tin chung [YÊU CẦU]

| Mục | Nội dung |
|---|---|
| Môn học | Cloud Computing, đợt 2, HK1 2026-2027 |
| Tên đề tài | Infrastructure as Code (IaC) with AWS CloudFormation: Nested Stacks |
| Nhóm đề tài | DevOps & IaC |
| Mô tả gốc | Write modular CloudFormation templates (network, compute, database) using Parameters, Mappings, Conditions, and Outputs, with nested stacks. |
| Quy mô nhóm | Tối đa 2 sinh viên |
| Thời gian | 4 tuần, mỗi sinh viên tối thiểu 8 giờ/tuần |
| Môi trường | **AWS Academy Learner Lab** (bắt buộc deploy và chạy thật trên đây) |
| Region được phép | Chỉ `us-east-1` và `us-west-2` |

### 1.1. Đề tài này thực chất là gì?

Thay vì bấm tay trên AWS Console để tạo VPC, EC2, RDS, nhóm phải **viết toàn bộ hạ tầng thành file template (YAML/JSON)**. Sau đó CloudFormation đọc template và tự tạo, cập nhật hoặc xóa hạ tầng.

Có thể so sánh như sau:
- Làm tay trên Console giống như xây nhà không có bản vẽ. Xây xong thì không xây lại y hệt được.
- IaC giống như có **bản vẽ kỹ thuật**. Muốn xây lại bao nhiêu lần, ở khu đất nào (region nào), đều ra cùng một căn nhà.
- **Nested stacks** là chia bản vẽ thành nhiều bản vẽ con: điện (network), kết cấu (compute), nước (database). Một bản vẽ tổng (parent) ghép chúng lại với nhau.

Vì vậy trọng tâm chấm điểm là **chất lượng template**: module hóa, tái sử dụng, deploy được ở nhiều region, quản lý thay đổi (change set), phát hiện sai lệch (drift). Ứng dụng chạy trên hạ tầng chỉ cần đơn giản, đủ để chứng minh hạ tầng hoạt động.

---

## 2. Sản phẩm bắt buộc phải có (Deliverables) [YÊU CẦU]

| # | Sản phẩm | Ý nghĩa / cách chứng minh |
|---|---|---|
| D1 | **Ít nhất 3 child templates + 1 parent template** | Tối thiểu gồm: `network`, `compute`, `database` (con) và `main` (cha). Parent gọi các child qua resource `AWS::CloudFormation::Stack`. |
| D2 | **Deploy được ở cả `us-east-1` và `us-west-2`** | Cùng một bộ template, chỉ đổi region (và tham số nếu cần) là chạy được. Phải có ảnh chụp stack `CREATE_COMPLETE` ở cả 2 region. |
| D3 | **Một change set minh họa việc update** | Sửa template hoặc tham số → tạo change set → xem trước thay đổi → execute. Chụp màn hình phần preview của change set. |
| D4 | **Drift detection** | Cố ý sửa tay 1 resource trên Console → chạy drift detection → CloudFormation báo `DRIFTED` → chụp kết quả. |
| D5 | **Tài liệu tham số (parameter documentation)** | Bảng mô tả **mọi** parameter của mọi template: tên, kiểu, giá trị mặc định, giá trị cho phép, ý nghĩa. |
| D6 | **Templates lưu trên S3 / CodeCommit** | Nested stack bắt buộc đọc template con từ S3 (`TemplateURL`). Source code còn phải có trên Git (xem mục 7). |
| D7 | **Xóa stack sau mỗi buổi, tạo lại từ template** | Chứng minh hạ tầng tái tạo được hoàn toàn từ code. |

### Các service bắt buộc dùng
`CloudFormation`, `VPC`, `EC2`, `RDS`, `S3`.

Tuần 3 có yêu cầu thêm **CloudWatch** (monitoring).

---

## 3. Ràng buộc của môi trường Learner Lab [YÊU CẦU]

Đây là những điểm **dễ làm sai và mất điểm nhất**. Mọi thành viên và AI hỗ trợ phải tuân thủ:

| Ràng buộc | Hệ quả khi viết template |
|---|---|
| Chỉ dùng `us-east-1` / `us-west-2` | Không hard-code AZ như `us-east-1a`. Dùng `!GetAZs` + `!Select`. |
| **Không được tạo IAM user/role** | Template **không được có** `AWS::IAM::Role`, `AWS::IAM::User`, `AWS::IAM::Policy`, `AWS::IAM::InstanceProfile`. EC2 dùng instance profile có sẵn tên `LabInstanceProfile`. Service nào cần role thì dùng ARN của `LabRole`. |
| EC2 chỉ từ size `nano` đến `large` | Parameter `InstanceType` phải có `AllowedValues` giới hạn trong khoảng này (ví dụ `t3.micro`, `t3.small`, `t3.medium`). |
| Tối đa **9 instance** và **32 vCPU** chạy đồng thời mỗi region | Nếu dùng Auto Scaling thì `MaxSize` phải nhỏ. |
| EBS tối đa **100 GB**, chỉ `gp2`/`gp3` | Khai báo rõ `VolumeType: gp3` và size nhỏ (ví dụ 8–20 GB). |
| Tag mọi resource với `Project` và `Owner` | Gắn tag ở cấp stack (`--tags`) để tự lan xuống resource, và khai báo tag trực tiếp trong template cho chắc. |
| Stop/delete resource sau mỗi buổi | Thiết kế để `delete-stack` xóa sạch. Không để lại snapshot hay bucket rác (xem mục 5.5). |
| Báo cáo chi phí cuối đợt | Ghi lại budget đã dùng trong Learner Lab. Tránh resource tốn tiền như NAT Gateway (xem mục 5.6). |

---

## 4. Kiến thức CloudFormation cần nắm (bắt buộc dùng trong template)

| Thành phần | Là gì | Đề tài yêu cầu dùng để làm gì |
|---|---|---|
| **Parameters** | "Ô nhập liệu" của template, người deploy truyền giá trị vào lúc tạo stack | Instance type, CIDR, môi trường (`dev`/`prod`), DB username, password... |
| **Mappings** | Bảng tra cứu cố định dạng key → value | Tra cấu hình theo môi trường hoặc theo region (ví dụ `dev` → `t3.micro`, `prod` → `t3.small`). |
| **Conditions** | Biểu thức đúng/sai để quyết định **có tạo resource hay không** hoặc chọn giá trị | Ví dụ: `IsProd` → bật RDS Multi-AZ, tạo thêm instance. |
| **Outputs** | Giá trị stack trả ra ngoài | Child xuất `VpcId`, `SubnetIds`, `SecurityGroupId`... để parent truyền sang child khác. Parent xuất URL web, endpoint DB. |
| **Nested stack** (`AWS::CloudFormation::Stack`) | Một resource trong parent, trỏ tới template con trên S3 | Parent gọi `network` → lấy output → truyền vào `compute` và `database`. |
| **Change set** | Bản "xem trước" các thay đổi trước khi áp dụng | Chứng minh quy trình update an toàn (D3). |
| **Drift detection** | So sánh cấu hình thực tế với template | Phát hiện ai đó sửa tay ngoài template (D4). |

**Cách truyền dữ liệu giữa các nested stack:**

```yaml
# Trong parent: lấy output của child network truyền sang child compute
ComputeStack:
  Type: AWS::CloudFormation::Stack
  Properties:
    TemplateURL: !Sub "https://${TemplateBucket}.s3.${AWS::Region}.amazonaws.com/compute.yaml"
    Parameters:
      VpcId: !GetAtt NetworkStack.Outputs.VpcId
      PublicSubnetIds: !GetAtt NetworkStack.Outputs.PublicSubnetIds
```

---

## 5. Kiến trúc [ĐỀ XUẤT]

### 5.1. Sơ đồ logic

```
                        ┌────────────────────────────────────────────┐
                        │  main.yaml (PARENT STACK)                   │
                        │  Parameters: Environment, Owner, ...        │
                        └───────┬──────────────┬──────────────┬───────┘
                                │              │              │
                 Outputs: VpcId,│              │              │
                 SubnetIds      ▼              ▼              ▼
                     ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
                     │ network.yaml │ │ database.yaml│ │ compute.yaml │
                     │ VPC, Subnets,│ │ RDS, DB SG,  │ │ EC2, Web SG, │
                     │ IGW, Routes  │ │ Subnet Group │ │ CW Alarm     │
                     └──────────────┘ └──────────────┘ └──────────────┘
                                      (cần output của network; compute
                                       cần thêm DB endpoint của database)
```

### 5.2. Kiến trúc hạ tầng trong 1 region

```
VPC 10.0.0.0/16  (trải trên 2 AZ, chọn bằng !GetAZs)
├── Public Subnet A  (AZ1) ── EC2 Web Server (Amazon Linux 2023, LabInstanceProfile)
├── Public Subnet B  (AZ2)
├── Private Subnet A (AZ1) ─┐
└── Private Subnet B (AZ2) ─┴─ RDS (MySQL/PostgreSQL, DB Subnet Group cần ≥ 2 AZ)

Internet Gateway ── Public Route Table ── Public Subnets
Private Subnets: không có route ra Internet (không dùng NAT Gateway để tiết kiệm chi phí)

Security Groups:
  WebSG : cho phép 80 (HTTP) từ 0.0.0.0/0; 22 (SSH) chỉ từ IP nhóm (parameter)
  DbSG  : cho phép 3306/5432 CHỈ từ WebSG (tham chiếu SG, không dùng CIDR)

S3 bucket (tạo thủ công 1 lần mỗi region, nằm ngoài stack): chứa các template con
CloudWatch: Alarm CPU của EC2 (và có thể thêm alarm cho RDS)
```

### 5.3. Phân chia nội dung các template

| Template | Resource chính | Parameters | Outputs |
|---|---|---|---|
| `main.yaml` (parent) | 3 × `AWS::CloudFormation::Stack` | `Environment` (dev/prod), `ProjectName`, `Owner`, `TemplateBucket`, `InstanceType`, `DBUsername`, `DBPassword` (NoEcho), `SshAllowedCidr` | `WebURL`, `DBEndpoint`, `VpcId` |
| `network.yaml` | VPC, 4 subnet, IGW, route table, association | `VpcCidr`, các subnet CIDR, `Environment` | `VpcId`, `PublicSubnetIds`, `PrivateSubnetIds` |
| `database.yaml` | `DBSubnetGroup`, `DbSG`, `DBInstance` | `VpcId`, `PrivateSubnetIds`, `WebSecurityGroupId`, `DBInstanceClass`, `DBUsername`, `DBPassword`, `Environment` | `DBEndpoint`, `DBPort` |
| `compute.yaml` | `WebSG`, EC2 instance (UserData cài web app), CloudWatch Alarm | `VpcId`, `PublicSubnetIds`, `InstanceType`, `LatestAmiId`, `DBEndpoint`, `Environment` | `InstanceId`, `PublicIP`, `WebURL`, `WebSecurityGroupId` |

> **Lưu ý thứ tự phụ thuộc:** `DbSG` cần ID của `WebSG`, còn web app cần `DBEndpoint`. Để tránh phụ thuộc vòng, có 2 cách:
> (a) tách `WebSG` ra đặt trong `network.yaml`, hoặc
> (b) tạo 1 template `security.yaml` riêng chứa cả 2 SG (khi đó có 4 child, vẫn thỏa "ít nhất 3").
> Nhóm chọn một cách và ghi lại vào đây.

### 5.4. Cách dùng Parameters / Mappings / Conditions (để chắc chắn đủ điểm)

- **Mappings, ví dụ theo môi trường:**
  ```yaml
  Mappings:
    EnvConfig:
      dev:  { InstanceType: t3.micro, DBClass: db.t3.micro, MultiAZ: "false" }
      prod: { InstanceType: t3.small, DBClass: db.t3.small, MultiAZ: "true" }
  ```
- **AMI đa region:** có 2 lựa chọn.
  - Mapping theo region (`us-east-1` → `ami-xxx`, `us-west-2` → `ami-yyy`). Thể hiện rõ việc dùng Mappings, nhưng AMI ID có thể bị cũ.
  - Parameter kiểu SSM `AWS::SSM::Parameter::Value<AWS::EC2::Image::Id>` với giá trị mặc định `/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64`. Luôn lấy AMI mới nhất ở mọi region. **Khuyến nghị cách này**, còn Mappings dùng cho cấu hình môi trường.
- **Conditions, ví dụ:**
  ```yaml
  Conditions:
    IsProd: !Equals [!Ref Environment, prod]
  # Dùng: MultiAZ: !If [IsProd, true, false]
  #       hoặc tạo thêm alarm/instance thứ 2 chỉ khi IsProd
  ```
- **Outputs:** mọi child đều phải có Outputs, và parent dùng `!GetAtt <Child>.Outputs.<Name>`.

### 5.5. Thiết kế để xóa sạch (bắt buộc vì phải xóa stack mỗi buổi)

- RDS: đặt `DeletionPolicy: Delete` và `DeleteAutomatedBackups: true`, `BackupRetentionPeriod: 0` (cho dev). **Mặc định RDS sẽ tạo snapshot khi xóa stack**, snapshot vẫn tốn tiền và để lại rác.
- RDS: `DeletionProtection: false`.
- S3 bucket chứa template: **tạo ngoài stack** (thủ công hoặc bằng script) để không bị xóa theo stack. Mỗi region dùng 1 bucket riêng, ví dụ `<project>-cfn-templates-<accountid>-us-east-1`.
- Lưu ý thời gian: tạo RDS mất khoảng 10–15 phút, xóa cũng mất vài phút. Lên kế hoạch buổi làm cho phù hợp.

### 5.6. Tối ưu chi phí

- **Không dùng NAT Gateway** (tính tiền theo giờ, dễ đốt budget). RDS nằm private subnet thì không cần ra Internet.
- EC2 `t3.micro`, RDS `db.t3.micro`, Single-AZ ở `dev`. Chỉ bật Multi-AZ qua Condition khi demo `prod`.
- EBS gp3 8–20 GB.
- Xóa stack ngay khi xong buổi.

---

## 6. Ứng dụng chạy trên hạ tầng [ĐỀ XUẤT]

Đề bài không yêu cầu ứng dụng phức tạp. Chỉ cần **chứng minh EC2 kết nối được RDS**, tức là tích hợp network + compute + database thành công:

- `UserData` trên EC2 cài web server (ví dụ Apache + PHP, hoặc Node.js/Python nhỏ).
- Trang web đơn giản: đọc/ghi 1 bảng trong RDS và hiển thị **region hiện tại + instance ID**. Ảnh chụp lúc demo khi đó tự chứng minh deploy đa region.
- Endpoint DB truyền vào qua parameter. Password lấy từ parameter `NoEcho` (hoặc dynamic reference tới Secrets Manager nếu Learner Lab cho phép).

---

## 7. Lưu trữ template & source code [YÊU CẦU + CẦN XÁC NHẬN]

- Đề bài ghi "Store templates on S3/CodeCommit".
  - **S3 là bắt buộc về mặt kỹ thuật:** `TemplateURL` của nested stack chỉ nhận URL S3.
  - **CodeCommit:** AWS đã ngừng nhận khách hàng mới cho CodeCommit từ 2024, nên có thể không dùng được trong Learner Lab → **[CẦN XÁC NHẬN]** với giảng viên. Nếu không dùng được thì dùng GitHub/GitLab (đề bài vẫn yêu cầu "source code/templates on Git").
- Quy trình: sửa template trên Git → chạy script upload lên S3 của **cả 2 region** → deploy.

### Cấu trúc repo [ĐỀ XUẤT]

```
cfn-nested-stacks/
├── templates/
│   ├── main.yaml
│   ├── network.yaml
│   ├── compute.yaml
│   └── database.yaml
├── parameters/
│   ├── dev-us-east-1.json
│   └── dev-us-west-2.json
├── scripts/
│   ├── upload-templates.sh     # aws s3 sync templates/ s3://<bucket-theo-region>/
│   ├── deploy.sh               # create/update stack theo region
│   └── delete.sh
├── docs/
│   ├── parameters.md           # D5: tài liệu tham số
│   ├── architecture.png        # sơ đồ kiến trúc
│   └── worklog.md              # worklog từng tuần
├── evidence/                   # ảnh chụp màn hình theo tuần
├── project-overview.md         # file này
└── README.md
```

### Lệnh tham khảo

```bash
# Kiểm tra template trước khi deploy
aws cloudformation validate-template --template-body file://templates/main.yaml
cfn-lint templates/*.yaml              # công cụ lint, cài bằng: pip install cfn-lint

# Upload template con lên S3 của region tương ứng
aws s3 sync templates/ s3://<bucket-us-east-1>/ --region us-east-1

# Tạo stack (tag Project/Owner ở cấp stack)
aws cloudformation create-stack --region us-east-1 \
  --stack-name cfn-nested-dev \
  --template-url https://<bucket-us-east-1>.s3.us-east-1.amazonaws.com/main.yaml \
  --parameters file://parameters/dev-us-east-1.json \
  --tags Key=Project,Value=<ten-project> Key=Owner,Value=<ten-sv>

# Change set (D3)
aws cloudformation create-change-set --region us-east-1 \
  --stack-name cfn-nested-dev --change-set-name update-instance-type \
  --template-url https://<bucket-us-east-1>.s3.us-east-1.amazonaws.com/main.yaml \
  --parameters ... --include-nested-stacks
aws cloudformation describe-change-set --region us-east-1 \
  --stack-name cfn-nested-dev --change-set-name update-instance-type
aws cloudformation execute-change-set ...

# Drift detection (D4) - chạy trên stack con chứa resource bị sửa tay
aws cloudformation detect-stack-drift --stack-name <ten-nested-stack-compute>
aws cloudformation describe-stack-resource-drifts --stack-name <ten-nested-stack-compute>

# Xóa
aws cloudformation delete-stack --region us-east-1 --stack-name cfn-nested-dev
```

> **Nested stack và drift:** drift detection trên parent chỉ kiểm tra resource trực tiếp của parent. Muốn thấy drift của resource bên trong child, chạy detect trên **stack con** (trên Console, chọn stack con, ví dụ `cfn-nested-dev-ComputeStack-XXXX`).

### Kịch bản demo change set & drift [ĐỀ XUẤT]

- **Change set:** đổi `InstanceType` từ `t3.micro` → `t3.small`, hoặc thêm 1 rule vào SG, hoặc thêm 1 CloudWatch Alarm. Preview cho thấy resource nào `Modify`/`Add`, và `Replacement: True/False`. Nên giải thích được cột Replacement trong buổi vấn đáp.
- **Drift:** vào Console sửa tay Security Group (thêm rule port 8080) hoặc đổi tag EC2 → chạy drift detection → thấy `MODIFIED` → sau đó update stack hoặc sửa tay lại để hết drift.

---

## 8. Kế hoạch 4 tuần [YÊU CẦU + ĐỀ XUẤT chi tiết]

Mỗi sinh viên **≥ 8 giờ/tuần**, ghi vào worklog.

| Tuần | Yêu cầu đề bài | Việc cụ thể đề xuất | Bằng chứng cần lưu |
|---|---|---|---|
| **1** | Tìm hiểu service, thiết kế kiến trúc, vẽ sơ đồ, setup nền tảng (VPC / IAM LabRole / S3...), gắn tag | Học cú pháp CloudFormation (Parameters, Mappings, Conditions, Outputs, nested stack). Vẽ sơ đồ kiến trúc. Tạo repo Git. Tạo S3 bucket template ở 2 region. Viết và deploy thử `network.yaml` độc lập. | Sơ đồ v1, ảnh S3 bucket, ảnh stack network `CREATE_COMPLETE` |
| **2** | Hiện thực chức năng lõi, test từng thành phần | Viết `database.yaml`, `compute.yaml`, `main.yaml`. Test từng child riêng, rồi test qua parent. Deploy thành công ở `us-east-1`. | Ảnh parent + 3 nested stack, ảnh Outputs, web chạy được |
| **3** | Tích hợp, bảo mật, giám sát (CloudWatch), tự động hóa/IaC | EC2 ↔ RDS kết nối được. Siết Security Group (DB chỉ nhận từ WebSG, SSH theo IP). Thêm CloudWatch Alarm. Viết script deploy/upload/delete. **Deploy ở `us-west-2`**. Thực hiện **change set** và **drift detection**. | Ảnh 2 region, ảnh change set preview, ảnh drift result, ảnh alarm |
| **4** | Kiểm thử tổng thể, tối ưu chi phí, dọn tài nguyên, viết báo cáo + demo | Test lại toàn bộ: xóa → tạo lại từ đầu ở cả 2 region. Hoàn thiện `parameters.md`. Ghi chi phí cuối. Viết báo cáo, quay video ≤ 10 phút. | Báo cáo, video, ảnh chi phí, ảnh đã xóa sạch resource |

---

## 9. Yêu cầu chung & nộp bài [YÊU CẦU]

### 9.1. Worklog hằng tuần
Mỗi tuần ghi: **vai trò của từng sinh viên** + **số giờ** + việc đã làm. Mẫu:

```markdown
## Tuần 1 (dd/mm – dd/mm)
| Sinh viên | Vai trò | Công việc | Số giờ |
|---|---|---|---|
| SV A | Network + S3 | Viết network.yaml, tạo bucket 2 region | 9 |
| SV B | Kiến trúc + docs | Vẽ sơ đồ, nghiên cứu nested stack | 8 |
```

### 9.2. Bằng chứng (evidence)
- Ảnh chụp Console/CLI phải thấy rõ **Account ID, Region và thời gian** (để đồng hồ hệ thống hoặc giờ trong CLI xuất hiện trong ảnh).
- Source code/templates trên **Git**.
- **Báo cáo** + **sơ đồ kiến trúc**.
- **Video demo tối đa 10 phút**.

### 9.3. Quy định dùng AI
- Được dùng AI để tham khảo, sinh code, debug.
- **Mọi resource phải deploy và chạy thật trên Learner Lab.**
- **Ghi rõ phần nào có AI hỗ trợ** (nên ghi luôn trong worklog hoặc comment template).
- **Phải giải thích được mọi cấu hình/dòng code khi vấn đáp.** Mỗi thành viên cần hiểu cả phần của người kia.

### 9.4. Checklist hoàn thành (Definition of Done)

- [ ] ≥ 3 child template + 1 parent template, chạy qua nested stack
- [ ] Có dùng đủ **Parameters, Mappings, Conditions, Outputs**
- [ ] Deploy thành công ở **us-east-1** (có ảnh)
- [ ] Deploy thành công ở **us-west-2** (có ảnh)
- [ ] Template lưu trên S3 (cả 2 region) + Git
- [ ] Change set minh họa update (có ảnh preview + sau khi execute)
- [ ] Drift detection (có ảnh kết quả DRIFTED)
- [ ] `docs/parameters.md` mô tả đầy đủ mọi parameter
- [ ] Không có `AWS::IAM::*` trong template; EC2 dùng `LabInstanceProfile`
- [ ] Mọi resource có tag `Project` + `Owner`
- [ ] Instance type trong khoảng nano–large; EBS gp2/gp3 ≤ 100 GB
- [ ] CloudWatch monitoring (ít nhất 1 alarm)
- [ ] Xóa stack và tạo lại từ template thành công (chứng minh tái tạo được)
- [ ] Worklog 4 tuần đầy đủ vai trò + số giờ
- [ ] Báo cáo + sơ đồ kiến trúc + video ≤ 10 phút
- [ ] Báo cáo chi phí cuối đợt
- [ ] Ghi rõ phần có AI hỗ trợ

---

## 10. Các điểm cần xác nhận với giảng viên [CẦN XÁC NHẬN]

1. CodeCommit có dùng được trong Learner Lab không? Nếu không, dùng GitHub có được chấp nhận không?
2. Có được dùng Application Load Balancer / Auto Scaling không (thuộc EC2 nhưng không liệt kê riêng)?
3. "Deployable in both regions" là phải deploy **đồng thời** hay chỉ cần **lần lượt** (deploy region này, xóa, rồi deploy region kia)?
4. Báo cáo có mẫu/format bắt buộc không?
5. Engine RDS có yêu cầu cụ thể (MySQL / PostgreSQL) không?

---

## 11. Ghi chú cho AI hỗ trợ đọc file này

Khi sinh hoặc sửa template cho project này, **bắt buộc**:
1. Không tạo bất kỳ resource `AWS::IAM::*` nào. Dùng `LabInstanceProfile` / `LabRole`.
2. Không hard-code region hay AZ. Dùng `AWS::Region`, `!GetAZs`, `!Select`.
3. Chỉ dùng instance type trong khoảng nano–large; EBS gp3, size nhỏ.
4. Gắn tag `Project` và `Owner` cho mọi resource hỗ trợ tag.
5. RDS: `DeletionPolicy: Delete`, không để lại snapshot.
6. Không dùng NAT Gateway trừ khi nhóm yêu cầu.
7. Template viết bằng YAML, có comment giải thích để sinh viên trả lời được khi vấn đáp.