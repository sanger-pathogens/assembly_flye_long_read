process NANOQ {
	container  "${params.singularity_image_dir}nanoq-0.10.0.sif"
	input:
		tuple val(barcode), val(sample_id), path(long_fastq), val(genome_size)
	output:
		tuple val(barcode), val(sample_id), path("*filtered.fastq"), val(genome_size), emit: filtered_fastq

	script:
	output = "${sample_id}_filtered.fastq"
	"""
	nanoq -i ${long_fastq} -l 1000  -m 10000 -q 8 -w 15 > ${output}
	"""
}