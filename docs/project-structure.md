# Project Structure: Cấu trúc thư mục & vai trò từng thành phần

> **Đề tài:** Infrastructure as Code với AWS CloudFormation Nested Stacks
> **Liên quan:** `project-overview.md` (yêu cầu), `project-backlog.md` (module & user story).
> **Mục đích:** thống nhất repo để mỗi file có **một chỗ duy nhất** và **một người chịu trách nhiệm chính**. Nhờ vậy 2 thành viên không sửa chồng lên nhau.

---

## 1. Cây thư mục hoàn chỉnh

```
cfn-nested-stacks/
│
├── README.md                    # Cửa vào của repo: giới thiệu + cách deploy/xóa
├── project-overview.md          # Đề bài, ràng buộc, kiến trúc đề xuất (nguồn gốc)
├── project-backlog.md           # Module & User Story theo tuần
├── project-structure.md         # File này
├── .gitignore                   # Chặn commit password, file local, file rác
├── .cfnlintrc                   # Cấu hình cfn-lint (lint cho cả 2 region)
│
├── templates/                   # ★ TRÁI TIM CỦA PROJECT: toàn bộ hạ tầng dạng code
│   ├── main.yaml                #   Parent stack: ghép các child, nhận tham số người dùng
│   ├── network.yaml             #   Child: VPC, 4 subnet, IGW, route table
│   ├── security.yaml            #   Child: WebSG, DbSG (theo quyết định US-1.2)
│   ├── database.yaml            #   Child: DB Subnet Group, RDS, (alarm RDS)
│   └── compute.yaml             #   Child: EC2 + UserData web app, CloudWatch Alarm
│
├── parameters/                  # Giá trị tham số cho từng môi trường/region
│   ├── dev-us-east-1.json
│   ├── dev-us-west-2.json
│   └── example.local.json       # Mẫu file chứa password (bản thật *.local.json bị ignore)
│
├── scripts/                     # Tự động hóa thao tác lặp lại mỗi buổi
│   ├── config.sh                #   Biến dùng chung: tên project, tên stack, tên bucket
│   ├── upload-templates.sh      #   cfn-lint → sync templates/ lên S3 theo region
│   ├── deploy.sh                #   Tạo/cập nhật stack theo region, chờ COMPLETE
│   └── delete.sh                #   Xóa stack theo region, chờ DELETE_COMPLETE
│
├── docs/                        # Tài liệu nộp kèm và tài liệu nội bộ
│   ├── parameters.md            #   D5: bảng mô tả mọi parameter
│   ├── architecture.drawio      #   File gốc sơ đồ (sửa được)
│   ├── architecture.png         #   Ảnh xuất ra để chèn README/báo cáo
│   ├── worklog.md               #   Worklog 4 tuần: vai trò, giờ, phần AI hỗ trợ
│   ├── cost-report.md           #   Báo cáo chi phí cuối đợt
│   └── report/                  #   Báo cáo cuối kỳ (file Word/PDF theo mẫu GV)
│
└── evidence/                    # Ảnh bằng chứng, chia theo tuần
    ├── tuan-1/
    ├── tuan-2/
    ├── tuan-3/
    └── tuan-4/
```

> **Về `security.yaml`:** file này tồn tại nếu nhóm chọn phương án (b) ở US-1.2. Nếu chọn (a) (đặt SG trong `network.yaml`) thì xóa file này khỏi cây và cập nhật lại mục 2.2 + bảng sở hữu ở mục 3.

---

## 2. Vai trò từng thành phần

Hãy hình dung repo như một **công trình xây dựng**:
- `templates/` là **bản vẽ kỹ thuật**.
- `parameters/` là **phiếu thông số** cho từng công trường (region).
- `scripts/` là **đội thi công** làm đúng các bước mỗi lần.
- `docs/` là **hồ sơ nghiệm thu**.
- `evidence/` là **ảnh chụp hiện trường**.

### 2.1. File ở thư mục gốc

