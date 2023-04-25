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
        --trimmer                    What program to use to subsample reads based on length or quality default = nanoq (optional) alternative option is chopper 
        --min_length                 minimum read length to accept and keep after trimming default = 1000 (optional)
        --read_quality               quality of read input for flye only changed if very high quality reads used default = nano-raw alternative option is nano-hq
        --flye_threads               threads to use for flye default = 10 (optional)
        --flye_args                  testing option to add additonal parameters to flye (optional)
        --model                      model to use for medaka default = r941_min_hac_g507 (optional) if using R10 flow cell use r103_hac_g507
        --medaka_threads             threads to use for medaka default = 10 (optional)
        --pore                       flow cell pore style used for sequencing default = r941 (optional)
        --device                     sequencing device used to generate reads default = min (optional)
        --caller_variant             caller variant for basecalling examples being fast or high accuracy default = hac (optional)
        --caller_version             version of guppy used to basecall reads default = g507 (optional)
        --polishing_threads          threads to use for racon and minimap2 steps default = 4 (optional)
        --racon_args                 testing option to add additonal parameters for racon (optional)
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

  if (params.test == false) {Channel.fromPath( manifest ).first().copyTo("${params.results_dir}/${workflow.runName}/submitted_manifest.csv")}
  if (params.test == true) {Channel.fromPath( manifest ).first().copyTo("${params.results_dir}/test/submitted_manifest.csv")}

  INPUT_CHECK(manifest)

  if (params.model == "R9") {
    model_ch = Channel.of("r941_min_hac_g507")
  } else if (params.model == "R10") {
    model_ch = Channel.of("r103_hac_g507")
  } else {
    model_ch = Channel.of({params.model})
  }
  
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

  MEDAKA_CPU(RACON_CPU.out.polished_racon, model_ch)

  QUAST(MEDAKA_CPU.out.medaka_out)

  SUMMARY(QUAST.out.quast_out.collect())
}