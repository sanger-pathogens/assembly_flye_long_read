process NANOQ {
	label 'process_low'
	container  "/software/pathogen/images/nanoq-0.10.0--hec16e2b_0.simg"
	input:
		tuple val(meta), path(long_fastq)
	output:
		tuple val(meta), path(output), emit: filtered_fastq

	script:
	output = "${meta.ID}_filtered.fastq"
	"""
	nanoq -i ${long_fastq} -l ${params.min_length} ${params.nanoq_args} > ${output}
	"""
}