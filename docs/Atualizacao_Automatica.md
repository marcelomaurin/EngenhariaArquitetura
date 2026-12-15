# Atualização automática — EngenhariaArquitetura

## Situação e distribuição

A Central de Aplicativos verifica automaticamente, cerca de 4 segundos após abrir, se existe uma **release estável** mais recente no GitHub. Também oferece o comando **Verificar atualizações**.

As atualizações são feitas **a partir de pacotes binários de GitHub Releases**, e não baixando código-fonte de uma branch para sobrescrever executáveis. Um commit em `main` que altera os caminhos monitorados dispara o workflow `.github/workflows/release-updates.yml`, que tenta compilar o Linux e o Windows e publicar a release `v<AppVersion>.<numero-do-workflow>` (base em `installer/VERSION.ini`).

O pacote somente é instalado se existir na release e se seu SHA-256 corresponder ao checksum publicado. Se a compilação ou o empacotamento de qualquer plataforma falhar, **nenhuma nova release será publicada** pelo workflow atualizado. Conferir as execuções do Actions antes de anunciar uma versão publicada.

## Windows

O instalador Inno Setup inclui a Central de Aplicativos, Planejador, CAD 2D, `build-manifest.json` e `updater/windows/update.ps1`.

- A Central executa o PowerShell em segundo plano, verificando o endpoint `/releases/latest` até uma vez ao dia; o botão permite forçar uma verificação.
- A versão local vem de `build-manifest.json`, comparada numericamente com a tag da última release estável.
- Somente é aceito um instalador `setup_engenhariaarquitetura_NNN.exe` acompanhado de `SHA256SUMS` da mesma release; o hash baixado é conferido antes de executar.
- O atualizador **espera o fechamento** da Central e dos módulos conhecidos. Não encerra à força programas com projetos possivelmente não salvos. Se o prazo expirar, a instalação não ocorre; nova verificação será necessária.
- O instalador é executado em modo silencioso com reinício desabilitado. Como a configuração atual instala em `Program Files` com `PrivilegesRequired=admin`, o Windows **pode solicitar autorização UAC**; sem autorização a atualização não será concluída.
- Log resumido: `%LOCALAPPDATA%\EngenhariaArquitetura\updates\status.json`.

**Primeira instalação:** uma versão existente sem o script atualizador precisa ser substituída **uma vez** por uma instalação que inclua o mecanismo. Depois, a verificação ocorre automaticamente.

## Linux x86_64

O workflow gera `engenhariaarquitetura-linux-x86_64.tar.gz` com os executáveis dos módulos compilados, o atualizador e `release-version.txt`, além de um arquivo `.sha256`.

- O script `updater/linux/update.py` usa Python 3.9+ e apenas bibliotecas padrão.
- Faz a comparação de versões, verifica o SHA-256 e rejeita caminhos inseguros ou links simbólicos dentro do arquivo.
- Instala versões na pasta do **usuário**, sem sobrescrever binários do sistema: `~/.local/share/EngenhariaArquitetura/versions/`.
- Atualiza o symlink `current` para a versão nova, preservando versões anteriores, e disponibiliza inicializadores em `~/.local/bin/`.
- Abra os aplicativos pelo inicializador `~/.local/bin/engenhariaarquitetura` (ou inclua `~/.local/bin` no `PATH`) para garantir que a próxima execução utilize a versão atual. Executar um binário antigo de outra pasta pode continuar abrindo esse binário antigo.
- Status em `~/.cache/EngenhariaArquitetura/updater.json`.

O instalador Linux não modifica uma instalação gerenciada por `apt`, `dpkg` ou administrador.

## Segurança, limites e testes

1. HTTPS e comparação SHA-256 protegem contra downloads corrompidos; checksum publicado pelo mesmo canal **não substitui assinatura digital independente**. Para produção Windows, recomenda-se assinatura Authenticode dos instaladores.
2. Não são baixadas alterações diretamente da branch `fila`. Somente releases produzidas após build e validação são elegíveis.
3. O workflow Linux executa os testes do atualizador e compila o launcher e os sete aplicativos. O job Windows gera o instalador completo e valida a sintaxe do PowerShell, se as ferramentas estiverem disponíveis.
4. O updater não atualiza dados de projeto, bancos de dados ou configurações privadas.
5. Projetos não devem ser encerrados à força: atualizações Windows são instaladas somente após o fechamento dos processos conhecidos.
6. O comportamento de atualização e de reinicialização em equipamentos Windows/Linux reais ainda precisa de homologação final.

Comando local para testar a implementação Linux: `python3 -m unittest discover -s updater/tests -v`. Para investigar qualquer falha, consulte **GitHub Actions → Publicar atualizacoes EngenhariaArquitetura**.

## Permissões de publicação no GitHub Actions

Durante os primeiros testes, o GitHub retornou **HTTP 403 — Resource not accessible by integration** na criação de releases. Depois de sincronizar o workflow com a branch padrão do repositório, a release **v0.02.4** foi publicada com o pacote Linux. Esse lançamento histórico foi parcial; o workflow atualizado exige ambos os pacotes. A publicação depende das permissões reais do token.

Se o erro HTTP 403 reaparecer, acesse **Settings → Actions → General → Workflow permissions**, selecione **Read and write permissions** e salve. Como alternativa, use um token limitado a este repositório com permissão **Contents: Read and write** no secret **EA_RELEASE_TOKEN**, em **Settings → Secrets and variables → Actions**. Nunca grave tokens em código ou logs. Em seguida, execute novamente o workflow de publicação. A integração atual não tem acesso de administração para mudar essa configuração diretamente.

## Fluxo de branches e validação

- Desenvolver em `fila`; o Apps CI executa no push relevante e em pull requests para `main`, incluindo alterações nas dependências compartilhadas, instaladores e atualizador.
- Conferir o resultado do CI no commit candidato e revisar o diff antes de integrar por merge preservando histórico. Não usar force push.
- Publicar somente a partir de `main`, inclusive em execução manual. Os jobs Windows e Linux devem concluir com sucesso, e o job de publicação verifica o checksum Linux e exige exatamente um instalador Windows.
- O CI de `fila` ainda não equivale à homologação do instalador Windows; a publicação exige o build Windows separado. Conferir os artefatos, checksums, instalação e atualização em máquinas reais antes de anunciar homologação.
