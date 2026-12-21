# 有限域契约验证

- 实现提交 `9e85688f7b1f13672dd2ca7f4f2be622af5cbdf8`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 8554 LMS/HSS 有状态哈希签名：严格单调叶索引推进、状态耗尽保护 (q >= 2^h)、RFC 8554 域前缀 (D_LEAF/D_INTR) 及 Merkle 认证路径校验。
- [独立判据及枚举](model.k) 生成 40 个观察值，期望为真的有 12 个，为假的有 28 个。
- 输入边界为树高 (1=非法/2=4叶/3=8叶/4=非法) x 初始叶索引 q (0..9) 共 40 组状态转移，验证推进后 q 严格加 1、零复用及认证路径重建根一致。
- 契约文件 SHA-256 为 `c3f18c1215c21b492113ce775a1be449b6155a8f5baed1962564cd7f304a7f72`。

## 结果

```text
states: 79 generated, 40 distinct, 0 left on queue, depth 2
actions (times enabled): Done=39 Evaluate=39
VERDICT: PASS
states: 81 generated, 41 distinct, 0 left on queue, depth 2
actions (times enabled): Done=40 Evaluate=40
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if st.q >= st.max_leaves {` 改为 `    if st.q > st.max_leaves {` 后，第 14 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
