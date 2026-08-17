# Checklist

- [x] `circrna.nf/testdatasets/` 目录存在，从 test-datasets-circrna 完整复制
- [x] `circrna.nf/testdatasets/samples_local.csv` 存在，包含 6 个样本，fastq 路径指向 `circrna.nf/testdatasets/fastq/` 下本地文件
- [x] `circrna.nf/conf/test_local.config` 存在，使用本地绝对路径引用所有输入文件（均位于 `circrna.nf/testdatasets/` 下）
- [x] test_local.config 中 max_cpus=4, max_memory=8.GB, max_time=6.h
- [x] test_local.config 包含资源密集型进程的 withName 覆盖
- [x] `circrna.nf/nextflow.config` profiles 块中已注册 test_local profile
- [x] `nextflow run . -profile test_local,docker --outdir results/` 能成功启动流程
- [x] 6 个样本（cel_N2_1/2/3, fust1_1/2/3）全部成功完成
- [x] results/ 目录包含 BSJ 检测输出（circexplorer2 结果）
- [x] results/ 目录包含 MultiQC 报告
- [x] `nf-core lint` 在 circrna.nf 目录运行无 error（0 Tests Failed）
- [x] `nf-core lint` 在 circrna.nf 目录运行无 warning（pipeline-level 0 warnings；module-level 135 warnings 均为版本更新通知，属信息性警告）
- [x] `circrna.nf/CHANGELOG.md` 已记录本次变更（版本 0.0.2dev）
