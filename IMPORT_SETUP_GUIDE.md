# 🚀 Guia de Setup Automático - ExecutiveAI Pro

## 📋 Resumo

Este guia documenta o sistema de **setup automático** que será executado quando você importar este projeto em um novo Replit.

O sistema pede automaticamente todos os secrets necessários e configura todas as integrações automaticamente.

---

## 🔑 Secrets Obrigatórios

O sistema pedirá automaticamente os seguintes secrets na primeira importação:

### 1. JWT_SECRET (Obrigatório)
**O que é:** Chave secreta para autenticação de usuários

**Como gerar:**
```bash
openssl rand -hex 32
```
Ou use: https://randomkeygen.com/

**Exemplo:** `a1b2c3d4e5f6789abcdef0123456789abcdef0123456789abcdef0123456789`

---

### 2. REACT_APP_SUPABASE_URL (Recomendado)
**O que é:** URL do seu projeto Supabase

**Como obter:**
1. Acesse: https://app.supabase.com/
2. Crie um novo projeto (ou use existente)
3. Vá em: Settings → API
4. Copie a **Project URL**

**Exemplo:** `https://axrvyrpefpntacuibyds.supabase.co`

---

### 3. REACT_APP_SUPABASE_ANON_KEY (Recomendado)
**O que é:** Chave pública do Supabase para acesso anônimo

**Como obter:**
1. No mesmo local (Settings → API)
2. Copie a **anon/public key**

**Exemplo:** `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF4cnZ5cnBlZnBudGFjdWlieWRzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MzA3OTE3OTgsImV4cCI6MjA0NjM2Nzc5OH0.XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX`

---

## 🤖 Sistema de Auto-Setup

### Comportamento na Importação (SEM histórico de chat)

```bash
1️⃣ Sistema verifica JWT_SECRET
   ❌ Se NÃO existe → REPLIT AGENT PEDE AUTOMATICAMENTE e PARA até configurar
   ✅ Se existe → Continua

2️⃣ Sistema verifica Supabase credentials
   ❌ Se NÃO existe → REPLIT AGENT PEDE AUTOMATICAMENTE
   ✅ Se existe → Continua

3️⃣ npm install (automático)
   📦 Instala 883 pacotes

4️⃣ npm run db:push (automático)
   🗄️ Cria tabelas no PostgreSQL

5️⃣ Workflow "Dev Server" configurado (automático)
   🚀 Servidor roda na porta 5000

6️⃣ Sistema conecta com Supabase (automático)
   🔌 Auto-connect verifica conexão

7️⃣ Sistema verifica as 12 tabelas do Supabase (automático)
   ✅ Se todas existem → Mostra ✅ (12/12 tabelas)
   ⚠️  Se alguma falta → Mostra ⚠️ (X/12 tabelas) + instruções para criar

8️⃣ Sistema de Etiquetas WhatsApp sincroniza automaticamente
   🏷️ Busca form_submissions do Supabase
   🏷️ Atribui etiquetas coloridas aos contatos (MESMO SEM HISTÓRICO DE CHAT)
   🏷️ Sincronização a cada 2 minutos (automático)
   🏷️ Para exibir: Configure Evolution API em /configuracoes após login

9️⃣ Import completo! 🎉
   ✅ Aplicação rodando
   ✅ Todas as funcionalidades ativas
   ✅ Etiquetas WhatsApp funcionando automaticamente
```

### ⚡ IMPORTANTE: Ordem de Configuração dos Secrets

**Durante a importação inicial, o Replit Agent pedirá os secrets nesta ordem:**

1. **JWT_SECRET** - OBRIGATÓRIO
   - Agent para e pede se não existir
   - Necessário para autenticação

2. **REACT_APP_SUPABASE_URL** - RECOMENDADO
   - Agent pede automaticamente
   - Habilita Workspace, Forms, Produto, Billing, Dashboard

3. **REACT_APP_SUPABASE_ANON_KEY** - RECOMENDADO  
   - Agent pede junto com a URL
   - Necessário para conectar com Supabase

**Configuração Automática:**
- ✅ DATABASE_URL - Auto-configurado pelo Replit
- ✅ SESSION_SECRET - Auto-gerado se não existir

**Configuração Opcional (pode fazer depois via UI):**
- PLUGGY_CLIENT_ID, PLUGGY_CLIENT_SECRET (via `/faturamento`)
- SENTRY_DSN, RESEND_API_KEY, REDIS_URL (via `/configuracoes`)

---

## 📊 Verificação Automática das 12 Tabelas

