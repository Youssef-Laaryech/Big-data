#!/usr/bin/env python3
"""
RatingsBreakdown — MapReduce en Python avec mrjob.

Compte le nombre d'occurrences de chaque note (1 à 5 étoiles)
dans le dataset MovieLens ml-100k (fichier u.data).

Format d'entrée (u.data) :
    userID \t movieID \t rating \t timestamp

Exécution locale :
    python3 RatingsBreakdown.py ml-100k/u.data

Exécution distribuée (Hadoop Streaming) :
    python3 RatingsBreakdown.py -r hadoop \
      --hadoop-streaming-jar <chemin_hadoop-streaming.jar> \
      --py-files ./modules.zip \
      hdfs:///ml-100k/u.data
"""

from mrjob.job import MRJob
from mrjob.step import MRStep


class RatingsBreakdown(MRJob):

    def steps(self):
        """Définit les étapes du job MapReduce."""
        return [
            MRStep(mapper=self.mapper_get_ratings,
                   reducer=self.reducer_count_ratings)
        ]

    def mapper_get_ratings(self, _, line):
        """
        Mapper : chaque ligne -> (rating, 1)

        Les colonnes de u.data sont séparées par des tabulations :
        userID, movieID, rating, timestamp.
        On émet le rating (3ème colonne, index 2) comme clé.
        """
        (userID, movieID, rating, timestamp) = line.split('\t')
        yield rating, 1

    def reducer_count_ratings(self, key, values):
        """
        Reducer : somme les 1 pour chaque rating.

        Input  : (rating, [1, 1, 1, ...])
        Output : (rating, total)
        """
        yield key, sum(values)


if __name__ == '__main__':
    RatingsBreakdown.run()
