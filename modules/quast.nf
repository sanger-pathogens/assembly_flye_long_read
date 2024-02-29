process QUAST {
    tag "${meta.ID}"
    label "cpu_1"
    label "mem_1"
    label "time_1"

    container  'quay.io/biocontainers/quast:5.0.2--py36pl5321hcac48a8_7'

    publishDir mode: 'copy', pattern: "${report_txt}", saveAs: { filename -> "quast_report" }, path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/lr_polished_assembly/"
        else "${params.results_dir}/test/${meta.ID}/lr_polished_assembly/"
    }
    publishDir mode: 'copy', pattern: "${consensus}", path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/lr_polished_assembly/"
        else "${params.results_dir}/test/${meta.ID}/lr_polished_assembly/"
    }

    input:
    tuple val(meta), path(consensus)

    output:
    path(report_path), emit: quast_out
    path(report_txt), emit: text_report
    path(consensus)

    script:
    output = "${meta.ID}_assembly_stats"
    report_path = "${output}/transposed_report.tsv"
    report_txt = "${output}/report.txt"
    """
    quast.py ${consensus} -o ${output} --no-html --no-plots
    """
}

process SUMMARY {
    label "cpu_1"
    label "mem_1"
    label "time_1"

    container  'quay.io/biocontainers/quast:5.0.2--py36pl5321hcac48a8_7'

    publishDir mode: 'copy', pattern: "${summary}", saveAs: { filename -> "summary_quast_report.tsv" }, path: {
        if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/"
        else "${params.results_dir}/test/"
    }

    input:
    path 'transposed_report???.tsv'

    output:
    path(summary), emit: summary_out

    script:
    summary = "quast_summary.tsv"
    """
    head -n 1 transposed_report001.tsv > ${summary} && tail -n +2 -q transposed_report*.tsv >> ${summary}
    """
}