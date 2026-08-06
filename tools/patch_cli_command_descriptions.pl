#!/usr/bin/env perl
use strict;
use warnings;
use utf8;
use Encode qw(encode_utf8);

binmode STDOUT, ':utf8';

my $dry_run = 0;
$dry_run = 1 if @ARGV && $ARGV[0] eq '--dry-run' && shift @ARGV;
my $target = shift @ARGV // '/root/.codex/packages/standalone/current/bin/codex';
my $backup = "$target.official";
my $target_dir = $target;
$target_dir =~ s{/[^/]+$}{};
$target_dir = '.' if $target_dir eq $target || $target_dir eq '';
if (@ARGV && $ARGV[0] eq '--dry-run') {
    $dry_run = 1;
    shift @ARGV;
}
die "unexpected arguments\n" if @ARGV;

my @pairs = (
    ['send logs to maintainers', '发送日志'],
    ['start a new chat during a conversation', '开始新对话'],
    ['create an AGENTS.md file with instructions for Codex', '创建 AGENTS.md'],
    ['summarize conversation to prevent hitting the context limit', '总结对话'],
    ['review my current changes and find issues', '审查当前更改'],
    ['rename the current thread', '重命名对话'],
    ['resume a saved chat', '继续对话'],
    ['archive this session and exit', '归档并退出'],
    ['permanently delete this session and exit', '删除会话并退出'],
    ['clear the terminal and start a new chat', '清屏并新建对话'],
    ['fork the current chat', '创建对话分支'],
    ['continue this session in the Desktop app', '在桌面应用继续'],
    ['exit Codex', '退出'],
    ['copy last response as markdown', '复制上一条回复'],
    ['toggle raw scrollback mode for copy-friendly terminal selection', '切换原始滚动'],
    ['show git diff (including untracked files)', '显示 Git 差异'],
    ['mention a file', '引用文件'],
    ['use skills to improve how Codex performs specific tasks', '使用技能'],
    ['import setup, this project, and recent chats from Claude Code', '从 Claude Code 导入'],
    ['view and manage lifecycle hooks', '管理生命周期钩子'],
    ['show current session configuration and token usage', '显示会话状态'],
    ['view account usage or use a usage limit reset', '查看账户用量'],
    ['show config layers and requirement sources for debugging', '显示配置调试信息'],
    ['configure which items appear in the terminal title', '配置终端标题'],
    ['configure which items appear in the status line', '配置状态栏'],
    ['choose a syntax highlighting theme', '选择语法主题'],
    ['choose or hide the terminal pet', '选择终端宠物'],
    ['list background terminals', '列出后台终端'],
    ['stop all background terminals', '停止后台终端'],
    ['DO NOT USE', '勿用'],
    ['choose what model and reasoning effort to use', '选择模型和推理强度'],
    ['include current selection, open files, and other context from your IDE', '包含 IDE 上下文'],
    ['choose a communication style for Codex', '选择交流风格'],
    ['switch to Plan mode', '切换计划模式'],
    ['set or view the goal for a long-running task', '设置或查看任务目标'],
    ['switch the active agent thread', '切换智能体对话'],
    ['start a side conversation in an ephemeral fork', '开始旁支对话'],
    ['choose what Codex is allowed to do', '选择权限'],
    ['remap TUI shortcuts', '改快捷键'],
    ['toggle Vim mode for the composer', '切换 Vim 模式'],
    ['set up elevated agent sandbox', '设置高权限沙箱'],
    ['let sandbox read a directory: /sandbox-add-read-dir <absolute_path>', '沙箱读取目录：/sandbox-add-read-dir <绝对路径>'],
    ['toggle experimental features', '开关实验功能'],
    ['approve one retry of a recent auto-review denial', '批准重试被拒操作'],
    ['configure memory use and generation', '配置记忆'],
    ['list configured MCP tools; use /mcp verbose for details', '列出 MCP 工具；/mcp verbose 查看详情'],
    ['manage apps', '管理'],
    ['browse plugins', '浏览插件'],
    ['log out of Codex', '退出登录'],
    ['print the rollout file path', '输出会话记录路径'],
    ['test approval request', '测试审批'],

    # Static TUI text that can be replaced in-place without rebuilding the
    # binary.  Keep command names, model names, paths, and config keys intact.
    ['Pick a quick auto mode or browse all models.', '选择自动模式或浏览模型'],
    ['Model selection is disabled until startup completes.', '启动完成前无法选择模型。'],
    ['No additional models are available right now.', '当前没有更多可用模型。'],
    ['Select Model and Effort', '选择模型与推理'],
    ['Advanced Reasoning', '高级推理'],
    ['For difficult problems when quality matters more than speed ', '适用于重视质量而非速度的难题'],
    ['higher usage', '更高用量'],
    ['highest usage', '最高用量'],
    ['Apply reasoning change', '应用推理更改'],
    ['Apply to Plan mode override', '应用到计划模式覆盖'],
    ['Apply to global default and Plan mode override', '应用到全局默认和计划模式覆盖'],
    ['Update Model Permissions', '更新模型权限'],
    ['No experimental features available for now', '当前没有可用实验功能'],
    ['Type to search skills', '搜索技能'],
    ['No host skills are currently available.', '当前没有可用主机技能。'],
    ['No selected-environment skills are currently available.', '当前没有可用环境技能。'],
    ['Use memories', '使用记忆'],
    ['Generate memories', '生成记忆'],
    ['Reset all memories', '重置所有记忆'],
    ['Memories will be enabled in the next session.', '记忆将在下个会话启用。'],
    ['Keep memories disabled.', '保持禁用记忆。'],
    ['Memories are currently disabled in your config.', '配置中当前已禁用记忆。'],
    ['Select Syntax Theme', '选择语法主题'],
    ['Type to filter themes', '输入以筛选主题'],
    ['Move up/down to live preview themes', '上下移动可实时预览主题'],
    ['Custom .tmTheme files can be added', '可添加自定义 .tmTheme 文件'],
    ['No actions', '无操作'],
    ['Press Enter to continue.', '按 Enter 继续。'],

    # Added by Codex 0.146.1; this command is not present in the older
    # source checkout used as the translation reference.
    ['1.5x speed, increased usage', '加速，用量增加'],

    # Common static labels in the /status overlay.  Generic protocol words
    # such as "Model" and "Permissions" are intentionally not replaced.
    ['Token usage', '用量'],
    ['Context window', '上下文'],
    ['Raw output', '原始'],
    ['Workspace headline', '工作区标题'],
    ['Usage limit', '用量'],
    ['Codex version', 'Codex 版本'],
    ['Total input tokens', '输入令牌总数'],
    ['Total output tokens', '输出令牌总数'],
    ['Thread ID', '对话 ID'],
    ['Git branch', 'Git 分支'],
);

