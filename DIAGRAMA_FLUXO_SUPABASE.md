# 🎯 Diagrama de Fluxo - Supabase ExecutiveAI Pro

## 📊 Visão Geral da Arquitetura

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        EXECUTIVEAI PRO                                   │
│                                                                           │
│  ┌──────────────────────┐                  ┌──────────────────────────┐ │
│  │  Frontend (React)    │                  │   Backend (Express)      │ │
│  │  ─────────────────   │                  │   ──────────────────     │ │
│  │  • Workspace Pages   │◄────API Calls────┤   • Auth Middleware     │ │
│  │  • Formulários UI    │                  │   • Routes & Services   │ │
│  │  • Produto Manager   │────────┐         │   • Auto-Sync Jobs      │ │
│  │  • Dashboard Exec    │        │         │   • Cache Manager       │ │
│  └──────────────────────┘        │         └──────────────────────────┘ │
│                                  │                      ▲                │
│                                  │                      │                │
│                                  ▼                      ▼                │
│         ┌────────────────────────────────────────────────────┐          │
│         │           DUAL DATABASE SYSTEM                      │          │
│         │                                                     │          │
│         │  ┌──────────────────┐    ┌──────────────────────┐ │          │
│         │  │ PostgreSQL Local │    │  Supabase (Cloud)    │ │          │
│         │  │ ──────────────── │    │  ─────────────────   │ │          │
│         │  │ • app_settings*  │    │ • workspace_pages    │ │          │
│         │  │ • users          │    │ • workspace_dbs      │ │          │
│         │  │ • leads          │◄───┤ • workspace_boards   │ │          │
│         │  │ • whatsapp_labels│sync│ • forms              │ │          │
│         │  │ • credentials    │    │ • form_submissions   │ │          │
│         │  │ • sessions       │    │ • products           │ │          │
│         │  │ • config tables  │    │ • suppliers          │ │          │
│         │  └──────────────────┘    │ • resellers          │ │          │
│         │                           │ • categories         │ │          │
│         │  *Aqui serão salvas      │ • print_queue        │ │          │
│         │   as credenciais após    │ • files (+ Storage)  │ │          │
│         │   migração!              │ • dashboard_v5_base  │ │          │
│         │                           └──────────────────────┘ │          │
│         └────────────────────────────────────────────────────┘          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Fluxo de Inicialização

```
┌──────────────────────────────────────────────────────────────────┐
│ STARTUP DO SERVIDOR (server/index.ts)                            │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ 1. VERIFICAR SECRETS                                              │
│    ──────────────────                                             │
│    • REACT_APP_SUPABASE_URL ✅                                   │
│    • REACT_APP_SUPABASE_ANON_KEY ✅                              │
│    • JWT_SECRET ✅                                               │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ 2. AUTO-CONNECT SUPABASE (supabaseAutoConnect.ts)                │
│    ──────────────────────────────────────────                    │
│    Função: autoConnectSupabase()                                 │
│    • Valida credenciais dos Secrets                              │
│    • Cria cliente global do Supabase                             │
│    • Testa conexão com 12 tabelas                                │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ 3. TESTE DE TABELAS (Paralelo)                                   │
│    ───────────────────────────                                   │
│    ✅ workspace_pages          ✅ forms                          │
│    ✅ workspace_databases      ✅ form_submissions               │
│    ✅ workspace_boards         ✅ products                       │
│                                ✅ suppliers                       │
│                                ✅ resellers                       │
│                                ✅ categories                      │
│                                ✅ print_queue                     │
│                                ✅ files                           │
│                                ✅ dashboard_completo_v5_base      │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ 4. RELATÓRIO DE STATUS                                            │
│    ───────────────────────                                        │
│    ✅ Supabase: 12/12 tabelas conectadas                         │
│    📊 URL: https://axrvyrpefpntacuibyds.supabase.co             │
│    🎯 Sistema pronto!                                            │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│ 5. INICIAR BACKGROUND JOBS                                        │
│    ──────────────────────────                                     │
│    • Form Submission Poller (2 min) ✅                           │
│    • WhatsApp Label Sync (2 min) ✅                              │
│    • Client Monitor (2 min) ✅                                   │
│    • Limit Monitor (5 min) ✅                                    │
└──────────────────────────────────────────────────────────────────┘
```

