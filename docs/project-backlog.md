# Project Backlog: Module & User Story theo tuần

> **Đề tài:** Infrastructure as Code với AWS CloudFormation Nested Stacks
> **File gốc:** `project-overview.md`. File này **không thay thế** file gốc, mà chuyển các yêu cầu trong đó thành backlog để nhóm làm theo từng tuần.
>
> **Cách đọc:**
> - **Module (M)** = một khối công việc lớn, tương đương 1 "feature" trong dự án phần mềm. Mỗi module thường gắn với 1 template hoặc 1 nhóm deliverable.
> - **User Story (US)** = một việc cụ thể, đủ nhỏ để 1 người làm trong 1–4 giờ, có tiêu chí nghiệm thu rõ ràng.
> - **Acceptance Criteria (AC)** = điều kiện để US được tính là **xong**. Chưa tick đủ AC thì chưa xong.
> - **Ưu tiên:** `Must` = bắt buộc theo đề (thiếu là mất điểm) · `Should` = nên có để chắc điểm/dễ vấn đáp.
> - **Phụ trách:** `A` = SV A, `B` = SV B, `A+B` = làm chung. Phân công dưới đây là **đề xuất**, nhóm chỉnh lại cho phù hợp.

---

## 0. Tổng quan

### 0.1. Vai trò (persona) dùng trong User Story

Trong dự án phần mềm, US viết theo góc nhìn "người dùng cuối". Ở đề tài IaC, "người dùng" của template là **người deploy hạ tầng**, nên dùng 3 persona sau:

| Persona | Là ai | Quan tâm điều gì |
|---|---|---|
| **DevOps** | Thành viên nhóm khi viết và deploy template | Template chạy được, tái sử dụng được, deploy nhanh, xóa sạch |
| **Người vận hành** | Người quản lý hạ tầng sau khi deploy | Theo dõi được, phát hiện sai lệch, update an toàn |
| **Giảng viên** | Người chấm điểm | Đủ deliverable, có bằng chứng, giải thích được |

### 0.2. Danh sách module

| Module | Tên | Template / sản phẩm | Tuần chính |
|---|---|---|---|
| M0 | Khởi tạo dự án & môi trường | Repo Git, S3 bucket, quy ước, worklog | 1 (+ mỗi tuần) |
| M1 | Thiết kế kiến trúc | Sơ đồ, quyết định thiết kế | 1 |
| M2 | Network | `network.yaml` | 1 |
| M3 | Security | Security Groups (trong `security.yaml` hoặc `network.yaml`) | 2 |
| M4 | Database | `database.yaml` | 2 |
| M5 | Compute & Web App | `compute.yaml` + UserData | 2–3 |
| M6 | Orchestration (Parent) | `main.yaml` | 2 |
| M7 | Monitoring | CloudWatch Alarm | 3 |
| M8 | Automation | `scripts/*.sh`, `parameters/*.json` | 3 |
| M9 | Multi-region | Deploy `us-east-1` + `us-west-2` | 3–4 |
| M10 | Change Management | Change set + Drift detection | 3 |
| M11 | Tài liệu & Chi phí | `docs/parameters.md`, báo cáo chi phí | 4 |
| M12 | Bàn giao | Báo cáo, video, chuẩn bị vấn đáp | 4 |

### 0.3. Thứ tự phụ thuộc giữa các template

```
network ──► security ──► database ──► compute
  (VPC,      (WebSG,      (cần DbSG,     (cần WebSG,
  subnets)    DbSG)        subnets)       DBEndpoint)
```

Vì vậy thứ tự làm là **Network → Security → Database → Compute → Parent**. Làm ngược thứ tự này sẽ bị kẹt vì thiếu output để truyền vào.

### 0.4. Definition of Done chung (áp dụng cho MỌI US có template)

Ngoài AC riêng, mọi US viết template chỉ được tính xong khi:

- [ ] `cfn-lint` không báo lỗi (warning thì phải hiểu lý do)
- [ ] Không có `AWS::IAM::*`
- [ ] Không hard-code region / AZ / AMI ID
- [ ] Mọi resource hỗ trợ tag đều có tag `Project` + `Owner`
- [ ] Có comment giải thích các dòng quan trọng (phục vụ vấn đáp)
- [ ] Đã commit + push lên Git, ghi rõ phần nào có AI hỗ trợ
- [ ] Ảnh bằng chứng thấy rõ **Account ID + Region + thời gian**, lưu vào `evidence/tuan-X/`

---

## TUẦN 1: Nền tảng & Network

**Mục tiêu tuần:** Có repo, có bucket ở 2 region, có sơ đồ kiến trúc, và `network.yaml` deploy độc lập thành công.