| File | Vai trò | Ai sửa | Khi nào |
|---|---|---|---|
| `README.md` | Người lạ (hoặc giảng viên) mở repo ra đọc đầu tiên. Gồm: đề tài là gì, sơ đồ, cần cài gì, các lệnh deploy/xóa, link tới `docs/parameters.md`. | A (US-11.3) | Tạo tuần 1, hoàn thiện tuần 4 |
| `project-overview.md` | **Nguồn sự thật về yêu cầu**. Mọi quyết định thiết kế đã chốt (vị trí SG, engine DB, câu trả lời của GV) đều ghi lại ở đây. | A+B | Khi có quyết định mới |
| `project-backlog.md` | Danh sách việc phải làm và tiến độ. | A+B | Mỗi buổi (cập nhật trạng thái) |
| `project-structure.md` | Quy ước repo, tức file này. | A+B | Khi thêm/bớt thư mục |
| `.gitignore` | Ngăn commit nhầm password và file rác. Xem nội dung mẫu ở mục 5. | A (US-0.1) | Tuần 1 |
| `.cfnlintrc` | Cấu hình để `cfn-lint` kiểm tra template theo **cả `us-east-1` và `us-west-2`**. Lint sẽ báo lỗi nếu dùng thứ không tồn tại ở 1 trong 2 region. | A | Tuần 1 |

### 2.2. `templates/`: hạ tầng dạng code

Đây là phần **được chấm điểm nhiều nhất**. Mỗi file là một "module" độc lập, giao tiếp với nhau **chỉ qua Parameters (đầu vào) và Outputs (đầu ra)**.

Có thể so sánh như sau: mỗi child template giống một **hàm** trong lập trình. Parameters là **tham số hàm**, Outputs là **giá trị trả về**. `main.yaml` là hàm `main()` gọi các hàm con theo thứ tự rồi truyền kết quả của hàm này cho hàm kia.

| File | Tạo ra gì | Nhận vào (Parameters chính) | Trả ra (Outputs) |
|---|---|---|---|
| `main.yaml` | 4 resource `AWS::CloudFormation::Stack` trỏ tới các file dưới trên S3 | Tham số người dùng nhập: `Environment`, `ProjectName`, `Owner`, `TemplateBucket`, `InstanceType`, `DBUsername`, `DBPassword`, `SshAllowedCidr` | `WebURL`, `DBEndpoint`, `VpcId` |
| `network.yaml` | VPC, 2 public + 2 private subnet trên 2 AZ, IGW, route table | `VpcCidr`, các subnet CIDR, `Environment` | `VpcId`, `PublicSubnetIds`, `PrivateSubnetIds` |
| `security.yaml` | `WebSG` (80 từ Internet, 22 từ IP nhóm), `DbSG` (port DB chỉ từ `WebSG`) | `VpcId`, `SshAllowedCidr` | `WebSecurityGroupId`, `DbSecurityGroupId` |
| `database.yaml` | DB Subnet Group, RDS instance (+ alarm RDS nếu làm US-7.2) | `PrivateSubnetIds`, `DbSecurityGroupId`, `DBUsername`, `DBPassword`, `Environment` | `DBEndpoint`, `DBPort` |
| `compute.yaml` | EC2 (dùng `LabInstanceProfile`), UserData cài web app, CloudWatch Alarm CPU | `PublicSubnetIds`, `WebSecurityGroupId`, `DBEndpoint`, `InstanceType`, `LatestAmiId` | `InstanceId`, `PublicIP`, `WebURL` |

**Quy tắc cho thư mục này:**
1. **Outputs và Parameters của child là "hợp đồng" (interface).** Đổi tên hoặc xóa một Output nghĩa là `main.yaml` sẽ gãy. Muốn đổi thì phải báo người kia trước (xem mục 4).
2. Nội dung bên trong child (resource, comment, cách cấu hình) thì người phụ trách được tự sửa, miễn không đổi "hợp đồng".
3. Web app nằm **ngay trong UserData** của `compute.yaml`, không tách thư mục riêng. App chỉ để chứng minh hạ tầng chạy, nên giữ đơn giản để template tự chứa đủ (đúng tinh thần "tạo lại hoàn toàn từ template").
4. Tên file trong thư mục này phải **khớp** với tên trong `TemplateURL` của `main.yaml`.

### 2.3. `parameters/`: giá trị cho từng lần deploy

Template là **khuôn**, parameter file là **nguyên liệu đổ vào khuôn**. Cùng một khuôn, đổi file parameter là ra hạ tầng ở region khác. Đây chính là cách chứng minh D2 (deploy 2 region mà không sửa template).

