#suitble_for_PairEnd150_ATAC_seq_mm10

###download_data_To_fq_gz
###change_output_dir
###bowtie_index
###bw_genomesize

#PREPARE
         output_dir=/home/your_pathway/
         
         echo $output_dir
         
         cd ${output_dir}
         mkdir -p trim/fq_gz
         mkdir bowtie_m
         mkdir bowtie_h
         mkdir markdup
         mkdir bamTobw
         mkdir Genrich
         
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
                    trim_galore -j 4 -q 25 --phred33 --length 50 -e 0.1 --fastqc --stringency 5 --paired \
                                     ${trim_galore_input}${i}/*1.fq.gz \
                                     ${trim_galore_input}${i}/*2.fq.gz \
                                     -o ${trim_galore_output}
                    mv ${output_dir}/trim/*.fq.gz  ${output_dir}/trim/fq_gz/${i}
                done
            

#BOWTIE_m
             index=/home/D106_home/D106_HJ/refer/refer_ChIP_bowtie2_index/bowtie2_index/mm10/mm10
             bowtie2_input=${output_dir}/trim/fq_gz/
             bowtie2_output=${output_dir}/bowtie_m/

             echo $index
             echo $bowtie2_input
             echo $bowtie2_output

             for i in $(ls ${bowtie2_input})
                 do
                   echo $i
                   bowtie2 -p 8 --very-sensitive -k 10 \
                   -x ${index} \
                   -1 ${bowtie2_input}${i}/*_val_1.fq.gz -2 ${bowtie2_input}${i}/*_val_2.fq.gz \
                                             |samtools view -@ 7 -u - \
                                             |samtools sort -@ 7 -n -o ${bowtie2_output}${i}_m.bam -

                done

#BOWTIE_h
             index=/home/D106_home/D106_HJ/refer/refer_ChIP_bowtie2_index/bowtie2_index/hg19/hg19
             bowtie2_input=${output_dir}/trim/fq_gz/
             bowtie2_output=${output_dir}/bowtie_h/

             echo $index
             echo $bowtie2_input
             echo $bowtie2_output

             for i in $(ls ${bowtie2_input})
                 do
                   echo $i
                   bowtie2 -p 8 --very-sensitive -k 10 \
                   -x ${index} \
                   -1 ${bowtie2_input}${i}/*_val_1.fq.gz -2 ${bowtie2_input}${i}/*_val_2.fq.gz \
                                             |samtools view -@ 7 -u - \
                                             |samtools sort -@ 7 -n -o ${bowtie2_output}${i}_h.bam -

                done


#DEDUP_m
              markdup_input=${output_dir}/bowtie_m/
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
#peakcalling_Genrich
               Genrich_input=${output_dir}/bowtie_m/
               Genrich_output=${output_dir}/Genrich/

                echo $Genrich_input
                echo $Genrich_output

                for i in $(ls ${Genrich_input})
                      do
                        echo $i
                          cd ${Genrich_output}
                           Genrich -j -y -r -e chrM -v -t ${Genrich_input}${i} -o ${Genrich_output}${i}.narrowPeak
                      done

