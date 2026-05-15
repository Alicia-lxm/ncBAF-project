         output_dir=/home/your_pathway/
         
         echo $output_dir

         featureCounts_input=${output_dir}/STAR_mm10/bam/
         featureCounts_output=${output_dir}/featureCounts/mm10/
         gtf=/home/your_pathway/mm10/Mus_musculus.GRCm38.102.gtf

         echo $featureCounts_input
         echo $featureCounts_output
         echo $gtf

#-p-pair_end
#-s_strand_specific
#C_Do not count read pairs that have their two ends mapping to different chromosomes or mapping to same chromosome but on different strands

         featureCounts -p -T 8 ${featureCounts_input}/*_sort.bam -F GTF -t gene -g gene_name -a ${gtf} \
                        -C \
                       -o ${featureCounts_output}/Counts_all_genename_mm10.txt

