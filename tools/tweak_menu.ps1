function Clear-Screen {
    try { Clear-Host } catch { }
}
# Laser trail tuner - interactive menu.
# Numbers are entered in a native Windows input window (Microsoft.VisualBasic.InputBox).
# Run it with:  tools\tweak.bat        (no arguments)
#          or:  powershell -ExecutionPolicy Bypass -File tools\tweak_menu.ps1

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName Microsoft.VisualBasic

$here   = Split-Path -Parent $MyInvocation.MyCommand.Path
$root   = Split-Path -Parent $here
$pcfDir = Join-Path $root 'particles'
$script = Join-Path $here 'tweak_beam.py'

$py = 'K:\preloud\casual-preloader\python.exe'
if (-not (Test-Path $py)) { $py = 'python' }

$PALETTE = [ordered]@{
    'красный'    = @(255, 40, 40)
    'синий'      = @(40, 110, 255)
    'зелёный'    = @(40, 255, 80)
    'циан'       = @(60, 240, 255)
    'оранжевый'  = @(255, 150, 40)
    'фиолетовый' = @(170, 70, 255)
    'белый'      = @(235, 235, 255)
}

# ---------------------------------------------------------------- helpers

function Get-State {
    $raw = & $py $script --dir $pcfDir --json 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $raw) { return $null }
    try { $obj = (($raw | Out-String) | ConvertFrom-Json); if ($obj -is [System.Array]) { $obj = $obj[0] }; return $obj } catch { return $null }
}

function Get-Core($st) {
    return ($st.systems | Where-Object { $_.layer -eq 'core' } | Select-Object -First 1)
}

function Get-Layer($st, $layer) {
    return ($st.systems | Where-Object { $_.layer -eq $layer } | Select-Object -First 1)
}

function Get-Widest($st) {
    return ($st.systems | Measure-Object -Property radius -Maximum).Maximum
}

function Get-ColorName($rgb) {
    $best = ''; $bestD = [double]::MaxValue
    foreach ($k in $PALETTE.Keys) {
        $p = $PALETTE[$k]
        $d = [Math]::Pow($rgb[0] - $p[0], 2) + [Math]::Pow($rgb[1] - $p[1], 2) + [Math]::Pow($rgb[2] - $p[2], 2)
        if ($d -lt $bestD) { $bestD = $d; $best = $k }
    }
    if ($bestD -lt 4000) { return $best }
    return ''
}

function Invoke-Tweak([string[]]$Flags) {
    $out = & $py $script --dir $pcfDir @Flags 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  Ошибка:" -ForegroundColor Red
        $out | ForEach-Object { Write-Host "    $_" -ForegroundColor Red }
        return $false
    }
    return $true
}

function Write-Summary($st) {
    if (-not $st -or -not $st.systems) {
        Write-Host "  Не удалось прочитать particles\rockettrail.pcf" -ForegroundColor Red
        return
    }
    $core = Get-Core $st
    $h4   = Get-Layer $st 'halo4'
    $rgb  = $h4.color
    $name = Get-ColorName $rgb
    Write-Host ("  Толщина:   ядро {0:0.00}   ореол {1:0.00}" -f $core.radius, (Get-Widest $st)) -ForegroundColor Gray
    Write-Host ("  Длина:     {0:0.00}–{1:0.00} с  (~{2} юнитов)" -f $core.lifetime_min, $core.lifetime_max, $st.length_units) -ForegroundColor Gray
    Write-Host ("  Яркость:   ядро {0:0.00}   ореол {1:0.00}" -f $core.alpha_start, $h4.alpha_start) -ForegroundColor Gray
    Write-Host ("  Плотность: {0:0} частиц/с" -f $core.rate) -ForegroundColor Gray
    Write-Host ("  Цвет:      {0}, {1}, {2}  {3}" -f $rgb[0], $rgb[1], $rgb[2], $name) -ForegroundColor Gray
}

function Read-Choice([string]$Prompt = 'Выбор') {
    Write-Host ("  {0}: " -f $Prompt) -NoNewline -ForegroundColor Yellow
    $line = [Console]::ReadLine()
    if ($null -eq $line) { return '0' }
    return $line.Trim()
}

