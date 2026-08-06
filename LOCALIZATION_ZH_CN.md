# Codex CLI 简体中文维护指南

这是本机 Codex 中文交互的长期需求文档，也是后续 AI 继续维护时必须先阅读的说明。维护范围包括 `/` 命令菜单及其说明、各命令进入后的二级选择界面（`/model`、`/permissions`、`/keymap`、`/goal`、`/usage`、`/plugins`、`/skills`、`/hooks` 等弹窗与选项），以及 `/status` 面板等用户可见的静态交互文案，同时保持 Codex 的命令和协议兼容。

## 不可变规则

1. `/status`、`/model`、`/permissions` 等斜杠命令名称保持英文，不改命令解析行为。
2. 配置键、模型名、API 名称、文件路径、终端命令、MCP 标识和可复制代码保持原文。
3. 翻译用户可见的帮助说明、状态字段、弹窗标题、选项、按钮、确认提示和错误说明。
4. 使用简体中文；必要时保留常见英文缩写，例如 MCP、API、IDE、Git、Markdown。
5. 不翻译日志内部标识、序列化值、协议字段、第三方文本或仅供开发测试的机器值。

## 当前采用的方式：不编译，直接安全替换

用户明确要求不在服务器上编译 Codex，也不维护完整源码汉化包。当前方案只修改已安装官方二进制中的固定英文文案（不编译）：

- 脚本：`tools/patch_cli_command_descriptions.pl`
- 映射数据：`tools/translations.tsv`（脚本自动叠加读取；补充翻译只改这个文件）
- 默认目标：`/root/.codex/packages/standalone/current/bin/codex`
- 覆盖范围：`/` 命令列表中的所有命令名保持原文，只翻译每项右侧的功能说明；并扩展覆盖命令二级菜单、弹窗、状态面板等静态文案。
- `/fast` 是例外：它的说明来自联网模型目录，不在客户端固定字符串中。当前通过 `/root/.codex/models_zh.json` 和 `model_catalog_json` 配置将其说明固定为“加速，用量增加”，无需编译。
- 翻译必须短于或等于原文的 UTF-8 字节长度，脚本会自动校验并用空格填充；过长或动态生成的界面文案直接跳过，不得为此编译。
- 命令名、模型名、路径和配置键不在翻译映射中。
- 禁止添加单个英文单词的映射（会误伤 `isDefault` 等 JSON/协议字段）；禁止添加是其他映射子串的映射（会与相邻字符串替换重叠）。脚本已内置重叠检测并自动跳过冲突项。

执行前先做只读检查：

```bash
codex --version
perl /root/codex-zh/tools/patch_cli_command_descriptions.pl --dry-run
```

确认版本和映射无误后再应用：

```bash
perl /root/codex-zh/tools/patch_cli_command_descriptions.pl
codex --version
```

脚本第一次修改前会在同目录创建 `codex.official` 官方回退副本，绝不删除官方版本。脚本支持重复运行：已经是中文的条目会跳过。若提示找不到英文源文本，先确认安装版本是否变化；只为新版本新增明确的静态映射，不要盲目替换未知字节。

修改磁盘上的二进制不会影响已运行的进程。应用成功后必须退出当前 Codex，再重新执行 `codex`；不需要重启服务器。

## `/` 菜单验证范围

继续维护时只检查斜杠菜单本身：输入 `/` 后逐页查看所有命令说明。命令名称、模型名称、路径、ID 和需要改变程序逻辑的文字保持原文。只有稳定的说明文案才翻译；动态说明（例如 `/fast`）使用本地模型目录覆盖，不编译客户端。

## 官方版本更新

官方安装器更新后可能将 `current` 指向新的版本，旧补丁不会自动继承。下次运行 Codex 前：

1. 执行 `codex --version` 检查版本；
2. 运行脚本的 `--dry-run`；
3. 若有新文案，补充脚本映射并再次 dry-run；
4. 应用补丁、运行 `codex --version`，退出并重新启动 Codex。

若官方更新了模型目录，先保存新目录，再重新生成本地中文副本并保留同一个配置键：

```bash
jq '{models: [.models[] | .service_tiers |= map(if .id=="priority" then .description="加速，用量增加" else . end)]}' \\
  /root/.codex/models_cache.json > /root/.codex/models_zh.json
```

`model_catalog_json` 会固定当前目录快照；这样 `/fast` 不会被联网英文说明覆盖，但新增模型或 tier 需要按上面的命令手动同步。

不运行 `cargo build`、`cargo test`、Rust 编译或任何会在本机产生高 CPU/高内存负载的完整构建。只有用户明确改变要求时，才讨论云端构建；默认维护路径是本地二进制静态替换。

## 术语表

| English | 简体中文 |
|---|---|
| Model | 模型 |
| Reasoning effort | 推理强度 |
| Permissions | 权限 |
| Approval | 审批 |
| Read Only | 只读 |
| Full Access | 完全访问 |
| Workspace | 工作区 |
| Thread | 对话 |
| Session | 会话 |
| Token usage | 令牌用量 |
| Context window | 上下文窗口 |
| Experimental features | 实验性功能 |
| Memories | 记忆 |
| Skills | 技能 |
| Plugins | 插件 |
| Status line | 状态栏 |
| Terminal title | 终端标题 |

## 给后续 AI 的固定提示

> 请先阅读 `LOCALIZATION_ZH_CN.md` 和 `AGENTS.md`。只处理 `/` 命令菜单及每项功能说明；保留斜杠命令名称、配置键、模型名、路径和 API 标识符英文，不处理 `/status` 或其他交互。优先使用无需编译的固定字符串补丁；动态的 `/fast` 说明通过 `model_catalog_json` 指向本地中文模型目录。修改前 dry-run，修改后验证版本并提示退出、重新启动 Codex；始终保留官方原版回退入口。不要提交完整 Codex 源码或重量级汉化包。

本地源码目录 `/root/codex-zh` 仅作为术语和历史参考，不是发布内容。轻量维护仓库为：<https://github.com/yingziseo/codex-zh-cn>。
