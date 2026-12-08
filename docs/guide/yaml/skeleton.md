## 1. Khung xương: template là gì

Một template CloudFormation gồm **các mục cấp cao nhất (top-level section)**, mỗi mục có một vai trò riêng. Trong 8 mục tồn tại, **chỉ có `Resources` là bắt buộc**. Phần còn lại tùy chọn, nhưng đề tài của bạn yêu cầu dùng đủ `Parameters`, `Mappings`, `Conditions`, `Outputs`.

Analogy: mỗi template giống **một hàm trong lập trình** (project-structure.md của bạn cũng ví như vậy):

| Mục template | Giống gì trong hàm |
|---|---|
| `Parameters` | Tham số truyền vào hàm |
| `Mappings` | Bảng hằng số (như `Dictionary` / `switch-case` cố định) |
| `Conditions` | Biểu thức boolean (`bool isProd = env == "prod"`) |
| `Resources` | **Thân hàm**: việc thật sự cần làm |
| `Outputs` | Giá trị `return` của hàm |

Điểm khác với hàm thật: thân hàm không chạy tuần tự, mà là **danh sách khai báo** mà CloudFormation tự sắp thứ tự.

## 2. Bộ khung đầy đủ

```yaml
AWSTemplateFormatVersion: "2010-09-09"   # 1. phiên bản định dạng
Description: Network - VPC va subnet     # 2. mô tả template

Parameters:      # 3. đầu vào
Mappings:        # 4. bảng tra cứu cố định
Conditions:      # 5. điều kiện đúng/sai
Resources:       # 6. cái cần tạo (BẮT BUỘC)
Outputs:         # 7. đầu ra
```

Thứ tự trên là **quy ước dễ đọc**, CloudFormation không bắt buộc. Hai mục còn lại (`Metadata`, `Transform`) dự án này chưa cần, bỏ qua.

---

## 3. Từng mục: là gì, để làm gì, dùng trong project của bạn ra sao

### 3.1. `AWSTemplateFormatVersion` và `Description`
- `AWSTemplateFormatVersion` chỉ có **một giá trị hợp lệ**: `"2010-09-09"`. Nó đánh dấu phiên bản cú pháp, không phải ngày tháng bạn viết. Có nháy vì nếu không YAML sẽ hiểu là **kiểu ngày**, đây chính là bẫy kiểu dữ liệu bạn vừa học.
- `Description` là chuỗi mô tả hiện trên Console. Nên viết, nhưng nó không ảnh hưởng hạ tầng.

### 3.2. `Parameters`: ô nhập liệu

**Bản chất:** giá trị được truyền vào **lúc tạo stack**. Cùng một template, đổi parameter là ra hạ tầng khác. Đây là cách chứng minh tái sử dụng (D2).

```yaml
Parameters:
  Environment:
    Type: String
    Default: dev
    AllowedValues: [dev, prod]       # chỉ cho nhập 2 giá trị này
    Description: Moi truong deploy

  VpcCidr:
    Type: String
    Default: 10.0.0.0/16
    AllowedPattern: '^(\d{1,3}\.){3}\d{1,3}/\d{1,2}$'   # kiểm tra dạng CIDR

  DBPassword:
    Type: String
    NoEcho: true                     # che giá trị trên Console/log
    MinLength: 8
```

Các thuộc tính trong mỗi parameter:

| Thuộc tính | Ý nghĩa |
|---|---|
| `Type` | **Bắt buộc.** Kiểu giá trị: `String`, `Number`, `List<...>`, hoặc kiểu AWS đặc biệt |
| `Default` | Giá trị mặc định. Không có Default thì người deploy **bắt buộc** truyền |
| `AllowedValues`, `AllowedPattern`, `MinLength`, `MinValue`... | Ràng buộc kiểm tra đầu vào |
| `NoEcho` | Che giá trị (dùng cho password) |

Hai điểm đáng chú ý với project:
- `AllowedValues` ở `InstanceType` chính là cách thỏa ràng buộc Learner Lab "chỉ nano đến large".
- Kiểu AWS đặc biệt như `AWS::EC2::VPC::Id` hay `AWS::SSM::Parameter::Value<AWS::EC2::Image::Id>` giúp CFN **kiểm tra giá trị có thật tồn tại** hoặc tự lấy giá trị mới nhất (AMI) lúc deploy.

**Cách dùng giá trị:** `!Ref Environment` trả về giá trị người nhập.

### 3.3. `Mappings`: bảng tra cứu cố định

**Bản chất:** dữ liệu **viết cứng trong template**, không đổi lúc deploy, tra ra bằng khóa. Khác `Parameters` ở chỗ: Parameters là người dùng nhập, Mappings là tác giả template định sẵn.

Cấu trúc **hai tầng khóa**:

```yaml
Mappings:
  EnvConfig:                  # tên bảng
    dev:                      # khóa tầng 1
      InstanceType: t3.micro  # khóa tầng 2 : giá trị
      DBClass: db.t3.micro
    prod:
      InstanceType: t3.small
      DBClass: db.t3.small
```

Tra bằng `!FindInMap [Tên bảng, Khóa 1, Khóa 2]`:

