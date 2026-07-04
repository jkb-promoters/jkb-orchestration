#!/bin/bash

# JKB Promoters – Microservices Startup Script
# Starts: promoter-service (8081) + property-service (8082) + frontend (5173)
# Usage: ./run_server.sh

set -e

if [ -z "$JAVA_HOME" ]; then
  if command -v /usr/libexec/java_home &>/dev/null; then
    export JAVA_HOME=$(/usr/libexec/java_home 2>/dev/null)
  fi
fi

export MAVEN_OPTS="--add-opens java.base/java.lang=ALL-UNNAMED --add-opens java.base/java.util=ALL-UNNAMED"

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROMOTER_DIR="$ROOT_DIR/promoter-service"
PROPERTY_DIR="$ROOT_DIR/property-service"
FRONTEND_DIR="$ROOT_DIR/frontend"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; CYAN='\033[0;36m'; NC='\033[0m'

echo ""; echo -e "${CYAN}🏛️  JKB Promoters – Microservices Platform${NC}"; echo -e "${CYAN}===========================================${NC}"; echo ""

echo -e "${YELLOW}Checking prerequisites...${NC}"
command -v java &>/dev/null || { echo -e "${RED}✗ Java not found${NC}"; exit 1; }
command -v mvn  &>/dev/null || { echo -e "${RED}✗ Maven not found${NC}"; exit 1; }
command -v node &>/dev/null || { echo -e "${RED}✗ Node.js not found${NC}"; exit 1; }
echo -e "${GREEN}✓ All prerequisites met${NC}"; echo ""

if [ ! -d "$FRONTEND_DIR/node_modules" ]; then
  echo -e "${YELLOW}Installing frontend dependencies...${NC}"
  cd "$FRONTEND_DIR" && npm install
  echo -e "${GREEN}✓ Done${NC}"
fi

echo -e "${YELLOW}Building microservices...${NC}"

cd "$PROMOTER_DIR"
mvn package -DskipTests -q -Dmaven.compiler.release=21 -Dmaven.compiler.source=21 -Dmaven.compiler.target=21
echo -e "${GREEN}✓ promoter-service built${NC}"

cd "$PROPERTY_DIR"
mvn package -DskipTests -q -Dmaven.compiler.release=21 -Dmaven.compiler.source=21 -Dmaven.compiler.target=21
echo -e "${GREEN}✓ property-service built${NC}"

echo ""; echo -e "${YELLOW}Starting services...${NC}"; echo ""

echo -e "${CYAN}► Starting promoter-service on http://localhost:8081${NC}"
cd "$PROMOTER_DIR"
java -jar target/promoter-service-1.0.0.jar 2>&1 &
PROMOTER_PID=$!

echo -n "  Waiting for promoter-service"
for i in {1..30}; do
  if curl -s http://localhost:8081/api/promoters &>/dev/null; then echo ""; echo -e "${GREEN}✓ promoter-service ready!${NC}"; break; fi
  echo -n "."; sleep 2
done
echo ""

echo -e "${CYAN}► Starting property-service on http://localhost:8082${NC}"
cd "$PROPERTY_DIR"
java -jar target/property-service-1.0.0.jar 2>&1 &
PROPERTY_PID=$!

echo -n "  Waiting for property-service"
for i in {1..30}; do
  if curl -s http://localhost:8082/api/properties &>/dev/null; then echo ""; echo -e "${GREEN}✓ property-service ready!${NC}"; break; fi
  echo -n "."; sleep 2
done
echo ""

echo -e "${CYAN}► Starting React frontend on http://localhost:5173${NC}"
cd "$FRONTEND_DIR"
npm run dev &
FRONTEND_PID=$!

sleep 2
echo ""
echo -e "${GREEN}════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ✅ JKB Promoters Microservices are running!${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  🌐 Frontend         : ${CYAN}http://localhost:5173${NC}"
echo -e "  👤 Promoter Service : ${CYAN}http://localhost:8081/api/promoters${NC}"
echo -e "  🏠 Property Service : ${CYAN}http://localhost:8082/api/properties${NC}"
echo -e "  🗄️  Promoter H2 DB   : ${CYAN}http://localhost:8081/h2-console${NC}"
echo -e "  🗄️  Property H2 DB   : ${CYAN}http://localhost:8082/h2-console${NC}"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop all services.${NC}"; echo ""

trap "echo ''; echo -e '${YELLOW}Shutting down...${NC}'; kill $PROMOTER_PID $PROPERTY_PID $FRONTEND_PID 2>/dev/null; echo -e '${GREEN}✓ All stopped.${NC}'; exit 0" SIGINT SIGTERM
wait
