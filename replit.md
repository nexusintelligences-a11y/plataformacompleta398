# ExecutiveAI Pro - Replit Configuration

## Overview
ExecutiveAI Pro is a full-stack Business Management SaaS Platform designed to centralize and automate key business operations. It provides an integrated suite of tools including an executive dashboard, advanced workspace features (Notion-style with rich editing and database functionalities), and critical third-party integrations to streamline management and communication. Key capabilities include real-time metrics, WhatsApp Business integration, biometric authentication, Google Calendar synchronization, banking integration (Pluggy for Brazilian banks), and PWA support with push notifications. The platform is built with a multi-tenant architecture, ensuring secure and efficient operation for multiple organizations.

## Replit Setup (Completed November 22, 2025)

This project has been successfully imported and configured for the Replit environment:

**Environment:**
- Node.js 20.19.3 installed and configured
- PostgreSQL database created and connected via DATABASE_URL
- JWT_SECRET generated and configured in environment variables
- SESSION_SECRET automatically provided by Replit

**Development Workflow:**
- Command: `npm run dev`
- Runs integrated Express + Vite development server on port 5000
- Frontend accessible through Replit webview with proper host configuration
- Hot Module Replacement (HMR) configured for Replit domain

**Deployment Configuration:**
- Type: Autoscale (stateless web application)
- Build: `npm run build:prod`
- Run: `npm start`
- Port: 5000 (automatically exposed for web preview)

**Current Status:**
- ✅ Application running successfully in development mode
- ✅ Frontend login page rendering correctly
- ✅ Database connected and functional
- ✅ Multi-tenant architecture active with complete isolation
- ✅ Hash-based mock data generator ensures tenant separation
- ✅ Server starts without critical errors (port 5000)
- ⚠️ Optional services (Supabase, Redis, etc.) not configured - configure via `/configuracoes` when needed

**Default Login:**
- Email: admin@example.com
- Password: Check server logs on first startup for generated credentials

## User Preferences
No specific user preferences were provided in the original `replit.md` file.

## System Architecture
The application features a full-stack architecture with a clear separation between frontend and backend.

**Frontend:**
-   **Frameworks:** React 18 with TypeScript and Vite.
-   **Styling:** Tailwind CSS, Radix UI, and Shadcn/ui for a modern and responsive user interface.
-   **State Management & Routing:** React Query (TanStack) for data fetching and caching, React Router DOM for main routing, Wouter for sub-application routing.
-   **UI/UX:** Emphasizes a professional appearance, supports PWA installation and push notifications, and includes biometric authentication. Automatically detects mobile vs desktop for appropriate UI rendering.
-   **Routing:** Utilizes a dual-router system: React Router DOM for primary routes (e.g., `/formulario/*`) and Wouter for sub-application routing within the Formulários Platform (e.g., `/formulario/admin/formularios`).

**Backend:**
-   **Framework:** Express.js with TypeScript.
-   **Database:** PostgreSQL, managed with Drizzle ORM.
-   **Authentication:** JWT and session-based authentication.
-   **Architecture:** Multi-tenant design with complete isolation - each login/dashboard is 100% independent with separate credentials stored in tenant-specific configurations.
-   **Core Features:** Includes robust authentication, database connectivity, background job queues, rate limiting, and file upload support.
-   **Forms System:** All forms functionality is handled through `server/routes/formularios-complete.ts`, integrating with Supabase for forms and submissions.
-   **Multi-Tenant Isolation:** Complete data separation between tenants with explicit tenantId filtering on all queries and configurations. See Multi-Tenant Security section below for details.

**CPF Compliance Consultant System:**
-   **Architecture:** Employs a dual Supabase setup: "Supabase Cliente" for forms/workspace data and "Supabase Master" for a global, multi-tenant CPF compliance cache.
-   **Features:** Multi-tenant isolation, intelligent cache reuse for BigDataCorp API, LGPD-compliant encryption (SHA-256 hash + AES-256 encryption), 60-day cache validity, and automatic cost tracking.
-   **Implementation:** Frontend (`/consultar-cpf`) provides tabs for new queries and historical data. Backend (`server/routes/compliance.ts`) handles query logic, cache management, and BigDataCorp API integration.

**Deployment & Development:**
-   **Environment:** Node.js 20 on Replit with built-in PostgreSQL.
-   **Workflow:** `npm run dev` for development, `npm run build` for production, `npm start` to run the production server.
-   **Database Management:** Drizzle ORM for schema synchronization (`npm run db:push`).

## External Dependencies
The project integrates with several third-party services and APIs:

