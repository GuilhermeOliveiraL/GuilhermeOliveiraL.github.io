# Luís Guilherme Lopes

Blog pessoal estático para textos sobre software, engenharia de dados e aprendizado técnico.

## Stack

- Hugo Extended
- [Hextra](https://github.com/imfing/hextra), via Hugo Modules
- Markdown como fonte de verdade
- GitHub Actions e GitHub Pages

Não há CMS, backend, banco de dados ou dependência de Node.js.

## Estrutura

```text
content/
  writing/YYYY/MM/DD/slug/index.md  # artigos como Page Bundles
  projects/slug/index.md            # projetos como Page Bundles
assets/css/custom.css               # customizações visuais
layouts/                            # overrides mínimos do Hextra
scripts/                            # criação de conteúdo
```

As imagens de um texto ou projeto ficam junto de seu `index.md`. Isso mantém os bundles portáteis e confortáveis de editar no Obsidian.

## Desenvolvimento local

Instale o [Hugo Extended](https://gohugo.io/installation/) (versão 0.146 ou superior) e o Go.

```bash
git clone https://github.com/GuilhermeOliveiraL/GuilhermeOliveiraL.github.io.git
cd GuilhermeOliveiraL.github.io
hugo mod tidy
hugo server -D
```

Abra <http://localhost:1313>. A flag `-D` também mostra os rascunhos.

## Conteúdo

Criar um artigo:

```bash
./scripts/new-post.sh "Meu novo artigo"
```

O comando cria `content/writing/YYYY/MM/DD/slug/index.md` com `draft: true`.

Criar um projeto:

```bash
./scripts/new-project.sh "Nome do projeto"
```

Depois de revisar o texto, altere `draft` para `false` antes de publicar.

## Build

```bash
hugo --gc --minify
```

A versão estática é gerada em `public/`, que não é versionada.

## Atualizar Hextra

O tema é carregado por Hugo Modules e não é editado diretamente:

```bash
hugo mod get -u github.com/imfing/hextra
hugo mod tidy
git add go.mod go.sum
```

Revise o changelog do Hextra e teste localmente antes de enviar a atualização.

## GitHub Pages

O workflow em `.github/workflows/pages.yaml` publica a cada push na branch `main`, usando o artefato de deployment do GitHub Pages. No repositório, habilite **Settings → Pages → Source: GitHub Actions**.

O build recebe a URL-base automaticamente, por isso funciona tanto em `https://GuilhermeOliveiraL.github.io/REPOSITORY/` quanto no domínio raiz ou em um domínio personalizado.

Ao renomear o repositório e a pasta para `guizo-blog`, atualize a URL do clone neste README e o caminho do módulo em `go.mod`. O workflow continuará calculando a URL correta do GitHub Pages automaticamente.

Para um domínio personalizado, adicione um arquivo `static/CNAME` com o domínio e configure o DNS no GitHub Pages. Em seguida, atualize `baseURL` em `hugo.yaml` para a URL canônica do domínio.

## Personalização

- Nome, descrição, menus e links sociais: `hugo.yaml`
- Estilo e cores: `assets/css/custom.css`
- Desenho do cabeçalho: `static/img/logo.svg` e `static/img/logo-dark-mode.svg`
- Conteúdo: `content/`

O Hextra fornece busca local, tema claro/escuro, RSS, sitemap, robots.txt, SEO, Open Graph, anchors, sumário, sintaxe destacada e suporte a matemática.
