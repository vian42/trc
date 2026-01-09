#!/bin/bash
# =======================================================
#  TCR Script universel pour Maven & Gradle
#  Usage: tcr [red|green] [commit message optionnel]
# =======================================================

MODE=$1
COMMIT_MSG=$2

# Vérification du premier paramètre
if [ -z "$MODE" ]; then
  echo "❌ Usage: tcr [red|green] [commit message optionnel]"
  exit 1
fi

if [ "$MODE" != "red" ] && [ "$MODE" != "green" ]; then
  echo "❌ Premier paramètre invalide : doit être 'red' ou 'green'"
  exit 1
fi

# Détection du type de build
if [ -f "pom.xml" ]; then
  BUILD_TOOL="maven"
elif [ -f "build.gradle" ] || [ -f "build.gradle.kts" ]; then
  BUILD_TOOL="gradle"
else
  echo "❌ Aucun fichier de build détecté (ni pom.xml ni build.gradle)"
  exit 1
fi

# Exécution des tests selon l'outil
if [ "$BUILD_TOOL" = "maven" ]; then
  mvn -q test
  RESULT=$?
else
  ./gradlew -q test
  RESULT=$?
fi

# Construction du message de commit
if [ -z "$COMMIT_MSG" ]; then
  COMMIT_MSG="TCR: $MODE"
else
  COMMIT_MSG="TCR: $MODE - $COMMIT_MSG"
fi

# Logique TCR
if [ "$MODE" = "red" ]; then
  if [ $RESULT -ne 0 ]; then
    git add -A && git commit -m "$COMMIT_MSG"
    echo "✅ Tests rouges -> commit effectué"
  else
    git reset --hard && git clean -fd
    echo "❌ Tests verts -> reset"
  fi
else # MODE = green
  if [ $RESULT -eq 0 ]; then
    git add -A && git commit -m "$COMMIT_MSG"
    echo "✅ Tests verts -> commit effectué"
  else
    git reset --hard && git clean -fd
    echo "❌ Tests rouges -> reset"
  fi
fi
