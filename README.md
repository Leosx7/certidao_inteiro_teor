# CertidãoAlerta

Painel web para cadastrar certidões de inteiro teor, acompanhar o prazo de 30 dias, guardar PDFs de forma privada e registrar marcos de alerta de 7, 3 e 1 dia.

## Serviços conectados

- **Vercel:** hospedagem do site estático.
- **Supabase:** autenticação, PostgreSQL e Storage privado.
- **Acesso aos dados:** as tabelas usam Row Level Security (RLS). Cada conta só pode consultar e alterar suas próprias certidões, alertas e arquivos.
- **Arquivos:** bucket privado `certidoes-pdf`, limitado a PDF/JPG/PNG e 20 MB por arquivo.

## Projeto Supabase

- Project ref: `ntvyldwardsefgqwojvy`
- Região: `sa-east-1` (São Paulo)
- URL: `https://ntvyldwardsefgqwojvy.supabase.co`
- Custo consultado para a criação: US$ 0/mês na organização selecionada.

O HTML utiliza uma **publishable key**, destinada ao cliente web. Não há chave `service_role` nem segredo administrativo no front-end. A segurança dos registros é garantida por Auth e RLS.

## Configuração necessária no Supabase Auth

No painel do Supabase, acesse **Authentication → URL Configuration** e configure:

- Site URL: `https://certidao-alerta-leonardos-projects-cea08caf.vercel.app`
- Redirect URL permitida: `https://certidao-alerta-leonardos-projects-cea08caf.vercel.app/**`

Depois, abra o site, crie uma conta com e-mail e senha e confirme o e-mail recebido. O cadastro usa a URL atual do site como destino de confirmação.

## Deploy

O projeto está publicado como site estático na Vercel. Para atualizar pelo Git, envie o conteúdo desta pasta para um repositório GitHub e conecte esse repositório ao projeto Vercel `certidao-alerta`.

## O que já funciona

- Cadastro e login com Supabase Auth.
- Listagem de certidões persistida no PostgreSQL.
- Cálculo de vencimento em 30 dias corridos.
- Filtros, pesquisa e indicadores do painel.
- Upload e armazenamento privado de PDF/JPG/PNG.
- Exclusão da certidão e do arquivo associado.
- Registro no banco dos marcos de 7, 3 e 1 dia.
- Acesso aos PDFs por URL assinada de curta duração.

## O que ainda não está integrado

- **OCR/IA:** o arquivo é anexado e os campos devem ser conferidos/preenchidos manualmente. O botão de exemplo serve apenas para demonstração.
- **Envio por WhatsApp/e-mail:** os marcos são registrados no banco, mas ainda não existe provedor de mensagens nem rotina agendada (Cron) para enviar notificações externas. A prévia do painel não envia mensagens.

## Estrutura

```text
certidao-alerta/
├── index.html
├── README.md
└── supabase/
    └── migrations/
        ├── 20261201000000_initial_certidoes_and_private_storage.sql
        └── 20261201001000_tighten_alerts_rls_and_updated_at.sql
```