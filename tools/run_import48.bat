@echo off
cd /d B:\Umuty
if exist tools\import_48.log del tools\import_48.log
for %%g in (bibo-bash bibo-dash bibo-market bibo-tumble card-royale ilmek night-hunt okey-classic payanda sudoku-mozaik) do (
  echo === %%g BASLADI %date% %time% === >> tools\import_48.log
  C:\Users\UMUT\tools\godot48\Godot_v4.8-stable_win64_console.exe --headless --path games\%%g --import >> tools\import_48.log 2>&1
  echo === %%g BITTI RC=%ERRORLEVEL% === >> tools\import_48.log
)
echo ALLDONE >> tools\import_48.log
