#!/usr/bin/env nextflow

include { NANOQ    } from './modules/nanoq.nf'
include { PORECHOP    } from './modules/porechop.nf'
include { FLYE    } from './modules/flye.nf'
include { MINIMAP2 } from './modules/minimap2.nf'
include { RACON_CPU    } from './modules/racon.nf'
include { MEDAKA_CPU    } from './modules/medaka.nf'
include { QUAST; SUMMARY } from './modules/quast.nf'

def printHelp() {
    log.info """
    Usage:
    nextflow run . --manifest <path to manifest> --reference <path to reference>

    Options:
      --manifest                   Manifest containing paths to fastq files (mandatory)
      --help                       print this help message (optional)
    """.stripIndent()
}


workflow {

  manifest_ch = Channel.fromPath(params.manifest)

  fastq_path_ch = manifest_ch.splitCsv(header: true, sep: ',')
        .map{ row -> tuple(row.sample_id, file(row.long_fastq), row.genome_size) }

  manifest_ch.first().copyTo("${params.results_dir}/${workflow.runName}/submitted_manifest.csv")

  NANOQ(fastq_path_ch)

  PORECHOP(NANOQ.out.filtered_fastq)

  FLYE(PORECHOP.out.trimmed_fastq)

  MINIMAP2(FLYE.out.assembly_out)

  RACON_CPU(MINIMAP2.out.minimap2_sam)

  MEDAKA_CPU(RACON_CPU.out.polished_racon)

  QUAST(MEDAKA_CPU.out.medaka_out)

  SUMMARY(QUAST.out.quast_out.collect())
}