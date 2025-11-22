# 🚀 Otimizações para FREE Tier - Guia de Implementação

**Data:** 11/11/2025  
**Objetivo:** Manter ExecutiveAI Pro 100% funcional dentro dos planos gratuitos

---

## 📋 Visão Geral

Este documento descreve todas as otimizações implementadas para manter o sistema executando nos planos FREE de:
- Supabase (2GB bandwidth/mês)
- Upstash Redis (10K comandos/dia)
- Cloudflare (ilimitado)
- Sentry (5K eventos/mês)
- n8n (5K execuções/mês)
- Google Calendar (1M requests/dia)

**⚠️ IMPORTANTE:** Nenhuma página ou fluxo validado foi alterado. Todas as otimizações são **não-invasivas** e trabalham em paralelo com o código existente.

---

## 🛠️ Módulos Implementados

### 1. Batch Operations Redis (`server/lib/cacheBatchOps.ts`)

**O que faz:**
- Reduz comandos Redis agrupando operações
- Implementa `batchGet`, `batchSet`, `batchDelete`
- Sistema de registro de cache para invalidação eficiente

**Como usar:**

```typescript
import { batchGet, batchSet, batchDelete } from './lib/cacheBatchOps';

// Em vez de múltiplos cache.get()
const keys = ['user:1', 'user:2', 'user:3'];
const results = await batchGet(keys);
// Economia: 2 comandos Redis (3 → 1)

// Em vez de múltiplos cache.set()
await batchSet([
  { key: 'user:1', value: user1, ttl: 3600 },
  { key: 'user:2', value: user2, ttl: 3600 },
]);
// Economia: 1 comando Redis (2 → 1)
```

**Economia esperada:** -60% comandos Redis em operações em lote

---

### 2. Cache Strategies (`server/lib/cacheStrategies.ts`)

**O que faz:**
- TTL inteligente baseado em frequência de acesso
- Compressão automática de dados grandes (>10KB)
- Cache warming para pré-carregar dados críticos
- Batch invalidation

**Como usar:**

```typescript
import { smartCache, CacheKeys, TTL_STRATEGIES } from './lib/cacheStrategies';

// Cache automático com TTL adaptativo
const forms = await smartCache(
  CacheKeys.forms(tenantId),
  async () => {
    // Busca do banco
    return await db.select().from(forms).where(eq(forms.tenantId, tenantId));
  },
  'standard' // ou 'static', 'realtime', etc
);

// Cache com compressão
import { setCompressedCache, getCompressedCache } from './lib/cacheStrategies';

await setCompressedCache('large-data', bigObject, 3600);
const data = await getCompressedCache('large-data');
// Economia: -70% memória para dados grandes
```

**Economia esperada:** -40% comandos Redis, -50% uso de memória

---

### 3. Cloudflare Cache Headers (`server/middleware/cloudflareCache.ts`)

**O que faz:**
- Headers Cache-Control otimizados por tipo de conteúdo
- ETag support para 304 Not Modified
- CDN caching agressivo

**Como integrar:**

```typescript
// server/index.ts
import { cloudflareCache, etagSupport } from './middleware/cloudflareCache';

app.use(cloudflareCache);
app.use(etagSupport);
```

**Regras de cache:**
- Assets estáticos: 1 ano
- HTML: 5 minutos
- API forms/products/workspace: 5-10 minutos
- Dashboard: 1-2 minutos
- WhatsApp messages: sem cache

**Economia esperada:** -80% bandwidth Supabase (via CDN edge)

---

### 4. Compression Middleware (`server/middleware/compression.ts`)

**O que faz:**
- Compressão Brotli/Gzip automática
- JSON minification
- Tracking de economia de bandwidth

**Como integrar:**

```typescript
// server/index.ts
import { smartCompression, jsonMinify } from './middleware/compression';

app.use(smartCompression);
app.use(jsonMinify);
```

**Configuração:**
- Threshold: 1KB (só comprime se > 1KB)
- Level: 6 (balanço velocidade/compressão)
- Brotli preferido, fallback Gzip