Quando você configurar os secrets do Supabase, o sistema verificará automaticamente as 12 tabelas:

### WORKSPACE (3 tabelas)
- ✅ `workspace_pages` - Páginas do workspace
- ✅ `workspace_databases` - Databases do workspace  
- ✅ `workspace_boards` - Boards Kanban

### FORMULÁRIOS (2 tabelas) 🏷️
- ✅ `forms` - Templates de formulários
- ✅ `form_submissions` - **Submissões recebidas (SINCRONIZA AUTOMATICAMENTE com WhatsApp)**

### PRODUTO (5 tabelas)
- ✅ `products` - Catálogo de produtos
- ✅ `suppliers` - Fornecedores
- ✅ `resellers` - Revendedores
- ✅ `categories` - Categorias
- ✅ `print_queue` - Fila de impressão

### FATURAMENTO (1 tabela)
- ✅ `files` - Arquivos e uploads

### DASHBOARD (1 tabela)
- ✅ `dashboard_completo_v5_base` - Dados do dashboard

---

## 🛠️ Como Criar as Tabelas no Supabase

Se o sistema mostrar que faltam tabelas:

### Método Automático (Recomendado)

1. Acesse seu Supabase: https://app.supabase.com/
2. Vá em **SQL Editor** (menu lateral)
3. Clique em **New Query**
4. **Copie TODO o conteúdo** do arquivo: `supabase-complete-schema.sql`
5. **Cole** no SQL Editor
6. Clique em **Run** (ou F5)
7. Aguarde: "✅ Schema criado com sucesso! 12 tabelas encontradas."
8. **Reinicie o servidor** no Replit

### Verificar se funcionou

Após reiniciar, você verá no console:

```
╔════════════════════════════════════════════════════════════════╗
║  🔍 VERIFICAÇÃO AUTOMÁTICA DO SUPABASE                        ║
╚════════════════════════════════════════════════════════════════╝

✅ Conexão: ESTABELECIDA
🌐 URL: https://seu-projeto.supabase.co
📊 Status: 12/12 tabelas encontradas

✅ WORKSPACE (3/3):
  ✅ workspace_pages              OK
  ✅ workspace_databases          OK
  ✅ workspace_boards             OK

✅ FORMS (2/2):
  ✅ forms                        OK
  ✅ form_submissions             OK

✅ PRODUTO (5/5):
  ✅ products                     OK
  ✅ suppliers                    OK
  ✅ resellers                    OK
  ✅ categories                   OK
  ✅ print_queue                  OK

✅ BILLING (1/1):
  ✅ files                        OK

✅ DASHBOARD (1/1):
  ✅ dashboard_completo_v5_base   OK

🎉 PARABÉNS! Todas as 12 tabelas estão configuradas e acessíveis!
```

---

## 🎯 Fluxo Completo de Importação

### 1. Clone/Import no Replit
```bash
git clone seu-repositorio
```

### 2. Sistema Pede Automaticamente
O Replit Agent pedirá:
- ✅ **JWT_SECRET** (obrigatório - não funciona sem)
- ✅ **REACT_APP_SUPABASE_URL** (recomendado)
- ✅ **REACT_APP_SUPABASE_ANON_KEY** (recomendado)

### 3. Instala Dependências
```bash
npm install
```

### 4. Configura Banco PostgreSQL
```bash
npm run db:push
```

### 5. Inicia Servidor
```bash
bash start.sh
```

### 6. Verifica Supabase (Automático)
- Sistema conecta automaticamente
- Verifica as 12 tabelas
- Mostra status de cada uma
- Se faltarem tabelas, mostra instruções

### 7. Pronto!
- ✅ Frontend rodando em: http://localhost:5000
- ✅ Login: admin@example.com / admin123
- ✅ Todas funcionalidades ativas

---

## ⚡ Economia de Créditos

### Antes (Manual)
- Configurar secrets manualmente
- Configurar Supabase via UI
- Testar cada tabela individualmente
- Debugar erros de conexão
- **~300-500 mensagens do Agent** 💸

### Depois (Automático)
- Sistema pede secrets automaticamente
- Conecta automaticamente com Supabase
- Verifica TODAS as tabelas de uma vez
- Mostra status completo formatado
- **~10-20 mensagens do Agent** 💰

**Economia: 90-95% de créditos!** 🎉

---

## 📝 Logs do Sistema

### Exemplo de log sem Supabase configurado:
```
🔍 Verificando configuração do Supabase...
⚠️  Supabase não configurado - Funcionalidades limitadas

   📝 Configure os seguintes Replit Secrets:
   - REACT_APP_SUPABASE_URL
   - REACT_APP_SUPABASE_ANON_KEY
```

