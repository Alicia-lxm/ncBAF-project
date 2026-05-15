#suitble_for_PairEnd150_ChIP_seq_mm10

###download_data_To_fq_gz
###change_output_dir
###change_file_name
###bowtie_index
###bw_genomesize

#PREPARE
         output_dir=/data/your_pathway/
         echo $output_dir
         
         cd ${output_dir}
         mkdir -p trim/fq_gz
         mkdir bowtie_m
         mkdir bowtie_h
         mkdir bamTobw
         mkdir markdup_m
         mkdir markdup_h
         mkdir MACS2

#TRIM
       trim_galore_input=${output_dir}/fq_gz/
       trim_galore_output=${output_dir}/trim/

       echo $trim_galore_output
       echo $trim_galore_input

            for i in $(ls ${trim_galore_input})
                do
                   echo $i
                      cd $trim_galore_output/fq_gz/
                      mkdir ${i}
                       trim_galore -q 25 --phred33 --length 50 -e 0.1 --stringency 5 --paired \
                         ${trim_galore_input}${i}/*R1*.gz \
                         ${trim_galore_input}${i}/*R2*.gz \
                         -o ${trim_galore_output}
                      mv ${output_dir}/trim/*.gz  ${output_dir}/trim/fq_gz/${i}
                done
            

#BOWTIE_m
             index=/home/WangSaisai/reference/mm10_index/mm10_bowtie2_index/mm10
             bowtie2_input=${output_dir}/trim/fq_gz/
             bowtie2_output=${output_dir}/bowtie_m/

             echo $index
             echo $bowtie2_input
             echo $bowtie2_output

             for i in $(ls ${bowtie2_input})
                 do
                   echo $i
                   bowtie2 -p 8 --local --very-sensitive-local --no-unal --no-mixed --no-discordant --phred33 -I 10 -X 700 \
                   -x ${index} \
                   -1 ${bowtie2_input}${i}/*_val_1.fq.gz -2 ${bowtie2_input}${i}/*_val_2.fq.gz | samtools view -bS -h -F4 -@ 12 -o ${bowtie2_output}${i}_m.bam

                done


#DEDUP_m
              markdup_input=${output_dir}/bowtie_m/
              markdup_output=${output_dir}/markdup_m/

              echo $markdup_input
              echo $markdup_output

              for i in $(ls ${markdup_input})
                    do
                       echo $i
                       cd $markdup_output
                       samtools collate ${markdup_input}${i} ${i}_col
                       samtools fixmate  -@ 11 -m  ${i}_col.bam ${i}_col_fix.bam
                       samtools sort  -@ 11 -o ${i}_col_fix_pos.bam ${i}_col_fix.bam
                       samtools markdup -@ 11 -r ${i}_col_fix_pos.bam ${i}_col_fix_pos_markdup.bam
                       rm ${i}_col.bam
                       rm ${i}_col_fix.bam
                       rm ${i}_col_fix_pos.bam
                     done

#BOWTIE_h
             index=/home/GMM/index/hg19/hg19
             bowtie2_input=${output_dir}/trim/fq_gz/
             bowtie2_output=${output_dir}/bowtie_h/

             echo $index
             echo $bowtie2_input
             echo $bowtie2_output

             for i in $(ls ${bowtie2_input})
                 do
                   echo $i
                   bowtie2 -p 8 --local --very-sensitive-local --no-unal --no-mixed --no-discordant --phred33 -I 10 -X 700 \
                   -x ${index} \
                   -1 ${bowtie2_input}${i}/*_val_1.fq.gz -2 ${bowtie2_input}${i}/*_val_2.fq.gz | samtools view -bS -h -F4 -@ 12 -o ${bowtie2_output}${i}_h.bam

                done


#DEDUP_h
              markdup_input=${output_dir}/bowtie_h/
              markdup_output=${output_dir}/markdup_h/

              echo $markdup_input
              echo $markdup_output

              for i in $(ls ${markdup_input})
                    do
                       echo $i
                       cd $markdup_output
                       samtools collate ${markdup_input}${i} ${i}_col
                       samtools fixmate  -@ 11 -m  ${i}_col.bam ${i}_col_fix.bam
                       samtools sort  -@ 11 -o ${i}_col_fix_pos.bam ${i}_col_fix.bam
                       samtools markdup -@ 11 -r ${i}_col_fix_pos.bam ${i}_col_fix_pos_markdup.bam
                       rm ${i}_col.bam
                       rm ${i}_col_fix.bam
                       rm ${i}_col_fix_pos.bam
                     done

#bamTobw_M
               BamToBw_input=${output_dir}/markdup_m/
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
                        -o ${BamToBw_output}${i}_CPM.bw
                      done
#bamTobw_Human
               BamToBw_input=${output_dir}/markdup_h/
               BamToBw_output=${output_dir}/bamTobw/

                echo $BamToBw_input
                echo $BamToBw_output

                for i in $(ls ${BamToBw_input})
                      do
                        echo $i
                          cd ${BamToBw_output}
                           samtools index -@ 11 ${BamToBw_input}${i}

                           bamCoverage -p 8 -bs 10 \
                        --effectiveGenomeSize 2864785220 --normalizeUsing CPM \
                        -b ${BamToBw_input}${i} \
                        -o ${BamToBw_output}${i}_CPM_h.bw
                      done

#MACS2_M
	GOI_bam_dir=${output_dir}/markdup_m/
	output_dir=${output_dir}/MACS2/

	echo $GOI_bam_dir
	echo $output_dir

 	 for i in $(ls ${GOI_bam_dir})
 		 do
 			 echo $i
  			  macs2 callpeak \
   	 		-t ${GOI_bam_dir}${i} \
   			 -n ${i} \
   			 --outdir ${output_dir} \
   			 -B \
   			 -q 0.05 \
  			  -f BAMPE \
  			  -g mm \
  			  --cutoff-analysis
  		done