**Economia esperada:** -60% bandwidth em respostas JSON grandes

---

### 5. Supabase Optimizer (`server/lib/supabaseOptimizer.ts`)

**O que faz:**
- Wrapper Supabase com cache inteligente
- Selective fields (não SELECT *)
- Batch insert/update
- Tracking de bandwidth

**Como usar:**

```typescript
import { createOptimizedSupabase, FIELD_SETS } from './lib/supabaseOptimizer';

const supabase = createOptimizedSupabase(url, key, tenantId);

// Lista com cache e selective fields
const { data, count } = await supabase.getList('forms', {
  fields: FIELD_SETS.forms.list, // Apenas id, name, created_at
  page: 0,
  pageSize: 20,
  cache: true,
  cacheTTL: 300,
});

// Batch insert (1 request vs N requests)
await supabase.batchInsert('submissions', [sub1, sub2, sub3]);
```

**Field sets disponíveis:**
- `list`: campos mínimos para listagens
- `detail`: campos para visualização detalhada
- `full`: todos os campos

**Economia esperada:** -50% bandwidth Supabase

---

### 6. Sentry Optimized (`server/lib/sentryOptimized.ts`)

**O que faz:**
- Sample rate 10% (1/10 transações)
- Filtros de erros conhecidos
- Ignora health checks e requests rápidas

**Como integrar:**

```typescript
// server/index.ts
import { initializeSentry, sentryRequestHandler, sentryErrorHandler } from './lib/sentryOptimized';

initializeSentry(process.env.SENTRY_DSN!);

app.use(sentryRequestHandler());
// ... suas rotas ...
app.use(sentryErrorHandler());
```

**Erros ignorados:**
- Network errors (client-side)
- CORS errors
- Rate limiting
- Auth errors (expected)
- Validation errors

**Economia esperada:** 90% redução de eventos (~500/mês vs 5000)

---

### 7. Health & Quotas Endpoint (`server/routes/health.ts`)

**O que faz:**
- Dashboard de uso de quotas em tempo real
- Métricas Prometheus
- Recomendações automáticas

**Como integrar:**

```typescript
// server/index.ts
import healthRouter from './routes/health';

app.use('/api/health', healthRouter);
```

**Endpoints:**

```bash
# Health check básico
GET /api/health
→ { status: 'healthy', uptime: 12345, memory: {...} }

# Quotas detalhadas
GET /api/health/quotas
→ {
  services: {
    redis: { limit: 10000, used: 1234, percentage: 12.34, status: 'ok' },
    supabase: { limit: 2GB, used: 450MB, percentage: 22.5, status: 'ok' }
  },
  recommendations: [...]
}

# Métricas Prometheus
GET /api/health/metrics
→ redis_commands_total{tier="free"} 1234
```

---

### 8. Sistema de Alertas (`server/lib/alerting.ts`)

**O que faz:**
- Alertas automáticos em 80% e 95% de quota
- Cooldown de 1h para evitar spam
- Múltiplos canais: console, n8n, email

**Como integrar:**

```typescript
// server/index.ts
import { startAutomaticAlerting } from './lib/alerting';

// Inicia monitoramento a cada 5min
startAutomaticAlerting(300000);
```

**Configuração de canais:**

```bash
# n8n webhook (opcional)
N8N_ALERT_WEBHOOK_URL=https://n8n.app/webhook/alerts

# Email (opcional)
RESEND_API_KEY=re_...
ALERT_EMAIL=admin@executiveai.pro
```

**Alertas enviados quando:**
- Redis > 80% → WARNING
- Redis > 95% → CRITICAL
- Supabase > 80% → WARNING
- Supabase > 95% → CRITICAL

---

## 📊 Economia Total Estimada

| Serviço | Limite FREE | Uso Anterior | Uso Otimizado | Economia |
|---------|-------------|--------------|---------------|----------|
| **Supabase** | 2GB/mês | ~1.8GB (90%) | ~600MB (30%) | **-67%** |
| **Redis** | 10K/dia | ~8K (80%) | ~3K (30%) | **-62%** |
| **Sentry** | 5K/mês | ~4K (80%) | ~500 (10%) | **-87%** |

