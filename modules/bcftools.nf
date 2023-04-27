process CREATE_CONSENSUS {
    container "/software/pathogen/images/bcftools-1.14--h88f3f91_0.simg"
    input:
    tuple val(meta), path(assembly), path(trimmed_fastq),  path(clair3_vcf)

    output:
    tuple val(meta), path(clair3_filtered_vcf), path("${clair3_filtered_vcf}.csi"), path(assembly), path(output), emit: bcf_out

    script:
    clair3_filtered_vcf = "filtered.vcf.gz"
    output = "${meta.ID}_bcf_out"
    """
    bcftools view -i '%QUAL>=10' -O b ${clair3_vcf} > ${clair3_filtered_vcf}
    bcftools index ${clair3_filtered_vcf}
    bcftools consensus -f ${assembly} ${clair3_filtered_vcf} > ${output}
    """
}