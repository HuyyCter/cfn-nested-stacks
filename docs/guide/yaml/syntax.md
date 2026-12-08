## 1. YAML là gì

**YAML** là một **định dạng viết dữ liệu có cấu trúc**, không phải ngôn ngữ lập trình. Nó chỉ mô tả "có những thứ gì, mỗi thứ có thuộc tính gì", chứ không có lệnh nào kiểu "làm cái này rồi làm cái kia".

Analogy: YAML giống một **tờ phiếu đăng ký** có sẵn các ô để điền. Nó chỉ chứa thông tin. Còn "người xử lý phiếu" ở đây là CloudFormation, nó đọc phiếu rồi mới đi làm việc thật.

Vị trí trong hệ thống của bạn:

```
File .yaml (chỉ là dữ liệu mô tả)
      │  được đọc bởi
      ▼
CloudFormation (parser + engine)
      │
      ▼
Tạo hạ tầng thật trên AWS
```

Bạn đã từng làm việc với JSON trong ASP.NET. YAML cùng "họ" với JSON: cùng biểu diễn object, mảng, chuỗi, số. Chỉ khác cách viết.

---

## 2. Ba cấu trúc nền tảng

Mọi file YAML chỉ xây từ 3 thứ này.

### 2.1. Key-value (cặp khóa: giá trị)
```yaml
Environment: dev
Port: 80
```
**Bắt buộc có khoảng trắng sau dấu `:`**. `Port:80` là sai.

### 2.2. Lồng nhau (nested) bằng thụt lề
```yaml
VpcCidr:
  Type: String
  Default: 10.0.0.0/16
```
`Type` và `Default` thụt vào nghĩa là chúng **thuộc về** `VpcCidr`. Giống JSON dùng `{ }`, YAML dùng thụt lề để thể hiện "ai nằm trong ai".

### 2.3. Danh sách (list) bằng dấu gạch ngang
```yaml
AllowedValues:
  - t3.micro
  - t3.small
  - t3.medium
```
Mỗi mục bắt đầu bằng `- `. Tương đương mảng `["t3.micro", "t3.small", "t3.medium"]`.

### Gộp lại: một khối thật trong project của bạn
```yaml
InstanceType:              # key
  Type: String             # key-value lồng trong InstanceType
  Default: t3.micro
  AllowedValues:           # key có giá trị là list
    - t3.micro
    - t3.small
    - t3.medium
```
Đọc nó như cây:
```
InstanceType
 ├─ Type: String
 ├─ Default: t3.micro
 └─ AllowedValues
      ├─ t3.micro
      ├─ t3.small
      └─ t3.medium
```

---

## 3. Những điểm cú pháp phải nhớ (nơi sinh lỗi nhiều nhất)

### 3.1. Thụt lề là ngữ nghĩa, không phải trang trí
- Dùng **2 dấu cách** cho mỗi cấp (chuẩn phổ biến với CloudFormation).
- **Tuyệt đối không dùng Tab.** YAML cấm Tab. VSCode nên bật "Insert Spaces".
- Lệch 1 dấu cách là đổi nghĩa hoặc báo lỗi:

```yaml
# Đúng: Type thuộc MyVpc
MyVpc:
  Type: AWS::EC2::VPC

# Sai: Type thành key ngang hàng, MyVpc rỗng
MyVpc:
Type: AWS::EC2::VPC
```

### 3.2. Comment bằng `#`
```yaml
Port: 80   # cổng HTTP
```
JSON **không có comment**. Đây là ưu điểm lớn, xem mục 6.

### 3.3. Chuỗi: khi nào cần dấu nháy
Thường không cần nháy: `Environment: dev`. Nhưng **phải đặt trong nháy** khi:

| Trường hợp | Ví dụ | Vì sao |
|---|---|---|
| Chuỗi có `: ` hoặc `#` | `Desc: "Web: port 80"` | Parser tưởng là key mới / comment |
| Chuỗi bắt đầu bằng ký tự đặc biệt `* & ! { [ % @` | `Value: "*.example.com"` | Là ký hiệu riêng của YAML |
| Muốn ép là chuỗi chứ không phải số/boolean | `MultiAZ: "false"` | Xem 3.4 |
| `!Sub` có `${...}` chứa dấu nháy | `!Sub "https://${Bucket}.s3.amazonaws.com"` | Cho an toàn |

Nháy đơn `'...'` và nháy đôi `"..."` gần như giống nhau. Chỉ khác là nháy đôi hiểu `\n`, còn nháy đơn thì không.

### 3.4. Kiểu dữ liệu tự suy ra (bẫy lớn)
YAML tự đoán kiểu:

