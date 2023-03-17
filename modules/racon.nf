process RACON_CPU {
    container  "/software/pathogen/images/racon-1.3.3--he860b03_1.simg"
	//publishDir "$params.outdir/$sample/3_polishing_long_reads",  mode: 'copy', pattern: '*fasta', saveAs: { filename -> "${sample}_${prefix}_${raconv}_${params.racon_nb}.fasta"}
	//publishDir "$params.outdir/$sample/3_polishing_long_reads",  mode: 'copy', pattern: '*log', saveAs: { filename -> "${sample}_$filename" }
	//publishDir "$params.outdir/$sample/3_polishing_long_reads",  mode: 'copy', pattern: "*_version.txt"
	
    input:
		tuple val(barcode), val(sample_id), path(trimmed_fastq), path(assembly), path(info), path(gfa), path(gv)
		path(mapped_sam)

	output:
		tuple val(barcode), val(sample_id), path(trimmed_fastq),  path(output), emit: polished_racon
        
	script:

	prefix="flye"
	raconv="racon"
	output="${prefix}_${raconv}_${sample_id}.fasta"

	"""
	racon ${params.racon_args} -t ${params.racon_threads} ${trimmed_fastq} ${mapped_sam} ${assembly} --include-unpolished > ${output}
	"""
}