**Module trong tuần:** M0, M1, M2

### M0: Khởi tạo dự án & môi trường

#### US-0.1: Tạo repo Git và cấu trúc thư mục
- **Story:** Là DevOps, tôi muốn có repo Git với cấu trúc thư mục thống nhất, để cả 2 thành viên làm việc trên cùng một nguồn code.
- **Ưu tiên:** Must · **Ước lượng:** 1h · **Phụ trách:** A
- **AC:**
  - [ ] Repo trên GitHub/GitLab (chờ xác nhận CodeCommit, xem US-0.6), cả 2 thành viên có quyền push
  - [ ] Đúng cấu trúc thư mục ở mục 7 của `project-overview.md`
  - [ ] Có `README.md` ngắn và `.gitignore` (bỏ qua file chứa password, `*.local.json`)
  - [ ] `project-overview.md` và file backlog này nằm trong repo

#### US-0.2: Chuẩn bị môi trường làm việc
- **Story:** Là DevOps, tôi muốn cài sẵn AWS CLI và cfn-lint, để kiểm tra và deploy template bằng lệnh thay vì bấm tay.
- **Ưu tiên:** Must · **Ước lượng:** 1h/người · **Phụ trách:** A+B
- **AC:**
  - [ ] Mỗi người đã cài AWS CLI v2 và `cfn-lint`
  - [ ] Biết cách copy credentials từ Learner Lab (AWS Details → AWS CLI) vào `~/.aws/credentials`
  - [ ] Chạy `aws sts get-caller-identity` ra đúng Account ID
  - [ ] Hiểu rằng credentials Learner Lab **hết hạn khi session kết thúc**, mỗi buổi phải copy lại

#### US-0.3: Tạo S3 bucket chứa template ở 2 region
- **Story:** Là DevOps, tôi muốn có 1 bucket S3 riêng ở mỗi region, để nested stack đọc được template con qua `TemplateURL`.
- **Ưu tiên:** Must · **Ước lượng:** 1h · **Phụ trách:** A
- **Deliverable:** D6
- **AC:**
  - [ ] 2 bucket theo quy ước tên `<project>-cfn-templates-<accountid>-<region>`
  - [ ] Bucket tạo **ngoài stack** (bằng CLI hoặc Console), không bị xóa khi `delete-stack`
  - [ ] Có tag `Project` + `Owner`
  - [ ] Block Public Access bật (CloudFormation vẫn đọc được vì cùng account)
- **Bằng chứng:** ảnh 2 bucket ở 2 region

#### US-0.4: Chốt quy ước đặt tên và tag
- **Story:** Là DevOps, tôi muốn có quy ước tên stack, tên resource và tag thống nhất, để không bị lẫn khi deploy nhiều lần, nhiều region.
- **Ưu tiên:** Must · **Ước lượng:** 0.5h · **Phụ trách:** B
- **AC:**
  - [ ] Ghi vào README: tên stack (vd `cfn-nested-dev`), giá trị tag `Project`, `Owner`, `Environment`
  - [ ] Tên resource dùng `!Sub "${ProjectName}-${Environment}-<tên>"`

#### US-0.5: Worklog tuần (lặp lại mỗi tuần)
- **Story:** Là Giảng viên, tôi muốn xem worklog từng tuần có vai trò và số giờ của mỗi sinh viên, để đánh giá đóng góp cá nhân.
- **Ưu tiên:** Must · **Ước lượng:** 0.5h/tuần · **Phụ trách:** A+B
- **AC:**
  - [ ] `docs/worklog.md` có mục tuần hiện tại theo mẫu ở mục 9.1
  - [ ] Mỗi người ≥ 8 giờ, ghi việc đã làm khớp với các US đã xong
  - [ ] Ghi rõ phần nào có AI hỗ trợ

#### US-0.6: Hỏi giảng viên các điểm chưa rõ
- **Story:** Là DevOps, tôi muốn xác nhận sớm các điểm đề bài chưa rõ, để không phải làm lại ở tuần cuối.
- **Ưu tiên:** Must · **Ước lượng:** 0.5h · **Phụ trách:** B
- **AC:**
  - [ ] Đã hỏi đủ 5 câu ở mục 10 của `project-overview.md`
  - [ ] Câu trả lời được cập nhật lại vào `project-overview.md` (đổi `[CẦN XÁC NHẬN]` thành đã chốt)

### M1: Thiết kế kiến trúc

