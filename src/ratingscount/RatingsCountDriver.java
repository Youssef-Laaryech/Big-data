package com.hadoop.ratingscount;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.Path;
import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;

/**
 * RatingsCount Driver — Compte le nombre d'occurrences de chaque note (1-5)
 * dans le dataset MovieLens ml-100k.
 *
 * Usage : hadoop jar ratingscount.jar
 *         com.hadoop.ratingscount.RatingsCountDriver <input> <output>
 *
 * Format d'entrée (u.data) :
 *   userID \t movieID \t rating \t timestamp
 */
public class RatingsCountDriver {

    public static void main(String[] args) throws Exception {

        if (args.length != 2) {
            System.err.println("Usage: RatingsCountDriver <input path> <output path>");
            System.exit(-1);
        }

        Configuration conf = new Configuration();
        Job job = Job.getInstance(conf, "Ratings Count");

        job.setJarByClass(RatingsCountDriver.class);
        job.setMapperClass(RatingsCountMapper.class);
        job.setReducerClass(RatingsCountReducer.class);

        job.setOutputKeyClass(Text.class);
        job.setOutputValueClass(IntWritable.class);

        FileInputFormat.addInputPath(job, new Path(args[0]));
        FileOutputFormat.setOutputPath(job, new Path(args[1]));

        System.exit(job.waitForCompletion(true) ? 0 : 1);
    }
}
