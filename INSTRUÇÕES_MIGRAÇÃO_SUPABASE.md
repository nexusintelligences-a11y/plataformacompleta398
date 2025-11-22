# 📋 Instruções de Migração do Supabase - Formulários

## 🎯 Objetivo

Este guia te ajuda a atualizar as tabelas de formulários no Supabase para suportar **100% das personalizações** (cores, designs, welcome messages, score tiers, completion pages, etc).

---

## ⚠️ IMPORTANTE: Qual script SQL usar?

### Se você AINDA NÃO criou as tabelas no Supabase:
✅ **Use o arquivo:** `supabase-complete-schema.sql`
- Este arquivo cria TODAS as tabelas do zero (workspace, formulários, produtos, etc)
- Ideal para projetos novos

### Se você JÁ TEM tabelas de formulários no Supabase:
✅ **Use o arquivo:** `supabase-migration-forms.sql`
- Este arquivo ATUALIZA as tabelas existentes sem perder dados
- Adiciona as colunas faltantes de forma segura
- É idempotente (pode executar várias vezes sem problemas)

---

## 🚀 Passo a Passo - Executar Migração

### 1. Acesse o Supabase SQL Editor

1. Abra seu projeto no [Supabase Dashboard](https://app.supabase.com)
2. No menu lateral, clique em **"SQL Editor"**
3. Clique em **"+ New Query"** (Nova consulta)

### 2. Copie o script SQL correto

**Se JÁ TEM tabelas criadas:**
- Abra o arquivo `supabase-migration-forms.sql` (neste projeto)
- Copie TODO o conteúdo do arquivo

**Se é um projeto NOVO:**
- Abra o arquivo `supabase-complete-schema.sql`
- Copie TODO o conteúdo do arquivo

### 3. Cole e Execute

1. Cole o conteúdo copiado no SQL Editor do Supabase
2. Clique no botão **"Run"** (Executar) no canto inferior direito
3. Aguarde a execução (pode levar alguns segundos)

### 4. Verifique o Resultado

Você verá mensagens de sucesso como:

```
✅ Coluna "title" adicionada
✅ Coluna "welcome_title" adicionada
✅ Coluna "design_config" adicionada
✅ Coluna "score_tiers" adicionada
...

╔════════════════════════════════════════════════════════════════╗
║  ✅ MIGRAÇÃO DE FORMULÁRIOS CONCLUÍDA!                        ║
╚════════════════════════════════════════════════════════════════╝

📊 Tabela FORMS: 12 de 12 colunas essenciais verificadas
📊 Tabela FORM_SUBMISSIONS: 6 de 6 colunas essenciais verificadas
```

### 5. Verifique as Tabelas

1. No Supabase, clique em **"Table Editor"** no menu lateral
2. Verifique se as seguintes tabelas existem:
   - ✅ `forms` (com as novas colunas: design_config, score_tiers, etc)
   - ✅ `form_submissions` (com answers, total_score, passed)
   - ✅ `completion_pages` (nova tabela)
   - ✅ `form_templates` (nova tabela)

3. Clique em `forms` e verifique se existem as colunas:
   - `title`
   - `welcome_title`
   - `welcome_message`
   - `questions` (JSONB)
   - `passing_score`
   - `score_tiers` (JSONB)
   - `design_config` (JSONB)
   - `completion_page_id`
   - `slug`
   - `status`
   - `tags`

---

## ✅ Próximos Passos (DEPOIS da migração)

Depois de executar o SQL no Supabase:

1. **Volte para a aplicação** (ExecutiveAI Pro)
2. **Configure as credenciais** do Supabase em `/configuracoes`
3. **Teste criar um formulário** com personalizações:
   - Mude as cores
   - Adicione welcome message
   - Configure score tiers
   - Crie uma completion page customizada
4. **Verifique no Supabase Table Editor** se os dados foram salvos corretamente

---

## 🎨 O que você pode personalizar agora?

Com o schema atualizado, você terá suporte completo para:

✅ **Cores Customizadas**
- Cores primárias, secundárias, background, texto
- Armazenadas em `forms.design_config`

✅ **Welcome Pages**
- Título customizado (`welcome_title`)
- Mensagem de boas-vindas (`welcome_message`)

✅ **Sistema de Pontuação**
- Pontuação mínima de aprovação (`passing_score`)
- Níveis de pontuação com badges (`score_tiers`)

✅ **Completion Pages**
- Mensagens de sucesso/falha personalizadas
- Logos customizados
- Cores de ícones
- CTAs com redirecionamento
- Design totalmente personalizado

✅ **Templates Reutilizáveis**
- Salvar formulários como templates
- Reutilizar designs e estruturas

✅ **Metadados**
- Tags para organização
- Slugs personalizados
- Status (draft, published, archived)

---

## ❓ Problemas Comuns

### Erro: "relation forms already exists"
✅ **Solução:** Você já tem as tabelas criadas. Use `supabase-migration-forms.sql` ao invés de `supabase-complete-schema.sql`

### Erro: "column X already exists"
✅ **Solução:** Normal! O script verifica se as colunas existem antes de adicionar. Continue executando.

### Erro: "trigger already exists"
✅ **Solução:** Este erro NÃO deve mais acontecer. Se acontecer, atualize o script para a versão mais recente.

### Não vejo as colunas novas
✅ **Solução:** 
1. Atualize a página do Table Editor
2. Verifique se o script executou sem erros
3. Execute novamente (o script é seguro para múltiplas execuções)

---

## 🔒 Segurança dos Dados

⚠️ **Este script NÃO apaga dados!**

O script de migração:
- ✅ Adiciona novas colunas
- ✅ Renomeia colunas antigas (ex: `name` → `title`)
- ✅ Mantém todos os dados existentes
- ✅ É idempotente (pode executar várias vezes)

---

## 📞 Precisa de Ajuda?

Se encontrar problemas:

1. Verifique se executou o script correto (migration vs complete-schema)
2. Leia as mensagens de erro no SQL Editor
3. Copie e cole o erro para análise
4. Execute o script novamente (é seguro)

---

## 🎉 Tudo Pronto!

Após executar a migração, sua plataforma de formulários terá **100% das funcionalidades de personalização** funcionando corretamente, e todos os dados serão salvos no Supabase ao invés do Postgres local.

**Aproveite sua plataforma de formulários totalmente personalizável! 🚀**
