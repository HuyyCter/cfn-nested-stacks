# CFN Nested Stacks
Đồ án Cloud Computing: Infrastructure as Code với AWS CloudFormation Nested Stacks.

## Quy ước đặt tên và tag

| Mục | Quy ước | Ví dụ |
|---|---|---|
| ProjectName | `nested-stacks` | |
| Owner | `huynq` | |
| Tên stack (parent) | `cfn-nested-<env>` | `cfn-nested-dev` |
| Tên resource | `${ProjectName}-${Environment}-<tên>` | `nested-stacks-dev-vpc` |
| Bucket template | `<project>-cfn-templates-<accountid>-<region>` | `nested-stacks-cfn-templates-055229077662-us-east-1` |

Ví dụ bucket: nested-stacks-cfn-templates-055229077662-us-east-1

### Tag bắt buộc cho mọi resource
| Key | Value |
|---|---|
| `Project` | `nested-stacks` |
| `Owner` | tên người deploy |
| `Environment` | `dev` hoặc `prod` |

### Hướng dẫn Deploy
- B1: Vào AWS Learner Lab và Start Lab. Sau đó vào AWS Details (kế bên End Lab), kế bên dòng AWS CLI: có button "Show", click vào Show và copy toàn bộ phần ~/.aws/credentials và paste vào file credentials trên máy local theo đường dẫn kiểu (Windows: C:\Users\<tên bạn>\.aws\credentials). Phần Credentials có dạng:
[default]
aws_access_key_id=ASIA...
aws_secret_access_key=...
aws_session_token=...

- B2: Cũng trong đường dẫn đó tạo file ~/.aws/config (config và credentials cùng cấp) và paste nội dung này vào file config:
[default]
region = us-east-1
output = json

- B3: Kiểm tra xem đã kết nối thành công đến AWS chưa bằng lệnh: aws sts get-caller-identity (Chạy xong phải hiện ID của account AWS).

- B4: Tạo 2 bucket trên S3 có tên dạng `nested-stacks-cfn-templates-<account_id>-<tên-region>` (VD: `nested-stacks-cfn-templates-055229077662-us-east-1` và `nested-stacks-cfn-templates-055229077662-us-west-2`).

- B5: Mở Git Bash và chạy lệnh `bash scripts/upload-templates.sh <tên-region>` (VD: `bash scripts/upload-templates.sh us-east-1`). Lệnh này để upload các file template .yaml lên S3 Bucket trên AWS.

- B6: Cũng ở màn hình Git Bash chạy lệnh `bash scripts/deploy.sh <tên-region>` (VD: `bash scripts/deploy.sh us-east-1`). Lệnh này để deploy các resource đã khai báo trong .yaml lên AWS. Vào CloudFormation chờ đến khi các resource đã được tải lên thành công (CREATE_COMPLETE).

- B7: Cũng ở màn hình Git Bash chạy lệnh `bash scripts/delete.sh <tên-region>` (VD: `bash scripts/delete.sh us-east-1`). Lệnh này để xóa tất cả resource đã deploy lên AWS.
