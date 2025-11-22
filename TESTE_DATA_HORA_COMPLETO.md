# Guia de Teste: Campos de Data e Hora no Workspace

## ✅ Correções Implementadas

Mudei todos os campos de data de `type="date"` para `type="datetime-local"` em:

1. **Database (Visualização de Tabela)** - `DatabaseView.tsx`
2. **Quadro/Kanban (Campos Personalizados)** - `CardCustomFieldsSection.tsx`
3. **Formulários** - `FormView.tsx`

---

## 🧪 Plano de Testes Exaustivo

### Pré-requisito
1. Faça login com: `daviemericko@gmail.com` / `123456`
2. Navegue até: **Workspace** no menu lateral

---

### ✅ TESTE 1: Database (Visualização de Tabela)

**Passos:**
1. No Workspace, clique em **"+ Nova Database"** na sidebar
2. Abra a database criada
3. Clique em **"+ Adicionar propriedade"** (no cabeçalho da tabela)
4. Escolha o tipo: **"Data"**
5. Nomeie como: "Reunião Importante"
6. Clique no campo de data na primeira linha

**✅ Resultado Esperado:**
- Deve abrir um picker que permite selecionar:
  - ✅ **Data** (dia/mês/ano)
  - ✅ **Hora** (horas:minutos)
- Exemplo de valor: `2025-11-08T14:30`

**Teste Adicional:**
- Adicione mais uma linha e insira: `2025-12-25T09:00`
- Verifique se os valores são salvos corretamente
- Recarregue a página (F5) e confirme que os valores persistem

---

### ✅ TESTE 2: Quadro/Kanban (Campos Personalizados)

**Passos:**
1. No Workspace, clique em **"+ Novo Quadro"** na sidebar
2. Abra o quadro criado
3. Crie um novo card (botão "+" em qualquer coluna)
4. Clique no card para abrir os detalhes
5. Na sidebar direita, procure **"⚙️ Configurações do Card"**
6. Clique em **"+ Adicionar Campo Personalizado"**
7. Escolha:
   - Nome: "Prazo Final"
   - Tipo: **"Data"** (deve mostrar "Data e Hora" agora)
8. Clique no campo que apareceu

**✅ Resultado Esperado:**
- Deve abrir um picker que permite selecionar:
  - ✅ **Data** (dia/mês/ano)
  - ✅ **Hora** (horas:minutos)
- O label deve mostrar "Data e Hora" (não apenas "Data")

**Teste Adicional:**
- Adicione vários cards com diferentes datas/horas
- Verifique se ao mover cards entre colunas os valores permanecem
- Teste editar um valor existente

---

### ✅ TESTE 3: Formulários (FormView)

**Passos:**
1. Crie ou abra uma **Database** existente
2. Na barra superior, clique no dropdown de visualizações
3. Selecione **"Formulário"** (ícone de documento)
4. Configure o formulário (se necessário)
5. Verifique se há algum campo do tipo "Data"
6. Se não houver, volte para a view de Tabela e adicione um campo "Data"
7. Retorne para a view de Formulário

**✅ Resultado Esperado:**
- O campo de data no formulário deve permitir:
  - ✅ Selecionar **data completa**
  - ✅ Selecionar **hora**

---

### ✅ TESTE 4: Página (Editor)

**Nota:** As páginas não possuem campos personalizados de data nativamente. Elas são documentos de texto livre com blocos.

**Verificação:**
- Páginas funcionam normalmente como editores de texto
- Não há campos de data para testar aqui
- ✅ Confirmado: páginas não foram afetadas pelas mudanças

---

## 🔍 Checklist de Validação Final

Após todos os testes, verifique:

- [ ] **Database**: Campo de data aceita data + hora ✓
- [ ] **Quadro**: Campo personalizado de data aceita data + hora ✓
- [ ] **Formulário**: Campo de data aceita data + hora ✓
- [ ] Label correto: "Data e Hora" aparece no Kanban ✓
- [ ] Valores persistem após reload da página ✓
- [ ] Não há erros no console do navegador ✓

---

## 📊 Formato dos Valores

Os valores serão salvos no formato ISO 8601:
```
YYYY-MM-DDTHH:mm
```

Exemplo:
- `2025-11-08T14:30` = 8 de novembro de 2025 às 14:30
- `2025-12-25T09:00` = 25 de dezembro de 2025 às 9:00

---

## ⚠️ Possíveis Problemas e Soluções

### Problema: "O campo só mostra data, sem hora"
**Solução:** Limpe o cache do navegador (Ctrl+Shift+Del) e recarregue (F5)

### Problema: "Valores não são salvos"
**Solução:** Verifique se não há erros no console (F12) e reporte

### Problema: "Campo está desabilitado/cinza"
**Solução:** Verifique se a página/database não está bloqueada (ícone de cadeado)

---

## ✅ Status das Correções

| Componente | Arquivo | Status |
|------------|---------|--------|
| Database View | `DatabaseView.tsx` | ✅ Corrigido |
| Kanban/Board | `CardCustomFieldsSection.tsx` | ✅ Corrigido |
| Form View | `FormView.tsx` | ✅ Corrigido |

---

## 🎯 Próximos Passos

Após validar todos os testes acima:
1. Confirme que tudo funciona ✓
2. Teste cenários de uso real (agendar reuniões, prazos, etc.)
3. Verifique se há outros lugares que precisam de campos de data/hora

---

**Última atualização:** 08 de novembro de 2025
**Testado por:** Aguardando teste do usuário