-   **Supabase Cliente:** Used for synchronizing and storing form data, workspace pages, and boards.
-   **Supabase Master:** A dedicated Supabase instance for multi-tenant CPF compliance cache, storing `datacorp_checks`, `tenants_registry`, `compliance_audit_log`, and `form_submissions_compliance_tracking`.
-   **BigDataCorp API:** Integrated for Brazilian CPF compliance and judicial process queries, utilizing an intelligent cache system.
-   **Evolution API:** For WhatsApp Business integration.
-   **Google Calendar API:** For synchronizing calendar events.
-   **Pluggy Banking:** Integrates with over 200 Brazilian banks.
-   **Redis (e.g., Upstash):** Recommended for caching.
-   **Sentry:** For error monitoring and reporting.
-   **Resend:** For email delivery services.
-   **JWT_SECRET:** Essential for authentication.
-   **SESSION_SECRET & DATABASE_URL:** Auto-configured by Replit.
-   **CPF Compliance Consultant Secrets (Required):** `SUPABASE_MASTER_URL`, `SUPABASE_MASTER_SERVICE_ROLE_KEY`, `CHAVE_TOKEN` (BigDataCorp API key), `TOKEN_ID` (BigDataCorp token ID), `ENCRYPTION_KEY` (AES-256 for CPF data).

## Multi-Tenant Security Architecture

**Last Updated:** November 22, 2025

ExecutiveAI Pro implements complete multi-tenant isolation where each login/dashboard is 100% independent with zero cross-tenant data access.

### Security Fixes Implemented (November 22, 2025)

**Critical Security Enhancements:**

1. **Unique TenantId per Email Login** (`server/routes/multiTenantAuth.ts`)
   - Changed from fixed 'dev-user-1' for all dev logins to unique `dev-{sanitized_email}`
   - Each email address now generates isolated tenantId (e.g., `dev-user1@example_com`, `dev-user2@test_com`)
   - Prevents data mixing between different user logins

2. **Removed Global Credential Fallbacks** (`server/lib/multiTenantSupabase.ts`)
   - Disabled automatic fallback to shared credentials by default
   - Requires explicit `DEV_SUPABASE_FALLBACK=true` flag to enable global credentials
   - Prevents accidental credential sharing between tenants

3. **Hard-Fail for Missing Credentials** (`server/lib/multiTenantSupabase.ts`)
   - `getDynamicSupabaseClient()` now returns `null` when tenant credentials absent
   - No fallback to environment variables or shared credentials
   - Logs clear warnings: `[MULTI-TENANT] Cliente não disponível, retornando null`

4. **Session-Based TenantId Validation** (`server/routes/clients.ts`, `server/routes/billing.ts`)
   - Removed static tenant mappings (`clientTenantMapping`)
   - All routes now use `req.session.tenantId` directly
   - Returns HTTP 401 if session missing: `Sessão inválida - faça login novamente`
   - Removed insecure fallbacks to tenant '1'

5. **Tenant-Scoped Cache Functions** (`server/lib/cacheStrategies.ts`)
   - Created `cacheClientsListByTenant(tenantId, ...)` - accepts only tenantId
   - Created `invalidateClientsCacheByTenant(tenantId)` - tenant-specific invalidation
   - Cache keys format: `clients:tenant:{tenantId}:list` (prevents namespace collision)
   - Prevents cache pollution between tenants

6. **Dynamic Mock Data Generation per Tenant** (`server/routes/dashboard.ts`)
   - Replaced static mock data with hardcoded tenant_ids (`tenant_a`, `tenant_b`, `tenant_c`)
   - Created `generateMockDashboardData(tenantId)` function that generates unique mock data per tenant
   - Each tenant now sees their own isolated mock data with their specific tenantId
   - Prevents mock data leakage between tenants when Supabase not configured

7. **Graceful Service Initialization** (`server/lib/credentialsDb.ts`)
   - Updated `getSentryCredentials()` and `getResendCredentials()` to accept optional tenantId
   - Changed error logging to informational when called without tenantId at startup
   - Services initialize gracefully: "Serviço multi-tenant - será inicializado quando tenant estiver disponível"
   - Prevents confusing error messages during server startup

8. **Hash-Based Mock Data Generator** (`server/lib/mockDataGenerator.ts`)
   - Created dedicated `MockDataGenerator` class for tenant-specific mock data
   - Uses MD5 crypto hashing with field-specific seeds: `crypto.createHash('md5').update('${tenantId}:${field}:${index}')`
   - Hash markers embedded in outputs for verifiable uniqueness
   - Same tenant → same mock data (deterministic)
   - Different tenants → different mock data (isolated)
   - **Note:** Mock data is for development/testing only - production requires real credentials

**Files Modified:**
- `server/routes/multiTenantAuth.ts` - Unique tenantId generation
- `server/lib/multiTenantSupabase.ts` - Hard-fail without fallbacks
- `server/routes/clients.ts` - Session tenantId validation + tenant-scoped cache
- `server/routes/billing.ts` - Removed fallbacks to '1'
- `server/lib/cacheStrategies.ts` - New tenant-only cache helpers
- `server/routes/dashboard.ts` - Dynamic mock data generation + removed legacy arrays
- `server/lib/credentialsDb.ts` - Graceful service initialization without tenantId
- `server/lib/mockDataGenerator.ts` - **NEW** - Hash-based mock data generator

