process MAJORITY_VOTE {
    tag "$meta.id"
    label 'process_medium'

    conda "${moduleDir}/environment.yml"
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
            'oras://community.wave.seqera.io/library/polars_pyyaml:962a0cf7480258c7' :
            'community.wave.seqera.io/library/polars_pyyaml:ad93db0d7bcd508e' }"

    input:
    tuple val(meta), path(bindingsites)

    output:
    tuple val(meta), path("${meta.id}.majority.tsv"), emit: tsv
    tuple val(meta), path("${meta.id}.targets.tsv") , emit: targets
    path "versions.yml"                             , emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    min_tools = params.mirna_min_tools
    """
    #!/usr/bin/env python3

    import platform

    import polars as pl
    import yaml

    paths = "${bindingsites}".split(" ")

    df = pl.scan_csv(paths,
                     separator="\\t",
                     has_header=False,
                     new_columns=['mirna', 'target', 'start', 'end', 'tool'])

    df = df.select(["mirna", "target", "tool"])

    df = df.group_by(['mirna', 'target']).agg(pl.col("tool").n_unique())

    df = df.filter(pl.col("tool") > int("${min_tools}")) \\
        .select(["mirna", "target"])

    df = df.collect()

    df.write_csv('${meta.id}.majority.tsv', separator='\\t', include_header=False)

    # Create targets file

    df = df.group_by('mirna').agg(pl.col("target").str.concat(","))

    df.write_csv('${meta.id}.targets.tsv', separator='\\t', include_header=False)

    # Create version file
    versions = {
        "${task.process}" : {
            "python": platform.python_version(),
            "polars": pl.__version__,
        }
    }

    with open("versions.yml", "w") as f:
        f.write(yaml.dump(versions))
    """

    stub:
    """
    touch ${meta.id}.majority.tsv

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        python: \$(python --version | sed 's/Python //g')
        pandas: \$(python -c "import pandas; print(pandas.__version__)")
    END_VERSIONS
    """
}
