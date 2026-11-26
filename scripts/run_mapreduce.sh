#!/bin/bash
# =============================================================================
# run_mapreduce.sh — Compilation et exécution des jobs MapReduce
# A exécuter DANS le conteneur namenode
# =============================================================================
# Usage :
#   bash run_mapreduce.sh wordcount    -> lance WordCount
#   bash run_mapreduce.sh ratings      -> lance RatingsCount Java
#   bash run_mapreduce.sh python       -> lance RatingsCount Python
# =============================================================================

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()  { echo -e "${GREEN}[OK]${NC}   $1"; }

# =============================================================================
run_wordcount() {
    log "=== WordCount MapReduce ==="

    # Préparer l'entrée HDFS
    hdfs dfs -test -e /poeme.txt || hdfs dfs -put /poeme.txt /
    hdfs dfs -ls /

    cd /codeWordCount/

    log "Compilation..."
    javac -encoding UTF-8 -classpath "$(hadoop classpath)" WCount*.java

    log "Organisation des .class..."
    mkdir -p org/hadoop/wordcount/
    mv *.class org/hadoop/wordcount/

    log "Génération du JAR..."
    jar -cvf wcount.jar . /codeWordCount/org/

    log "Soumission du job..."
    hdfs dfs -rm -r /results 2>/dev/null || true
    hadoop jar wcount.jar org.hadoop.wordcount.WCount /poeme.txt /results

    ok "Résultats WordCount :"
    hadoop fs -cat /results/part-r-00000
}

# =============================================================================
run_ratingscount_java() {
    log "=== RatingsCount MapReduce (Java) ==="

    # Préparer ml-100k dans HDFS
    hdfs dfs -test -d /ml-100k || hdfs dfs -put /ml-100k /
    hdfs dfs -ls /ml-100k/

    cd /codeRatingsCount/

    log "Compilation..."
    javac -encoding UTF-8 -classpath "$(hadoop classpath)" RatingsCount*.java

    log "Organisation des .class..."
    mkdir -p com/hadoop/ratingscount/
    mv RatingsCount*.class com/hadoop/ratingscount/

    log "Génération du JAR..."
    jar -cvf ratingscount.jar . /codeRatingsCount/com/

    log "Soumission du job..."
    hdfs dfs -rm -r /results3 2>/dev/null || true
    hadoop jar ratingscount.jar \
        com.hadoop.ratingscount.RatingsCountDriver \
        /ml-100k/u.data /results3

    ok "Résultats RatingsCount Java :"
    hadoop fs -cat /results3/part-r-00000
}

# =============================================================================
run_ratingscount_python() {
    log "=== RatingsCount MapReduce (Python - mrjob) ==="

    # Vérifier mrjob
    python3 -c "import mrjob" 2>/dev/null || {
        log "Installation de mrjob..."
        sudo pip3 install mrjob==0.7.4 PyYAML==6.0.1
    }

    # Exécution locale
    log "Exécution locale..."
    python3 /RatingsBreakdown.py /ml-100k/u.data

    # Exécution distribuée
    log "Création de modules.zip pour le mode distribué..."
    zip -r /modules.zip \
        /usr/local/lib/python3.10/dist-packages/mrjob \
        /usr/lib/python3.10/distutils 2>/dev/null || true

    # Préparer HDFS
    hdfs dfs -test -d /ml-100k || hdfs dfs -put /ml-100k /

    # Ajouter resource-types.xml si manquant
    CONF_FILE="/opt/hadoop-3.2.4/etc/hadoop/resource-types.xml"
    if [ ! -f "$CONF_FILE" ]; then
        log "Création de resource-types.xml..."
        cat > "$CONF_FILE" << 'EOF'
<resource-types>
  <resource-type>
    <name>memory-mb</name>
    <units>Mi</units>
  </resource-type>
  <resource-type>
    <name>vcores</name>
    <units></units>
  </resource-type>
</resource-types>
EOF
    fi

    log "Exécution distribuée via Hadoop Streaming..."
    cd /
    python3 ./RatingsBreakdown.py -r hadoop \
        --hadoop-streaming-jar \
        /opt/hadoop-3.2.4/share/hadoop/tools/lib/hadoop-streaming-3.2.4.jar \
        --py-files ./modules.zip \
        hdfs:///ml-100k/u.data

    ok "RatingsCount Python terminé !"
}

# =============================================================================
# Main
case "${1:-wordcount}" in
    wordcount)   run_wordcount ;;
    ratings)     run_ratingscount_java ;;
    python)      run_ratingscount_python ;;
    *)
        echo "Usage: $0 {wordcount|ratings|python}"
        exit 1
        ;;
esac