| File | Vai trò |
|---|---|
| `dev-us-east-1.json` | Tham số cho region `us-east-1`. Điểm khác chính: `TemplateBucket` trỏ tới bucket của `us-east-1`. |
| `dev-us-west-2.json` | Tương tự cho `us-west-2`. |
| `example.local.json` | **Mẫu** chứa `DBPassword` với giá trị giả. Mỗi người copy thành `dev.local.json`, điền password thật. File `*.local.json` bị `.gitignore` chặn, nên password không bao giờ lên Git. |

**Quy tắc:** file `dev-*.json` được commit, nhưng **tuyệt đối không chứa password**. Password chỉ nằm trong `*.local.json`, hoặc được nhập khi chạy `deploy.sh`.

### 2.4. `scripts/`: tự động hóa

Mỗi buổi Learner Lab đều lặp lại cùng các bước: copy credentials → upload template → deploy → làm việc → xóa. Gõ tay dễ sai (quên upload, sai region, quên tag). Script biến chuỗi đó thành 1 lệnh.

| File | Vai trò | Cách dùng |
|---|---|---|
| `config.sh` | Chứa biến dùng chung: `PROJECT_NAME`, `STACK_NAME`, quy tắc đặt tên bucket theo region, giá trị tag `Project`/`Owner`. Các script khác `source` file này nên chỉ sửa ở **một chỗ**. | Không chạy trực tiếp |
| `upload-templates.sh` | Chạy `cfn-lint`. Có lỗi thì dừng. Không lỗi thì `aws s3 sync templates/` lên bucket của region. | `./scripts/upload-templates.sh us-east-1` |
| `deploy.sh` | Tự nhận biết stack đã có hay chưa để chọn create hoặc update. Gắn tag, đọc file parameter theo region, chờ đến khi `COMPLETE`. | `./scripts/deploy.sh us-west-2` |
| `delete.sh` | Xóa stack, chờ `DELETE_COMPLETE`. | `./scripts/delete.sh us-east-1` |

> Change set và drift detection **không viết script**. Nên chạy bằng lệnh tay hoặc Console để chụp ảnh preview rõ ràng và hiểu từng bước khi vấn đáp. Các lệnh mẫu đã có ở mục 7 của `project-overview.md`.

### 2.5. `docs/`: hồ sơ nghiệm thu

| File | Vai trò | Deliverable |
|---|---|---|
| `parameters.md` | Bảng mô tả **mọi** parameter của mọi template: tên, kiểu, default, giá trị cho phép, ý nghĩa, ai truyền (người dùng hay parent). | D5 |
| `architecture.drawio` | File gốc của sơ đồ. Commit file này để người kia mở ra sửa được. | |
| `architecture.png` | Ảnh xuất từ file `.drawio`, dùng chèn vào README và báo cáo. Mỗi lần sửa `.drawio` phải xuất lại ảnh. | |
| `worklog.md` | Mỗi tuần một mục: vai trò, việc làm, số giờ của từng người, phần nào có AI hỗ trợ. | Yêu cầu chung |
| `cost-report.md` | Budget đã dùng + các quyết định tiết kiệm (không NAT, t3.micro, Single-AZ, xóa stack mỗi buổi). | Yêu cầu chung |
| `report/` | Báo cáo cuối kỳ theo mẫu giảng viên. Tách thư mục riêng vì có thể có nhiều file (bản Word, bản PDF). | Báo cáo |

### 2.6. `evidence/`: ảnh bằng chứng

Mỗi tuần một thư mục, khớp với cột "Bằng chứng" trong backlog.

**Quy ước đặt tên ảnh:** `<US-id>_<mo-ta-ngan>_<region>.png`

Ví dụ:
```
evidence/tuan-1/US-2.2_network-create-complete_us-east-1.png
evidence/tuan-3/US-10.1_changeset-preview_us-east-1.png
evidence/tuan-3/US-10.2_drift-drifted_us-east-1.png
evidence/tuan-3/US-9.1_web-app_us-west-2.png
```

Đặt tên như vậy để khi viết báo cáo, nhìn tên file là biết ảnh chứng minh US nào, ở region nào. Mọi ảnh phải thấy rõ **Account ID + Region + thời gian**.

> Video demo thường nặng (vài trăm MB), **không commit lên Git**. Upload lên Google Drive/YouTube (unlisted) rồi để link trong README.

