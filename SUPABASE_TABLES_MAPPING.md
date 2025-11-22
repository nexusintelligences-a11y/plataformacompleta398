# Mapeamento Completo de Tabelas Supabase

Este documento mapeia todas as tabelas do Supabase utilizadas pela aplicação e suas relações com cada página/módulo.

## 📊 Resumo Executivo

**Total de Tabelas:** 12 tabelas principais
**Status dos Secrets:** ✅ REACT_APP_SUPABASE_URL e REACT_APP_SUPABASE_ANON_KEY configurados

---

## 🗂️ Tabelas por Módulo

### 1️⃣ **WORKSPACE** (Módulo Notion-style)
📍 **Localização do código:** `server/routes/workspace.ts`

| Tabela | Uso | Operações |
|--------|-----|-----------|
| `workspace_pages` | Armazena páginas do workspace (tipo Notion) | CREATE, READ, UPDATE, DELETE |
| `workspace_databases` | Armazena databases do workspace | CREATE, READ, UPDATE, DELETE |
| `workspace_boards` | Armazena boards Kanban do workspace | CREATE, READ, UPDATE, DELETE |

**Campos principais:**
- `workspace_pages`: id, title, icon, parent_id, blocks (JSONB), databases (JSONB), created_at, updated_at, tenant_id, client_id
- `workspace_databases`: id, name, properties (JSONB), items (JSONB), created_at, updated_at, tenant_id, client_id  
- `workspace_boards`: id, name, columns (JSONB), created_at, updated_at, tenant_id, client_id

---

### 2️⃣ **FORMULÁRIOS** (Plataforma de Forms)
📍 **Localização do código:** `server/formularios/routes.ts`, `server/routes/formularios-complete.ts`

| Tabela | Uso | Operações |
|--------|-----|-----------|
| `forms` | Armazena templates de formulários | CREATE, READ, UPDATE, DELETE |
| `form_submissions` | Armazena submissões/respostas dos formulários | CREATE, READ, UPDATE |

**Campos principais:**
- `forms`: id, name, description, fields (JSONB), settings (JSONB), created_at, updated_at
- `form_submissions`: id, form_id, contact_name, contact_email, contact_phone, responses (JSONB), total_score, passed, created_at

**Integração especial:**
- Sincronização automática com PostgreSQL local via `leadSyncService`
- Ao iniciar o servidor, busca todas as `form_submissions` e sincroniza com a tabela local `kanban_leads`

---

### 3️⃣ **PRODUTO** (Gestão de Produtos e Estoque)
📍 **Localização do código:** `src/features/produto/hooks/`

| Tabela | Uso | Operações |
|--------|-----|-----------|
| `products` | Catálogo de produtos | CREATE, READ, UPDATE, DELETE |
| `suppliers` | Gestão de fornecedores | CREATE, READ, UPDATE, DELETE |
| `resellers` | Gestão de revendedores | CREATE, READ, UPDATE, DELETE |
| `categories` | Categorias de produtos | CREATE, READ, UPDATE, DELETE |
| `print_queue` | Fila de impressão de etiquetas | CREATE, READ, DELETE |

**Campos principais:**
- `products`: id, image, barcode, reference, description, number, color, category, subcategory, price, stock, supplier, weight, created_at
- `suppliers`: id, nome, cpf_cnpj, razao_social, email, telefone, cidade, uf, endereco
- `resellers`: id, nome, cpf, telefone, email, tipo, nivel
- `categories`: id, nome, etiqueta, etiqueta_customizada, produtos_vinculados
- `print_queue`: id, product (JSONB), quantity, parcelas

---

### 4️⃣ **FATURAMENTO** (Billing & File Management)
📍 **Localização do código:** `server/routes/billing.ts`, `server/helpers/supabaseFiles.ts`

| Tabela | Uso | Operações |
|--------|-----|-----------|
| `files` | Armazena metadados de arquivos (recibos, notas fiscais) | CREATE, READ, UPDATE, DELETE |

**Campos principais:**
- `files`: id, name, file_path, file_type, file_size, upload_date, category, tenant_id, client_id, metadata (JSONB)

**Funcionalidades:**
- Upload de recibos e notas fiscais
- Processamento OCR automático via N8N
- Integração com Pluggy para sincronização bancária

---

