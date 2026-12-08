## 1. Hàm nội tại là gì

**Hàm nội tại (intrinsic function)** là các hàm có sẵn của CloudFormation, dùng để **tính ra một giá trị lúc deploy**. Template YAML chỉ là dữ liệu tĩnh, hàm nội tại là chỗ duy nhất bạn "lấy giá trị từ chỗ khác" hoặc "tính toán".

Như đã nói ở bài YAML: dấu `!` là cơ chế tag của YAML, còn ý nghĩa của từng hàm do CloudFormation định nghĩa.

Analogy: template giống một bảng tính Excel. Ô thường chứa số cố định, còn hàm nội tại giống công thức kiểu `=A1+B2`, `=VLOOKUP(...)`, `=IF(...)`, nghĩa là "giá trị ô này lấy từ chỗ khác".

Mỗi hàm có **hai cách viết** tương đương:

| Dạng ngắn (dùng trong YAML) | Dạng dài |
|---|---|
| `!Ref VpcId` | `Ref: VpcId` |
| `!GetAtt Vpc.CidrBlock` | `Fn::GetAtt: [Vpc, CidrBlock]` |
| `!Sub "..."` | `Fn::Sub: "..."` |

Bạn dùng dạng ngắn. Dạng dài chỉ cần biết để đọc tài liệu AWS.

---

## 2. Bảng tổng quan 9 hàm cần nắm

| Hàm | Làm gì | Giống gì trong lập trình |
|---|---|---|
| `!Ref` | Lấy giá trị của Parameter hoặc ID của Resource | Đọc biến |
| `!GetAtt` | Lấy một **thuộc tính** của Resource (hoặc Output của stack con) | `object.property` |
| `!Sub` | Nhúng biến vào chuỗi | String interpolation `$"..{x}.."` |
| `!Join` | Nối list thành chuỗi | `string.Join(",", list)` |
| `!Select` | Chọn phần tử theo vị trí | `list[0]` |
| `!GetAZs` | Lấy danh sách AZ của region | Truy vấn môi trường |
| `!FindInMap` | Tra bảng Mappings | `dict["dev"]["DBClass"]` |
| `!If` | Chọn giá trị theo Condition | Toán tử 3 ngôi `cond ? a : b` |
| `!Equals` (+ `!And`, `!Or`, `!Not`) | So sánh, dùng trong Conditions | `==`, `&&`, `||`, `!` |

---

## 3. Từng hàm

### 3.1. `!Ref`: tham chiếu

Trả về thứ gì tùy **đối tượng** bạn tham chiếu:

| `!Ref` tới | Trả về | Ví dụ |
|---|---|---|
| Parameter | Giá trị người nhập | `!Ref Environment` → `dev` |
| Resource | **Physical ID** (thường là ID chính) | `!Ref Vpc` → `vpc-0abc123` |
| Pseudo parameter | Giá trị hệ thống | `!Ref AWS::Region` → `us-east-1` |

**Pseudo parameter** là biến có sẵn, không cần khai báo. Ba cái bạn dùng nhiều nhất:

| Tên | Giá trị |
|---|---|
| `AWS::Region` | Region đang deploy |
| `AWS::AccountId` | Account ID (055229077662 của bạn) |
| `AWS::StackName` | Tên stack hiện tại |

Ví dụ trong project:
```yaml
Subnet:
  Type: AWS::EC2::Subnet
  Properties:
    VpcId: !Ref Vpc                   # Resource → vpc-xxx
    CidrBlock: !Ref PublicSubnet1Cidr # Parameter → 10.0.1.0/24
```

Điều quan trọng nhất: **mỗi `!Ref` tới Resource tạo ra một phụ thuộc**. Dòng `VpcId: !Ref Vpc` nói với CFN "Subnet cần có Vpc trước". Đây là cách thứ tự tạo được tự suy ra.