#### US-1.1: Vẽ sơ đồ kiến trúc v1
- **Story:** Là Giảng viên, tôi muốn xem sơ đồ kiến trúc, để hiểu nhóm định xây hạ tầng gì trước khi đọc template.
- **Ưu tiên:** Must · **Ước lượng:** 2h · **Phụ trách:** B
- **AC:**
  - [ ] Sơ đồ có: VPC, 2 AZ, 4 subnet, IGW, route table, EC2, RDS, 2 Security Group, S3 bucket template, CloudWatch
  - [ ] Thể hiện quan hệ parent → child stack và output nào truyền đi đâu
  - [ ] Lưu `docs/architecture.png` (vẽ bằng draw.io, dùng bộ icon AWS)

#### US-1.2: Chốt vị trí đặt Security Group
- **Story:** Là DevOps, tôi muốn chốt SG nằm ở template nào, để tránh phụ thuộc vòng giữa database và compute.
- **Ưu tiên:** Must · **Ước lượng:** 0.5h · **Phụ trách:** A+B
- **AC:**
  - [ ] Chọn 1 trong 2 phương án ở mục 5.3: (a) SG trong `network.yaml`, hoặc (b) tách `security.yaml`
  - [ ] Ghi quyết định + lý do vào `project-overview.md`
  - [ ] Cập nhật sơ đồ US-1.1 theo quyết định

#### US-1.3: Học nhanh cú pháp CloudFormation
- **Story:** Là DevOps, tôi muốn nắm Parameters, Mappings, Conditions, Outputs, nested stack, để tự viết và giải thích được template.
- **Ưu tiên:** Must · **Ước lượng:** 3h/người · **Phụ trách:** A+B
- **AC:**
  - [ ] Mỗi người tự trả lời được: `!Ref` khác `!GetAtt` thế nào? `!Sub` dùng khi nào? Parent lấy output của child bằng cú pháp gì?
  - [ ] Deploy thử 1 template "hello world" (vd 1 S3 bucket hoặc 1 VPC) rồi xóa

### M2: Network

#### US-2.1: Viết `network.yaml`
- **Story:** Là DevOps, tôi muốn 1 template network tạo VPC trên 2 AZ, để các stack khác dùng chung hạ tầng mạng.
- **Ưu tiên:** Must · **Ước lượng:** 4h · **Phụ trách:** A
- **Deliverable:** D1
- **AC:**
  - [ ] Resource: VPC, 2 public subnet, 2 private subnet, IGW, VPC Gateway Attachment, public route table + route `0.0.0.0/0` → IGW, subnet association
  - [ ] AZ chọn bằng `!Select [0, !GetAZs ""]` và `!Select [1, !GetAZs ""]`
  - [ ] Public subnet có `MapPublicIpOnLaunch: true`
  - [ ] **Không** có NAT Gateway; private subnet không có route ra Internet
  - [ ] Parameters: `ProjectName`, `Environment`, `VpcCidr`, 4 subnet CIDR (có `Default` và `AllowedPattern` kiểu CIDR)
  - [ ] Outputs: `VpcId`, `PublicSubnetIds`, `PrivateSubnetIds` (dạng chuỗi nối bằng dấu phẩy với `!Join`)

#### US-2.2: Deploy `network.yaml` độc lập
- **Story:** Là DevOps, tôi muốn deploy network như một stack riêng, để chắc nó chạy đúng trước khi ghép vào parent.
- **Ưu tiên:** Must · **Ước lượng:** 1h · **Phụ trách:** A
- **AC:**
  - [ ] Stack `CREATE_COMPLETE` ở `us-east-1`
  - [ ] Kiểm tra trên VPC Console: đủ 4 subnet ở 2 AZ khác nhau, route table đúng
  - [ ] Tab Outputs có đủ 3 output
  - [ ] Xóa stack thành công, không để lại resource
- **Bằng chứng:** ảnh stack `CREATE_COMPLETE`, ảnh Outputs, ảnh Resource map của VPC

#### US-2.3: Review chéo tuần 1
- **Story:** Là thành viên nhóm, tôi muốn hiểu phần của người kia, để trả lời được mọi câu hỏi khi vấn đáp.
- **Ưu tiên:** Should · **Ước lượng:** 1h · **Phụ trách:** A+B
- **AC:**
  - [ ] SV B giải thích lại được từng dòng của `network.yaml`
  - [ ] SV A giải thích lại được sơ đồ kiến trúc

**Tổng ước lượng tuần 1:** khoảng 17–18 giờ cho cả nhóm.

---

## TUẦN 2: Các child template + Parent

**Mục tiêu tuần:** Có đủ 3–4 child template + `main.yaml`, deploy toàn bộ qua nested stack thành công ở `us-east-1`.

