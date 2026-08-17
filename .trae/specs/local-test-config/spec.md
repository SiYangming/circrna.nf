# circrna.nf 本地测试配置 Spec

## Why
circrna.nf 现有的 `conf/test.config` 依赖远程 URL（`https://raw.githubusercontent.com/nf-core/test-datasets/`）获取测试数据，本地网络不稳定时无法完成测试。需要参考 circdna.nf 中 `test_local.config` 的模式，构建基于本地 `test-datasets-circrna/` 数据的本地测试配置，使流程能在离线/本地环境快速验证，并通过 nf-core lint 检查。

## What Changes
- 确认 circrna 相关 samplesheet 文件已位于 `circrna.nf/samplesheets/`（已存在，无需移动）
- 将 `test-datasets-circrna/` 复制到 `circrna.nf/testdatasets/`，使流程自包含测试数据
- 新建本地测试样本表 `circrna.nf/testdatasets/samples_local.csv`，将 fastq 路径指向 `circrna.nf/testdatasets/fastq/` 下的本地文件
- 新建 `circrna.nf/conf/test_local.config`，参考 circdna.nf 的 test_local.config 模式：
  - 使用本地绝对路径引用 fasta/gtf/mature/phenotype（均位于 `circrna.nf/testdatasets/` 下）
  - 限制资源（max_cpus/max_memory/max_time）以适配本地机器
  - 添加 process label 与 withName 资源覆盖
  - 配置 workDir 与 resume
- 在 `circrna.nf/nextflow.config` 的 profiles 中注册 `test_local` profile
- 运行本地测试，修复运行时错误
- 运行 `nf-core lint` 并修复所有 error 和 warning
- 在 CHANGELOG.md 中记录变更

## Impact
- Affected code:
  - `circrna.nf/testdatasets/`（新增，从 test-datasets-circrna 复制）
  - `circrna.nf/testdatasets/samples_local.csv`（新增本地样本表）
  - `circrna.nf/conf/test_local.config`（新增）
  - `circrna.nf/nextflow.config`（注册 profile）
  - `circrna.nf/CHANGELOG.md`（记录变更）
  - 可能涉及的 lint 修复文件（根据 lint 输出确定）

## ADDED Requirements

### Requirement: 本地测试样本表
系统 SHALL 提供一份本地测试样本表，将样本名映射到 `circrna.nf/testdatasets/fastq/` 下的本地 fastq 文件。

#### Scenario: 本地样本表正确映射
- **WHEN** 用户查看 `circrna.nf/testdatasets/samples_local.csv`
- **THEN** 文件包含 6 个样本（cel_N2_1/2/3, fust1_1/2/3），每个样本的 fastq_1/fastq_2 列指向 `circrna.nf/testdatasets/fastq/` 下的本地 `.fastq.gz` 文件

### Requirement: 本地测试配置文件
系统 SHALL 提供 `conf/test_local.config` 配置文件，使用本地路径完成全流程测试。

#### Scenario: 配置使用本地路径
- **WHEN** 用户使用 `-profile test_local,docker` 运行流程
- **THEN** 流程从本地 `circrna.nf/testdatasets/` 读取 fastq、fasta、gtf、mature、phenotype 文件，不依赖任何远程 URL

#### Scenario: 资源限制适配本地
- **WHEN** 流程在本地执行
- **THEN** max_cpus=4, max_memory=8.GB, max_time=6.h，且资源密集型进程（如 STAR、HISAT2）有 withName 级别的资源覆盖

### Requirement: Profile 注册
系统 SHALL 在 `nextflow.config` 的 profiles 块中注册 `test_local` profile。

#### Scenario: profile 可用
- **WHEN** 用户执行 `nextflow run . -profile test_local,docker`
- **THEN** Nextflow 成功加载 test_local 配置，无 "unknown profile" 错误

## MODIFIED Requirements

### Requirement: nf-core lint 合规
`circrna.nf` SHALL 通过 `nf-core lint` 检查，无 error 和 warning。

#### Scenario: lint 通过
- **WHEN** 在 circrna.nf 目录执行 `nf-core lint`
- **THEN** 输出中无 error 和 warning（或在合理范围内提供 fix 忽略说明）

### Requirement: 本地测试运行成功
系统 SHALL 能用 test_local 配置完整运行流程，所有样本输出结果。

#### Scenario: 全样本输出
- **WHEN** 使用 `nextflow run . -profile test_local,docker --outdir results/` 运行流程
- **THEN** 6 个样本（cel_N2_1/2/3, fust1_1/2/3）均成功完成，results/ 目录包含各样本的 BSJ 检测、定量等输出
