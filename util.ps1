# Função para iniciar processos com tratamento de erro
function Start-SafeProcess {
    param (
        [string]$Program,
        [string]$Arguments = "",
        [string]$Message = "Não foi possível iniciar $Program."
    )
    try {
        Start-Process -FilePath $Program -ArgumentList $Arguments -ErrorAction Stop
    }
    catch {
        Write-Host $Message -ForegroundColor Yellow
    }
}

# Exibe a data e hora atual
function Show-DateTime {
    Write-Host "`nData e Hora: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')" -ForegroundColor Cyan
}

# Exibe informações do sistema
function Get-SystemInfo {
    try {
        if (Get-Command Get-ComputerInfo -ErrorAction SilentlyContinue) {
            Get-ComputerInfo | Out-Host
        }
        else {
            Get-WmiObject Win32_OperatingSystem |
            Format-List Caption, Version, BuildNumber | Out-Host
        }
    }
    catch {
        Write-Host "Erro ao obter informações." -ForegroundColor Red
    }
}

# Exibe o IP local
function Get-LocalIP {
    try {
        $ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' }
        if (-not $ips) {
            $ips = Get-WmiObject Win32_NetworkAdapterConfiguration | Where-Object { $_.IPAddress } | Select-Object -ExpandProperty IPAddress
        }
        else {
            $ips = $ips.IPAddress
        }

        Write-Host "`nEndereço(s) IP Local:" -ForegroundColor Cyan
        $ips | ForEach-Object { Write-Host " - $_" -ForegroundColor White }
    }
    catch {
        Write-Host "Erro ao obter o IP local." -ForegroundColor Red
    }
}

# Limpa o cache DNS
function Clear-DnsCache {
    Start-SafeProcess "ipconfig" "/flushdns" "Erro ao limpar o cache DNS."
}

# Exibe os 10 processos que mais usam CPU
function Get-TopProcesses {
    try {
        Write-Host "`nTop 10 processos por uso de CPU:" -ForegroundColor Cyan
        Get-Process | Sort-Object CPU -Descending |
        Select-Object -First 10 Name, Id, CPU | Format-Table -AutoSize
    }
    catch {
        Write-Host "Erro ao listar processos." -ForegroundColor Red
    }
}

# Exibe as variáveis de ambiente
function Get-EnvironmentVariables {
    try {
        Write-Host "`nVariáveis de Ambiente:" -ForegroundColor Cyan
        Get-ChildItem Env: | Sort-Object Name |
        Format-Table Name, Value -AutoSize
    }
    catch {
        Write-Host "Erro ao listar variáveis." -ForegroundColor Red
    }
}

# Pesquisa no Google
function Search-Google {
    $query = Read-Host "Digite o que deseja pesquisar"
    if ($query) {
        $encodedQuery = [uri]::EscapeDataString($query)
        Start-SafeProcess "cmd" "/c start https://www.google.com/search?q=$encodedQuery" "Não foi possível abrir o navegador."
    }
    else {
        Write-Host "Pesquisa cancelada." -ForegroundColor Yellow
    }
}

# Testa a conexão com a internet
function Test-InternetConnection {
    Write-Host "`nTestando conexão com a internet..." -ForegroundColor Cyan
    $ping = Test-Connection -ComputerName 8.8.8.8 -Count 2 -Quiet
    if ($ping) {
        Write-Host "Conectado à Internet." -ForegroundColor Green
    }
    else {
        Write-Host "Sem conexão com a Internet." -ForegroundColor Red
    }
}

function HTML {
    Write-Host "`nCriando uma página de login..." -ForegroundColor Yellow
    $html = @"
<html>
<head><title>Simulação</title></head>
<body>
<h2>Login Simulado</h2>
<form>
Usuário: <input type='text'><br>
Senha: <input type='password'><br>
<input type='submit' value='Entrar'>
</form>
</body>
</html>
"@
    $html | Out-File -Encoding UTF8 "login.html"
    Write-Host "Página salva como 'login.html'." -ForegroundColor Green
}

function Port-Scanner {
    $hostSite = Read-Host "Digite o endereço IP ou domínio"
    $ports = @(21, 22, 23, 25, 53, 80, 110, 143, 443, 445, 3389)

    Write-Host "`nEscaneando portas em $hostSite..." -ForegroundColor Cyan

    foreach ($port in $ports) {
        $result = Test-NetConnection -ComputerName $hostSite -Port $port -InformationLevel Quiet
        if ($result) {
            Write-Host "Porta $port : ABERTA" -ForegroundColor Green
        }
        else {
            Write-Host "Porta $port : FECHADA" -ForegroundColor DarkRed
        }
    }
}