**Module trong tuần:** M3, M4, M5, M6

### M3: Security

#### US-3.1: Viết Security Groups
- **Story:** Là Người vận hành, tôi muốn DB chỉ nhận kết nối từ web server, để database không bị lộ ra ngoài.
- **Ưu tiên:** Must · **Ước lượng:** 2h · **Phụ trách:** B
- **AC:**
  - [ ] Đặt đúng template đã chốt ở US-1.2
  - [ ] `WebSG`: inbound 80 từ `0.0.0.0/0`; inbound 22 chỉ từ parameter `SshAllowedCidr`
  - [ ] `DbSG`: inbound 3306 (MySQL) hoặc 5432 (PostgreSQL) với `SourceSecurityGroupId: !Ref WebSG`, **không** dùng CIDR
  - [ ] Outputs: `WebSecurityGroupId`, `DbSecurityGroupId`
  - [ ] Parameter `SshAllowedCidr` có `AllowedPattern` kiểu CIDR

### M4: Database

#### US-4.1: Viết `database.yaml`
- **Story:** Là DevOps, tôi muốn template tạo RDS trong private subnet, để web app có database mà không lộ ra Internet.
- **Ưu tiên:** Must · **Ước lượng:** 4h · **Phụ trách:** B
- **Deliverable:** D1
- **AC:**
  - [ ] Resource: `AWS::RDS::DBSubnetGroup` (2 private subnet ở 2 AZ), `AWS::RDS::DBInstance`
  - [ ] `PubliclyAccessible: false`, gắn `DbSG`
  - [ ] Parameters: `VpcId`, `PrivateSubnetIds`, `DbSecurityGroupId`, `Environment`, `DBUsername`, `DBPassword` (`NoEcho: true`, `MinLength: 8`), `DBName`
  - [ ] Có **Mappings** `EnvConfig` (dev/prod → `DBClass`) và **Condition** `IsProd` → `MultiAZ: !If [IsProd, true, false]`
  - [ ] Outputs: `DBEndpoint`, `DBPort`

#### US-4.2: Đảm bảo RDS xóa sạch
- **Story:** Là DevOps, tôi muốn xóa stack là RDS mất hẳn, không để lại snapshot, để không tốn budget và tạo lại được từ đầu.
- **Ưu tiên:** Must · **Ước lượng:** 1h · **Phụ trách:** B
- **Deliverable:** D7
- **AC:**
  - [ ] `DeletionPolicy: Delete` và `UpdateReplacePolicy: Delete` trên DBInstance
  - [ ] `DeletionProtection: false`, `DeleteAutomatedBackups: true`, `BackupRetentionPeriod: 0` cho dev
  - [ ] Sau khi xóa stack, vào RDS → Snapshots: **không có** snapshot mới
  - [ ] `StorageType: gp3` (hoặc gp2), `AllocatedStorage` nhỏ (20 GB)

### M5: Compute & Web App

#### US-5.1: Viết `compute.yaml`
- **Story:** Là DevOps, tôi muốn template tạo EC2 web server trong public subnet, để có máy chạy ứng dụng truy cập được từ Internet.
- **Ưu tiên:** Must · **Ước lượng:** 4h · **Phụ trách:** A
- **Deliverable:** D1
- **AC:**
  - [ ] `IamInstanceProfile: LabInstanceProfile` (không tự tạo role)
  - [ ] AMI lấy qua parameter kiểu `AWS::SSM::Parameter::Value<AWS::EC2::Image::Id>`, default `/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64`
  - [ ] `InstanceType` có `AllowedValues` trong khoảng nano–large (vd `t3.micro`, `t3.small`, `t3.medium`)
  - [ ] `BlockDeviceMappings`: `VolumeType: gp3`, `VolumeSize` 8–20, `DeleteOnTermination: true`
  - [ ] Nhận `DBEndpoint`, `WebSecurityGroupId`, `PublicSubnetIds` qua Parameters
  - [ ] Outputs: `InstanceId`, `PublicIP`, `WebURL`

#### US-5.2: UserData cài web app tối thiểu
- **Story:** Là Giảng viên, tôi muốn mở web và thấy region + instance ID, để xác nhận hạ tầng chạy thật và chạy ở region nào.
- **Ưu tiên:** Must · **Ước lượng:** 3h · **Phụ trách:** A
- **AC:**
  - [ ] UserData cài web server (vd Apache + PHP) và tạo trang `index`
  - [ ] Trang hiển thị region + instance ID (lấy từ Instance Metadata, dùng IMDSv2 token)
  - [ ] Truy cập `WebURL` từ trình duyệt thấy trang (tuần này chưa cần kết nối DB, để US-5.3)

