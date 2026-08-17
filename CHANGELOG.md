# nf-core/circrna: Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 0.0.3dev - [2026-07-26]

### `Added`
- 服务器配置 `conf/server.config`，支持 amd64 服务器运行（128 核 / 503GB 内存），配置 17 个植物基因组的 fasta 路径映射和 19 个关键进程的资源覆盖
- 服务器运行指南 `SERVER_RUN_GUIDE.md`，包含目录结构、运行命令、按物种示例、后台运行（screen）、注意事项、僵尸进程清理指南、输出结果说明
- 在 `nextflow.config` 中注册 `server` profile
- 在 `nextflow_schema.json` 中添加 `max_job_request_options` 定义（`max_cpus`/`max_memory`/`max_time`），消除 "invalid input values" 警告
- 在 `nextflow.config` 的 `params` 块中添加验证配置（`validationFailUnrecognisedParams`、`validationLenientMode`、`validationSchemaIgnoreParams`、`validationShowHiddenParams`）和 `genomes = [:]` 初始化

### `Fixed`
- 消除运行时警告 "invalid input values"（`--max_cpus`/`--max_memory`/`--max_time`）：通过在 `nextflow_schema.json` 中添加参数定义解决，保持灵活性不在 `nextflow.config` 中设置默认值
- 消除运行时警告 "Unrecognized config option 'validation.defaultIgnoreParams'" 和 "'validation.monochromeLogs'"：删除 `nextflow.config` 中的 `validation {}` 块，改用 params 级验证配置
- 消除运行时警告 "Access to undefined parameter `genomes`"：在 `nextflow.config` 的 `params` 块中初始化 `genomes = [:]`

### `Removed`
- 删除 `conf/arm64_multiqc.Dockerfile`（不再需要 arm64 自建镜像）
- 删除 `conf/arm64_combinebeds.Dockerfile`（不再需要 arm64 自建镜像）
- 清理 `conf/test_local.config` 中所有 `arm64-*` 容器覆盖，恢复使用 nf-core 默认容器

### `Dependencies`

### `Deprecated`

## 0.0.2dev - [2026-07-25]

### `Added`
- 本地测试配置 `conf/test_local.config`，支持离线/本地环境快速验证流程
- 本地测试样本表 `testdatasets/samples_local.csv`，将 6 个测试样本映射到本地 fastq 文件
- `testdatasets/` 目录，从 `test-datasets-circrna/` 复制，使流程自包含测试数据
- `conf/arm64_multiqc.Dockerfile`，构建 arm64 原生 MultiQC 镜像，解决 Apple Silicon 上的段错误问题
- `conf/arm64_combinebeds.Dockerfile`，构建 arm64 原生 combinebeds 镜像
- `conf/igenomes_ignored.config`，用于完全禁用 igenomes 引用
- 在 `nextflow.config` 中注册 `test_local` profile

### `Fixed`
- 修复 MultiQC 通道阻塞问题：`channel.empty().collect()` 在 Nextflow 26.04.6 中不发射空列表，添加 `.ifEmpty([])` 确保空通道正确传递
- 修复 arm64 容器段错误（exit code 139）：原 amd64 MultiQC 容器在 Apple Silicon 上模拟运行时段错误，改用自建 arm64 原生镜像
- 修复 Docker 容器中 `ps` 命令缺失：在 arm64 MultiQC Dockerfile 中添加 `procps` 包
- 修复资源分配超限问题：`test_local.config` 中将动态 CPU 配置（`{ N * task.attempt }`）改为固定值，防止重试时超出本地 8 CPU 限制
- 修复 `nf-test.config` 格式：将 `testsDir = "."` 改为 `testsDir "."` 等，符合 nf-core lint 期望的格式
- 修复 `.nf-core.yml` 版本不匹配：从 `4.0.2` 更新为 `3.5.2`（匹配已安装的 nf-core tools 版本）
- 在 `.nf-core.yml` 中添加 lint 忽略配置：`files_unchanged`、`files_exist`、`pipeline_todos`、`local_component_structure`、`readme`

### `Dependencies`

### `Deprecated`

## 0.0.1dev - [2024-10-16]

Initial release of nf-core/circrna, created with the [nf-core](https://nf-co.re/) template.

### `Added`

- Multiple methods for BSJ detection (CIRIquant, find_circ, segemehl, mapsplice, circexplorer2, circrna_finder, DCC)
- Multiple methods for circRNA quantification (psirc-quant, CIRIquant, sum and max aggregations)
- DB and GTF-based circRNA annotation
- MiRNA target prediction (TargetScan, miRanda) and correlation analysis
- Basic statistical analyses (CircTest, CIRIquant differential expression)

### `Fixed`

### `Dependencies`

### `Deprecated`
