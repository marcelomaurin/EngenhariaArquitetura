# Renderização Arquitetônica — Maquete3D
Versão 1.0 — 07/12/2026 | Estado: especificação e protótipo de intercâmbio, não homologado.
Este documento altera o escopo anterior de Maquete_3D.md: renderização estática profissional é função do Maquete3D; Criador de Cenas mantém animação, vídeo, passeio e cenas complexas. Ambos devem usar o mesmo adaptador de renderização, preservando I-11 e os arquivos de cada aplicativo.

## Requisitos
| ID | Prioridade | Requisito |
|---|---|---|
| RFR-001 | Essencial | Aba Renderização e menu Renderizar, com prévia, gerar, cancelar, salvar, histórico e abrir pasta. |
| RFR-002 | Essencial | Usar a câmera atual (alvo, yaw, pitch, distância, projeção) ou câmeras nomeadas; suporte a perspectiva, ortográfica e FOV configurável. |
| RFR-003 | Essencial | Snapshot imutável da geometria, pavimentos visíveis, instâncias, IDs, normais, UV, materiais por face; instalações externas somente por seleção explícita. |
| RFR-004 | Essencial | Preservar PBR: base color sRGB, normal/roughness/metallic/occlusion lineares, alpha, emissão, escala física e versão do skin; UV por face e transparência física quando disponível. |
| RFR-005 | Essencial | Prévia EEVEE e final Cycles (CPU/CUDA inicialmente); detectar dispositivos, permitir seleção e fallback CPU somente com autorização explícita; não prometer tempo de render. |
| RFR-006 | Essencial | Presets HD 1280x720/32 amostras, FHD 1920x1080/128, 4K 3840x2160/256 e personalizado; denoise, exposição, qualidade JPEG, transparência PNG. |
| RFR-007 | Essencial | Iluminação solar (hora, norte, latitude/longitude/data opcionais), céu/HDRI local, luz artificial, sombras e reflexos; presets dia/noite/interior. |
| RFR-008 | Importante | Terreno, vegetação, pessoas, veículos e ambiente como entidades opcionais, com origem/licença, sem alterar a maquete técnica. |
| RFR-009 | Essencial | Exportar PNG, JPEG, TIFF, OpenEXR; GLB, glTF com recursos relativos, OBJ+MTL+texturas, BLEND, JSON e ZIP; relatar perdas por formato. |
| RFR-010 | Essencial | TProcess assíncrono, parâmetros separados sem shell, logs, progresso, cancelamento do processo e filhos, código de saída, limpeza segura de temporários, sem congelar interface. |
| RFR-011 | Essencial | Registrar versão da origem, SHA256 da geometria/recursos, versão do motor, câmera, preset, dispositivo efetivo, data UTC, resultado e avisos. |
| RFR-012 | Essencial | Não alterar arquivo original ou geometria por renderização; arquivos relativos contidos no pacote, rejeitar traversal, recursos externos ou scripts não confiáveis, sem autoexecução. |
| RFR-013 | Importante | Instalação Windows/Linux, caminho Blender no Setup, diagnóstico da versão e GPU, documentação de licença GPL e distribuição separada. |
| RFR-014 | Importante | Reuso pelo Criador de Cenas, sem importar código da interface Maquete3D; render estático também disponível a partir de projeto de cena. |
| RFR-015 | Futuro | Render em lote, panoramas 360, passes de profundidade/normal/ID, HDRI avançado; animação continua no Criador de Cenas. |

