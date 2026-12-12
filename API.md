# 地址与网段接口草案

建议导入名为 `net_ip`。以下为讨论用伪签名，未承诺 K ABI。

```text
contains_ip(input, options) -> Result
ip_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 地址或网络事件，首个夹具使用「为地址与网段构造最小有效地址或网络事件，调用 contains_ip。对照组覆盖回环端点、IPv6 和断开事件」 |
| 成功 | 返回规范地址或连接状态，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法地址和超时不得无限等待 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 当前接口

- `contains_ip(cidr, ip)` 返回布尔值。无效输入或跨族比较返回假。
- 用 `var t = net_ip::Ranger { .. };` 创建独立索引。调用方串行访问同一索引。只存储 i64 值，调用方可用它关联节点或 Pod 元数据。
- `insert(t, cidr, value)` 忽略主机位，同前缀覆盖，t.size 仅统计不同前缀。允许零和负值。
- `remove(t, cidr, old)` 只删除指定网络，成功时写回旧值，保留子网。
- `containing_networks(t, ip, rows)` 成功时替换 Match 动态数组，按 bits 从小到大返回所有匹配及 value，无匹配则清空。失败保留输出。
- `ip_diagnostic(rc)` 解释返回码。0 成功，1 地址无效或输入过长，2 前缀长度错误，3 删除目标不存在。索引操作失败保留原有网络。