---

## 🔀 Fluxo de Requisição - Exemplo Workspace

```
┌────────────────┐
│   Frontend     │  Usuário cria nova página no Workspace
│   (React)      │
└────────┬───────┘
         │
         │ POST /api/workspace/save
         │ Body: { pages: [...], boards: [...] }
         ▼
┌────────────────────────────────────────┐
│  Backend - workspace.ts                │
│  ──────────────────────                │
│  1. Autentica via JWT                  │
│  2. Extrai clientId e tenantId         │
└────────┬───────────────────────────────┘
         │
         │ getDynamicSupabaseClient(clientId)
         ▼
┌────────────────────────────────────────┐
│  supabaseClient.ts                     │
│  ──────────────────                    │
│  Ordem de busca de credenciais:        │
│  1. Parâmetros da requisição ❌       │
│  2. Banco (app_settings) ❌           │
│  3. Secrets (REACT_APP_*) ✅ ATUAL    │
│  4. null (fallback) ❌                │
└────────┬───────────────────────────────┘
         │
         │ Cliente Supabase criado
         ▼
┌────────────────────────────────────────┐
│  Supabase Cloud API                    │
│  ──────────────────────                │
│  supabase.from('workspace_pages')      │
│    .upsert(pagesData)                  │
└────────┬───────────────────────────────┘
         │
         │ ✅ Dados salvos
         ▼
┌────────────────────────────────────────┐
│  Response ao Frontend                  │
│  ──────────────────────                │
│  { success: true, message: '...' }     │
└────────────────────────────────────────┘
```

---

## 🔄 Sincronização Automática de Formulários

```
┌─────────────────────────────────────────────────────────────┐
│ BACKGROUND JOB - A cada 2 minutos                            │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│ formSubmissionPoller.ts - Classe FormSubmissionPoller       │
│ ──────────────────────────────────────────────────────       │
│ 1. Busca última sincronização (localStorage)                │
│ 2. Query: WHERE updated_at > lastSync                        │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│ Supabase Cloud - form_submissions                           │
│ ────────────────────────────────────                        │
│ SELECT * FROM form_submissions                              │
│ WHERE updated_at > '2025-11-13 21:00:00'                    │
│ ORDER BY updated_at ASC                                     │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│ leadSync.ts - syncLeadFromSubmission()                      │
│ ────────────────────────────────────────                    │
│ Para cada submission:                                       │
│ 1. Normaliza telefone (+55XX...)                            │
│ 2. Calcula pontuação (score)                                │
│ 3. Determina status (approved/rejected)                     │
│ 4. Mapeia etiqueta WhatsApp                                 │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│ PostgreSQL Local - leads                                    │
│ ────────────────────────                                    │
│ INSERT INTO leads (phone, name, status, label_id, ...)      │
│ ON CONFLICT (phone) DO UPDATE ...                           │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│ PostgreSQL Local - whatsapp_labels                          │
│ ────────────────────────────────────                        │
│ UPDATE leads SET label_id = (                               │
│   SELECT id FROM whatsapp_labels                            │
│   WHERE name = 'Aprovado formulário'                        │
│ )                                                            │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│ ✅ RESULTADO                                                │
│ ────────────────────────────────────                        │
│ • Lead criado/atualizado no PostgreSQL                      │
│ • Etiqueta aplicada automaticamente                         │
│ • Pronto para exibir no WhatsApp                            │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎨 Mapeamento de Etiquetas WhatsApp

```
form_submissions.status       leads.status          whatsapp_labels.name
─────────────────────────────────────────────────────────────────────────
draft/incomplete         →    incomplete       →    🟡 Formulário incompleto
completed + approved     →    approved         →    🟢 Aprovado formulário
completed + rejected     →    rejected         →    🔴 Reprovado formulário
completed + pending      →    pending          →    🟠 Reunião pendente
meeting_scheduled        →    meeting_set      →    🔵 Reunião marcada
qualified                →    consultant       →    🟣 Consultor
(novo contato sem form)  →    initial_contact  →    ⚪ Contato inicial
```

---

## 📦 Upload de Arquivos (Faturamento)

```
┌────────────────┐
│   Frontend     │  Usuário faz upload de arquivo
└────────┬───────┘
         │
         │ POST /api/billing/upload
         │ FormData: { file: File, category: 'receipt' }
         ▼