## Arquitetura e backlog técnico
1. shared/ea_malha3d.pas: corrigir EAExportGLB: hoje uma única primitive usa MaterialIndex do primeiro triângulo. Agrupar índices por material; exportar UV, normais, imagens/samplers/textures e baseColorTexture, normalTexture, metallicRoughnessTexture (G=roughness, B=metallic), occlusionTexture (R), alphaMode, emissive; converter mm Z-up para m Y-up (X,Z,-Y)/1000; testar round-trip. OBJ exportar MTL, usemtl, vt/vn e caminhos relativos; documentar que MTL não preserva PBR integral. Não alterar contratos existentes sem versionar.
2. maquete3d/src/core/maq_projeto.pas: BuildRenderSnapshot baseado em BuildCompositeMesh com visibilidade; preservar IDs e materiais na composição e instâncias. Não exportar overlays por padrão.
3. maq_texturas.pas: resolver versões da biblioteca, gerar mapas PNG por skin e parâmetros; distinguir cor e dados lineares; aplicar escala em mm. Modelar vidro e transmissão (extensão glTF quando suportada).
4. shared/ea_visual3d.pas: exportar parâmetros públicos Target/YawDeg/PitchDeg/DistanceMM/Ortho e FOV real usado por ProjectPoint. Câmera em mm Z-up: eye=target+distance*(sin(yaw)*cos(pitch),-cos(yaw)*cos(pitch),-sin(pitch)), conforme projeção existente; validar sinais visualmente, aspect ratio, escala ortográfica e clipping. Não aplicar conversão duas vezes ao importar GLB no Blender (importador retorna Z-up em metros).
5. shared/ea_render3d.pas (novo): TRenderJob, TRenderResult, TRenderBackend, TBlenderBackend, validação JSON, detecção de capacidades, criação de job temporário, TProcess e cancelamento; estado queued/running/succeeded/failed/cancelled; resultado apenas após exit=0 e validação dos arquivos. Não importar LCL no núcleo.
6. maquete3d/src/app/maquete3d_main.pas: quarta aba, controles de câmera, ambiente, engine, CPU/GPU, resolução/amostras, imagem de prévia, progresso, log e exportações. Setup compartilhado: caminho executável Blender, preferência GPU/CPU, pasta, limite de resolução e memória.
7. tools/render3d/render_scene.py: adaptador de referência; iniciar Blender 4.5 LTS com --background --factory-startup --disable-autoexec --python-exit-code 1 --python script -- job.json. EEVEE para prévias e Cycles para final, CUDA se disponível. Sem rede; arquivos de job não são código. Referência oficial: https://docs.blender.org/manual/en/4.5/advanced/command_line/arguments.html e https://docs.blender.org/manual/en/4.5/render/cycles/gpu_rendering.html.
8. criadorcenas/src/core/cena_projeto.pas: manter renderizador CPU legado como opção básica, adotar o adaptador compartilhado sem quebrar C1–C6. Atualizar instalação, scripts de build e testes.

## Contratos e formatos
Job render-job.json v1 em UTF-8, esquema em tools/render3d/render-job.schema.json. Caminhos relativos à pasta do job, sem URLs/absolutos/traversal. Câmera e luz em metros Z-up (unidade explícita); glTF em metros Y-up. Geometria em GLB/glTF; saída em pasta out exclusiva. Arquivo de resultado render-result.json com status, engine, dispositivo efetivo, versão, dimensões, hashes SHA256, arquivos e avisos. ZIP deve conter manifest/result, job, geometria e recursos necessários, outputs, licenças e logs; nenhuma credencial. Para integração I-11 continuar a publicar o pacote arquitetônico existente; ZIP de render é adicional.
| Formato | Regra |
|---|---|
| PNG | RGBA se transparente; sRGB, 8 ou 16 bits |
| JPEG | RGB, sRGB, qualidade 1–100; sem alpha |
| TIFF | RGB/RGBA, 8/16 bits, impressão; perfil de cor documentado |
| EXR | OpenEXR half/float linear, sem transformação sRGB |
| GLB | glTF 2.0 autocontido, todos materiais e texturas |
| glTF | .gltf + .bin + imagens ou data URIs; não perder referências |
| OBJ | .obj + .mtl e imagens, unidade/axis descritos; perdas PBR/câmera/luz |
| BLEND | cena editável, recursos empacotados, versão Blender declarada |
| JSON | job, schema e resultado |
| ZIP | pacote reproduzível com integridade e licenças |
IFC/DWG/DXF/STL/3MF permanecem nos contratos existentes; não são equivalentes a render fotorrealista.

## Etapas e aceite
M7.1 contrato/esquema, amostras e validação; M7.2 exportador multimat/skins e round-trip; M7.3 adaptador CPU/EEVEE/CUDA, diagnóstico e testes; M7.4 interface e persistência; M7.5 integração Criador de Cenas, instalador e homologação.
Aceite: cena de dois pavimentos com porta/janela, parede, vidro, madeira, metal e textura com escala; verificar 2+ materiais distintos no GLB e OBJ, dimensões reais após importação; imagens dia/noite/interior sem alteração de geometria; comparar câmera com viewport; PNG/JPEG/TIFF/EXR decodificáveis, dimensões e cor corretas; BLEND reabre offline; glTF e OBJ sem referências faltantes; ZIP hashes conferidos; testar caminho com espaços/acentos, cancelamento, Blender ausente, GPU indisponível e falha sem falso sucesso; testar CPU Linux/Windows e CUDA em GTX 1070 8GB com driver compatível. Fotorrealismo exige materiais, geometria e iluminação adequados; validar visualmente com projeto real. Nenhum teste Blender/GPU ou compilação Lazarus foi executado nesta entrega.
