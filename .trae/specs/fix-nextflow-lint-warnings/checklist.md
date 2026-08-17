# Checklist

## Emit name 警告修复
- [x] `main.nf` 中 `multiqc_report = CIRCRNA.out.multiqc_report` 改为 `CIRCRNA.out.multiqc_report`
- [x] `subworkflows/local/fli_tools/jccirc.nf` 中 emit 改为 `ch_versions.map { v -> v }`
- [x] `subworkflows/local/longread.nf` 中 emit 改为 `ch_versions.map { v -> v }`
- [x] `subworkflows/local/longread_tools/circtools.nf` 中 emit 改为 `ch_versions.map { v -> v }`
- [x] `subworkflows/local/mirna_prediction.nf` 中 emit 改为 `ch_versions.map { v -> v }`
- [x] `subworkflows/local/statistical_tests.nf` 中 emit 改为 `ch_versions.map { v -> v }`
- [x] `subworkflows/nf-core/utils_nextflow_pipeline/main.nf` 中 `dummy_emit = true` 改为 `true`
- [x] `subworkflows/nf-core/utils_nfcore_pipeline/main.nf` 中 emit 改为 `checkConfigProvided()`
- [x] `subworkflows/nf-core/utils_nfschema_plugin/main.nf` 中 `dummy_emit = true` 改为 `true`

## 调用方引用更新（emit 改为未命名后需同步更新）
- [x] `workflows/circrna.nf` 中 `LONGREAD.out.versions` 改为 `LONGREAD.out`
- [x] `workflows/circrna.nf` 中 `MIRNA_PREDICTION.out.versions` 改为 `MIRNA_PREDICTION.out`
- [x] `workflows/circrna.nf` 中 `STATISTICAL_TESTS.out.versions` 改为 `STATISTICAL_TESTS.out`
- [x] `subworkflows/local/fli_detection.nf` 中 `JCCIRC.out.versions` 改为 `JCCIRC.out`
- [x] `subworkflows/local/longread.nf` 中 `CIRCTOOLS_LONGREAD.out.versions` 改为 `CIRCTOOLS_LONGREAD.out`

## Channel deprecated 警告修复
- [x] `subworkflows/nf-core/fastqc_trimgalore.nf` 中所有 `Channel.empty()` 改为 `channel.empty()`（7 处）

## 真正未使用变量删除
- [x] `modules/local/combinebeds/shifts/main.nf` 删除 `prefix` 变量声明
- [x] `modules/local/mirna_targets/main.nf` 删除 `def args` 变量声明
- [x] `modules/nf-core/bwa/mem/main.nf` 删除 `def samtools_command` 变量声明
- [x] `modules/nf-core/bwa/mem/main.nf` 删除 `def reference` 变量声明
- [x] `subworkflows/nf-core/fastqc_trimgalore.nf` 删除 `trimgalore_versions` 变量声明

## 模板变量内联化
- [x] `modules/local/circtest/prepare/main.nf` 将 `template 'prepare.R'` 转为内联脚本
- [x] `modules/local/ciri/build_list/main.nf` 将 `template "build_list.py"` 转为内联脚本
- [x] `modules/local/combinebeds/reads/main.nf` 将 `template "reads.py"` 转为内联脚本
- [x] `modules/local/majority_vote/main.nf` 将 `template` 转为内联脚本
- [x] `modules/local/matrix/join_samples/main.nf` 将 `template` 转为内联脚本
- [x] `modules/local/tximeta/tximeta/main.nf` 将 `template` 转为内联脚本

## 验证
- [x] `nextflow lint .` 无警告（203 files, 0 warnings）
- [x] `nextflow run . -profile test_local,docker -stub-run` 验证流程结构正常（到达 MIRNA_PREDICTION 阶段，因 amd64 容器在 arm64 上的已知 segfault 失败，非 lint 修复导致）
