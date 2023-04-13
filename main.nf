#!/usr/bin/env nextflow

//
// MODULES
//
include { NANOQ          } from './modules/nanoq.nf'
include { CHOPPER        } from './modules/chopper.nf'
include { FLYE           } from './modules/flye.nf'
include { MINIMAP2       } from './modules/minimap2.nf'
include { RACON_CPU      } from './modules/racon.nf'
include { MEDAKA_CPU     } from './modules/medaka.nf'
include { QUAST; SUMMARY } from './modules/quast.nf'

//
// SUBWORKFLOWS
//
include { INPUT_CHECK    } from './subworkflows/input_check'

//
// HELP
//

def printHelp() {
    log.info """
    Usage:
    nextflow run . --manifest <path to manifest> --reference <path to reference>

    Options:
      --manifest                   Manifest containing paths to fastq files (mandatory)
      --help                       print this help message (optional)
    """.stripIndent()
}

//
// VALIDATE PARAMS
//

def validate_path_param(
    param_option, 
    param, 
    type="file", 
    mandatory=true) {
        valid_types=["file", "directory"]
        if (!valid_types.any { it == type }) {
                log.error("Invalid type '${type}'. Possibilities are ${valid_types}.")
                return 1
        }
        param_name = (param_option - "--").replaceAll("_", " ")
        if (param) {
            def file_param = file(param)
            if (!file_param.exists()) {
                log.error("The given ${param_name} '${param}' does not exist.")
                return 1
            } else if (
                (type == "file" && !file_param.isFile())
                ||
                (type == "directory" && !file_param.isDirectory())
            ) {
                log.error("The given ${param_name} '${param}' is not a ${type}.")
                return 1
            }
        } else if (mandatory) {
            log.error("No ${param_name} specified. Please specify one using the ${param_option} option.")
            return 1
        }
        return 0
    }

def validate_parameters() {
    def errors = 0

    errors += validate_path_param("--manifest", params.manifest)

    if (errors > 0) {
        log.error(String.format("%d errors detected", errors))
        exit 1
    }
}

validate_parameters()

//
// MAIN WORKFLOW
//

workflow {

  manifest = file(params.manifest)

  Channel.fromPath( manifest ).first().copyTo("${params.results_dir}/${workflow.runName}/submitted_manifest.csv")

  INPUT_CHECK(manifest)
  
  if (params.trimmer == "nanoq") {
    NANOQ(INPUT_CHECK.out.long_fastq)
    
    FLYE(NANOQ.out.filtered_fastq)
  }
  if (params.trimmer == "chopper") {
    CHOPPER(INPUT_CHECK.out.long_fastq)

    FLYE(CHOPPER.out.filtered_fastq)
  }

  MINIMAP2(FLYE.out.assembly_out)

  RACON_CPU(MINIMAP2.out.minimap2_sam)

  MEDAKA_CPU(RACON_CPU.out.polished_racon)

  QUAST(MEDAKA_CPU.out.medaka_out)

  SUMMARY(QUAST.out.quast_out.collect())
}