Cảnh báo: "Physical ID" không phải lúc nào cũng là ID bạn mong. Mỗi loại resource quy định `!Ref` trả gì (VPC, Subnet, SG trả ID; RDS `DBInstance` trả **tên** instance, không phải endpoint). Tài liệu AWS của từng loại có mục "Return values → Ref" cho biết.

### 3.2. `!GetAtt`: lấy thuộc tính

Khi `!Ref` không trả đúng thứ bạn cần, dùng `!GetAtt`. Cú pháp: `!GetAtt LogicalID.TênThuộcTính`.

```yaml
# RDS: !Ref trả tên, muốn ĐỊA CHỈ kết nối thì phải GetAtt
Value: !GetAtt DBInstance.Endpoint.Address

# VPC: lấy CIDR
Value: !GetAtt Vpc.CidrBlock

# EC2: lấy IP công khai
Value: !GetAtt WebServer.PublicIp
```

Công dụng quan trọng nhất của đề tài này: **lấy Output của stack con** trong parent.

```yaml
VpcId: !GetAtt NetworkStack.Outputs.VpcId
#                 │            │       └ tên Output trong network.yaml
#                 │            └ chữ cố định "Outputs"
#                 └ Logical ID của resource AWS::CloudFormation::Stack
```

Đây là câu trả lời cho câu hỏi US-1.3: *"Parent lấy output của child bằng cú pháp gì?"*

**`!Ref` khác `!GetAtt` thế nào** (câu hỏi còn lại của US-1.3):

| | `!Ref` | `!GetAtt` |
|---|---|---|
| Trả về | **1 giá trị mặc định** do loại resource quy định (thường là ID) | **Một thuộc tính cụ thể** do bạn chọn |
| Số lựa chọn | Không có (mỗi resource 1 kết quả) | Nhiều (mỗi resource có nhiều attribute) |
| Dùng với Parameter | Có | Không |
| Ví dụ | `vpc-0abc` | `Endpoint.Address`, `PublicIp`, `Outputs.VpcId` |

Analogy: `!Ref` giống hỏi "cho tôi tên/số định danh của bạn", `!GetAtt` giống hỏi "cho tôi số điện thoại của bạn".

### 3.3. `!Sub`: nhúng biến vào chuỗi

Thay `${...}` trong chuỗi bằng giá trị thật.

```yaml
Name: !Sub "${ProjectName}-${Environment}-vpc"
# → nested-stacks-dev-vpc

TemplateURL: !Sub "https://${TemplateBucket}.s3.${AWS::Region}.amazonaws.com/network.yaml"
```

Bên trong `${...}` dùng được:
- `${TênParameter}` hoặc `${LogicalIdResource}` = giống `!Ref`
- `${Resource.Attribute}` = giống `!GetAtt`
- `${AWS::Region}`, `${AWS::AccountId}` = pseudo parameter

So sánh để thấy giá trị: không có `!Sub` thì phải viết `!Join ["", [!Ref ProjectName, "-", !Ref Environment, "-vpc"]]`, dài và khó đọc. **Mọi chỗ ghép chuỗi nên dùng `!Sub`.**

**Bẫy lớn với UserData:** script bash cũng dùng `${VAR}`. Nếu dùng `!Sub` bọc UserData, CFN sẽ cố thay biến bash và báo lỗi. Cách xử lý:
- Muốn **giữ nguyên** `${...}` cho bash, viết `${!VAR}` (dấu `!` báo "đừng thay").
- Hoặc dùng `$VAR` không ngoặc nhọn trong bash.

```yaml
UserData:
  Fn::Base64: !Sub |
    #!/bin/bash
    DB_HOST=${DBEndpoint}       # CFN thay bằng giá trị Parameter
    echo "Host: ${!DB_HOST}"    # bash nhận được ${DB_HOST}
```
Bạn sẽ gặp lại điều này ở US-5.2. UserData còn cần bọc `Fn::Base64`, bài về `compute.yaml` sẽ nói kỹ.

### 3.4. `!Join`: nối list thành chuỗi

Cú pháp: `!Join [dấu-phân-cách, [phần tử 1, phần tử 2, ...]]`.

