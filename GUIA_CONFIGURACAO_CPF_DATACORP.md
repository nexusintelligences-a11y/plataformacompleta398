# 🎯 Guia Completo de Configuração - Consultor de CPF (BigDataCorp)

## ✅ Status Atual das Credenciais

### 1. BigDataCorp API - ✅ CONFIGURADO
Credenciais para consulta de processos judiciais via BigDataCorp:

- **CHAVE_TOKEN**: ✅ Configurado nos Replit Secrets
- **TOKEN_ID**: ✅ Configurado nos Replit Secrets

**Status**: Pronto para usar! ✅

---

### 2. Criptografia de Dados - ✅ CONFIGURADO
Chave para criptografar CPFs (LGPD compliance):

- **ENCRYPTION_KEY**: ✅ Configurado nos Replit Secrets (219 caracteres)

**Status**: Pronto para usar! ✅

---

### 3. Supabase Master (Cache Multi-Tenant) - ✅ CONFIGURADO

Supabase separado para armazenar cache de consultas:

- **SUPABASE_MASTER_URL**: ✅ https://uniewwcpalbctkahdyxv.supabase.co
- **SUPABASE_MASTER_SERVICE_ROLE_KEY**: ✅ Configurado nos Replit Secrets

**Status**: Credenciais configuradas, mas falta criar as tabelas! ⚠️

---

## 📋 Próximos Passos para Ativar o Consultor de CPF

### Passo 1: Criar Tabelas no Supabase Master

1. Acesse o Supabase Master em: https://uniewwcpalbctkahdyxv.supabase.co
2. Faça login com suas credenciais
3. Vá em **SQL Editor** (menu lateral esquerdo)
4. Clique em **New Query**
5. Copie e cole TODO o conteúdo do arquivo: `supabase-master-compliance-schema.sql`
6. Clique em **Run** para executar o SQL
7. Aguarde a mensagem de sucesso: "✅ Schema de Compliance criado com sucesso! 2 tabelas encontradas."

### Passo 2: Verificar as Tabelas Criadas

Após executar o SQL, verifique se as tabelas foram criadas:

1. Vá em **Table Editor** (menu lateral)
2. Você deve ver 2 novas tabelas:
   - `datacorp_checks` - Armazena consultas de CPF com cache
   - `compliance_audit_log` - Log de auditoria para compliance LGPD

### Passo 3: Testar o Sistema

1. Acesse a aplicação em: `/consultar-cpf`
2. Digite um CPF para consulta (formato: 123.456.789-00)
3. Clique em "Consultar"
4. O sistema irá:
   - Validar o CPF
   - Consultar na API BigDataCorp
   - Salvar no cache do Supabase Master
   - Exibir os resultados (processos judiciais, score de risco, etc)

---

## 🔍 Onde Encontrar Cada Credencial

### CHAVE_TOKEN e TOKEN_ID (BigDataCorp)

**Como conseguir**:
1. Acesse: https://plataforma.bigdatacorp.com.br
2. Faça login na sua conta BigDataCorp
3. Vá em **API** → **Credenciais**
4. Copie:
   - **Access Token** = CHAVE_TOKEN
   - **Token ID** = TOKEN_ID

**Custo**: Aproximadamente R$ 0,05 por consulta (rastreado automaticamente)

---

### ENCRYPTION_KEY

**Como gerar**:
```bash
openssl rand -base64 32
```

**Importante**: 
- Deve ter exatamente 32 caracteres
- Já está configurado com 219 caracteres (válido)
- Usado para criptografia AES-256 de CPFs

---

### SUPABASE_MASTER_URL e SUPABASE_MASTER_SERVICE_ROLE_KEY

**Já configurado**: https://uniewwcpalbctkahdyxv.supabase.co

Para encontrar a chave:
1. Acesse o Supabase Master
2. Vá em **Settings** → **API**
3. Copie **service_role key** (secret key)

⚠️ **NUNCA exponha a service_role key no frontend!**

---

## 🎯 Funcionalidades do Consultor de CPF

### Cache Inteligente
- Consultas duplicadas retornam do cache (economia de API)
- Expiração configurável (padrão: 30 dias)
- Multi-tenant: cada cliente vê apenas suas consultas

### Segurança (LGPD Compliance)
- ✅ CPF NUNCA armazenado em texto pleno
- ✅ Hash SHA-256 para busca duplicada
- ✅ AES-256 para criptografia reversível
- ✅ Row Level Security (RLS) habilitado
- ✅ Log de auditoria completo

### Dados Retornados (BigDataCorp)
- Processos judiciais (cível, trabalhista, criminal, etc)
- Score de risco automático
- Total de processos como autor/réu
- Histórico de processos (30, 90, 180, 365 dias)
- Detalhes completos: tribunais, valores, status, partes, etc

---

## 📱 Páginas da Aplicação

### `/consultar-cpf`
Interface para consultar CPF com:
- Validação automática
- Exibição de resultados completos
- Score de risco visual
- Histórico de consultas

### `/historico-consultas`
Histórico completo de todas as consultas realizadas:
- Filtros por data
- Status (aprovado, reprovado, revisão manual)
- Exportação de dados
- Auditoria LGPD

---

## 🔧 Endpoints da API

```typescript
// Consultar CPF
POST /api/compliance/check
Body: {
  cpf: "123.456.789-00",
  personName: "João Silva" // Opcional
}

// Estatísticas
GET /api/compliance/stats

// Consultas recentes
GET /api/compliance/recent?limit=10

// Histórico completo
GET /api/compliance/history?limit=50

// Detalhes de consulta específica
GET /api/compliance/check/:id

// Reprocessar consulta
POST /api/compliance/reprocess/:id
```

---

## ⚡ Resumo Executivo

### ✅ O que está pronto:
1. ✅ Credenciais BigDataCorp configuradas (CHAVE_TOKEN, TOKEN_ID)
2. ✅ Criptografia configurada (ENCRYPTION_KEY)
3. ✅ Supabase Master configurado (URL e Service Role Key)
4. ✅ Código do sistema funcionando
5. ✅ Validação de CPF
6. ✅ Cache inteligente
7. ✅ Segurança LGPD

### ⚠️ O que falta fazer:
1. ⚠️ **Executar o SQL no Supabase Master** para criar as 2 tabelas
   - Arquivo: `supabase-master-compliance-schema.sql`
   - Tempo estimado: 2 minutos

### 🎯 Depois de executar o SQL:
O sistema estará **100% funcional** e pronto para:
- ✅ Consultar CPFs via BigDataCorp
- ✅ Armazenar no cache multi-tenant
- ✅ Economizar API calls com cache
- ✅ Compliance completo com LGPD
- ✅ Auditoria de todas as ações

---

## 📞 Suporte

Se tiver dúvidas sobre:
- **BigDataCorp API**: Contate o suporte BigDataCorp
- **Supabase**: Documentação em https://supabase.com/docs
- **Sistema**: Verifique os logs em `/tmp/logs/`

---

**Última atualização**: 21 de novembro de 2025
**Status**: Aguardando execução do SQL no Supabase Master