```yaml
Port: 80            # số
Enabled: true       # boolean
Name: dev           # chuỗi
Version: 1.0        # số thực, KHÔNG phải chuỗi "1.0"
Zip: 0123           # có thể bị hiểu là số bát phân
```

Với CloudFormation, nhiều giá trị **bắt buộc là chuỗi** dù trông như số/boolean. Ví dụ trong `Mappings` mà `project-overview.md` gợi ý:
```yaml
dev:  { InstanceType: t3.micro, DBClass: db.t3.micro, MultiAZ: "false" }
```
`"false"` có nháy vì lát nữa `!Equals` so sánh chuỗi. Nếu để `false` trần, nó thành boolean và có thể so sánh sai. Quy tắc thực dụng: **mơ hồ thì thêm nháy**.

### 3.5. Chuỗi nhiều dòng: `|` và `>`
Quan trọng vì `UserData` (script cài web server) trong `compute.yaml` của bạn dài nhiều dòng.

```yaml
# | giữ nguyên xuống dòng (dùng cho script)
UserData: |
  #!/bin/bash
  yum install -y httpd
  systemctl start httpd

# > gộp các dòng thành 1 dòng (dùng cho mô tả dài)
Description: >
  Template này tạo VPC
  gồm 4 subnet trên 2 AZ
```
`|` = "literal, giữ nguyên từng dòng". `>` = "folded, gập lại thành 1 dòng".

### 3.6. Dạng viết gọn (flow style)
Có thể viết kiểu JSON trên 1 dòng:
```yaml
dev: { InstanceType: t3.micro, MultiAZ: "false" }
Subnets: [subnet-1, subnet-2]
```
Tương đương dạng nhiều dòng. Dùng cho khối ngắn, khối dài thì nên xuống dòng cho dễ đọc.

### 3.7. Khối `---` và `...`
`---` đánh dấu bắt đầu một tài liệu YAML. Template CloudFormation **không cần**, bỏ qua được.

---

## 4. YAML khác ngôn ngữ lập trình ở đâu

