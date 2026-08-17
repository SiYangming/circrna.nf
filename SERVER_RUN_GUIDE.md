# circrna.nf 服务器运行指南

## 目录结构

```
/data1/users/siyangming/
├── FASTA/                           # 参考基因组FASTA文件（直接放在此目录下）
│   ├── Arabidopsis_thaliana.TAIR10.dna.fa.gz
│   ├── Oryza_sativa.IRGSP-1.0.dna.fa.gz
│   ├── Triticum_aestivum.IWGSC.dna.fa.gz
│   ├── Solanum_lycopersicum_gca000188115v5cm.SL4.0.dna.fa.gz
│   ├── Daucus_carota.ASM162521v1.dna.fa.gz
│   ├── Helianthus_annuus.HanXRQr2.0-SUNRISE.dna.fa.gz
│   ├── Alopecurus_myosuroides_v1.fa.gz
│   ├── Amaranthus_palmeri_hap1_v01.fa.gz       # 双单倍型1
│   ├── Amaranthus_palmeri_hap2_v01.fa.gz       # 双单倍型2
│   ├── Artemisia_annua_v1.fa.gz
│   ├── Cryptomeria_japonica_1.0.fa.gz
│   ├── Nicotiana_benthamiana_v1.fa.gz
│   ├── Tragopogon_porrifolius_hap1.1.fa.gz     # 双单倍型1
│   ├── Tragopogon_porrifolius_hap2.1.fa.gz     # 双单倍型2
│   ├── Beta_vulgaris.RefBeet-1.2.2.dna.fa.gz
│   ├── Lycium_ruthenicum_ASM4143038v1.fa.gz
│   └── Cynodon_dactylon_ASM4686236v1.fa.gz
├── GENE/                            # 基因注释文件（可选）
├── circrna.nf/                      # Nextflow流程代码（通过GitHub获取）
│   ├── main.nf                      # 流程入口脚本
│   ├── samplesheets/                # 样本表文件
│   └── conf/server.config           # 服务器配置
└── circRNA_results/                 # 分析结果输出目录
```

## 服务器配置信息

| 配置项 | 值 |
|--------|-----|
| CPU | Intel Xeon Platinum 8352Y @ 2.20GHz, 128 cores |
| 内存 | 503 GB |
| 操作系统 | CentOS Linux 7 |
| Docker | 26.1.4 |
| 数据盘1 | /data1 (146T, 12T可用) |
| 数据盘2 | /data2 (117T, 6.5T可用) |

## 1. 连接服务器并准备环境

```bash
ssh siyangming@192.168.16.65
conda activate nextflow
cd /data1/users/siyangming/nextflow_nf_core/circrna.nf/
```

## 2. 同步FASTA文件到服务器

```bash
rsync -avz --progress /Users/siyangming/nextflow_nf_core/circrnalr.nf/FASTA/*.fa.gz \
    siyangming@192.168.16.65:/data1/users/siyangming/FASTA/
```

## 3. 运行命令

### 3.1 通用运行命令格式

**使用 `--genome` 参数（推荐，简化）**：

```bash
screen -S circrna_Arabidopsis_thaliana
cd nextflow_nf_core/circrna.nf/
conda activate nextflow
nextflow run main.nf \
    --input samplesheets/<samplesheet.csv> \
    --genome <genome_name> \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/<species> \
    -profile server \
    -with-report /data1/users/siyangming/circRNA_results/reports/<species>_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/<species>_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/<species>_trace.txt \
    -resume
```

**使用 `--fasta` 参数（手动指定路径）**：

```bash
screen -S circrna_Arabidopsis_thaliana
nextflow run main.nf \
    --input samplesheets/<samplesheet.csv> \
    --input_format FASTQ \
    --fasta /data1/users/siyangming/FASTA/<fasta_file> \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/<species> \
    -profile server \
    -with-report /data1/users/siyangming/circRNA_results/reports/<species>_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/<species>_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/<species>_trace.txt \
    -resume
```

**大基因组（>512Mb 染色体，如黑麦草、小麦）需追加 `-c conf/large_genome.config`**：

```bash
screen -S circrna_Arabidopsis_thaliana
nextflow run main.nf \
    --input samplesheets/<samplesheet.csv> \
    --genome <genome_name> \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/<species> \
    -profile server \
    -c conf/large_genome.config \
    -with-report /data1/users/siyangming/circRNA_results/reports/<species>_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/<species>_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/<species>_trace.txt \
    -resume
```

### 3.2 可用基因组列表

