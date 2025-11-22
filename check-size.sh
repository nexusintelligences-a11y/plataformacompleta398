#!/bin/bash

echo "╔════════════════════════════════════════════════════════════╗"
echo "║  📊 ANÁLISE DE TAMANHO DO PROJETO                         ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Tamanho total
echo -e "${BLUE}📦 Tamanho total do projeto:${NC}"
TOTAL_SIZE=$(du -sh . 2>/dev/null | cut -f1)
echo -e "   ${YELLOW}$TOTAL_SIZE${NC}"
echo ""

# Top 10 maiores diretórios
echo -e "${BLUE}📁 Top 10 maiores diretórios:${NC}"
du -sh */ 2>/dev/null | sort -hr | head -10 | while read size dir; do
  # Colorir baseado no tamanho
  if [[ $size == *G* ]] || [[ $size =~ ^[5-9][0-9][0-9]M ]] || [[ $size =~ ^[1-9][0-9][0-9][0-9]M ]]; then
    echo -e "   ${RED}$size${NC}\t$dir"
  elif [[ $size =~ ^[1-9][0-9]M ]] || [[ $size =~ ^[1-4][0-9][0-9]M ]]; then
    echo -e "   ${YELLOW}$size${NC}\t$dir"
  else
    echo -e "   ${GREEN}$size${NC}\t$dir"
  fi
done
echo ""

# Verificar node_modules
echo -e "${BLUE}📦 node_modules:${NC}"
if [ -d "node_modules" ]; then
  SIZE=$(du -sh node_modules 2>/dev/null | cut -f1)
  echo -e "   ${RED}✗ Existe ($SIZE)${NC}"
  echo -e "   ${YELLOW}⚠️  Remova antes de exportar: rm -rf node_modules${NC}"
else
  echo -e "   ${GREEN}✓ Não existe (ótimo!)${NC}"
fi
echo ""

# Verificar dist
echo -e "${BLUE}🏗️ dist (build):${NC}"
if [ -d "dist" ]; then
  SIZE=$(du -sh dist 2>/dev/null | cut -f1)
  echo -e "   ${YELLOW}✗ Existe ($SIZE)${NC}"
  echo -e "   ${CYAN}   Pode remover: rm -rf dist${NC}"
else
  echo -e "   ${GREEN}✓ Não existe${NC}"
fi
echo ""

# Verificar .cache
echo -e "${BLUE}💾 .cache:${NC}"
if [ -d ".cache" ]; then
  SIZE=$(du -sh .cache 2>/dev/null | cut -f1)
  echo -e "   ${YELLOW}✗ Existe ($SIZE)${NC}"
  echo -e "   ${CYAN}   Pode remover: rm -rf .cache${NC}"
else
  echo -e "   ${GREEN}✓ Não existe${NC}"
fi
echo ""

# Verificar Vite timestamps
echo -e "${BLUE}⏱️ Vite timestamps:${NC}"
COUNT=$(find . -name "vite.config.ts.timestamp-*" 2>/dev/null | wc -l)
if [ $COUNT -gt 0 ]; then
  echo -e "   ${YELLOW}✗ $COUNT arquivos encontrados${NC}"
  echo -e "   ${CYAN}   Remova: find . -name 'vite.config.ts.timestamp-*' -delete${NC}"
else
  echo -e "   ${GREEN}✓ Nenhum encontrado${NC}"
fi
echo ""

# Verificar .gitignore
echo -e "${BLUE}📝 .gitignore:${NC}"
if [ -f ".gitignore" ]; then
  echo -e "   ${GREEN}✓ Existe${NC}"
  
  # Verificar entradas importantes
  MISSING=""
  if ! grep -q "node_modules" .gitignore; then
    MISSING="${MISSING}\n      - node_modules"
  fi
  if ! grep -q "dist" .gitignore; then
    MISSING="${MISSING}\n      - dist"
  fi
  if ! grep -q ".cache" .gitignore; then
    MISSING="${MISSING}\n      - .cache"
  fi
  
  if [ -n "$MISSING" ]; then
    echo -e "   ${YELLOW}⚠️  Entradas faltando no .gitignore:${MISSING}${NC}"
  else
    echo -e "   ${GREEN}✓ Todas as entradas importantes presentes${NC}"
  fi
else
  echo -e "   ${RED}✗ Não existe!${NC}"
  echo -e "   ${RED}   Crie um .gitignore antes de exportar${NC}"
fi
echo ""

# Recomendação
echo "╔════════════════════════════════════════════════════════════╗"
echo "║  💡 RECOMENDAÇÃO                                          ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Calcular se está otimizado
OPTIMIZED=true
if [ -d "node_modules" ]; then
  OPTIMIZED=false
fi

if [ "$OPTIMIZED" = true ]; then
  echo -e "${GREEN}✨ Projeto otimizado para export!${NC}"
  echo -e "   Tamanho: $TOTAL_SIZE"
  echo -e "   ${GREEN}✓ Pronto para exportar${NC}"
else
  echo -e "${YELLOW}⚠️  Projeto NÃO otimizado para export${NC}"
  echo -e "   Tamanho atual: ${RED}$TOTAL_SIZE${NC}"
  echo -e "   ${YELLOW}Execute: ${NC}${CYAN}bash cleanup-before-export.sh${NC}"
fi
echo ""

# Links úteis
echo -e "${CYAN}📚 Documentação:${NC}"
echo -e "   • EXPORT_ZERO_CREDITOS.md - Guia completo"
echo -e "   • RESUMO_EXPORT_SIMPLES.md - Guia ultra simples"
echo -e "   • cleanup-before-export.sh - Script de limpeza"
echo ""
