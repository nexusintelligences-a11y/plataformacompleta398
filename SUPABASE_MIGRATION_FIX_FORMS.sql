-- =====================================================
-- MIGRAÇÃO COMPLETA: Adicionar Colunas Faltantes
-- =====================================================
-- Execute TUDO no Supabase SQL Editor
-- Tempo: ~30 segundos
-- =====================================================

-- 1. Adicionar colunas na tabela FORMS
ALTER TABLE forms 
  ADD COLUMN IF NOT EXISTS elements JSONB DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS welcome_config JSONB,
  ADD COLUMN IF NOT EXISTS welcome_title TEXT,
  ADD COLUMN IF NOT EXISTS welcome_message TEXT;

-- 2. Adicionar coluna na tabela WORKSPACE_PAGES
ALTER TABLE workspace_pages 
  ADD COLUMN IF NOT EXISTS theme_id TEXT;

-- 3. Adicionar coluna na tabela WORKSPACE_BOARDS
ALTER TABLE workspace_boards 
  ADD COLUMN IF NOT EXISTS theme_id TEXT;

-- 4. 🔥 CRÍTICO: Recarregar o cache do PostgREST
NOTIFY pgrst, 'reload schema';

-- 5. Verificar colunas adicionadas
SELECT 'forms' as tabela, column_name, data_type
FROM information_schema.columns 
WHERE table_name = 'forms' 
  AND column_name IN ('elements', 'welcome_config', 'welcome_title', 'welcome_message')

UNION ALL

SELECT 'workspace_pages' as tabela, column_name, data_type
FROM information_schema.columns 
WHERE table_name = 'workspace_pages' 
  AND column_name = 'theme_id'

UNION ALL

SELECT 'workspace_boards' as tabela, column_name, data_type
FROM information_schema.columns 
WHERE table_name = 'workspace_boards' 
  AND column_name = 'theme_id'

ORDER BY tabela, column_name;

-- 6. Mensagem de sucesso
DO $$
BEGIN
  RAISE NOTICE '✅ MIGRAÇÃO CONCLUÍDA COM SUCESSO!';
  RAISE NOTICE '✅ Tabela forms: +4 colunas (elements, welcome_config, welcome_title, welcome_message)';
  RAISE NOTICE '✅ Tabela workspace_pages: +1 coluna (theme_id)';
  RAISE NOTICE '✅ Tabela workspace_boards: +1 coluna (theme_id)';
  RAISE NOTICE '🔄 Cache do PostgREST RECARREGADO!';
  RAISE NOTICE '🎯 Agora você pode salvar formulários com logos!';
END $$;
