# 有限域契约验证

- 实现提交 `bc3bba79ea3de159fd802b528258127ec2313cfc`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为IPv4 与压缩 IPv6 包含检查、双栈前缀索引、同网段覆盖、精确删除和按前缀从短到长查询，删除后复用空节点。不支持区域 ID 和混合表示。
- [独立判据及枚举](model.k) 生成 1552 个观察值，期望为真的有 904 个，为假的有 648 个。
- 输入边界为IPv4 /26 末字节穷举，另对 IPv4 父子网段与 IPv6 主机的插入和删除穷举四步序列。逐步核对顺序、值、长度、非法掩码和失败保留。未证明任意长度序列、并发写入、套接字生命周期或完整隧道。
- 契约文件 SHA-256 为 `dd34a9749e79705e788d86e8b66632e2bca702448d3c52ad9374c1b333c211b2`。

## 结果

```text
states: 3103 generated, 1552 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1551 Evaluate=1551
VERDICT: PASS
states: 3105 generated, 1553 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1552 Evaluate=1552
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !t.nodes[id].present { t.size += 1; }` 改为 `if true { t.size += 1; }` 后，第 256 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
