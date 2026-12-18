# Custom PowerShell Profile

Кроссплатформенная модульная конфигурация для PowerShell 7+ (Windows, Linux, macOS). Вместо одного громоздкого файла настроек используется единый загрузчик `ProfileLoader`, который автоматически подключает независимые модули при старте терминала.

---

## ⚡ Быстрая установка на новую систему

1. Клонируйте репозиторий в любую удобную директорию:
   ```powershell
   git clone https://github.com/zarram89/powershell-profile.git
   cd powershell-profile
   ```
2. Запустите скрипт установки (он автоматически пропишет путь к папке `Modules` в ваш системный `$PROFILE`):
   ```powershell
   ./install.ps1
   ```

---

## 📂 Структура проекта

```text
powershell-profile/
├── README.md
├── About.md                        # Подробные заметки и примеры скриптов для создания модулей
├── install.ps1                     # Скрипт автоматической привязки модулей к $PROFILE
└── Modules/
    ├── ProfileLoader/              # Главный дирижёр: запускается при старте и грузит остальные модули
    │   ├── ProfileLoader.psm1
    │   └── ProfileLoader.psd1
    ├── Terminal/                   # Утилиты и алиасы для работы в самой консоли
    │   ├── Terminal.psm1
    │   └── Terminal.psd1
    └── SshAliases/                 # Быстрые команды для SSH-подключений
        ├── SshAliases.psm1
        └── SshAliases.psd1
```

### За что отвечают файлы внутри модуля
* **`.psm1`** — основной файл с кодом (функции и алиасы). Редактируется при добавлении новых команд.
* **`.psd1`** — манифест («паспорт» модуля), разрешающий экспорт функций и алиасов в основную сессию.
* *Важно:* Имя папки, файла `.psm1` и файла `.psd1` должны строго совпадать.

---

## ⚙️ Как работает автозагрузка

1. При открытии терминала PowerShell читает системный профиль **`$PROFILE`**.
2. В нём прописан динамический путь к папке `Modules` (с учётом разделителя путей текущей ОС) и вызов главного загрузчика:
   ```powershell
   $Separator = [System.IO.Path]::PathSeparator
   $ModulesPath = "<путь_к_репозиторию>/Modules"
   if ($env:PSModulePath -notlike "*$ModulesPath*") {
       $env:PSModulePath += "$Separator$ModulesPath"
   }
   Import-Module ProfileLoader
   ```
3. **`ProfileLoader`** устанавливает кодировку `UTF-8`, вычисляет директорию `Modules` через `$PSScriptRoot` и подтягивает остальные модули с флагом `-Global`.

---

## 🚀 Доступные команды и алиасы

### Модуль `Terminal`

| Команда | Действие |
| :--- | :--- |
| `c`, `с`, `сс`, `очистить` | Очистить экран консоли (`Clear-Host`) |

### Модуль `SshAliases`

| Команда | Действие | Примечание |
| :--- | :--- | :--- |
| `loc`, `l` | Подключиться по `ssh loc` | Поддерживает передачу флагов (напр. `l -v`) |
| `loc2`, `l2` | Подключиться по `ssh loc2` | Поддерживает передачу флагов (напр. `l2 -v`) |

---

## 🛠 Шпаргалка по управлению

### Применить изменения без перезапуска терминала
После редактирования любого `.psm1` файла выполните:
```powershell
Import-Module ProfileLoader -Force -Global
```

### Посмотреть список всех своих алиасов
```powershell
Get-Alias | Where-Object { $_.Source -in @('Terminal', 'SshAliases') }
```

### Как добавлять новые команды
1. **Простой алиас (без аргументов и пробелов)** — добавляется через `Set-Alias` в `.psm1`:
   ```powershell
   Set-Alias -Name g -Value git
   ```
2. **Команда с параметрами** — оборачивается в `function` (конструкция `@args` пробрасывает дополнительные флаги):
   ```powershell
   function gs { git status @args }
   ```
3. В конце каждого `.psm1` файла обязательно должна оставаться строка:
   ```powershell
   Export-ModuleMember -Function * -Alias *
   ```

### Как создать новый модуль с нуля
1. Создать папку `Modules/ИмяМодуля`.
2. Создать внутри `ИмяМодуля.psm1` с кодом и `Export-ModuleMember -Function * -Alias *`.
3. Сгенерировать манифест из корня репозитория:
   ```powershell
   New-ModuleManifest -Path "Modules/ИмяМодуля/ИмяМодуля.psd1" `
       -RootModule "ИмяМодуля.psm1" `
       -FunctionsToExport @('*') `
       -AliasesToExport @('*')
   ```
4. Добавить строку подключения в `Modules/ProfileLoader/ProfileLoader.psm1`:
   ```powershell
   Import-Module (Join-Path \$ModulesDir "ИмяМодуля") -Global -ErrorAction SilentlyContinue
   ```

---

## 🐧 Алиасы для Linux-серверов (SSH)

Чтобы команды `c`, `с`, `очистить` и `ll` работали внутри удалённого сервера после подключения по SSH, выполните на сервере:

```bash
curl -fsSL "https://raw.githubusercontent.com/zarram89/powershell-profile/main/linux/aliases.sh" -o ~/.bash_aliases && \
(grep -qxF '[ -f ~/.bash_aliases ] && . ~/.bash_aliases' ~/.bashrc || echo '[ -f ~/.bash_aliases ] && . ~/.bash_aliases' >> ~/.bashrc) && \
source ~/.bashrc
```