**Verified Behaviors:**
✅ Each login email generates unique, isolated tenantId (format: `dev-{email}`)
✅ No fallback to shared/global credentials
✅ All routes validate req.session.tenantId (401 if missing)
✅ Cache keys are tenant-specific without collision
✅ Mock data uses hash-based generation (MD5 crypto with tenant-specific seeds)
✅ Hash markers embedded in mock data (names, emails, phones) for verifiable uniqueness
✅ No legacy shared mock data arrays - all generation is per-request with tenant context
✅ Services initialize gracefully without alarming error messages
✅ Server starts successfully on port 5000 without critical errors
✅ Logs clearly show when tenant credentials missing (informational, not errors)

### Implementation Details

**1. Database Schema Isolation:**
- All 19 data and configuration tables have mandatory `tenantId` field WITHOUT defaults
- Tables include: `clients`, `leads`, `files`, `formSubmissions`, `completionPages`, `formTemplates`, `cachedTransactions`, `cachedInvoices`, `attachments`, `pluggyConfig`, `supabaseConfig`, `n8nConfig`, `googleCalendarConfig`, `redisConfig`, `sentryConfig`, `resendConfig`, `cloudflareConfig`, `betterStackConfig`, `evolutionApiConfig`
- All tables have indexed `tenantId` columns for performance
- **NO** `default('1')` values - every insert MUST specify explicit tenantId

**2. Credential Management (server/lib/credentialsDb.ts):**
- **Tenant-specific operations:** Use `getSupabaseCredentials(tenantId)` with explicit tenantId from `req.session.tenantId`
- **System-level operations:** Use `getSupabaseCredentialsFromEnv()` for background jobs and initialization
- All 9 credential functions require explicit tenantId:
  - `getSupabaseCredentials(tenantId)`, `getPluggyCredentials(tenantId)`, `getN8nCredentials(tenantId)`
  - `getRedisCredentials(tenantId)`, `getSentryCredentials(tenantId)`, `getResendCredentials(tenantId)`
  - `getCloudflareCredentials(tenantId)`, `getBetterStackCredentials(tenantId)`, `getEvolutionApiCredentials(tenantId)`

**3. Query Filtering:**
- **ALL** data queries filter by `tenantId` using `.where(eq(table.tenantId, req.session.tenantId))`
- Implemented in: `billing.ts`, `config.ts`, `formularios-complete.ts`, `whatsapp-complete.ts`
- **ALL** configuration CRUD operations (POST/PUT/DELETE) validate and filter by tenantId

**4. Validation & Testing:**
- Automated isolation test validates zero cross-tenant data leakage (`test-multi-tenant-isolation.ts`)
- Test confirms: Tenant A cannot see/modify Tenant B data, and vice versa
- Test coverage: clients, leads, and full CRUD isolation

### Security Guarantees

✅ **Zero Cross-Tenant Data Access:** Each tenant can ONLY access their own data  
✅ **Credential Isolation:** Configuration credentials are tenant-specific and encrypted  
✅ **Query Safety:** All database queries require explicit tenantId filtering  
✅ **No Default Fallbacks:** No silent fallback to tenant '1' - all operations require explicit tenantId  
✅ **Audit Trail:** All multi-tenant operations logged with tenant identification

### Production Deployment Requirements

**CRITICAL for Production:**
1. **Each tenant MUST have their own credentials configured** - Do NOT rely on shared environment variables
2. **Configure tenant-specific Supabase/Pluggy/etc credentials** via admin interface at `/configuracoes`
3. **Enable multi-tenant authentication** by setting `SUPABASE_OWNER_EMAIL` and `SUPABASE_OWNER_PASSWORD` environment variables
4. **Verify isolation** by running `tsx test-multi-tenant-isolation.ts` before go-live
5. **Monitor logs** for any `⚠️ [MULTI-TENANT]` warnings indicating fallback usage

### Development vs Production

**Development Mode (Current):**
- Multi-tenant authentication disabled (open access mode)
- Supabase not configured (using PostgreSQL local only)
- Fallback to environment variables allowed for testing

**Production Mode (Required):**
- Multi-tenant authentication enabled with owner credentials
- Each tenant has isolated Supabase/Pluggy/etc credentials
- NO fallbacks - missing credentials = access denied
- All tenants 100% independent

### Files & Architecture

**Key Implementation Files:**
- `shared/db-schema.ts` - Database schema with tenantId fields
- `server/lib/credentialsDb.ts` - Credential management with tenant isolation
- `server/lib/multiTenantSupabase.ts` - Supabase client provisioning
- `server/routes/billing.ts` - Billing routes with tenantId filtering
- `server/routes/config.ts` - Configuration routes with tenant validation
- `test-multi-tenant-isolation.ts` - Automated isolation test suite

### Migration Notes

**From Single-Tenant to Multi-Tenant:**
1. All existing data migrated with `tenantId = '1'` (default first tenant)
2. New tenants must configure their own credentials
3. Run `npm run db:push` to sync schema changes
4. Test isolation with `tsx test-multi-tenant-isolation.ts`