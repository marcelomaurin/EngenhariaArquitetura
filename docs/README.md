# Documentação — EngenhariaArquitetura

Plataforma de aplicações independentes em Lazarus/Free Pascal para projetos de Engenharia e Arquitetura. Cada aplicativo funciona como uma etapa de uma **linha de produção**: o resultado de uma etapa alimenta a seguinte, por meio de arquivos de intercâmbio versionados.

> **Estado na versão 0.06:** Planejador e CAD 2D têm executáveis Windows e gestão local integrada de tarefas e usuários. O CAD é exclusivamente 2D e permanece em evolução; os outros componentes estão em especificação.

## Como ler esta documentação

1. Comece pela [Visão geral da plataforma](Visao_Geral_Plataforma.md): aplicativos, objetivos, escopo e requisitos não funcionais comuns.
2. Leia o documento do componente que interessa (tabela abaixo). Cada um traz descrição, requisitos, interface, critérios de aceite e **etapas de desenvolvimento**.
3. Consulte as [Integrações](Integracoes.md) para saber o que cada componente troca com os demais.
4. Veja o [Plano de desenvolvimento](Plano_Desenvolvimento.md) para a ordem das fases e as decisões pendentes.

## Componentes

### Aplicativos

| # | Componente | Documento | Etapas | Resumo |
|---|---|---|---|---|
| 1 | Planejador | [Planejador.md](Planejador.md) | P1–P4 | Tarefas em grafo, cronograma, tarefas executadas nos outros aplicativos e vínculo de texturas aos objetos |
| 2 | CAD Arquitetônico 2D | [CAD_Arquitetonico_2D.md](CAD_Arquitetonico_2D.md) | A1–A5 | Plantas baixas com objetos inteligentes, cotas, camadas, pranchas e normas ABNT |
| 3 | Maquete 3D | [Maquete_3D.md](Maquete_3D.md) | M1–M7 | Reconstrução da edificação e renderização estática profissional ([M7](Renderizacao_Maquete3D.md)) |
| 4 | Criador de Cenas Realistas | [Criador_Cenas.md](Criador_Cenas.md) | C1–C6 | Câmeras, iluminação, animação, natureza, pessoas e renderização final |
| 5 | Elétrica 3D | [Eletrica_3D.md](Eletrica_3D.md) | E1–E6 | Instalações elétricas sobre a maquete, circuitos, quantitativos e coordenação |
| 6 | SimuEletrica | [SimuEletrica.md](SimuEletrica.md) | S1–S5 | Simulação elétrica, falhas, proteções e mapa térmico dos cabos |
| 7 | SimuTubulações | [SimuTubulacoes.md](SimuTubulacoes.md) | TB1–TB6 | Redes prediais de água, gás, ar comprimido, ventilação e esgoto, com simulação de fluidos |

### Módulos internos da Maquete 3D

| Componente | Documento | Etapas | Resumo |
|---|---|---|---|
| Editor de Objetos 3D | [Editor_Objetos_3D.md](Editor_Objetos_3D.md) | O1–O7 | Primitivas, importação de sólidos STL/3MF, biblioteca e instâncias ancoradas |
| Gerador de Texturas | [Gerador_Texturas.md](Gerador_Texturas.md) | T1–T6 | Texturas procedurais e de fotos, materiais metal/rugosidade, aplicação por objeto ou face |

### Componentes comuns

| Componente | Documento | Etapas | Resumo |
|---|---|---|---|
| Núcleo Comum | [Nucleo_Comum.md](Nucleo_Comum.md) | N1–N6 | Geometria, modelo arquitetônico, pacotes, âncoras, visualização 3D e padrão visual |
| Motor de Importação | [Motor_Importacao.md](Motor_Importacao.md) | I1–I8 | Matriz de formatos de mercado, adaptadores e relatório de perdas |

### Documentos transversais

| Documento | Conteúdo |
|---|---|
| [Gestão de tarefas e usuários](Gestao_Tarefas_Usuarios.md) | Primeiro acesso, perfis, atribuição, resposta, devolução, vínculo de arquivo e persistência local |
| [Direcionamento para saúde e SUS](Direcionamento_Saude_SUS.md) | Foco em hospitais e UBS, com uso geral preservado; bibliotecas e limites dos exemplos |
| [Notas da versão 006](Notas_Versao_006.md) | Catálogo 2D, blocos, exemplos de saúde e entrega |
| [Notas da versão 005](Notas_Versao_005.md) | Persistência EACAD4, resolução de 1 mm, DXF de linhas, CSV e validação de arquivos |
| [Notas da versão 004](Notas_Versao_004.md) | Conteúdo do instalador 0.04, compilação, testes e limitações |
| [Pendências do Planejador (30/10/2026)](Pendencias_Planejador_2026-10-30.md) | Auditoria focada no Planejador: proteção de dados, P2 (tarefas nos aplicativos), P3 (acompanhamento), P4 (objetos e skins), prioridades e testes |
| [Auditoria de lacunas (30/10/2026)](Auditoria_Lacunas_2026-10-30.md) | Estado observado do código, prioridades P0/P1/P2, critérios de aceite e plano de implementação sem incorporar o MultiCNC |
| [Visão geral da plataforma](Visao_Geral_Plataforma.md) | Aplicativos, objetivos de negócio, escopo, requisitos não funcionais comuns e fontes |
| [Integrações](Integracoes.md) | Catálogo das 23 integrações (I-01 a I-23), pacotes de intercâmbio, manifesto comum, conflitos e etapas G1–G10 |
| [Plano de desenvolvimento](Plano_Desenvolvimento.md) | Fases 0 a 12, decisões necessárias por fase, organização do repositório e acompanhamento |
| [Decisões de projeto](Decisoes.md) | Decisões tomadas, pontos técnicos a confirmar e questões em aberto |