| | Ngôn ngữ lập trình (C#, Java) | YAML |
|---|---|---|
| Bản chất | Chạy lệnh tuần tự | **Chỉ mô tả dữ liệu** |
| Biến, hàm, vòng lặp | Có | **Không có** |
| `if/else` | Có | Không có. CloudFormation tự thêm `Conditions` và `!If` |
| Ai thực thi | CPU / runtime | **Không ai chạy YAML**. Một chương trình khác (CFN) đọc rồi hành động |
| Thứ tự dòng | Quan trọng (chạy từ trên xuống) | **Gần như không quan trọng** với CloudFormation |
| Lỗi | Báo lúc compile/run | Báo lúc parse (sai thụt lề) hoặc lúc CFN kiểm tra |

Hệ quả: những thứ trông như "logic" trong template (`!Ref`, `!GetAtt`, `!If`, `!Sub`) **không phải cú pháp YAML**. Đó là **hàm do CloudFormation định nghĩa**, viết bằng một tính năng của YAML gọi là *tag* (dấu `!`). Phân biệt rõ hai tầng này sẽ giúp bạn khỏi rối:

```
Tầng 1: YAML       → quy tắc viết (thụt lề, list, key-value, comment)
Tầng 2: CloudFormation → ý nghĩa của các key (Resources, Type, Properties) và hàm (!Ref, !Sub...)
```

Thứ tự dòng không quan trọng vì CFN tự tính thứ tự từ `!Ref`/`!GetAtt` như tôi đã nói. Bạn có thể viết `Outputs` trước `Resources`, nó vẫn chạy đúng, nhưng nên giữ thứ tự chuẩn cho dễ đọc.

---

## 5. YAML vs JSON, cùng một nội dung

**JSON:**
```json
{
  "Parameters": {
    "InstanceType": {
      "Type": "String",
      "Default": "t3.micro",
      "AllowedValues": ["t3.micro", "t3.small"]
    }
  },
  "Resources": {
    "MyVpc": {
      "Type": "AWS::EC2::VPC",
      "Properties": {
        "CidrBlock": "10.0.0.0/16",
        "Tags": [
          { "Key": "Project", "Value": { "Ref": "ProjectName" } }
        ]
      }
    }
  }
}
```

**YAML:**
```yaml
Parameters:
  InstanceType:
    Type: String
    Default: t3.micro
    AllowedValues: [t3.micro, t3.small]

Resources:
  MyVpc:
    Type: AWS::EC2::VPC
    Properties:
      CidrBlock: 10.0.0.0/16
      Tags:
        - Key: Project
          Value: !Ref ProjectName
```

| Tiêu chí | JSON | YAML |
|---|---|---|
| Dễ đọc | Nhiều `{ } " ,` gây rối | Sạch, gần như văn bản |
| Comment | **Không có** | Có (`#`) |
| Dấu phẩy, ngoặc | Thiếu 1 dấu là hỏng | Không cần |
| Chuỗi nhiều dòng (UserData) | Phải nối bằng `\n`, rất khó đọc | Dùng `|` tự nhiên |
| Hàm CFN | `{ "Ref": "X" }`, `{ "Fn::GetAtt": [..] }` dài | `!Ref X`, `!GetAtt A.B` ngắn |
| Độ dài file | Dài | Ngắn hơn khoảng 30–40% |
| Lỗi thụt lề | Không có loại lỗi này | **Có**, đây là nhược điểm |
| Máy đọc | Chặt chẽ, ít mơ hồ | Có vài bẫy kiểu dữ liệu |

---

## 6. Vì sao nên dùng YAML cho CloudFormation

1. **Comment được.** Đề tài yêu cầu "giải thích được mọi dòng khi vấn đáp". Bạn ghi comment ngay cạnh dòng code để tự nhắc. File JSON không làm được điều này. Đây là lý do lớn nhất với project của bạn.
2. **Hàm viết ngắn.** `!Ref VpcId` thay cho `{"Ref": "VpcId"}`. Template có hàng chục chỗ dùng nên khác biệt rất lớn.
3. **UserData đọc được.** Script cài Apache + PHP viết thành khối `|` nguyên bản, không bị nhồi `\n`.
4. **Diff trên Git gọn.** Mỗi dòng 1 ý nên Pull Request review dễ, hợp với quy trình bạn đã chọn (nhánh theo US, người kia review).
5. **Ít lỗi vặt.** Không còn lỗi thừa/thiếu dấu phẩy hay ngoặc như JSON.

**Nhược điểm cần chấp nhận:** sai thụt lề là hỏng. Cách phòng: VSCode bật hiển thị khoảng trắng, cài extension **YAML** (Red Hat) và **CloudFormation Linter / cfn-lint**, vì bạn đã cài `cfn-lint`, hãy chạy nó thường xuyên. Nó bắt được lỗi thụt lề và cả lỗi nghĩa.

---

## 7. Những giới hạn riêng của YAML trong CloudFormation

Không phải tính năng YAML nào cũng được CFN hỗ trợ:

- **Không hỗ trợ anchor/alias** (`&` và `*`, dùng để copy khối). Bạn sẽ thấy trong tutorial YAML chung, nhưng đừng dùng trong template.
- **Không nối trực tiếp 2 hàm dạng ngắn liên tiếp** kiểu `!GetAZs !Ref AWS::Region`. Phải viết dạng đầy đủ: `Fn::GetAZs: !Ref AWS::Region`. Hàm ngắn đặt **trong** list thì không sao, như `!Select [0, !GetAZs ""]` trong `network.yaml` của bạn.
- Mỗi hàm có **2 cách viết** tương đương: dạng ngắn `!Ref X` và dạng dài `Ref: X` (hoặc `Fn::Sub: ...`). Bạn sẽ gặp cả hai trong tài liệu AWS.

---

## 8. Bảng tóm tắt để nhớ

| Muốn | Viết |
|---|---|
| Cặp key-value | `Key: value` (có khoảng trắng sau `:`) |
| Lồng nhau | Thụt vào 2 dấu cách |
| Danh sách | `- mục` mỗi dòng, hoặc `[a, b]` |
| Comment | `# ...` |
| Ép thành chuỗi | `"..."` |
| Script nhiều dòng giữ nguyên | `|` |
| Chuỗi dài gộp 1 dòng | `>` |
| Cấm | Tab, thiếu khoảng trắng sau `:`, anchor/alias |

---

## 9. Tự kiểm tra (không cần xem đáp án vội)

1. Đoạn dưới có lỗi gì?
```yaml
Parameters:
  Environment:
  Type: String
  Default:dev
```
2. Vì sao `MultiAZ: "false"` có nháy mà `Port: 80` thì không?
3. `|` và `>` khác nhau thế nào, và `UserData` nên dùng cái nào?
4. Vì sao nói "YAML không có `if`" nhưng template vẫn có `!If`?

Trả lời thử xong, gửi tôi xem. Bước tiếp theo trong lộ trình học là **khung xương của một template CloudFormation** (các mục cấp cao nhất: `AWSTemplateFormatVersion`, `Parameters`, `Mappings`, `Conditions`, `Resources`, `Outputs`) rồi từng hàm `!Ref`, `!GetAtt`, `!Sub`.