process CHOPPER {
    tag "${meta.ID}"
    label "cpu_1"
    label "mem_8"
    label "time_1"

    container  'quay.io/biocontainers/chopper:0.5.0--hd03093a_0'

    publishDir mode: 'copy', pattern: "${trim_count}", path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/"
        else "${params.results_dir}/test/${meta.ID}/"
    }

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