┌────────────────────────────────────────┐
│  Backend - billing.ts                  │
│  ──────────────────                    │
│  1. Valida arquivo (tipo, tamanho)     │
│  2. Gera ID único (nanoid)             │
└────────┬───────────────────────────────┘
         │
         │ uploadToSupabase(file, bucket: 'receipts')
         ▼
┌────────────────────────────────────────┐
│  Supabase Storage                      │
│  ──────────────────                    │
│  1. Upload físico do arquivo           │
│  2. Retorna URL pública                │
│  URL: https://xxx.supabase.co/         │
│       storage/v1/object/public/        │
│       receipts/abc123.pdf              │
└────────┬───────────────────────────────┘
         │
         │ Arquivo salvo, URL retornada
         ▼
┌────────────────────────────────────────┐
│  Supabase DB - files                   │
│  ──────────────────                    │
│  INSERT INTO files (                   │
│    id, file_name, file_url,            │
│    file_size, category, ...            │
│  )                                     │
└────────┬───────────────────────────────┘
         │
         │ (Opcional) Webhook N8N para OCR
         ▼
┌────────────────────────────────────────┐
│  PostgreSQL Local - files (cache)      │
│  ──────────────────────────            │
│  Cache local para performance          │
│  + Metadados de OCR (se processado)    │
└────────────────────────────────────────┘
```

---

## 🔧 Migração: Secrets → Banco de Dados

### ANTES (Atual)

```
┌──────────────────────────────────────┐
│  Replit Secrets                      │
│  ──────────────────                  │
│  REACT_APP_SUPABASE_URL=https://...  │
│  REACT_APP_SUPABASE_ANON_KEY=eyJ...  │
└──────────┬───────────────────────────┘
           │
           │ process.env.REACT_APP_SUPABASE_URL
           ▼
┌──────────────────────────────────────┐
│  supabaseClient.ts                   │
│  ──────────────────                  │
│  const url = process.env...          │
│  const key = process.env...          │
│  createClient(url, key) ✅           │
└──────────────────────────────────────┘
```

### DEPOIS (Migrado)

```
┌──────────────────────────────────────┐
│  UI de Configuração                  │
│  ──────────────────                  │
│  /configuracoes/supabase             │
│  [Formulário com URL e Anon Key]     │
└──────────┬───────────────────────────┘
           │
           │ POST /api/config/supabase
           │ { supabaseUrl, supabaseAnonKey }
           ▼
┌──────────────────────────────────────┐
│  config.ts (Backend)                 │
│  ──────────────────                  │
│  INSERT INTO app_settings (          │
│    supabase_url,                     │
│    supabase_anon_key                 │
│  ) VALUES (?, ?)                     │
└──────────┬───────────────────────────┘
           │
           │ Credenciais salvas no banco
           ▼
┌──────────────────────────────────────┐
│  PostgreSQL - app_settings           │
│  ──────────────────                  │
│  id    | supabase_url  | supabase_.. │
│  uuid  | https://...   | eyJ...      │
└──────────┬───────────────────────────┘
           │
           │ SELECT supabase_url, supabase_anon_key
           │ FROM app_settings LIMIT 1
           ▼
