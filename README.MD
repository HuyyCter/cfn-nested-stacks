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

### Git để xem log
git log --oneline