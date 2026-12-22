# 有限域契约验证

- 实现提交 `f1d2de490cd8fc165957e4c5ec43e990958dfa31`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为分块随机解压归档索引，维护有序帧跳表并在任意逻辑偏移执行跨块有界随机读取，拒绝越界与负偏移。
- [独立判据及枚举](model.k) 生成 33 个观察值，期望为真的有 19 个，为假的有 14 个。
- 输入边界为覆盖偏移 0..9 与读取长度 1..4 跨多帧边界及越界读取共 32 组样本。
- 契约文件 SHA-256 为 `2568bd4a163982e106b623d261185c9b1950874e478b113e8d00154a2ea312dd`。

## 结果

```text
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
states: 67 generated, 34 distinct, 0 left on queue, depth 2
actions (times enabled): Done=33 Evaluate=33
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if offset < 0 || req_len <= 0 || offset + req_len > idx.total_len || req_len > 63 {` 改为 `if offset < 0 || req_len <= 0 || offset + req_len > idx.total_len + 16 || req_len > 63 {` 后，第 15 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
