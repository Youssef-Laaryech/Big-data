# 🐘 TP1 — Apache Hadoop avec Docker & WSL2

> **Institut National des Postes et Télécommunications (INPT)**  
> Filière : ICCN / INE2 — 2026-2027  
> Pr. Dounia ZAIDOUNI

---

## 📋 Description

Ce dépôt contient tout le travail réalisé dans le cadre du **TP1 Big Data** : manipulation d'Apache Hadoop via des containers Docker sous WSL2 Ubuntu (Windows), et exécution de programmes **MapReduce** en Java et Python.

---

## 🎯 Objectifs

| # | Objectif |
|---|----------|
| 1 | Installation de Docker sur WSL2 Ubuntu |
| 2 | Configuration d'un cluster Hadoop (1 Namenode + 1 Datanode) |
| 3 | Manipulation du HDFS (14 commandes de base) |
| 4 | Exécution du **WordCount** MapReduce en Java |
| 5 | Cluster multi-datanodes (1 Namenode + 2 Datanodes) |
| 6 | Implémentation **Ratings Count** MapReduce en Java |
| 7 | Implémentation **Ratings Count** MapReduce en Python (mrjob) |

---

## 🗂️ Structure du projet

```
.
├── src/
│   ├── wordcount/              # Code Java WordCount MapReduce
│   │   ├── WCount.java
│   │   ├── WCountMap.java
│   │   └── WCountReduce.java
│   └── ratingscount/           # Code Java RatingsCount MapReduce
│       ├── RatingsCountDriver.java
│       ├── RatingsCountMapper.java
│       └── RatingsCountReducer.java
├── python/
│   └── RatingsBreakdown.py     # MapReduce Python avec mrjob
├── scripts/
│   ├── setup_cluster.sh        # Script de démarrage du cluster
│   ├── hdfs_commands.sh        # Toutes les commandes HDFS de base
│   └── run_mapreduce.sh        # Script d'exécution MapReduce
├── docs/
│   └── TP1_Hadoop_WSL.pdf      # Guide complet PDF (LaTeX)
├── screenshots/                # Captures d'écran du TP
├── docker-compose.yml          # Cluster 1 Namenode + 1 Datanode
├── docker-compose-multiNodes.yml  # Cluster 1 Namenode + 2 Datanodes
└── README.md
```

---

## 🚀 Démarrage rapide

### Prérequis
- Windows 10/11 avec **WSL2** activé
- **Docker Desktop** installé et lancé
- WSL Integration activée pour Ubuntu dans Docker Desktop

### 1. Cloner le dépôt

```bash
git clone https://github.com/yousseflarynv-gif/tp1-hadoop-mapreduce.git
cd tp1-hadoop-mapreduce
```

### 2. Lancer le cluster Hadoop

```bash
# Cluster simple (1 Namenode + 1 Datanode)
docker-compose up -d

# Vérifier que les conteneurs tournent
docker ps
```

Accède à l'interface web du Namenode : **http://localhost:9870**

### 3. Entrer dans le Namenode

```bash
docker exec -it namenode /bin/bash
```

---

## 📂 HDFS — Commandes de base

```bash
# Lister la racine
hdfs dfs -ls /

# Créer un répertoire
hdfs dfs -mkdir /mon-dossier

# Uploader un fichier
hdfs dfs -put fichier.txt /

# Lire un fichier
hdfs dfs -cat /fichier.txt

# Télécharger un fichier
hdfs dfs -get /fichier.txt ./

# Supprimer un fichier
hdfs dfs -rm /fichier.txt

# Rapport du cluster
hdfs dfsadmin -report
```

---

## ☕ WordCount MapReduce — Java

