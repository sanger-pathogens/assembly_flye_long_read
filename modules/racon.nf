process RACON_CPU {
    tag "${meta.ID}"
    label "cpu_8"
    label "mem_32"
    label "time_12"

    container  "/software/pathogen/images/racon-1.3.3--he860b03_1.simg"

    input:
    tuple val(meta), path(trimmed_fastq), path(assembly), path(mapped_sam)

    output:
    tuple val(meta), path(trimmed_fastq),  path(output), emit: polished_racon

    script:
    output="racon_${meta.ID}.fasta"

    """
    racon ${params.racon_args} -t ${params.polishing_threads} ${trimmed_fastq} ${mapped_sam} ${assembly} --include-unpolished > ${output}
    """
}