# 🛡️ DevSecOps Toolkit

> Scripts, checklists e ferramentas de segurança ofensiva/defensiva para ambientes de produção reais.

**Francisco Moreira** · Consultor DevSecOps & Cibersegurança
📍 Anápolis, GO · 📧 franciscomoreirasec@gmail.com

---

## Sobre este repositório

Coleção de ferramentas, scripts e checklists desenvolvidos e utilizados em auditorias de segurança reais, ambientes Docker em produção e engagements de pentest. Tudo aqui foi testado em ambientes reais — não é conteúdo de curso.

---

## 📂 Estrutura

```
devsecops-toolkit/
├── auditoria/          # Checklists de auditoria de segurança (OWASP, infraestrutura)
├── hardening/          # Scripts de hardening Linux, Nginx, Docker
├── monitoramento/      # Configurações Fail2ban, alertas, SOC setup
├── pentest/            # Ferramentas de reconhecimento e varredura
├── lgpd/               # Templates de mapeamento de dados sensíveis
└── templates/          # Relatórios executivos e documentação técnica
```

---

## 🔧 Ferramentas & Scripts

### Auditoria de Infraestrutura
- Checklist completo para ambientes Docker + Nginx + PostgreSQL
- Verificação de headers HTTP de segurança
- Mapeamento de superfície de ataque
- Identificação de credenciais hardcoded em código-fonte

### Hardening
- Hardening de servidores Linux (UFW, AppArmor, seccomp)
- Configuração de security headers Nginx (HSTS, X-Frame-Options, CSP)
- Hardening de containers Docker
- Setup de Fail2ban com filtros customizados para brute force HTTP/SSH

### Monitoramento & SOC
- Setup de correlação de logs
- Regras de alerta para brute force, acessos suspeitos e movimentação lateral
- Scripts de análise de logs de autenticação

### Pentest & Reconhecimento
- Ferramenta de varredura de portas e enumeração de serviços em Python
- Scripts de coleta de informações de superfície de ataque
- Checklists OWASP Top 10 para aplicações web

---

## 🎯 Áreas de Atuação

| Área | Ferramentas |
|------|-------------|
| Pentest / Ethical Hacking | Nmap, Burp Suite, Metasploit, Wireshark, Kali Linux |
| DevSecOps | Docker, Nginx, PostgreSQL, Redis, Node.js |
| Hardening | UFW, AppArmor, Fail2ban, seccomp |
| Monitoramento SOC | Correlação de logs, dashboards, alertas |
| Conformidade | LGPD, mapeamento de dados sensíveis |
| CTF | TryHackMe, Hack The Box |

---

## 📊 Resultados Reais

Entregas documentadas em ambientes de produção:

- ✅ **CVE-2025-29927** mitigada em produção sem downtime via hardening Nginx
- ✅ Falha silenciosa em sistema de backup PostgreSQL (43 GB) diagnosticada e corrigida
- ✅ 683 tentativas de brute force bloqueadas via Fail2ban customizado
- ✅ 34 colunas sensíveis mapeadas para conformidade LGPD
- ✅ Pentest com 11 vulnerabilidades críticas/altas identificadas e documentadas
- ✅ Redução de 60% no MTTD após implantação de ambiente SOC

---

## 📁 Outros Repositórios

| Repositório | Descrição |
|-------------|-----------|
| [`pentest-recon-tools`](https://github.com/chaicoo/pentest-recon-tools) | Ferramentas Python de reconhecimento e varredura |
| [`security-report-templates`](https://github.com/chaicoo/security-report-templates) | Templates de relatórios executivos de segurança |
| [`whatsapp-atendimento`](https://github.com/chaicoo/whatsapp-atendimento) | Plataforma de atendimento via WhatsApp Business API |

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
