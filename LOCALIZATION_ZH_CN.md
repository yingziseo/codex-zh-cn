# Codex CLI 简体中文维护指南

本文是本机 Codex CLI 汉化的长期维护入口。后续 AI 或维护者在升级、续翻、排错前，应先完整阅读本文以及仓库中的 `AGENTS.md`。

## 用户需求与不可变规则

目标是让不熟悉英文的用户能理解 Codex CLI 的帮助说明和交互页面。

1. 保留所有必须精确输入的名称原文，包括 `/status`、`/model`、`/review` 等斜杠命令，以及配置键、模型名、API 名称、文件路径和终端命令。
2. 翻译命令菜单右侧说明、状态字段、选择页标题与说明、确认提示、错误说明、按钮/选项文案等用户可见文字。
3. 不翻译日志内部标识、协议值、序列化值、测试夹具中的机器字段，也不要改变命令解析行为。
4. 技术术语首次出现时优先采用“中文（英文）”或保留常见缩写，例如 MCP、API、IDE、Git、Markdown。
5. 使用简体中文和全角中文标点；命令、路径和代码附近保留半角标点，避免破坏可复制内容。

## 当前基线与覆盖范围

- 源码仓库：`/root/codex-zh`
- 基线标签：`rust-v0.146.1`
- 基线提交：`79b4f03d35962b005b007a015113b38930711665`
- 汉化分支：`zh-cn`
- 云端构建仓库：`https://github.com/yingziseo/codex-zh` 的 `zh-cn` 分支
- 当前已覆盖：
  - 全局默认简体中文回答规则：`/root/AGENTS.md`
  - `/` 命令菜单中所有内置命令的说明：`codex-rs/tui/src/slash_command.rs`
  - `/status` 状态卡的主要字段、用量、权限和提示：`codex-rs/tui/src/status/`
- 继续覆盖时优先处理斜杠命令直接打开的交互页：`/model`、`/permissions`、`/experimental`、`/memories`、`/skills`、`/usage`、`/statusline`、`/title`、`/theme`、`/pets`、`/goal`、`/mcp`、`/plugins`、`/hooks`。

“全部汉化”应理解为所有常用用户界面文案。源码包含大量仅供开发者使用的诊断文本、测试快照和服务端返回文本；不要为了字面上的全量替换而修改协议、机器值或第三方内容。

## 术语表

| English | 简体中文 |
|---|---|
| Model | 模型 |
| Model provider | 模型提供商 |
| Reasoning effort | 推理强度 |
| Reasoning summaries | 推理摘要 |
| Directory | 目录 |
| Permissions | 权限 |
| Read Only | 只读 |
| Workspace | 工作区 |
| Full Access | 完全访问 |
| Approval | 审批 |
| Account | 账户 |
| Thread | 对话 |
| Session | 会话 |
| Fork | 分支 |
| Collaboration mode | 协作模式 |
| Token usage | 令牌用量 |
| Context window | 上下文窗口 |
| Usage limit | 用量限制 |
| Credits | 点数 |
| Reset | 重置 |
| Experimental features | 实验性功能 |
| Memories | 记忆 |
| Skills | 技能 |
| Plugins | 插件 |
| Hooks | 钩子 |
| Status line | 状态栏 |
| Terminal title | 终端标题 |

## 修改流程

### 1. 检查安装版与源码版

```bash
codex --version
git -C /root/codex-zh status --short --branch
git -C /root/codex-zh describe --tags --always
```

若官方版本已经变化，先按“升级流程”更新源码，不能直接把旧二进制标成新版本。

### 2. 定位用户可见文案

优先使用 `rg` 搜索实际界面文字和对应快照，例如：

```bash
cd /root/codex-zh/codex-rs
rg -n 'Choose a model|Permissions|Token usage' tui/src
```

修改源码必须使用 `apply_patch`。保留内部比较所依赖的英文机器值；只在最终显示层翻译。

### 3. 格式化、构建与验证

```bash
source /root/.cargo/env
cd /root/codex-zh/codex-rs
cargo fmt --all
cargo build --release --bin codex
./target/release/codex --version
```

重点人工验证：

1. 启动 `./target/release/codex`，输入 `/`，确认命令名仍为英文、说明为中文。
2. 运行 `/status`，确认字段和提示为中文，模型名、路径、会话 ID 等原值未被翻译。
3. 逐个打开本次修改涉及的斜杠命令页面，检查中文宽字符下的换行、截断和对齐。
4. 运行相关 TUI 测试。上游快照预期为英文时会因汉化产生差异；应人工审阅，不可盲目接受无关变化。

### 云端构建（本机禁止编译）

此服务器不执行 `cargo build`。仓库的 `.github/workflows/build-linux.yml` 会在
`zh-cn` 分支推送后由 GitHub Actions 在云端构建 Linux x86_64 可执行文件，并上传名为
`codex-zh-cn-linux-x86_64` 的 artifact。维护流程是：

```bash
cd /root/codex-zh
git add -A
git commit -m "feat(tui): update Simplified Chinese localization"
./.github/publish-snapshot.sh
gh run list --repo yingziseo/codex-zh --branch zh-cn
```

本地 `zh-cn` 基于 OpenAI 的浅克隆，而 GitHub 仓库是独立仓库，因此不能直接
`git push github zh-cn`。`publish-snapshot.sh` 会生成不带上游父提交、但包含完整当前
源码的发布快照，再推到 GitHub 的 `zh-cn` 分支；本地开发分支仍保留上游提交历史，方便
后续合并新版。

确认工作流成功后下载 artifact，再在本机进行启动验证与入口切换。除非用户明确允许，
不要在此服务器运行 `cargo build`、`cargo test` 或任何会编译 Rust 依赖的命令。

### 4. 安装与回退

安装前保留官方原版入口；不要删除官方版本目录。

建议布局：

```text
/root/.local/bin/codex-official   -> 官方原版可执行文件
/root/.local/bin/codex-zh         -> 当前中文构建
/root/.local/bin/codex            -> codex-zh
```

验证中文构建能正常启动、登录、读取现有配置后，才切换 `/root/.local/bin/codex`。若中文构建异常，直接运行 `codex-official`，并把 `codex` 链接恢复到官方入口。

切换二进制后，已经运行的 Codex 进程不会热更新；必须退出当前进程并重新运行 `codex`。

## 官方版本升级流程

只要官方 CLI 尚未提供简体中文本地化，官方升级后就需要重新合并和编译汉化。推荐流程：

```bash
cd /root/codex-zh
git fetch --tags origin
git switch zh-cn
git rebase <新的 rust-vX.Y.Z 标签>
```

处理冲突时遵循本文的不可变规则。然后重新格式化、构建、人工验证并切换二进制。官方独立安装器可能重写 `/root/.local/bin/codex` 链接，因此升级后还要检查：

```bash
readlink -f /root/.local/bin/codex
codex --version
```

如果上游新增了斜杠命令，搜索 `SlashCommand` 枚举和 `description()`，为新说明补充中文。如果上游重构了页面，基于语义重新移植，不要机械替换未知文本。

## 下一次向 AI 提需求的推荐说法

> 请按 `/root/codex-zh/LOCALIZATION_ZH_CN.md` 维护方案，把当前 Codex CLI 更新到官方最新版并续做简体中文汉化。保留所有斜杠命令名称英文，只翻译说明和交互界面；验证通过后再切换本机入口，并保留官方原版回退命令。

由于 `/root/AGENTS.md` 已登记本文入口，在 `/root` 范围内的新 Codex 会话中，只要用户提到更新或继续汉化，AI 应主动先阅读本文。
