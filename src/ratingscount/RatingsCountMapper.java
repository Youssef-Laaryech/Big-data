package com.hadoop.ratingscount;

import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.LongWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Mapper;

import java.io.IOException;

/**
 * RatingsCount Mapper
 * Input  : (offset, line) — ligne du fichier u.data
 * Output : (rating, 1)   — émet 1 pour chaque occurrence d'une note
 *
 * Format d'une ligne u.data :
 *   userID \t movieID \t rating \t timestamp
 */
public class RatingsCountMapper extends Mapper<LongWritable, Text, Text, IntWritable> {

    private final static IntWritable one = new IntWritable(1);
    private Text rating = new Text();

    @Override
    public void map(LongWritable key, Text value, Context context)
            throws IOException, InterruptedException {

        // Découper la ligne par tabulation
        String[] fields = value.toString().split("\t");

        // Le rating est en 3ème position (index 2)
        if (fields.length >= 3) {
            rating.set(fields[2]);
            context.write(rating, one);
        }
    }
}
