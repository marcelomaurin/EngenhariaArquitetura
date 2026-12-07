# Protótipo de exportações de renderização
Requer Blender 4.5 LTS. Copie render-job.example.json para render-job.json em uma pasta de trabalho nova e execute:
```sh
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python generate_demo.py -- /caminho/job
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python render_scene.py -- /caminho/job/render-job.json
```
O primeiro comando gera maquete.glb; o segundo gera PNG/JPEG/TIFF/EXR, GLB, glTF+bin, OBJ+MTL, BLEND, JSON e ZIP em out/. Não reutilize uma pasta out existente. A amostra é geométrica e simplificada, não demonstra fotorrealismo profissional. Scripts de referência não executados nesta entrega (Blender indisponível). Não são ainda integrados ao Lazarus. O contrato admite glTF, mas o protótipo só aceita GLB local autocontido. Não processe jobs de origem desconhecida. Use CPU por padrão; CUDA somente para Cycles com GPU detectada. Ver docs/Renderizacao_Maquete3D.md.
