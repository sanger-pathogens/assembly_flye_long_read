process MINIMAP2 {
    tag "${meta.ID}"
    label "cpu_8"
    label "mem_32"
    label "time_12"

    container  "/software/pathogen/images/minimap2-2.17--hed695b0_2.simg"

    input:
    tuple val(meta), path(trimmed_fastq), path(assembly)

    output:
    tuple val(meta), path(trimmed_fastq), path(assembly), path(output), emit: minimap2_sam

    script:
    prefix="flye"
    output="${prefix}_${meta.ID}.gfa.sam"
    """
    minimap2 -t ${params.polishing_threads} -ax map-ont ${assembly} ${trimmed_fastq} > ${output}
    """
}