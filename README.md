# 🛡️ DevSecOps Toolkit

> Scripts, checklists e ferramentas de segurança ofensiva/defensiva para ambientes de produção reais.

**Francisco Moreira** · Consultor DevSecOps & Cibersegurança
📍 Anápolis, GO · 📧 franciscomoreirasec@gmail.com

---

## Sobre este repositório

Scripts, checklists e ferramentas de segurança ofensiva/defensiva para ambientes de produção reais.

**Francisco Moreira** · Consultor DevSecOps & Cibersegurança 📍 Anápolis, GO · 📧 franciscomoreirasec@gmail.com

---

## Sobre este repositório

Coleção de ferramentas, scripts e checklists desenvolvidos e utilizados em auditorias de segurança reais, ambientes Docker em produção e engagements de pentest. Tudo aqui foi testado em ambientes reais — não é conteúdo de curso.

---

## 📂 Estrutura

```
devsecops-toolkit/
├── monitoring/              # Monitoramento, alertas e observabilidade
│   ├── setup-auditd.sh      # Auditd + alertas Telegram para acesso não autorizado
│   └── grafana-setup.sh     # Grafana + Prometheus + Node Exporter + cAdvisor
├── backup/                  # Scripts de backup e recuperação
│   └── postgres-backup.sh   # Backup PostgreSQL via Docker com validação e Telegram
├── auditoria/               # Checklists de auditoria de segurança (OWASP, infraestrutura)
├── hardening/               # Scripts de hardening Linux, Nginx, Docker
├── pentest/                 # Ferramentas de reconhecimento e varredura
└── templates/               # Relatórios executivos e documentação técnica
```

---

## 🔧 Scripts

### monitoring/setup-auditd.sh

Configura regras de auditd para monitorar acessos ao home do usuário, alterações em sudoers e execução de sudo. Envia alertas via Telegram quando detecta atividade suspeita.

```bash
TELEGRAM_TOKEN=xxx TELEGRAM_CHAT=yyy MONITORED_USER=ubuntu ./monitoring/setup-auditd.sh
```

**O que faz:**
- Instala regras auditd: home dir, sudoers, execução de sudo, auth.log
- Cria `/usr/local/bin/sudo-alert.sh` — alerta quando sudo é usado por usuário inesperado
- Cria `/usr/local/bin/audit-alert.sh` — alerta em acesso não autorizado ao home
- Agenda ambos no crontab do root (a cada 15 / 30 min)

---

### monitoring/grafana-setup.sh

Automatiza o setup de Grafana + Prometheus após subir os containers. Adiciona datasource e importa os dashboards mais usados.

```bash
GF_PASS=yourpassword ./monitoring/grafana-setup.sh
# Opções: GF_HOST (default: http://127.0.0.1:3000), PROMETHEUS_URL
```

**O que faz:**
- Aguarda Grafana ficar pronto (health check com retry)
- Adiciona Prometheus como datasource padrão
- Importa dashboard #1860 — Node Exporter Full (CPU, RAM, disco, rede)
- Importa dashboard #193 — Docker / cAdvisor (containers)

---

### backup/postgres-backup.sh

Backup do PostgreSQL rodando dentro de container Docker. Valida o dump antes de salvar e notifica resultado via Telegram.

```bash
TELEGRAM_TOKEN=xxx TELEGRAM_CHAT=yyy ./backup/postgres-backup.sh
# Opções: BACKUP_DIR, RETENTION_DAYS, LOG
```

**O que faz:**
- Executa `pg_dumpall` dentro do container PostgreSQL
- Valida tamanho mínimo do dump (rejeita dumps < 1 KB — possível corrupção)
- Comprime com gzip e salva em `BACKUP_DIR`
- Rotaciona backups mais antigos que `RETENTION_DAYS` dias
- Envia relatório de sucesso/falha no Telegram com tamanho do arquivo

**Resultado em produção:** diagnosticou falha silenciosa — backup de 43 GB era gerado mas o container PostgreSQL estava sendo reiniciado antes do dump completar.

---

## 🎯 Áreas de Atuação

| Área | Ferramentas |
|------|-------------|
| Pentest / Ethical Hacking | Nmap, Burp Suite, Metasploit, Wireshark, Kali Linux |
| DevSecOps | Docker, Nginx, PostgreSQL, Redis, Node.js |
| Hardening | UFW, AppArmor, Fail2ban, seccomp |
| Monitoramento SOC | Auditd, Grafana, Prometheus, correlação de logs |
| Conformidade | LGPD, mapeamento de dados sensíveis |
| CTF | TryHackMe, Hack The Box |

---

## 📊 Resultados Reais

Entregas documentadas em ambientes de produção:

- ✅ [CVE-2025-29927](https://nvd.nist.gov/vuln/detail/CVE-2025-29927) mitigada em produção sem downtime via hardening Nginx
- ✅ Falha silenciosa em sistema de backup PostgreSQL (43 GB) diagnosticada e corrigida
- ✅ 683 tentativas de brute force bloqueadas via Fail2ban customizado
- ✅ 34 colunas sensíveis mapeadas para conformidade LGPD
- ✅ Pentest com 11 vulnerabilidades críticas/altas identificadas e documentadas
- ✅ Redução de 60% no MTTD após implantação de ambiente SOC

---

## 📁 Repositórios Relacionados

| Repositório | Descrição |
|-------------|-----------|
| [nginx-security-configs](https://github.com/chaicoo/nginx-security-configs) | Configurações de hardening Nginx com rate limiting e headers de segurança |
| [fail2ban-filters](https://github.com/chaicoo/fail2ban-filters) | Filtros customizados Fail2ban — 683 tentativas bloqueadas, 65 IPs banidos |
| [pentest-recon-tools](https://github.com/chaicoo/pentest-recon-tools) | Ferramentas Python de reconhecimento e varredura |
| [security-report-templates](https://github.com/chaicoo/security-report-templates) | Templates de relatórios executivos de segurança |

---

## 🏅 Formação & Certificações

- Cisco Networking Academy — Redes & Cibersegurança (CCNA foundation)
- Ethical Hacking & Pentest
- TryHackMe & Hack The Box (ofensiva & defensiva)

---

## ⚠️ Aviso

Todo o conteúdo deste repositório é para fins educacionais e de uso em ambientes autorizados. Nunca utilize estas ferramentas sem autorização explícita do proprietário do sistema.

---

*Feito com base em experiência real. Sem atalhos.*
