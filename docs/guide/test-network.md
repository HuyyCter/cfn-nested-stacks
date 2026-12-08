## Chuẩn bị (mỗi buổi đều phải làm)

Credentials Learner Lab hết hạn khi session kết thúc, nên đầu buổi phải làm lại:

1. Vào Learner Lab, bấm **Start Lab**, đợi chấm tròn xanh.
2. Bấm **AWS Details → AWS CLI: Show**, copy nội dung dán vào file `~/.aws/credentials` (Windows: `C:\Users\<tên>\.aws\credentials`).
3. Kiểm tra:

```
aws sts get-caller-identity --region us-east-1
```

Phải ra đúng Account ID `055229077662`. Nếu báo `ExpiredToken` hoặc `InvalidClientTokenId` thì copy lại credentials.

Các lệnh dưới đây chạy ở thư mục gốc của repo, gõ trên **một dòng** để không bị lỗi ký tự xuống dòng giữa PowerShell và bash.

## Bước 1: Kiểm tra template

```
aws cloudformation validate-template --template-body file://templates/network.yaml --region us-east-1
```

Lệnh này nhờ chính CloudFormation kiểm tra cú pháp (khác `cfn-lint` là công cụ ngoài). Ra danh sách Parameters là ổn.

## Bước 2: Tạo stack

```
aws cloudformation create-stack --stack-name cfn-network-dev --template-body file://templates/network.yaml --tags Key=Project,Value=nested-stacks Key=Owner,Value=huynq --region us-east-1
```

| Phần | Ý nghĩa |
|---|---|
| `--stack-name cfn-network-dev` | Tên stack. Tôi đặt khác `cfn-nested-dev` (tên dành cho parent) để sau này không lẫn. |
| `--template-body file://...` | Đọc template từ file trên máy. Dùng được vì đây là stack độc lập. Nested stack mới bắt buộc qua S3. |
| `--tags` | Tag cấp stack, tự lan xuống resource. Đây là lớp tag thứ hai đã nói ở câu hỏi về tag. |
| Không có `--parameters` | Mọi parameter đều có `Default` nên dùng giá trị mặc định. |

Lệnh trả về `StackId` ngay lập tức, nhưng stack **chưa tạo xong**, nó chỉ mới bắt đầu.

## Bước 3: Chờ tạo xong

```
aws cloudformation wait stack-create-complete --stack-name cfn-network-dev --region us-east-1
```

Lệnh sẽ đứng chờ, không in gì, khoảng 1 phút (network không có resource nào chậm như RDS). Thoát lệnh không báo lỗi là xong. Kiểm tra trạng thái:

```
aws cloudformation describe-stacks --stack-name cfn-network-dev --region us-east-1 --query "Stacks[0].StackStatus"
```

Phải ra `"CREATE_COMPLETE"`.

## Bước 4: Xem Outputs

```
aws cloudformation describe-stacks --stack-name cfn-network-dev --region us-east-1 --query "Stacks[0].Outputs"
```

Phải thấy đủ 3 output: `VpcId`, `PublicSubnetIds`, `PrivateSubnetIds`. Kiểm tra 2 output subnet có dạng 2 ID nối bằng dấu phẩy.

## Bước 5: Kiểm tra trên Console (đối chiếu AC)

Vào CloudFormation Console (region `us-east-1`), chọn stack `cfn-network-dev`:

| Tab | Kiểm tra |
|---|---|
| **Events** | Mọi resource đều `CREATE_COMPLETE`. Quan sát thứ tự tạo: VPC trước, rồi IGW, Subnet, Attachment..., Route tạo sau Attachment (nhờ `DependsOn`). |
| **Resources** | Đủ 15 resource. |
| **Outputs** | Đủ 3 output. |

Sau đó sang **VPC Console**, chọn VPC `nested-stacks-dev-vpc`, mở tab **Resource map**. Cần thấy:
- 4 subnet nằm ở **2 AZ khác nhau** (public 1 + private 1 ở AZ đầu, public 2 + private 2 ở AZ sau).
- 2 route table, public có đường tới IGW, private không.

Click vào từng route table, tab **Routes**, đối chiếu: public có `0.0.0.0/0 → igw-...`, private chỉ có `10.0.0.0/16 → local`.

## Bước 6: Chụp bằng chứng

Lưu vào `evidence/tuan-1/`, tên theo quy ước. Mỗi ảnh phải thấy **Account ID, Region, và thời gian** (Account ID xem ở góc phải trên Console, thời gian lấy từ đồng hồ hệ thống nằm trong ảnh):

| Ảnh | Tên file |
|---|---|
| Stack `CREATE_COMPLETE` | `US-2.2_network-create-complete_us-east-1.png` |
| Tab Outputs | `US-2.2_network-outputs_us-east-1.png` |
| Resource map của VPC | `US-2.2_vpc-resource-map_us-east-1.png` |

## Bước 7: Xóa stack

Chụp ảnh xong mới xóa:

```
aws cloudformation delete-stack --stack-name cfn-network-dev --region us-east-1
aws cloudformation wait stack-delete-complete --stack-name cfn-network-dev --region us-east-1
```

Rồi vào VPC Console kiểm tra không còn VPC `nested-stacks-dev-vpc`, subnet, IGW, route table nào (VPC mặc định của account thì không đụng). AC của US-2.2 yêu cầu bước này.

## Nếu gặp lỗi

| Hiện tượng | Xử lý |
|---|---|
| `ExpiredToken` | Copy lại credentials từ Learner Lab. |
| Stack ở trạng thái `ROLLBACK_COMPLETE` | Tạo thất bại. Vào tab **Events**, tìm dòng `CREATE_FAILED`, đọc cột **Status reason**. Stack này không sửa được, phải `delete-stack` rồi tạo lại. |
| `AlreadyExistsException` | Tên stack trùng stack cũ chưa xóa. |
| `Template format error` | Dòng lỗi được chỉ rõ trong thông báo, sửa file và chạy lại bước 1. |