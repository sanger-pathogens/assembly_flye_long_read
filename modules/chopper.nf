process CHOPPER {
	label 'process_medium'
	container  "/software/pathogen/images/chopper-0.5.0--hd03093a_0.simg"
    publishDir "${params.results_dir}/${workflow.runName}/${meta.ID}/",  mode: 'copy', pattern: "${trim_count}"

	input:
		tuple val(meta), path(long_fastq)
	output:
		tuple val(meta), path(output), emit: filtered_fastq
        path(trim_count), emit: trimmed_count

	script:
	output = "${meta.ID}_filtered.fastq"
    trim_count = "${meta.ID}_removed_reads.txt"
	"""
	gunzip -c ${long_fastq} | chopper -l ${params.min_length} -q 8 > ${output} 2> ${trim_count}
	"""
}