# ⚡ Quick Start - Etiquetas Automáticas WhatsApp

## 🎯 Para que o sistema funcione AUTOMATICAMENTE após importar

### ✅ Requisitos (4 secrets para funcionar completo)

**Para Sincronizar Formulários (Etiquetas Automáticas):**
1. **REACT_APP_SUPABASE_URL** - URL do seu projeto Supabase
2. **REACT_APP_SUPABASE_ANON_KEY** - Chave pública do Supabase

**Para Exibir no WhatsApp:**
3. **Evolution API URL** - Configure em `/configuracoes` após login
4. **Evolution API Key** - Configure em `/configuracoes` após login

**⚠️ IMPORTANTE:** As etiquetas são criadas e sincronizadas AUTOMATICAMENTE com apenas Supabase, mas para EXIBIR no WhatsApp você precisa conectar a Evolution API também.

**✅ FUNCIONA SEM HISTÓRICO DE CHAT:** O sistema atribui etiquetas para QUALQUER contato, mesmo que nunca tenha conversado no WhatsApp antes!

---

## 🔥 FUNCIONA SEM HISTÓRICO DE CHAT!

**✅ O sistema NÃO precisa de conversas anteriores!**

- Qualquer contato pode receber etiqueta, mesmo sem nunca ter conversado
- Labels são baseadas nos form_submissions do Supabase, não no histórico do WhatsApp
- Se um lead preencheu formulário mas nunca abriu WhatsApp, ele ainda recebe a etiqueta
- Fallback automático: contatos novos recebem "Contato inicial" (cinza)

**Exemplo:** Clara preenche formulário no Supabase → Automaticamente recebe etiqueta "Reprovado formulário" → Quando você abrir o WhatsApp dela, a etiqueta JÁ está lá!

---

## 🚀 O que acontece AUTOMATICAMENTE no startup

```
1. Servidor inicia (npm run dev)
   ↓
2. Sistema cria 7 etiquetas padrão no PostgreSQL
   ✅ Contato inicial (Cinza)
   ✅ Formulário incompleto (Amarelo)
   ✅ Aprovado formulário (Verde)
   ✅ Reprovado formulário (Vermelho)
   ✅ Reunião pendente (Laranja)
   ✅ Reunião marcada (Azul)
   ✅ Consultor (Roxo)
   ↓
3. Sistema conecta no Supabase automaticamente
   ✅ Busca credenciais dos Secrets
   ✅ Cria cliente Supabase
   ✅ Verifica tabela form_submissions
   ↓
4. Sistema sincroniza form_submissions para PostgreSQL
   ✅ Busca TODOS os form_submissions
   ✅ Normaliza telefones (ex: 31991335259 → +5531991335259)
   ✅ Cria/atualiza leads no PostgreSQL
   ✅ Atribui etiquetas automaticamente
   ↓
5. Sistema inicia sincronização contínua (background)
   ✅ Verifica novos formulários a cada 2 minutos
   ✅ Processa em fila assíncrona
   ✅ Atualiza etiquetas em tempo real
   ↓
6. Frontend WhatsApp exibe etiquetas automaticamente
   ✅ API retorna leads com labels
   ✅ Badges coloridas aparecem ao lado dos contatos
   ✅ Atualização automática via polling
```

---

## 📊 Verificação Rápida

### Logs que você deve ver no startup:

```bash
# 1. Criação das labels
✅ [SEED] 7 labels padrão criadas com sucesso!

# 2. Conexão com Supabase
✅ Supabase configurado: https://seu-projeto.supabase.co

# 3. Sincronização inicial
📊 3 submissions encontradas - sincronizando...
✅ Sincronização automática concluída: 3 leads sincronizados

# 4. Background jobs iniciados
✅ Todas as filas de background jobs inicializadas
🚀 Automação de detecção de novos clientes iniciada
⏰ [FormSync] Sincronização automática iniciada - verificação a cada 2 minutos
```

### Teste rápido da API:

