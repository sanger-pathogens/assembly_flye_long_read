process SEQTK_OUT {
    tag "${meta.ID}"
    label "cpu_1"
    label "mem_1"
    label "time_1"

    container "/software/pathogen/images/seqtk-1.3--ha92aebf_0.simg"

    input:
    tuple val(meta), path(consensus_out)

    output:
    tuple val(meta), path(output), emit: consensus_results

    script:
    output = "${meta.ID}.fasta"
    """
    seqtk seq ${consensus_out} > ${output}
    """
}