process QUAST {
	label 'process_low'
    container  "/software/pathogen/images/quast-5.0.2.simg"

	publishDir "${params.results_dir}/${workflow.runName}/${sample_id}",  mode: 'copy', pattern: "${report_txt}", saveAs: { filename -> "quast_report" }

    input:
	tuple val(meta), path(consensus)


	output:
	path(report_path), emit: quast_out
	path(report_txt), emit: text_report

	script:

    output = "${meta.ID}_assembly_stats"
	report_path = "${output}/transposed_report.tsv"
	report_txt = "${output}/report.txt"

	"""
	quast.py ${consensus} -o ${output} --no-html --no-plots 
	"""
}

process SUMMARY {
	label 'process_low'
	container  "/software/pathogen/images/quast-5.0.2.simg"
	publishDir "${params.results_dir}/${workflow.runName}",  mode: 'copy', pattern: "${summary}", saveAs: { filename -> "summary_quast_report.tsv" }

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