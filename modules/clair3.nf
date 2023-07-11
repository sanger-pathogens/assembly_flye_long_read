process CLAIR3 {
    tag "${meta.ID}"
    label "cpu_8"
    label "mem_32"
    label "time_12"

    container  "/software/pathogen/images/clair3-1.0.1--py39hb9dc472_0.simg"

    input:
        tuple val(meta),  path(assembly), path(bam_index), path(clair3_bam), path(assembly_fai)
    output:
        tuple val(meta), path(assembly),  path(output), emit: clair3_out

    script:
    output = "clair3/merge_output.vcf.gz"
    """
    run_clair3.sh --bam_fn=${clair3_bam} --ref_fn=${assembly} --threads=${params.clair3_threads} --platform="ont" --model_path="/usr/local/bin/models/r941_prom_sup_g5014" --output=clair3 --include_all_ctgs --no_phasing_for_fa --haploid_sensitive
    """
}