┌──────────────────────────────────────┐
│  supabaseClient.ts                   │
│  ──────────────────                  │
│  const settings = await db.select()  │
│    .from(appSettings).limit(1)       │
│  createClient(                       │
│    settings[0].supabaseUrl,          │
│    settings[0].supabaseAnonKey       │
│  ) ✅                                │
└──────────────────────────────────────┘
```

---

## 🔍 Ordem de Prioridade das Credenciais

```
┌─────────────────────────────────────────────────────────┐
│ getSupabaseClient() - server/lib/supabaseClient.ts      │
└─────────────────────────────────────────────────────────┘
                         │
        ┌────────────────┼────────────────┐
        │                │                │
        ▼                ▼                ▼
┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│ 1. PARAMS    │  │ 2. BANCO DB  │  │ 3. SECRETS   │
│ ────────────│  │ ────────────│  │ ────────────│
│ headers:     │  │ app_settings │  │ env vars     │
│ x-supabase-* │  │ table        │  │ REACT_APP_*  │
│              │  │              │  │              │
│ ❌ Não usado│  │ 🎯 DESTINO  │  │ ✅ ATUAL    │
│ (multi-tenant│  │ (após migrar)│  │              │
│  avançado)   │  │              │  │              │
└──────────────┘  └──────────────┘  └──────────────┘
        │                │                │
        └────────────────┼────────────────┘
                         │
                         ▼
               ┌──────────────────┐
               │ Cliente Supabase │
               │ ────────────────│
               │ createClient(url,│
               │   anonKey)       │
               └──────────────────┘
```

---

## 📊 Estatísticas do Projeto

```
╔═══════════════════════════════════════════════════════════════╗
║               EXECUTIVEAI PRO - ESTATÍSTICAS                   ║
╚═══════════════════════════════════════════════════════════════╝

📊 Tabelas Supabase:        12 tabelas em 5 módulos
📂 Arquivos de Conexão:     15 arquivos principais
🔄 Background Jobs:         4 processos automáticos
⏱️  Intervalo de Sync:      2 minutos (formulários)
🎯 Taxa de Sucesso:         100% (todas tabelas conectadas)

🏷️  Etiquetas WhatsApp:     7 etiquetas automáticas
📋 Form Submissions:        5 sincronizadas (exemplo atual)
💾 Storage:                 1 bucket (receipts)

┌───────────────────────────────────────────────────────────────┐
│ Módulo        │ Tabelas │ Rotas API │ Hooks Frontend │ Status │
├───────────────────────────────────────────────────────────────┤
│ Workspace     │    3    │     5     │       1        │   ✅   │
│ Formulários   │    2    │     8     │       5        │   ✅   │
│ Produto       │    5    │     6     │       5        │   ✅   │
│ Faturamento   │    1    │     4     │       2        │   ✅   │
│ Dashboard     │    1    │     3     │       1        │   ✅   │
└───────────────────────────────────────────────────────────────┘
```

---

## 🚦 Status Atual vs. Após Migração

| Aspecto | ATUAL (Secrets) | APÓS MIGRAÇÃO (DB) |
|---------|----------------|-------------------|
| **Configuração** | Replit Secrets | UI + Banco de Dados |
| **Facilidade** | Requer acesso ao Replit | Qualquer admin via UI |
| **Segurança** | ✅ Secrets criptografados | ✅ Banco encriptado |
| **Auditoria** | ❌ Sem histórico | ✅ created_at, updated_at |
| **Multi-tenant** | ❌ Uma config global | ✅ Config por cliente |
| **Rollback** | ❌ Difícil | ✅ Histórico no banco |
| **Backup** | ✅ Auto (Replit) | ✅ Auto (PostgreSQL) |

---

**Documento Criado:** 13 de Novembro de 2025  
**Próximo Passo:** Implementar UI de configuração  
**Status:** ✅ Arquitetura 100% mapeada