```bash
# Copier les fichiers dans le conteneur
docker cp poeme.txt namenode:/
docker cp src/wordcount/ namenode:/codeWordCount/

# Dans le conteneur namenode
hdfs dfs -put poeme.txt /

cd codeWordCount/
javac -encoding UTF-8 -classpath $(hadoop classpath) WCount*.java
mkdir -p org/hadoop/wordcount/
mv *.class org/hadoop/wordcount/
jar -cvf wcount.jar . /codeWordCount/org/

hadoop jar wcount.jar org.hadoop.wordcount.WCount /poeme.txt /results
hadoop fs -cat /results/part-r-00000
```

---

## ⭐ Ratings Count MapReduce — Java

```bash
# Copier les fichiers
docker cp src/ratingscount/ namenode:/codeRatingsCount/
docker cp ml-100k/ namenode:/

# Dans le conteneur namenode
hdfs dfs -put ml-100k/ /

cd codeRatingsCount/
javac -encoding UTF-8 -classpath $(hadoop classpath) RatingsCount*.java
mkdir -p com/hadoop/ratingscount/
mv RatingsCount*.class com/hadoop/ratingscount/
jar -cvf ratingscount.jar . /codeRatingsCount/com/

hadoop jar ratingscount.jar \
  com.hadoop.ratingscount.RatingsCountDriver \
  /ml-100k/u.data /results3

hadoop fs -cat /results3/part-r-00000
```

**Résultats attendus :**
```
1    6110
2    11370
3    27145
4    34174
5    21201
```

---

## 🐍 Ratings Count MapReduce — Python (mrjob)

### Installation des dépendances

```bash
sudo apt update && sudo apt install -y python3-pip
sudo pip3 install mrjob==0.7.4 PyYAML==6.0.1
```

### Exécution locale

```bash
python3 python/RatingsBreakdown.py ml-100k/u.data
```

### Exécution distribuée (Hadoop Streaming)

```bash
zip -r modules.zip \
  /usr/local/lib/python3.10/dist-packages/mrjob \
  /usr/lib/python3.10/distutils

python3 RatingsBreakdown.py -r hadoop \
  --hadoop-streaming-jar /opt/hadoop-3.2.4/share/hadoop/tools/lib/hadoop-streaming-3.2.4.jar \
  --py-files ./modules.zip \
  hdfs:///ml-100k/u.data
```

---

## 🔧 Cluster multi-datanodes

```bash
# Nettoyer l'ancien cluster
docker-compose down
docker stop $(docker ps -a -q)
docker rm $(docker ps -a -q)
docker volume rm $(docker volume ls -q)

# Lancer avec 2 Datanodes
docker-compose -f docker-compose-multiNodes.yml up -d
docker ps
```

---

## 🛠️ Résolution de problèmes courants

### Port 9000 déjà utilisé

```powershell
# Dans PowerShell Windows — identifier le processus
netstat -ano | findstr :9000
# Tuer le processus (remplacer <PID> par le vrai PID)
Stop-Process -Id <PID> -Force
```

### Nettoyer complètement Docker

```bash
docker-compose down
docker stop $(docker ps -a -q)
docker rm $(docker ps -a -q)
docker volume rm $(docker volume ls -q)
```

### Vérifier le cluster

```bash
# Interface web Namenode
http://localhost:9870

# Depuis le terminal
hdfs dfsadmin -report
```

---

## 📚 Technologies utilisées

![Hadoop](https://img.shields.io/badge/Apache%20Hadoop-66CCFF?style=for-the-badge&logo=apachehadoop&logoColor=black)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Java](https://img.shields.io/badge/Java-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)

| Technologie | Version |
|-------------|---------|
| Apache Hadoop | 3.2.4 |
| Docker | Latest |
| Java | 8+ |
| Python | 3.10 |
| mrjob | 0.7.4 |
| WSL2 | Ubuntu |

---

## 👨‍💻 Auteur

**yousseflarynv-gif**  
📧 youssef.lary.nv@gmail.com  
🏫 INPT — Big Data 2026-2027

---

> *"The goal is to turn data into information, and information into insight."* — Carly Fiorina
