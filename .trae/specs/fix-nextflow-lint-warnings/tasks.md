# Tasks

- [ ] Task 1: 修复 "Emit name should be omitted" 警告（9 处）
  - [ ] SubTask 1.1: `main.nf:81` - 将 `multiqc_report = CIRCRNA.out.multiqc_report` 改为 `CIRCRNA.out.multiqc_report`
  - [ ] SubTask 1.2: `subworkflows/local/fli_tools/jccirc.nf:40` - 将 `versions = ch_versions` 改为 `ch_versions`
  - [ ] SubTask 1.3: `subworkflows/local/longread.nf:15` - 将 `versions = ch_versions` 改为 `ch_versions`
  - [ ] SubTask 1.4: `subworkflows/local/longread_tools/circtools.nf:19` - 将 `versions = ch_versions` 改为 `ch_versions`
  - [ ] SubTask 1.5: `subworkflows/local/mirna_prediction.nf:82` - 将 `versions = ch_versions` 改为 `ch_versions`
  - [ ] SubTask 1.6: `subworkflows/local/statistical_tests.nf:76` - 将 `versions = ch_versions` 改为 `ch_versions`
  - [ ] SubTask 1.7: `subworkflows/nf-core/utils_nextflow_pipeline/main.nf:43` - 将 `dummy_emit = true` 改为 `true`
  - [ ] SubTask 1.8: `subworkflows/nf-core/utils_nfcore_pipeline/main.nf:20` - 将 `valid_config = valid_config` 改为 `valid_config`
  - [ ] SubTask 1.9: `subworkflows/nf-core/utils_nfschema_plugin/main.nf:72` - 将 `dummy_emit = true` 改为 `true`

- [ ] Task 2: 修复 "Channel deprecated" 警告（7 处）
  - [ ] SubTask 2.1: 在 `subworkflows/nf-core/fastqc_trimgalore.nf` 中将所有 `Channel.empty()` 改为 `channel.empty()`（第 15、16、17、24、25、26、27 行）

- [ ] Task 3: 修复 "Variable was declared but not used" - 真正未使用的变量（5 处）
  - [ ] SubTask 3.1: `modules/local/combinebeds/shifts/main.nf:19` - 删除 `prefix = task.ext.prefix ?: "${meta.id}"`（模板 shifts.py 未使用 prefix）
  - [ ] SubTask 3.2: `modules/local/mirna_targets/main.nf:21` - 删除 `def args = task.ext.args ?: ''`（内联脚本未使用 args）
  - [ ] SubTask 3.3: `modules/nf-core/bwa/mem/main.nf:32` - 删除 `def samtools_command = sort_bam ? 'sort' : 'view'`（脚本未使用）
  - [ ] SubTask 3.4: `modules/nf-core/bwa/mem/main.nf:38` - 删除 `def reference = fasta && extension=="cram" ? "--reference ${fasta}" : ""`（脚本未使用）
  - [ ] SubTask 3.5: `subworkflows/nf-core/fastqc_trimgalore.nf:27` - 删除 `trimgalore_versions = Channel.empty()`（工作流未使用）

- [ ] Task 4: 修复 "Variable was declared but not used" - 模板中使用的变量（8 处）
  - [ ] SubTask 4.1: `modules/local/circtest/prepare/main.nf` - 将 `template 'prepare.R'` 转为内联脚本，确保 `prefix` 可被 linter 检测（模板文件 prepare.R 中使用 `${prefix}`）
  - [ ] SubTask 4.2: `modules/local/ciri/build_list/main.nf` - 将 `template "build_list.py"` 转为内联脚本，确保 `max_shift` 可被 linter 检测（模板文件 build_list.py 中使用 `${max_shift}`）
  - [ ] SubTask 4.3: `modules/local/combinebeds/reads/main.nf` - 将 `template "reads.py"` 转为内联脚本，确保 `consider_strand` 和 `min_tools` 可被 linter 检测（模板文件 reads.py 中使用 `${consider_strand}` 和 `${min_tools}`）
  - [ ] SubTask 4.4: `modules/local/majority_vote/main.nf` - 将 `template` 转为内联脚本，确保 `min_tools` 可被 linter 检测（模板文件 majority.py 中使用 `${min_tools}`）
  - [ ] SubTask 4.5: `modules/local/matrix/join_samples/main.nf` - 将 `template` 转为内联脚本，确保 `metacols` 和 `has_header` 可被 linter 检测（模板文件 join.py 中使用 `${metacols}` 和 `${has_header}`）
  - [ ] SubTask 4.6: `modules/local/tximeta/tximeta/main.nf` - 将 `template` 转为内联脚本，确保 `prefix` 可被 linter 检测（模板文件 tximeta.r 中使用 `$prefix`）

- [ ] Task 5: 验证
  - [ ] SubTask 5.1: 运行 `nextflow lint .` 验证无警告
  - [ ] SubTask 5.2: 运行 `nextflow run . -profile test_local,docker --outdir results/` 验证流程正常运行

# Task Dependencies
- [Task 1]-[Task 4] 可并行执行（修改不同文件）
- [Task 5] 依赖 [Task 1]-[Task 4] 完成
