# Fix Nextflow Lint Warnings Spec

## Why
`nextflow lint .` 报告了 29 个警告（跨 19 个文件），涉及三类问题：emit 名称冗余、变量声明未使用、`Channel` 工厂已弃用。这些警告影响代码质量，需要修复使 `nextflow lint .` 输出干净。

## What Changes
- 修复 9 个 "Emit name should be omitted when there is only one emit" 警告：移除单个 emit 的名称前缀
- 修复 7 个 "Channel deprecated" 警告：将 `Channel.empty()` 改为 `channel.empty()`
- 修复 13 个 "Variable was declared but not used" 警告：
  - **真正未使用的变量**（5 个）：直接删除声明
  - **模板文件中使用的变量**（8 个）：将 `template 'file'` 转为内联脚本 `"""..."""`，使 linter 能检测到变量引用

## Impact
- Affected code: `main.nf`、`modules/local/*/main.nf`（8 个模块）、`modules/nf-core/bwa/mem/main.nf`、`subworkflows/local/*.nf`（5 个）、`subworkflows/nf-core/*.nf`（4 个）

## ADDED Requirements

### Requirement: Nextflow lint 无警告
系统 SHALL 通过 `nextflow lint .` 检查且无任何警告。

#### Scenario: 运行 nextflow lint
- **WHEN** 执行 `nextflow lint .`
- **THEN** 输出 "✅ N files had no errors" 且无 "⚠️ N files had M warnings"

## MODIFIED Requirements

### Requirement: 单 emit 工作流/进程
当工作流或进程只有一个 emit 时，SHALL 省略 emit 名称，直接使用值。

### Requirement: Channel 工厂
所有 channel 工厂调用 SHALL 使用小写 `channel` 而非已弃用的大写 `Channel`。

### Requirement: 模块脚本变量
模块 `script:` 块中声明的变量 SHALL 在脚本中被引用。对于使用 `template` 指令的模块，SHALL 转为内联脚本以确保变量可被 linter 检测。

## REMOVED Requirements

### Requirement: 未使用变量
**Reason**: 以下变量声明无任何引用，属于死代码：
- `combinebeds/shifts/main.nf:19` - `prefix`（模板 `shifts.py` 未使用）
- `mirna_targets/main.nf:21` - `def args`（内联脚本未使用）
- `bwa/mem/main.nf:32` - `def samtools_command`（内联脚本未使用）
- `bwa/mem/main.nf:38` - `def reference`（内联脚本未使用）
- `fastqc_trimgalore.nf:27` - `trimgalore_versions`（工作流中未使用）

**Migration**: 直接删除这些变量声明。