```bash
# Ver todos os leads com etiquetas
curl http://localhost:5000/api/leads/whatsapp-status

# Forçar sincronização manual (opcional)
curl -X POST http://localhost:5000/api/whatsapp-complete/sync-from-supabase
```

---

## 🎨 Como as etiquetas são atribuídas

### Regra 1: Match Exato (Prioridade Alta)
```
formStatus + qualificationStatus = Etiqueta Específica

Exemplos do Supabase:
- passed: false → qualificationStatus: "rejected"
- passed: true → qualificationStatus: "approved"

Resultado:
- "completed" + "rejected" → 🔴 Reprovado formulário
- "completed" + "approved" → 🟢 Aprovado formulário
```

### Regra 2: Match Parcial (Prioridade Média)
```
Apenas formStatus (qualificationStatus = null)

Exemplos:
- "sent" + null → 🟡 Formulário enviado
- "incomplete" + null → 🟡 Formulário incompleto
```

### Regra 3: Fallback Padrão (Prioridade Baixa)
```
Nenhum formulário ou status desconhecido

- Qualquer caso → ⚪ Contato inicial
```

---

## 📱 Estrutura de Dados

### Tabela Supabase: `form_submissions`
```sql
CREATE TABLE form_submissions (
  id UUID PRIMARY KEY,
  contact_phone TEXT,           -- Ex: "31991335259"
  contact_name TEXT,
  total_score INTEGER,
  passed BOOLEAN,              -- true = aprovado, false = reprovado
  created_at TIMESTAMP
);
```

### Tabela PostgreSQL: `leads`
```sql
CREATE TABLE leads (
  id UUID PRIMARY KEY,
  telefone TEXT,               -- Ex: "31991335259"
  telefone_normalizado TEXT,   -- Ex: "+5531991335259"
  nome TEXT,
  form_status TEXT,           -- "completed", "sent", "incomplete", "not_sent"
  qualification_status TEXT,  -- "approved", "rejected", "pending", NULL
  pontuacao INTEGER,
  created_at TIMESTAMP
);
```

### Tabela PostgreSQL: `whatsapp_labels`
```sql
CREATE TABLE whatsapp_labels (
  id UUID PRIMARY KEY,
  nome TEXT,                   -- Ex: "Reprovado formulário"
  cor TEXT,                    -- Ex: "hsl(0, 84%, 60%)"
  form_status TEXT,           -- Para matching
  qualification_status TEXT,  -- Para matching (pode ser NULL)
  ordem INTEGER,              -- Para ordenação
  ativo BOOLEAN,
  created_at TIMESTAMP
);
```

---

## 🔄 Fluxo de Sincronização

### Passo a Passo (Automático)

1. **Usuário preenche formulário no Supabase**
   ```json
   {
     "contact_phone": "31991335259",
     "contact_name": "Clara Costa",
     "total_score": 5,
     "passed": false
   }
   ```

2. **Background job detecta (a cada 2 min)**
   ```
   📡 Buscando submissions do Supabase...
   📊 1 nova submission encontrada
   ```

3. **Sistema normaliza e processa**
   ```
   📞 Telefone: "31991335259" → "+5531991335259"
   📊 passed: false → qualificationStatus: "rejected"
   📊 Submission completa → formStatus: "completed"
   ```

4. **Sistema cria/atualiza lead**
   ```
   ➕ Criando novo lead para +5531991335259
   ✅ Lead criado com sucesso
   ```

5. **Sistema atribui etiqueta**
   ```
   🏷️ Match Exato: completed + rejected
   🏷️ Etiqueta: "Reprovado formulário" (Vermelho)
   ```

6. **Frontend recebe via API**
   ```json
   {
     "nome": "Clara Costa",
     "telefone": "+5531991335259",
     "label": {
       "nome": "Reprovado formulário",
       "cor": "hsl(0, 84%, 60%)"
     }
   }
   ```

7. **Badge aparece no WhatsApp**
   ```
   Clara Costa [🔴 Reprovado formulário]
   ```

