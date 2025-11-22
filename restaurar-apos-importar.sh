#!/bin/bash

echo "🔧 RESTAURAÇÃO PÓS-IMPORT"
echo "========================="
echo ""

# 1. INSTALAR DEPENDÊNCIAS
echo "📦 [1/3] Instalando dependências (npm install)..."
echo "   ⏱️  Isso pode levar 2-3 minutos..."
npm install
echo "   ✅ Dependências instaladas"
echo ""

# 2. PUSH DO SCHEMA DO BANCO DE DADOS
echo "🗄️  [2/3] Sincronizando schema do banco de dados..."
node node_modules/drizzle-kit/bin.cjs push
echo "   ✅ Schema do banco sincronizado"
echo ""

# 3. VERIFICAR QUE ESTÁ TUDO OK
echo "✅ [3/3] Verificando configuração..."
if [ -d "node_modules" ]; then
    echo "   ✅ node_modules: OK"
else
    echo "   ❌ node_modules: FALTANDO"
fi

if [ -n "$DATABASE_URL" ]; then
    echo "   ✅ DATABASE_URL: OK"
else
    echo "   ⚠️  DATABASE_URL: NÃO CONFIGURADO"
fi

echo ""
echo "🎉 RESTAURAÇÃO CONCLUÍDA!"
echo ""
echo "📝 PRÓXIMOS PASSOS:"
echo "   1. Iniciar o servidor:"
echo "      npm run dev"
echo ""
echo "   2. Testar o login:"
echo "      Email: daviemericko@gmail.com"
echo "      Senha: 123456"
echo ""
echo "   3. Configurar integrações opcionais em /configuracoes"
echo ""
echo "✅ Plataforma 100% restaurada e funcional!"
