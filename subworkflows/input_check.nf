//
// Check input manifest and get read channels
//

workflow INPUT_CHECK {
    take:
    manifest // file: /path/to/manifest.csv

    main:
    Channel
        .fromPath( manifest )
        .ifEmpty {exit 1, log.info "Cannot find path file ${manifest}"}
        .splitCsv ( header:true, sep:',' )
        .map { create_fastq_channels(it) }
        .map { meta, long_fastq -> [ meta, long_fastq ]}
        .filter{ meta, long_fastq -> long_fastq != 'NA' }
        .set { long_fastq }

    emit:
    long_fastq // channel: [ tuple val(sample_id), long_fastq, genome_size ]
}

def create_fastq_channels(LinkedHashMap row) {
    def meta = [:]
    meta.ID = row.ID
    if (row.genome_size) {
        meta.genome_size = "${row.genome_size}"
    }

    def array = []
    // check long_fastq
    if ( !(row.long_fastq == 'NA') ) {
        if ( !file(row.long_fastq).exists() ) {
            exit 1, "ERROR: Please check input manifest -> Long FastQ file does not exist!\n${row.long_fastq}"
        }
        long_fastq = file(row.long_fastq)
    } else { long_fastq = 'NA' }

    array = [ meta, long_fastq ]
    return array
}
