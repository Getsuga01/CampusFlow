# 🎓 CampusFlow

> Sua vida acadêmica em fluxos — quadros de trabalho acadêmico no estilo monday.com, em **um único arquivo HTML** (sem build, sem framework, sem backend obrigatório).

![HTML single-file](https://img.shields.io/badge/arquivo-%C3%BAnico%20HTML-orange) ![CSP](https://img.shields.io/badge/CSP-ativa-blue) ![Sessions](https://img.shields.io/badge/sess%C3%A3o-JWT--like%20(HS256)-green) ![Supabase](https://img.shields.io/badge/Supabase-ready-3ECF8E) ![LGPD](https://img.shields.io/badge/coleta%20de%20dados-zero-9cf)

![CampusFlow — visualização Kanban](docs/screenshot.png)

## 🚀 Como usar

- **Online**: GitHub Pages serve o app direto deste repositório (`index.html` na raiz);
- **Local**: baixe `index.html` e dê dois cliques — funciona offline, tudo no navegador;
- **Modo demo**: na tela de acesso, "Entrar como Ana (dono da demo)" abre com dados de exemplo.

## ✨ Recursos

| Área | O que tem |
| --- | --- |
| **Visualizações** | Tabela (edição inline + agregações Σ/⌀), Kanban (drag & drop), Calendário mensal e Painel com KPIs/gráficos SVG |
| **Colunas tipadas** | 13 tipos com render/validação/agregação próprios — texto, número, data, status, dropdown, pessoas, checkbox, estrelas, progresso, link, e-mail, telefone e **código** |
| **Automações** | Construtor gatilho → ação (mudar campo, mover para grupo, comentar) com guarda anti-ciclo |
| **Campo Código** | Realce de sintaxe próprio para 12 linguagens, numeração de linhas, copiar/baixar/editar — feito para entregas de labs de Ciência da Computação |
| **Colaboração leve** | Comentários por item, histórico de atividade, sino de notificações, busca global, papéis (Proprietário/Membro/Visualizador) |
| **Dados** | Modo local (localStorage + tempo real entre abas via BroadcastChannel) ou PostgreSQL no Supabase com tempo real (`campusflow_supabase.sql` incluso) |
| **UX** | Tema claro/escuro sem flash, responsivo, favicon e Open Graph embutidos |

## 🔐 Segurança & privacidade

- **Sessão por token JWT-like** (HS256 via WebCrypto): assinatura verificada a cada carregamento, validade de 7 dias com renovação deslizante, `jti` por emissão, segredo de assinatura exclusivo do navegador;
- **Limitador de força bruta**: 5 falhas de login → bloqueio de 30s;
- **CSP ativa** (`default-src 'none'`): bloqueia scripts externos, embeds e envio de formulários para fora;
- **Sanitização**: `esc()` em toda renderização de HTML, `safeUrl()` bloqueia `javascript:` em links, `safeColor()` nas cores vindas de dados — atacado e testado em navegador (nome de item com `<img onerror>`, link malicioso, cor com CSS injection: todos inertes);
- **Privacidade**: zero coleta — sem analytics, cookies de rastreamento, CDNs ou terceiros; senha guardada só como hash SHA-256; exportação e exclusão de dados na mão do usuário (LGPD-friendly);
- **Limitações honestas** (documentadas no README original): token/segredo vivem no cliente — em produção, o caminho é Supabase Auth (JWT de servidor + RLS por `auth.uid()`).

## 🗄️ Modo Supabase (opcional)

1. Crie um projeto free em [supabase.com](https://supabase.com);
2. No SQL Editor, execute [`campusflow_supabase.sql`](campusflow_supabase.sql);
3. No app: Configurações → cole a URL do projeto + chave anônima (anon public) → Conectar.

> **Nota de segurança**: o SQL ativa RLS com políticas abertas para `anon` — suficiente para turma/demo, onde qualquer pessoa com a chave anônima edita. Para produção com contas reais, troque as políticas `cf_anon_*` por versões por usuário (`using (auth.uid() = ...)`) após integrar o Supabase Auth.

## 🚀 Deploy

**GitHub Pages** (sem configuração): `index.html` já está na raiz — Settings → Pages → Deploy from a branch → `main` / `(root)`.

**Vercel** (zero config): importe o repositório em [vercel.com/new](https://vercel.com/new) → framework preset "Other" → Deploy. O [`vercel.json`](vercel.json) já adiciona headers de segurança (`nosniff`, anti-clickjacking, `Referrer-Policy`, `Permissions-Policy`) e política de cache. Por CLI: `npx vercel --prod`.

**Nota CSP**: o app declara CSP por `<meta>`, então funciona igual no Pages, Vercel ou abrindo o arquivo local. `connect-src` já permite `https:`/`wss:` — o modo Supabase conecta sem ajustes.

## 🧱 Estrutura

```
campusflow/
├── index.html               # o app inteiro (gerado — pode ser distribuído sozinho)
├── campusflow_supabase.sql  # schema + RLS + seeds do modo PostgreSQL
├── vercel.json              # headers de segurança e cache para a Vercel
├── build.sh                 # concatena src/*.html → index.html
├── src/                     # código-fonte particionado por responsabilidade
│   ├── 01_head.html         # head, CSP, CSS
│   ├── 02_body.html         # shell da UI
│   ├── 03_core.html         # utilitários, tipos de coluna, sanitização
│   ├── 04_seed.html         # dados de exemplo
│   ├── 05_data.html         # estado, persistência, adaptores (local/Supabase)
│   ├── 06_render.html       # renderização de tabelas/modais
│   ├── 07_views.html        # Kanban, calendário, painel, drawer
│   └── 08_auth.html         # contas, tokens de sessão, tema
└── docs/screenshot.png
```

## 🛠️ Desenvolvimento

```bash
bash build.sh        # regenera o index.html a partir de src/
# abra index.html no navegador — sem dependências, sem node
```

Arquitetura em uma frase: **registro de tipos de coluna** como peça central (render/agregação/filtro por tipo), `state` imutável em memória + mutações nomeadas (`mutate('item.add', …)`) + persistência plugável (localStorage ou Supabase).

## 📄 Licença

[MIT](LICENSE)