# Load additional translations from translations.tsv next to this script.
# Format: one pair per line, English source<TAB>Chinese translation.
# Lines starting with '#' are comments.  Keeping the mapping in a separate
# data file makes it easy to add new translations without editing the script,
# for example after an official Codex update introduces new UI strings.
my $script_dir = $0;
$script_dir =~ s{/[^/]+$}{};
$script_dir = '.' if $script_dir eq $0 || $script_dir eq '';
my $tsv_path = "$script_dir/translations.tsv";
if (open my $tsv_fh, '<:encoding(UTF-8)', $tsv_path) {
    while (my $line = <$tsv_fh>) {
        chomp $line;
        next if $line =~ /^\s*#/;
        next if $line !~ /\t/;
        my ($src, $dst) = split /\t/, $line, 2;
        push @pairs, [$src, $dst];
    }
    close $tsv_fh;
} elsif (-e $tsv_path) {
    die "cannot read $tsv_path: $!\n";
}

open my $in, '<:raw', $target or die "cannot read $target: $!\n";
local $/;
my $data = <$in>;
close $in;

my @replacements;
for my $pair (@pairs) {
    my ($old, $new) = map { encode_utf8($_) } @$pair;
    my $old_len = length $old;
    my $new_len = length $new;
    die "translation is longer than source: $pair->[0]\n" if $new_len > $old_len;
    my $count = 0;
    my $offset = 0;
    while (1) {
        my $at = index($data, $old, $offset);
        last if $at < 0;
        push @replacements, [$at, $old_len, $old, $new . (' ' x ($old_len - $new_len))];
        $count++;
        $offset = $at + $old_len;
    }
    # The same script may be run again after a previous in-place patch.  Treat
    # a translation that is already present as success so command and TUI
    # patches can be applied incrementally to the installed binary.
    if ($count == 0) {
        my $translated_at = index($data, $new);
        if ($translated_at >= 0) {
            print "already translated: $pair->[0]\n";
            next;
        }
        die "source text not found: $pair->[0]\n";
    }
}

print "verified ", scalar(@replacements), " command-description strings\n";
exit 0 if $dry_run;

if (!-e $backup) {
    system('cp', '-p', $target, $backup) == 0
        or die "cannot create backup $backup: $!\n";
}

# Apply replacements from the highest offset down.  Binary string pools often
# store adjacent string literals with no separator, and one translation can be a
# substring of another.  If a lower-offset replacement would overlap bytes we
# already wrote, skip it so it cannot corrupt an earlier (longer) translation.
my $applied_until = length($data) + 1;
for my $replacement (sort { $b->[0] <=> $a->[0] } @replacements) {
    my ($at, $len, $old, $replacement_data) = @$replacement;
    if ($at + $len > $applied_until) {
        warn "skipping overlapping replacement at offset $at (len $len)\n";
        next;
    }
    substr($data, $at, $len, $replacement_data);
    $applied_until = $at;
}

my $tmp_path = "$target_dir/.codex-zh.$$";
open my $tmp_fh, '>:raw', $tmp_path or die "cannot create temporary binary: $!\n";
print {$tmp_fh} $data or die "cannot write temporary binary: $!\n";
close $tmp_fh or die "cannot close temporary binary: $!\n";
chmod 0755, $tmp_path or die "cannot chmod temporary binary: $!\n";
rename $tmp_path, $target or die "cannot install patched binary: $!\n";
print "patched $target\nbackup: $backup\n";