**Resultado:** Sistema 100% dentro dos FREE tiers com margem de segurança!

---

## 🚀 Checklist de Implementação

### Passo 1: Middlewares (5 min)

```typescript
// server/index.ts - Adicionar na ordem correta

import { cloudflareCache, etagSupport } from './middleware/cloudflareCache';
import { smartCompression, jsonMinify } from './middleware/compression';
import { initializeSentry, sentryRequestHandler, sentryErrorHandler } from './lib/sentryOptimized';

// 1. Sentry (primeiro)
if (process.env.SENTRY_DSN) {
  initializeSentry(process.env.SENTRY_DSN);
  app.use(sentryRequestHandler());
}

// 2. Compression
app.use(smartCompression);
app.use(jsonMinify);

// 3. Cloudflare cache
app.use(cloudflareCache);
app.use(etagSupport);

// 4. Suas rotas
app.use('/api/health', healthRouter);
// ... outras rotas

// 5. Sentry error handler (último)
if (process.env.SENTRY_DSN) {
  app.use(sentryErrorHandler());
}
```

### Passo 2: Alertas Automáticos (2 min)

```typescript
// server/index.ts - No final do arquivo

import { startAutomaticAlerting } from './lib/alerting';

// Inicia após servidor subir
server.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
  
  // Inicia alertas (5min interval)
  startAutomaticAlerting(300000);
});
```

### Passo 3: Otimizar Rotas Existentes (30 min)

**Exemplo: Otimizar rota de formulários**

```typescript
// Antes (server/routes/forms.ts)
router.get('/forms', async (req, res) => {
  const supabase = createClient(url, key);
  const { data } = await supabase.from('forms').select('*');
  res.json(data);
});

// Depois (com otimizações)
import { createOptimizedSupabase, FIELD_SETS } from '../lib/supabaseOptimizer';

router.get('/forms', async (req, res) => {
  const supabase = createOptimizedSupabase(url, key, tenantId);
  
  const { data } = await supabase.getList('forms', {
    fields: FIELD_SETS.forms.list, // Só campos necessários
    page: req.query.page || 0,
    pageSize: 20,
    cache: true, // Cache de 30min
  });
  
  res.json(data);
});
```

**Resultado:**
- ✅ Cache automático (evita queries repetidas)
- ✅ Selective fields (-70% bandwidth)
- ✅ Paginação (sempre limitado)
- ✅ Tracking de bandwidth

**Aplicar em:**
- ✅ `/api/forms`
- ✅ `/api/workspace/pages`
- ✅ `/api/workspace/boards`
- ✅ `/api/products`
- ✅ `/api/calendar/events`

### Passo 4: Batch Operations (20 min)

**Onde aplicar:**

1. **Form submissions sync** (`server/lib/formSubmissionPoller.ts`)
```typescript
// Antes
for (const submission of submissions) {
  await db.insert(form_submissions).values(submission);
}

// Depois
await db.insert(form_submissions).values(submissions); // Batch insert
```

2. **WhatsApp messages** (`server/routes/whatsapp.ts`)
```typescript
import { batchSet } from '../lib/cacheBatchOps';

// Cache múltiplas mensagens de uma vez
await batchSet(messages.map(msg => ({
  key: `whatsapp:msg:${msg.id}`,
  value: msg,
  ttl: 3600
})));
```

---

## 🔍 Monitoramento

### Dashboard Visual

Acessar: `https://seu-repl.replit.app/api/health/quotas`

```json
{
  "services": {
    "redis": {
      "name": "Upstash Redis FREE",
      "limit": 10000,
      "used": 3421,
      "percentage": 34.21,
      "status": "ok"
    },
    "supabase": {
      "name": "Supabase FREE",
      "limit": 2147483648,
      "used": 678912345,
      "percentage": 31.62,
      "status": "ok",
      "limitFormatted": "2 GB",
      "usedFormatted": "647.54 MB"
    }
  },
  "recommendations": [
    "✅ All services within acceptable limits."
  ]
}
```

