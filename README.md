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

详细规则见 [`LOCALIZATION_ZH_CN.md`](LOCALIZATION_ZH_CN.md)。
