process MEDAKA_CPU {
    tag "${meta.ID}"
    label "cpu_8"
    label "mem_32"
    label "time_12"

    container  "/software/pathogen/images/medaka-1.8.0--py38hdaa7744_0.simg"

    if (params.keep_intermediate_files) publishDir mode: 'copy', pattern: "medaka_consensus", saveAs: { filename -> "lr_polished_assembly_mapping" }, path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/"
        else "${params.results_dir}/test/${meta.ID}/"
    }

    input:
    tuple val(meta), path(trimmed_fastq), path(draft)
    val(model)

    output:
    tuple val(meta), path(final_file_name), emit: medaka_out
    path(output), emit: consensus_results

    script:
    output = "medaka_consensus"
    final_file_name = "${output}/${meta.ID}.fasta"
    """
    medaka_consensus -i ${trimmed_fastq} -d ${draft} -o ${output} -t ${params.medaka_threads} -m ${model}

    mv ${output}/consensus.fasta ${final_file_name}
    """
}