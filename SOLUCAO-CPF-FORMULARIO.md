# 🔧 Solução: Erro ao Enviar Formulário com CPF

## 📋 Diagnóstico do Problema

**Erro encontrado:**
```
Could not find the 'contact_cpf' column of 'form_submissions' in the schema cache
```

**Causa raiz:**
- ✅ PostgreSQL local: Coluna `contact_cpf` existe
- ✅ Código backend: Está enviando o CPF corretamente
- ❌ **Supabase**: Falta a coluna `contact_cpf` na tabela `form_submissions`

---

## ✅ Solução: Adicionar Coluna no Supabase

### Passo 1: Acessar o SQL Editor do Supabase

1. Acesse seu projeto no [Supabase](https://app.supabase.com)
2. No menu lateral, clique em **SQL Editor**
3. Clique em **New query** (Nova consulta)

### Passo 2: Executar o Script SQL

Copie e cole o conteúdo do arquivo **`supabase-add-cpf-column.sql`** no editor SQL:

```sql
-- Adicionar coluna contact_cpf
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'contact_cpf'
    ) THEN
        ALTER TABLE form_submissions ADD COLUMN contact_cpf TEXT;
        RAISE NOTICE '✅ Coluna "contact_cpf" adicionada à tabela form_submissions';
    ELSE
        RAISE NOTICE 'ℹ️  Coluna "contact_cpf" já existe na tabela form_submissions';
    END IF;
END $$;

-- Criar índice para melhor performance
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_indexes 
        WHERE tablename = 'form_submissions' AND indexname = 'idx_form_submissions_cpf'
    ) THEN
        CREATE INDEX idx_form_submissions_cpf ON form_submissions(contact_cpf);
        RAISE NOTICE '✅ Índice "idx_form_submissions_cpf" criado com sucesso';
    ELSE
        RAISE NOTICE 'ℹ️  Índice "idx_form_submissions_cpf" já existe';
    END IF;
END $$;
```

### Passo 3: Executar a Consulta

1. Clique no botão **Run** (Executar) ou pressione `Ctrl + Enter`
2. Aguarde a confirmação de sucesso

**Mensagem esperada:**
```
✅ COLUNA CPF ADICIONADA COM SUCESSO!
📊 Tabela: form_submissions
📝 Coluna: contact_cpf (TEXT)
🔍 Índice: idx_form_submissions_cpf
```

### Passo 4: Testar o Formulário

1. Volte para a aplicação
2. Preencha um formulário com o campo CPF
3. Envie o formulário
4. ✅ Agora deve funcionar sem erros!

---

## 🔍 Verificação

Após executar o script, você pode verificar se a coluna foi criada:

```sql
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'form_submissions' 
ORDER BY ordinal_position;
```

Você deve ver `contact_cpf` na lista de colunas.

---

## 📊 Status das Tabelas

### PostgreSQL Local (Replit)
✅ **form_submissions** - Coluna `contact_cpf` existe
- Tipo: `text`
- Criada automaticamente via Drizzle ORM

### Supabase (Banco Externo)
❌ **form_submissions** - Coluna `contact_cpf` faltando (ANTES do script)
✅ **form_submissions** - Coluna `contact_cpf` adicionada (DEPOIS do script)

---

## 💡 Por Que Isso Aconteceu?

A coluna CPF foi adicionada recentemente ao schema local do PostgreSQL via Drizzle ORM, mas o Supabase (banco de dados externo) precisa ser atualizado manualmente via SQL.

**Arquivos envolvidos:**
- ✅ `shared/db-schema.ts` - Schema local com CPF (linha 534)
- ✅ `server/formularios/routes.ts` - Código enviando CPF (linha 350)
- ❌ Supabase - Precisava do script SQL para adicionar a coluna

---

## 🎯 Resultado Final

Após executar o script:
- ✅ Formulários com CPF serão salvos corretamente
- ✅ CPF será sincronizado com leads do WhatsApp
- ✅ Dashboard exibirá CPF dos leads
- ✅ Busca por CPF funcionará normalmente

---

**Última atualização:** 2025-11-15  
**Arquivo SQL:** `supabase-add-cpf-column.sql`