### 5️⃣ **DASHBOARD** (Analytics e Métricas)
📍 **Localização do código:** `server/lib/multiTenantSupabase.ts`, `src/data/clientData.ts`

| Tabela | Uso | Operações |
|--------|-----|-----------|
| `dashboard_completo_v5_base` | Dados de clientes e métricas do dashboard | READ (principalmente) |

**Campos principais:**
- `dashboard_completo_v5_base`: id, nome, email, telefone, status, ultimo_contato, valor_total, created_at

**Nota:** Mantida para compatibilidade. Novas funcionalidades usam PostgreSQL local.

---

## 🔧 Como o Sistema Acessa o Supabase

### Sistema Multi-Tenant
O sistema usa **multi-tenancy** onde cada cliente pode ter suas próprias credenciais Supabase:

```typescript
// Servidor: server/lib/multiTenantSupabase.ts
export function getClientSupabaseClient(clientId: string): SupabaseClient | null

// Frontend: src/lib/supabase.ts  
export async function getSupabaseClient(): Promise<SupabaseClient | null>
```

### Fluxo de Autenticação
1. Credenciais salvas via `/configuracoes` (Settings page)
2. Backend armazena em `server/lib/credentialsManager.ts`
3. Cache de clientes Supabase por clientId
4. Frontend busca do localStorage ou do backend

---

## 📝 Scripts SQL para Criar Tabelas

### Workspace Tables
```sql
-- workspace_pages
CREATE TABLE IF NOT EXISTS workspace_pages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  icon TEXT,
  parent_id UUID,
  blocks JSONB DEFAULT '[]'::jsonb,
  databases JSONB DEFAULT '[]'::jsonb,
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  tenant_id TEXT,
  client_id TEXT
);

-- workspace_databases
CREATE TABLE IF NOT EXISTS workspace_databases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  properties JSONB DEFAULT '{}'::jsonb,
  items JSONB DEFAULT '[]'::jsonb,
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  tenant_id TEXT,
  client_id TEXT
);

-- workspace_boards
CREATE TABLE IF NOT EXISTS workspace_boards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  columns JSONB DEFAULT '[]'::jsonb,
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  tenant_id TEXT,
  client_id TEXT
);
```

### Forms Tables
```sql
-- forms
CREATE TABLE IF NOT EXISTS forms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  fields JSONB DEFAULT '[]'::jsonb,
  settings JSONB DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- form_submissions
CREATE TABLE IF NOT EXISTS form_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  form_id UUID REFERENCES forms(id) ON DELETE CASCADE,
  contact_name TEXT,
  contact_email TEXT,
  contact_phone TEXT,
  responses JSONB DEFAULT '{}'::jsonb,
  total_score NUMERIC,
  passed BOOLEAN,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Produto Tables
```sql
-- products
CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  image TEXT,
  barcode TEXT UNIQUE,
  reference TEXT,
  description TEXT NOT NULL,
  number TEXT,
  color TEXT,
  category TEXT,
  subcategory TEXT,
  price NUMERIC(10,2),
  stock INTEGER DEFAULT 0,
  supplier TEXT,
  weight TEXT,
  gold_plating_millesimal TEXT,
  purchase_cost NUMERIC(10,2),
  gold_plating_cost NUMERIC(10,2),
  rhodium_plating_cost NUMERIC(10,2),
  silver_plating_cost NUMERIC(10,2),
  varnish_cost NUMERIC(10,2),
  labor_cost NUMERIC(10,2),
  wholesale_price NUMERIC(10,2),
  nfe_data TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- suppliers
CREATE TABLE IF NOT EXISTS suppliers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT NOT NULL,
  cpf_cnpj TEXT UNIQUE,
  razao_social TEXT,
  inscricao_estadual TEXT,
  referencia TEXT,
  endereco TEXT,
  numero TEXT,
  bairro TEXT,
  cidade TEXT NOT NULL,
  uf TEXT NOT NULL,
  cep TEXT,
  pais TEXT,
  nome_contato TEXT,
  email TEXT NOT NULL,
  telefone TEXT NOT NULL,
  telefone2 TEXT,
  whatsapp TEXT,
  observacoes TEXT
);

-- resellers
CREATE TABLE IF NOT EXISTS resellers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT NOT NULL,
  cpf TEXT UNIQUE,
  telefone TEXT NOT NULL,
  email TEXT NOT NULL,
  tipo TEXT NOT NULL,
  nivel TEXT NOT NULL
);