function Fake-LoginPrompt {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    $form = New-Object Windows.Forms.Form
    $form.Text = "Login do Sistema"
    $form.Width = 300
    $form.Height = 180
    $form.StartPosition = "CenterScreen"
    $form.Topmost = $true

    $label1 = New-Object Windows.Forms.Label
    $label1.Text = "Usuário:"
    $label1.Location = New-Object Drawing.Point(10, 20)
    $label1.AutoSize = $true
    $form.Controls.Add($label1)

    $textbox1 = New-Object Windows.Forms.TextBox
    $textbox1.Location = New-Object Drawing.Point(80, 20)
    $textbox1.Width = 180
    $textbox1.TabIndex = 0
    $form.Controls.Add($textbox1)

    $label2 = New-Object Windows.Forms.Label
    $label2.Text = "Senha:"
    $label2.Location = New-Object Drawing.Point(10, 60)
    $label2.AutoSize = $true
    $form.Controls.Add($label2)

    $textbox2 = New-Object Windows.Forms.TextBox
    $textbox2.Location = New-Object Drawing.Point(80, 60)
    $textbox2.Width = 180
    $textbox2.UseSystemPasswordChar = $true
    $textbox2.TabIndex = 1
    $form.Controls.Add($textbox2)

    # Variáveis por referência para capturar os dados
    $userRef = [ref]::new("")
    $passRef = [ref]::new("")

    $button = New-Object Windows.Forms.Button
    $button.Text = "Entrar"
    $button.Location = New-Object Drawing.Point(100, 100)
    $button.TabIndex = 2
    $button.Add_Click({
            $userRef.Value = $textbox1.Text
            $passRef.Value = $textbox2.Text
            $form.Close()
        })
    $form.Controls.Add($button)

    $form.Add_Shown({ $textbox1.Focus() })

    $form.ShowDialog()

    # Exibe os dados no console após o fechamento da janela
    Write-Host "`nUsuário digitado: $($userRef.Value)" -ForegroundColor Yellow
    Write-Host "Senha digitada: $($passRef.Value)" -ForegroundColor Yellow
}

function Mind-Reader {
    Clear-Host
    Write-Host "Pense em um número entre 1 e 100..." -ForegroundColor DarkYellow
    Start-Sleep -Seconds 5
    Write-Host "Multiplique por 2..."
    Start-Sleep -Seconds 5
    Write-Host "Adicione 8..."
    Start-Sleep -Seconds 5
    Write-Host "Divida por 2..."
    Start-Sleep -Seconds 5
    Write-Host "Subtraia o número original..."
    Start-Sleep -Seconds 5
    Write-Host "`nSeu número é... 4!" -ForegroundColor Green
}

function Matrix-Rain {
    $chars = "01"
    $width = 80

    for ($i = 0; $i -lt 100; $i++) {
        $line = -join ((1..$width) | ForEach-Object { $chars | Get-Random })
        Write-Host $line -ForegroundColor Green
        Start-Sleep -Milliseconds 100
    }
}

function Get-Geolocation {
    do {
        Clear-Host
        Write-Host "──────── LOCALIZAÇÃO DE IP/DOMÍNIO ────────" -ForegroundColor Cyan
        $target = Read-Host "Digite um IP ou domínio para localizar (ou 0 para voltar)"

        if ($target -eq '0') {
            Write-Host "`nVoltando ao menu..." -ForegroundColor Yellow
            break
        }

        if (-not $target) {
            Write-Host "Nenhum valor informado. Tente novamente." -ForegroundColor Red
            Start-Sleep -Seconds 2
            continue
        }

        try {
            # Se for domínio, resolve para IP
            if ($target -notmatch '^\d{1,3}(\.\d{1,3}){3}$') {
                $resolved = [System.Net.Dns]::GetHostAddresses($target) |
                Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
                Select-Object -First 1
                if ($resolved) {
                    $ip = $resolved.IPAddressToString
                }
                else {
                    throw "Não foi possível resolver o domínio para IP."
                }
            }
            else {
                $ip = $target
            }

            $url = "https://ipinfo.io/${ip}/json"
            $response = Invoke-RestMethod -Uri $url

            Write-Host "`nLocalização aproximada de ${ip}:" -ForegroundColor Cyan
            Write-Host "IP: $($response.ip)"
            Write-Host "Cidade: $($response.city)"
            Write-Host "Região: $($response.region)"
            Write-Host "País: $($response.country)"
            Write-Host "Org: $($response.org)"
            Write-Host "Coordenadas: $($response.loc)"

            if ($response.loc) {
                Start-Process "https://www.google.com/maps?q=$($response.loc)"
            }

        }
        catch {
            Write-Host "Erro ao consultar localização para '${target}'." -ForegroundColor Red
        }

        Write-Host "`nPressione Enter para fazer outra consulta ou digite 0 na próxima para sair..." -ForegroundColor DarkGray
        [void][Console]::ReadLine()
    } while ($true)
}

function Search-PhysicalLocation {
    Clear-Host
    Write-Host "──────── LOCALIZAÇÃO FÍSICA NO MAPS ────────" -ForegroundColor Cyan

    do {
        $nome = Read-Host "Digite o nome da empresa, escola ou local (ou 0 para voltar)"
        
        if ($nome -eq '0') {
            Write-Host "`nVoltando ao menu..." -ForegroundColor Yellow
            break
        }

        if (-not $nome) {
            Write-Host "Nome inválido. Tente novamente." -ForegroundColor Red
            continue
        }

        $query = [uri]::EscapeDataString($nome)
        $url = "https://www.google.com/maps/search/$query"

        Write-Host "Abrindo Google Maps para: $nome" -ForegroundColor Green
        Start-SafeProcess "cmd" "/c start $url" "Erro ao abrir o navegador."

        Write-Host "`nPressione Enter para buscar outro local ou digite 0 na próxima para sair..." -ForegroundColor DarkGray
        [void][Console]::ReadLine()
    } while ($true)
}

