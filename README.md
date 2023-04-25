# Assembly Flye Long Read

This pipeline performs assembly of long read data using Flye with Polishing from long reads carried out by Racon/Medaka. QC statistics are provided using QUAST.
This pipeline assumes data has been basecalled using guppy and does not support trimming of adatpters as the latest versions of guppy trim these. Reads of short length or poor quality are removed within the pipeline to ensure high quality assembly either by nanoq or chopper based on preference. 

## Inputs:
Manifest supplied using --manifest flag:
File consisting of three columns in CSV format.
ID,long_fastq,genome_size
The ID will be the final naming of the sample asssembly directory including quast outputs.
long_fastq is a path to the basecalled, adapter trimmed and demultiplexed read assoiated to that ID.
genome_size is the rough size of the genome which is used by flye to reduce memory use while producing the draft assemblies

## Outputs:
Within the runName directory you will have a copy of the submitted manifest and a quast summary TSV for all samples within the submitted manifest.

There will be two subdirectorys:
Draft_assembly - Which contains your draft assebemly directly from flye as well as the fly.log file for extra information on the assemly.
Final_assembly - Which contains the consensus fasta final assembly from medaka as well as a quast summary based from this.

## Unique to the current release:
Currently the pipeline supports optional parameters within Flye and Racon processes. This will need to be removed at the time of produciton.
As well as this currently the pipeline publishes all assemblies and quast summarys under the runName directory. This needs to be changed before central use is enabled.
Finally the current retry stratgey could be improved to only increase resorces where needed based on exit codes.

    manifest = ""
    trimmer = "nanoq"
    min_length = "1000"
    read_quality = "nano-raw"
    flye_threads = "10"
    flye_args= ""
    medaka_threads = "10"
    pore = "r941"
    device = "min"
    caller_variant = "hac"
    caller_version = "g507"
    polishing_threads = "4"
    racon_args = ""