# 🎯 INSTRUÇÕES PASSO A PASSO - Copie e Cole Este SQL

## 📋 COPIE ESTE SQL COMPLETO:

```sql
-- 1. Adicionar colunas na tabela FORMS
ALTER TABLE forms 
  ADD COLUMN IF NOT EXISTS elements JSONB DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS welcome_config JSONB,
  ADD COLUMN IF NOT EXISTS welcome_title TEXT,
  ADD COLUMN IF NOT EXISTS welcome_message TEXT;

-- 2. Adicionar coluna na tabela WORKSPACE_PAGES
ALTER TABLE workspace_pages 
  ADD COLUMN IF NOT EXISTS theme_id TEXT;

-- 3. Adicionar coluna na tabela WORKSPACE_BOARDS
ALTER TABLE workspace_boards 
  ADD COLUMN IF NOT EXISTS theme_id TEXT;

-- 4. CRÍTICO: Recarregar o cache do PostgREST
NOTIFY pgrst, 'reload schema';

-- 5. Verificar colunas adicionadas
SELECT 'forms' as tabela, column_name, data_type
FROM information_schema.columns 
WHERE table_name = 'forms' 
  AND column_name IN ('elements', 'welcome_config', 'welcome_title', 'welcome_message')
UNION ALL
SELECT 'workspace_pages' as tabela, column_name, data_type
FROM information_schema.columns 
WHERE table_name = 'workspace_pages' 
  AND column_name = 'theme_id'
UNION ALL
SELECT 'workspace_boards' as tabela, column_name, data_type
FROM information_schema.columns 
WHERE table_name = 'workspace_boards' 
  AND column_name = 'theme_id'
ORDER BY tabela, column_name;
```

## 🚀 ONDE COLAR:

1. Abra: **https://app.supabase.com**
2. Selecione projeto: **axrvyrpefpntacuibyds**
3. Menu esquerdo: **SQL Editor**
4. Clique: **+ New Query**
5. Cole o SQL acima
6. Clique: **RUN** (ou Ctrl+Enter)

## ✅ RESULTADO ESPERADO:

Você verá uma tabela com 6 linhas:

| tabela           | column_name     | data_type |
|------------------|-----------------|-----------|
| forms            | elements        | jsonb     |
| forms            | welcome_config  | jsonb     |
| forms            | welcome_message | text      |
| forms            | welcome_title   | text      |
| workspace_boards | theme_id        | text      |
| workspace_pages  | theme_id        | text      |

---

## 🧪 APÓS EXECUTAR, TESTE:

1. Volte para: `/app/formulario`
2. Clique: **Novo Formulário**
3. Preencha o título
4. Clique: **Design** → **Personalização Visual**
5. Faça upload de uma logo
6. Clique: **Salvar**
7. Deve salvar SEM ERRO! ✅
8. Clique: **Preview** → Logo deve aparecer ✅

---

**Me avise quando executar para eu verificar os logs!** 🎯
