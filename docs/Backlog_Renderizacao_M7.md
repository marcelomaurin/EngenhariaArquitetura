# Backlog M7 — Renderização arquitetônica

Acompanhamento: 12 issues abertas; 11 obrigatórias e uma futura. Estimativas de esforço (dias úteis), não compromissos de calendário. Sem responsáveis definidos. O planejamento nativo abre no Planejador; início ilustrativo 07/12/2026. As tarefas são de desenvolvimento, portanto não despachar automaticamente para os aplicativos de modelagem.

| ID | Tarefa | Requisitos RFR | Dependências | Dias | Issue |
|---|---|---|---|---:|---|
| M7-01 | Contratos e validação do job | 003, 011, 012 | — | 2 | [#5](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/5) |
| M7-02 | Malha composta e exportador GLB/glTF multimat | 003, 004, 009 | M7-01 | 5 | [#6](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/6) |
| M7-03 | Materiais PBR e biblioteca de skins | 004 | M7-02 | 4 | [#7](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/7) |
| M7-04 | Câmera e enquadramento | 002 | M7-01 | 3 | [#8](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/8) |
| M7-05 | Motor compartilhado e execução assíncrona | 005, 010, 011, 012, 013 | M7-01 | 5 | [#9](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/9) |
| M7-06 | Iluminação e ambiente arquitetônico | 007, 008 | M7-03, M7-04, M7-05 | 4 | [#10](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/10) |
| M7-07 | Exportação de imagens e controle de qualidade | 006, 009 | M7-05, M7-06 | 3 | [#11](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/11) |
| M7-08 | Exportação de cena e pacote de intercâmbio | 009, 011, 012 | M7-02, M7-03, M7-05 | 4 | [#12](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/12) |
| M7-09 | Interface Renderização do Maquete3D | 001, 002, 006, 010, 013 | M7-04, M7-05, M7-07, M7-08 | 5 | [#13](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/13) |
| M7-10 | Integração com Criador de Cenas e Planejador | 014, 011 | M7-08, M7-09 | 3 | [#14](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/14) |
| M7-11 | Testes, instalador e homologação | 001 a 014 | M7-10 | 5 | [#15](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/15) |
| M7-12 | Extensões futuras de visualização | 015 | M7-11 | 4 | [#16](https://github.com/marcelomaurin/EngenhariaArquitetura/issues/16) |

Esforço obrigatório: 43 dias-pessoa estimados; extensão futura: 4. Dependências término-início. Aceite obrigatório: M7-11; critérios detalhados nas issues e na especificação [Renderizacao_Maquete3D.md](Renderizacao_Maquete3D.md).
