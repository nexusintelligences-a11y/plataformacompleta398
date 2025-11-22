# 🏷️ Sistema de Etiquetas Automáticas - WhatsApp + Supabase

## 📋 Visão Geral

Este sistema **sincroniza automaticamente** os formulários do Supabase com as etiquetas do WhatsApp, atribuindo cores e status aos contatos baseado nas respostas dos formulários.

**✅ FUNCIONAMENTO TOTALMENTE AUTOMÁTICO** - Não requer configuração manual!

---

## 🚀 Como Funciona (Automático)

### 1️⃣ Startup do Servidor
```
Servidor inicia → Conecta no Supabase → Busca form_submissions → 
Sincroniza com PostgreSQL local → Atribui etiquetas → Frontend exibe
```

### 2️⃣ Sincronização Contínua
- ⏰ **A cada 2 minutos**: Sistema verifica novos formulários automaticamente
- 🔄 **Background Job**: Processa submissions em fila assíncrona
- 📊 **Atualização Real-Time**: Frontend recebe updates automaticamente

### 3️⃣ Atribuição de Etiquetas (3 Níveis)

**Nível 1 - Match Exato (Prioridade Alta)**
```
formStatus + qualificationStatus = Etiqueta Específica

Exemplos:
- "completed" + "rejected" → "Reprovado formulário" (Vermelho)
- "completed" + "approved" → "Aprovado formulário" (Verde)
- "sent" + "pending" → "Formulário enviado" (Amarelo)
```

**Nível 2 - Match Parcial (Prioridade Média)**
```
Apenas formStatus (sem qualificationStatus)

Exemplos:
- "sent" + null → "Formulário enviado" (Amarelo)
- "incomplete" + null → "Formulário incompleto" (Amarelo)
```

**Nível 3 - Fallback Padrão (Prioridade Baixa)**
```
Nenhum formulário ou status desconhecido

- Qualquer outro caso → "Contato inicial" (Cinza)
```

---

## 🎨 Etiquetas Disponíveis

| Etiqueta | Cor | formStatus | qualificationStatus | Uso |
|----------|-----|------------|---------------------|-----|
| **Contato inicial** | Cinza `hsl(0, 0%, 70%)` | `not_sent` | - | Novos contatos sem formulário |
| **Formulário incompleto** | Amarelo `hsl(45, 100%, 51%)` | `incomplete` | - | Formulário iniciado mas não concluído |
| **Aprovado formulário** | Verde `hsl(142, 76%, 36%)` | `completed` | `approved` | Formulário aprovado ✅ |
| **Reprovado formulário** | Vermelho `hsl(0, 84%, 60%)` | `completed` | `rejected` | Formulário reprovado ❌ |
| **Marcação de reunião pendente** | Laranja `hsl(30, 100%, 50%)` | `completed` | `meeting_pending` | Aguardando agendamento |
| **Marcação de reunião completo** | Azul `hsl(217, 91%, 60%)` | `completed` | `meeting_scheduled` | Reunião marcada 📅 |
| **Consultor** | Roxo `hsl(280, 70%, 50%)` | `completed` | `consultant` | Lead qualificado como consultor |

---

## 📡 APIs Automáticas

### GET /api/leads/whatsapp-status
Retorna todos os leads com etiquetas automáticas.

**Resposta:**
```json
[
  {
    "id": "uuid",
    "telefone": "+5531991335259",
    "nome": "Clara Costa",
    "formStatus": "completed",
    "qualificationStatus": "rejected",
    "pontuacao": 5,
    "label": {
      "id": "uuid",
      "nome": "Reprovado formulário",
      "cor": "hsl(0, 84%, 60%)",
      "formStatus": "completed",
      "qualificationStatus": "rejected"
    }
  }
]
```

### POST /api/leads/status/batch
Busca status de múltiplos leads de uma vez.

**Request:**
```json
{
  "telefones": [
    "+5531991335259@s.whatsapp.net",
    "+5531999972368@s.whatsapp.net"
  ]
}
```

**Resposta:**
```json
{
  "success": true,
  "results": [
    {
      "telefone": "+5531991335259@s.whatsapp.net",
      "success": true,
      "exists": true,
      "lead": {
        "nome": "Clara Costa",
        "formStatus": "completed",
        "label": {
          "nome": "Reprovado formulário",
          "cor": "hsl(0, 84%, 60%)"
        }
      }
    }
  ]
}
```