```yaml
InstanceType: !FindInMap [EnvConfig, !Ref Environment, InstanceType]
#                          bảng      khóa 1 (từ Parameter)  khóa 2
```
Nếu `Environment = dev` thì kết quả `t3.micro`.

**Mappings và Parameters phối hợp:** Parameter `Environment` làm khóa để chọn dòng trong bảng. Nhờ vậy người deploy chỉ nhập "dev" hay "prod", còn cả bộ cấu hình tương ứng tự chọn ra. Đây là mẫu thiết kế đúng để dùng trong `database.yaml`.

Giới hạn: Mappings **không chứa hàm** (`!Ref`...) trong giá trị, chỉ chứa dữ liệu tĩnh.

### 3.4. `Conditions`: quyết định có tạo hay không

**Bản chất:** mỗi condition là một biểu thức cho kết quả **true/false**, tính ra lúc deploy từ giá trị Parameters. Sau đó bạn gắn condition vào resource hoặc thuộc tính.

```yaml
Conditions:
  IsProd: !Equals [!Ref Environment, prod]    # true nếu Environment = prod
```

Có 3 cách dùng:

```yaml
# Cách 1: Chọn giá trị bằng !If [điều kiện, nếu đúng, nếu sai]
MultiAZ: !If [IsProd, true, false]

# Cách 2: Cả resource chỉ tồn tại khi điều kiện đúng
RdsCpuAlarm:
  Type: AWS::CloudWatch::Alarm
  Condition: IsProd         # dev thì resource này KHÔNG được tạo
  Properties: ...

# Cách 3: Output chỉ xuất hiện khi điều kiện đúng (cũng gắn Condition)
```

Các hàm dùng được trong Conditions: `!Equals`, `!And`, `!Or`, `!Not`. Lưu ý quan trọng: Condition chỉ so sánh **Parameters / Mappings**, **không dùng được giá trị của resource khác** (vì lúc đánh giá condition thì resource chưa được tạo).

### 3.5. `Resources`: trái tim của template

**Bản chất:** danh sách mọi thứ cần tạo. Mỗi resource có cấu trúc cố định:

```yaml
Resources:
  PublicSubnet1:                       # Logical ID: tên bạn đặt, dùng để tham chiếu
    Type: AWS::EC2::Subnet             # loại resource (bắt buộc)
    Properties:                        # cấu hình, giống các ô trên Console
      VpcId: !Ref Vpc
      CidrBlock: !Ref PublicSubnet1Cidr
      AvailabilityZone: !Select [0, !GetAZs ""]
      MapPublicIpOnLaunch: true
      Tags:
        - Key: Project
          Value: !Ref ProjectName
```

Tên `Type` có dạng `Dịch-vụ::Nhóm::Tên`, ví dụ `AWS::EC2::VPC`, `AWS::RDS::DBInstance`, `AWS::CloudFormation::Stack`. Mỗi loại có danh sách `Properties` riêng, tra trong tài liệu AWS (mục "Resource and property types reference").

Phân biệt hai thứ dễ nhầm:

| | Logical ID | Physical ID |
|---|---|---|
| Là gì | Tên trong template (`PublicSubnet1`) | ID thật AWS sinh ra (`subnet-0abc...`) |
| Ai đặt | Bạn | AWS |
| Dùng để | Tham chiếu qua lại giữa các resource | Thao tác trên Console |

`!Ref PublicSubnet1` lấy ra **Physical ID**.

Ngoài `Type` và `Properties`, resource còn có các **thuộc tính điều khiển** nằm ngang hàng với `Type`:

| Thuộc tính | Dùng để | Trong project |
|---|---|---|
| `Condition` | Tạo có điều kiện | Alarm chỉ ở prod |
| `DependsOn` | Ép thứ tự tường minh | Chỉ khi CFN không tự suy ra được |
| `DeletionPolicy` | Số phận resource khi xóa stack | `Delete` cho RDS (không để lại snapshot) |
| `UpdateReplacePolicy` | Số phận bản cũ khi bị thay thế lúc update | `Delete` cho RDS |

### 3.6. `Outputs`: giá trị trả ra

```yaml
Outputs:
  VpcId:
    Description: ID cua VPC
    Value: !Ref Vpc
  PublicSubnetIds:
    Value: !Join [",", [!Ref PublicSubnet1, !Ref PublicSubnet2]]
```

Output có hai công dụng:
1. **Hiển thị cho người dùng:** tab Outputs trên Console (ví dụ `WebURL` của parent).
2. **Truyền cho stack khác:** đây là vai trò chính trong nested stack. Parent đọc bằng `!GetAtt NetworkStack.Outputs.VpcId`.

Output chỉ truyền được **chuỗi**. Vì vậy danh sách subnet phải nối bằng `!Join` thành chuỗi `"subnet-a,subnet-b"`, child nhận lại dưới dạng `List<AWS::EC2::Subnet::Id>`.

---

## 4. Các mục nối với nhau thế nào