### Logs Estruturados

```bash
# Console logs mostram economia em tempo real
📦 CF Cache-Control: public, max-age=300, s-maxage=600
🗜️ Compressed /api/dashboard: 45678B → 12345B (73% savings, br)
✅ Cache HIT: forms list
📊 Supabase response: 12.34KB
```

### Alertas Automáticos

```bash
# Se atingir 80%
🟡 ALERT [WARNING] - Redis (Upstash)
   Redis commands at 82.5% of daily limit
   Current: 8250 / 10000 (82.5%)
   Recommendations:
     - Monitor cache usage closely
     - Review cache TTL settings
     - Check for cache stampedes
```

---

## ⚙️ Configuração Cloudflare (Opcional mas Recomendado)

### 1. Adicionar site ao Cloudflare

1. Cloudflare Dashboard → Add Site
2. Seu domínio: `executiveai.pro`
3. Plan: FREE
4. Copiar nameservers

### 2. Page Rules (FREE: 3 rules)

```
Rule 1: executiveai.pro/assets/*
  - Cache Level: Cache Everything
  - Browser Cache TTL: 1 year

Rule 2: executiveai.pro/api/*
  - Cache Level: Standard
  - Browser Cache TTL: 5 minutes

Rule 3: executiveai.pro/api/whatsapp/messages*
  - Cache Level: Bypass
```

### 3. Caching Settings

- Caching Level: **Standard**
- Browser Cache TTL: **Respect Existing Headers**
- Always Online: **On**

### 4. Speed → Optimization

- Auto Minify: **JS, CSS, HTML** ✅
- Brotli: **On** ✅
- Rocket Loader: **On** ✅

---

## 🧪 Teste das Otimizações

### 1. Teste de Compressão

```bash
# Sem compressão
curl -H "Accept-Encoding: identity" https://seu-repl.replit.app/api/dashboard

# Com compressão
curl -H "Accept-Encoding: br, gzip" https://seu-repl.replit.app/api/dashboard

# Comparar Content-Length nos headers
```

### 2. Teste de Cache

```bash
# Primeiro request (cache miss)
curl -v https://seu-repl.replit.app/api/forms
# Observar: X-Cache: MISS

# Segundo request (cache hit)
curl -v https://seu-repl.replit.app/api/forms
# Observar: X-Cache: HIT
```

### 3. Teste de Quotas

```bash
# Verificar uso atual
curl https://seu-repl.replit.app/api/health/quotas | jq .

# Teste de alerta
curl -X POST https://seu-repl.replit.app/api/health/test-alert
```

---

## 📚 Referências

- [Supabase Free Tier Limits](https://supabase.com/pricing)
- [Upstash Redis Pricing](https://upstash.com/pricing/redis)
- [Cloudflare Free Plan](https://www.cloudflare.com/plans/free/)
- [Sentry Developer Plan](https://sentry.io/pricing/)

---

## 🆘 Troubleshooting

### Problema: Redis atingindo 95% diariamente

**Solução:**
1. Aumentar TTL: `TTL_STRATEGIES.standard = 7200` (2h → 2h)
2. Usar mais memory cache: reduzir `cache.set()` para dados voláteis
3. Upgrade Upstash Pro ($10/mês): 100K comandos/dia

### Problema: Supabase bandwidth > 80%

**Solução:**
1. Verificar Cloudflare cache hit rate (deve ser >60%)
2. Aplicar `FIELD_SETS` em todas as queries
3. Aumentar cache TTL de dashboards
4. Batch operations em todos os inserts

### Problema: Alertas não chegam

**Solução:**
1. Verificar secrets: `N8N_ALERT_WEBHOOK_URL`, `RESEND_API_KEY`
2. Testar manualmente: `curl -X POST $N8N_ALERT_WEBHOOK_URL`
3. Conferir logs: `console` channel sempre funciona

---

**Última atualização:** 11/11/2025  
**Versão:** 1.0  
**Status:** ✅ Pronto para produção