---

## 3. Phân quyền sở hữu file (tránh chồng chéo)

Mỗi file có **1 người chịu trách nhiệm chính (Owner)**. Owner là người viết và sửa chính. Người còn lại là **Reviewer**, tức người đọc lại và phải hiểu được (phục vụ vấn đáp).

| Thành phần | Owner | Reviewer | User Story |
|---|---|---|---|
| `templates/network.yaml` | A | B | US-2.1, 2.2 |
| `templates/security.yaml` | B | A | US-3.1, 5.4 |
| `templates/database.yaml` | B | A | US-4.1, 4.2, 7.2 |
| `templates/compute.yaml` | A | B | US-5.1, 5.2, 5.3 |
| CloudWatch Alarm trong `compute.yaml` | B | A | US-7.1 |
| `templates/main.yaml` | **A+B** | — | US-6.1 |
| `parameters/*` | A | B | US-8.2 |
| `scripts/*` | A | B | US-8.1, 8.2 |
| `docs/parameters.md`, `cost-report.md` | B | A | US-11.1, 11.2 |
| `docs/architecture.*` | B | A | US-1.1 |
| `README.md` | A | B | US-11.3 |
| `docs/worklog.md` | Mỗi người ghi phần của mình | — | US-0.5 |

**Hai điểm dễ đụng nhau và cách xử lý:**

1. **`main.yaml` là file chung.** Đây là nơi duy nhất cả 2 cùng sửa. Quy tắc: chỉ sửa khi đã báo người kia, và mỗi lần chỉ một người sửa (ai đang sửa thì nhắn trước trong nhóm chat).
2. **Alarm CPU nằm trong `compute.yaml` (của A) nhưng do B viết.** B viết phần Alarm ở **cuối file**, trong một khối comment riêng `# === MONITORING (owner: B) ===`. A không sửa khối này. Như vậy hai người sửa hai vùng khác nhau và Git tự merge được.

---

## 4. Quy trình làm việc với Git

Mỗi US là một nhánh. Không ai push thẳng lên `main`.

```
main ────────●──────────●──────────●───────►   (luôn deploy được)
              \        /  \        /
   feature/US-2.1-network  feature/US-4.1-database
```

1. **Tạo nhánh theo US:** `feature/US-<id>-<mo-ta>`, ví dụ `feature/US-5.1-compute`.
2. **Commit message có mã US:** `US-5.1: add EC2 instance with LabInstanceProfile`. Khi viết worklog, chỉ cần xem `git log` là biết ai làm gì.
3. **Mở Pull Request → người kia review → merge.** Bước review chính là lúc "học phần của người kia", phục vụ vấn đáp.
4. **Đổi "hợp đồng" (Parameters/Outputs của child) thì ghi rõ trong PR** để người kia cập nhật `main.yaml` và `docs/parameters.md`.
5. **Commit có AI hỗ trợ:** ghi `[AI]` trong commit message hoặc comment trong template, ví dụ `US-5.2: [AI] UserData script generated with Claude, reviewed by A`.

---

## 5. Nội dung `.gitignore` mẫu

```gitignore
# Password và tham số local — KHÔNG BAO GIỜ commit
*.local.json

# Credentials AWS lỡ copy vào repo
.aws/
credentials

# File hệ thống / editor
.DS_Store
Thumbs.db
.vscode/
.idea/

# Video demo (quá nặng, để link trong README)
*.mp4
*.mov
```

---

## 6. Thứ tự tạo thư mục theo tuần

Không cần tạo hết ngay từ đầu. Tạo theo tiến độ backlog:

| Tuần | Tạo / hoàn thiện |
|---|---|
| 1 | Toàn bộ khung thư mục (rỗng), `README.md`, `.gitignore`, `.cfnlintrc`, `templates/network.yaml`, `docs/architecture.*`, `docs/worklog.md`, `evidence/tuan-1/` |
| 2 | `templates/security.yaml`, `database.yaml`, `compute.yaml`, `main.yaml`, `parameters/dev-us-east-1.json`, `example.local.json` |
| 3 | `scripts/*`, `parameters/dev-us-west-2.json`, alarm trong template |
| 4 | `docs/parameters.md`, `cost-report.md`, `report/`, hoàn thiện `README.md` |