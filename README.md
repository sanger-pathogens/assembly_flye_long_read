# Assembly Flye Long Read

This pipeline performs assembly of long read data using `Flye` and polishing carried out by `Racon`/`Medaka`. QC statistics are provided using QUAST.
This pipeline assumes data has been basecalled using `Guppy` and does not support trimming of adapters as the latest versions of `Guppy` trim these. Reads of short length or poor quality are removed within the pipeline to ensure high quality assembly either by `nanoq` or `chopper` based on preference. 

## Help
A help messsage is included when running `nextflow run main.nf --help`

```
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
```

## Inputs:
A manifest is supplied using the `--manifest` option.

The manifest is a file consisting of five columns in CSV format.
```
ID,long_fastq,genome_size
```

- `ID`: name of the sample output directory including assembly and quast outputs
- `long_fastq`: path to the basecalled, adapter trimmed and demultiplexed read associated to that ID
- `genome_size`: approximate size of the genome; used by flye to reduce memory use while producing the draft assemblies (optional - leave blank if not supplied or unknown)
**TODO: Is `genome_size` optional for this pipeline, as it is for the assembly_flye_hybrid pipeline?**

## Outputs:
Within the `runName` directory you will have a copy of the submitted manifest and a quast summary TSV for all samples within the submitted manifest.

Each sample output directory has the following subdirectories:
- `Draft_assembly` - Contains your draft assembly directly from flye and the `flye.log` file for extra information on the assembly.
- `Final_assembly` - Contains the consensus fasta final assembly from medaka and quast summary based on this.

## Unique to the current release:
**TODO: Are these still current?**
- Currently the pipeline supports optional parameters within Flye and Racon processes. This will need to be removed at the time of production.
- Currently the pipeline publishes all assemblies and quast summaries under the `runName` directory. This needs to be changed before central use is enabled.
