process FLYE {
    container  "/software/pathogen/images/flye-2.9.1--py310h590eda1_0.simg"
	publishDir "${params.results_dir}/${sample_id}2_assembly",  mode: 'copy', pattern: 'assembly*', saveAs: { filename -> "${sample}_$filename" }
	publishDir "${params.results_dir}/${sample_id}/2_assembly",  mode: 'copy', pattern: 'flye.log', saveAs: { filename -> "${sample_id}_$filename" }

	input:
	tuple val(barcode), val(sample_id), path(trimmed_fastq), val(genome_size)

	output:
	tuple val(barcode), val(sample_id), path(trimmed_fastq), path("assembly.fasta"), path("assembly_info.txt"), path("assembly_graph.gfa"), path("assembly_graph.gv"), emit: assembly_out
	path("flye.log")
	script:
	"""
	flye --nano-raw ${trimmed_fastq} --genome-size ${genome_size} --threads ${params.flye_threads} --out-dir \$PWD ${params.flye_args}
	"""
}