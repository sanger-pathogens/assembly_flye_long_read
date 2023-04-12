process MINIMAP2 {
    container  "/software/pathogen/images/minimap2-2.17--hed695b0_2.simg"
    input:
		tuple val(sample_id), path(trimmed_fastq), path(assembly), path(info), path(gfa), path(gv)

	output:
		tuple val(sample_id), path(trimmed_fastq), path(assembly), path(info), path(gfa), path(gv), path(output), emit: minimap2_sam
        
	script:

	prefix="flye"
	output="${prefix}_${sample_id}.gfa.sam"

	"""
	minimap2 -t ${params.racon_threads} -ax map-ont ${assembly} ${trimmed_fastq} > ${output}
	"""
}