### M6: Orchestration (Parent)

#### US-6.1: Viết `main.yaml` gọi các child stack
- **Story:** Là DevOps, tôi muốn 1 parent template ghép các child lại, để chỉ cần 1 lệnh là dựng toàn bộ hạ tầng.
- **Ưu tiên:** Must · **Ước lượng:** 3h · **Phụ trách:** A+B
- **Deliverable:** D1, D6
- **AC:**
  - [ ] Mỗi child là 1 resource `AWS::CloudFormation::Stack`
  - [ ] `TemplateURL: !Sub "https://${TemplateBucket}.s3.${AWS::Region}.amazonaws.com/<file>.yaml"`
  - [ ] Truyền output giữa các child bằng `!GetAtt <Child>.Outputs.<Name>` theo đúng thứ tự ở mục 0.3
  - [ ] Parameters của parent: `ProjectName`, `Environment` (`AllowedValues: [dev, prod]`), `Owner`, `TemplateBucket`, `InstanceType`, `DBUsername`, `DBPassword` (NoEcho), `SshAllowedCidr`
  - [ ] Outputs: `WebURL`, `DBEndpoint`, `VpcId`

#### US-6.2: Deploy toàn bộ qua nested stack ở `us-east-1`
- **Story:** Là DevOps, tôi muốn deploy parent và thấy mọi child được tạo tự động, để chứng minh nested stack hoạt động.
- **Ưu tiên:** Must · **Ước lượng:** 2h (RDS mất 10–15 phút) · **Phụ trách:** A+B
- **AC:**
  - [ ] Upload toàn bộ template lên bucket `us-east-1` trước khi deploy
  - [ ] Tạo stack có `--tags Key=Project,... Key=Owner,...`
  - [ ] Parent + tất cả child đều `CREATE_COMPLETE`
  - [ ] Outputs của parent có `WebURL` mở được
  - [ ] Xóa stack, kiểm tra không còn resource
- **Bằng chứng:** ảnh danh sách stack (thấy parent + các nested), ảnh Outputs, ảnh trang web

#### US-6.3: Review chéo tuần 2
- **Ưu tiên:** Should · **Ước lượng:** 1h · **Phụ trách:** A+B
- **AC:**
  - [ ] A giải thích được `database.yaml`; B giải thích được `compute.yaml` và `main.yaml`
  - [ ] Cả 2 trả lời được: "Nếu đổi thứ tự `DependsOn` / bỏ `!GetAtt` thì chuyện gì xảy ra?"

**Tổng ước lượng tuần 2:** khoảng 20–21 giờ cho cả nhóm.

---

## TUẦN 3: Tích hợp, Monitoring, Tự động hóa, Multi-region, Change Management

**Mục tiêu tuần:** EC2 nói chuyện được với RDS, có CloudWatch Alarm, có script deploy, chạy được ở `us-west-2`, có bằng chứng change set + drift.

**Module trong tuần:** M5 (tiếp), M7, M8, M9, M10

### M5: Compute & Web App (tiếp)

#### US-5.3: Web app đọc/ghi RDS
- **Story:** Là Giảng viên, tôi muốn thấy web app ghi và đọc dữ liệu từ RDS, để xác nhận network + compute + database tích hợp thành công.
- **Ưu tiên:** Must · **Ước lượng:** 3h · **Phụ trách:** A
- **AC:**
  - [ ] UserData cài thêm client/driver DB, tạo bảng nếu chưa có
  - [ ] Trang web ghi 1 bản ghi mỗi lần truy cập (vd lượt ghé thăm kèm thời gian) và hiển thị danh sách
  - [ ] Endpoint DB lấy từ parameter, password không hard-code trong template
  - [ ] Từ máy cá nhân **không** kết nối thẳng được RDS (chứng minh DB nằm private)
- **Bằng chứng:** ảnh trang web có dữ liệu từ DB + region + instance ID

#### US-5.4: Siết bảo mật
- **Story:** Là Người vận hành, tôi muốn chỉ mở đúng các port cần thiết, để giảm bề mặt tấn công.
- **Ưu tiên:** Must · **Ước lượng:** 1h · **Phụ trách:** B
- **AC:**
  - [ ] SSH chỉ mở cho IP nhóm (`SshAllowedCidr` không để `0.0.0.0/0` khi demo)
  - [ ] DbSG chỉ tham chiếu WebSG
  - [ ] Liệt kê lại trong README: port nào mở, cho ai, vì sao

### M7: Monitoring

