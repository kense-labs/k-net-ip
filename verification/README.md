# 有限域契约验证

- 实现提交 `88a53c4bb44e50a489638bf85f6cdd29d0811cd0`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为IPv4 与压缩 IPv6 CIDR 包含检查，拒绝跨族匹配，不支持区域 ID 和混合表示。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 64 个，为假的有 192 个。
- 输入边界为IPv4 末字节 0 至 255 与 /26 网段。
- 契约文件 SHA-256 为 `3b4710d9fabff9dee7b87fe521a720091cac7412e7e0e2e2b01d1f1507befc69`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    for j in bits { if ((a[j / 8] ^ b[j / 8]) & (128 >> (j % 8)) as u8) != 0 { return false; } } return true;` 改为 `    for j in bits - 1 { if ((a[j / 8] ^ b[j / 8]) & (128 >> (j % 8)) as u8) != 0 { return false; } } return true;` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
