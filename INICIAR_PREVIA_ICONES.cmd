@echo off
cd /d "%~dp0"
echo Compilando a previa local dos icones SEMOB...
call flutter build web --release --no-pub --target tool/icons_dashboard_preview.dart --output .dart_tool/preview-web
if errorlevel 1 (
  echo Nao foi possivel compilar a previa. Confira o SDK Flutter.
  pause
  exit /b 1
)
echo Dashboard sem login: http://127.0.0.1:8082
echo Somente dados de demonstracao em memoria. Ctrl+C para encerrar.
call dart tool/serve_preview.dart 8082
