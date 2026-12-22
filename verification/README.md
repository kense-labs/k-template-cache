# 有限域契约验证

- 实现提交 `f5af8a9a7ce2d29bc75057af0a546336e6fa51cf`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有界编译模板缓存，按模板名与源码 FNV-1a 摘要校验缓存命中，容量满时淘汰最旧条目并精确统计命中/未命中。
- [独立判据及枚举](model.k) 生成 27 个观察值，期望为真的有 9 个，为假的有 18 个。
- 输入边界为覆盖缓存写入、源码变更失效、容量上限淘汰与命中查询共 32 组样本。
- 契约文件 SHA-256 为 `c3c822517c4dc7bbf4b733b998d075b9ac632ccba098609bdc63607e51a71618`。

## 结果

```text
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
states: 55 generated, 28 distinct, 0 left on queue, depth 2
actions (times enabled): Done=27 Evaluate=27
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if c.slots[idx].digest == digest {` 改为 `if c.slots[idx].digest != 0 {` 后，第 2 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
