process PROCESS_READ_MAPPING {
    tag "${meta.ID}"
    label "cpu_1"
    label "mem_1"
    label "time_1"

    container "/software/pathogen/images/samtools-1.14--hb421002_0.simg"

    input:
    tuple val(meta), path(trimmed_fastq), path(assembly), path(mapped_sam)

    output:
    tuple val(meta), path(assembly), path("${clair3_bam}.bai"), path(clair3_bam), emit: processed_mapping

    script:
    clair3_bam = "${meta.ID}_clair3.bam"
    """
    samtools sort ${mapped_sam} > ${clair3_bam}
    samtools index ${clair3_bam}
    """
}

process INDEX_ASSEMBLY {
    tag "${meta.ID}"
    label "cpu_1"
    label "mem_1"
    label "time_1"

    container "/software/pathogen/images/samtools-1.14--hb421002_0.simg"

    input:
    tuple val(meta), path(trimmed_fastq), path(assembly), path(mapped_sam)

    output:
    tuple val(meta), path("*.fai"), emit: referenced_assembly

    script:
    """
    samtools faidx ${assembly}
    """
}