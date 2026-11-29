# Prompt 10 — entrega de arquivos e integração da interface

Leia o plano. Melhore entrega de assets e arquivos sem usar Redis como armazenamento de blobs e sem alterar a identidade visual aprovada.

Inspecione headers e nomes de assets produzidos por Flutter e React. Assets públicos com nome versionado podem receber cache longo; HTML, bootstrap, configurações e service workers exigem estratégia coerente com atualização. Teste reload e atualização de versão, sem deixar usuário preso a um bundle antigo. Verifique a documentação atual da Vercel e a configuração real dos dois projetos.

Inspecione exportações CSV/PDF antes de adicionar storage. Se o custo justifica reutilização, gere chave por versão de dados, filtros e autorização. Armazene arquivo grande em storage privado compatível com o projeto; Redis pode guardar metadados e status curtos. Autorize antes de gerar uma URL temporária ou servir um arquivo. Não tornar bucket público, não usar JWT em URL e não guardar link privado em cache compartilhado de CDN.

Não mover fotos de perfil para storage externo só para demonstrar tecnologia. Elas já possuem armazenamento e rota autenticada; só migrar com necessidade, plano e teste de compatibilidade. Respostas do chat e dados pessoais devem manter headers de privacidade apropriados.

Na interface, preservar o contrato atual de recusa/esclarecimento do guardrail. Exibir texto compreensível e fontes reais. Não mostrar segredos, nomes internos de infraestrutura ou métricas técnicas para o usuário comum. Estados de cache/degradação podem aparecer em diagnóstico administrativo autenticado, se necessário para operação.

Aceite: mesma experiência em desktop/móvel; atualização de frontend não prende versão antiga; exportação respeita período/permissões e expiração; foto continua privada; usuário de outra conta não reutiliza arquivo restrito. Faça medição de tamanho/tempo de download e documente se object storage foi implementado, adiado por ausência de necessidade ou depende de credencial. Não contratar um serviço apenas para completar um desenho de arquitetura.
