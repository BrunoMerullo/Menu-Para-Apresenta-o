Set-ExecutionPolicy RemoteSigned -Scope Process -Force

# Criar Pasta ou Arquivo de Texto
function abrirItem {
  param (
    [string]$opcao,
    [string]$caminho,
    [string]$abrirItem
  )
  $opcao = Read-Host "[P para pasta, A para arquivo] ---> "
  $caminho = Read-Host "Entre com o caminho ---> " 
  if ($opcao -eq "P") {
    New-Item -ItemType Directory -Path $caminho
    Write-Host "Pasta criada com sucesso! $caminho"
  }
  elseif ($opcao -eq "A") {
    New-Item -ItemType File -Path $caminho
    Write-Host "Arquivo criado com sucesso! $caminho"
  }
  
  $abrirArquivo = Read-Host "Deseja abrir o item? [S/N]"
  
  if ($abrirArquivo -eq "S") {
    Write-Host "abrindo o item..."
    Invoke-Item $caminho
  }
  else {
    Write-Host "Ok, até mais!"
  }
}

# Entrar no AnyDesk
function abrirAnyDesk {
  Clear-Host
  Write-Host "Abrindo o AnyDesk....."
  Start-Process AnyDesk
      
}

# Pesquisa de sites

function pesquisaSites {
  param (
    [string]$url
  )
  $url = Read-Host "Entre com a url que deseja acessar ---> "
  Start-Process $url
}

# Abra um arquivo em cpp
function arquivoCppComEstrutura {
  param (
    [string]$caminho,
    [string]$opcao,
    [string]$cpp
  )
  $cpp = @"
#Elabore um programa!

#include <iostream>
using namespace std;

int main()
{
  return 0;
}
/* Feito por Bruno! */
"@

  $caminho = Read-Host "Entre com o caminho ---> "
  $caminho = $caminho + ".cpp"
  $opcao = Read-Host "Deseja o .cpp com estrutura pre montada? [S/N]"
  
  if ($opcao -eq "S") {
    New-Item -ItemType File -path $caminho
    Set-Content -Path $caminho -Value $cpp
    Invoke-Item $caminho
  }
  else {
    Write-Host "Ok, apenas criarei o arquivo!"
    New-Item -ItemType File -path $caminho
    Invoke-Item $caminho -Force
  }
}

# Reiniciar o computador com a quantidade de segundos que o usuário desejar - Bruno - Novo

function reiniciarComputador {
  param (
    [int]$tempo,
    [string]$opcao
  )
  $opcao = Read-Host "Deseja reiniciar o computador mesmo? [S/N]"
  if ($opcao -eq "S") {
    $tempo = Read-Host "Digite a quantidade de segundos em que voce deseja reiniciar o computador --> "
    shutdown.exe /r /t $tempo -Force
  }
  else {
    Write-Host "Cancelando...."
  }
}

Set-ExecutionPolicy RemoteSigned -Scope Process -Force

function baixarMusica {
    $client_id = "d7011ba8"
    $url = "https://api.jamendo.com/v3.0/tracks/?client_id=$client_id&format=json&limit=10"

    try {
        $response = Invoke-RestMethod -Uri $url -Method Get -ErrorAction Stop
    }
    catch {
        Write-Host "Erro ao acessar a API do Jamendo."
        return
    }

    Write-Host "`n🎵 Músicas disponíveis:"
    $index = 1
    foreach ($m in $response.results) {
        Write-Host "$index) $($m.name) - $($m.artist_name)"
        $index++
    }

    $escolha = Read-Host "`nDigite o número da música para baixar"

    if ($escolha -match '^\d+$' -and $escolha -le $response.results.Count) {
        $track = $response.results[$escolha - 1]

        # Remover caracteres inválidos do nome
        $safeName = ($track.name -replace '[\\\/\:\*\?\"<>\|]', '_') + ".mp3"

        Write-Host "Baixando: $($track.name) ..."
        Invoke-WebRequest -Uri $track.audiodownload -OutFile $safeName

        Write-Host "Download concluído: $safeName"
    }
}

baixarMusica


function modoDev {
    param (
        [int]$opcaoAmbiente = 0, 
        [string]$abrirNavegador = "https://stackoverflow.com/questions"
    )

    Clear-Host
    Write-Host "Vamos Codar!"
    Start-Sleep -Seconds 2 

    while ($opcaoAmbiente -ne 1 -and $opcaoAmbiente -ne 2) { 
      
        $opcaoAmbiente = Read-Host "Voce ira desenvolver uma aplicação back-end [1] ou SQL [2]? "
        Clear-Host

        switch ($opcaoAmbiente) {
            1 { 
                Clear-Host
                Write-Host "Abrindo o Visual Studio Code e o Stack Overflow!"
                Start-Sleep -Seconds 3 

                Start-Process $abrirNavegador
                Start-Process Code

                $opcaoTeams = Read-Host "Hoje voce possui tarefa no teams? [S/N] "

                if ($opcaoTeams -ieq "s") {
                    Start-Process ms-teams
                }
                else {
                    Write-Host "Ok, vamos realizar as tarefas!!"
                }

                $opcaoSpotify = Read-Host "Deseja ouvir uma musiquinha enquanto desenvolve? [S/N]"

                if ($opcaoSpotify -ieq "s") {
                    baixarMusica
                }
                else {
                    Write-Host "Ok!"
                }

                break 
            }

            2 {
                Clear-Host
                $abrirXAMPP = "C:\xampp"
                $abrirSQL = "C:\Program Files\MySQL\MySQL Workbench 8.0"
                Write-Host "Abrindo o SQL e o XAMPP!"
                Start-Process $abrirXAMPP
                Start-Process $abrirSQL
                break 
            }

            default {
                Clear-Host
                Write-Host "Opcao Invalida! Escolha 1 ou 2."
                Start-Sleep -Seconds 2
                break
            }
        }
    }

    Write-Host "Ambiente de desenvolvimento pronto!"
}









