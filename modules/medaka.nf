process MEDAKA_CPU {
	label 'process_high'
    container  "/software/pathogen/images/medaka-1.7.2--py38h6239ad4_1.simg"
	publishDir mode: 'copy', pattern: "${output}", saveAs: { filename -> "final_assembly" }, path: { 
		if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/"
		else "${params.results_dir}/test/${meta.ID}/"}

    input:
	tuple val(meta), path(trimmed_fastq), path(draft)

	output:
	tuple val(meta), path(final_file_name), emit: medaka_out
	path(output), emit: consensus_results

	script:

    output = "${meta.ID}.consensus.fasta"
    model = "${params.pore}_${params.device}_${params.caller_variant}_${params.caller_version}"
	final_file_name = "${output}/${meta.ID}.fasta"

	"""
	medaka_consensus -i ${trimmed_fastq} -d ${draft} -o ${output} -t ${params.medaka_threads} -m ${model}

	mv ${output}/consensus.fasta ${final_file_name}
	"""
}