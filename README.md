# 🛠️ Automação Linux com Shell Script

Script simples em Shell para automatizar tarefas de manutenção em servidores Linux.  
Ideal pra rodar no `cron` e manter tudo atualizado, limpo e seguro sem levantar da cadeira.

## 🚀 Funcionalidades

- Atualização de pacotes (`apt update && apt upgrade`)
- Backup de diretórios importantes (ex: `/etc`, `/home`)
- Limpeza de arquivos temporários e cache
- Geração de log com timestamp
- Compatível com cron jobs e systemd

## 📂 Estrutura do Projeto

automacao-shell/
├── automacao.sh
├── backup/
│ └── backups gerados (.tar.gz)
├── logs/
│ └── registros da automação
└── README.md
