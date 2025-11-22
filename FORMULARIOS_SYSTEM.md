# Sistema de Formulários - Guia Técnico

## 📋 Visão Geral
Este documento detalha como o sistema de formulários funciona no ExecutiveAI Pro, incluindo rotas, integração com Supabase e arquitetura.

## 🗺️ Estrutura de Rotas

### Frontend (Dual Router System)

#### 1. React Router DOM (Main Router)
**Localização:** `src/platforms/desktop/DesktopApp.tsx`

```tsx
<Route 
  path="/formulario/*" 
  element={
    <ProtectedRoute>
      <DesktopLayout>
        <FormularioPage />
      </DesktopLayout>
    </ProtectedRoute>
  } 
/>
```

#### 2. Wouter (Sub-Router)
**Localização:** `src/features/formularios-platform/App.tsx`

```tsx
<Router base="/formulario">
  <Route path="/admin/formularios">
    <FormularioLayout>
      <VerFormularios />
    </FormularioLayout>
  </Route>
  
  <Route path="/admin/editar/:id">
    <FormularioLayout>
      <EditarFormulario />
    </FormularioLayout>
  </Route>
  
  <Route path="/admin/formularios/:id/respostas">
    <FormularioLayout>
      <FormularioRespostas />
    </FormularioLayout>
  </Route>
</Router>
```

### Rotas Finais (Como o usuário acessa)
- 📝 **Lista de Formulários:** `/formulario/admin/formularios`
- ✏️ **Editar Formulário:** `/formulario/admin/editar/:id`
- 📊 **Ver Respostas:** `/formulario/admin/formularios/:id/respostas`
- 🌐 **Formulário Público:** `/formulario/:companySlug/form/:id`
- 🔗 **Formulário por Token:** `/formulario/f/:token`

## 🔌 Backend - Arquitetura de Rotas

### ⚠️ IMPORTANTE: Dois arquivos, apenas um usado!

#### ✅ ARQUIVO ATIVO: `server/routes/formularios-complete.ts`
**Status:** REGISTRADO e EM USO
**Registro:** `registerFormulariosCompleteRoutes(app)` em `server/routes.ts`

**Endpoints principais:**
```typescript
// Forms
GET    /api/forms                          // Lista todos os formulários
GET    /api/forms/:id                      // Busca formulário específico
POST   /api/forms                          // Cria novo formulário
PUT    /api/forms/:id                      // Atualiza formulário
DELETE /api/forms/:id                      // Deleta formulário

// Submissions
GET    /api/forms/:id/submissions          // Lista respostas de um formulário
GET    /api/submissions                    // Lista todas as respostas
GET    /api/submissions/:id                // Busca resposta específica
POST   /api/forms/:id/submit               // Submete resposta

// Configuration
GET    /api/formularios/config/ativo       // Busca formulário ativo
POST   /api/formularios/config/ativo       // Define formulário ativo
```

#### ❌ ARQUIVO NÃO USADO: `server/routes/forms.ts`
**Status:** NÃO REGISTRADO
**Exporta:** `formsRoutes`
**⚠️ AVISO:** Este arquivo NUNCA é importado ou registrado em `server/routes.ts`

**NÃO MODIFIQUE ESTE ARQUIVO!** Todas as alterações devem ser feitas em `formularios-complete.ts`

## 🗄️ Integração Supabase

### Fluxo de Dados

```
┌─────────────────────────────────────────────────────────────┐
│ 1. Frontend faz requisição para /api/forms                 │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────┐
│ 2. Backend chama getSupabaseClient()                        │
│    - Busca credenciais da tabela supabase_config (PG local)│
│    - Descriptografa credenciais                             │
│    - Cria cliente Supabase ou retorna null                  │
└───────────────────────────┬─────────────────────────────────┘
                            │
              ┌─────────────┴─────────────┐
              │                           │
┌─────────────▼────────┐    ┌────────────▼────────────┐
│ 3a. SE Supabase OK   │    │ 3b. SE não configurado  │
│ - Busca do Supabase  │    │ - Busca do PostgreSQL   │
│ - Retorna dados      │    │ - Retorna dados locais  │
└──────────────────────┘    └─────────────────────────┘
```

### Configuração do Supabase

**Onde configurar:**
- Interface: `/configuracoes` (Settings Page)
- Banco de dados: Tabela `supabase_config`

