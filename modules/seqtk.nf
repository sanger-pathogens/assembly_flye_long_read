process SEQTK_OUT {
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