process SEQTK_OUT {
    container "/software/pathogen/images/seqtk-1.3--ha92aebf_0.simg"
    publishDir mode: 'copy', pattern: "${output}", path: { 
		if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/final_assembly/"
		else "${params.results_dir}/test/${meta.ID}/final_assembly/"}
    input:
    tuple val(meta), path(clair3_filtered_vcf), path(clair_csi), path(assembly), path(consensus_out)

    output:
    tuple val(meta), path(output), emit: consensus_results

    script:
    output = "${meta.ID}.consensus.fasta"
    """
    seqtk seq ${consensus_out} > ${output}

    """
}