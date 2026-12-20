# k-template-cache

K0377 · 编译模板缓存 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

有界编译模板缓存，按模板名与源码 FNV-1a 摘要校验缓存命中，容量满时淘汰最旧条目并精确统计命中/未命中。

## 架构与安装

根门面 [`template_cache.k`](template_cache.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import template_cache;`：

```sh
k add kense-labs/k-template-cache --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](template_cache.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖缓存写入、源码变更失效、容量上限淘汰与命中查询共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