| Genome名称 | FASTA文件 | 物种 |
|------------|-----------|------|
| Arabidopsis_thaliana | Arabidopsis_thaliana.TAIR10.dna.fa.gz | 拟南芥 |
| Oryza_sativa | Oryza_sativa.IRGSP-1.0.dna.fa.gz | 水稻 |
| Triticum_aestivum ⚠️ | Triticum_aestivum.IWGSC.dna.fa.gz | 小麦 |
| Solanum_lycopersicum | Solanum_lycopersicum_gca000188115v5cm.SL4.0.dna.fa.gz | 番茄 |
| Daucus_carota | Daucus_carota.ASM162521v1.dna.fa.gz | 胡萝卜 |
| Helianthus_annuus | Helianthus_annuus.HanXRQr2.0-SUNRISE.dna.fa.gz | 向日葵 |
| Alopecurus_myosuroides ⚠️ | Alopecurus_myosuroides_v1.fa.gz | 黑麦草 |
| Amaranthus_palmeri_hap1 | Amaranthus_palmeri_hap1_v01.fa.gz | 苋（单倍型1） |
| Amaranthus_palmeri_hap2 | Amaranthus_palmeri_hap2_v01.fa.gz | 苋（单倍型2） |
| Artemisia_annua | Artemisia_annua_v1.fa.gz | 青蒿 |
| Cryptomeria_japonica | Cryptomeria_japonica_1.0.fa.gz | 日本柳杉 |
| Nicotiana_benthamiana | Nicotiana_benthamiana_v1.fa.gz | 本氏烟草 |
| Tragopogon_porrifolius_hap1 | Tragopogon_porrifolius_hap1.1.fa.gz | 婆罗门参（单倍型1） |
| Tragopogon_porrifolius_hap2 | Tragopogon_porrifolius_hap2.1.fa.gz | 婆罗门参（单倍型2） |
| Beta_vulgaris | Beta_vulgaris.RefBeet-1.2.2.dna.fa.gz | 甜菜 |
| Lycium_ruthenicum | Lycium_ruthenicum_ASM4143038v1.fa.gz | 黑果枸杞 |
| Cynodon_dactylon | Cynodon_dactylon_ASM4686236v1.fa.gz | 狗牙根 |

> ⚠️ 标记为大基因组物种（染色体 >512Mb），运行时需追加 `-c conf/large_genome.config` 启用 CSI 索引。

### 3.3 按物种运行命令（二代数据）

#### Arabidopsis_thaliana (拟南芥)

```bash
screen -S circrna_Arabidopsis_thaliana
cd nextflow_nf_core/circrna.nf/
conda activate nextflow
nextflow run main.nf \
    --input samplesheets/circrna_Arabidopsis_thaliana_circRNA.csv \
    --genome Arabidopsis_thaliana \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/Arabidopsis_thaliana \
    -profile server \
    -with-report /data1/users/siyangming/circRNA_results/reports/Arabidopsis_thaliana_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/Arabidopsis_thaliana_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/Arabidopsis_thaliana_trace.txt \
    -resume
```

#### Oryza_sativa (水稻)

```bash
screen -S circrna_Oryza_sativa
cd nextflow_nf_core/circrna.nf/
conda activate nextflow
nextflow run main.nf \
    --input samplesheets/circrna_Oryza_sativa_circRNA.csv \
    --genome Oryza_sativa \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/Oryza_sativa \
    -profile server \
    -with-report /data1/users/siyangming/circRNA_results/reports/Oryza_sativa_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/Oryza_sativa_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/Oryza_sativa_trace.txt \
    -resume
```

#### Triticum_aestivum (小麦) ⚠️ 大基因组

```bash
screen -S circrna_Triticum_aestivum
cd nextflow_nf_core/circrna.nf/
conda activate nextflow
nextflow run main.nf \
    --input samplesheets/circrna_Triticum_aestivum_circRNA.csv \
    --genome Triticum_aestivum \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/Triticum_aestivum \
    -profile server \
    -c conf/large_genome.config \
    -with-report /data1/users/siyangming/circRNA_results/reports/Triticum_aestivum_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/Triticum_aestivum_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/Triticum_aestivum_trace.txt \
    -resume
```

#### Solanum_lycopersicum (番茄)

```bash
screen -S circrna_Solanum_lycopersicum
cd nextflow_nf_core/circrna.nf/
conda activate nextflow
nextflow run main.nf \
    --input samplesheets/circrna_Solanum_lycopersicum_circRNA.csv \
    --genome Solanum_lycopersicum \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/Solanum_lycopersicum \
    -profile server \
    -with-report /data1/users/siyangming/circRNA_results/reports/Solanum_lycopersicum_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/Solanum_lycopersicum_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/Solanum_lycopersicum_trace.txt \
    -resume
```

#### Amaranthus_palmeri (苋) - 双单倍型

**hap1（单倍型1）**：

