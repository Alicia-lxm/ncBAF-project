#suitble_for_pairEnd150_strand_specific_RNA-seq_mm10_STAR

###change_output_dir
###STAR_index
###PEorSE_trim_and_STAR_input
###IMPORTANT_PEorSE_samtools--f2_or_not

#PREPARE
         output_dir=/home/your_pathway/
         echo $output_dir
         cd ${output_dir}
         
        
         mkdir -p STAR_mm10/sam
         mkdir -p STAR_mm10/bam
         mkdir -p STAR_dm6/sam
         mkdir -p STAR_dm6/bam
         mkdir -p trim/fq_gz
         mkdir bamTobw
         mkdir -p featureCounts/mm10
         mkdir -p featureCounts/dm6
         mkdir -p R/DESeq2

#TRIM
       trim_galore_input=${output_dir}/fq_gz/
       trim_galore_output=${output_dir}/trim/

       echo $trim_galore_output
       echo $trim_galore_input

            for i in $(ls ${trim_galore_input})
                do
                   echo $i
                    cd ${trim_galore_output}
                    mkdir ${output_dir}/trim/fq_gz/${i}
                      trim_galore -q 25 --phred33 --length 50 -e 0.1 --fastqc --stringency 5 -o ${trim_galore_output} --paired \
                                       ${trim_galore_input}${i}/*1.f*.gz \
                                       ${trim_galore_input}${i}/*2.f*.gz
                                       
                      mv ${output_dir}/trim/*.gz  ${output_dir}/trim/fq_gz/${i}
                done

#STAR_m
             index_m=/home/D106_home/D106_HJ/refer/refer_RNA_seq_STAR/mm10/mm10/
             STAR_input=${output_dir}/trim/fq_gz/
             STAR_output=${output_dir}/STAR_mm10/

             echo $index_m
             echo $STAR_input
             echo $STAR_output

             for i in $(ls ${STAR_input})
                 do
                   echo $i
                   cd ${STAR_output}
                   STAR --readFilesIn ${STAR_input}${i}/*_val_1.fq.gz ${STAR_input}${i}/*_val_2.fq.gz --genomeDir ${index_m} --runThreadN 8 --outSAMtype SAM --readFilesCommand zcat --outFilterMismatchNoverLmax 0.2 --outFileNamePrefix ${STAR_output}${i}_m
                done
             mv ${output_dir}/STAR_mm10/*.sam  ${output_dir}/STAR_mm10/sam/


#STAR_dm
             index_dm=/home/D106_home/D106_HJ/refer/refer_RNA_seq_STAR/dm6/dm6/
             STAR_input=${output_dir}/trim/fq_gz/
             STAR_output=${output_dir}/STAR_dm6/

             echo $index_dm
             echo $STAR_input
             echo $STAR_output

             for i in $(ls ${STAR_input})
                 do
                   echo $i
                   cd ${STAR_output}
                   STAR --readFilesIn ${STAR_input}${i}/*_val_1.fq.gz ${STAR_input}${i}/*_val_2.fq.gz --genomeDir ${index_dm} --runThreadN 8 --outSAMtype SAM --readFilesCommand zcat --outFilterMismatchNoverLmax 0.2 --outFileNamePrefix ${STAR_output}${i}_dm
                done
             mv ${output_dir}/STAR_dm6/*.sam  ${output_dir}/STAR_dm6/sam/

#sam_to_bam_m
             sam_input=${output_dir}/STAR_mm10/sam/
             sam_output=${output_dir}/STAR_mm10/bam/

             echo $sam_input
             echo $sam_output

             for i in $(ls ${sam_input})
                 do
                   echo $i
                   samtools view -bS -h -F 4 -f 2 -q 7 -@ 12 -o ${sam_output}${i}.bam ${sam_input}${i}
                 done
#sam_to_bam_dm
             sam_input=${output_dir}/STAR_dm6/sam/
             sam_output=${output_dir}/STAR_dm6/bam/

             echo $sam_input
             echo $sam_output

             for i in $(ls ${sam_input})
                 do
                   echo $i
                   samtools view -bS -h -F 4 -f 2 -q 7 -@ 12 -o ${sam_output}${i}.bam ${sam_input}${i}
                 done

#samtools_sort
         BamToBw_input=${output_dir}/STAR_mm10/bam/
         BamToBw_output=${output_dir}/bamTobw/

         echo $BamToBw_input
         echo $BamToBw_output

         for i in $(ls ${BamToBw_input})
                      do
                        echo $i
                            cd ${BamToBw_output}
                            samtools sort -@12 -o ${BamToBw_input}${i}_sort.bam ${BamToBw_input}${i}
                            samtools index -@ 11 ${BamToBw_input}${i}_sort.bam

                           bamCoverage -p 8 -bs 10 \
                        --effectiveGenomeSize 2652783500 --normalizeUsing CPM \
                        -b ${BamToBw_input}${i}_sort.bam \
                        -o ${BamToBw_output}${i}_CPM.bw
                      done
