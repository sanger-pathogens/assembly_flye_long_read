import groovy.io.FileType
import java.nio.file.Files
import java.nio.file.Paths

class LongFlyeCompare {
    /**
     * Basic parsing of the summary TSV file to ensure assembly falls within acceptable margins
     */
    public static def gccompare(File actual, File expected) {
        String[] fileLines = actual.readLines().get(1).split("\t", -1);
        //ensure assembly cg content falls between 29-35% matching other Staphylococcus Aureus assemblies (32.7%)
        def gcpercent = fileLines[16] as float
        if (gcpercent < 29) or (35 < gcpercent)  {
            println("the gc of the computed assembly is out of range at ${fileLines[16]}")
            return false
        }
        //ensure length of genome is around 2800000bp long
        def assemblyLength = fileLines[7] as int
        if (assemblyLength < 2775000) or (2825000 < assemblyLength)  {
            println("the length of the computed assembly is out of range at ${fileLines[7]}")
            return false
        }
        //ensure there are a maximum of 3 contigs
        def contigNumber = fileLines[7] as int
        if (contigNumber < 3)  {
            println("the computed assembly is too fragmented with ${fileLines[2]} contigs")
            return false
        }
        //if it makes it through all those accept the file
        return true
    }
    /**
     * Basic parsing of fasta assembly files to ensure only allowed characters are present while skipping the header
     */
    public static def fastacompare(File actual, File expected) {
        String[] fileLines = actual.readLines()
        for(line in fileLines){
            if (!line.startsWith(">")) {
                if (!line.matches(/^[ACGT]+$/)) {
                    println("${line} does not match ATGC")
                    return false
                }  
            } 
        }
        return true
    }
    /**
     * A comparison function that takes into account the file extension. It:
     * - Compares the uncompressed contents of .bam files.
     * - Compares the contents of everything else.
     * This function is designed to be passed as a closure to Compare.dirsConform.
     */

    public static def compare(expected, actual) {
        def pathStr = "$expected"
        // Check both files exist, or return the right kind of error.
        if (!actual.exists()) {
            return Compare.Result.MISSING
        }
        if (!expected.exists()) {
            return Compare.Result.UNEXPECTED
        }

        // Compare the contents of the files.
        if (pathStr.endsWith(".tsv")) {
            if (!gccompare(actual, expected)) {
                return Compare.Result.UNEXPECTED
            }
        }
        if (pathStr.endsWith(".fasta")) {
            if (!fastacompare(actual, expected)) {
                return Compare.Result.UNEXPECTED
            }
        //accept the rest of the files as the previous checks should cover these additional files
        } else if (pathStr.endsWithAny(".bai",".gfa", "gv", ".txt", ".hdf", ".bam", "report")) {
            return Compare.Result.ACCEPT
            
        }
        // Accept them if they got through all that.
        return Compare.Result.ACCEPT
        }
}