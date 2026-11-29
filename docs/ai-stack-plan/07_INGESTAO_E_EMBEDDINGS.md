# Prompt 07 — ingestão semântica incremental e versionada

Leia o plano e o schema do Prompt 06. Substitua o hashing de palavras do RAG por embeddings semânticos reais, sem apagar o índice antigo antes de validar o novo.

Implemente um contrato de encoder com modelo/revisão/dimensão explícitos. Avalie primeiro o encoder multilíngue indicado no plano, com execução CPU/ONNX quando suportada oficialmente. Respeite os prefixos e limites do tokenizer do modelo. Não confundir vetores de hash determinístico com embeddings semânticos e não alegar compatibilidade entre modelos só por terem a mesma dimensão. Não presumir endpoint de embeddings no Barô: verificar capacidade real antes de integrá-lo.

A ingestão lê somente fontes autorizadas, normaliza texto, cria trechos respeitando estrutura e tokens, registra proveniência e calcula hashes. Deve reconhecer documentos inalterados, atualizar apenas o necessário, remover documentos excluídos e permitir reinício sem duplicação. Downloads de modelos são verificados por revisão; não baixar pesos enormes durante uma requisição de chat.

Conecte a ingestão ao mecanismo de publicação do corpus: construir, validar e promover. Defina identificação da fonte compartilhável entre Mongo/DuckDB e mantenha versões de transformação próprias. Se não há uma fonte comum demonstrável, registre alinhamento desconhecido em vez de equiparar gerações.

Use job de execução explícita ou worker com estado persistente; não colocar a única cópia dos jobs em Redis configurado para eviction. Controle lotes, concorrência, memória e retries. Não executar extração/indexação pesada no event loop da API.

Aceite: segunda ingestão idêntica não recalcula embeddings; alteração e exclusão afetam buscas; falha parcial não publica corpus incompleto; modelo incompatível é recusado; contagens e hashes são verificáveis. Meça memória e latência do encoder no plano real antes da ativação. Se não couber, entregue suporte a provedor externo e solicite somente a credencial/plano necessário, mantendo o caminho local funcional.
