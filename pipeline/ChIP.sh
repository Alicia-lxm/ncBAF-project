#suitble_for_PairEnd150_ChIP_seq_mm10

###download_data_To_fq_gz
###change_output_dir
###change_file_name
###bowtie_index
###bw_genomesize

#PREPARE
         output_dir=/home/your_pathway/
         
         echo $output_dir
         
         cd ${output_dir}
         mkdir -p trim/fq_gz
         mkdir bowtie
         mkdir MACS2
         mkdir bamTobw
         mkdir markdup

#TRIM
#       trim_galore_input=${output_dir}/fq_gz/
#       trim_galore_output=${output_dir}/trim/

#       echo $trim_galore_output
#       echo $trim_galore_input

#            for i in $(ls ${trim_galore_input})
#                do
#                   echo $i
#                      cd $trim_galore_output/fq_gz/
#                      mkdir ${i}
#                       trim_galore -q 25 --phred33 --length 50 -e 0.1 --fastqc --stringency 5 --paired \
#                         ${trim_galore_input}${i}/*_1*.gz \
#                         ${trim_galore_input}${i}/*_2*.gz \
#                         -o ${trim_galore_output}
#                      mv ${output_dir}/trim/*.gz  ${output_dir}/trim/fq_gz/${i}
#                done
            

#BOWTIE
#             index=/home/D106_home/D106_HJ/refer/refer_ChIP_bowtie2_index/bowtie2_index/mm10/mm10
#             bowtie2_input=${output_dir}/trim/fq_gz/
#             bowtie2_output=${output_dir}/bowtie/

#             echo $index
#             echo $bowtie2_input
#             echo $bowtie2_output

#             for i in $(ls ${bowtie2_input})
#                 do
#                   echo $i
#                   bowtie2 -p 8 \
#                   -x ${index} \
#                   -1 ${bowtie2_input}${i}/*_val_1.fq.gz -2 ${bowtie2_input}${i}/*_val_2.fq.gz | samtools view -bS -h -F4 -@ 12 -o ${bowtie2_output}${i}.bam
#
#                done


#DEDUP
              markdup_input=${output_dir}/bowtie/
              markdup_output=${output_dir}/markdup/

              echo $markdup_input
              echo $markdup_output

              for i in $(ls ${markdup_input})
                    do
                       echo $i
                       cd $markdup_output
                       samtools collate -@ 11 -o ${i}_col.bam ${markdup_input}${i}
                       samtools fixmate  -@ 11 -m  ${i}_col.bam ${i}_col_fix.bam
                       samtools sort  -@ 11 -o ${i}_col_fix_pos.bam ${i}_col_fix.bam
                       samtools markdup -@ 11 -r ${i}_col_fix_pos.bam ${i}_col_fix_pos_markdup.bam
                       rm ${i}_col.bam
                       rm ${i}_col_fix.bam
                       rm ${i}_col_fix_pos.bam
                     done


#bamTobw
               BamToBw_input=${output_dir}/markdup/
               BamToBw_output=${output_dir}/bamTobw/

                echo $BamToBw_input
                echo $BamToBw_output

                for i in $(ls ${BamToBw_input})
                      do
                        echo $i
                          cd ${BamToBw_output}
                           samtools index -@ 11 ${BamToBw_input}${i}

                           bamCoverage -p 8 -bs 10 \
                        --effectiveGenomeSize 2652783500 --normalizeUsing CPM \
                        -b ${BamToBw_input}${i} \
                        -o ${BamToBw_input}${i}_CPM.bw
                      done
