process ABRICATE_ECOH {
    container "/software/pathogen/images/abricate-1.0.1.simg"
    publishDir mode: 'copy', pattern: "${output}", path: { 
		if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/abricate/"
		else "${params.results_dir}/test/${meta.ID}/abricate/"}
    input:
	tuple val(meta), path(consensus)

	output:
	path(output), emit: ecoh_out

	script:

    output = "${meta.ID}_EcOH"

	"""
	abricate ${consensus} --db ecoh > ${output}
	"""
}

process ABRICATE_VFDB {
    container "/software/pathogen/images/abricate-1.0.1.simg"
    publishDir mode: 'copy', pattern: "${output}", path: { 
		if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/abricate/"
		else "${params.results_dir}/test/${meta.ID}/abricate/"}
    input:
	tuple val(meta), path(consensus)

	output:
	path(output), emit: vfdb_out

	script:

    output = "${meta.ID}_VFDB"

	"""
	abricate ${consensus} --db vfdb > ${output}
	"""
}

process ABRICATE_ECOLI_VF {
    container "/software/pathogen/images/abricate-1.0.1.simg"
    publishDir mode: 'copy', pattern: "${output}", path: { 
		if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/${meta.ID}/abricate/"
		else "${params.results_dir}/test/${meta.ID}/abricate/"}
    input:
	tuple val(meta), path(consensus)

	output:
	path(output), emit: ecoli_vf_out

	script:

    output = "${meta.ID}_ecoli_vf"

	"""
	abricate ${consensus} --db ecoli_vf > ${output}
	"""
}

process ABRICATE_SUMMARY {
    container "/software/pathogen/images/abricate-1.0.1.simg"
    publishDir mode: 'copy', pattern: "summary*.tsv", path: { 
		if ("${params.test}" == false ) "${params.results_dir}/${workflow.runName}/"
		else "${params.results_dir}/test/"}
    input:
	path(abricate_ecoh_csv)
	path(abricate_vfdb_csv)
	path(abricate_ecoli_vf_csv)

	output:
	path("*abricate.tsv"), emit: abricate_summary

	script:

    ecoh_output = "summary_ecoh_abricate.tsv"
	vfdb_output = "summary_vfdb_abricate.tsv"
	ecoli_vf_output = "summary_ecoli_vf_abricate.tsv"

	"""
	abricate --summary *EcOH > ${ecoh_output}

	abricate --summary *VFDB > ${vfdb_output}
	
	abricate --summary *ecoli_vf > ${ecoli_vf_output}
	"""
}