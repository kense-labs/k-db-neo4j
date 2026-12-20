# 有限域契约验证

- 实现提交 `7acb62f32b37446665b529a81a955c55fadd85c7`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Neo4j Cypher 有向标签边模式匹配器，在限定跳数 max_hops 内搜索从起点经指定关系标签到达的唯一节点数。
- [独立判据及枚举](model.k) 生成 36 个观察值，期望为真的有 12 个，为假的有 24 个。
- 输入边界为起点 0..4、关系标签 0..2 与最大跳数 0..3 共 48 组 Cypher 路径查询。
- 契约文件 SHA-256 为 `14275854f550bf8ea8b66d8171743a089dcf6cecd483e1a9dbea2b9dff588970`。

## 结果

```text
states: 71 generated, 36 distinct, 0 left on queue, depth 2
actions (times enabled): Done=35 Evaluate=35
VERDICT: PASS
states: 73 generated, 37 distinct, 0 left on queue, depth 2
actions (times enabled): Done=36 Evaluate=36
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if max_hops <= 0 || max_hops > 4 {` 改为 `    if max_hops <= 0 || max_hops >= 4 {` 后，第 9 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
