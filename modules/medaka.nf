process MEDAKA_CPU {
    container  "/software/pathogen/images/medaka-1.7.2--py38h6239ad4_1.simg"

	publishDir "${params.results_dir}/${workflow.runName}/${sample_id}/",  mode: 'copy', pattern: "${output}", saveAs: { filename -> "final_assembly" }

    input:
	tuple val(sample_id), path(trimmed_fastq), path(draft)

	output:
	tuple val(sample_id), path(final_file_name), emit: medaka_out
	path(output), emit: consensus_results

	script:
    output = "${sample_id}.consensus.fasta"
    model = "${params.pore}_${params.device}_${params.caller_variant}_${params.caller_version}"
	final_file_name = "${output}/${sample_id}_consensus.fasta"

	"""
	medaka_consensus -i ${trimmed_fastq} -d ${draft} -o ${output} -t ${params.medaka_threads} -m ${model}

	mv ${output}/consensus.fasta ${output}/${sample_id}_consensus.fasta
	"""
}