# 🚨 SUPABASE - Correção Urgente de Schema

**Status:** ✅ Supabase conectado | ❌ Dados não aparecem devido a colunas faltantes

---

## 📊 Problema Identificado

O sistema **ESTÁ conectado** ao Supabase (https://axrvyrpefpntacuibyds.supabase.co), mas os dados não aparecem porque as tabelas do Supabase **não têm todas as colunas** que o código espera.

### Erros Encontrados:

```
❌ ERRO: "Could not find the 'theme_id' column of 'workspace_pages' in the schema cache"
❌ ERRO: "Could not find the 'theme_id' column of 'workspace_boards' in the schema cache"
```

---

## 🔧 Solução: Adicionar Colunas Faltantes

Execute estes comandos SQL no **SQL Editor** do Supabase:

### 1. Adicionar `theme_id` em `workspace_pages`:

```sql
-- Adicionar coluna theme_id se não existir
ALTER TABLE workspace_pages 
ADD COLUMN IF NOT EXISTS theme_id TEXT;

-- Opcional: Definir um valor padrão
UPDATE workspace_pages 
SET theme_id = 'default' 
WHERE theme_id IS NULL;
```

### 2. Adicionar `theme_id` em `workspace_boards`:

```sql
-- Adicionar coluna theme_id se não existir
ALTER TABLE workspace_boards 
ADD COLUMN IF NOT EXISTS theme_id TEXT;

-- Opcional: Definir um valor padrão
UPDATE workspace_boards 
SET theme_id = 'default' 
WHERE theme_id IS NULL;
```

### 3. Verificar estrutura completa das tabelas:

```sql
-- Ver estrutura de workspace_pages
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'workspace_pages';

-- Ver estrutura de workspace_boards
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'workspace_boards';
```

---

## ✅ Schema Completo Esperado

### `workspace_pages`:
```sql
CREATE TABLE IF NOT EXISTS workspace_pages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  icon TEXT,
  parent_id UUID,
  blocks JSONB DEFAULT '[]'::jsonb,
  databases JSONB DEFAULT '[]'::jsonb,
  theme_id TEXT DEFAULT 'default',
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  tenant_id TEXT,
  client_id TEXT
);
```

### `workspace_boards`:
```sql
CREATE TABLE IF NOT EXISTS workspace_boards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  columns JSONB DEFAULT '[]'::jsonb,
  theme_id TEXT DEFAULT 'default',
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  tenant_id TEXT,
  client_id TEXT
);
```

---

## 🎯 Como Executar

1. Acesse: https://app.supabase.com/project/axrvyrpefpntacuibyds/sql
2. Clique em **"New Query"**
3. Cole o SQL das seções 1 e 2 acima
4. Clique em **"Run"**
5. Reinicie o servidor: Workflow → Restart
6. Teste nas telas: Workspace, Formulários, etc.

---

## 📊 Status Atual da Conexão

### ✅ O que JÁ está funcionando:

1. **Backend conectado ao Supabase**
   - 12/12 tabelas encontradas
   - Credenciais carregadas de `supabase_config`
   
2. **Frontend recebendo credenciais**
   - Cliente Supabase criado com sucesso
   - Credenciais carregadas da API
   
3. **Sincronização automática ativa**
   - 5 submissions sincronizadas
   - Background jobs rodando a cada 2 minutos

### ❌ O que precisa ser corrigido:

1. **Workspace**
   - Falta coluna `theme_id` em `workspace_pages`
   - Falta coluna `theme_id` em `workspace_boards`
   
2. **Formulários**
   - Tabela `forms` está vazia (precisa criar formulários)
   - Tabela `form_submissions` tem 5 registros (sincronizados)

---

## 🔍 Como Verificar se Funcionou

Após executar o SQL acima:

1. Acesse `/workspace` - Deve carregar sem erros
2. Crie uma nova página - Deve salvar no Supabase
3. Acesse `/formularios` - Deve conectar ao Supabase
4. Verifique o console do navegador - Não deve ter erros de `theme_id`

---

## 📝 Logs de Diagnóstico

### Backend (✅ Funcionando):
```
✅ Supabase config fornecido do banco
✅ Cliente Supabase criado com sucesso
📊 Tabelas conectadas: 12/12
✅ Sincronização automática concluída: 5 leads
```

### Frontend (⚠️ Erros de schema):
```
✅ Credenciais Supabase carregadas da API
✅ Cliente Supabase criado com sucesso
📊 Dados do Supabase: {"pages":3,"boards":1}
❌ ERRO ao salvar: "Could not find the 'theme_id' column"
```

---

## 💡 Próximos Passos

1. ✅ **Execute o SQL acima** no Supabase
2. ✅ **Reinicie o servidor** (Workflow → Restart)
3. ✅ **Teste as telas** (Workspace, Formulários, Calendário)
4. ✅ **Verifique os dados** aparecendo corretamente

---

**Última atualização:** 14/11/2025 23:04  
**Status:** Schema incompatível - aguardando correção SQL
