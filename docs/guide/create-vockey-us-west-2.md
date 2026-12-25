**Bước 1:** Trong PowerShell (đã cấu hình credentials), chạy:

```
aws ec2 describe-key-pairs --key-names vockey --include-public-key --region us-east-1 --query "KeyPairs[0].PublicKey" --output text | Out-File -Encoding ascii "$HOME\vockey.pub"
```

Lệnh tạo file vockey.pub trong C:\Users\<tên-user>/vockey.pub

**Bước 2:** Trên Console:

1. Đổi region sang **Oregon (us-west-2)**.
2. Vào **EC2 → Key Pairs → Actions → Import key pair**.
3. Name: `vockey`.
4. **Browse**, chọn `C:\Users\<tên-user>\vockey.pub`.
5. Thêm tag `Project`, `Owner`, rồi bấm **Import key pair**.

**Bước 3:** Kiểm tra:

```bash
aws ec2 describe-key-pairs --key-names vockey --region us-west-2
```

Thấy `"KeyName": "vockey"` là xong. Hai region giờ dùng chung một cặp khóa, nên sau này nếu cần SSH thì file `.ppk` hoặc `.pem` tải từ Lab dùng được cho cả hai.