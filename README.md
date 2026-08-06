# codex-zh-cn

Codex CLI 简体中文“无编译”维护方案。

这个仓库不是 Codex 源码镜像，也不是完整汉化客户端。它只保存用户需求、术语约定和一个对已安装官方二进制做安全静态文案替换的脚本，方便下次启动 Codex 时由 AI 按同一套规则继续维护。

## 使用

```bash
perl tools/patch_cli_command_descriptions.pl --dry-run
perl tools/patch_cli_command_descriptions.pl
codex --version
```

脚本会保留 `codex.official` 官方回退副本。应用后退出并重新启动 Codex；不需要重启服务器。需要重新编译、动态翻译或改动命令逻辑的内容按要求跳过。

## 映射文件

翻译映射保存在 `tools/translations.tsv`，每行一条：英文源文本 `<TAB>` 简体中文译文。
脚本会先应用内置的 `/` 命令描述映射，再叠加读取该文件，方便官方更新后补充新文案：

```bash
# 在 translations.tsv 末尾按同样格式追加一行，然后：
perl tools/patch_cli_command_descriptions.pl --dry-run
perl tools/patch_cli_command_descriptions.pl
```

补充新映射时的硬性约束（脚本会自动校验）：

- 译文 UTF-8 字节数不得大于源文本（多出的部分用空格填充，等长替换）。
- 不要添加单个英文单词的映射（如 `Default`），否则会误伤 `isDefault` 之类的 JSON/协议字段。
- 不要添加是其他映射子串的映射（如 `usage limit reset` 会与 `/usage` 命令描述重叠）。
- 命令名、模型名、配置键、路径、协议字段、环境变量和日志文本保持英文。

详细规则见 [`LOCALIZATION_ZH_CN.md`](LOCALIZATION_ZH_CN.md)。
