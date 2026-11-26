#!/bin/bash
# =============================================================================
# setup_cluster.sh — Démarrage et configuration du cluster Hadoop
# =============================================================================
# Usage :
#   ./scripts/setup_cluster.sh           -> cluster simple (1 NN + 1 DN)
#   ./scripts/setup_cluster.sh multi     -> cluster multi (1 NN + 2 DN)
#   ./scripts/setup_cluster.sh clean     -> nettoyage complet
# =============================================================================

set -e

HADOOP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE_FILE="$HADOOP_DIR/docker-compose.yml"
COMPOSE_MULTI="$HADOOP_DIR/docker-compose-multiNodes.yml"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

log()   { echo -e "${BLUE}[INFO]${NC}  $1"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# -----------------------------------------------------------------------------
clean_all() {
    log "Nettoyage complet du cluster..."
    docker-compose -f "$COMPOSE_FILE" down 2>/dev/null || true
    docker stop $(docker ps -a -q) 2>/dev/null || true
    docker rm $(docker ps -a -q) 2>/dev/null || true
    docker volume rm $(docker volume ls -q) 2>/dev/null || true
    ok "Nettoyage terminé."
}

# -----------------------------------------------------------------------------
start_simple() {
    log "Démarrage du cluster simple (1 Namenode + 1 Datanode)..."
    cd "$HADOOP_DIR"
    docker-compose -f "$COMPOSE_FILE" up -d
    sleep 5
    docker ps
    ok "Cluster démarré ! Interface web : http://localhost:9870"
}

# -----------------------------------------------------------------------------
start_multi() {
    log "Démarrage du cluster multi-datanodes (1 Namenode + 2 Datanodes)..."
    cd "$HADOOP_DIR"
    docker-compose -f "$COMPOSE_MULTI" up -d
    sleep 5
    docker ps
    ok "Cluster multi-datanodes démarré ! Interface web : http://localhost:9870"
}

# -----------------------------------------------------------------------------
# Main
case "${1:-simple}" in
    clean)
        clean_all
        ;;
    multi)
        clean_all
        start_multi
        ;;
    simple|*)
        clean_all
        start_simple
        ;;
esac
