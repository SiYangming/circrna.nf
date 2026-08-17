process CIRCTEST_PREPARE {
    label 'process_low'

    conda "${moduleDir}/environment.yml"
    container "biocontainers/r-base:4.2.1"

    input:
    tuple val(meta), path(gene_counts), path(circ_counts)

    output:
    tuple val(meta), path('*_genes.tsv'), path('*_circs.tsv'), emit: counts, optional: true

    path "versions.yml"                 , emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: meta.id
    """
    #!/usr/bin/env Rscript

    circ <- read.table("${circ_counts}", header=T, sep="\\t", check.names = FALSE)
    gene <- read.table("${gene_counts}", header=T, sep="\\t", check.names = FALSE, row.names = 1)

    gene <- gene[circ\$gene_id, ]

    rownames(circ) <- circ\$tx
    rownames(gene) <- rownames(circ)
    circ\$tx <- NULL

    if (nrow(circ) != nrow(gene)) {
        stop("Number of rows in circ and gene counts do not match")
    }

    if (nrow(circ) > 0) {
        write.table(circ, "${prefix}_circs.tsv", sep="\\t", quote=F, row.names=T)
        write.table(gene, "${prefix}_genes.tsv", sep="\\t", quote=F, row.names=T)
    }

    ################################################
    ################################################
    ## VERSIONS FILE                              ##
    ################################################
    ################################################

    r.version <- strsplit(version[['version.string']], ' ')[[1]][3]

    writeLines(
        c(
            '"${task.process}":',
            paste('    r-base:', r.version)
        ),
    'versions.yml')

    ################################################
    ################################################
    ################################################
    ################################################
    """
}
