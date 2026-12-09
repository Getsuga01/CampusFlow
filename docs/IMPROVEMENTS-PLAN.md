# CampusFlow - Improvement Plan for Portfolio

## Project Overview
CampusFlow é uma aplicação estilo monday.com para estudantes de tecnologia, ajudando no dia a dia universitário. Atualmente é um arquivo HTML único que pode ser deployado no Vercel com Supabase para banco de dados.

## Objetivos para Portfolio
- Demonstrar full-stack skills (frontend + backend + deployment)
- Mostrar boas práticas de segurança e arquitetura
- Projetar experiência de usuário para edição acadêmica
- Integrar bancos de dados relacionais (PostgreSQL/Supabase)
- Mostrar capacidade de melhorar e expandir sistemas existentes

## Melhorias Prioritárias

### 1. Supabase Integration (Backend)
**Arquivo:** `src/05_data.html`
**Problemas atuais:**
- RLS policies são abertas para `anon` (qualquer um com a chave edita)
- Sem integração com Supabase Auth
- Dados não têm validação por usuário

**Melhorias:**
- Criar políticas RLS por usuário usando `auth.uid()`
- Integrar `supabase.auth.signup/signin`
- Persistir sessão via provedor do Supabase
- Migração segura de dados locais → Supabase

### 2. Code Editor Enhancement (Frontend)
**Arquivo:** `src/07_views.html` (seção code modal)
**Problemas atuais:**
- Suporte limitado a ~12 linguagens
- Realce baseado em regex simples
- Sem número de linha avançado

**Melhorias:**
- Adicionar mais linguagens (Rust, Go, Rust, etc.)
- Melhorar o tokenizer com suporte a strings multilinha
- Adicionar preview em tempo real
- Exportar como PDF/arquivo

### 3. Interface & UX Polish (Frontend)
**Arquivos:** `src/01_head.html`, `src/02_body.html`
**Problemas atuais:**
- Design padrão, poderia ser mais refinado
- Animações básicas
- Estados de loading ausentes

**Melhorias:**
- Tokens de design sistematizados
- Micro-interações em botões e campos
- Estados de loading esqueléticos
- Animações de transição entre views

### 4. Template Library Expansion (Frontend)
**Arquivo:** `src/04_seed.html`
**Problemas atuais:**
- 7 templates básicos
- Focados em Ciência da Computação
- Pouca variedade de áreas

**Melhorias:**
- Templates para: Engenharia, Sistemas, Dados, Design
- Templates de projetos em grupo
- Templates de carreira/estágio
- Templates de estudo de línguas

### 5. Dashboard & Analytics (Frontend)
**Arquivo:** `src/07_views.html` (seção renderDash)
**Problemas atuais:**
- KPIs genéricos
- Pouca relevância para estudantes
- Gráficos básicos

**Melhorias:**
- KPIs estudantis: itens por disciplina, prazos próximos, progresso de estudo
- Gráficos de progresso ao longo do semestre
- Visualização de "próximas entregas" mais inteligente
- Statísticas de concluído vs. em andamento por curso

## Técnicas Utilizadas
- Pura HTML/CSS/JS (nenhuma dependência externa)
- CSP ativa para segurança
- localStorage + BroadcastChannel para sincronização entre abas
- Supabase PostgreSQL opcional
- JWT-like tokens HS256 para sessão
- build.sh para gerar index.html a partir de src/

## Deploy Vercel
- `vercel.json` já está configurado com headers de segurança
- Framework preset: "Other"
- Root directory: `/campusflow`
- Comando de build: `bash build.sh` (ou deixar vazio pois index.html está na raiz)

## Próximos Passos
1. Aplicar melhorias de Supabase com RLS por usuário
2. Expandir biblioteca de templates
3. Melhorar code editor e visualização
4. Polishing de interface (design tokens, micro-interações)
5. Testar deploy no Vercel
6. Criar documentação de portfolio