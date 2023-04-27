process PROCESS_READ_MAPPING {
    container "/software/pathogen/images/samtools-1.14--hb421002_0.simg"
    input:
    tuple val(meta), path(trimmed_fastq), path(assembly), path(info), path(gfa), path(gv), path(mapped_sam)

    output:
    tuple val(meta), path(trimmed_fastq),  path(assembly), path("${clair3_bam}.bai"), path(clair3_bam), emit: processed_mapping

    script:
    clair3_bam = "${meta.ID}_clair3.bam"
    """
    samtools sort ${mapped_sam} > ${clair3_bam}
    samtools index ${clair3_bam}

    """
}

process INDEX_ASSEMBLY {
    container "/software/pathogen/images/samtools-1.14--hb421002_0.simg"
    input:
    tuple val(meta), path(trimmed_fastq), path(assembly), path(info), path(gfa), path(gv), path(mapped_sam)

    output:
    path("*.fai"), emit: referenced_assembly

    script:
    """
    samtools faidx ${assembly}
    """
}