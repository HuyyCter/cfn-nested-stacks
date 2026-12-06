# Khởi tạo UV và cài cfn-lint
uv init --bare
uv add --dev cfn-lint
cfn-lint --version (check đã install chưa)

# Cài AWS CLI
Mở Power Shell chạy lệnh: winget install Amazon.AWSCLI (aws --version)
Vào AWS Details → AWS CLI: Show, Copy toàn bộ khối text (có 3 dòng: aws_access_key_id, aws_secret_access_key, aws_session_token)
Dán vào file ~/.aws/credentials (Windows: C:\Users\<tên bạn>\.aws\credentials), ghi đè nội dung cũ. Dòng đầu phải là [default].
Tạo file ~/.aws/config với nội dung:
[default]
region = us-east-1
output = json

Kiểm tra: aws sts get-caller-identity (Phải hiện ID)