function Ask-Number([string]$Caption, $Default) {
    $v = [Microsoft.VisualBasic.Interaction]::InputBox($Caption, 'Laser trail', [string]$Default)
    if ([string]::IsNullOrWhiteSpace($v)) { return $null }
    $v = $v.Trim().Replace(',', '.')
    $n = 0.0
    if (-not [double]::TryParse($v, [ref]$n)) {
        [void][Microsoft.VisualBasic.Interaction]::MsgBox("Это не число: $v", 'OKOnly', 'Laser trail')
        return $null
    }
    return $n
}

function Apply([string[]]$Flags, [string]$Done) {
    if (-not (Invoke-Tweak $Flags)) { return }
    Write-Host ("  {0}" -f $Done) -ForegroundColor Green
    Write-Host "  Перезапусти TF2, чтобы увидеть изменения." -ForegroundColor DarkYellow
    Write-Summary (Get-State)
    Write-Host ''
}

function Wait-Key {
    Write-Host "  Нажми Enter, чтобы вернуться..." -NoNewline -ForegroundColor DarkGray
    [void][Console]::ReadLine()
}

# ---------------------------------------------------------------- submenus

function Menu-Thickness {
    while ($true) {
        $st   = Get-State
        $core = Get-Core $st
        Write-Host ''
        Write-Host '  -- Толщина луча --' -ForegroundColor Cyan
        Write-Host ("  Сейчас: ядро {0:0.00}, ореол {1:0.00}" -f $core.radius, (Get-Widest $st)) -ForegroundColor Gray
        Write-Host '   1. Тоньше на 10%'
        Write-Host '   2. Тоньше на 20%'
        Write-Host '   3. Тоньше на треть  (33%)'
        Write-Host '   4. Тоньше вдвое     (50%)'
        Write-Host '   5. Толще на 25%'
        Write-Host '   6. Толще в 1.5 раза'
        Write-Host '   7. Ввести коэффициент (окно)   например 0.75'
        Write-Host '   8. Ввести радиус ядра (окно)   например 0.5'
        Write-Host '   0. Назад'
        switch (Read-Choice 'Пункт') {
            '1' { Apply @('--scale', '0.90') 'Тоньше на 10%.' }
            '2' { Apply @('--scale', '0.80') 'Тоньше на 20%.' }
            '3' { Apply @('--scale', '0.667') 'Тоньше на треть.' }
            '4' { Apply @('--scale', '0.50') 'Тоньше вдвое.' }
            '5' { Apply @('--scale', '1.25') 'Толще на 25%.' }
            '6' { Apply @('--scale', '1.50') 'Толще в 1.5 раза.' }
            '7' {
                $f = Ask-Number 'Во сколько раз изменить толщину?' '0.8'
                if ($null -ne $f -and $f -gt 0) {
                    Apply @('--scale', ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0}', $f))) ("Коэффициент {0}." -f $f)
                }
            }
            '8' {
                $r = Ask-Number 'Радиус ядра в юнитах:' ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0:0.00}', $core.radius))
                if ($null -ne $r -and $r -gt 0) {
                    Apply @('--core', ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0}', $r))) ("Ядро {0}." -f $r)
                }
            }
            '0' { return }
        }
    }
}

function Menu-Length {
    while ($true) {
        $st   = Get-State
        $core = Get-Core $st
        Write-Host ''
        Write-Host '  -- Длина трейла --' -ForegroundColor Cyan
        Write-Host ("  Сейчас: {0:0.00}–{1:0.00} с  (~{2} юнитов)" -f $core.lifetime_min, $core.lifetime_max, $st.length_units) -ForegroundColor Gray
        Write-Host '   1. 1.0 с   (~1100 юнитов)'
        Write-Host '   2. 1.5 с   (~1650)'
        Write-Host '   3. 2.0 с   (~2200)'
        Write-Host '   4. 2.5 с   (~2750)'
        Write-Host '   5. 3.0 с   (~3300)'
        Write-Host '   6. 4.0 с   (~4400)'
        Write-Host '   7. Ввести своё время в секундах (окно)'
        Write-Host '   0. Назад'
        $pick = Read-Choice 'Пункт'
        switch ($pick) {
            '1' { Apply @('--length', '1.0') 'Длина 1.0 с.' }
            '2' { Apply @('--length', '1.5') 'Длина 1.5 с.' }
            '3' { Apply @('--length', '2.0') 'Длина 2.0 с.' }
            '4' { Apply @('--length', '2.5') 'Длина 2.5 с.' }
            '5' { Apply @('--length', '3.0') 'Длина 3.0 с.' }
            '6' { Apply @('--length', '4.0') 'Длина 4.0 с.' }
            '7' {
                $l = Ask-Number 'Время жизни в секундах (1.0 - 5.0):' ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0:0.0}', $core.lifetime_max))
                if ($null -ne $l -and $l -gt 0) {
                    Apply @('--length', ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0}', $l))) ("Длина {0} с." -f $l)
                }
            }
            '0' { return }
        }
    }
}

