#!/bin/bash

echo "🧹 LIMPEZA PRÉ-EXPORT - Economize 95% dos Créditos!"
echo "=================================================="
echo ""

# Verificar tamanho inicial
TAMANHO_INICIAL=$(du -sh . 2>/dev/null | cut -f1)
echo "📊 Tamanho inicial: $TAMANHO_INICIAL"
echo ""

# 1. REMOVER NODE_MODULES (746MB)
echo "🗑️  [1/7] Removendo node_modules (746MB)..."
rm -rf node_modules
echo "   ✅ node_modules removido"

# 2. REMOVER BACKUPS DO GIT (46MB)
echo "🗑️  [2/7] Removendo backups antigos do .git (46MB)..."
rm -rf .git.backup* .git.backup.* 2>/dev/null
echo "   ✅ Backups .git removidos"

# 3. REMOVER CACHE E BUILD (80KB + dist)
echo "🗑️  [3/7] Removendo cache e build..."
rm -rf .cache dist .vite .tmp *.tsbuildinfo vite.config.ts.timestamp-* 2>/dev/null
echo "   ✅ Cache e build removidos"

# 4. REMOVER DOCUMENTAÇÃO DUPLICADA EM ATTACHED_ASSETS (17.6MB)
echo "🗑️  [4/7] Removendo documentação duplicada em attached_assets..."
rm -f attached_assets/*CORRECAO_*.md 2>/dev/null
rm -f attached_assets/*ARCHITECTURE_*.md 2>/dev/null
rm -f attached_assets/*DOCS_DATABASE_*.md 2>/dev/null
rm -f whatsapp/attached_assets_form/*CORRECAO_*.md 2>/dev/null
echo "   ✅ Duplicatas em attached_assets removidas"

# 5. REMOVER DOCUMENTAÇÃO DUPLICADA NA RAIZ (exceto essenciais)
echo "🗑️  [5/7] Removendo documentação duplicada na raiz..."
# Remover arquivos duplicados específicos (NÃO o GUIA_EXPORT_OTIMIZADO.md!)
rm -f ANALISE_*.md PLANO_*.md RESUMO_*.md TESTE_*.md 2>/dev/null
rm -f CORRECAO_*.md MIGRACAO_*.md SUPABASE_*.md 2>/dev/null
rm -f FORMS_*.md FUNCIONALIDADES_*.md CONFIGURACAO_*.md 2>/dev/null
rm -f SISTEMA_*.md TROUBLESHOOTING_*.md 2>/dev/null
rm -f QUICK_*.md EXPORT_*.md CREDITS_*.md 2>/dev/null
rm -f WHATSAPP_*.md 2>/dev/null
# Remover GUIAs duplicados, mas MANTER o GUIA_EXPORT_OTIMIZADO.md
find . -maxdepth 1 -name "GUIA_*.md" ! -name "GUIA_EXPORT_OTIMIZADO.md" -delete 2>/dev/null
echo "   ✅ Documentação duplicada removida (essenciais preservados)"

# 6. REMOVER LOGS
echo "🗑️  [6/7] Removendo logs..."
rm -f *.log *.log.* 2>/dev/null
rm -rf /tmp/logs/* 2>/dev/null
echo "   ✅ Logs removidos"

# 7. REMOVER ARQUIVOS TEMPORÁRIOS
echo "🗑️  [7/7] Removendo arquivos temporários..."
rm -f usuario_*.json 2>/dev/null
rm -f *~ .DS_Store Thumbs.db 2>/dev/null
echo "   ✅ Arquivos temporários removidos"

echo ""
echo "✅ LIMPEZA CONCLUÍDA!"
echo ""

# Verificar tamanho final
TAMANHO_FINAL=$(du -sh . 2>/dev/null | cut -f1)
echo "📊 Tamanho final: $TAMANHO_FINAL"
echo ""
echo "🎉 Projeto otimizado para export!"
echo ""
echo "📝 PRÓXIMOS PASSOS:"
echo "   1. Fazer commit das alterações:"
echo "      git add ."
echo "      git commit -m 'Otimizado para export'"
echo ""
echo "   2. Exportar para GitHub (push)"
echo ""
echo "   3. Importar no novo Replit usando 'Skip' (NÃO Agent!)"
echo ""
echo "   4. Após importar, executar:"
echo "      bash restaurar-apos-importar.sh"
echo ""
echo "💰 ECONOMIA: ~95% de créditos!"