**Credenciais armazenadas:**
```sql
CREATE TABLE supabase_config (
  id SERIAL PRIMARY KEY,
  supabase_url TEXT NOT NULL,          -- Criptografado
  supabase_anon_key TEXT NOT NULL,     -- Criptografado
  supabase_bucket TEXT DEFAULT 'receipts',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

### Verificação de Configuração

**Nos logs do servidor, você verá:**
```
✅ [SUPABASE] Credenciais carregadas e descriptografadas do banco de dados
✅ Cliente Supabase criado com sucesso
🔍 [GET /api/forms] Buscando do Supabase com contador de respostas...
📊 [SUPABASE] 7 formulário(s) encontrado(s)
```

**Se não configurado:**
```
❌ [SUPABASE] Credenciais não encontradas no banco de dados
🔍 [GET /api/forms] Buscando do PostgreSQL local...
```

## 📦 Estrutura de Arquivos

### Frontend
```
src/
├── features/
│   └── formularios-platform/
│       ├── App.tsx                    # Sub-router (Wouter)
│       ├── pages/
│       │   ├── VerFormularios.tsx     # Lista de formulários
│       │   ├── EditarFormulario.tsx   # Editor de formulários
│       │   └── FormularioRespostas.tsx # Visualização de respostas
│       └── components/
│           └── FormularioLayout.tsx   # Layout da plataforma
└── platforms/
    └── desktop/
        ├── DesktopApp.tsx             # Main router (React Router)
        └── pages/
            └── FormularioPage.tsx     # Wrapper que renderiza FormulariosApp
```

### Backend
```
server/
├── routes/
│   ├── formularios-complete.ts        # ✅ ATIVO - Todas as rotas de formulários
│   ├── forms.ts                       # ❌ NÃO USADO - Ignorar
│   └── routes.ts                      # Registra todas as rotas
├── formularios/
│   ├── utils/
│   │   └── supabaseClient.ts         # Gerenciamento do cliente Supabase
│   └── services/
│       └── leadService.ts            # Lógica de negócio
└── lib/
    └── credentialsManager.ts         # Criptografia de credenciais
```

## 🧪 Testando o Sistema

### 1. Login
```
URL: http://localhost:5000/login
Email: daviemericko@gmail.com
Senha: 123456
```

### 2. Acessar Formulários
```
URL: http://localhost:5000/formulario/admin/formularios
```

### 3. Verificar Supabase
```
URL: http://localhost:5000/configuracoes
```
- Verifique se as credenciais do Supabase estão configuradas
- Teste a conexão clicando em "Testar Conexão"

### 4. Verificar Logs do Backend
```bash
# Deve mostrar:
✅ [SUPABASE] Credenciais carregadas e descriptografadas do banco de dados
🔍 [GET /api/forms] Buscando do Supabase com contador de respostas...
📊 [SUPABASE] X formulário(s) encontrado(s)
```

## 🚨 Problemas Comuns

### 1. Página 404 ao acessar formulários
**Problema:** Acessando `/formularios` ao invés de `/formulario/admin/formularios`

**Solução:** 
- Use a rota correta: `/formulario/admin/formularios`
- O sub-router tem base `/formulario`

### 2. Formulários não aparecem
**Problema:** Supabase não configurado

**Solução:**
1. Acesse `/configuracoes`
2. Configure as credenciais do Supabase
3. Teste a conexão
4. Recarregue a página de formulários

### 3. API retorna erro 500
**Problema:** `formularios-complete.ts` não está registrado

**Solução:**
Verifique em `server/routes.ts`:
```typescript
import { registerFormulariosCompleteRoutes } from "./routes/formularios-complete";

// ...

registerFormulariosCompleteRoutes(app);
```

### 4. Mudanças no código não aparecem
**Problema:** Servidor não reiniciou

**Solução:**
```bash
# Reiniciar workflow
npm run dev
```

## 📝 Checklist de Exportação/Importação

Antes de exportar o projeto, verifique:

- [ ] Arquivo `server/routes/forms.ts` NÃO está sendo modificado
- [ ] Todas as mudanças estão em `server/routes/formularios-complete.ts`
- [ ] Rotas registradas em `server/routes.ts` incluem `registerFormulariosCompleteRoutes`
- [ ] Supabase configurado via `/configuracoes`
- [ ] Testes funcionando em `/formulario/admin/formularios`
- [ ] Documentação atualizada em `replit.md`

Após importar o projeto, teste:

1. Login funciona
2. Rota `/formulario/admin/formularios` carrega
3. Formulários aparecem (do Supabase ou local)
4. Criar/editar formulários funciona
5. Ver respostas funciona

## 🔧 Manutenção

### Adicionar novo endpoint
**Local:** `server/routes/formularios-complete.ts`

```typescript
export function registerFormulariosCompleteRoutes(app: Express) {
  // Adicione aqui
  app.get("/api/forms/novo-endpoint", async (req, res) => {
    // Seu código
  });
}
```

### Adicionar nova rota frontend
**Local:** `src/features/formularios-platform/App.tsx`

```tsx
<Route path="/admin/nova-rota">
  <FormularioLayout>
    <NovoComponente />
  </FormularioLayout>
</Route>
```

**Acesso:** `/formulario/admin/nova-rota`

## 📚 Referências

- **Supabase Client:** `server/formularios/utils/supabaseClient.ts`
- **Credential Manager:** `server/lib/credentialsManager.ts`
- **Database Schema:** `shared/db-schema.ts`
- **Main Documentation:** `replit.md`

---

**Última atualização:** 16 de Novembro de 2025
**Status:** ✅ Sistema funcionando e integrado com Supabase