```yaml
Value: !Join [",", [!Ref PublicSubnet1, !Ref PublicSubnet2]]
# → "subnet-aaa,subnet-bbb"
```

Dùng đúng ở chỗ `Outputs` của `network.yaml`: Output chỉ truyền được **chuỗi**, nên 2 subnet phải nối thành 1 chuỗi bằng dấu phẩy. Child nhận lại thì khai báo Parameter kiểu `List<AWS::EC2::Subnet::Id>`, CFN tự tách theo dấu phẩy.

Hàm đối ngược là `!Split [",", chuỗi]` (chuỗi → list). Bạn chưa cần dùng nhưng nên biết.

### 3.5. `!Select`: chọn phần tử theo vị trí

Cú pháp: `!Select [vị-trí, list]`. **Vị trí đếm từ 0.**

```yaml
AvailabilityZone: !Select [0, !GetAZs ""]   # AZ đầu tiên
AvailabilityZone: !Select [1, !GetAZs ""]   # AZ thứ hai

# Trong compute.yaml: chọn subnet đầu từ list nhận vào
SubnetId: !Select [0, !Ref PublicSubnetIds]
```

### 3.6. `!GetAZs`: lấy danh sách AZ

Trả về list các AZ **của region đang deploy**.

```yaml
!GetAZs ""                  # "" = region hiện tại (cách dùng thông dụng)
!GetAZs !Ref AWS::Region    # tương đương, nhưng KHÔNG viết liền được (xem bên dưới)
```

Ở `us-east-1` trả về `[us-east-1a, us-east-1b, ...]`, ở `us-west-2` trả về `[us-west-2a, ...]`. Nhờ vậy **cùng một template chạy được ở hai region** mà không hard-code `us-east-1a`. Đây chính là chỗ chứng minh D2.

Ghép `!Select` với `!GetAZs` là mẫu chuẩn: `!Select [0, !GetAZs ""]`. Hàm ngắn lồng bên trong list thì được. Nhưng hai tag ngắn liên tiếp như `!GetAZs !Ref AWS::Region` thì YAML không cho, phải viết dạng dài `Fn::GetAZs: !Ref AWS::Region`. Cách dễ nhất là dùng `""`.

### 3.7. `!FindInMap`: tra bảng Mappings

Cú pháp: `!FindInMap [TênBảng, Khóa1, Khóa2]`.

```yaml
Mappings:
  EnvConfig:
    dev:  { DBClass: db.t3.micro }
    prod: { DBClass: db.t3.small }

# Dùng:
DBInstanceClass: !FindInMap [EnvConfig, !Ref Environment, DBClass]
# Environment=dev  → db.t3.micro
# Environment=prod → db.t3.small
```
Khóa có thể là chuỗi cứng hoặc `!Ref` tới Parameter / `AWS::Region`.

### 3.8. `!If` và nhóm hàm Condition

Các hàm này dùng ở **hai chỗ khác nhau**:

| Hàm | Chỉ dùng ở | Vai trò |
|---|---|---|
| `!Equals`, `!And`, `!Or`, `!Not` | Mục `Conditions` | **Định nghĩa** điều kiện |
| `!If` | Mục `Resources` (và `Outputs`) | **Áp dụng** điều kiện |

```yaml
Conditions:
  IsProd: !Equals [!Ref Environment, prod]
  IsProdAndBig: !And
    - !Equals [!Ref Environment, prod]
    - !Equals [!Ref InstanceType, t3.medium]
  NotProd: !Not [!Condition IsProd]      # !Condition = nhắc lại condition khác

Resources:
  DBInstance:
    Type: AWS::RDS::DBInstance
    Properties:
      MultiAZ: !If [IsProd, true, false]            # chọn giá trị
      # nếu IsProd → true, ngược lại → false
```

`!If` cú pháp: `!If [TênCondition, giá-trị-nếu-đúng, giá-trị-nếu-sai]`.

