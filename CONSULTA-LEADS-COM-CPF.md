# 📋 Como Consultar Leads com CPF

## 🎯 Estrutura dos Dados

### Tabela `leads` (PostgreSQL Local)
Armazena informações do lead e tracking do WhatsApp:
- Nome, telefone, email
- Status do formulário
- Pontuação
- Etiquetas do WhatsApp
- **NÃO** tem coluna CPF diretamente

### Tabela `form_submissions` (Supabase)
Armazena as respostas completas do formulário:
- Respostas (JSONB)
- Dados de contato (nome, email, telefone)
- **✅ CPF** (`contact_cpf`)
- Pontuação e status

---

## 🔍 Consultar Leads com CPF

### No Supabase (SQL Editor)

```sql
-- Consultar submissions com CPF
SELECT 
  id,
  contact_name,
  contact_email, 
  contact_phone,
  contact_cpf,  -- ✅ COLUNA CPF
  total_score,
  passed,
  created_at
FROM form_submissions
WHERE contact_cpf IS NOT NULL
ORDER BY created_at DESC;
```

### Buscar CPF específico

```sql
SELECT * 
FROM form_submissions
WHERE contact_cpf = '123.456.789-00';
```

### Buscar por parte do CPF

```sql
SELECT * 
FROM form_submissions
WHERE contact_cpf LIKE '%123.456%';
```

---

## 📊 Relatório Completo: Lead + CPF

Para obter informações completas (lead do PostgreSQL + CPF do Supabase), você precisa consultar ambos os bancos:

### 1. Primeiro, busque o lead no PostgreSQL

```sql
SELECT 
  id,
  nome,
  telefone,
  email,
  form_status,
  pontuacao,
  submission_id,
  whatsapp_label_id,
  created_at
FROM leads
WHERE telefone = '+5511999999999';
```

### 2. Depois, busque o CPF no Supabase usando o submission_id

```sql
SELECT 
  contact_cpf,
  answers,
  total_score,
  passed
FROM form_submissions
WHERE id = 'submission_id_aqui';
```

---

## 💡 Exemplo Real

### Lead Criado
```
ID: e898ed60-cacc-4c84-b2ae-92abfbb1802a
Nome: João Teste
Telefone: +5511999999999
Email: joao@teste.com
Status: completed
Pontuação: 10
```

### CPF no Supabase
```
Submission ID: ac407911-78d3-486c-9d0d-13d47654746f
CPF: 123.456.789-00
```

---

## 🔄 Integração Automática

O sistema já faz a sincronização automaticamente:

1. ✅ Usuário preenche formulário com CPF
2. ✅ Submission salva no Supabase (com CPF)
3. ✅ Lead criado no PostgreSQL (sem CPF)
4. ✅ Ambos ficam vinculados via `submission_id`

**Nota:** A separação é proposital:
- **Supabase** = Dados de formulários (respostas + CPF)
- **PostgreSQL Local** = Tracking de leads + WhatsApp

---

## 📱 No Dashboard da Aplicação

No dashboard, o CPF aparece automaticamente quando você visualiza os detalhes de um lead, pois o sistema busca os dados da submission vinculada.

**Caminho:**
1. Acesse `/formularios` ou `/whatsapp`
2. Clique em um lead
3. O CPF aparece nos detalhes (buscado da submission)

---

**Última atualização:** 2025-11-15
