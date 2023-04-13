process FLYE {
	label 'process_high'
    container  "/software/pathogen/images/flye-2.9.1--py310h590eda1_0.simg"
	publishDir "${params.results_dir}/${workflow.runName}/${meta.ID}/draft_assembly/",  mode: 'copy', pattern: "${outdir}/assembly*", saveAs: { filename -> "${meta.ID}_draft.fasta" }
	publishDir "${params.results_dir}/${workflow.runName}/${meta.ID}/draft_assembly/",  mode: 'copy', pattern: "${outdir}/flye.log", saveAs: { filename -> "${meta.ID}_draft_log.txt" }

	input:
	tuple val(meta), path(trimmed_fastq)

	output:
	tuple val(meta), path(trimmed_fastq), path("${outdir}/assembly.fasta"), path("${outdir}/assembly_info.txt"), path("${outdir}/assembly_graph.gfa"), path("${outdir}/assembly_graph.gv"), emit: assembly_out
	path("${outdir}/flye.log")
	
	script:
	outdir = "${meta.ID}_flye"
	"""
	flye --${params.read_quality} ${trimmed_fastq} --genome-size ${meta.genome_size} --threads ${params.flye_threads} -o ${outdir} ${params.flye_args}
	"""
}