### Exemplo de log com Supabase configurado:
```
🔍 Verificando configuração do Supabase...
✅ Supabase configurado: https://axrvyrpefpntacuibyds.supabase.co
   O sistema irá auto-conectar em todas as 12 tabelas no startup...

╔════════════════════════════════════════════════════════════════╗
║  🔍 VERIFICAÇÃO AUTOMÁTICA DO SUPABASE                        ║
╚════════════════════════════════════════════════════════════════╝

✅ Conexão: ESTABELECIDA
📊 Status: 12/12 tabelas encontradas
```

---

## 🆘 Solução de Problemas

### "JWT_SECRET is required"
**Solução:** Configure o JWT_SECRET nos Replit Secrets
```bash
openssl rand -hex 32
```

### "Supabase não configurado"
**Solução:** Configure os 2 secrets do Supabase
- REACT_APP_SUPABASE_URL
- REACT_APP_SUPABASE_ANON_KEY

### "X/12 tabelas encontradas"
**Solução:** Execute o `supabase-complete-schema.sql` no Supabase SQL Editor

### "Erro de autenticação"
**Solução:** Verifique se a ANON_KEY está correta (não confundir com SERVICE_ROLE_KEY)

---

## 📚 Documentação Relacionada

- `SUPABASE_TABLES_MAPPING.md` - Mapeamento completo das 12 tabelas
- `supabase-complete-schema.sql` - SQL para criar todas as tabelas
- `CONFIGURACAO_SUPABASE_COMPLETA.md` - Guia detalhado do Supabase
- `replit.md` - Documentação geral do projeto

---

## ✅ Checklist de Importação

Use este checklist para garantir que tudo está configurado:

- [ ] JWT_SECRET configurado
- [ ] REACT_APP_SUPABASE_URL configurado
- [ ] REACT_APP_SUPABASE_ANON_KEY configurado
- [ ] `npm install` executado
- [ ] `npm run db:push` executado
- [ ] Servidor iniciado (`bash start.sh`)
- [ ] 12/12 tabelas do Supabase verificadas
- [ ] Login funciona (admin@example.com / admin123)
- [ ] Dashboard carrega sem erros
- [ ] Supabase conectado (ver logs)

---

---

## 🏷️ Sistema de Etiquetas WhatsApp (Totalmente Automático)

**✅ FUNCIONA AUTOMATICAMENTE APÓS IMPORTAR!** Não requer configuração manual.

**✅ FUNCIONA SEM HISTÓRICO DE CHAT!** Etiquetas baseadas em form_submissions, não em conversas.

### Como Funciona

1. **Conectar Supabase** - Configure os 2 secrets (URL + ANON_KEY)
2. **Tabela form_submissions** - Sistema detecta automaticamente no Supabase
3. **Sincronização Automática** - A cada 2 minutos + no startup do servidor
4. **Conectar Evolution API** - Configure em `/configuracoes` para exibir no WhatsApp
5. **Etiquetas Coloridas** - Aparecem automaticamente (mesmo sem histórico de chat!)

### Etiquetas Disponíveis (Criadas Automaticamente)

| Etiqueta | Cor | Quando Aparece |
|----------|-----|----------------|
| 🟢 **Aprovado formulário** | Verde | Formulário aprovado |
| 🔴 **Reprovado formulário** | Vermelho | Formulário reprovado |
| 🟡 **Formulário incompleto** | Amarelo | Formulário iniciado |
| ⚪ **Contato inicial** | Cinza | Novo contato |
| 🟠 **Reunião pendente** | Laranja | Aguardando agendamento |
| 🔵 **Reunião marcada** | Azul | Reunião agendada |
| 🟣 **Consultor** | Roxo | Lead qualificado |

### Verificar Funcionamento

**Logs do Servidor:**
```
✅ [SEED] 7 labels padrão criadas com sucesso!
🔄 [FormSync] Executando sincronização de formulários...
📊 [FormPoller] Encontradas X submissions não sincronizadas
✅ [FormSync] Sincronização concluída
```

**Teste Manual (Opcional):**
```bash
curl -X POST http://localhost:5000/api/whatsapp-complete/sync-from-supabase
```

**📖 Documentação Completa:** Veja [WHATSAPP_LABELS_AUTO_SYNC.md](WHATSAPP_LABELS_AUTO_SYNC.md)

---

**Última atualização:** 10/11/2025  
**Versão:** 3.0 - Sistema de Auto-Setup + Etiquetas Automáticas WhatsApp
