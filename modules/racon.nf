process RACON_CPU {
    container  "/software/pathogen/images/racon-1.3.3--he860b03_1.simg"
    input:
		tuple val(barcode), val(sample_id), path(trimmed_fastq), path(assembly), path(info), path(gfa), path(gv)
		path(mapped_sam)

	output:
		tuple val(barcode), val(sample_id), path(trimmed_fastq),  path(output), emit: polished_racon
        
	script:
	output="racon_${sample_id}.fasta"

	"""
	racon ${params.racon_args} -t ${params.racon_threads} ${trimmed_fastq} ${mapped_sam} ${assembly} --include-unpolished > ${output}
	"""
}