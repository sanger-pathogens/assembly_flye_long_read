#!/usr/bin/env nextflow

//
// MODULES
//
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
include { ABRICATE_ECOH; ABRICATE_VFDB; ABRICATE_ECOLI_VF; ABRICATE_SUMMARY } from './modules/abricate.nf'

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
        --model                      model to use for medaka by specifing flow cell you can allow the pipeline to select a appropiate model depending on flow cell (R9, R10 or known model) R9 = r941_min_hac_g507 R10 = r103_hac_g507 default = R9
        --long_polisher              tool to use for long read polishing default = Racon/medaka alternative option is clair3 (optional)
        --medaka_threads             threads to use for medaka default = 10 (optional)
        --clair3_threads             threads to use for clair3 default = 32 (optional)
        --device                     sequencing device used to generate reads default = min (optional)
        --caller_variant             caller variant for basecalling examples being fast or high accuracy default = hac (optional)
        --caller_version             version of guppy used to basecall reads default = g507 (optional)
        --polishing_threads          threads to use for minimap2 (and racon if used for polishing) steps default = 4 (optional)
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



//
// MAIN WORKFLOW
//

workflow {
  if (params.help) {
        printHelp()
        exit 0
  }

  validate_parameters()

  manifest = file(params.manifest)

  //print submitted manifest to output directory or test directory if nf-test is run
  if (params.test == false) {Channel.fromPath( manifest ).first().copyTo("${params.results_dir}/${workflow.runName}/submitted_manifest.csv")}
  if (params.test == true) {Channel.fromPath( manifest ).first().copyTo("${params.results_dir}/test/submitted_manifest.csv")}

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

  //mapping is used for both polishers so single call needed
  MINIMAP2(FLYE.out.assembly_out)

  //if medaka is chosen racon and medaka are used which contain most of the reference indexing and shorter list of processes
  if (params.long_polisher == "medaka") {
    RACON_CPU(MINIMAP2.out.minimap2_sam)

    //.first() used here to return the model for each output of racon_cpu. When manifest input is used a metadata tuple approach will be used instead
    MEDAKA_CPU(RACON_CPU.out.polished_racon, model_ch.first())

    ABRICATE_ECOH(MEDAKA_CPU.out.medaka_out)

    ABRICATE_VFDB(MEDAKA_CPU.out.medaka_out)

    ABRICATE_ECOLI_VF(MEDAKA_CPU.out.medaka_out)

    ABRICATE_SUMMARY(ABRICATE_ECOH.out.ecoh_out.collect(), ABRICATE_VFDB.out.vfdb_out.collect(), ABRICATE_ECOLI_VF.out.ecoli_vf_out.collect())

    QUAST(MEDAKA_CPU.out.medaka_out)
  }

  //clair3 requires indexes to be generated for draft assembly as well as mapping output so requires more processing
  if (params.long_polisher == "clair3") {

    PROCESS_READ_MAPPING(MINIMAP2.out.minimap2_sam)

    INDEX_ASSEMBLY(MINIMAP2.out.minimap2_sam)

    CLAIR3(PROCESS_READ_MAPPING.out.processed_mapping ,INDEX_ASSEMBLY.out.referenced_assembly)

    CREATE_CONSENSUS(CLAIR3.out.clair3_out)

    SEQTK_OUT(CREATE_CONSENSUS.out.bcf_out)

    QUAST(SEQTK_OUT.out.consensus_results)

    ABRICATE_ECOH(SEQTK_OUT.out.consensus_results)

    ABRICATE_VFDB(SEQTK_OUT.out.consensus_results)

    ABRICATE_ECOLI_VF(SEQTK_OUT.out.consensus_results)

    ABRICATE_SUMMARY(ABRICATE_ECOH.out.ecoh_out.collect(), ABRICATE_VFDB.out.vfdb_out.collect(), ABRICATE_ECOLI_VF.out.ecoli_vf_out.collect())
  }

  //collection of quast output TSV's to create a summary table
  SUMMARY(QUAST.out.quast_out.collect())
}