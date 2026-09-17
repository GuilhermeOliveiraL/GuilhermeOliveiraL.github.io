#!/usr/bin/env bash
set -euo pipefail

title="${1:?Uso: ./scripts/new-post.sh \"Título do artigo\"}"
slug="$(printf '%s' "$title" | iconv -f UTF-8 -t ASCII//TRANSLIT | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-|-$//g')"
timestamp="$(date +%Y-%m-%dT%H:%M:%S%:z)"
target="content/writing/$(date +%Y/%m/%d)/$slug"

mkdir -p "$target"
cat > "$target/index.md" <<EOF
---
title: "$title"
date: $timestamp
slug: "$slug"
description: ""
tags: []
draft: true
---

EOF

printf 'Criado: %s\n' "$target/index.md"