-- categories
CREATE TABLE IF NOT EXISTS categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT UNIQUE NOT NULL,
  etiqueta TEXT,
  etiqueta_customizada TEXT,
  produtos_vinculados INTEGER DEFAULT 0
);

-- print_queue
CREATE TABLE IF NOT EXISTS print_queue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product JSONB NOT NULL,
  quantity INTEGER NOT NULL,
  parcelas INTEGER NOT NULL
);
```

### Billing Table
```sql
-- files
CREATE TABLE IF NOT EXISTS files (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  file_path TEXT NOT NULL,
  file_type TEXT,
  file_size BIGINT,
  upload_date TIMESTAMPTZ DEFAULT NOW(),
  category TEXT,
  tenant_id TEXT,
  client_id TEXT,
  metadata JSONB DEFAULT '{}'::jsonb
);
```

### Dashboard Table (Legacy)
```sql
-- dashboard_completo_v5_base
CREATE TABLE IF NOT EXISTS dashboard_completo_v5_base (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT,
  email TEXT,
  telefone TEXT,
  status TEXT,
  ultimo_contato TIMESTAMPTZ,
  valor_total NUMERIC(10,2),
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## ✅ Como Configurar no Supabase

### 1. Criar Projeto no Supabase
1. Acesse: https://app.supabase.com/
2. Crie um novo projeto
3. Anote a **URL do projeto** e a **anon/public key**

### 2. Executar Scripts SQL
1. No Supabase, vá em: **SQL Editor**
2. Cole os scripts SQL acima (por seção)
3. Execute cada bloco
4. Verifique se as tabelas foram criadas em **Table Editor**

### 3. Configurar na Aplicação
1. Na aplicação, vá para: `/configuracoes` (Settings)
2. Na seção "Supabase", preencha:
   - **Supabase URL**: `https://seu-projeto.supabase.co`
   - **Supabase Anon Key**: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`
3. Clique em "Salvar"
4. Clique em "Testar Conexão" para verificar

---

## 🔍 Testes de Conexão

O sistema possui endpoints de teste:

```bash
# Testar todas as tabelas
GET /api/config/supabase/test-tables

# Testar conexão geral
POST /api/credentials/test/supabase
```

**Logs do servidor mostrarão:**
```
✅ [MULTI-TENANT] Tabela 'workspace_pages' acessível
✅ [MULTI-TENANT] Tabela 'form_submissions' acessível
✅ [MULTI-TENANT] Tabela 'products' acessível
```

---

## 🚀 Status Atual

### Configuração no Replit
- ✅ **REACT_APP_SUPABASE_URL**: Configurado nos Secrets
- ✅ **REACT_APP_SUPABASE_ANON_KEY**: Configurado nos Secrets
- ✅ **Servidor**: Rodando na porta 5000
- ✅ **Sistema multi-tenant**: Pronto para uso

### Próximos Passos
1. ✅ Criar as tabelas no Supabase usando os scripts SQL acima
2. ✅ Testar a conexão via `/configuracoes`
3. ✅ Começar a usar cada módulo:
   - Workspace: criar páginas e databases
   - Formulários: criar forms e receber submissions
   - Produto: adicionar produtos, fornecedores, revendedores
   - Faturamento: fazer upload de recibos
   - Dashboard: visualizar métricas

---

## 📚 Referências de Código

| Módulo | Arquivo Principal | Hook/Service |
|--------|------------------|--------------|
| Workspace | `server/routes/workspace.ts` | `/api/workspace/*` |
| Formulários | `server/formularios/routes.ts` | `/api/formularios/*` |
| Produto | `src/features/produto/hooks/useProducts.ts` | React Query |
| Faturamento | `server/routes/billing.ts` | `/api/supabase/files` |
| Dashboard | `server/lib/multiTenantSupabase.ts` | `getDashboardDataFromSupabase()` |

---

## 🔐 Segurança

- ✅ Credenciais isoladas por cliente (multi-tenant)
- ✅ JWT authentication para todas as rotas
- ✅ Row Level Security (RLS) recomendado no Supabase
- ✅ Secrets gerenciados via Replit Secrets (nunca commitados)
- ✅ Cache de clientes Supabase por performance

---

**Última atualização:** 05/11/2025
**Versão:** 1.0
