# 🚨 EXECUTAR AGORA - Correção de Schema do Supabase

## ❌ Problema Atual

Você está recebendo estes 3 erros ao usar o app:

1. **Formulários:** `Could not find the 'elements' column of 'forms'`
2. **Workspace Pages:** `Could not find the 'theme_id' column of 'workspace_pages'`
3. **Workspace Boards:** `Could not find the 'theme_id' column of 'workspace_boards'`

## 🎯 Causa

O schema do Supabase está **desatualizado**. Faltam 6 colunas e o **cache do PostgREST não foi recarregado**.

---

## ✅ SOLUÇÃO (30 segundos)

### Passo 1: Abrir Supabase SQL Editor
1. Acesse: https://app.supabase.com
2. Selecione seu projeto: `axrvyrpefpntacuibyds`
3. Clique em **SQL Editor** (menu esquerdo)
4. Clique em **+ New Query**

### Passo 2: Copiar e Executar Este SQL

**COPIE TODO ESTE BLOCO:**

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

-- 4. 🔥 CRÍTICO: Recarregar o cache do PostgREST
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

-- 6. Mensagem de sucesso
DO $$
BEGIN
  RAISE NOTICE '✅ MIGRAÇÃO CONCLUÍDA COM SUCESSO!';
  RAISE NOTICE '✅ Tabela forms: +4 colunas (elements, welcome_config, welcome_title, welcome_message)';
  RAISE NOTICE '✅ Tabela workspace_pages: +1 coluna (theme_id)';
  RAISE NOTICE '✅ Tabela workspace_boards: +1 coluna (theme_id)';
  RAISE NOTICE '🔄 Cache do PostgREST RECARREGADO!';
  RAISE NOTICE '🎯 Agora você pode salvar formulários com logos!';
END $$;
```

### Passo 3: Clicar em RUN (ou Ctrl+Enter)

### Passo 4: Verificar Sucesso

Você deve ver uma tabela com 6 linhas mostrando as colunas criadas:

| tabela | column_name | data_type |
|--------|-------------|-----------|
| forms | elements | jsonb |
| forms | welcome_config | jsonb |
| forms | welcome_message | text |
| forms | welcome_title | text |
| workspace_boards | theme_id | text |
| workspace_pages | theme_id | text |

E as mensagens:
```
✅ MIGRAÇÃO CONCLUÍDA COM SUCESSO!
✅ Tabela forms: +4 colunas
✅ Tabela workspace_pages: +1 coluna
✅ Tabela workspace_boards: +1 coluna
🔄 Cache do PostgREST RECARREGADO!
🎯 Agora você pode salvar formulários com logos!
```

---

## 🧪 Teste Imediato (2 minutos)

Após executar a migração:

1. **Volte para seu app** (não precisa recarregar)
2. Vá para `/app/formulario`
3. Crie um novo formulário
4. Clique em **Design** → **Personalização Visual**
5. **Faça upload de uma logo**
6. **SALVE o formulário** ← deve funcionar SEM ERRO!
7. Clique em **Preview** → veja se a logo aparece
8. Edite o formulário → veja se a logo continua lá

---

## 🎯 O que Foi Corrigido

### Antes ❌
- ❌ Erro ao salvar formulários
- ❌ Logo não aparecia
- ❌ Workspace não sincronizava

### Depois ✅
- ✅ Formulários salvam perfeitamente
- ✅ Logo aparece no preview
- ✅ Workspace sincroniza sem erros
- ✅ Cache do PostgREST atualizado

---

## 💡 Por Que Isso Aconteceu?

O código local (TypeScript) tinha as colunas definidas, mas:
1. O banco Supabase não tinha essas colunas
2. O **cache do PostgREST** (API do Supabase) não sabia das mudanças

A solução adiciona as colunas E recarrega o cache usando `NOTIFY pgrst, 'reload schema';`

---

## ❓ Problemas?

Se ainda tiver erros:

1. **Verifique** se a migração rodou com sucesso
2. **Aguarde 10 segundos** (cache recarregando)
3. **Recarregue a página** do app (Ctrl+F5)
4. **Tente salvar novamente**

Se persistir, me avise qual erro aparece!

---

**⏱️ Tempo:** 30 segundos para executar + 2 min para testar  
**✅ Dificuldade:** Muito fácil (copiar + colar + Run)