function Menu-Brightness {
    while ($true) {
        $st   = Get-State
        $core = Get-Core $st
        $h4   = Get-Layer $st 'halo4'
        Write-Host ''
        Write-Host '  -- Яркость / свечение --' -ForegroundColor Cyan
        Write-Host ("  Сейчас: ядро {0:0.00}, ореол {1:0.00}" -f $core.alpha_start, $h4.alpha_start) -ForegroundColor Gray
        Write-Host '   1. Ярче на 20%'
        Write-Host '   2. Тусклее на 20%'
        Write-Host '   3. Тусклее вдвое'
        Write-Host '   4. Ввести множитель (окно)   например 0.6'
        Write-Host '   0. Назад'
        switch (Read-Choice 'Пункт') {
            '1' { Apply @('--alpha-scale', '1.2') 'Ярче на 20%.' }
            '2' { Apply @('--alpha-scale', '0.8') 'Тусклее на 20%.' }
            '3' { Apply @('--alpha-scale', '0.5') 'Тусклее вдвое.' }
            '4' {
                $a = Ask-Number 'Множитель прозрачности (0.3 - 1.5):' '0.8'
                if ($null -ne $a -and $a -gt 0) {
                    Apply @('--alpha-scale', ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0}', $a))) ("Яркость x{0}." -f $a)
                }
            }
            '0' { return }
        }
    }
}

function Menu-Density {
    while ($true) {
        $st   = Get-State
        $core = Get-Core $st
        Write-Host ''
        Write-Host '  -- Плотность (дрожание) --' -ForegroundColor Cyan
        Write-Host ("  Сейчас: {0:0} частиц/с" -f $core.rate) -ForegroundColor Gray
        Write-Host '   Меньше = глаже линия, больше = точнее по траектории.'
        Write-Host '   1. 16   (максимально гладко)'
        Write-Host '   2. 24'
        Write-Host '   3. 32   (по умолчанию)'
        Write-Host '   4. 48'
        Write-Host '   5. 64   (плотнее, может дрожать)'
        Write-Host '   6. Ввести своё (окно)'
        Write-Host '   0. Назад'
        switch (Read-Choice 'Пункт') {
            '1' { Apply @('--rate', '16') 'Плотность 16.' }
            '2' { Apply @('--rate', '24') 'Плотность 24.' }
            '3' { Apply @('--rate', '32') 'Плотность 32.' }
            '4' { Apply @('--rate', '48') 'Плотность 48.' }
            '5' { Apply @('--rate', '64') 'Плотность 64.' }
            '6' {
                $r = Ask-Number 'Частиц в секунду (8 - 128):' ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0:0}', $core.rate))
                if ($null -ne $r -and $r -gt 0) {
                    Apply @('--rate', ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0}', $r))) ("Плотность {0}." -f $r)
                }
            }
            '0' { return }
        }
    }
}

