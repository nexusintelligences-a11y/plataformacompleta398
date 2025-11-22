# 📊 Arquitetura Completa do Supabase - ExecutiveAI Pro

**Documento Técnico Completo**  
**Data:** 13 de Novembro de 2025  
**Objetivo:** Documentar toda arquitetura Supabase e plano de migração de Secrets para Configurações

---

## 📋 Índice

1. [Visão Geral](#visão-geral)
2. [Configuração Atual (Secrets)](#configuração-atual-secrets)
3. [Tabelas do Supabase (12 tabelas)](#tabelas-do-supabase-12-tabelas)
4. [Arquivos de Conexão](#arquivos-de-conexão)
5. [Fluxo de Dados](#fluxo-de-dados)
6. [Migração: Secrets → Configurações](#migração-secrets--configurações)
7. [Código de Referência](#código-de-referência)

---

## 🎯 Visão Geral

### Como Funciona Atualmente

O sistema **ExecutiveAI Pro** usa Supabase como banco de dados externo para 12 tabelas específicas, organizadas em 5 módulos:

- ✅ **Workspace** (3 tabelas)
- ✅ **Formulários** (2 tabelas)  
- ✅ **Produto** (5 tabelas)
- ✅ **Faturamento** (1 tabela)
- ✅ **Dashboard** (1 tabela)

### Dual Database Architecture

```
┌──────────────────────────────────────────────────────────┐
│                   ExecutiveAI Pro                         │
├──────────────────────────────────────────────────────────┤
│                                                            │
│  PostgreSQL Local (Replit)         Supabase (Externo)    │
│  ┌────────────────────┐            ┌──────────────────┐  │
│  │ • Configurações    │            │ • Workspace      │  │
│  │ • Usuários         │            │ • Formulários    │  │
│  │ • Autenticação     │            │ • Produto        │  │
│  │ • WhatsApp Labels  │            │ • Faturamento    │  │
│  │ • Credenciais      │            │ • Dashboard      │  │
│  │ • Leads            │            │                  │  │
│  └────────────────────┘            └──────────────────┘  │
│          ↑                                  ↑             │
│          └──────────── Ambos usados ───────┘             │
└──────────────────────────────────────────────────────────┘
```

---

## 🔐 Configuração Atual (Secrets)

### Secrets do Replit

Atualmente, o Supabase é configurado através de 2 secrets no Replit:

```bash
REACT_APP_SUPABASE_URL=https://axrvyrpefpntacuibyds.supabase.co
REACT_APP_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Ordem de Prioridade

O sistema busca credenciais nesta ordem:

1. **Secrets diretos**: `SUPABASE_URL` e `SUPABASE_ANON_KEY`
2. **Secrets com prefixo**: `REACT_APP_SUPABASE_URL` e `REACT_APP_SUPABASE_ANON_KEY` ← **ATUAL**
3. **Banco de dados**: Tabela `app_settings` (supabaseUrl, supabaseAnonKey)
4. **Fallback**: PostgreSQL local apenas

**Arquivo:** `server/lib/supabaseClient.ts` (linhas 59-75)

---

## 📊 Tabelas do Supabase (12 tabelas)

### 1. Workspace (3 tabelas)

#### `workspace_pages`
- **Descrição**: Páginas do workspace estilo Notion
- **Campos principais**: `id`, `title`, `icon`, `blocks` (JSONB), `parent_id`, `order`
- **Uso**: Armazena páginas criadas pelo usuário no módulo Workspace
- **Arquivo backend**: `server/routes/workspace.ts`
- **Arquivo frontend**: `src/stores/notionStore.ts`

#### `workspace_databases`
- **Descrição**: Databases do workspace (tabelas personalizadas)
- **Campos principais**: `id`, `name`, `schema` (JSONB), `data` (JSONB), `page_id`
- **Uso**: Databases criados dentro das páginas do workspace
- **Arquivo backend**: `server/routes/workspace.ts`

#### `workspace_boards`
- **Descrição**: Kanban boards do workspace
- **Campos principais**: `id`, `name`, `columns` (JSONB), `cards` (JSONB), `page_id`
- **Uso**: Boards estilo Trello dentro do workspace
- **Arquivo backend**: `server/routes/workspace.ts`

---

### 2. Formulários (2 tabelas)

#### `forms`
- **Descrição**: Definições de formulários personalizados
- **Campos principais**: `id`, `name`, `config` (JSONB), `active`, `created_at`
- **Uso**: Estrutura dos formulários criados pelo usuário
- **Arquivo backend**: `server/routes/formularios-platform.ts`
- **Arquivo frontend**: `src/features/formularios-platform/`

#### `form_submissions`
- **Descrição**: Respostas enviadas aos formulários
- **Campos principais**: `id`, `form_id`, `data` (JSONB), `status`, `phone`, `submitted_at`
- **Uso**: Armazena todas as respostas dos formulários
- **Sistema de Sincronização**: ✅ Auto-sync a cada 2 minutos
- **Arquivo backend**: `server/lib/formSubmissionPoller.ts`
- **Integração WhatsApp**: Cria etiquetas automáticas baseadas no status

**Fluxo de Sincronização:**
```
Supabase (form_submissions)
       ↓ Polling (2 min)
PostgreSQL Local (leads)
       ↓ Processamento
WhatsApp Labels (etiquetas coloridas)
```

---

### 3. Produto (5 tabelas)

#### `products`
- **Descrição**: Catálogo de produtos
- **Campos principais**: `id`, `name`, `description`, `price`, `category_id`, `image_url`
- **Uso**: Gestão de produtos da empresa
- **Arquivo backend**: `server/routes/formularios-complete.ts`
- **Arquivo frontend**: `src/features/produto/hooks/useProducts.ts`

#### `suppliers`
- **Descrição**: Cadastro de fornecedores
- **Campos principais**: `id`, `name`, `contact`, `email`, `phone`
- **Uso**: Gestão de fornecedores
- **Arquivo frontend**: `src/features/produto/hooks/useSuppliers.ts`

#### `resellers`
- **Descrição**: Cadastro de revendedores
- **Campos principais**: `id`, `name`, `contact`, `email`, `phone`, `commission`
- **Uso**: Gestão de parceiros de revenda
- **Arquivo frontend**: `src/features/produto/hooks/useResellers.ts`

#### `categories`
- **Descrição**: Categorias de produtos
- **Campos principais**: `id`, `name`, `description`, `parent_id`
- **Uso**: Organização hierárquica de produtos
- **Arquivo frontend**: `src/features/produto/hooks/useCategories.ts`

#### `print_queue`
- **Descrição**: Fila de impressão de etiquetas/documentos
- **Campos principais**: `id`, `type`, `data` (JSONB), `status`, `printed_at`
- **Uso**: Gerencia impressões de etiquetas de produtos
- **Arquivo frontend**: `src/features/produto/hooks/usePrintQueue.ts`

---

### 4. Faturamento (1 tabela)

#### `files`
- **Descrição**: Arquivos e anexos do sistema
- **Campos principais**: `id`, `file_name`, `file_url`, `file_size`, `category`, `amount`, `date`
- **Uso**: Armazena documentos, comprovantes, notas fiscais
- **Storage**: Supabase Storage (bucket: `receipts`)
- **Arquivo backend**: `server/routes/billing.ts`, `server/helpers/supabaseFiles.ts`
- **Arquivo frontend**: `src/hooks/billing/useSupabaseFiles.ts`

**Upload Flow:**
```
Frontend Upload
       ↓
Supabase Storage (arquivo)
       ↓
Supabase DB (metadados)
       ↓
N8N Webhook (OCR opcional)
       ↓
PostgreSQL Local (cache)
```

---

### 5. Dashboard (1 tabela)

#### `dashboard_completo_v5_base`
- **Descrição**: Dados agregados do dashboard executivo (legacy)
- **Campos principais**: `idx`, `telefone`, `nome_completo`, `email_principal`, `status_atendimento`
- **Uso**: Métricas e analytics do dashboard
- **Arquivo backend**: `server/routes/dashboard.ts`
- **Arquivo frontend**: `src/features/executive-dashboard/ExecutiveDashboard.tsx`

---

## 📂 Arquivos de Conexão

### Backend (Servidor)

#### Arquivos Core de Conexão

1. **`server/lib/supabaseClient.ts`** ⭐ PRINCIPAL
   - Função `getSupabaseClient()`: Cliente dinâmico do Supabase
   - Ordem: Parâmetros → Banco → Secrets → null
   - Cache de cliente para performance
   - **Linhas importantes**: 20-96

2. **`server/lib/supabaseAutoConnect.ts`** ⭐ AUTO-CONNECT
   - Função `autoConnectSupabase()`: Conexão automática no startup
   - Testa todas as 12 tabelas
   - Gera relatório de status
   - **Linhas importantes**: 132-235

3. **`server/lib/supabaseTablesVerification.ts`**
   - Função `verifySupabaseTables()`: Verificação de saúde
   - Lista `SUPABASE_TABLES`: Mapa de todas as tabelas
   - **Linhas importantes**: 6-23, 46-148

4. **`server/lib/multiTenantSupabase.ts`**
   - Função `getDynamicSupabaseClient()`: Supabase multi-tenant
   - Suporte a múltiplos clientes
   - **Uso**: Workspace, Dashboard

5. **`server/config/supabaseOwner.ts`**
   - Cliente Supabase do "owner" (autenticação centralizada)
   - Usado para multi-tenant auth (opcional)
   - **Variáveis**: `SUPABASE_OWNER_URL`, `SUPABASE_OWNER_SERVICE_KEY`

#### Arquivos de Integração por Módulo

**Workspace:**
- `server/routes/workspace.ts` (linhas 1-1326)
  - Função `workspaceRoutes.post('/save')`: Salva páginas/boards/databases
  - Função `workspaceRoutes.get('/load')`: Carrega estado do workspace

**Formulários:**
- `server/routes/formularios-platform.ts`
- `server/routes/formularios-complete.ts`
- `server/formularios/services/leadSync.ts` ⭐ SYNC DE LEADS
  - Função `syncLeadFromSubmission()`: Sincroniza form_submissions → leads

**Produto:**
- `server/routes/formularios-complete.ts` (produtos, suppliers, resellers)

**Faturamento:**
- `server/routes/billing.ts`
- `server/helpers/supabaseFiles.ts`
  - Função `uploadToSupabase()`: Upload de arquivos

**Dashboard:**
- `server/routes/dashboard.ts`
  - Função `getDashboardDataFromSupabase()`: Busca dados do dashboard

#### Arquivos de Sincronização

- **`server/lib/formSubmissionPoller.ts`** ⭐ POLLING
  - Classe `FormSubmissionPoller`: Sincroniza form_submissions a cada 2 min
  - Background job que busca novos formulários
  - **Linhas importantes**: 1-200

- **`server/index.ts`** (linhas 195-210)
  - Inicializa auto-connect do Supabase
  - Inicia sincronização automática

### Frontend (Cliente)

#### Arquivos Core

1. **`src/lib/supabase.ts`** ⭐ CLIENTE FRONTEND
   - Cria cliente Supabase no frontend
   - Usa `import.meta.env.REACT_APP_SUPABASE_URL`
   - **Uso**: Workspace, Formulários, Produto

2. **`src/features/formularios-platform/integrations/supabase/client.ts`**
   - Cliente Supabase específico para formulários
   - Context-aware (usa contexto do React)

#### Hooks e Stores

**Workspace:**
- `src/stores/notionStore.ts` - Zustand store para workspace
  - Gerencia estado de páginas/boards/databases
  - Sincroniza com Supabase via API

**Formulários:**
- `src/features/formularios-platform/contexts/SupabaseConfigContext.tsx`
  - Context Provider para config do Supabase

**Produto:**
- `src/features/produto/hooks/useProducts.ts`
- `src/features/produto/hooks/useSuppliers.ts`
- `src/features/produto/hooks/useResellers.ts`
- `src/features/produto/hooks/useCategories.ts`
- `src/features/produto/hooks/usePrintQueue.ts`

**Faturamento:**
- `src/hooks/billing/useSupabaseFiles.ts`
- `src/hooks/useSupabaseFiles.ts`

---

## 🔄 Fluxo de Dados

### 1. Inicialização do Servidor

```
1. server/index.ts inicia
       ↓
2. Carrega credenciais (credentialsManager.ts)
       ↓
3. Valida Secrets (REACT_APP_SUPABASE_URL, REACT_APP_SUPABASE_ANON_KEY)
       ↓
4. Auto-connect (supabaseAutoConnect.ts)
       ↓
5. Testa 12 tabelas (workspace_pages, forms, products, etc)
       ↓
6. Gera relatório de status
       ↓
7. Inicia polling de form_submissions (a cada 2 min)
       ↓
8. Sistema pronto ✅
```

### 2. Requisição Frontend → Supabase

**Exemplo: Salvar página do Workspace**

```
Frontend (notionStore.ts)
       ↓ API POST /api/workspace/save
Backend (workspace.ts)
       ↓ getDynamicSupabaseClient()
supabaseClient.ts
       ↓ Busca credenciais (ordem: params → DB → secrets)
Supabase Cloud
       ↓ INSERT/UPDATE workspace_pages
✅ Página salva
```

### 3. Sincronização de Formulários

**Fluxo Automático a cada 2 minutos:**

```
Supabase (form_submissions)
       ↓ Polling via API
formSubmissionPoller.ts
       ↓ Detecta novos/atualizados
leadSync.ts
       ↓ Enriquece dados (telefone, status, pontuação)
PostgreSQL Local (leads)
       ↓ Cria/atualiza lead
WhatsApp Labels (whatsapp_labels)
       ↓ Aplica etiqueta baseada em status
✅ Lead sincronizado com etiqueta
```

---

## 🚀 Migração: Secrets → Configurações

### Objetivo

Migrar as credenciais do Supabase dos **Replit Secrets** para a **tabela `app_settings`** no PostgreSQL local, permitindo configuração via UI.

### Tabela Destino: `app_settings`

```typescript
// shared/db-schema.ts (linhas 554-564)
export const appSettings = pgTable("app_settings", {
  id: uuid("id").primaryKey().default(sql`gen_random_uuid()`),
  companyName: text("company_name"),
  companySlug: text("company_slug"),
  supabaseUrl: text("supabase_url"),      // ← AQUI
  supabaseAnonKey: text("supabase_anon_key"), // ← AQUI
  redisCommandsToday: integer("redis_commands_today").default(0),
  redisCommandsDate: date("redis_commands_date"),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow(),
});
```

### Como Funciona Atualmente

O sistema **JÁ suporta** buscar credenciais do banco!

**Arquivo:** `server/lib/supabaseClient.ts` (linhas 49-75)

```typescript
// Ordem de prioridade:
// 1. Headers/params (para multi-tenant)
// 2. Banco de dados (app_settings) ← JÁ FUNCIONA!
// 3. Secrets (REACT_APP_SUPABASE_URL)
// 4. null (fallback)

const settings = await db.select().from(appSettings).limit(1);

if (!settings || settings.length === 0 || 
    !settings[0].supabaseUrl || 
    !settings[0].supabaseAnonKey) {
  // FALLBACK para Secrets
  dbUrl = process.env.REACT_APP_SUPABASE_URL;
  dbKey = process.env.REACT_APP_SUPABASE_ANON_KEY;
} else {
  // USA BANCO ✅
  dbUrl = settings[0].supabaseUrl;
  dbKey = settings[0].supabaseAnonKey;
}
```

### Passo a Passo da Migração

#### 1. Criar UI de Configuração

**Arquivo a criar:** `src/pages/SupabaseConfig.tsx`

```typescript
import { useState, useEffect } from 'react';
import { useToast } from '@/hooks/use-toast';

export function SupabaseConfigPage() {
  const [url, setUrl] = useState('');
  const [anonKey, setAnonKey] = useState('');
  const [loading, setLoading] = useState(false);
  const { toast } = useToast();

  // Carregar configuração atual
  useEffect(() => {
    fetch('/api/config/supabase')
      .then(res => res.json())
      .then(data => {
        if (data.configured) {
          setUrl(data.url || '');
          setAnonKey(data.anonKey || '');
        }
      });
  }, []);

  const handleSave = async () => {
    setLoading(true);
    try {
      const res = await fetch('/api/config/supabase', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ supabaseUrl: url, supabaseAnonKey: anonKey })
      });
      
      if (res.ok) {
        toast({ title: 'Configuração salva!', variant: 'default' });
      } else {
        toast({ title: 'Erro ao salvar', variant: 'destructive' });
      }
    } catch (error) {
      toast({ title: 'Erro de conexão', variant: 'destructive' });
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="p-6">
      <h1 className="text-2xl font-bold mb-6">Configuração do Supabase</h1>
      
      <div className="space-y-4 max-w-2xl">
        <div>
          <label className="block text-sm font-medium mb-2">
            Supabase URL
          </label>
          <input
            type="text"
            value={url}
            onChange={(e) => setUrl(e.target.value)}
            placeholder="https://xxx.supabase.co"
            className="w-full px-3 py-2 border rounded-md"
          />
        </div>
        
        <div>
          <label className="block text-sm font-medium mb-2">
            Anon Key
          </label>
          <input
            type="password"
            value={anonKey}
            onChange={(e) => setAnonKey(e.target.value)}
            placeholder="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
            className="w-full px-3 py-2 border rounded-md"
          />
        </div>
        
        <button
          onClick={handleSave}
          disabled={loading}
          className="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50"
        >
          {loading ? 'Salvando...' : 'Salvar Configuração'}
        </button>
      </div>
    </div>
  );
}
```

#### 2. Criar Endpoint de Configuração

**Arquivo a modificar:** `server/routes/config.ts`

Adicionar após linha 225:

```typescript
// ===== SUPABASE CONFIGURATION =====

app.get("/api/config/supabase", async (req, res) => {
  try {
    const settings = await db.select().from(appSettings).limit(1);
    
    if (settings[0] && settings[0].supabaseUrl && settings[0].supabaseAnonKey) {
      return res.json({
        configured: true,
        url: settings[0].supabaseUrl,
        // NÃO retornar a chave completa por segurança
        anonKey: settings[0].supabaseAnonKey.substring(0, 20) + '...',
        createdAt: settings[0].createdAt,
        updatedAt: settings[0].updatedAt,
      });
    }
    
    // Fallback para secrets
    const urlFromEnv = process.env.REACT_APP_SUPABASE_URL;
    if (urlFromEnv) {
      return res.json({
        configured: true,
        url: urlFromEnv,
        source: 'secrets',
        message: 'Configurado via Secrets (migre para o banco)'
      });
    }
    
    return res.json({ configured: false });
  } catch (error) {
    console.error("Erro ao buscar configuração do Supabase:", error);
    return res.status(500).json({ error: "Erro ao buscar configuração" });
  }
});

app.post("/api/config/supabase", authenticateConfig, async (req, res) => {
  try {
    const { supabaseUrl, supabaseAnonKey } = req.body;
    
    if (!supabaseUrl || !supabaseAnonKey) {
      return res.status(400).json({
        error: "supabaseUrl e supabaseAnonKey são obrigatórios"
      });
    }
    
    // Validar formato
    if (!supabaseUrl.startsWith('http')) {
      return res.status(400).json({
        error: "URL inválida - deve começar com http:// ou https://"
      });
    }
    
    const settings = await db.select().from(appSettings).limit(1);
    
    if (settings[0]) {
      // Atualizar
      await db
        .update(appSettings)
        .set({
          supabaseUrl,
          supabaseAnonKey,
          updatedAt: new Date(),
        })
        .where(eq(appSettings.id, settings[0].id));
      
      // Limpar cache do cliente Supabase
      const { clearSupabaseCache } = await import('../lib/supabaseClient');
      clearSupabaseCache();
      
      console.log("✅ Configuração do Supabase atualizada");
      return res.json({
        success: true,
        message: "Credenciais atualizadas com sucesso"
      });
    } else {
      // Criar
      await db.insert(appSettings).values({
        supabaseUrl,
        supabaseAnonKey,
      });
      
      console.log("✅ Configuração do Supabase criada");
      return res.json({
        success: true,
        message: "Credenciais salvas com sucesso"
      });
    }
  } catch (error) {
    console.error("Erro ao salvar configuração do Supabase:", error);
    return res.status(500).json({
      error: "Erro ao salvar configuração",
      message: error instanceof Error ? error.message : "Erro desconhecido"
    });
  }
});
```

#### 3. Testar Migração

**Passo 1:** Acessar UI de configuração (`/supabase-config`)

**Passo 2:** Inserir credenciais:
```
URL: https://axrvyrpefpntacuibyds.supabase.co
Anon Key: [sua chave atual dos Secrets]
```

**Passo 3:** Salvar

**Passo 4:** Verificar logs:
```
✅ [SUPABASE] Usando credenciais do banco de dados
✅ [SUPABASE] Cliente criado com sucesso
```

**Passo 5:** Remover secrets (após confirmar que funciona):
```bash
# NÃO remova ainda - mantenha como fallback
# REACT_APP_SUPABASE_URL (deletar)
# REACT_APP_SUPABASE_ANON_KEY (deletar)
```

#### 4. Atualizar Documentação

Atualizar `replit.md` para refletir a nova configuração:

```markdown
### Configuração do Supabase

✅ **Via UI (Recomendado):**
- Acesse: `/configuracoes` → Supabase
- Configure: URL e Anon Key
- Salvo em: `app_settings` (PostgreSQL local)

⚠️ **Via Secrets (Fallback):**
- `REACT_APP_SUPABASE_URL`
- `REACT_APP_SUPABASE_ANON_KEY`
```

---

## 📝 Código de Referência

### Como Buscar Cliente Supabase

```typescript
import { getSupabaseClient } from '@/server/lib/supabaseClient';

// Em qualquer rota
async function minhaRota(req, res) {
  const supabase = await getSupabaseClient();
  
  if (!supabase) {
    return res.status(400).json({ 
      error: 'Supabase não configurado' 
    });
  }
  
  // Usar normalmente
  const { data, error } = await supabase
    .from('workspace_pages')
    .select('*');
    
  // ...
}
```

### Como Limpar Cache (após atualizar credenciais)

```typescript
import { clearSupabaseCache } from '@/server/lib/supabaseClient';

// Após salvar novas credenciais
clearSupabaseCache();
```

### Como Verificar Todas as Tabelas

```typescript
import { verifySupabaseTables, formatVerificationResult } from '@/server/lib/supabaseTablesVerification';

const result = await verifySupabaseTables();
console.log(formatVerificationResult(result));

// Output:
// ✅ WORKSPACE (3/3):
//   ✅ workspace_pages OK
//   ✅ workspace_databases OK
//   ✅ workspace_boards OK
// ...
```

---

## ✅ Checklist de Migração

- [ ] 1. Criar página de configuração Supabase (`src/pages/SupabaseConfig.tsx`)
- [ ] 2. Adicionar endpoints em `server/routes/config.ts`
- [ ] 3. Adicionar link no menu de configurações
- [ ] 4. Testar salvamento via UI
- [ ] 5. Verificar logs do servidor (deve usar "banco de dados")
- [ ] 6. Testar todas as 12 tabelas funcionando
- [ ] 7. Documentar em `replit.md`
- [ ] 8. (Opcional) Remover secrets após confirmação

---

## 🔍 Troubleshooting

### Problema: "Supabase não configurado"

**Causa:** Nem secrets nem banco têm credenciais

**Solução:**
1. Verificar secrets: `env | grep SUPABASE`
2. Verificar banco: `SELECT * FROM app_settings;`
3. Configurar via UI ou secrets

### Problema: "Connection timeout"

**Causa:** URL ou chave incorreta

**Solução:**
1. Validar URL: `https://xxx.supabase.co` (formato correto)
2. Validar chave: JWT válida (não service_role em produção)
3. Testar manualmente:
```bash
curl https://xxx.supabase.co/rest/v1/workspace_pages \
  -H "apikey: <sua-chave>"
```

### Problema: "Table not found"

**Causa:** Tabela não criada no Supabase

**Solução:**
1. Acessar: https://app.supabase.com
2. SQL Editor → Executar: `supabase-complete-schema.sql`
3. Reiniciar servidor

---

## 📞 Suporte

**Login de Teste:**
- Email: daviemericko@gmail.com
- Senha: 123456

**Links Úteis:**
- [Supabase Dashboard](https://app.supabase.com)
- [Schema SQL](./supabase-complete-schema.sql)
- [Documentação Completa](./DOCUMENTATION.md)

---

**Status:** ✅ Pronto para Migração  
**Última Atualização:** 13 de Novembro de 2025  
**Autor:** Agente Replit
