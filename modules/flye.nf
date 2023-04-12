process FLYE {
    container  "/software/pathogen/images/flye-2.9.1--py310h590eda1_0.simg"
	publishDir "${params.results_dir}/${workflow.runName}/${sample_id}/draft_assembly",  mode: 'copy', pattern: "${outdir}/assembly*"
	publishDir "${params.results_dir}/${workflow.runName}/${sample_id}/draft_assembly",  mode: 'copy', pattern: "${outdir}/flye.log"

	input:
	tuple val(sample_id), path(trimmed_fastq), val(genome_size)

	output:
	tuple val(sample_id), path(trimmed_fastq), path("${outdir}/assembly.fasta"), path("${outdir}/assembly_info.txt"), path("${outdir}/assembly_graph.gfa"), path("${outdir}/assembly_graph.gv"), emit: assembly_out
	path("${outdir}/flye.log")
	
	script:
	outdir = "${sample_id}_flye"
	"""
	flye --${params.read_quality} ${trimmed_fastq} --genome-size ${genome_size} --threads ${params.flye_threads} -o ${outdir} ${params.flye_args}
	"""
}