#### US-7.1: CloudWatch Alarm cho EC2
- **Story:** Là Người vận hành, tôi muốn được cảnh báo khi CPU EC2 cao, để biết server đang quá tải.
- **Ưu tiên:** Must · **Ước lượng:** 2h · **Phụ trách:** B
- **AC:**
  - [ ] `AWS::CloudWatch::Alarm` trong `compute.yaml`, metric `CPUUtilization`, dimension `InstanceId`
  - [ ] Ngưỡng và chu kỳ lấy từ Parameters (vd `CpuAlarmThreshold`, default 70)
  - [ ] Alarm hiện trên CloudWatch Console, trạng thái `OK` hoặc `INSUFFICIENT_DATA` lúc mới tạo
- **Bằng chứng:** ảnh alarm trên Console

#### US-7.2: Alarm thêm cho RDS
- **Story:** Là Người vận hành, tôi muốn theo dõi cả database, để phát hiện DB quá tải hoặc sắp hết dung lượng.
- **Ưu tiên:** Should · **Ước lượng:** 1h · **Phụ trách:** B
- **AC:**
  - [ ] Alarm `CPUUtilization` hoặc `FreeStorageSpace` của RDS trong `database.yaml`
  - [ ] Có thể chỉ tạo khi `IsProd` (minh họa thêm cho Conditions)

### M8: Automation

#### US-8.1: Script upload template lên S3 cả 2 region
- **Story:** Là DevOps, tôi muốn 1 lệnh đẩy template lên đúng bucket của từng region, để không quên upload trước khi deploy.
- **Ưu tiên:** Must · **Ước lượng:** 1.5h · **Phụ trách:** A
- **AC:**
  - [ ] `scripts/upload-templates.sh` nhận tham số region (hoặc chạy cả 2)
  - [ ] Chạy `cfn-lint` trước, lỗi thì dừng không upload
  - [ ] Dùng `aws s3 sync templates/ s3://<bucket>/`

#### US-8.2: Script deploy & delete
- **Story:** Là DevOps, tôi muốn script tạo/cập nhật/xóa stack theo region, để thao tác giống nhau mỗi buổi và không gõ sai lệnh.
- **Ưu tiên:** Must · **Ước lượng:** 2h · **Phụ trách:** A
- **AC:**
  - [ ] `scripts/deploy.sh <region>` đọc `parameters/dev-<region>.json`, gắn tag `Project` + `Owner`, chờ đến khi `CREATE_COMPLETE` (`aws cloudformation wait`)
  - [ ] `scripts/delete.sh <region>` xóa stack và chờ `DELETE_COMPLETE`
  - [ ] Password DB **không** commit lên Git (để trong file local bị `.gitignore` hoặc nhập khi chạy)

### M9: Multi-region

#### US-9.1: Deploy ở `us-west-2`
- **Story:** Là Giảng viên, tôi muốn thấy cùng một bộ template chạy được ở `us-west-2`, để xác nhận template không phụ thuộc region.
- **Ưu tiên:** Must · **Ước lượng:** 2h · **Phụ trách:** A+B
- **Deliverable:** D2
- **AC:**
  - [ ] Không sửa dòng nào trong template, chỉ đổi region + file parameter
  - [ ] Parent + child `CREATE_COMPLETE` ở `us-west-2`
  - [ ] Trang web hiển thị `us-west-2`
- **Bằng chứng:** ảnh stack + ảnh web ở `us-west-2` (và ảnh `us-east-1` nếu deploy đồng thời, tùy kết quả US-0.6)

### M10: Change Management

#### US-10.1: Demo change set
- **Story:** Là Người vận hành, tôi muốn xem trước thay đổi trước khi update stack, để biết resource nào bị sửa hay bị thay thế.
- **Ưu tiên:** Must · **Ước lượng:** 2h · **Phụ trách:** A
- **Deliverable:** D3
- **AC:**
  - [ ] Chọn 1 thay đổi: đổi `InstanceType` `t3.micro` → `t3.small`, hoặc thêm 1 alarm
  - [ ] Upload template mới lên S3 **trước**, rồi tạo change set với `--include-nested-stacks`
  - [ ] Xem preview: cột `Action` (Add/Modify/Remove) và `Replacement` (True/False/Conditional)
  - [ ] Execute change set, stack về `UPDATE_COMPLETE`
  - [ ] Giải thích được: vì sao đổi instance type là `Replacement: False` nhưng EC2 vẫn bị stop/start
- **Bằng chứng:** ảnh preview change set + ảnh sau khi execute