function Check-PasswordLeak {
    param()

    $password = Read-Host "Digite a senha para verificar (não será armazenada)"
    
    if (-not $password) {
        Write-Host "Senha vazia. Cancelado." -ForegroundColor Yellow
        return
    }

    $sha1 = [System.Security.Cryptography.SHA1]::Create()
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($password)
    $hashBytes = $sha1.ComputeHash($bytes)
    $hash = ([BitConverter]::ToString($hashBytes) -replace '-', '').ToUpper()

    $prefix = $hash.Substring(0, 5)
    $suffix = $hash.Substring(5)

    try {
        $url = "https://api.pwnedpasswords.com/range/$prefix"
        $response = Invoke-RestMethod -Uri $url -Method Get
        $found = $false

        foreach ($line in $response -split "`n") {
            $parts = $line -split ":"
            if ($parts[0] -eq $suffix) {
                Write-Host "`n⚠️  Senha encontrada em vazamentos! Ocorrências: $($parts[1].Trim())" -ForegroundColor Red
                $found = $true
                break
            }
        }

        if (-not $found) {
            Write-Host "`n✅ Senha **não** encontrada em vazamentos conhecidos." -ForegroundColor Green
        }
    }
    catch {
        Write-Host "Erro ao consultar a API. Verifique sua conexão." -ForegroundColor Red
    }
}

function Show-WiFiPasswords {
    try {
        $profiles = netsh wlan show profiles | Select-String "Todos os perfis de usuário" | ForEach-Object {
            ($_ -split ":")[1].Trim()
        }

        if (-not $profiles) {
            Write-Host "Nenhuma rede encontrada." -ForegroundColor Yellow
            return
        }

        Write-Host "`nRedes Wi-Fi salvas:" -ForegroundColor Cyan

        foreach ($profile in $profiles) {
            $info = netsh wlan show profile name="$profile" key=clear
            $senha = ($info | Select-String "Conteúdo da Chave") -replace '.*: ', ''
            if (-not $senha) { $senha = "(não disponível)" }

            Write-Host " • $profile : $senha" -ForegroundColor White
        }
    }
    catch {
        Write-Host "Erro ao recuperar senhas." -ForegroundColor Red
    }
}

function Simular-BruteForce {
    Clear-Host
    Write-Host "🔐 Simulando ataque Brute Force..." -ForegroundColor Cyan
    $senha = "H4ck3r"
    $tentativas = 0

    foreach ($char1 in 33..126) {
        foreach ($char2 in 33..126) {
            foreach ($char3 in 33..126) {
                $tentativas++
                $tentativa = [char]$char1 + [char]$char2 + [char]$char3
                Write-Host "Tentativa $tentativas : $tentativa" -ForegroundColor DarkGray
                Start-Sleep -Milliseconds 30
                if ($tentativa -eq $senha.Substring(0, 3)) {
                    Write-Host "`nSenha parcialmente descoberta: $tentativa***" -ForegroundColor Green
                    Write-Host "Tentativas necessárias: $tentativas" -ForegroundColor Yellow
                    return
                }
            }
        }
    }
}

Add-Type -AssemblyName PresentationFramework

function Show-FakeAlert {
    $titulo = Read-Host "Digite o título da mensagem"
    $mensagem = Read-Host "Digite o conteúdo da mensagem"
    $tipo = Read-Host "Tipo de ícone (Info, Warning, Error)"

    switch ($tipo.ToLower()) {
        "info" { $icone = "Information" }
        "warning" { $icone = "Warning" }
        "error" { $icone = "Error" }
        default { $icone = "None" }
    }

    [System.Windows.MessageBox]::Show($mensagem, $titulo, 'OK', $icone)
}

function Verificar-VirusPendrive {
    Write-Host "`n[+] Escaneando por pendrives e arquivos suspeitos..."
    $drives = Get-WmiObject Win32_LogicalDisk | Where-Object { $_.DriveType -eq 2 }

    foreach ($drive in $drives) {
        Write-Host "`n> Unidade detectada: $($drive.DeviceID)"
        $infectados = Get-ChildItem "$($drive.DeviceID)\" -Recurse -Include *.lnk, *.vbs -ErrorAction SilentlyContinue

        if ($infectados.Count -gt 0) {
            Write-Host "⚠️ Arquivos suspeitos encontrados:"
            $infectados | ForEach-Object { Write-Host " - $($_.FullName)" }
        }
        else {
            Write-Host "✅ Nenhum atalho ou script suspeito detectado."
        }
    }

    if ($drives.Count -eq 0) {
        Write-Host "ℹ️ Nenhum pendrive conectado."
    }
}
