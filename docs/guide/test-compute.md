# Deploy thử `compute.yaml` bằng terminal (US-5.1, US-5.2)

Thứ tự: `network` → `security` → `compute`. Chạy ở thư mục gốc của repo, mỗi lệnh gõ trên **một dòng**. Chỗ nào có `<...>` thì thay bằng giá trị thật (bỏ cả dấu `< >`).

## Chuẩn bị (mỗi buổi đều phải làm)

1. Learner Lab → **Start Lab**, đợi chấm xanh.
2. **AWS Details → AWS CLI: Show**, dán vào `C:\Users\<tên>\.aws\credentials`.
3. Kiểm tra, phải ra Account ID `055229077662`:

```
aws sts get-caller-identity --region us-east-1
```

## Bước 1: Kiểm tra template

```
uv run cfn-lint templates/network.yaml templates/security.yaml templates/compute.yaml
aws cloudformation validate-template --template-body file://templates/compute.yaml --region us-east-1
```

`cfn-lint` chỉ được còn cảnh báo `W2001 DBEndpoint not used`.

## Bước 2: Tạo stack network

Nếu `cfn-network-dev` đang chạy sẵn thì bỏ qua lệnh tạo.

```
aws cloudformation create-stack --stack-name cfn-network-dev --template-body file://templates/network.yaml --tags Key=Project,Value=nested-stacks Key=Owner,Value=huynq --region us-east-1
aws cloudformation wait stack-create-complete --stack-name cfn-network-dev --region us-east-1
aws cloudformation describe-stacks --stack-name cfn-network-dev --region us-east-1 --query "Stacks[0].Outputs" --output table
```

Ghi lại:
- `VpcId`
- `PublicSubnetIds`: chỉ lấy **ID đầu tiên** (trước dấu phẩy)

## Bước 3: Tạo stack security

Lấy IP máy bạn:

```
curl.exe -s https://checkip.amazonaws.com
```

```
aws cloudformation create-stack --stack-name cfn-security-dev --template-body file://templates/security.yaml --parameters ParameterKey=VpcId,ParameterValue=<VpcId> ParameterKey=SshAllowedCidr,ParameterValue=<IP-cua-ban>/32 --tags Key=Project,Value=nested-stacks Key=Owner,Value=huynq --region us-east-1
aws cloudformation wait stack-create-complete --stack-name cfn-security-dev --region us-east-1
aws cloudformation describe-stacks --stack-name cfn-security-dev --region us-east-1 --query "Stacks[0].Outputs" --output table
```

Ghi lại `WebSecurityGroupId`.

## Bước 4: Tạo stack compute

```
aws cloudformation create-stack --stack-name cfn-compute-dev --template-body file://templates/compute.yaml --parameters ParameterKey=PublicSubnetIds,ParameterValue=<PublicSubnet1Id> ParameterKey=WebSecurityGroupId,ParameterValue=<WebSecurityGroupId> ParameterKey=DBEndpoint,ParameterValue=dummy --tags Key=Project,Value=nested-stacks Key=Owner,Value=huynq --region us-east-1
aws cloudformation wait stack-create-complete --stack-name cfn-compute-dev --region us-east-1
aws cloudformation describe-stacks --stack-name cfn-compute-dev --region us-east-1 --query "Stacks[0].Outputs" --output table
```

| Phần | Ý nghĩa |
|---|---|
| `--parameters` | Điền các ô không có `Default`. Tương đương chọn dropdown trên Console |
| `DBEndpoint=dummy` | Giá trị giả, đến US-5.3 mới dùng |
| Không có `--capabilities` | Template không tạo IAM resource nên không cần |

## Bước 5: Kiểm tra web

Đợi thêm **1–3 phút** sau `CREATE_COMPLETE` để UserData chạy xong.

```
curl.exe http://<PublicIP>
```

Phải thấy `Region: us-east-1` và Instance ID trùng output `InstanceId`. Sau đó mở `WebURL` trên trình duyệt (nhớ là `http://`).

## Bước 6: Chụp bằng chứng

Lưu vào `evidence/tuan-2/`, ảnh phải thấy **Account ID, Region, thời gian**:

| Ảnh | Tên file |
|---|---|
| Stack `CREATE_COMPLETE` | `US-5.1_compute-create-complete_us-east-1.png` |
| Tab Outputs | `US-5.1_compute-outputs_us-east-1.png` |
| Trang web | `US-5.2_web-page_us-east-1.png` |

Ảnh trang web không tự hiện Account ID, nên chụp kèm cửa sổ Console bên cạnh.

## Bước 7: Xóa stack (đúng thứ tự ngược)

```
aws cloudformation delete-stack --stack-name cfn-compute-dev --region us-east-1
aws cloudformation wait stack-delete-complete --stack-name cfn-compute-dev --region us-east-1
aws cloudformation delete-stack --stack-name cfn-security-dev --region us-east-1
aws cloudformation wait stack-delete-complete --stack-name cfn-security-dev --region us-east-1
aws cloudformation delete-stack --stack-name cfn-network-dev --region us-east-1
aws cloudformation wait stack-delete-complete --stack-name cfn-network-dev --region us-east-1
```

## Nếu gặp lỗi

| Hiện tượng | Xử lý |
|---|---|
| `ExpiredToken` | Copy lại credentials |
| `ROLLBACK_COMPLETE` | Xem lỗi bằng lệnh bên dưới, rồi `delete-stack` và tạo lại |
| `AlreadyExistsException` | Stack cũ chưa xóa |
| `curl` bị timeout hoặc từ chối kết nối | Đợi thêm vài phút, rồi xem log bên dưới |
| Trang "It works!" hoặc thiếu region | Script UserData lỗi, xem log bên dưới |

Xem lý do tạo stack thất bại:

```
aws cloudformation describe-stack-events --stack-name cfn-compute-dev --region us-east-1 --query "StackEvents[?ResourceStatus=='CREATE_FAILED'].[LogicalResourceId,ResourceStatusReason]" --output table
```

Xem log khởi động của máy (có log UserData, có thể trễ vài phút):

```
aws ec2 get-console-output --instance-id <InstanceId> --latest --output text --region us-east-1
```

Sửa UserData xong phải **xóa `cfn-compute-dev` rồi tạo lại**, update stack sẽ không chạy lại script.