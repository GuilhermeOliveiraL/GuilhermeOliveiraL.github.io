#!/usr/bin/env bash
set -euo pipefail

title="${1:?Uso: ./scripts/new-project.sh \"Nome do projeto\"}"
slug="$(printf '%s' "$title" | iconv -f UTF-8 -t ASCII//TRANSLIT | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-|-$//g')"
target="content/projects/$slug"

mkdir -p "$target"
cat > "$target/index.md" <<EOF
---
title: "$title"
description: ""
date: $(date +%Y-%m-%d)
status: "active"
tags: []
repository: ""
website: ""
featured: false
---

EOF

printf 'Criado: %s\n' "$target/index.md"
