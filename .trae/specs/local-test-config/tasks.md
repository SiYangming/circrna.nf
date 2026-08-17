# Tasks

- [x] Task 1: 复制测试数据到流程目录
  - [x] SubTask 1.1: 将 `/Users/siyangming/nextflow_nf_core/test-datasets-circrna/` 复制到 `/Users/siyangming/nextflow_nf_core/circrna.nf/testdatasets/`
  - [x] SubTask 1.2: 验证复制后的目录结构完整（fastq/、reference/、bwa/、hisat2/、segemehl/、circexplorer2/、miranda/、phenotype.csv、samples.csv 等）

- [x] Task 2: 创建本地测试样本表
  - [x] SubTask 2.1: 在 `circrna.nf/testdatasets/` 下新建 `samples_local.csv`，将 6 个样本（cel_N2_1/2/3, fust1_1/2/3）映射到 `circrna.nf/testdatasets/fastq/` 目录的 fastq.gz 文件
  - [x] SubTask 2.2: 验证样本表格式符合 `assets/schema_input.json` 定义（sample,fastq_1,fastq_2 列）

- [x] Task 3: 创建 test_local.config 配置文件
  - [x] SubTask 3.1: 在 `circrna.nf/conf/` 下新建 `test_local.config`，参考 circdna.nf 的 test_local.config 模式
  - [x] SubTask 3.2: 配置本地路径参数：input 指向 `circrna.nf/testdatasets/samples_local.csv`，fasta/gtf/mature 指向 `circrna.nf/testdatasets/reference/`，phenotype 指向 `circrna.nf/testdatasets/phenotype.csv`
  - [x] SubTask 3.3: 配置资源限制：max_cpus=4, max_memory=8.GB, max_time=6.h
  - [x] SubTask 3.4: 添加 withName 资源覆盖（STAR、HISAT2、TRIMGALORE 等资源密集进程）
  - [x] SubTask 3.6: 设置流程参数 tools='circexplorer2', bsj_reads=2, skip_trimming=false, outdir='results/', igenomes_ignore=true

- [x] Task 4: 注册 test_local profile
  - [x] SubTask 4.1: 在 `circrna.nf/nextflow.config` 的 profiles 块中添加 `test_local { includeConfig 'conf/test_local.config' }`

- [x] Task 5: 运行本地测试并修复错误
  - [x] SubTask 5.1: 使用 `nextflow run . -profile test_local,docker --outdir results/` 运行流程
  - [x] SubTask 5.2: 分析运行错误，修复配置/参数问题（MultiQC 通道阻塞、arm64 容器段错误、ps 命令缺失）
  - [x] SubTask 5.3: 重复运行直到 6 个样本全部成功输出结果（退出码 0，BSJ 检测和 MultiQC 报告均已生成）

- [x] Task 6: 运行 nf-core lint 并修复所有问题
  - [x] SubTask 6.1: 在 circrna.nf 目录执行 `nf-core lint`（使用 NXF_OFFLINE=1 绕过网络问题）
  - [x] SubTask 6.2: 修复所有 error 级别问题（0 Tests Failed）
  - [x] SubTask 6.3: 修复所有 warning 级别问题（pipeline-level 0 warnings，在 .nf-core.yml 中合理忽略模板级警告）

- [x] Task 7: 更新 CHANGELOG.md
  - [x] SubTask 7.1: 在 circrna.nf/CHANGELOG.md 中记录本次本地测试配置的变更（版本 0.0.2dev）

# Task Dependencies
- [Task 2] depends on [Task 1]（样本表需引用复制后的本地 fastq 路径）
- [Task 3] depends on [Task 2]（配置需要引用样本表路径）
- [Task 4] depends on [Task 3]（注册已存在的配置文件）
- [Task 5] depends on [Task 4]（需要 profile 已注册才能运行）
- [Task 6] 与 [Task 5] 可并行（lint 检查不依赖测试运行结果）
- [Task 7] 依赖 [Task 5] 和 [Task 6] 完成