### POST /api/whatsapp-complete/sync-from-supabase
Sincronização manual (caso queira forçar).

**Resposta:**
```json
{
  "success": true,
  "total": 3,
  "synced": 3,
  "errors": 0,
  "results": [
    {
      "submissionId": "uuid",
      "phone": "31991335259",
      "status": "synced",
      "leadId": "uuid"
    }
  ]
}
```

---

## 🔥 Funciona SEM Histórico de Chat

**✅ CONFIRMAÇÃO IMPORTANTE:** Este sistema NÃO depende de histórico de conversas do WhatsApp!

### Como Funciona

- **Etiquetas são baseadas em form_submissions do Supabase**, não em conversas
- Qualquer contato pode receber etiqueta, mesmo sem nunca ter conversado no WhatsApp
- Se um lead preencheu formulário mas nunca abriu WhatsApp, ele AINDA recebe a etiqueta
- Fallback automático garante que TODOS os contatos têm alguma etiqueta

### Exemplo Prático

```
1. Clara preenche formulário no Supabase
   → form_submissions criado com contact_phone: "31991335259"

2. Sistema sincroniza AUTOMATICAMENTE (mesmo sem WhatsApp)
   → Lead criado no PostgreSQL com status "completed" + "rejected"

3. Etiqueta atribuída AUTOMATICAMENTE
   → "Reprovado formulário" (Vermelho)

4. Quando você abrir o WhatsApp pela PRIMEIRA VEZ
   → Etiqueta JÁ está lá esperando!
```

**Contatos Novos (Sem Formulário):**
- Recebem automaticamente a etiqueta "Contato inicial" (Cinza)
- Quando preencherem formulário, etiqueta muda automaticamente

---

## 🔧 Configuração (Automática no Import)

### Requisitos Mínimos

**Para Sincronizar Formulários (Backend):**
1. ✅ **REACT_APP_SUPABASE_URL** - URL do projeto Supabase
2. ✅ **REACT_APP_SUPABASE_ANON_KEY** - Chave pública do Supabase
3. ✅ **DATABASE_URL** - PostgreSQL (auto-configurado pelo Replit)

**Para Exibir no WhatsApp (Frontend):**
4. ✅ **Evolution API** - Configure em `/configuracoes` após login
   - API URL: Ex: `http://103.199.187.145:8080/`
   - API Key: Sua chave da Evolution API
   - Instance: Nome da sua instância

### Tabelas Necessárias

**Supabase:**
- `form_submissions` - Respostas dos formulários

**PostgreSQL Local:**
- `leads` - Contatos sincronizados
- `whatsapp_labels` - 7 etiquetas padrão (criadas automaticamente no startup)

---

## 🎯 Fluxo Completo (Automático)

```
┌─────────────────────────────────────────────────────────────┐
│ 1. USUÁRIO PREENCHE FORMULÁRIO NO SUPABASE                 │
│    - form_submissions.contact_phone = "31991335259"         │
│    - form_submissions.passed = false                        │
│    - form_submissions.total_score = 5                       │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ 2. SISTEMA DETECTA AUTOMATICAMENTE (2 min ou startup)      │
│    - Background job busca novas submissions                │
│    - Compara com leads existentes por telefone             │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ 3. SINCRONIZAÇÃO PARA POSTGRESQL LOCAL                     │
│    - Normaliza telefone: "31991335259" → "+5531991335259"  │
│    - Determina status: passed=false → rejected             │
│    - Cria/atualiza lead no PostgreSQL                      │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ 4. ATRIBUIÇÃO AUTOMÁTICA DE ETIQUETA                       │
│    - Match Exato: completed + rejected                     │
│    - Etiqueta: "Reprovado formulário" (Vermelho)           │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ 5. FRONTEND WHATSAPP EXIBE AUTOMATICAMENTE                 │
│    - API retorna lead com label                            │
│    - Badge vermelho aparece ao lado do contato             │
│    - Atualização em tempo real (polling)                   │
└─────────────────────────────────────────────────────────────┘
```

---

## 📊 Normalização de Telefones

O sistema normaliza automaticamente números de telefone para garantir matching correto:

