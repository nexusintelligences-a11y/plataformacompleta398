# 📘 Playbook Técnico - ExecutiveAI Pro SaaS Multi-Tenant

**Objetivo:** Documento técnico completo sobre arquitetura, integrações, otimizações para planos gratuitos, monitoramento e operações da plataforma SaaS multi-tenant "secretário humanizado".

**Data de Criação:** 11 de Novembro de 2025  
**Versão:** 1.0  
**Última Atualização:** --/--/----

---

## 📋 Índice

1. [Visão Geral da Arquitetura](#1-visão-geral-da-arquitetura)
2. [Mapeamento de Integrações e APIs](#2-mapeamento-de-integrações-e-apis)
3. [Otimizações para Planos Gratuitos](#3-otimizações-para-planos-gratuitos)
4. [Mapa de Dependências](#4-mapa-de-dependências)
5. [Roteiro de Auditoria Técnica](#5-roteiro-de-auditoria-técnica)
6. [Recomendações de Observabilidade](#6-recomendações-de-observabilidade)
7. [Plano de Crescimento](#7-plano-de-crescimento)
8. [Checklist Operacional de Onboarding](#8-checklist-operacional-de-onboarding)
9. [Riscos e Mitigações](#9-riscos-e-mitigações)

---

## 1. Visão Geral da Arquitetura

### 1.1 Fluxo de Dados End-to-End

```
┌─────────────┐
│ Usuário     │ (Cliente final via WhatsApp)
│ Final       │
└──────┬──────┘
       │
       v
┌──────────────────────────────────────────────────┐
│         Evolution API (WhatsApp Gateway)          │
│ - Recebe mensagens                                │
│ - Envia respostas                                 │
│ - Gerencia mídia (áudio, imagens, documentos)    │
│ - Webhooks para eventos                           │
└──────┬───────────────────────────────────────────┘
       │
       v
┌──────────────────────────────────────────────────┐
│              n8n (Workflow Automation)            │
│ - Processa webhooks da Evolution API             │
│ - OCR de documentos                               │
│ - Enriquecimento de dados                        │
│ - Integração com serviços externos               │
│ - Dispara notificações                           │
└──────┬───────────────────────────────────────────┘
       │
       v
┌──────────────────────────────────────────────────┐
│        Backend Express (API Central)              │
│ - Autenticação JWT + Sessions                    │
│ - Multi-tenant routing                           │
│ - Rate limiting                                  │
│ - Business logic                                 │
│ - Queue management (background jobs)             │
└──────┬─────────┬─────────┬──────────┬────────────┘
       │         │         │          │
       v         v         v          v
┌──────────┐ ┌────────┐ ┌──────┐ ┌────────────┐
│PostgreSQL│ │Supabase│ │Redis │ │Google Cal. │
│(Local DB)│ │(Forms) │ │(Cache│ │(Agenda)    │
│          │ │        │ │ Queue│ │            │
└──────────┘ └────────┘ └──────┘ └────────────┘
       │         │         │          │
       └─────────┴─────────┴──────────┘
                   │
                   v
         ┌─────────────────────┐
         │   Frontend React     │
         │ - Dashboard Admin    │
         │ - Workspace Notion   │
         │ - Kanban/Calendar    │
         │ - Formulários        │
         │ - Configurações      │
         └─────────────────────┘
```

### 1.2 Componentes Principais

#### Backend (Express.js + TypeScript)
- **Localização:** `server/`
- **Porta:** 5000 (integrado com Vite em dev)
- **Responsabilidades:**
  - Autenticação multi-tenant
  - CRUD de todas as entidades
  - Integração com APIs externas
  - Background jobs e filas
  - Rate limiting e segurança

#### Frontend (React 18 + Vite)
- **Localização:** `src/`
- **Responsabilidades:**
  - Dashboard executivo com métricas
  - Workspace estilo Notion/Trello
  - Calendário integrado
  - Plataforma WhatsApp
  - Formulários personalizados

#### Database (PostgreSQL + Drizzle ORM)
- **Localização schema:** `shared/db-schema.ts`
- **Tabelas principais:**
  - Configurações de integrações (credenciais criptografadas)
  - Dados de usuários e clientes
  - Workspace (pages, databases, boards)
  - WhatsApp (leads, labels, messages)
  - Arquivos e anexos

---

## 2. Mapeamento de Integrações e APIs

### 2.1 Evolution API (WhatsApp Business)

**📍 Localização:** `server/lib/evolutionApi.ts`, `server/routes/evolution.ts`

**O que faz:**
- Gateway para WhatsApp Business API
- Gerencia múltiplas instâncias (multi-tenant)
- Envia/recebe mensagens, mídias e documentos
- Webhooks para eventos em tempo real
- QR Code para conexão inicial

**Como está sendo usado:**
- Responde clientes automaticamente
- Envia formulários via WhatsApp
- Agenda reuniões com follow-up
- Sistema de etiquetas automáticas baseado em status de formulários
- Sincronização com leads no banco local

**Impacto direto no produto:**
- ✅ Canal principal de comunicação com clientes
- ✅ Automação de respostas e agendamentos
- ✅ Integração com formulários Supabase
- ✅ Dashboard de conversas e métricas

**Dependências:**
- Necessita `EVOLUTION_API_URL`, `EVOLUTION_API_KEY`, `INSTANCE_NAME`
- Depende de conexão estável com WhatsApp
- Webhooks n8n para processar eventos

**Configuração atual:**
- Armazenado em `evolution_api_config` table (PostgreSQL)
- Credenciais criptografadas com AES-256
- Instância padrão: `nexus-whatsapp`
- Polling de mensagens: 10s (otimizado de 5s)
- Polling de conversas: 60s (otimizado de 30s)

---

### 2.2 Supabase (Forms & External Data)

**📍 Localização:** `server/lib/multiTenantSupabase.ts`, `server/config/supabaseOwner.ts`

**O que faz:**
- Armazenamento de formulários personalizados por cliente
- Dados de produtos, fornecedores, revendedores
- Workspace colaborativo (pages, databases, boards)
- Storage de arquivos (bucket receipts)
- 12 tabelas conectadas automaticamente

**Como está sendo usado:**
- Sincronização automática de form_submissions a cada 2 minutos
- Conecta 12 tabelas via auto-discovery no startup
- Multi-tenant: cada cliente pode ter seu próprio Supabase
- Owner Supabase (opcional): autenticação centralizada multi-tenant

**Impacto direto no produto:**
- ✅ Formulários personalizados por cliente
- ✅ Etiquetas automáticas no WhatsApp baseadas em formulários
- ✅ Workspace colaborativo tipo Notion
- ✅ Dashboard de produtos/faturamento

**Dependências:**
- `REACT_APP_SUPABASE_URL` e `REACT_APP_SUPABASE_ANON_KEY`
- (Opcional) `SUPABASE_OWNER_URL` e `SUPABASE_OWNER_SERVICE_KEY` para multi-tenant
- PostgreSQL local para cache/sync

**Tabelas conectadas (12):**
1. **Workspace (3):** workspace_pages, workspace_databases, workspace_boards
2. **Formulários (2):** forms, form_submissions
3. **Produto (5):** products, suppliers, resellers, categories, print_queue
4. **Faturamento (1):** files
5. **Dashboard (1):** dashboard_completo_v5_base

**Otimizações FREE tier:**
- Polling inteligente: 2 min (vs tempo real)
- Cache local de submissions processadas
- Idempotência para evitar duplicatas
- Limit monitoring de bandwidth (2GB/mês)

---

### 2.3 n8n (Workflow Automation)

**📍 Localização:** `server/routes/billing.ts` (webhooks), configuração em `n8n_config` table

**O que faz:**
- Processa arquivos com OCR
- Enriquece dados de comprovantes/NF
- Integra com serviços externos
- Dispara automações complexas
- Webhooks para eventos

**Como está sendo usado:**
- Webhook `/api/upload` recebe arquivos do frontend
- n8n faz OCR e retorna dados estruturados
- Salva resultado em `files` table com flag `n8n_processed`
- Usado para processar comprovantes bancários

**Impacto direto no produto:**
- ✅ Upload inteligente de documentos
- ✅ Extração automática de dados (valor, data, descrição)
- ✅ Integração com Pluggy Banking

**Dependências:**
- `N8N_WEBHOOK_URL` configurado
- n8n rodando em servidor externo ou self-hosted
- Supabase para storage de arquivos

**Configuração atual:**
- Webhook URL armazenado em `n8n_config` table
- Timeout: 30s para processar arquivo
- Retry: 3 tentativas com backoff

---

### 2.4 Google Calendar

**📍 Localização:** `server/routes/calendar.ts`, `server/lib/googleCalendar.ts`

**O que faz:**
- Sincronização bidirecional de eventos
- Criação de reuniões via interface
- Integração com workspace calendar
- Lembretes e notificações

**Como está sendo usado:**
- Criação de eventos via dashboard
- Sincronização manual com botão de refresh
- Event_id armazenado em `calendar_events` table
- Integração com agendamentos via WhatsApp

**Impacto direto no produto:**
- ✅ Calendário unificado de reuniões
- ✅ Agendamento automático via WhatsApp
- ✅ Follow-up de reuniões pendentes

**Dependências:**
- `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REFRESH_TOKEN`
- OAuth 2.0 flow para refresh token
- PostgreSQL para armazenar event_id

**Multi-tenant:**
- Cada cliente pode ter suas próprias credenciais Google
- Armazenado em `google_calendar_config` table
- Credenciais criptografadas por cliente

---

### 2.5 Redis (Upstash Free Tier)

**📍 Localização:** `server/lib/cache.ts`

**O que faz:**
- Cache de dados frequentes (calendários, dashboards)
- Filas de background jobs
- Rate limiting distribuído
- Sessões compartilhadas (opcional)

**Como está sendo usado:**
- Fallback automático para memória (NodeCache) se Redis não configurado
- TTL padrão: 300s (5min)
- Tracking de comandos diários (limite: 10.000/dia)
- Reset automático a cada 24h

**Impacto direto no produto:**
- ✅ Performance melhorada (cache de dashboards)
- ✅ Reduz calls para Supabase/Google Calendar
- ✅ Escala para múltiplos clientes

**Dependências:**
- `REDIS_URL` e `REDIS_TOKEN` (opcional)
- Conexão TLS para Upstash
- Fallback: NodeCache em memória

**Otimizações FREE tier:**
- Limit: 10.000 comandos/dia
- Alertas em 80% (8.000) e 95% (9.500)
- Auto-cleanup de keys expiradas
- Compressão de valores grandes (>1KB)

---

### 2.6 Cloudflare

**📍 Localização:** `server/routes/config.ts` (configuração), uso em proxy reverso

**O que faz:**
- CDN para assets estáticos
- Cache de frontend
- Proteção DDoS
- Rate limiting adicional
- Workers (opcional para edge computing)

**Como está sendo usado:**
- Configurado via `cloudflare_config` table
- Zone ID e API Token criptografados
- Usado para invalidar cache via API
- Proteção de rotas públicas (formulários, QR codes)

**Impacto direto no produto:**
- ✅ Carregamento rápido do frontend
- ✅ Proteção contra ataques
- ✅ Cache de assets públicos

**Dependências:**
- `CLOUDFLARE_ZONE_ID` e `CLOUDFLARE_API_TOKEN`
- DNS configurado para usar Cloudflare
- Opcional: Workers para edge functions

---

### 2.7 Sentry (Error Monitoring)

**📍 Localização:** `server/lib/sentry.ts`, integração em `server/index.ts`

**O que faz:**
- Captura erros frontend e backend
- Stack traces detalhadas
- Performance monitoring
- Alertas em tempo real

**Como está sendo usado:**
- Middleware Express para capturar erros
- React Error Boundary no frontend
- Traces sample rate: 0.1 (10%)
- Environment: production

**Impacto direto no produto:**
- ✅ Detecção proativa de bugs
- ✅ Monitoramento de performance
- ✅ Alertas via email/slack

**Dependências:**
- `SENTRY_DSN` obrigatório
- (Opcional) `SENTRY_AUTH_TOKEN` para releases
- `SENTRY_ENVIRONMENT` para separar dev/prod

---

### 2.8 Resend (Email Transacional)

**📍 Localização:** `server/routes/notifications.ts`

**O que faz:**
- Envio de emails transacionais
- Notificações de sistema
- Follow-ups automatizados
- Confirmações de formulários

**Como está sendo usado:**
- Configurado via `resend_config` table
- Fallback: aviso no console se não configurado
- Templates de email customizados
- Rate limiting interno

**Impacto direto no produto:**
- ✅ Notificações por email
- ✅ Confirmações de agendamento
- ✅ Alertas de sistema

**Dependências:**
- `RESEND_API_KEY` e `RESEND_FROM_EMAIL`
- Domínio verificado no Resend
- Opcional: templates no Resend dashboard

---

### 2.9 Better Stack (Logs Centralizados)

**📍 Localização:** `server/routes/config.ts` (configuração)

**O que faz:**
- Coleta de logs centralizados
- Busca e filtragem de logs
- Alertas baseados em logs
- Dashboards customizados

**Como está sendo usado:**
- Configurado via `better_stack_config` table
- Source token criptografado
- Ingesting host padrão: `in.logs.betterstack.com`
- Opcional: ainda não implementado no código

**Impacto direto no produto:**
- ✅ Logs centralizados para debugging
- ✅ Auditoria de ações
- ✅ Análise de performance

**Dependências:**
- `BETTER_STACK_SOURCE_TOKEN`
- Opcional: integração com Pino logger

---

### 2.10 Pluggy (Banking Aggregator)

**📍 Localização:** `server/routes/billing.ts`

**O que faz:**
- Conecta com 200+ bancos brasileiros
- Sincroniza transações bancárias
- Open Banking compliance
- Categorização automática

**Como está sendo usado:**
- Widget `react-pluggy-connect` no frontend
- Callback `/api/items` salva conexões
- Items salvos em `pluggy_items` table
- Transações via API REST

**Impacto direto no produto:**
- ✅ Dashboard de faturamento
- ✅ Reconciliação bancária
- ✅ Insights financeiros

**Dependências:**
- `PLUGGY_CLIENT_ID` e `PLUGGY_CLIENT_SECRET`
- PostgreSQL para armazenar items e transações
- n8n para processar transações (opcional)

---

## 3. Otimizações para Planos Gratuitos

### 3.1 Supabase (Free Tier: 2GB bandwidth, 500MB storage)

**Estratégias de otimização:**

#### 3.1.1 Estrutura Multi-Tenant
```sql
-- RLS (Row Level Security) por tenant
ALTER TABLE forms ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON forms
  USING (tenant_id = current_setting('app.tenant_id'));
```

#### 3.1.2 JSONB para dados flexíveis
```typescript
// Evita criar múltiplas colunas
form_data: jsonb('form_data')

// Indexação seletiva
CREATE INDEX idx_form_data_status ON forms ((form_data->>'status'));
```

#### 3.1.3 Políticas de retenção
- Formulários antigos (>90 dias): arquivar ou deletar
- Logs de sistema: máximo 30 dias
- Anexos: compressão automática de imagens

#### 3.1.4 Compressão de logs
```typescript
// Antes de inserir logs
const compressed = JSON.stringify(log).length > 1024 
  ? compress(log) 
  : log;
```

#### 3.1.5 Batch operations
```typescript
// Em vez de 100 inserts separados
await supabase.from('submissions').insert(batch); // 1 request
```

#### 3.1.6 Select específico (não SELECT *)
```typescript
// Economiza bandwidth
.select('id, status, created_at')
// vs
.select('*')
```

#### 3.1.7 Paginação sempre
```typescript
.range(0, 49) // 50 items por página
```

#### 3.1.8 Monitoring de bandwidth
```typescript
// Implementado em server/lib/limitMonitor.ts
checkSupabaseBandwidth();
// Alertas em 80% e 95%
```

---

### 3.2 Redis (Upstash Free: 10.000 comandos/dia)

**Estratégias de otimização:**

#### 3.2.1 TTL agressivo
```typescript
// Cache de dados que mudam frequentemente
await cache.set('dashboard', data, 300); // 5min

// Cache de dados estáveis
await cache.set('calendar', events, 3600); // 1h
```

#### 3.2.2 Batch get/set
```typescript
// 1 comando vs 100
const results = await redis.mget(keys);
await redis.mset(keyValuePairs);
```

#### 3.2.3 Fallback para memória
```typescript
// Implementado em server/lib/cache.ts
if (!redis) {
  memoryCache.set(key, value); // NodeCache
}
```

#### 3.2.4 Rate limiting local primeiro
```typescript
// Express rate limiter em memória
const limiter = rateLimit({ windowMs: 15 * 60 * 1000, max: 100 });
// Redis apenas para distributed rate limiting
```

#### 3.2.5 Monitoring de comandos
```typescript
// Tracking diário
trackRedisCommand(); // Incrementa counter
resetDailyCommandCounter(); // Reset a cada 24h

// Alertas
if (commandsToday > 8000) {
  console.warn('🟡 80% do limite Redis atingido');
}
```

#### 3.2.6 Compressão de valores grandes
```typescript
if (JSON.stringify(value).length > 1024) {
  value = compress(value);
}
```

#### 3.2.7 Limpeza automática
```typescript
// Keys com padrão de expiração
await redis.expire(key, ttl);
// Cleanup job diário para keys órfãs
```

---

### 3.3 n8n (Self-hosted recomendado para FREE)

**Estratégias de otimização:**

#### 3.3.1 Modularização de workflows
- Workflows pequenos e reutilizáveis
- Subfluxos para lógica comum
- Versionamento de workflows

#### 3.3.2 Variáveis de ambiente
```javascript
// Em vez de hardcode
const apiKey = $env.EVOLUTION_API_KEY;
const supabaseUrl = $env.SUPABASE_URL;
```

#### 3.3.3 Separação por tenant
```javascript
// Workflow específico por cliente (se necessário)
if (tenant_id === '1') {
  // Lógica cliente 1
} else {
  // Lógica padrão
}
```

#### 3.3.4 Proteção contra loops infinitos
```javascript
// Limitar iterações
const MAX_ITERATIONS = 100;
let count = 0;

while (hasMore && count < MAX_ITERATIONS) {
  count++;
  // ...
}
```

#### 3.3.5 Logs estruturados
```javascript
// JSON para facilitar parsing
console.log(JSON.stringify({
  timestamp: new Date(),
  workflow: 'ocr_upload',
  status: 'success',
  file_id: fileId
}));
```

#### 3.3.6 Alertas de falhas
```javascript
// Webhook para Slack/Discord em caso de erro
if (error) {
  await $http.post('SLACK_WEBHOOK', {
    text: `❌ Workflow failed: ${error.message}`
  });
}
```

#### 3.3.7 Timeout razoável
```javascript
// Evita processos travados
$http.timeout = 30000; // 30s
```

---

### 3.4 Evolution API (WhatsApp)

**Estratégias de otimização:**

#### 3.4.1 Rate limits conservadores
```typescript
// Polling otimizado
const POLLING_INTERVALS = {
  messages: 10000,      // 10s (was 5s)
  conversations: 60000, // 60s (was 30s)
  leads: 30000          // 30s (was 10s)
};
```

#### 3.4.2 Templates reutilizáveis
```typescript
const TEMPLATES = {
  welcome: 'Olá {name}! Bem-vindo ao {company}.',
  appointment: 'Sua reunião está agendada para {date} às {time}.',
  followup: 'Olá {name}, tudo certo com a reunião de {date}?'
};
```

#### 3.4.3 Paginação de mensagens
```typescript
// Carrega apenas últimas 50 mensagens
await evolutionApi.fetchMessages(phone, { limit: 50 });
```

#### 3.4.4 Webhooks ao invés de polling
```typescript
// Configurar webhook no Evolution API
await createInstance({
  webhook: 'https://your-domain.com/webhooks/evolution',
  events: ['messages.upsert', 'messages.update']
});
```

#### 3.4.5 Segurança de API key
```typescript
// Rotação periódica de keys
// Criptografia em banco
const encrypted = encrypt(apiKey);
```

---

### 3.5 Google Calendar (Free: 1M requests/dia)

**Estratégias de otimização:**

#### 3.5.1 Autenticação OAuth com refresh token
```typescript
// Armazenar refresh_token por cliente
const calendar = await getCalendarClient(clientId);
```

#### 3.5.2 Multi-tenant por credentials
```typescript
// Cada cliente tem suas próprias credenciais
const config = await getGoogleCalendarCredentials(clientId);
```

#### 3.5.3 Cache de eventos
```typescript
// Cache de 1h para listar eventos
await cache.set(`calendar:${clientId}`, events, 3600);
```

#### 3.5.4 Sincronização manual (não push)
```typescript
// Botão de refresh ao invés de sync automática
await syncCalendar(); // Triggered by user
```

#### 3.5.5 Armazenar event_id localmente
```typescript
// Evita buscar evento toda vez
calendar_events table: { id, event_id, title, start, end }
```

#### 3.5.6 Batch operations
```typescript
// Inserir múltiplos eventos de uma vez
await calendar.events.insert.batch(events);
```

---

### 3.6 Cloudflare (Free: unlimited requests, 100K Workers/day)

**Estratégias de otimização:**

#### 3.6.1 Cache agressivo de assets
```javascript
// Cloudflare cache rules
*.js, *.css, *.png, *.jpg: cache for 1 year
```

#### 3.6.2 Page rules para rotas estáticas
```
/assets/*: Cache Everything
/api/*: Bypass Cache
```

#### 3.6.3 Rate limiting por IP
```javascript
// Cloudflare firewall rules
if (rate > 100 req/min) {
  challenge();
}
```

#### 3.6.4 Workers para edge logic (opcional)
```javascript
// Processar formulários no edge
addEventListener('fetch', event => {
  event.respondWith(handleRequest(event.request));
});
```

#### 3.6.5 Minificação automática
```
Auto Minify: JS, CSS, HTML
```

#### 3.6.6 Brotli compression
```
Brotli compression: enabled
```

---

### 3.7 Monitoramento (Better Stack / Sentry)

**Estratégias de otimização:**

#### 3.7.1 Sample rate inteligente
```typescript
// Sentry traces
tracesSampleRate: 0.1 // 10% das requests
```

#### 3.7.2 Filtro de erros conhecidos
```typescript
beforeSend(event) {
  if (event.message.includes('Network Error')) {
    return null; // Ignora erros de rede conhecidos
  }
  return event;
}
```

#### 3.7.3 Logs estruturados
```typescript
// Facilita busca e aggregation
logger.info({
  event: 'form_submission',
  tenant_id: '1',
  form_id: 'abc123'
});
```

#### 3.7.4 Retention policy
- Logs: 7 dias (Better Stack free)
- Errors: 30 dias (Sentry free)
- Metrics: 30 dias

---

## 4. Mapa de Dependências

### 4.1 Diagrama de Dependências

```
┌─────────────────────────────────────────────────┐
│                Frontend React                    │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │Dashboard │  │Workspace │  │WhatsApp  │      │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘      │
└───────┼─────────────┼─────────────┼─────────────┘
        │             │             │
        v             v             v
┌─────────────────────────────────────────────────┐
│              Backend Express API                 │
│                                                  │
│  ┌──────────────────────────────────┐           │
│  │  Authentication Middleware       │           │
│  │  - JWT verification              │           │
│  │  - Session management            │           │
│  └──────────────┬───────────────────┘           │
│                 │                                │
│  ┌──────────────v───────────────┐               │
│  │  Multi-Tenant Router         │               │
│  │  - Client ID extraction      │               │
│  │  - Credentials per tenant    │               │
│  └──────────────┬───────────────┘               │
└─────────────────┼───────────────────────────────┘
                  │
      ┌───────────┴───────────┐
      │                       │
      v                       v
┌─────────────┐      ┌─────────────┐
│ PostgreSQL  │      │   Redis     │
│ (REQUIRED)  │      │ (OPTIONAL)  │
│             │      │             │
│ - Users     │      │ - Cache     │
│ - Configs   │◄─────┤ - Queue     │
│ - Files     │      │ - Sessions  │
└─────┬───────┘      └─────────────┘
      │
      │ Credentials stored
      │
      v
┌──────────────────────────────────────────────┐
│           External Services                   │
│                                               │
│  ┌──────────────┐  ┌──────────────┐         │
│  │  Supabase    │  │Evolution API │         │
│  │  (OPTIONAL)  │  │  (OPTIONAL)  │         │
│  └──────┬───────┘  └──────┬───────┘         │
│         │                 │                  │
│         │    ┌────────────v──────┐           │
│         │    │      n8n          │           │
│         │    │   (OPTIONAL)      │           │
│         │    └────────┬──────────┘           │
│         │             │                      │
│  ┌──────v─────────────v─────┐               │
│  │   Google Calendar         │               │
│  │     (OPTIONAL)            │               │
│  └───────────────────────────┘               │
│                                               │
│  ┌──────────────┐  ┌──────────────┐         │
│  │ Cloudflare   │  │   Sentry     │         │
│  │ (OPTIONAL)   │  │  (OPTIONAL)  │         │
│  └──────────────┘  └──────────────┘         │
│                                               │
│  ┌──────────────┐  ┌──────────────┐         │
│  │   Resend     │  │Better Stack  │         │
│  │ (OPTIONAL)   │  │  (OPTIONAL)  │         │
│  └──────────────┘  └──────────────┘         │
└───────────────────────────────────────────────┘
```

### 4.2 Matriz de Dependências

| Componente | Depende de | Impacto se falhar | Fallback |
|------------|------------|-------------------|----------|
| **Frontend** | Backend API | ❌ Total - app não funciona | Página de erro |
| **Backend** | PostgreSQL | ❌ Total - sem dados | Nenhum |
| **Backend** | Redis | ⚠️ Parcial - sem cache | NodeCache (memória) |
| **Backend** | Supabase | ⚠️ Parcial - sem forms/workspace | Aviso ao usuário |
| **Backend** | Evolution API | ⚠️ Parcial - sem WhatsApp | Aviso ao usuário |
| **Backend** | Google Calendar | ⚠️ Parcial - sem agenda | Calendário local |
| **Backend** | n8n | ⚠️ Parcial - sem OCR | Upload manual |
| **Backend** | Pluggy | ⚠️ Parcial - sem banking | Dashboard sem dados |
| **Evolution API** | WhatsApp | ❌ Total - sem mensagens | QR code reconexão |
| **n8n** | Supabase | ⚠️ Parcial - sem storage | Processar sem salvar |
| **Supabase** | PostgreSQL local | ✅ Independente | Funciona sozinho |
| **Cache (Redis)** | PostgreSQL | ✅ Independente | Funciona sozinho |

### 4.3 Cenários de Falha

#### Cenário 1: PostgreSQL falha
**Impacto:** ❌ Crítico - aplicação não inicia  
**Sintomas:** Erro 500 em todas as rotas  
**Ação:** Verificar DATABASE_URL, reiniciar banco  
**Prevenção:** Backups diários, monitoring de uptime

#### Cenário 2: Redis falha
**Impacto:** ⚠️ Moderado - performance reduzida  
**Sintomas:** Logs "Using memory cache fallback"  
**Ação:** App continua funcionando com NodeCache  
**Prevenção:** Monitoring de comandos/dia

#### Cenário 3: Evolution API falha
**Impacto:** ⚠️ Moderado - WhatsApp offline  
**Sintomas:** QR code não carrega, mensagens não enviam  
**Ação:** Verificar credenciais, status da instância  
**Prevenção:** Health check a cada 5min

#### Cenário 4: Supabase quota excedida
**Impacto:** ⚠️ Moderado - formulários param  
**Sintomas:** Erros 429 (Too Many Requests)  
**Ação:** Aguardar reset mensal, otimizar queries  
**Prevenção:** Monitoring de bandwidth

#### Cenário 5: n8n offline
**Impacto:** ⚠️ Baixo - OCR não funciona  
**Sintomas:** Arquivos não processados  
**Ação:** Upload manual, restart n8n  
**Prevenção:** Health check antes de upload

---

## 5. Roteiro de Auditoria Técnica

### 5.1 Checklist Diário (Automático)

**Implementado em:** `server/lib/limitMonitor.ts`

- [ ] **Redis Commands**
  - Verificar contador de comandos diários
  - Alertar se > 80% (8.000 comandos)
  - Crítico se > 95% (9.500 comandos)

- [ ] **Supabase Bandwidth**
  - Tracking de bytes transferidos
  - Alertar se > 1.6GB (80% de 2GB)
  - Crítico se > 1.9GB (95% de 2GB)

- [ ] **Background Jobs**
  - Verificar filas de formulários
  - Processar submissions pendentes
  - Limpar jobs completados

- [ ] **Cache Cleanup**
  - Expirar keys antigas do Redis
  - Limpar memória cache
  - Compactar logs

### 5.2 Checklist Semanal (Manual)

- [ ] **Credenciais**
  - Verificar expiração de tokens OAuth
  - Testar conexão com cada integração
  - Rotacionar secrets se necessário

- [ ] **Database**
  - Analisar queries lentas (> 1s)
  - Verificar tamanho do banco
  - Limpar tabelas temporárias

- [ ] **Logs**
  - Revisar erros no Sentry (se configurado)
  - Buscar padrões de falha
  - Ajustar rate limits se necessário

- [ ] **Backups**
  - Verificar último backup PostgreSQL
  - Testar restore de backup
  - Backup de credenciais criptografadas

### 5.3 Checklist Mensal (Estratégico)

- [ ] **Quotas FREE tier**
  - Supabase: 2GB bandwidth, 500MB storage
  - Redis: 10K comandos/dia
  - Google Calendar: 1M requests/dia
  - Evolution API: (verificar plano)

- [ ] **Performance**
  - Analisar tempos de resposta (P95, P99)
  - Identificar endpoints lentos
  - Otimizar queries N+1

- [ ] **Segurança**
  - Auditar logs de acesso
  - Revisar permissões de integrações
  - Verificar rate limiting efetivo

- [ ] **Retenção de dados**
  - Arquivar formulários antigos (>90 dias)
  - Limpar logs (>30 dias)
  - Comprimir anexos grandes

### 5.4 Checklist Trimestral (Governança)

- [ ] **Revisão de arquitetura**
  - Avaliar necessidade de upgrades
  - Planejar migrações
  - Revisar dependências

- [ ] **Documentação**
  - Atualizar este playbook
  - Documentar novas integrações
  - Revisar runbooks

- [ ] **Disaster Recovery**
  - Testar plano de recuperação
  - Atualizar contatos de emergência
  - Simular falha crítica

---

## 6. Recomendações de Observabilidade

### 6.1 Logs Centralizados

**Implementação recomendada:**

```typescript
// server/lib/logger.ts
import pino from 'pino';

export const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  transport: {
    target: 'pino-pretty',
    options: {
      colorize: true,
      translateTime: 'SYS:standard',
      ignore: 'pid,hostname'
    }
  },
  // Better Stack integration (se configurado)
  ...(process.env.BETTER_STACK_TOKEN && {
    browser: {
      transmit: {
        send: async (level, logEvent) => {
          await fetch('https://in.logs.betterstack.com', {
            method: 'POST',
            headers: {
              'Authorization': `Bearer ${process.env.BETTER_STACK_TOKEN}`,
              'Content-Type': 'application/json'
            },
            body: JSON.stringify(logEvent)
          });
        }
      }
    }
  })
});
```

**Estrutura de logs:**
```json
{
  "timestamp": "2025-11-11T12:00:00.000Z",
  "level": "info",
  "service": "backend",
  "tenant_id": "1",
  "user_id": "abc123",
  "event": "form_submission",
  "form_id": "xyz789",
  "status": "success",
  "duration_ms": 245
}
```

### 6.2 Alertas Mínimos

**Prioridade Alta (imediato):**
1. PostgreSQL down
2. Backend crash (exit code != 0)
3. Redis > 95% quota
4. Supabase > 95% bandwidth
5. Evolution API desconectado

**Prioridade Média (15min):**
1. Redis > 80% quota
2. Supabase > 80% bandwidth
3. Erro rate > 5%
4. P95 latency > 2s

**Prioridade Baixa (diário):**
1. Background jobs pendentes > 100
2. Cache hit rate < 50%
3. Logs > 10MB/dia

### 6.3 Dashboard Mínimo

**Métricas essenciais:**

```
┌─────────────────────────────────────┐
│      System Health Dashboard        │
├─────────────────────────────────────┤
│                                     │
│  🟢 Backend: UP (99.9%)             │
│  🟢 PostgreSQL: UP (99.8%)          │
│  🟡 Redis: 7.2K/10K cmds (72%)      │
│  🟢 Supabase: 1.2GB/2GB (60%)       │
│                                     │
│  📊 Requests/min: 45                │
│  ⏱️  P95 latency: 850ms             │
│  ❌ Error rate: 0.2%                │
│                                     │
│  👥 Active users: 12                │
│  📝 Forms today: 34                 │
│  💬 WhatsApp msgs: 128              │
│                                     │
└─────────────────────────────────────┘
```

### 6.4 Automações n8n para Alertas

**Workflow exemplo:**

```
[Trigger: Every 5min]
   │
   v
[HTTP Request: GET /api/health]
   │
   v
[Function: Check thresholds]
   │
   ├─> Redis > 80% ──> [Slack Webhook: Warning]
   ├─> Supabase > 80% ──> [Slack Webhook: Warning]
   └─> Error rate > 5% ──> [Slack Webhook: Critical]
```

**Implementação:**
```javascript
// n8n Function node
const health = $json.body;

if (health.redis.percentage > 80) {
  return [{
    json: {
      level: 'warning',
      message: `🟡 Redis at ${health.redis.percentage}%`,
      service: 'redis'
    }
  }];
}

if (health.supabase.percentage > 80) {
  return [{
    json: {
      level: 'warning',
      message: `🟡 Supabase bandwidth at ${health.supabase.percentage}%`,
      service: 'supabase'
    }
  }];
}

return [];
```

---

## 7. Plano de Crescimento

### 7.1 Gatilhos para Upgrade

**Quando considerar upgrade:**

| Serviço | Métrica | FREE Tier | Upgrade quando |
|---------|---------|-----------|----------------|
| **Supabase** | Bandwidth | 2GB/mês | > 1.6GB consistente |
| **Supabase** | Storage | 500MB | > 400MB |
| **Redis** | Comandos | 10K/dia | > 8K/dia consistente |
| **Evolution API** | Instâncias | 1 | Precisa de 2+ |
| **n8n** | Execuções | Ilimitado (self-hosted) | N/A |
| **Google Calendar** | Requests | 1M/dia | > 800K/dia |

### 7.2 Roadmap de Upgrades

**Fase 1: Até 100 clientes**
- ✅ Manter planos FREE
- ✅ Otimizar cache agressivamente
- ✅ Monitorar quotas semanalmente
- **Custo:** $0/mês

**Fase 2: 100-500 clientes**
- 🔄 Upgrade Supabase: Pro ($25/mês)
  - 8GB bandwidth
  - 100GB storage
  - 2 vCPU, 4GB RAM
- 🔄 Upgrade Redis: Upstash Pro ($10/mês)
  - 100K comandos/dia
  - 256MB storage
- **Custo:** $35/mês

**Fase 3: 500-1000 clientes**
- 🔄 Supabase: Team ($599/mês)
  - 250GB bandwidth
  - 100GB storage
  - 8 vCPU, 32GB RAM
- 🔄 Redis: Scale ($30/mês)
  - 1M comandos/dia
  - 1GB storage
- 🔄 PostgreSQL dedicado: Neon Pro ($19/mês)
- **Custo:** $648/mês

**Fase 4: 1000+ clientes (Self-hosted)**
- 🔄 Supabase: Self-hosted
  - Infrastructure as Code (Terraform)
  - PostgreSQL + Realtime + Storage
- 🔄 Redis: Self-hosted (AWS ElastiCache ou DigitalOcean)
- 🔄 Load balancer (Cloudflare + Nginx)
- **Custo:** $200-500/mês (infra)

### 7.3 Alternativas Self-Hosted

**Quando considerar self-hosting:**
- Custos mensais > $500
- Necessidade de customização profunda
- Requisitos de compliance específicos
- Múltiplas regiões geográficas

**Stack self-hosted recomendada:**

```
┌─────────────────────────────────────┐
│         DigitalOcean Droplet        │
│         (2vCPU, 4GB RAM, $24/mês)   │
│                                     │
│  ┌──────────────────────────────┐  │
│  │   Docker Compose              │  │
│  │                               │  │
│  │  - Supabase (Postgres + REST) │  │
│  │  - Redis Stack                │  │
│  │  - n8n                        │  │
│  │  - Nginx (reverse proxy)      │  │
│  └──────────────────────────────┘  │
└─────────────────────────────────────┘
```

**Vantagens:**
- Controle total
- Custo fixo
- Sem limites de quota
- Backup customizado

**Desvantagens:**
- Manutenção própria
- Requer DevOps
- Uptime responsabilidade própria

---

## 8. Checklist Operacional de Onboarding

### 8.1 Novo Cliente (Tenant)

**Pré-requisitos:**
- [ ] Contrato assinado
- [ ] Dados do cliente coletados
- [ ] Domínio/subdomínio definido (opcional)

**Passo 1: Criar tenant no Supabase (se multi-tenant)**
```sql
-- Supabase Owner
INSERT INTO tenants (id, name, email, plan, status)
VALUES (uuid_generate_v4(), 'Cliente ABC', 'contato@abc.com', 'pro', 'active');
```

**Passo 2: Configurar credenciais no PostgreSQL local**
```sql
-- Evolution API
INSERT INTO evolution_api_config (api_url, api_key, instance)
VALUES ('https://evolution.api', 'KEY123', 'cliente-abc-whatsapp');

-- Supabase (se cliente tiver próprio)
INSERT INTO supabase_config (supabase_url, supabase_anon_key, supabase_bucket)
VALUES ('https://xyz.supabase.co', 'anon_key', 'receipts');

-- Google Calendar
INSERT INTO google_calendar_config (client_id, client_secret, refresh_token)
VALUES ('client_id', 'client_secret', NULL);
```

**Passo 3: Configurar n8n workflows**
- [ ] Duplicar workflow template
- [ ] Atualizar variáveis de ambiente
  - `TENANT_ID=abc123`
  - `SUPABASE_URL=https://xyz.supabase.co`
  - `EVOLUTION_WEBHOOK=https://api/webhooks/evolution/abc123`
- [ ] Ativar workflow
- [ ] Testar com evento fake

**Passo 4: Configurar Evolution API**
```bash
# Criar instância via API
curl -X POST https://evolution.api/instance/create \
  -H "apikey: KEY123" \
  -d '{
    "instanceName": "cliente-abc-whatsapp",
    "webhook": "https://api/webhooks/evolution/abc123",
    "events": ["messages.upsert", "messages.update"]
  }'

# Gerar QR code
curl https://evolution.api/instance/connect/cliente-abc-whatsapp \
  -H "apikey: KEY123"
```

**Passo 5: Criar usuário admin**
```sql
-- Multi-tenant auth (Supabase Owner)
INSERT INTO users (tenant_id, email, name, role, password_hash)
VALUES ('abc123', 'admin@abc.com', 'Admin Cliente ABC', 'admin', '$2b$10$...');
```

**Passo 6: Configurar formulários no Supabase**
- [ ] Criar tabelas `forms` e `form_submissions`
- [ ] Configurar RLS policies
- [ ] Importar template de formulário padrão

**Passo 7: Teste de integração**
- [ ] Login no sistema
- [ ] Enviar mensagem WhatsApp de teste
- [ ] Verificar recebimento no dashboard
- [ ] Criar evento no calendário
- [ ] Sincronizar com Google Calendar
- [ ] Testar upload de arquivo + OCR

**Passo 8: Treinamento**
- [ ] Sessão de onboarding (1h)
- [ ] Documentação customizada
- [ ] Credenciais de acesso
- [ ] Contato de suporte

### 8.2 Template de Credenciais

```
# Cliente: [NOME DO CLIENTE]
# Tenant ID: [UUID]
# Data de criação: [DATA]

## Acesso ao Sistema
- URL: https://app.executiveai.com
- Email: admin@[cliente].com
- Senha: [GERADA TEMPORÁRIA]

## Evolution API
- URL: https://evolution.api
- API Key: [CRIPTOGRAFADA]
- Instance: cliente-[slug]-whatsapp
- QR Code: [LINK TEMPORÁRIO]

## Supabase
- URL: https://[project].supabase.co
- Anon Key: [PÚBLICA]
- Service Key: [PRIVADA - NÃO COMPARTILHAR]
- Bucket: receipts

## Google Calendar
- Client ID: [OAUTH CLIENT ID]
- Client Secret: [PRIVADO]
- Refresh Token: [GERADO APÓS OAUTH]

## n8n
- Workflow ID: [ID]
- Webhook URL: https://n8n/webhook/[hash]

---
NOTA: Credenciais privadas devem ser criptografadas no banco
e NUNCA enviadas por email/slack sem criptografia.
```

---

## 9. Riscos e Mitigações

### 9.1 Risco: Supabase Free Tier Excedido

**Probabilidade:** Alta (se muitos clientes)  
**Impacto:** Médio (formulários param)

**Sintomas:**
- Erro 429 (Too Many Requests)
- Lentidão nas consultas
- Forms não carregam

**Mitigações:**
1. **Preventivas:**
   - Monitoring de bandwidth diário
   - Alertas em 80% e 95%
   - Cache agressivo (Redis + NodeCache)
   - Paginação sempre habilitada
   - Compressão de dados (JSONB)

2. **Reativas:**
   - Reduzir polling de 2min para 5min
   - Desabilitar sync temporariamente
   - Upgrade para Pro ($25/mês) se recorrente
   - Migrar para self-hosted se >500 clientes

**Alertas mínimos:**
```typescript
// server/lib/limitMonitor.ts
if (supabaseBandwidth > 1.6GB) {
  await sendAlert({
    level: 'warning',
    message: '🟡 Supabase bandwidth at 80%',
    action: 'Consider upgrading or optimizing queries'
  });
}
```

---

### 9.2 Risco: Redis Free Tier Excedido

**Probabilidade:** Média  
**Impacto:** Baixo (fallback para memória)

**Sintomas:**
- Logs "Using memory cache fallback"
- Cache hit rate baixo
- Performance reduzida

**Mitigações:**
1. **Preventivas:**
   - TTL agressivo (5min para dados voláteis)
   - Batch operations (MGET, MSET)
   - Tracking de comandos diários
   - Alertas em 8K comandos/dia

2. **Reativas:**
   - Fallback automático para NodeCache
   - Reduzir TTL de 5min para 2min
   - Desabilitar cache de dados não-críticos
   - Upgrade para Pro ($10/mês) se persistente

**Fallback automático:**
```typescript
// Já implementado em server/lib/cache.ts
if (!redis || commandsToday > 9500) {
  // Auto-switch para memória
  memoryCache.set(key, value, ttl);
}
```

---

### 9.3 Risco: Evolution API Instável

**Probabilidade:** Média (depende do provider)  
**Impacto:** Alto (WhatsApp offline)

**Sintomas:**
- QR code não carrega
- Mensagens não enviam/recebem
- Webhooks não chegam

**Mitigações:**
1. **Preventivas:**
   - Health check a cada 5min
   - Logs de conexão detalhados
   - Retry automático (3x com backoff)
   - Alertas se offline > 15min

2. **Reativas:**
   - Reconectar automaticamente
   - Limpar sessão antiga
   - Gerar novo QR code
   - Notificar cliente sobre downtime

**Health check:**
```typescript
setInterval(async () => {
  const status = await getInstanceStatus(config);
  if (status.state !== 'open') {
    await sendAlert({
      level: 'critical',
      message: '🔴 Evolution API disconnected',
      action: 'Reconnect via QR code'
    });
  }
}, 5 * 60 * 1000); // 5min
```

---

### 9.4 Risco: n8n Workflow Falha

**Probabilidade:** Média  
**Impacto:** Médio (OCR não funciona)

**Sintomas:**
- Arquivos não processados
- Flag `n8n_processed=false` não muda
- Timeout em uploads

**Mitigações:**
1. **Preventivas:**
   - Timeout razoável (30s)
   - Retry em n8n (3x)
   - Logs estruturados
   - Validação de input

2. **Reativas:**
   - Reprocessar arquivos pendentes
   - Upload manual como fallback
   - Alertar cliente sobre falha

**Retry logic:**
```javascript
// n8n workflow
let retries = 0;
const MAX_RETRIES = 3;

while (retries < MAX_RETRIES) {
  try {
    const result = await processOCR(file);
    return result;
  } catch (error) {
    retries++;
    if (retries >= MAX_RETRIES) throw error;
    await sleep(retries * 5000); // Backoff
  }
}
```

---

### 9.5 Risco: Google Calendar Quota Excedida

**Probabilidade:** Baixa  
**Impacto:** Médio (agenda para)

**Sintomas:**
- Erro 429 (Quota exceeded)
- Eventos não sincronizam
- Criação de eventos falha

**Mitigações:**
1. **Preventivas:**
   - Cache de 1h para listar eventos
   - Sync manual (não automática)
   - Batch operations
   - Limit de 100 eventos por request

2. **Reativas:**
   - Aguardar reset de quota (diário)
   - Usar calendário local temporariamente
   - Notificar cliente sobre limitação

**Proteção de quota:**
```typescript
const CALENDAR_RATE_LIMIT = 100; // requests/min

async function listEvents() {
  // Verificar cache primeiro
  const cached = await cache.get('calendar:events');
  if (cached) return cached;
  
  // Buscar do Google Calendar
  const events = await calendar.events.list({ maxResults: 100 });
  
  // Cache de 1h
  await cache.set('calendar:events', events, 3600);
  return events;
}
```

---

### 9.6 Risco: PostgreSQL Crash

**Probabilidade:** Muito Baixa  
**Impacto:** Crítico (app offline)

**Sintomas:**
- Backend não inicia
- Erro "Database connection failed"
- Timeout em todas as queries

**Mitigações:**
1. **Preventivas:**
   - Backups diários automáticos
   - Monitoring de uptime (>99.9%)
   - Connection pooling (pg.Pool)
   - Query timeout (5s)

2. **Reativas:**
   - Restart do banco (se Replit managed)
   - Restore de backup
   - Migrar para Neon/Supabase se recorrente

**Backup automático:**
```bash
#!/bin/bash
# backup.sh - Executar via cron diariamente

pg_dump $DATABASE_URL > backups/db_$(date +%Y%m%d).sql
gzip backups/db_$(date +%Y%m%d).sql

# Manter apenas últimos 7 dias
find backups/ -name "*.sql.gz" -mtime +7 -delete
```

---

### 9.7 Risco: Credenciais Vazadas

**Probabilidade:** Baixa (mas crítica)  
**Impacto:** Crítico (segurança comprometida)

**Sintomas:**
- Acesso não autorizado
- Uso anormal de quotas
- Alerts de segurança

**Mitigações:**
1. **Preventivas:**
   - Criptografia AES-256 em banco
   - Secrets em Replit Secrets (não env)
   - Git ignore para .env
   - Code review obrigatório
   - Rotação periódica (trimestral)

2. **Reativas:**
   - Revogar credenciais imediatamente
   - Gerar novas credenciais
   - Auditar logs de acesso
   - Notificar clientes afetados
   - Implementar MFA

**Auditoria de credenciais:**
```sql
-- Verificar última atualização
SELECT 
  'evolution_api' as service, 
  updated_at,
  EXTRACT(DAY FROM NOW() - updated_at) as days_old
FROM evolution_api_config
UNION ALL
SELECT 
  'supabase', 
  updated_at,
  EXTRACT(DAY FROM NOW() - updated_at)
FROM supabase_config;

-- Alertar se > 90 dias
```

---

## 📝 Notas por Tenant

### Cliente: [NOME]
**Tenant ID:** `________`  
**Data de Criação:** `__/__/____`

**Configurações Específicas:**
- [ ] Supabase próprio? Sim / Não
- [ ] Evolution API dedicado? Sim / Não
- [ ] Google Calendar configurado? Sim / Não
- [ ] n8n workflows customizados? Sim / Não

**Observações:**
```
[Espaço para notas específicas do cliente]
- Formulários customizados: ...
- Integrações extras: ...
- Particularidades: ...
```

**Contatos:**
- Admin: ________________
- Email: ________________
- Telefone: ______________

---

### Cliente: [NOME]
**Tenant ID:** `________`  
**Data de Criação:** `__/__/____`

**Configurações Específicas:**
- [ ] Supabase próprio? Sim / Não
- [ ] Evolution API dedicado? Sim / Não
- [ ] Google Calendar configurado? Sim / Não
- [ ] n8n workflows customizados? Sim / Não

**Observações:**
```
[Espaço para notas específicas do cliente]
```

**Contatos:**
- Admin: ________________
- Email: ________________
- Telefone: ______________

---

## 📚 Apêndice

### A. Glossário

- **Multi-tenant:** Arquitetura onde múltiplos clientes compartilham a mesma infraestrutura
- **RLS:** Row Level Security - segurança em nível de linha no Supabase
- **TTL:** Time To Live - tempo de vida de uma chave em cache
- **OCR:** Optical Character Recognition - reconhecimento de caracteres
- **Webhook:** Callback HTTP para notificação de eventos
- **Polling:** Consulta periódica de uma API
- **Idempotência:** Propriedade de uma operação que pode ser repetida sem efeitos colaterais

### B. Links Úteis

- **Supabase Docs:** https://supabase.com/docs
- **Redis (Upstash) Docs:** https://docs.upstash.com/redis
- **Evolution API Docs:** [verificar com provider]
- **n8n Docs:** https://docs.n8n.io
- **Google Calendar API:** https://developers.google.com/calendar
- **Replit Docs:** https://docs.replit.com
- **PostgreSQL Docs:** https://www.postgresql.org/docs

### C. Histórico de Revisões

| Versão | Data | Autor | Mudanças |
|--------|------|-------|----------|
| 1.0 | 11/11/2025 | Sistema | Versão inicial do playbook |
| | | | |
| | | | |

---

**Fim do Playbook Técnico - ExecutiveAI Pro**

*Última atualização: 11 de Novembro de 2025*
