#!/bin/bash

echo "╔════════════════════════════════════════════════════════════╗"
echo "║  📊 ANÁLISE RÁPIDA DE TAMANHO DO PROJETO                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🔍 Analisando diretórios principais...${NC}"
echo ""

# Função para exibir tamanho com cores
show_size() {
  local dir=$1
  local name=$2
  
  if [ -d "$dir" ]; then
    SIZE=$(du -sh "$dir" 2>/dev/null | cut -f1)
    SIZE_MB=$(du -sm "$dir" 2>/dev/null | cut -f1)
    
    if [ $SIZE_MB -gt 100 ]; then
      echo -e "   ${RED}❌ $name: $SIZE${NC} ${YELLOW}(REMOVER antes de exportar!)${NC}"
    elif [ $SIZE_MB -gt 10 ]; then
      echo -e "   ${YELLOW}⚠️  $name: $SIZE${NC} (Considere remover)"
    else
      echo -e "   ${GREEN}✅ $name: $SIZE${NC}"
    fi
  else
    echo -e "   ${BLUE}ℹ️  $name: não existe${NC}"
  fi
}

# Verificar diretórios principais
show_size "node_modules" "node_modules/"
show_size "dist" "dist/"
show_size ".cache" ".cache/"
show_size "logs" "logs/"
show_size ".archived_docs" ".archived_docs/"
show_size "src" "src/"
show_size "server" "server/"
show_size "shared" "shared/"

echo ""
echo -e "${BLUE}🔍 Procurando arquivos grandes...${NC}"
echo ""

# Vite timestamps
VITE_COUNT=$(find . -name "vite.config.ts.timestamp-*" 2>/dev/null | wc -l)
if [ $VITE_COUNT -gt 0 ]; then
  VITE_SIZE=$(find . -name "vite.config.ts.timestamp-*" -exec du -ch {} + 2>/dev/null | grep total | cut -f1)
  echo -e "   ${RED}❌ Vite timestamps: $VITE_COUNT arquivos ($VITE_SIZE)${NC} ${YELLOW}(REMOVER!)${NC}"
else
  echo -e "   ${GREEN}✅ Vite timestamps: nenhum encontrado${NC}"
fi

# package-lock.json
if [ -f "package-lock.json" ]; then
  LOCK_SIZE=$(du -sh package-lock.json 2>/dev/null | cut -f1)
  echo -e "   ${YELLOW}⚠️  package-lock.json: $LOCK_SIZE${NC} (Opcional remover)"
else
  echo -e "   ${BLUE}ℹ️  package-lock.json: não existe${NC}"
fi

echo ""
echo -e "${BLUE}📊 Tamanho total do projeto:${NC}"

# Tamanho total (com timeout para evitar travamento)
TOTAL=$(timeout 10s du -sh . 2>/dev/null | cut -f1)
if [ $? -eq 0 ]; then
  echo -e "   ${YELLOW}$TOTAL${NC}"
  
  # Avaliar tamanho
  TOTAL_MB=$(timeout 5s du -sm . 2>/dev/null | cut -f1)
  if [ $? -eq 0 ]; then
    if [ $TOTAL_MB -gt 100 ]; then
      echo ""
      echo -e "${RED}⚠️  ATENÇÃO: Projeto muito grande!${NC}"
      echo -e "   ${YELLOW}Execute: bash cleanup-before-export.sh${NC}"
      echo -e "   ${GREEN}Meta: ~50MB para economizar 95% de créditos${NC}"
    else
      echo -e "${GREEN}✅ Tamanho otimizado!${NC}"
    fi
  fi
else
  echo -e "   ${YELLOW}⏱️  Cálculo expirou (projeto pode ser muito grande)${NC}"
fi

echo ""
echo "📝 Próximos passos:"
echo -e "   ${CYAN}• Para limpar: ${YELLOW}bash cleanup-before-export.sh${NC}"
echo -e "   ${CYAN}• Para verificar .gitignore: ${YELLOW}cat .gitignore${NC}"
echo ""
