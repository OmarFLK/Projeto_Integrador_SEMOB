# Ícones SEMOB — Forest

Doze desenhos originais produzidos com a [skill generate-icons](https://github.com/sergiobanhos/generate-icons). A fonte canônica é `icons.json`, com decisões e evidências em `icon-style.json`. Os SVGs, sprite e catálogo são gerados pela skill; `scripts/build_flutter_icons.py` adapta a mesma geometria para Flutter sem acrescentar dependências.

## Usar no Flutter

```dart
import 'package:semob_dashboard/shared/icons/semob_icon.dart';

SemobIcon(Icons.directions_bus_outlined, size: 20)
```

O componente usa os novos desenhos nos doze conceitos mapeados. Os controles genéricos continuam sendo `Icon` do Material. Cor, opacidade de desativação, tamanho e escala opcional são herdados de `IconTheme`; seleção e hover acompanham os componentes existentes. Um ícone informativo recebe `semanticLabel`; ao lado de texto, é decorativo.

Aplicação inicial: menu desktop/móvel, dock contextual, indicadores e estados vazios compartilhados. A marca oficial SEMOB e os favicons permanecem como arquivos oficiais.

## Gerar novamente

Na raiz do projeto, depois de editar os JSONs:

```text
python <generate-icons>/scripts/validate.py assets/icons/semob/icons.json
python <generate-icons>/scripts/build.py assets/icons/semob/icons.json --out assets/icons/semob --framework svg
python scripts/build_flutter_icons.py
dart format lib/shared/icons
```

O adaptador usa caminhos absolutos SVG M/L/H/V/Q/C/Z, retângulos, círculos e linhas; uma forma não suportada falha explicitamente. Os paths são construídos uma vez e pintados com Canvas, sem converter SVG durante cada frame.

## Conferir

`assets/icons/semob/catalog.html` mostra os SVGs, estados, tamanhos e temas. `tool/icons_preview.dart` compara Material e desenhos originais usando os componentes Flutter reais. Para capturar a prancha, defina `SEMOB_ICON_CAPTURE=.icon-work/semob-icons-preview.png` e execute `flutter test test/semob_icon_test.dart --no-pub`.

A amostra inicial de oito desenhos foi aprovada nesta sessão e ampliada com anomalias, insights, relatórios e solicitações de acesso.

## Abrir o dashboard local para aprovação

Execute `INICIAR_PREVIA_ICONES.cmd` na raiz ou compile `tool/icons_dashboard_preview.dart` como um Flutter Web separado. A prévia fica em `http://127.0.0.1:8082`, entra diretamente no dashboard e usa apenas os dados em memória do `PreviewAdapter`. Essa entrada não é importada por `lib/main.dart` e não modifica a autenticação de produção. Encerre com Ctrl+C.
