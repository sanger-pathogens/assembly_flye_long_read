process PORECHOP {
	container  "/software/pathogen/images/porechop-0.2.3_seqan2.1.1--py36h2d50403_3.simg"
	input:
		tuple val(barcode), val(sample_id), file(long_fastq), val(genome_size)
	output:
		tuple val(barcode), val(sample_id), file("trimmed.fastq.gz"), val(genome_size), emit: trimmed_fastq

	script:
	"""
	porechop -i ${long_fastq} -t ${params.porechop_threads} -o trimmed.fastq.gz ${params.porechop_args}
	"""
}