```bash
screen -S circrna_Amaranthus_palmeri_hap1
cd nextflow_nf_core/circrna.nf/
conda activate nextflow
nextflow run main.nf \
    --input samplesheets/circrna_Amaranthus_palmeri_circRNA.csv \
    --genome Amaranthus_palmeri_hap1 \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/Amaranthus_palmeri_hap1 \
    -profile server \
    -with-report /data1/users/siyangming/circRNA_results/reports/Amaranthus_palmeri_hap1_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/Amaranthus_palmeri_hap1_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/Amaranthus_palmeri_hap1_trace.txt \
    -resume
```

**hap2（单倍型2）**：

```bash
screen -S circrna_Amaranthus_palmeri_hap2
cd nextflow_nf_core/circrna.nf/
conda activate nextflow
nextflow run main.nf \
    --input samplesheets/circrna_Amaranthus_palmeri_circRNA.csv \
    --genome Amaranthus_palmeri_hap2 \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/Amaranthus_palmeri_hap2 \
    -profile server \
    -with-report /data1/users/siyangming/circRNA_results/reports/Amaranthus_palmeri_hap2_report.html \
    -with-timeline /data1/users/siyangming/circRNA_results/reports/Amaranthus_palmeri_hap2_timeline.html \
    -with-trace /data1/users/siyangming/circRNA_results/reports/Amaranthus_palmeri_hap2_trace.txt \
    -resume
```

## 4. 后台运行（screen）

为避免 SSH 断开导致流程中断，使用 `screen` 在后台运行：

```bash
# 创建新的 screen 会话（建议以物种命名）
screen -S circrna_<species>

# 进入流程目录并启动
cd /data1/users/siyangming/nextflow_nf_core/circrna.nf/
conda activate nextflow
nextflow run main.nf \
    --input samplesheets/circrna_<species>_circRNA.csv \
    --genome <species> \
    --tools circexplorer2 \
    --outdir /data1/users/siyangming/circRNA_results/<species> \
    -profile server \
    -resume

# Ctrl+A+D 退出 screen（流程继续在后台运行）

# 重新进入 screen 查看进度
screen -r circrna_<species>

# 列出所有 screen 会话
screen -ls

# 实时查看 trace 输出
tail -f /data1/users/siyangming/circRNA_results/reports/<species>_trace.txt
```

## 5. 批量运行脚本

如需依次批量运行多个物种，可使用以下脚本模板：

```bash
screen -S circrna_batch
cd /data1/users/siyangming/nextflow_nf_core/circrna.nf/
conda activate nextflow

GENOMES=("Arabidopsis_thaliana" "Oryza_sativa" "Daucus_carota" "Beta_vulgaris")
LARGE_GENOMES=("Triticum_aestivum" "Alopecurus_myosuroides")

for genome in "${GENOMES[@]}"; do
    echo "Processing ${genome}..."
    nextflow run main.nf \
        --input "samplesheets/circrna_${genome}_circRNA.csv" \
        --genome "${genome}" \
        --tools circexplorer2 \
        --outdir "/data1/users/siyangming/circRNA_results/${genome}" \
        -profile server \
        -with-report "/data1/users/siyangming/circRNA_results/reports/${genome}_report.html" \
        -with-timeline "/data1/users/siyangming/circRNA_results/reports/${genome}_timeline.html" \
        -with-trace "/data1/users/siyangming/circRNA_results/reports/${genome}_trace.txt" \
        -resume
    echo "========================================="
    echo "${genome} completed!"
    echo "========================================="
done

for genome in "${LARGE_GENOMES[@]}"; do
    echo "Processing large genome ${genome}..."
    nextflow run main.nf \
        --input "samplesheets/circrna_${genome}_circRNA.csv" \
        --genome "${genome}" \
        --tools circexplorer2 \
        --outdir "/data1/users/siyangming/circRNA_results/${genome}" \
        -profile server \
        -c conf/large_genome.config \
        -with-report "/data1/users/siyangming/circRNA_results/reports/${genome}_report.html" \
        -with-timeline "/data1/users/siyangming/circRNA_results/reports/${genome}_timeline.html" \
        -with-trace "/data1/users/siyangming/circRNA_results/reports/${genome}_trace.txt" \
        -resume
    echo "========================================="
    echo "${genome} completed!"
    echo "========================================="
done
echo "All species processed!"
```

## 6. 注意事项

