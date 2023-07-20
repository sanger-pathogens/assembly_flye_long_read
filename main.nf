#!/usr/bin/env nextflow

/*
========================================================================================
    HELP
========================================================================================
*/

def printHelp() {
    log.info """
    Usage:
    nextflow run main.nf --manifest <path to manifest>

    Options:
        --manifest                   Manifest containing paths to fastq files. (mandatory)
        --results_dir                Name of results folder. [default: nextflow_results] (optional)
        --trimmer                    Program to use to subsample reads based on length or quality. Available options: nanoq, chopper, skip (for no trimming). [default: nanoq] (optional)
        --min_length                 Minimum read length to accept and keep after trimming. [default: 1000] (optional)
        --read_quality               Quality of read input for flye. Only change if very high quality reads are used. Available options: nano-hq, nano-raw. [default: nano-raw] (optional)
        --flye_threads               Threads to use for flye. [default: 10] (optional)
        --flye_args                  Testing option to add additonal parameters to flye. (optional)
        --model                      Model to use for medaka. Select an appropiate model depending on flow cell. Available options: R9, R10 or a named medaka model. [default: R9] (optional)
                                     NOTE: The model used for R9 is r941_min_hac_g507. The model used for R10 is r103_hac_g507.
        --long_polisher              Tool to use for long read polishing. Available options: medaka, racon, clair3. [default: medaka] (optional)
        --medaka_threads             Threads to use for medaka. [default: 10] (optional)
        --clair3_threads             Threads to use for clair3. [default: 32] (optional)
        --polishing_threads          Threads to use for minimap2 (and racon, if used for polishing). [default: 4] (optional)
        --racon_args                 Testing option to add additonal parameters for racon. (optional)
        --help                       Print this help message. (optional)
    """.stripIndent()
}

if (params.help) {
      printHelp()
      exit 0
}

/*
========================================================================================
    IMPORT MODULES/SUBWORKFLOWS
========================================================================================
*/

//
// MODULES
//
include { validate_parameters                  } from './modules/helper_functions.nf'
include { NANOQ                                } from './modules/nanoq.nf'
include { CHOPPER                              } from './modules/chopper.nf'
include { FLYE                                 } from './modules/flye.nf'
include { MINIMAP2                             } from './modules/minimap2.nf'
include { RACON_CPU                            } from './modules/racon.nf'
include { MEDAKA_CPU                           } from './modules/medaka.nf'
include { PROCESS_READ_MAPPING; INDEX_ASSEMBLY } from './modules/samtools.nf'
include { CLAIR3                               } from './modules/clair3.nf'
include { CREATE_CONSENSUS                     } from './modules/bcftools.nf'
include { SEQTK_OUT                            } from './modules/seqtk.nf'
include { QUAST; SUMMARY                       } from './modules/quast.nf'

//
// SUBWORKFLOWS
//
include { INPUT_CHECK } from './subworkflows/input_check'

/*
========================================================================================
    VALIDATE INPUTS
========================================================================================
*/

validate_parameters()

/*
========================================================================================
    RUN MAIN WORKFLOW
========================================================================================
*/

workflow {
    manifest = file(params.manifest)

    //print submitted manifest to output directory or test directory if nf-test is run
    if (params.test == false) {
        Channel.fromPath(manifest).first().copyTo("${params.results_dir}/${workflow.runName}/submitted_manifest.csv")
    }
    if (params.test == true) {
        Channel.fromPath(manifest).first().copyTo("${params.results_dir}/test/submitted_manifest.csv")
    }

    INPUT_CHECK(manifest)

    //to be updated for manifest input however take flowcell type and select appropiate medaka model for use
    if (params.model == "R9") {
        model_ch = Channel.of("r941_min_hac_g507")
    } else if (params.model == "R10") {
        model_ch = Channel.of("r103_hac_g507")
    } else {
        model_ch = Channel.of({params.model})
    }

    //trimmer process selection nanoq or chopper can return to main workflow after flye
    if (params.trimmer == "nanoq") {
        NANOQ(INPUT_CHECK.out.long_fastq)
        FLYE(NANOQ.out.filtered_fastq)
    }

    if (params.trimmer == "chopper") {
        CHOPPER(INPUT_CHECK.out.long_fastq)
        FLYE(CHOPPER.out.filtered_fastq)
    }

    if (params.trimmer == "skip") {
        FLYE(INPUT_CHECK.out.long_fastq)
    }

    //mapping is used for both polishers so single call needed
    MINIMAP2(FLYE.out.assembly_out)

    //if medaka is chosen racon and medaka are used which contain most of the reference indexing and shorter list of processes
    if (params.long_polisher == "medaka") {
        RACON_CPU(MINIMAP2.out.minimap2_sam)
        //.first() used here to return the model for each output of racon_cpu. When manifest input is used a metadata tuple approach will be used instead
        MEDAKA_CPU(RACON_CPU.out.polished_racon, model_ch.first())
        QUAST(MEDAKA_CPU.out.medaka_out)
    }

    //clair3 requires indexes to be generated for draft assembly as well as mapping output so requires more processing
    if (params.long_polisher == "clair3") {
        PROCESS_READ_MAPPING(MINIMAP2.out.minimap2_sam)
        INDEX_ASSEMBLY(MINIMAP2.out.minimap2_sam)

        PROCESS_READ_MAPPING.out.processed_mapping
            .join(INDEX_ASSEMBLY.out.referenced_assembly)
            .set { grouped_assembly }

        CLAIR3(grouped_assembly)
        CREATE_CONSENSUS(CLAIR3.out.clair3_out)
        SEQTK_OUT(CREATE_CONSENSUS.out.bcf_out)
        QUAST(SEQTK_OUT.out.consensus_results)
    }

    //collection of quast output TSV's to create a summary table
    SUMMARY(QUAST.out.quast_out.collect())
}