#### US-10.2: Demo drift detection
- **Story:** Là Người vận hành, tôi muốn phát hiện khi ai đó sửa tay resource ngoài template, để giữ hạ tầng khớp với code.
- **Ưu tiên:** Must · **Ước lượng:** 2h · **Phụ trách:** B
- **Deliverable:** D4
- **AC:**
  - [ ] Sửa tay trên Console: thêm rule port 8080 vào WebSG (hoặc đổi tag EC2)
  - [ ] Chạy drift detection trên **stack con** chứa resource đó (không phải parent)
  - [ ] Kết quả stack `DRIFTED`, resource `MODIFIED`, xem được chi tiết Expected vs Actual
  - [ ] Sửa lại cho hết drift (xóa rule tay hoặc update stack), chạy lại thấy `IN_SYNC`
- **Bằng chứng:** ảnh `DRIFTED` + ảnh chi tiết diff + ảnh `IN_SYNC` sau khi sửa

#### US-10.3: Review chéo tuần 3
- **Ưu tiên:** Should · **Ước lượng:** 1h · **Phụ trách:** A+B
- **AC:**
  - [ ] Mỗi người tự chạy lại được change set và drift detection mà không cần người kia

**Tổng ước lượng tuần 3:** khoảng 21–22 giờ cho cả nhóm.

---

## TUẦN 4: Kiểm thử tổng thể, Tài liệu, Bàn giao

**Mục tiêu tuần:** Chứng minh tái tạo được từ đầu ở cả 2 region, hoàn thiện tài liệu, báo cáo, video, sẵn sàng vấn đáp.

**Module trong tuần:** M9 (tiếp), M11, M12

### M9: Multi-region (tiếp)

#### US-9.2: Kiểm thử xóa → tạo lại từ đầu
- **Story:** Là Giảng viên, tôi muốn thấy hạ tầng bị xóa hoàn toàn rồi dựng lại từ template, để xác nhận hạ tầng tái tạo được 100% từ code.
- **Ưu tiên:** Must · **Ước lượng:** 3h · **Phụ trách:** A+B
- **Deliverable:** D7
- **AC:**
  - [ ] Clone repo mới, chạy upload → deploy ở cả 2 region, không sửa tay gì
  - [ ] Web app chạy và đọc/ghi DB ở cả 2 region
  - [ ] Xóa stack ở cả 2 region, kiểm tra không còn: EC2, EBS volume, RDS, RDS snapshot, VPC
- **Bằng chứng:** ảnh `CREATE_COMPLETE` 2 region + ảnh Console trống sau khi xóa

### M11: Tài liệu & Chi phí

#### US-11.1: Viết `docs/parameters.md`
- **Story:** Là DevOps mới vào nhóm, tôi muốn có bảng mô tả mọi parameter, để biết cần truyền giá trị gì khi deploy.
- **Ưu tiên:** Must · **Ước lượng:** 2h · **Phụ trách:** B
- **Deliverable:** D5
- **AC:**
  - [ ] Mỗi template 1 bảng: Tên · Kiểu · Default · Allowed values/pattern · Ý nghĩa
  - [ ] Đủ **100%** parameter (đối chiếu bằng cách grep `Parameters:` trong từng file)
  - [ ] Ghi rõ parameter nào parent truyền xuống, parameter nào người dùng nhập

#### US-11.2: Báo cáo chi phí
- **Story:** Là Giảng viên, tôi muốn biết nhóm đã dùng bao nhiêu budget, để đánh giá việc tối ưu chi phí.
- **Ưu tiên:** Must · **Ước lượng:** 1h · **Phụ trách:** B
- **AC:**
  - [ ] Ảnh budget đã dùng trong Learner Lab
  - [ ] Liệt kê các quyết định tiết kiệm: không NAT Gateway, t3.micro/db.t3.micro, Single-AZ ở dev, xóa stack sau mỗi buổi

#### US-11.3: Hoàn thiện README & sơ đồ cuối
- **Ưu tiên:** Must · **Ước lượng:** 1.5h · **Phụ trách:** A
- **AC:**
  - [ ] README có: giới thiệu, sơ đồ, yêu cầu cài đặt, các bước deploy/xóa, link `parameters.md`
  - [ ] Sơ đồ kiến trúc cập nhật đúng với template cuối cùng

### M12: Bàn giao

#### US-12.1: Viết báo cáo
- **Ưu tiên:** Must · **Ước lượng:** 5h · **Phụ trách:** A+B
- **AC:**
  - [ ] Đúng format giảng viên yêu cầu (theo US-0.6)
  - [ ] Có: kiến trúc, giải thích từng template, cách dùng Parameters/Mappings/Conditions/Outputs, change set, drift, multi-region, chi phí, phân công, phần AI hỗ trợ
  - [ ] Đính kèm ảnh bằng chứng đã thu thập trong 4 tuần

