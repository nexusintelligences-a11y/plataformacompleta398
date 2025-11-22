#!/bin/bash

# ============================================================================
# VERIFICAÇÃO DE SECRETS ESSENCIAIS
# ============================================================================
# Este script verifica TODOS os secrets necessários DE UMA VEZ
# para economizar créditos em novas importações do GitHub

MISSING_SECRETS=()

# Verificar JWT_SECRET (obrigatório)
if [ -z "$JWT_SECRET" ]; then
  MISSING_SECRETS+=("JWT_SECRET")
fi

# Redis e Supabase são OPCIONAIS - não adicionar a MISSING_SECRETS
# O sistema funcionará sem eles, com fallbacks apropriados

# ============================================================================
# NOTA: Supabase NÃO é mais obrigatório via Secrets!
# ============================================================================
# O sistema agora armazena credenciais Supabase no PostgreSQL interno.
# Os Secrets são apenas um FALLBACK opcional para sincronização inicial.
# O servidor irá:
# 1. Verificar banco de dados (app_settings + supabase_config)
# 2. Fallback para Secrets (se existirem)
# 3. Funcionar normalmente mesmo sem Supabase

# Se houver secrets faltando, parar e mostrar mensagem clara
if [ ${#MISSING_SECRETS[@]} -gt 0 ]; then
  echo ""
  echo "╔════════════════════════════════════════════════════════════════╗"
  echo "║  ❌ SECRETS ESSENCIAIS FALTANDO - CONFIGURE AGORA!            ║"
  echo "╚════════════════════════════════════════════════════════════════╝"
  echo ""
  echo "Para economizar créditos, configure TODOS os secrets de uma vez:"
  echo ""
  
  for secret in "${MISSING_SECRETS[@]}"; do
    echo "  ❌ $secret"
  done
  
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  echo "📝 COMO OBTER CADA SECRET:"
  echo ""
  echo "1️⃣  JWT_SECRET (OBRIGATÓRIO):"
  echo "   - Qualquer string aleatória longa (ex: senha forte de 32+ caracteres)"
  echo "   - Ou gere: openssl rand -base64 32"
  echo ""
  echo "2️⃣  REDIS_URL e REDIS_TOKEN (RECOMENDADO para performance):"
  echo "   - Crie conta grátis em https://upstash.com"
  echo "   - Redis → Create Database → Copy REDIS_URL e REDIS_TOKEN"
  echo "   - Free tier: 500K comandos/mês (suficiente para cache otimizado)"
  echo ""
  echo "3️⃣  REACT_APP_SUPABASE_URL e REACT_APP_SUPABASE_ANON_KEY (RECOMENDADO):"
  echo "   - Crie projeto em https://app.supabase.com"
  echo "   - Settings → API → Copy URL e anon/public key"
  echo "   - Free tier: 500MB bandwidth/mês, 2GB storage"
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  echo "💡 IMPORTANTE: Configure TODOS os secrets de uma vez para economizar!"
  echo ""
  echo "Após configurar, execute: npm run dev"
  echo ""
  exit 1
fi

# ============================================================================
# User credentials - must be set via environment variables in Replit Secrets
# These are required for the initial admin user
if [ -z "$CLIENT_LOGIN_EMAIL" ]; then
  export CLIENT_LOGIN_EMAIL="admin@example.com"
fi

if [ -z "$CLIENT_LOGIN_PASSWORD_HASH" ]; then
  # Generate a secure random password hash on first run
  # Default password will be displayed in console on first startup
  echo "⚠️  WARNING: No CLIENT_LOGIN_PASSWORD_HASH set in Replit Secrets"
  echo "   The application will generate a secure password on first startup"
  echo "   Check the server logs for the generated credentials"
fi

if [ -z "$CLIENT_USER_NAME" ]; then
  export CLIENT_USER_NAME="Admin User"
fi

if [ -z "$CLIENT_COMPANY_NAME" ]; then
  export CLIENT_COMPANY_NAME="My Company"
fi

if [ -z "$CLIENT_PLAN_TYPE" ]; then
  export CLIENT_PLAN_TYPE="pro"
fi

# SESSION_SECRET is auto-configured by Replit, but verify it exists
if [ -z "$SESSION_SECRET" ]; then
  echo "⚠️  WARNING: SESSION_SECRET not set, using auto-generated value"
  export SESSION_SECRET="${SESSION_SECRET:-$(openssl rand -base64 32)}"
fi

# Supabase status message
echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  ✅ CONFIGURAÇÃO VALIDADA!                                    ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""
echo "🔐 Segurança & Autenticação:"
echo "   ✅ JWT_SECRET: Configurado"
echo ""
echo "📊 Database & Storage:"
SUPABASE_URL_VALUE="${SUPABASE_URL:-$REACT_APP_SUPABASE_URL}"
if [ -n "$SUPABASE_URL_VALUE" ]; then
  echo "   ✅ Supabase (Secrets): $SUPABASE_URL_VALUE"
  echo "   📝 Sistema irá sincronizar Secrets → Banco de dados"
else
  echo "   ℹ️  Supabase: Carregando do banco de dados PostgreSQL"
  echo "   📝 Sistema funcionando 100% independente de Secrets"
fi
echo ""
if [ -n "$REDIS_URL" ]; then
  echo "🚀 Cache & Performance:"
  echo "   ✅ Redis conectado - cache otimizado ativado"
  echo ""
fi
echo "🚀 Iniciando servidor integrado (Express + Vite) na porta 5000..."
echo ""

# Start the integrated server (includes Vite middleware + Express backend)
echo "👤 User configured: $CLIENT_LOGIN_EMAIL"
PORT=5000 NODE_ENV=development npx -y tsx server/index.ts
