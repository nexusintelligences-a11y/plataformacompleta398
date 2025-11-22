# ✅ GUIA DE TESTE - Preservação 100% das Personalizações de Formulários

## 🚨 CRÍTICO: Execute PRIMEIRO a Migração SQL Completa!

### Passo 1: Executar Nova Migração SQL no Supabase

**IMPORTANTE**: Execute o arquivo `supabase-migration-forms-COMPLETE.sql` (NÃO o anterior!)

1. Abra o [Supabase Dashboard](https://app.supabase.com)
2. Selecione seu projeto
3. Vá em **SQL Editor** (menu lateral esquerdo)
4. Clique em **New Query**
5. Abra o arquivo `supabase-migration-forms-COMPLETE.sql` no seu editor
6. **COPIE TODO O CONTEÚDO** e cole no SQL Editor
7. Clique em **Run** (ou pressione Ctrl+Enter)
8. Aguarde a execução - você verá mensagens de sucesso no console
9. ✅ Verifique que aparece: "MIGRAÇÃO 100% COMPLETA"

---

## 📋 Checklist Completo de Personalização

### ✅ DESIGN CONFIG (design_config JSONB)
- [ ] **Cores**:
  - [ ] Cor Primária (primary)
  - [ ] Cor Secundária (secondary)
  - [ ] Cor de Fundo (background)
  - [ ] Cor do Texto (text)
- [ ] **Tipografia**:
  - [ ] Família da Fonte (fontFamily) - Ex: Inter, Poppins, Roboto
  - [ ] Tamanho do Título (titleSize) - Ex: xs, sm, base, lg, xl, 2xl, 3xl, 4xl
  - [ ] Tamanho do Texto (textSize) - Ex: xs, sm, base, lg, xl
- [ ] **Logo**:
  - [ ] Upload de Logo (logo URL)
  - [ ] Alinhamento da Logo (logoAlign) - left, center, right
  - [ ] Tamanho da Logo (logoSize) - 32px a 200px
  - [ ] Cores Extraídas (extractedColors) - array de cores em HSL
  - [ ] Paletas de cores sugeridas baseadas na logo
- [ ] **Espaçamento**:
  - [ ] Spacing - compact, comfortable, spacious

### ✅ WELCOME PAGE CONFIG (welcome_config JSONB) - ✨ NOVO!
- [ ] **Título** (title) - Título da página de boas-vindas
- [ ] **Descrição** (description) - Descrição principal
- [ ] **Texto do Botão** (buttonText) - Ex: "Começar", "Iniciar", "Vamos lá!"
- [ ] **Logo da Welcome Page** (logo) - URL da logo específica
- [ ] **Tamanho do Título** (titleSize) - xs a 4xl
- [ ] **Descrição Estendida** (extendedDescription) - Texto adicional
- [ ] **Alinhamento da Logo** (logoAlign) - left, center, right

### ✅ QUESTIONS/ELEMENTS (questions JSONB)
- [ ] **QuestionElement** (Pergunta com pontuação):
  - [ ] Tipo de pergunta: multiple-choice ou text
  - [ ] Opções com pontos (se multiple-choice)
  - [ ] Pontos da pergunta
  - [ ] Campo obrigatório (required)
  - [ ] Estilo personalizado (style)
- [ ] **HeadingElement** (Título):
  - [ ] Nível do título: h1, h2, h3
  - [ ] Texto do título
  - [ ] Estilo personalizado
- [ ] **TextElement** (Parágrafo/Texto Rico):
  - [ ] Conteúdo do texto
  - [ ] Estilo personalizado
- [ ] **PageBreakElement** (Quebra de Página):
  - [ ] Label da página
  - [ ] Mostrar linha divisória

**Estilos de Elementos** (ElementStyleConfig):
- [ ] Alinhamento (alignment) - left, center, right
- [ ] Tamanho da fonte (fontSize) - xs a 4xl
- [ ] Peso da fonte (fontWeight) - normal, medium, semibold, bold
- [ ] Italic, Underline, Strikethrough
- [ ] Cor do texto (textColor)
- [ ] Cor de fundo (backgroundColor)
- [ ] Padding e Margin

### ✅ SCORE TIERS (score_tiers JSONB)
- [ ] **Tier de Pontuação**:
  - [ ] Label do tier (ex: "Iniciante", "Intermediário", "Avançado")
  - [ ] Pontuação mínima (minScore)
  - [ ] Pontuação máxima (maxScore)
  - [ ] Descrição do tier
  - [ ] Se qualifica (qualifies) - true/false

### ✅ COMPLETION PAGE (completion_page_id + completion_pages table)
- [ ] **Textos**:
  - [ ] Título da página (title)
  - [ ] Subtítulo (subtitle)
  - [ ] Mensagem de sucesso (successMessage)
  - [ ] Mensagem de falha (failureMessage)
  - [ ] Texto adicional de agradecimento (additional_thank_you_text) - ✨ NOVO!
- [ ] **Exibição**:
  - [ ] Mostrar pontuação (showScore)
  - [ ] Mostrar badge do tier (showTierBadge)
- [ ] **Call-to-Action**:
  - [ ] Texto do CTA (ctaText)
  - [ ] URL do CTA (ctaUrl)
- [ ] **Conteúdo**:
  - [ ] Conteúdo customizado (customContent)
- [ ] **Design**:
  - [ ] Cores específicas (incluindo cores de ícones de sucesso/erro)
  - [ ] Tipografia
  - [ ] Logo e alinhamento
  - [ ] Espaçamento

### ✅ CAMPOS GERAIS
- [ ] Título do formulário (title)
- [ ] Descrição do formulário (description)
- [ ] Slug personalizado (slug)
- [ ] Status (status) - draft, published
- [ ] Tags (tags) - JSONB array
- [ ] Pontuação mínima para aprovação (passing_score)

---

## 🧪 Teste Prático - Passo a Passo

### 1. Criar Formulário de Teste Completo

1. Acesse a plataforma de formulários
2. Clique em **"Criar Novo Formulário"** ou **"Novo Formulário"**
3. Preencha:
   - **Título**: "Formulário de Teste Completo - 100% Personalização"
   - **Descrição**: "Este formulário testa TODAS as funcionalidades de personalização"

### 2. Personalizar Design

1. Vá para a aba **"Design"** ou **"Personalização Visual"**
2. **Upload de Logo**:
   - Faça upload de uma logo (qualquer imagem PNG/JPG)
   - Ajuste o tamanho da logo usando o slider (teste com 120px)
   - Escolha o alinhamento (teste com "Centro")
   - **IMPORTANTE**: Aguarde as cores serem extraídas da logo
   - Clique em uma das paletas sugeridas para aplicar
3. **Cores Manuais** (ou use as sugeridas):
   - Cor Primária: Escolha uma cor (ex: azul)
   - Cor Secundária: Escolha outra cor
   - Cor de Fundo: Branco ou cinza claro
   - Cor do Texto: Cinza escuro ou preto
4. **Tipografia**:
   - Fonte: Escolha "Poppins" ou "Roboto"
   - Tamanho do Título: Escolha "3xl"
   - Tamanho do Texto: Escolha "lg"
5. **Espaçamento**:
   - Escolha "Confortável"

### 3. Configurar Welcome Page

1. Vá para a seção **"Welcome Page"** ou **"Página de Boas-Vindas"**
2. Preencha:
   - **Título**: "Bem-vindo ao Teste Completo!"
   - **Descrição**: "Este formulário irá testar se TODAS as personalizações são salvas"
   - **Texto do Botão**: "Vamos começar!" (teste customizado)
   - **Tamanho do Título**: "4xl"
   - **Descrição Estendida**: "Teste de preservação 100% de dados"
   - Se houver opção de logo separada, faça upload ou deixe vazio

### 4. Adicionar Elementos/Perguntas

Adicione os seguintes elementos para testar TODOS os tipos:

**Elemento 1 - Heading (Título)**:
- Tipo: Heading (H1)
- Texto: "Seção 1: Informações Básicas"
- Estilo: Centralized, Bold, cor azul

**Elemento 2 - Text (Parágrafo)**:
- Tipo: Text
- Conteúdo: "Este é um texto de introdução. Por favor, responda as perguntas abaixo."
- Estilo: Italic

**Elemento 3 - Pergunta Multiple Choice**:
- Tipo: Pergunta (Multiple Choice)
- Texto: "Qual é o seu nível de experiência?"
- Opções:
  - Iniciante (5 pontos)
  - Intermediário (10 pontos)
  - Avançado (15 pontos)
- Marcar como obrigatória

**Elemento 4 - Page Break**:
- Tipo: Page Break
- Label: "Próxima Seção"
- Mostrar linha: Sim

**Elemento 5 - Pergunta de Texto**:
- Tipo: Pergunta (Text)
- Texto: "Qual é o seu nome completo?"
- Pontos: 5
- Marcar como obrigatória

### 5. Configurar Score Tiers

1. Vá para a seção **"Pontuação"** ou **"Score Tiers"**
2. Configure a pontuação mínima: **10 pontos**
3. Adicione Tiers:
   - **Tier 1**:
     - Label: "Iniciante"
     - Min: 0, Max: 10
     - Descrição: "Nível básico"
     - Qualifica: Não
   - **Tier 2**:
     - Label: "Intermediário"
     - Min: 11, Max: 15
     - Descrição: "Nível médio"
     - Qualifica: Sim
   - **Tier 3**:
     - Label: "Avançado"
     - Min: 16, Max: 20
     - Descrição: "Nível expert"
     - Qualifica: Sim

### 6. Configurar Completion Page (Página de Conclusão)

1. Vá para a seção **"Completion Page"** ou **"Página de Conclusão"**
2. Preencha:
   - **Título**: "Parabéns! Você concluiu o teste"
   - **Subtítulo**: "Obrigado por participar"
   - **Mensagem de Sucesso**: "Você atingiu a pontuação necessária! Entraremos em contato."
   - **Mensagem de Falha**: "Infelizmente você não atingiu a pontuação mínima desta vez."
   - **Texto Adicional de Agradecimento**: "Agradecemos muito sua participação!" ← ✨ TESTE ESTE CAMPO NOVO
   - **Mostrar Pontuação**: Sim
   - **Mostrar Badge do Tier**: Sim
   - **CTA Text**: "Voltar ao site"
   - **CTA URL**: "https://exemplo.com"
3. Se houver aba de **"Design da Completion Page"**, personalize também as cores

### 7. Configurar Campos Gerais

1. **Slug**: Digite "teste-completo-100"
2. **Status**: Marque como "Published" ou "Publicado"
3. **Tags**: Adicione tags como ["teste", "completo", "validação"]

### 8. SALVAR o Formulário

1. Clique em **"Salvar"** ou **"Save Form"**
2. **AGUARDE** a confirmação de que foi salvo com sucesso
3. **ANOTE O ID** do formulário criado (estará na URL ou mensagem de sucesso)

---

## 🔍 Validação - Verificar no Supabase

### 1. Acessar Supabase Table Editor

1. Abra o [Supabase Dashboard](https://app.supabase.com)
2. Vá em **Table Editor** (menu lateral)
3. Selecione a tabela **`forms`**
4. Encontre o formulário que você acabou de criar (pelo ID ou título)
5. Clique para expandir e ver todos os campos

### 2. Verificar Campos JSONB

**design_config**:
```json
{
  "colors": {
    "primary": "hsl(...)",
    "secondary": "hsl(...)",
    "background": "hsl(...)",
    "text": "hsl(...)"
  },
  "typography": {
    "fontFamily": "Poppins",
    "titleSize": "3xl",
    "textSize": "lg"
  },
  "logo": "http://...",
  "logoAlign": "center",
  "logoSize": 120,
  "extractedColors": ["hsl(...)", "hsl(...)", ...],
  "spacing": "comfortable"
}
```

**welcome_config** ← ✨ NOVO!:
```json
{
  "title": "Bem-vindo ao Teste Completo!",
  "description": "Este formulário irá testar...",
  "buttonText": "Vamos começar!",
  "titleSize": "4xl",
  "extendedDescription": "Teste de preservação 100% de dados",
  "logoAlign": "center"
}
```

**questions**:
```json
[
  {
    "type": "heading",
    "id": "...",
    "text": "Seção 1: Informações Básicas",
    "level": 1,
    "style": {...}
  },
  {
    "type": "text",
    "id": "...",
    "content": "Este é um texto...",
    "style": {...}
  },
  {
    "type": "question",
    "id": "...",
    "text": "Qual é o seu nível de experiência?",
    "questionType": "multiple-choice",
    "options": [
      {"id": "...", "text": "Iniciante", "points": 5},
      {"id": "...", "text": "Intermediário", "points": 10},
      {"id": "...", "text": "Avançado", "points": 15}
    ],
    "required": true
  },
  {
    "type": "pageBreak",
    "id": "...",
    "label": "Próxima Seção",
    "showLine": true
  },
  ...
]
```

**score_tiers**:
```json
[
  {
    "id": "...",
    "label": "Iniciante",
    "minScore": 0,
    "maxScore": 10,
    "description": "Nível básico",
    "qualifies": false
  },
  ...
]
```

### 3. Verificar Outros Campos

- ✅ **title**: "Formulário de Teste Completo - 100% Personalização"
- ✅ **description**: "Este formulário testa TODAS as funcionalidades..."
- ✅ **slug**: "teste-completo-100"
- ✅ **status**: "published"
- ✅ **tags**: ["teste", "completo", "validação"]
- ✅ **passing_score**: 10
- ✅ **completion_page_id**: UUID (se você criou completion page separada)

### 4. Verificar Completion Page (se criada)

1. Vá para a tabela **`completion_pages`**
2. Encontre a completion page vinculada ao formulário
3. Verifique:
   - ✅ **title**, **subtitle**, **success_message**, **failure_message**
   - ✅ **additional_thank_you_text** ← ✨ NOVO! "Agradecemos muito sua participação!"
   - ✅ **cta_text**, **cta_url**
   - ✅ **design_config** (JSONB com cores customizadas)

---

## 🧪 Teste de Edição e Recuperação

### 1. Editar o Formulário

1. Volte para a plataforma de formulários
2. Abra o formulário que você criou
3. Clique em **"Editar"**
4. **VERIFIQUE** que TODAS as personalizações foram carregadas:
   - Logo está visível?
   - Cores estão corretas?
   - Welcome page config está completa?
   - Todos os elementos/perguntas estão lá?
   - Score tiers estão configurados?
   - Completion page está personalizada?

### 2. Fazer Alterações

1. Mude a cor primária para uma cor diferente
2. Altere o texto do botão da welcome page para "Iniciar Teste!"
3. Adicione um novo elemento/pergunta
4. **SALVE** novamente

### 3. Verificar no Supabase Novamente

1. Volte ao Supabase Table Editor
2. Atualize a visualização (F5)
3. Verifique que as mudanças foram salvas:
   - Cor primária mudou?
   - buttonText da welcome_config mudou para "Iniciar Teste!"?
   - Novo elemento foi adicionado ao array questions?

---

## ✅ Checklist de Validação Final

- [ ] Script SQL `supabase-migration-forms-COMPLETE.sql` foi executado com sucesso
- [ ] Formulário foi criado com TODAS as personalizações
- [ ] Todos os campos JSONB foram salvos corretamente no Supabase:
  - [ ] design_config completo
  - [ ] welcome_config completo (campos novos!)
  - [ ] questions com todos os tipos de elementos
  - [ ] score_tiers configurado
- [ ] Completion page foi criada com additional_thank_you_text
- [ ] Formulário pode ser editado e carrega TODAS as personalizações
- [ ] Alterações são salvas corretamente no Supabase
- [ ] NENHUM campo foi perdido ou ficou vazio indevidamente

---

## 🎉 Conclusão

Se TODOS os itens acima foram verificados e estão funcionando:

✅ **100% DAS PERSONALIZAÇÕES ESTÃO SENDO PRESERVADAS!**

O sistema está agora completamente integrado com Supabase e preserva:
- ✨ Design completo (cores, logo, tipografia, spacing)
- ✨ Welcome page completa (todos os campos, incluindo novos)
- ✨ Elementos/perguntas com estilos individuais
- ✨ Score tiers
- ✨ Completion page customizada
- ✨ Campos gerais (slug, tags, status)

---

## 🐛 Problemas Comuns

### "welcome_config não está sendo salvo"
- Certifique-se de que executou o script `supabase-migration-forms-COMPLETE.sql` (não o anterior)
- Reinicie o servidor backend após executar a migração

### "Cores extraídas da logo não aparecem"
- Aguarde alguns segundos após o upload da logo
- Verifique o console do navegador para erros

### "Elementos não aparecem após salvar"
- Verifique que o campo `questions` no Supabase é um array JSONB válido
- Certifique-se de que está usando Supabase (não Postgres local)

---

## 📞 Suporte

Se encontrar qualquer problema ou campo que não está sendo salvo/recuperado:
1. Verifique o console do navegador (F12)
2. Verifique os logs do servidor backend
3. Consulte os arquivos de documentação:
   - `INSTRUÇÕES_MIGRAÇÃO_SUPABASE.md`
   - `RESUMO_CONFIGURAÇÃO_SUPABASE.md`
