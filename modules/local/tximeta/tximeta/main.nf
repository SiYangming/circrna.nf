process TXIMETA_TXIMETA {
    tag "$meta.id"
    label "process_medium"

    conda "${moduleDir}/environment.yml"
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/bioconductor-tximeta%3A1.20.1--r43hdfd78af_1' :
        'biocontainers/bioconductor-tximeta:1.20.1--r43hdfd78af_1' }"

    input:
    tuple val(meta), path("quants/*")
    val quant_type

    output:
    tuple val(meta), path("*.rds"), emit: se
    path "versions.yml"           , emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: meta.id
    """
    #!/usr/bin/env Rscript --vanilla

    # Script for importing and processing transcript-level quantifications.
    # Written by Lorena Pantano, later modified by Jonathan Manning, and released
    # under the MIT license.

    # Loading required libraries
    library(tximeta)

    ################################################
    ################################################
    ## Main script starts here                    ##
    ################################################
    ################################################

    # Define pattern for file names based on quantification type
    pattern <- ifelse('$quant_type' == "kallisto",
                    ifelse(length(list.files('quants', pattern = "abundance.h5", recursive = T, full.names = T)) != 0,
                        "abundance.h5",
                        "abundance.tsv"),
                    "quant.sf")

    fns <- list.files('quants', pattern = pattern, recursive = T, full.names = T)
    names <- basename(dirname(fns))
    names(fns) <- names

    coldata <- data.frame(files = fns, names = names)
    rownames(coldata) <- coldata[["names"]]

    # Import transcript-level quantifications
    se <- tximeta(coldata, type = '$quant_type', txOut = TRUE)

    # Save summarized experiment to file
    saveRDS(se, file = paste0('$prefix', '.rds'))

    ################################################
    ################################################
    ## R SESSION INFO                             ##
    ################################################
    ################################################

    sink(paste("R_sessionInfo.log", sep = '.'))
    citation("tximeta")
    print(sessionInfo())
    sink()

    ################################################
    ################################################
    ## VERSIONS FILE                              ##
    ################################################
    ################################################

    r.version <- strsplit(version[['version.string']], ' ')[[1]][3]
    tximeta.version <- as.character(packageVersion('tximeta'))

    writeLines(
        c(
            '"${task.process}":',
            paste('    bioconductor-tximeta:', tximeta.version)
        ),
    'versions.yml')

    ################################################
    ################################################
    ################################################
    ################################################
    """

    stub:
    """
    touch ${meta.id}.rds

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        bioconductor-tximeta: \$(Rscript -e "library(tximeta); cat(as.character(packageVersion('tximeta')))")
    END_VERSIONS
    """
}
