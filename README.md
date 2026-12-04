<p align="center">
  <img src="assets/header.webp" alt="AI PC Bench" width="100%">
</p>

# AI PC Bench

**[Русский](#русский) · [English](#english)**

## Русский

AI PC Bench **0.1.2** — портативная программа для сравнения производительности компьютеров под Windows. Она тестирует процессор, оперативную память и накопитель. Анимация выше показывает демонстрационный сценарий. Тестов GPU и ИИ в этой версии нет.

**[Скачать ZIP](https://github.com/AlexHDman/AI-PC-Bench/archive/HEAD.zip)**

### Запуск

1. Распакуйте архив в локальную папку, желательно в профиле пользователя. Для Windows 10 и 11 установка и права администратора не требуются. Запускайте тест накопителя с локального диска, избегайте сетевых и UNC-путей.
2. Запустите `START.bat`. Программа соберёт сведения о системе, выполнит тесты и сохранит результаты на компьютере.
3. Откройте HTML-отчёт в папке `reports`. Для очистки временных файлов запустите `CLEANUP.bat`. Он удаляет только содержимое `temp`.

### Результаты

- **HTML** — автономный отчёт, который можно передать одним файлом.
- **CSV** — одна строка на запуск для сравнения в Excel. Кодировка UTF-8 с BOM, разделитель — точка с запятой. Экспорт в XLSX не предусмотрен.
- **JSON** — полные данные запуска для автоматической обработки.

### Как читать показатели

**CPU Score** — внутренний индекс EXPC. Программа заранее создаёт потоки .NET, прогревает каждый из них и синхронизирует начало и конец измерений с помощью `Stopwatch`. Итоговый балл — медиана трёх прогонов. Сравнивайте результаты одной версии при сходных условиях. На показатели влияют температура, фоновые процессы, режим питания и состояние диска.

**NPU Rated Index** — справочная производительность нейропроцессора в TOPS. Программа определяет модель через PnP/CIM и показывает значение из каталога, если оно доступно. Версия 0.1.2 не измеряет скорость NPU. Тесты ИИ рассматриваются для версии 0.2. В комплект 0.1.x не входят модели, среды выполнения ИИ или внешние сервисы.

### Папки проекта

| Папка | Содержимое |
|---|---|
| `results` | Результаты в JSON и CSV |
| `reports` | Автономные HTML-отчёты |
| `logs` | Журналы запусков |
| `temp` | Временные файлы и рабочая папка компиляции теста CPU |
| `scripts` | Сбор сведений, тесты и создание отчётов |
| `config` | Настройки тестирования |
| `assets` | Стили CSS и изображения |
| `backups` | Резервные копии файлов перед изменениями |

## English

AI PC Bench **0.1.2** is a portable Windows tool for comparing CPU, memory and storage performance across PCs. The banner shows a demo sequence. This version does not run GPU or AI benchmarks.

**[Download ZIP](https://github.com/AlexHDman/AI-PC-Bench/archive/HEAD.zip)**

### Getting started

1. Extract the archive to a local folder, preferably under your user profile. Windows 10 and 11 require no installation or administrator privileges to run the tool. Run the storage test from a local drive. Avoid network and UNC paths.
2. Run `START.bat` to collect system information, run the tests and save results locally.
3. Open the HTML report in `reports`. To clear temporary files, run `CLEANUP.bat`. It removes only the contents of `temp`.

### Results

- **HTML** — a self-contained report you can share as a single file.
- **CSV** — one row per run for comparison in Excel, encoded as UTF-8 with a BOM and semicolon delimiters. XLSX export is unavailable.
- **JSON** — complete run data for automated processing.

### Interpreting the scores

**CPU Score** is an internal EXPC index. The engine creates .NET threads in advance, warms up each thread and synchronizes the start and end of the measurement interval using `Stopwatch`. The score is the median of three measured runs. Compare results from the same version under similar conditions. Temperature, background activity, power mode and drive health can affect results.

**NPU Rated Index** is a published TOPS rating. The tool identifies the NPU via PnP/CIM and looks up its rating in the catalog when available. Version 0.1.2 does not measure NPU performance. AI workload tests are under consideration for version 0.2. The 0.1.x package includes no AI runtime, models or external services.

### Project folders

| Folder | Contents |
|---|---|
| `results` | JSON and CSV run data |
| `reports` | Standalone HTML reports |
| `logs` | Run logs |
| `temp` | Temporary files and the CPU test compilation workspace |
| `scripts` | System information collection, tests and report generation |
| `config` | Benchmark settings |
| `assets` | CSS and images |
| `backups` | File backups made before changes |

[↑ Русский](#русский) · [↑ English](#english)