1. **FASTA文件必需**：流程运行前确保FASTA文件已上传到 `/data1/users/siyangming/FASTA/`
2. **样本数据路径**：样本表中指定的路径需要确保数据存在于服务器上
3. **资源配置**：服务器配置为128核CPU、503GB内存，`conf/server.config` 中已针对 circRNA 流程的 STAR、segemehl、CIRCexplorer2、CIRI2、find_circ、MapSplice、psirc 等关键进程优化资源分配
4. **容器选择**：使用 `-profile server`，启用 Docker 运行
5. **大型基因组**：小麦(Triticum_aestivum)和黑麦草(Alopecurus_myosuroides)基因组较大，运行时需追加 `-c conf/large_genome.config`，且 STAR_GENOMEGENERATE 与 STAR2PASS 内存需求高
6. **NCBI物种**：Alopecurus_myosuroides、Amaranthus_palmeri_hap1/hap2、Tragopogon_porrifolius_hap1/hap2、Lycium_ruthenicum、Cynodon_dactylon 等 NCBI 物种没有基因注释文件，流程可能无法进行基因注释、miRNA 靶向预测等下游分析步骤
7. **双单倍型物种**：Amaranthus_palmeri 和 Tragopogon_porrifolius 各有 hap1 和 hap2 两个基因组版本，共用同一份样本表，但需要分别运行（`--genome` 参数和 `--outdir` 路径不同）
8. **BSJ 检测工具**：通过 `--tools` 参数指定，默认 `circexplorer2`，可多选（如 `circexplorer2,ciri2,find_circ,segemehl,psirc,mapslice`）；工具组合越多，资源消耗越大、运行时间越长
9. **多用户共享环境**：服务器为多人共享环境，同时运行超过2个流程可能导致线程资源耗尽（`pthread_create failed (EAGAIN)`），建议用户之间协调运行时间，或使用 `-resume` 参数错开运行
10. **进程管理规范**：禁止使用 `Ctrl+Z` 暂停流程，暂停后的进程会持续占用内存和线程资源但不工作，导致资源泄漏。应使用 `Ctrl+C` 优雅退出，Nextflow 会保存状态以便后续恢复

## 7. 僵尸进程清理指南

当流程异常退出或被暂停后，可能会产生僵尸进程占用系统资源。

### 7.1 检查僵尸进程

```bash
# 查看所有 Nextflow Java 进程
ps aux | grep nextflow | grep -v grep

# 查看进程状态（状态为 T/Tl 表示暂停/停止）
ps aux | grep nextflow | grep -v grep | awk '{print $2, $8, $11}'
```

### 7.2 终止僵尸进程

```bash
# 终止所有 Nextflow Java 进程（请谨慎使用）
kill -9 $(ps aux | grep nextflow | grep -v grep | awk '{print $2}')

# 终止特定进程
kill -9 <pid1> <pid2> <pid3>
```

### 7.3 验证清理结果

```bash
ps aux | grep nextflow | grep -v grep
```

> ⚠️ **注意**：终止进程前，请确认这些进程确实是僵尸进程，而非正在运行的流程。正常运行的流程状态应为 `R`（运行中）或 `S`（睡眠中）。

## 8. 输出结果说明

运行完成后，结果将保存在 `--outdir` 指定的目录中：

```
circRNA_results/<species>/
├── multiqc_report.html        # 综合质量报告
├── pipeline_info/             # 流程信息（execution_report/timeline/trace）
├── reports/                   # trace/report/timeline 文件（由 server.config 写入）
├── fastqc/                    # FastQC 质控报告
├── trimgalore/                # Trim Galore 修剪结果
├── star/                      # STAR 比对结果与索引
├── star2pass/                 # STAR 2-pass 比对结果
├── hisat2/                    # HISAT2 比对结果（如使用）
├── segemehl/                  # segemehl 比对结果（如使用）
├── bwa/                       # BWA 比对结果（CIRI/find_circ 等使用）
├── bowtie/                    # Bowtie 比对结果
├── bowtie2/                   # Bowtie2 比对结果
├── circexplorer2/             # CIRCexplorer2 BSJ 检测结果
├── ciri2/                     # CIRI2 BSJ 检测结果
├── find_circ/                 # find_circ BSJ 检测结果
├── mapslice/                  # MapSplice 比对与检测结果
├── psirc/                     # psirc BSJ 量化与 FLI 检测结果
├── circrna_finder/            # circRNA_finder 检测结果
├── quantification/            # circRNA 量化结果（CIRIquant/psirc/sum/max）
├── mirna/                     # miRNA 靶向预测结果（miranda/targetscan）
├── fli/                       # Full-Length Isoform 检测结果
├── annotate/                  # circRNA 注释结果
└── bam/                       # BAM 文件
```

主要结果文件说明：

- **`circexplorer2/`**：默认 BSJ 检测工具输出，包含每个样本的 circRNA 列表（BED 格式）
- **`quantification/`**：circRNA 表达量矩阵，包含多种工具的合并量化结果（counts/TPM）
- **`mirna/`**：miRNA-circRNA 相互作用预测结果
- **`multiqc_report.html`**：综合质量控制报告，包含样本 QC、比对率、circRNA 检测统计等