## Linha de produção

```mermaid
flowchart LR
    P[Planejador] -. tarefas .-> A[CAD Arquitetônico 2D]
    P -. tarefas .-> B
    P -. tarefas .-> C
    P -. tarefas .-> D
    P -. tarefas .-> E
    X[(Arquivos de mercado<br/>DWG, DXF, IFC, PDF...)] --> A
    S[(Sólidos STL/3MF<br/>MultiCAD e outros)] --> B
    A -- plantas --> B[Maquete 3D<br/>Editor de Objetos<br/>Gerador de Texturas]
    B -- maquete --> C[Criador de Cenas Realistas]
    B -- maquete --> D[Elétrica 3D]
    D -- camada elétrica --> B
    D -- luminárias e comandos --> C
    D -- modelo elétrico --> E[SimuEletrica]
    E -- resultados --> D
    P -. tarefas .-> F
    B -- maquete --> F[SimuTubulações]
    F -- redes e resultados --> B
    D <-. interferências .-> F
```

## Princípios gerais

- **Aplicativos independentes:** cada um tem instalação, executável e arquivos próprios; nenhum é plugin de outro.
- **Integração só por arquivos:** pacotes versionados com IDs estáveis, unidades explícitas e vínculo com a origem; nenhum aplicativo sobrescreve o arquivo de outro.
- **Tecnologia:** Lazarus/Free Pascal para as interfaces, com motores especializados isolados quando necessário (conversores, renderizadores, simuladores).
- **Unidade interna:** milímetros, em dupla precisão.
- **MultiCNC/MultiCAD:** sistema externo, fora do projeto; serve de referência de organização e padrão visual, e dele são aceitos somente os arquivos de sólidos STL e 3MF.

## Identificação dos requisitos

| Prefixo | Componente |
|---|---|
| RFP | Planejador |
| RF2D | CAD Arquitetônico 2D |
| RF3D | Maquete 3D e Editor de Objetos 3D |
| RFTX | Gerador de Texturas |
| RFI | Motor de Importação |
| RFC | Criador de Cenas |
| RFE | Elétrica 3D |
| SIM, RNF-SIM | SimuEletrica |
| ST, ST-NF | SimuTubulações |
| RNF | Requisitos não funcionais comuns |
| I-nn | Integrações |

## Histórico

| Data | Alteração |
|---|---|
| 28/10/2026 | Especificação da plataforma 1.8 e da Planta Baixa 2D 1.0 em documentos únicos |
| 29/10/2026 | Incluído o SimuTubulações (sétimo aplicativo), a partir da especificação recebida em 29/10/2026; integrações I-18 a I-23 e fase 11 do plano. Etapas renomeadas para TB1–TB6 e entrega do Planejador para PL, para não colidir com o Gerador de Texturas e com a entrega Q da especificação |
| 29/10/2026 | Especificação dividida em um documento por componente; criados os documentos de integrações e de plano de desenvolvimento, com etapas por componente. O conteúdo anterior permanece no histórico do git |
| 30/10/2026 | Auditoria de lacunas na branch `fila`: status do código, prioridades e validações pendentes; manter MultiCNC externo |

| 30/10/2026 | Versão 0.04 / instalador 004: CAD 2D com barra lateral e Gestão; integração local de tarefas, login, usuários, quatro perfis e testes de permissões |

- [Setup e configuração compartilhada](Setup_Configuracao_Compartilhada.md): preferências comuns, último projeto e login lembrado.

## Recursos e custos — entrega 007

Etapa Recursos habilitada, arquivos opcionais de entrada/saída e custos compostos.
Consulte [Recursos, arquivos e custos](Recursos_Arquivos_Custos.md) e [Notas da versão 007](Notas_Versao_007.md).

## Acompanhamento — entrega 008

Sprints, quadro TO-DO filtrado por usuário/recurso e evolução semanal do custo previsto e computado.
Veja [o guia de acompanhamento](Sprints_TODO_Custos_Semanais.md) e [as notas 008](Notas_Versao_008.md).

## Relatórios por sprint — entrega 009

Pendências e carga por usuário, com horas apontadas, estimativas separadas e exportação HTML/CSV.
Veja [o guia de relatórios de sprint](Relatorios_Sprint_Carga_Usuarios.md) e [as notas 009](Notas_Versao_009.md).
