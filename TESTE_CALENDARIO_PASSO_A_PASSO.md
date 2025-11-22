# 🧪 TESTE DO CALENDÁRIO - PASSO A PASSO

## 📍 Onde Encontrar os Eventos do Workspace

### Passo 1: Vá para o Calendário
```
Login: daviemericko@gmail.com
Senha: 123456
URL: /plataforma/calendario
```

### Passo 2: ROLE A PÁGINA PARA BAIXO! ⬇️

**IMPORTANTE:** Os eventos estão listados ABAIXO do calendário visual!

Você deve ver uma seção com o título:
```
📅 Todas as Reuniões
```

### Passo 3: Encontre os Cards dos Eventos

Você deve ver 2 cards de eventos:

**Card 1:**
```
📋 Implementar sistema de autenticação
Data: 15 de novembro
👆 Clique neste card para abrir o workspace
[Botão Azul: Abrir Workspace]
```

**Card 2:**
```
📋 Corrigir bug no formulário de contato  
Data: 10 de novembro
👆 Clique neste card para abrir o workspace
[Botão Azul: Abrir Workspace]
```

### Passo 4: Clique no Botão "Abrir Workspace"

O botão é **AZUL** e fica na parte inferior de cada card do evento.

### Passo 5: Verificar Redirecionamento

Deve redirecionar para:
```
/plataforma/workspace/board/board-example
```

---

## 🐛 Se NÃO aparecer os eventos:

### Opção A: Selecione um dia específico no calendário

1. Clique no dia **10** (novembro) no calendário visual
2. Ou clique no dia **15** (novembro)
3. Os eventos daquele dia devem aparecer abaixo

### Opção B: Force um Hard Refresh

```
Ctrl + Shift + R (Windows/Linux)
Cmd + Shift + R (Mac)
```

### Opção C: Limpe o cache

1. Abra DevTools (F12)
2. Clique com botão direito no ícone de refresh
3. Selecione "Empty Cache and Hard Reload"

---

## 📊 O Que Você DEVE Ver:

```
┌─────────────────────────────────────┐
│  Calendário de Reuniões             │
│  [novembro de 2025]                 │
│  ┌───┬───┬───┬───┬───┬───┬───┐    │
│  │Dom│Seg│Ter│Qua│Qui│Sex│Sáb│    │
│  ├───┼───┼───┼───┼───┼───┼───┤    │
│  │   │   │   │   │   │   │ 1 │    │
│  │...│...│...│...│...│...│...│    │
│  │ 9 │⭐10│ 11│ 12│ 13│ 14│⭐15│    │ <- Eventos aqui
│  │...│...│...│...│...│...│...│    │
│  └───┴───┴───┴───┴───┴───┴───┘    │
└─────────────────────────────────────┘

⬇️ ROLE PARA BAIXO ⬇️

┌─────────────────────────────────────┐
│  📅 Todas as Reuniões               │
│  • 2 eventos                        │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│ 📋 Implementar sistema de...       │
│ Data: 15 de novembro                │
│ Horário: Dia todo                   │
│                                     │
│ 👆 Clique neste card para abrir...  │
│                                     │
│ [    Abrir Workspace    ] <- AZUL  │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│ 📋 Corrigir bug no formulário...    │
│ Data: 10 de novembro                │
│ Horário: Dia todo                   │
│                                     │
│ 👆 Clique neste card para abrir...  │
│                                     │
│ [    Abrir Workspace    ] <- AZUL  │
└─────────────────────────────────────┘
```

---

## 🔍 Console de Debug

Abra o console (F12) e quando clicar no botão, deve aparecer:

```javascript
[CalendarPage] Button workspace clicked - Desktop: {id: "workspace_board_board-example_card-1", ...}
[CalendarPage] Event clicked: {id: "workspace_board_board-example_card-1", ...}
[CalendarPage] Redirecting to: board board-example
```

---

## ❌ Troubleshooting

### Não vejo a seção "Todas as Reuniões"

**Causa:** Os eventos não estão sendo carregados

**Solução:**
1. Verifique se fez login
2. Faça hard refresh (Ctrl+Shift+R)
3. Abra o console e procure por erros

### Vejo a seção mas está vazia

**Causa:** Pode haver filtro ativo

**Solução:**
1. Procure por um botão "Ver todos"
2. Ou clique em um dia específico no calendário (10 ou 15)

### O botão não funciona

**Causa:** JavaScript não carregou

**Solução:**
1. Limpe o cache do navegador
2. Faça hard refresh
3. Verifique console por erros

---

**Última atualização:** 08/11/2025 19:37