```javascript
// Entrada (qualquer formato)
"31991335259"
"5531991335259"
"+5531991335259"
"(31) 99133-5259"
"+55 31 99133-5259"

// Saída (sempre padronizado)
"+5531991335259"

// Matching no WhatsApp
"+5531991335259@s.whatsapp.net" → Match com "+5531991335259"
```

---

## 🔍 Como Verificar se Está Funcionando

### 1. Logs do Servidor (Startup)
```
✅ [SEED] 7 labels padrão criadas com sucesso!
🔄 [FormSync] Executando sincronização de formulários do Supabase...
📊 [FormPoller] Encontradas 3 submissions não sincronizadas
✅ [FormSync] Sincronização concluída: 3 submissions enfileiradas
```

### 2. Logs da API (Requisições)
```
📊 [GET /api/leads/whatsapp-status] Buscando status de leads...
📋 Encontradas 7 labels ativas para matching
📱 Lead: Clara Costa | Status: completed | Label: Reprovado formulário
✅ Retornando 3 leads processados
```

### 3. Frontend (Console do Browser)
```
🔄 [Polling] Leads atualizados: 3 leads
✅ Atualizando conversa Clara Costa: {
  old: { formStatus: "not_sent" },
  new: { formStatus: "completed", qualificationStatus: "rejected" }
}
```

---

## 🚨 Troubleshooting

### ❌ Etiquetas não aparecem no WhatsApp

**Verificar:**
1. Supabase está configurado? → Ver logs "✅ Supabase configurado"
2. Há form_submissions? → Acessar Supabase SQL Editor e rodar:
   ```sql
   SELECT COUNT(*) FROM form_submissions;
   ```
3. Sincronização está rodando? → Ver logs "🔄 [FormSync] Executando"

**Solução:**
```bash
# Forçar sincronização manual
curl -X POST http://localhost:5000/api/whatsapp-complete/sync-from-supabase
```

### ❌ Etiqueta errada está aparecendo

**Verificar ordem de prioridade:**
1. Match Exato tem prioridade sobre Parcial
2. Labels com qualificationStatus específico têm prioridade sobre null
3. Se dois matches iguais, usa a primeira encontrada (ordem no banco)

**Solução:**
Verificar no banco se a label está correta:
```sql
SELECT * FROM whatsapp_labels WHERE ativo = true ORDER BY ordem;
```

### ❌ Sincronização não acontece

**Verificar:**
1. Background jobs iniciaram? → Ver logs "✅ Todas as filas de background jobs inicializadas"
2. Automação iniciada? → Ver logs "🚀 Automação de detecção de novos clientes iniciada"

**Solução:**
Reiniciar o servidor:
```bash
npm run dev
```

---

## 📝 Arquivos Importantes

**Backend:**
- `server/routes/formularios-complete.ts` - Endpoints principais (whatsapp-status, batch)
- `server/routes/whatsapp-complete.ts` - Endpoint de sync manual
- `server/formularios/services/leadSync.ts` - Lógica de sincronização
- `server/lib/databaseSeed.js` - Criação das 7 labels padrão
- `server/index.ts` - Startup automático (linha 218-306)

**Frontend:**
- `src/features/whatsapp-platform/contexts/LeadStatusContext.tsx` - Polling e cache
- `src/components/FormStatusBadge.tsx` - Exibição visual das labels

**Database Schema:**
- `shared/db-schema.ts` - Tabelas `leads` e `whatsapp_labels`

---

## ✅ Garantias de Funcionamento

✅ **Após Export/Import:**
- Labels são recriadas automaticamente no primeiro startup
- Sincronização inicia sozinha após conectar Supabase
- Não requer nenhuma configuração manual

✅ **Sem Histórico de Chat:**
- Todo código está documentado
- Sistema auto-configura no startup
- Apenas precisa dos Secrets do Supabase

✅ **Performance:**
- Polling a cada 2 minutos (não sobrecarrega API)
- Background jobs assíncronos (não trava servidor)
- Cache inteligente (reduz requests desnecessários)

✅ **Segurança:**
- Normalização de telefones previne duplicatas
- Validação de dados antes de salvar
- Logs detalhados para debug

---

**Última Atualização:** 10 de Novembro de 2025  
**Versão:** 1.0 - Sistema Totalmente Automático  
**Status:** ✅ Produção - Testado e Funcionando