#### US-12.2: Quay video demo ≤ 10 phút
- **Ưu tiên:** Must · **Ước lượng:** 3h · **Phụ trách:** A+B
- **AC:**
  - [ ] Kịch bản: giới thiệu template → deploy → web chạy → change set → drift → region thứ 2 → xóa
  - [ ] Cắt đoạn chờ RDS (có thể dùng stack đã tạo sẵn)
  - [ ] Thời lượng ≤ 10 phút

#### US-12.3: Chuẩn bị vấn đáp
- **Ưu tiên:** Must · **Ước lượng:** 2h/người · **Phụ trách:** A+B
- **AC:**
  - [ ] Mỗi người giải thích được **mọi dòng** trong mọi template, kể cả phần của người kia
  - [ ] Trả lời được các câu chắc chắn bị hỏi: vì sao không dùng NAT Gateway? Vì sao DbSG tham chiếu SG thay vì CIDR? `Replacement` trong change set nghĩa là gì? Drift trên parent khác stack con thế nào? Vì sao không tạo IAM role?

#### US-12.4: Rà checklist cuối
- **Ưu tiên:** Must · **Ước lượng:** 1h · **Phụ trách:** A+B
- **AC:**
  - [ ] Tick đủ checklist ở mục 9.4 của `project-overview.md`
  - [ ] Đối chiếu bảng truy vết ở phần dưới, deliverable nào cũng có bằng chứng

**Tổng ước lượng tuần 4:** khoảng 21–22 giờ cho cả nhóm.

#### US-12.5: Dọn dẹp tài nguyên và chụp bằng chứng
- **Story:** Là Giảng viên, tôi muốn thấy ảnh chứng minh tài nguyên đã được dọn ở cả 2 region, để xác nhận nhóm không để resource chạy tốn budget.
- **Ưu tiên:** Must · **Ước lượng:** 1h · **Phụ trách:** A+B
- **Deliverable:** D7
- **AC:**
  - [ ] Ở cả `us-east-1` và `us-west-2`: stack parent + 4 stack con ở trạng thái `DELETE_COMPLETE`
  - [ ] Không còn EC2 instance đang chạy, EBS volume, Elastic IP
  - [ ] Không còn RDS instance và RDS snapshot (Manual, System)
  - [ ] Không còn VPC và CloudWatch Alarm do stack tạo
  - [ ] Bucket S3 chứa template được giữ lại có chủ đích
  - [ ] Ảnh thấy rõ Account ID, Region, thời gian; không cắt, không sửa
- **Bằng chứng:** 19 ảnh `US-12.5_cleanup-*` trong `evidence/week-04/`

---

## Bảng truy vết: Deliverable → User Story

Dùng bảng này để chắc chắn **không sót deliverable nào**.

| Deliverable | User Story chịu trách nhiệm | Tuần |
|---|---|---|
| D1: ≥ 3 child + 1 parent | US-2.1, US-3.1, US-4.1, US-5.1, US-6.1 | 1–2 |
| D2: Deploy 2 region | US-6.2, US-9.1, US-9.2 | 2–4 |
| D3: Change set | US-10.1 | 3 |
| D4: Drift detection | US-10.2 | 3 |
| D5: Parameter documentation | US-11.1 | 4 |
| D6: Template trên S3 + Git | US-0.1, US-0.3, US-8.1 | 1, 3 |
| D7: Xóa và tạo lại | US-4.2, US-8.2, US-9.2 | 2–4 |
| Parameters / Mappings / Conditions / Outputs | US-2.1, US-4.1, US-6.1, US-7.2 | 1–3 |
| CloudWatch | US-7.1, US-7.2 | 3 |
| Không IAM, tag, giới hạn instance/EBS | DoD chung (mục 0.4) | Mọi tuần |
| Worklog, AI disclosure | US-0.5 | Mọi tuần |
| Báo cáo, video, chi phí | US-11.2, US-12.1, US-12.2 | 4 |

---

## Theo dõi tiến độ

Mỗi buổi làm việc, cập nhật trạng thái tại đây (hoặc chuyển sang GitHub Projects/Trello nếu nhóm muốn).

| Tuần | US | Trạng thái | Ghi chú |
|---|---|---|---|
| 1 | US-0.1 → US-2.3 | ⬜ Todo / 🟨 Doing / ✅ Done | |
| 2 | US-3.1 → US-6.3 | | |
| 3 | US-5.3 → US-10.3 | | |
| 4 | US-9.2 → US-12.4 | | |