function Menu-Color {
    while ($true) {
        $st  = Get-State
        $h4  = Get-Layer $st 'halo4'
        $rgb = $h4.color
        Write-Host ''
        Write-Host '  -- Цвет --' -ForegroundColor Cyan
        Write-Host ("  Сейчас: {0}, {1}, {2}  {3}" -f $rgb[0], $rgb[1], $rgb[2], (Get-ColorName $rgb)) -ForegroundColor Gray
        Write-Host '   1. Красный'
        Write-Host '   2. Синий'
        Write-Host '   3. Зелёный'
        Write-Host '   4. Циан'
        Write-Host '   5. Оранжевый'
        Write-Host '   6. Фиолетовый'
        Write-Host '   7. Белый'
        Write-Host '   8. Свой RGB (окно)   например 255,60,60'
        Write-Host '   0. Назад'
        $pick = Read-Choice 'Пункт'
        $keys = @('красный', 'синий', 'зелёный', 'циан', 'оранжевый', 'фиолетовый', 'белый')
        if ($pick -match '^[1-7]$') {
            $name = $keys[[int]$pick - 1]
            $p = $PALETTE[$name]
            Apply @('--color', ("{0},{1},{2}" -f $p[0], $p[1], $p[2])) ("Цвет: {0}." -f $name)
        }
        elseif ($pick -eq '8') {
            $v = [Microsoft.VisualBasic.Interaction]::InputBox('Введи цвет как R,G,B (0-255):', 'Laser trail', '255,60,60')
            if (-not [string]::IsNullOrWhiteSpace($v)) {
                $parts = $v.Trim() -split '[,;\s]+'
                $ok = $parts.Count -eq 3
                $nums = @()
                if ($ok) {
                    foreach ($p in $parts) {
                        $n = 0
                        if ([int]::TryParse($p, [ref]$n) -and $n -ge 0 -and $n -le 255) { $nums += $n } else { $ok = $false; break }
                    }
                }
                if ($ok) {
                    Apply @('--color', ("{0},{1},{2}" -f $nums[0], $nums[1], $nums[2])) 'Цвет изменён.'
                } else {
                    [void][Microsoft.VisualBasic.Interaction]::MsgBox('Нужно три числа 0-255, например 255,60,60', 'OKOnly', 'Laser trail')
                }
            }
        }
        elseif ($pick -eq '0') { return }
    }
}

function Menu-Reset {
    Write-Host ''
    Write-Host '  -- Вернуть исходные параметры --' -ForegroundColor Cyan
    $baks = Get-ChildItem -Path $pcfDir -Filter '*.pcf.bak' -ErrorAction SilentlyContinue
    if (-not $baks) {
        Write-Host '  Резервных копий (.bak) нет — откатывать нечего.' -ForegroundColor Yellow
        Wait-Key
        return
    }
    Write-Host '  Будут восстановлены файлы:' -ForegroundColor Gray
    $baks | ForEach-Object { Write-Host ("    {0}" -f $_.Name) -ForegroundColor Gray }
    $yes = [Microsoft.VisualBasic.Interaction]::MsgBox('Вернуть исходные параметры луча? Текущие настройки будут потеряны.', 'YesNo', 'Laser trail')
    if ($yes -eq 6) {
        foreach ($b in $baks) {
            $target = $b.FullName.Substring(0, $b.FullName.Length - 4)
            Copy-Item $b.FullName $target -Force
        }
        Write-Host '  Восстановлено. Перезапусти TF2.' -ForegroundColor Green
    }
    Wait-Key
}

# ---------------------------------------------------------------- main

if (-not (Test-Path $pcfDir)) {
    Write-Host "Не найдена папка: $pcfDir" -ForegroundColor Red
    Write-Host 'Запусти меню из папки мода (там, где лежит particles\).' -ForegroundColor Red
    exit 1
}

$exitMenu = $false
while (-not $exitMenu) {
    $st = Get-State
    Clear-Screen
    Write-Host '============================================' -ForegroundColor Magenta
    Write-Host '  ЛАЗЕРНЫЙ ТРЕЙЛ - НАСТРОЙКА' -ForegroundColor Magenta
    Write-Host '============================================' -ForegroundColor Magenta
    Write-Summary $st
    Write-Host ''
    Write-Host '  1. Толщина луча'
    Write-Host '  2. Длина трейла'
    Write-Host '  3. Яркость / свечение'
    Write-Host '  4. Плотность (дрожание)'
    Write-Host '  5. Цвет'
    Write-Host '  6. Показать все параметры'
    Write-Host '  7. Вернуть исходные (.bak)'
    Write-Host '  8. Открыть папку мода'
    Write-Host '  0. Выход'
    Write-Host ''
    switch (Read-Choice 'Пункт') {
        '1' { Menu-Thickness }
        '2' { Menu-Length }
        '3' { Menu-Brightness }
        '4' { Menu-Density }
        '5' { Menu-Color }
        '6' {
            Clear-Screen
            & $py $script --dir $pcfDir --show
            Wait-Key
        }
        '7' { Menu-Reset }
        '8' { Start-Process explorer.exe $root }
        '0' {
            $exitMenu = $true
            Write-Host ''
            Write-Host '  Готово. Не забудь полностью перезапустить TF2.' -ForegroundColor Green
            Write-Host ''
        }
    }
}
