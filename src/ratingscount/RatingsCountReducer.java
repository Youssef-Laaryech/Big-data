package com.hadoop.ratingscount;

import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Reducer;

import java.io.IOException;

/**
 * RatingsCount Reducer
 * Input  : (rating, [1, 1, 1, ...])
 * Output : (rating, total_count)
 *
 * Résultats attendus sur ml-100k/u.data :
 *   1  ->  6110
 *   2  ->  11370
 *   3  ->  27145
 *   4  ->  34174
 *   5  ->  21201
 */
public class RatingsCountReducer extends Reducer<Text, IntWritable, Text, IntWritable> {

    private IntWritable result = new IntWritable();

    @Override
    public void reduce(Text key, Iterable<IntWritable> values, Context context)
            throws IOException, InterruptedException {

        int sum = 0;
        for (IntWritable val : values) {
            sum += val.get();
        }

        result.set(sum);
        context.write(key, result);
    }
}
