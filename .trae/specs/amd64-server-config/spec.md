# amd64 平台化与服务器配置 Spec

## Why
当前 circrna.nf 的本地测试配置依赖 arm64 自建 Docker 镜像（`arm64-multiqc`、`arm64-combinebeds`），这是为 Apple Silicon 开发环境定制的临时方案。由于流程最终部署到 amd64 服务器运行，arm64 配置成为维护负担。同时，流程运行时存在多个警告（无效参数、未识别配置项、未定义参数），且缺少服务器生产配置（`server.config` 和运行指南），无法直接部署到服务器。

## What Changes
- **删除 arm64 Docker 配置**：移除 `conf/arm64_multiqc.Dockerfile`、`conf/arm64_combinebeds.Dockerfile`，清理 `conf/test_local.config` 中所有 arm64 容器覆盖（`docker.io/library/arm64-*`），恢复使用 nf-core 默认容器
- **消除运行时警告**（参考 circdna.nf 的做法）：
  - 在 `nextflow_schema.json` 中添加 `max_cpus`/`max_memory`/`max_time` 参数定义（参考 circdna.nf 的 schema），消除 "invalid input values" 警告；**不在 `nextflow.config` 中添加默认值**，保持灵活性，由具体场景配置（test_local.config、server.config）按需设置
  - 保留 `test_local.config` 中的 `max_cpus`/`max_memory`/`max_time` 设置（方便本地测试）
  - 删除 `nextflow.config` 中的 `validation {}` 块（`defaultIgnoreParams`、`monochromeLogs`），改用 circdna.nf 的 params 级验证配置：`params.validationFailUnrecognisedParams = false`、`params.validationLenientMode = false`、`params.validationSchemaIgnoreParams = 'genomes,igenomes_base'`、`params.validationShowHiddenParams = false`
  - 在 `nextflow.config` 的 `params` 块中初始化 `genomes = [:]`，消除 "Access to undefined parameter `genomes`" 警告（genomes 由 igenomes.config 填充，但需先初始化为空 map）
- **构建服务器配置**：
  - 新建 `conf/server.config`，参考 circdna.nf 的 server.config，配置 amd64 服务器资源（128 核 / 503GB 内存）、Docker 引擎、genomes 路径映射
  - 新建 `SERVER_RUN_GUIDE.md`，参考 circdna.nf 的 SERVER_RUN_GUIDE.md，提供服务器目录结构、运行命令、按物种示例、注意事项、僵尸进程清理指南
  - 在 `nextflow.config` 的 `profiles` 块中注册 `server` profile
- 更新 `CHANGELOG.md` 记录本次变更（版本 0.0.3dev）

## Impact
- Affected specs: local-test-config（test_local.config 被修改）
- Affected code:
  - `conf/test_local.config`（移除 arm64 容器覆盖，保留 max_cpus/max_memory/max_time）
  - `conf/arm64_multiqc.Dockerfile`（删除）
  - `conf/arm64_combinebeds.Dockerfile`（删除）
  - `nextflow.config`（删除 validation 块，添加 params 级验证配置和 genomes 初始化，注册 server profile）
  - `nextflow_schema.json`（添加 max_cpus/max_memory/max_time 参数定义，不在 nextflow.config 中设置默认值）
  - `conf/server.config`（新增）
  - `SERVER_RUN_GUIDE.md`（新增）
  - `CHANGELOG.md`（记录变更）

## ADDED Requirements

### Requirement: amd64 平台唯一性
系统 SHALL 仅支持 amd64 平台，移除所有 arm64 特定配置。

#### Scenario: 无 arm64 配置残留
- **WHEN** 检查 `conf/` 目录
- **THEN** 不存在 `arm64_*.Dockerfile` 文件，`test_local.config` 中不包含 `arm64-*` 容器引用

#### Scenario: 使用 nf-core 默认容器
- **WHEN** 使用 `-profile test_local,docker` 运行流程
- **THEN** 所有进程使用 nf-core 默认容器（quay.io 仓库），不覆盖为自建 arm64 镜像

### Requirement: 服务器配置文件
系统 SHALL 提供 `conf/server.config` 配置文件，支持在 amd64 服务器上运行。

#### Scenario: 服务器资源配置
- **WHEN** 使用 `-profile server` 运行流程
- **THEN** executor 限制为 96 核 / 400GB 内存，Docker 启用，genomes 路径映射到 `/data1/users/siyangming/FASTA`

#### Scenario: server profile 注册
- **WHEN** 用户执行 `nextflow run . -profile server`
- **THEN** Nextflow 成功加载 server 配置，无 "unknown profile" 错误

### Requirement: 服务器运行指南
系统 SHALL 提供 `SERVER_RUN_GUIDE.md` 文档，指导用户在服务器上运行流程。

#### Scenario: 指南内容完整
- **WHEN** 用户阅读 `SERVER_RUN_GUIDE.md`
- **THEN** 文档包含目录结构、服务器配置信息、运行命令格式、可用基因组列表、按物种运行示例、后台运行、注意事项、僵尸进程清理指南、输出结果说明

## MODIFIED Requirements

### Requirement: 无运行时警告
系统 SHALL 在运行时不产生配置相关警告，参考 circdna.nf 的配置方式。

#### Scenario: 无无效参数警告
- **WHEN** 使用 `-profile test_local,docker` 运行流程
- **THEN** 日志中不出现 "invalid input values" 警告（max_cpus/max_memory/max_time 已在 nextflow_schema.json 中定义，由 test_local.config/server.config 按需设置值）

#### Scenario: 无未识别配置警告
- **WHEN** Nextflow 加载配置
- **THEN** 日志中不出现 "Unrecognized config option 'validation.defaultIgnoreParams'" 和 "Unrecognized config option 'validation.monochromeLogs'"（validation 块已删除，改用 params 级配置）

#### Scenario: 无未定义参数警告
- **WHEN** Nextflow 加载配置
- **THEN** 日志中不出现 "Access to undefined parameter `genomes`"（已通过在 `nextflow.config` 的 `params` 块中初始化 `genomes = [:]` 解决）
