#!/bin/bash
# =============================================================================
# hdfs_commands.sh — Démonstration des 14 commandes HDFS de base
# A exécuter DANS le conteneur namenode :
#   docker exec -it namenode /bin/bash
#   bash /hdfs_commands.sh
# =============================================================================

echo "============================================="
echo "   Démonstration des commandes HDFS de base  "
echo "============================================="

# 1. Lister la racine HDFS
echo -e "\n--- 1. Lister / ---"
hdfs dfs -ls /

# 2. Créer un répertoire
echo -e "\n--- 2. Créer /ml-100k ---"
hdfs dfs -mkdir -p /ml-100k
hdfs dfs -ls /

# 3. Copier un fichier local -> HDFS (-put)
echo -e "\n--- 3. Uploader poeme.txt avec -put ---"
[ -f /poeme.txt ] && hdfs dfs -put /poeme.txt / || echo "poeme.txt non trouvé, skip."
hdfs dfs -ls /

# 4. Copier un fichier local -> HDFS (-copyFromLocal)
echo -e "\n--- 4. Copier u.data avec -copyFromLocal ---"
[ -f /ml-100k/u.data ] && hdfs dfs -copyFromLocal /ml-100k/u.data /ml-100k/u.data \
  || echo "ml-100k/u.data non trouvé, skip."
hdfs dfs -ls /ml-100k/

# 5. Afficher le contenu (-cat)
echo -e "\n--- 5. Afficher les 20 premières lignes de u.data ---"
hdfs dfs -cat /ml-100k/u.data 2>/dev/null | head -n 20 || echo "Fichier non disponible."

# 6. Dernières lignes (-tail)
echo -e "\n--- 6. Dernières lignes de u.data (-tail) ---"
hdfs dfs -tail /ml-100k/u.data 2>/dev/null || echo "Fichier non disponible."

# 7. Renommer (-mv)
echo -e "\n--- 7. Renommer poeme.txt -> test.txt ---"
hdfs dfs -mv /poeme.txt /test.txt 2>/dev/null || echo "Fichier non disponible."
hdfs dfs -ls /

# 8. Télécharger vers le local (-get)
echo -e "\n--- 8. Télécharger test.txt en local ---"
hdfs dfs -get /test.txt / 2>/dev/null || echo "Fichier non disponible."

# 9. Supprimer un fichier (-rm)
echo -e "\n--- 9. Supprimer test.txt ---"
hdfs dfs -rm /test.txt 2>/dev/null || echo "Fichier non disponible."
hdfs dfs -ls /

# 10. Vérifier les permissions
echo -e "\n--- 10. Permissions de /ml-100k/ ---"
hdfs dfs -ls /ml-100k/

# 11. Changer les permissions (-chmod)
echo -e "\n--- 11. chmod 777 puis 755 sur u.data ---"
hdfs dfs -chmod 777 /ml-100k/u.data 2>/dev/null
hdfs dfs -chmod 755 /ml-100k/u.data 2>/dev/null
hdfs dfs -ls /ml-100k/

# 12. Taille des fichiers (-du)
echo -e "\n--- 12. Taille des fichiers dans /ml-100k/ ---"
hdfs dfs -du -h /ml-100k/

# 13. Supprimer un répertoire (-rm -r)
echo -e "\n--- 13. Supprimer /ml-100k (non vide) ---"
hdfs dfs -rm -r /ml-100k
hdfs dfs -ls /

# 14. Rapport disque
echo -e "\n--- 14. Rapport du cluster HDFS ---"
hdfs dfsadmin -report

echo -e "\n============================================="
echo "   Toutes les commandes HDFS exécutées !     "
echo "============================================="