```
 Người deploy nhập giá trị
        │
        ▼
 ┌─────────────┐   !Ref              ┌─────────────┐
 │ Parameters  │ ──────────────────► │ Conditions  │  (true/false)
 └─────┬───────┘                     └──────┬──────┘
       │ !Ref (làm khóa)                    │ Condition / !If
       ▼                                    ▼
 ┌─────────────┐  !FindInMap         ┌─────────────────────┐
 │  Mappings   │ ──────────────────► │      Resources      │
 └─────────────┘                     │ (!Ref/!GetAtt lẫn   │
                                     │  nhau → tự sắp thứ  │
                                     │  tự tạo)            │
                                     └──────────┬──────────┘
                                                │ !Ref / !GetAtt
                                                ▼
                                        ┌─────────────┐
                                        │   Outputs   │ ──► parent / người dùng
                                        └─────────────┘
```

Thứ tự CloudFormation xử lý (độc lập với thứ tự bạn viết trong file):
1. Nhận giá trị Parameters, kiểm tra ràng buộc.
2. Đánh giá Conditions.
3. Dựng đồ thị phụ thuộc từ `!Ref` / `!GetAtt` giữa các Resource, rồi tạo theo thứ tự đó.
4. Khi xong, tính Outputs.

## 5. Khung xương trong nested stack: parent và child

Mỗi child là một template đầy đủ có khung riêng, giao tiếp với parent đúng như hàm gọi hàm:

```
main.yaml (parent)
  Parameters: Environment, ...           ← nhận từ người dùng
  Resources:
    NetworkStack:
      Type: AWS::CloudFormation::Stack
      Properties:
        TemplateURL: ...                 ← child nằm ở đâu
        Parameters:                      ← truyền vào Parameters của child
          Environment: !Ref Environment
    SecurityStack:
      Properties:
        Parameters:
          VpcId: !GetAtt NetworkStack.Outputs.VpcId   ← lấy Outputs của child khác
  Outputs:
    VpcId: !GetAtt NetworkStack.Outputs.VpcId         ← parent xuất ra ngoài
```

Ánh xạ trực tiếp:
- `Properties.Parameters` của parent → `Parameters` của child = **truyền tham số hàm**
- `Outputs` của child → `!GetAtt Child.Outputs.X` = **giá trị trả về**

Hệ quả thực tế: parameter nào của child **không có `Default`** thì parent **bắt buộc truyền**, thiếu là stack lỗi ngay.

## 6. Ai dùng mục nào trong project của bạn

| Template | Parameters | Mappings | Conditions | Resources | Outputs |
|---|---|---|---|---|---|
| `network.yaml` | CIDR, Environment | (không bắt buộc) | (không bắt buộc) | VPC, subnet, IGW... | VpcId, SubnetIds |
| `security.yaml` | VpcId, SshAllowedCidr | | | WebSG, DbSG | 2 SG ID |
| `database.yaml` | Subnet, DbSG, user/pass | **EnvConfig** | **IsProd** | DBSubnetGroup, RDS | DBEndpoint |
| `compute.yaml` | Subnet, WebSG, DBEndpoint | | | EC2, Alarm | InstanceId, WebURL |
| `main.yaml` | Tham số người dùng | | | 4 × `AWS::CloudFormation::Stack` | WebURL, DBEndpoint |

Đề tài yêu cầu dùng đủ 4 thành phần, và bạn **không cần nhét Mappings/Conditions vào mọi file**. Đặt chúng ở nơi tự nhiên nhất là `database.yaml` (theo US-4.1) là đủ, nhưng phải hiểu để giải thích khi vấn đáp.

## 7. Lỗi thường gặp ở tầng khung xương

| Lỗi | Nguyên nhân |
|---|---|
| `Template format error: At least one Resources member must be defined` | Thiếu hoặc thụt sai mục `Resources` |
| `Unresolved resource dependencies` | `!Ref` tới Logical ID không tồn tại (gõ sai tên) |
| `Parameters: [X] must have values` | Parameter không Default mà không truyền |
| `Unresolved condition dependency` | `!If` dùng tên Condition chưa khai báo |
| Logical ID có dấu gạch ngang hoặc gạch dưới | Logical ID chỉ cho chữ và số (`PublicSubnet1`, không phải `public-subnet-1`) |

## 8. Tự kiểm tra

1. Mục nào là bắt buộc duy nhất? Một template chỉ có `Resources` có hợp lệ không?
2. Khác nhau cốt lõi giữa `Parameters` và `Mappings`? Khi nào dùng cái nào?
3. `Environment` nhập `prod`, dòng `!FindInMap [EnvConfig, !Ref Environment, DBClass]` trả về gì (dùng bảng ở mục 3.3)?
4. Vì sao Condition không thể kiểm tra "VPC đã có chưa" bằng cách tham chiếu resource?
5. `!Ref PublicSubnet1` trả về Logical ID hay Physical ID?

Trả lời xong, gửi tôi chấm. Sau đó chúng ta sẽ đi vào các **hàm nội tại** (`!Ref`, `!GetAtt`, `!Sub`, `!Join`, `!Select`, `!GetAZs`, `!FindInMap`, `!If`), đây là phần trả lời trực tiếp hai câu tự kiểm tra của US-1.3.