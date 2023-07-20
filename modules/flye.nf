process FLYE {
    tag "${meta.ID}"
    label "cpu_8"
    label "mem_32"
    label "time_12"

    container  "/software/pathogen/images/flye-2.9.2--py310h590eda1_0.simg"

    publishDir mode: 'copy', pattern: "${outdir}/assembly.*", saveAs: { filename -> "${meta.ID}_draft.fasta" }, path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/draft_assembly/"
        else "${params.results_dir}/test/${meta.ID}/draft_assembly/"
    }
    publishDir mode: 'copy', pattern: "${outdir}/assembly_info.txt", saveAs: { filename -> "${meta.ID}_info.txt" }, path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/draft_assembly/"
        else "${params.results_dir}/test/${meta.ID}/draft_assembly/"
    }
    publishDir mode: 'copy', pattern: "${outdir}/flye.log", saveAs: { filename -> "${meta.ID}_draft_log.txt" }, path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/draft_assembly/"
        else "${params.results_dir}/test/${meta.ID}/draft_assembly/"
    }
    if (params.keep_intermediate_files) publishDir mode: 'copy', pattern: "${outdir}/*.gfa", saveAs: { filename -> "${meta.ID}_graph.gfa" }, path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/draft_assembly/"
        else "${params.results_dir}/test/${meta.ID}/draft_assembly/"
    }
    if (params.keep_intermediate_files) publishDir mode: 'copy', pattern: "${outdir}/*.gv", saveAs: { filename -> "${meta.ID}_graph.gv" }, path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/draft_assembly/"
        else "${params.results_dir}/test/${meta.ID}/draft_assembly/"
    }

    input:
    tuple val(meta), path(trimmed_fastq)

    output:
    tuple val(meta), path(trimmed_fastq), path("${outdir}/assembly.fasta"), emit: assembly_out
    path("${outdir}/flye.log")
    path("${outdir}/assembly_info.txt")
    path("${outdir}/assembly_graph.gfa")
    path("${outdir}/assembly_graph.gv")

    script:
    outdir = "${meta.ID}_flye"
    if ( meta.genome_size == null )
        """
        flye --${params.read_quality} ${trimmed_fastq} --threads ${params.flye_threads} -o ${outdir} ${params.flye_args}
        """
    else
        """
        flye --${params.read_quality} ${trimmed_fastq} --genome-size ${meta.genome_size} --threads ${params.flye_threads} -o ${outdir} ${params.flye_args}
        """
}