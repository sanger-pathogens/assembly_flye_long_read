process PORECHOP {
	container  "/software/pathogen/images/porechop-0.2.3_seqan2.1.1--py36h2d50403_3.simg"
	input:
		tuple val(sample_id), path(filtered_long_fastq), val(genome_size)
	output:
		tuple val(sample_id), path(output), val(genome_size), emit: trimmed_fastq

	script:

	output = "${sample_id}_trimmed.fastq"
	"""
	porechop -i ${filtered_long_fastq} -t ${params.porechop_threads} -o ${output} ${params.porechop_args}
	"""
}