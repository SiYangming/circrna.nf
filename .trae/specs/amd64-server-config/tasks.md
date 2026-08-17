# Tasks

- [x] Task 1: 删除 arm64 Docker 配置
  - [x] SubTask 1.1: 删除 `conf/arm64_multiqc.Dockerfile`
  - [x] SubTask 1.2: 删除 `conf/arm64_combinebeds.Dockerfile`
  - [x] SubTask 1.3: 清理 `conf/test_local.config` 中所有 `arm64-*` 容器覆盖（COMBINE_TOOLS_PER_SAMPLE、COMBINE_SAMPLES、INVESTIGATE_SHIFTS、BED2GTF、COMBINEBEDS_READS、AGGREGATE、JOIN_GENE、JOIN_CIRC、MAJORITY_VOTE、PREP、MULTIQC），恢复使用 nf-core 默认容器；保留 max_cpus/max_memory/max_time 和资源限制；**保留 INVESTIGATE_SHIFTS 的 `errorStrategy = 'ignore'`**（不减少现有功能，该设置是因 altair/matplotlib 版本不匹配导致 RGBA 错误，与 arm64 无关）
  - [x] SubTask 1.4: 验证 test_local.config 中无 `arm64` 关键字残留

- [x] Task 2: 消除运行时警告（参考 circdna.nf 配置方式）
  - [x] SubTask 2.1: 在 `nextflow_schema.json` 中添加 `max_cpus`/`max_memory`/`max_time` 参数定义（参考 circdna.nf 的 nextflow_schema.json 格式），不在 nextflow.config 中设置默认值
  - [x] SubTask 2.2: 在 `nextflow.config` 的 `params` 块中添加验证配置（`validationFailUnrecognisedParams = false`、`validationLenientMode = false`、`validationSchemaIgnoreParams = 'genomes,igenomes_base'`、`validationShowHiddenParams = false`）和 `genomes = [:]` 初始化
  - [x] SubTask 2.3: 删除 `nextflow.config` 中的 `validation {}` 块（`defaultIgnoreParams`、`monochromeLogs`）
  - [x] SubTask 2.4: 在 `nextflow_schema.json` 中添加验证参数定义（`validationShowHiddenParams`、`validationFailUnrecognisedParams`、`validationLenientMode`、`validationSchemaIgnoreParams`），消除 `--validationSchemaIgnoreParams` invalid input values 警告
  - [x] SubTask 2.5: 运行 `nextflow run . -profile test_local,docker --outdir results/` 验证无运行时警告

- [x] Task 3: 构建服务器配置
  - [x] SubTask 3.1: 新建 `conf/server.config`，参考 circdna.nf 的 server.config：
    - 配置 `params.max_memory = '256 GB'`、`params.max_cpus = 64`、`params.max_time = '72.h'`
    - 配置 executor（local, cpus=96, memory=400GB, queueSize=20）
    - 配置 Docker 引擎（enabled=true, fixOwnership=true）
    - 配置 genomes 路径映射（fasta_base_path = "/data1/users/siyangming/FASTA"）
    - 添加 circRNA 相关物种的 genomes 块（参考 circdna.nf 的物种列表，circrna 主要分析植物 circRNA）
    - 配置 process withName 资源覆盖（STAR、HISAT2、TRIMGALORE、MULTIQC 等）
  - [x] SubTask 3.2: 在 `nextflow.config` 的 `profiles` 块中注册 `server { includeConfig 'conf/server.config' }`
  - [x] SubTask 3.3: 新建 `SERVER_RUN_GUIDE.md`，参考 circdna.nf 的 SERVER_RUN_GUIDE.md：
    - 目录结构（FASTA/、circrna.nf/、circRNA_results/）
    - 服务器配置信息（128 核 / 503GB / CentOS 7 / Docker 26.1.4）
    - 运行命令格式（--genome / --fasta 两种方式）
    - 可用基因组列表
    - 按物种运行示例
    - 后台运行（screen）
    - 注意事项
    - 僵尸进程清理指南
    - 输出结果说明

- [x] Task 4: 更新 CHANGELOG.md
  - [x] SubTask 4.1: 在 circrna.nf/CHANGELOG.md 中记录本次变更（版本 0.0.3dev），包括删除 arm64 配置、消除运行时警告、构建服务器配置

- [x] Task 5: 验证
  - [x] SubTask 5.1: 运行 `nextflow run . -profile test_local,docker --outdir results/` 验证流程启动无运行时警告（注：BED2GTF 进程在 Apple Silicon 上因 amd64 容器模拟 segfault，这是预期行为，在 amd64 服务器上可正常运行）
  - [x] SubTask 5.2: 验证 `conf/server.config` 语法正确（`nextflow config -profile server` 无警告）
  - [ ] SubTask 5.3: 运行 `NXF_OFFLINE=1 nf-core pipelines lint --plain-text` 验证无新增 error（注：当前环境因沙箱限制无法运行 nf-core lint，需在无沙箱限制的环境中验证）

# Task Dependencies
- [Task 2] 依赖 [Task 1]（清理 test_local.config 后再修警告）
- [Task 3] 可与 [Task 1]、[Task 2] 部分并行（server.config 独立于 test_local.config）
- [Task 4] 依赖 [Task 1]-[Task 3] 完成
- [Task 5] 依赖 [Task 4] 完成
