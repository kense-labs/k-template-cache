# 编译模板缓存接口草案

建议导入名为 `template_cache`。以下为讨论用伪签名，未承诺 K ABI。

```text
put_template(c, name, src, compiled) -> bool
lookup_template(c, name, src, out_compiled) -> i64
has_template(c, name) -> bool
cached_count(c) -> i64
invalidate(c, name) -> bool
clear_cache(c)
cache_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模板源与变量表，首个夹具使用「为编译模板缓存构造最小有效模板源与变量表，调用 lookup_template。对照组覆盖空变量、嵌套列表和带引号数据」 |
| 成功 | 返回渲染结果及诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。递归超过预算时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
