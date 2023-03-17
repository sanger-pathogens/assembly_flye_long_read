process MEDAKA_CPU {
    container  "/software/pathogen/images/medaka-1.7.2--py38h6239ad4_1.simg"
	//publishDir "$params.outdir/$sample/3_polishing_long_reads",  mode: 'copy', pattern: '*fasta', saveAs: { filename -> "${sample}_${prefix_lr}.fasta"}
	//publishDir "$params.outdir/$sample/3_polishing_long_reads",  mode: 'copy', pattern: '*log', saveAs: { filename -> "${sample}_$filename" }
	//publishDir "$params.outdir/$sample/3_polishing_long_reads",  mode: 'copy', pattern: "*_version.txt"	

    input:
	tuple val(barcode), val(sample), path(trimmed_fastq), path(draft)


	output:
	tuple val(barcode), path(trimmed_fastq), val(sample), path(output), emit: medaka_out

	script:

    output = "${sample}.consensus.fasta"
    model = "${params.pore}_${params.device}_${params.caller_variant}_${params.caller_version}"

	"""
	medaka_consensus -i ${trimmed_fastq} -d ${draft} -o ${output} -t ${params.medaka_threads} -m ${model}
	"""
}