package org.hadoop.wordcount;

import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.LongWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Mapper;

import java.io.IOException;
import java.util.StringTokenizer;

/**
 * WordCount Mapper
 * Input  : (offset, line)
 * Output : (word, 1)
 */
public class WCountMap extends Mapper<LongWritable, Text, Text, IntWritable> {

    private final static IntWritable one = new IntWritable(1);
    private Text word = new Text();

    @Override
    public void map(LongWritable key, Text value, Context context)
            throws IOException, InterruptedException {

        // Tokeniser chaque ligne en mots
        StringTokenizer tokenizer = new StringTokenizer(value.toString());

        while (tokenizer.hasMoreTokens()) {
            // Normaliser en minuscules et supprimer la ponctuation
            String token = tokenizer.nextToken()
                    .toLowerCase()
                    .replaceAll("[^a-zA-ZÀ-ÿ]", "");

            if (!token.isEmpty()) {
                word.set(token);
                context.write(word, one);
            }
        }
    }
}
