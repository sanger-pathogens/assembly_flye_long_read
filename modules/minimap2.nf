process MINIMAP2 {
	label 'process_high'
    container  "/software/pathogen/images/minimap2-2.17--hed695b0_2.simg"
    input:
		tuple val(meta), path(trimmed_fastq), path(assembly), path(info), path(gfa), path(gv)

	output:
		tuple val(meta), path(trimmed_fastq), path(assembly), path(info), path(gfa), path(gv), path(output), emit: minimap2_sam
        
	script:

	prefix="flye"
	output="${prefix}_${meta.ID}.gfa.sam"

	"""
	minimap2 -t ${params.polishing_threads} -ax map-ont ${assembly} ${trimmed_fastq} > ${output}
	"""
}