---

## ⚙️ Configurações Avançadas (Opcional)

Todas essas variáveis têm valores padrão - só configure se quiser mudar:

```bash
# Intervalo de sincronização (padrão: 2 minutos)
FORM_SYNC_INTERVAL_MINUTES=2

# Habilitar/desabilitar sync (padrão: true)
FORM_SYNC_ENABLED=true

# Intervalo de detecção de novos clientes (padrão: 2 minutos)
CLIENT_DETECTION_INTERVAL_MINUTES=2

# Habilitar processamento automático (padrão: true)
AUTOMATION_PROCESSING_ENABLED=true
```

---

## 🔧 Troubleshooting

### ❌ "Etiquetas não aparecem"

**Verificar:**
1. Supabase está configurado?
   ```bash
   # Ver nos logs do servidor:
   ✅ Supabase configurado: https://...
   ```

2. Há form_submissions no Supabase?
   ```sql
   SELECT COUNT(*) FROM form_submissions;
   ```

3. Sincronização está rodando?
   ```bash
   # Ver nos logs:
   🔄 [FormSync] Executando sincronização...
   ```

**Solução:**
```bash
# Forçar sync manual
curl -X POST http://localhost:5000/api/whatsapp-complete/sync-from-supabase
```

---

### ❌ "Erro: Connection timeout"

**Causa:** Supabase não responde rápido o suficiente

**Solução:** O sistema já tem timeout de 5s - vai tentar em background
```
⚠️ Timeout ao buscar submissions - sincronização será executada em background
```

---

### ❌ "Etiqueta errada aparece"

**Verificar prioridade:**
1. Match Exato (formStatus + qualificationStatus) - **Maior prioridade**
2. Match Parcial (apenas formStatus) - **Média prioridade**
3. Fallback padrão - **Menor prioridade**

**Exemplo:**
```
Lead com: formStatus="completed", qualificationStatus="rejected"

Labels disponíveis:
1. "Reprovado formulário" (completed + rejected) ✅ Match Exato - ESCOLHIDA
2. "Formulário enviado" (completed + null)      ❌ Match Parcial - Ignorada
3. "Contato inicial" (not_sent + null)          ❌ Fallback - Ignorada
```

---

## 📚 Arquivos de Código Importantes

| Arquivo | O que faz |
|---------|-----------|
| `server/index.ts` (linha 195-306) | **Sincronização no startup** - Busca e sincroniza form_submissions |
| `server/lib/automationManager.ts` | **Background job** - Sincroniza a cada 2 minutos |
| `server/lib/databaseSeed.js` | **Criação das 7 labels** - Roda no startup se não existirem |
| `server/routes/formularios-complete.ts` | **APIs** - whatsapp-status e batch com labels |
| `server/formularios/services/leadSync.ts` | **Lógica de sync** - Normaliza telefone e cria leads |

---

## ✅ Checklist de Funcionamento

- [ ] Secrets configurados (SUPABASE_URL + ANON_KEY)
- [ ] Servidor iniciou sem erros
- [ ] Logs mostram "7 labels padrão criadas"
- [ ] Logs mostram "Supabase configurado"
- [ ] Logs mostram "X submissions sincronizadas"
- [ ] Logs mostram "Automation manager started"
- [ ] API /api/leads/whatsapp-status retorna dados
- [ ] Frontend WhatsApp exibe badges coloridas

**Se todos os itens estão ✅, o sistema está funcionando perfeitamente!**

---

## 🎉 Resumo

1. **Configure apenas 2 secrets** do Supabase
2. **Inicie o servidor** (`npm run dev`)
3. **Pronto!** Etiquetas funcionam automaticamente

**Nenhuma configuração manual necessária!**

---

**Documentação Completa:** [WHATSAPP_LABELS_AUTO_SYNC.md](WHATSAPP_LABELS_AUTO_SYNC.md)  
**Última Atualização:** 10 de Novembro de 2025  
**Status:** ✅ 100% Automático - Testado e Funcionando
