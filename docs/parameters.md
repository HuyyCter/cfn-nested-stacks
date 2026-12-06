# Parameter Documentation (D5)

> **Mục đích:** mô tả **mọi** parameter của mọi template, để người deploy biết cần truyền giá trị gì và giảng viên kiểm tra được deliverable D5.
>
> **Cách cập nhật:** viết xong (hoặc sửa) template nào thì cập nhật ngay bảng của template đó. Không để dồn đến tuần 4.
>
> **Trạng thái:** tên và kiểu parameter bên dưới là **dự kiến** theo `project-backlog.md`. Khi template thật khác đi thì sửa theo template thật. **Template là nguồn sự thật, file này phải khớp với template.**

---

## Quy ước các cột

| Cột | Ý nghĩa |
|---|---|
| **Tên** | Tên parameter đúng như trong template |
| **Kiểu** | `Type` trong template (vd `String`, `Number`, `AWS::EC2::VPC::Id`) |
| **Default** | Giá trị mặc định. Ghi `—` nếu không có (bắt buộc truyền) |
| **Allowed** | `AllowedValues` / `AllowedPattern` / `MinLength`... Ghi `—` nếu không giới hạn |
| **Ý nghĩa** | Parameter dùng để làm gì |
| **Nguồn** | `Người dùng` = nhập khi deploy (qua file parameter) · `Parent` = `main.yaml` tự truyền xuống (từ parameter của parent hoặc từ output của child khác) |

---

## 1. `main.yaml` (Parent)

Đây là các parameter **người dùng nhập** khi deploy, qua `parameters/dev-<region>.json` hoặc `*.local.json`.

| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | | | | Người dùng |
| `Environment` | String | | `dev`, `prod` | | Người dùng |
| `Owner` | String | | | | Người dùng |
| `TemplateBucket` | String | | | | Người dùng |
| `InstanceType` | String | | | | Người dùng |
| `DBUsername` | String | | | | Người dùng |
| `DBPassword` | String (NoEcho) | — | | | Người dùng |
| `SshAllowedCidr` | String | | | | Người dùng |

---

## 2. `network.yaml`

| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | | | | Parent |
| `Environment` | String | | | | Parent |
| `VpcCidr` | String | | | | |
| `PublicSubnet1Cidr` | String | | | | |
| `PublicSubnet2Cidr` | String | | | | |
| `PrivateSubnet1Cidr` | String | | | | |
| `PrivateSubnet2Cidr` | String | | | | |

---

## 3. `security.yaml`

> Nếu nhóm chọn đặt SG trong `network.yaml` (US-1.2) thì xóa mục này và chuyển các dòng sang mục 2.

| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | | | | Parent |
| `Environment` | String | | | | Parent |
| `VpcId` | AWS::EC2::VPC::Id | — | | | Parent (output `network`) |
| `SshAllowedCidr` | String | | | | Parent |

---

## 4. `database.yaml`

| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | | | | Parent |
| `Environment` | String | | | | Parent |
| `PrivateSubnetIds` | List\<AWS::EC2::Subnet::Id\> | — | | | Parent (output `network`) |
| `DbSecurityGroupId` | AWS::EC2::SecurityGroup::Id | — | | | Parent (output `security`) |
| `DBName` | String | | | | |
| `DBUsername` | String | | | | Parent |
| `DBPassword` | String (NoEcho) | — | | | Parent |

---

## 5. `compute.yaml`

| Tên | Kiểu | Default | Allowed | Ý nghĩa | Nguồn |
|---|---|---|---|---|---|
| `ProjectName` | String | | | | Parent |
| `Environment` | String | | | | Parent |
| `PublicSubnetIds` | List\<AWS::EC2::Subnet::Id\> | — | | | Parent (output `network`) |
| `WebSecurityGroupId` | AWS::EC2::SecurityGroup::Id | — | | | Parent (output `security`) |
| `DBEndpoint` | String | — | | | Parent (output `database`) |
| `InstanceType` | String | | | | Parent |
| `LatestAmiId` | AWS::SSM::Parameter::Value\<AWS::EC2::Image::Id\> | | | | |
| `CpuAlarmThreshold` | Number | | | | |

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
| `ProjectName`, `Environment` | Parameter `main` | Tất cả child |

---

## 7. Checklist đối chiếu (rà ở tuần 4)

- [ ] Liệt kê tên parameter thật của từng template, so với bảng ở trên, không thiếu không thừa:
  ```bash
  cfn-lint templates/*.yaml   # đảm bảo template hợp lệ trước
  for f in templates/*.yaml; do echo "== $f"; \
    python3 -c "import sys,yaml; yaml.SafeLoader.add_multi_constructor('!', lambda l,s,n: None); \
    print('\n'.join(yaml.safe_load(open('$f')).get('Parameters',{}).keys()))"; done
  ```
- [ ] Mọi ô **Default**, **Allowed**, **Ý nghĩa** đã điền (hoặc ghi `—`)
- [ ] Parameter có `NoEcho` được đánh dấu rõ
- [ ] Bảng mục 6 khớp với `main.yaml`