Giá trị đặc biệt `!Ref AWS::NoValue` nghĩa là "coi như thuộc tính này không được khai báo":
```yaml
Iops: !If [IsProd, 3000, !Ref AWS::NoValue]    # dev thì bỏ hẳn thuộc tính Iops
```

---

## 4. Hàm lồng nhau

Hàm có thể bọc hàm. CFN tính **từ trong ra ngoài**, giống ngoặc trong toán học.

```yaml
!Select [0, !GetAZs ""]
```
Trình tự: `!GetAZs ""` ra list AZ → `!Select` lấy phần tử 0.

```yaml
!Sub "${ProjectName}-${Environment}-${AWS::Region}-vpc"
```
→ `nested-stacks-dev-us-east-1-vpc`

Tên resource theo quy ước README của bạn (`${ProjectName}-${Environment}-<tên>`) chính là `!Sub` thuần.

---

## 5. Hàm nào dùng ở đâu (trong project của bạn)

| Template | Hàm chính sẽ dùng |
|---|---|
| `network.yaml` | `!Ref`, `!Sub` (đặt tên, Tags), `!Select` + `!GetAZs` (AZ), `!Join` (Outputs) |
| `security.yaml` | `!Ref` (VpcId, `!Ref WebSG` làm nguồn cho DbSG), `!Sub` |
| `database.yaml` | `!FindInMap`, `!If`, `!Equals` (Conditions), `!GetAtt DBInstance.Endpoint.Address` |
| `compute.yaml` | `!Select` (chọn subnet), `!Sub` (UserData), `!Ref` (AMI, SG), `Fn::Base64` |
| `main.yaml` | `!Sub` (TemplateURL), `!GetAtt Child.Outputs.X` (truyền dữ liệu), `!Ref` (truyền Parameter xuống) |

## 6. Lỗi thường gặp

| Lỗi | Nguyên nhân |
|---|---|
| `Template format error: Unresolved resource dependencies [X]` | `!Ref X` hoặc `${X}` trỏ tới tên không tồn tại (gõ sai Logical ID) |
| `Template error: ... Fn::GetAtt ... does not exist` | Thuộc tính không có trên loại resource đó (`!GetAtt Vpc.Endpoint`) |
| `YAML: could not determine a constructor for the tag` khi chạy ngoài cfn-lint | Parser YAML thường không hiểu `!Ref`, cần parser của CFN. Không phải lỗi template. |
| UserData báo lỗi biến lạ | Dùng `!Sub` bọc script có `${VAR}` của bash, quên `${!VAR}` |
| `!Select` trả lỗi out-of-range | List ngắn hơn vị trí chọn |
| Output không truyền được list | Quên `!Join`, Output chỉ nhận chuỗi |

---

## 7. Tự kiểm tra

1. `!Ref` khác `!GetAtt` ở điểm nào? Muốn lấy **địa chỉ kết nối** của RDS dùng hàm nào?
2. Parent lấy `VpcId` từ child tên `NetworkStack` bằng cú pháp gì?
3. Kết quả của `!Sub "${ProjectName}-${Environment}-vpc"` khi `ProjectName=nested-stacks`, `Environment=dev`?
4. Vì sao `AvailabilityZone: us-east-1a` (viết cứng) làm template hỏng ở `us-west-2`, và thay bằng gì?
5. Vì sao Output chứa nhiều subnet phải dùng `!Join`?
6. Trong UserData dùng `!Sub`, muốn bash nhận được `${DB_HOST}` thì viết thế nào?

Trả lời xong gửi tôi chấm. Sau đó bạn đã đủ nền để đi tới **US-2.1, viết `network.yaml`**: bước tiếp theo trong backlog, lúc đó mọi kiến thức này sẽ được áp dụng thật. Cuối bài đó mình cũng sẽ đối chiếu lại với kết quả US-1.3 (mỗi người tự trả lời được `!Ref` khác `!GetAtt`, `!Sub` dùng khi nào, parent lấy output của child bằng cú pháp gì).