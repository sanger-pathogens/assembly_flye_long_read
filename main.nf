#!/usr/bin/env nextflow

include { NANOQ    } from './modules/nanoq.nf'
include { PORECHOP    } from './modules/porechop.nf'
include { FLYE    } from './modules/flye.nf'
include { MINIMAP2 } from './modules/minimap2.nf'
include { RACON_CPU    } from './modules/racon.nf'
include { MEDAKA_CPU    } from './modules/medaka.nf'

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
            .map{ row -> tuple(row.barcode, row.sample_id, file(row.long_fastq), row.genome_size) }

  NANOQ(fastq_path_ch)

  PORECHOP(NANOQ.out.filtered_fastq)

  FLYE(PORECHOP.out.trimmed_fastq)

  MINIMAP2(FLYE.out.assembly_out)

  RACON_CPU(FLYE.out.assembly_out, MINIMAP2.out.minimap2_sam)

  MEDAKA_CPU(RACON_CPU.out.polished_racon)
}