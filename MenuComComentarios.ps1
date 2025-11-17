Set-ExecutionPolicy RemoteSigned -Scope Process

$PSDefaultParameterValues['Out-File:Encoding'] = 'utf8BOM' # Essa linha é para adicionar acento!
chcp 65001 > $null # Essa linha é para adicionar acento!
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8 # UTF8 = Caracteres do Portugues

# Importa utilidades
. "$PSScriptRoot\util.ps1" # Importar funções de outros arquivos, uma biblioteca.

function Show-Menu {
    Clear-Host
    $width = 60
    $border = "═" * $width
    $title = "MENU DE UTILIDADES"
    $padding = " " * [math]::Floor(($width - $title.Length) / 2)

    Write-Host ""
    Write-Host "╔$border╗" -ForegroundColor Cyan
    Write-Host "║$padding$title$padding║" -ForegroundColor White
    Write-Host "╚$border╝" -ForegroundColor Cyan
    Write-Host ""

    @(
        " [1]  Abrir Bloco de Notas",
        " [2]  Abrir Calculadora",
        " [3]  Exibir Data e Hora",
        " [4]  Abrir Painel de Controle",
        " [5]  Mostrar Informações do Sistema",
        " [6]  Abrir Gerenciador de Tarefas",
        " [7]  Ver IP Local",
        " [8]  Abrir Google",
        " [9]  Limpar Cache DNS",
        " [10] Listar Processos Ativos",
        " [11] Mostrar Variáveis de Ambiente",
        " [12] Pesquisar no Google",
        " [13] Testar Conectividade com a Internet",
        " [14] Página de Login em HTML",
        " [15] Scanner de Portas",
        " [16] Phishing Didático",
        " [17] Leitor de Mentes",
        " [18] Modo Hacker",
        " [19] Geocalização",
        " [20] Maps",
        " [21] Verificar vazamento de senhas",
        " [22] Mostrar senhas de Wi-Fis que já foram conectados",
        " [23] Simulador de Brute Force",
        " [24] Alerta Fake",
        " [25] Verificar Pen-Drives com Vírus",
        " [0]  Sair"
    ) | ForEach-Object { Write-Host $_ -ForegroundColor White }

    Write-Host ""
    Write-Host ("─" * ($width + 2)) -ForegroundColor Cyan
}

function Invoke-Option {
    param ([int]$Option)

    switch ($Option) {
        1 { Start-SafeProcess "notepad" "Bloco de Notas não disponível." }
        2 { Start-SafeProcess "calc" "Calculadora não disponível." }
        3 { Show-DateTime }
        4 { Start-SafeProcess "control" "Painel de Controle não disponível." }
        5 { Get-SystemInfo }
        6 { Start-SafeProcess "taskmgr" "Gerenciador de Tarefas não disponível." }
        7 { Get-LocalIP }
        8 { Start-SafeProcess "https://www.google.com" "Não foi possível abrir o navegador." }
        9 { Clear-DnsCache }
        10 { Get-TopProcesses }
        11 { Get-EnvironmentVariables }
        12 { Search-Google }
        13 { Test-InternetConnection }
        14 { HTML }
        15 { Port-Scanner }
        16 { Fake-LoginPrompt }
        17 { Mind-Reader }
        18 { Matrix-Rain }
        19 { Get-Geolocation }
        20 { Search-PhysicalLocation }
        21 { Check-PasswordLeak }
        22 { Show-WiFiPasswords }
        23 { Simular-BruteForce }
        24 { Show-FakeAlert }
        25 { Verificar-VirusPendrive }
        0 { Write-Host "`nSaindo... Até logo!`n" -ForegroundColor DarkYellow; exit }
        default { Write-Host "`n⚠️  Opção inválida. Tente novamente." -ForegroundColor Red }
    }
}

do {
    Show-Menu
    $entrada = Read-Host "Digite o número da opção desejada"

    if ($entrada -match '^\d+$') { # oque esta em aspas é para verificar se é um numero
        $opcao = [int]$entrada
        Invoke-Option $opcao
    }
    else {
        Write-Host "`n⚠️  Entrada inválida. Por favor, digite apenas números." -ForegroundColor Red
    }

    if ($opcao -ne 0) {
        Write-Host "`nPressione Enter para continuar..." -ForegroundColor DarkGray
        [void][Console]::ReadLine()
    }
} while ($opcao -ne 0)