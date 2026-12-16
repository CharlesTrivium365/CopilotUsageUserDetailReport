<#
.SYNOPSIS
    Inventaire en lecture seule de l'utilisation de Microsoft Copilot par utilisateur sur les 30 derniers jours.

.DESCRIPTION
    Ce script interroge le rapport Microsoft Graph getMicrosoft365CopilotUsageUserDetail
    pour la periode D30. Ce point d'API existe en beta seulement. La permission deleguee
    minimale est Reports.Read.All.

    Le rapport revient en CSV. Le script le convertit en objets PowerShell et les envoie
    dans le pipeline avec les colonnes telles que Graph les retourne, sans les interpreter.
    Il peut aussi enregistrer une copie CSV et un rapport HTML simple.

    Le script est en lecture seule : il n'apporte aucune modification au locataire.
    Il n'offre donc aucun parametre -Apply.

    Microsoft 365 Copilot se nomme maintenant Microsoft Copilot.

.PARAMETER HtmlPath
    Chemin du rapport HTML a produire. Le dossier parent doit exister.
    Un fichier existant au meme chemin est remplace.

.PARAMETER CsvPath
    Chemin d'une copie CSV des lignes retournees par Graph. Le dossier parent doit exister.
    Un fichier existant au meme chemin est remplace.

.PARAMETER KeepConnection
    Garde la session Microsoft Graph ouverte a la fin de l'execution.
    Par defaut, le script appelle Disconnect-MgGraph.

.EXAMPLE
    .\Get-CopilotUsageUserDetail.ps1

    Se connecte avec Reports.Read.All puis envoie une ligne par utilisateur dans le pipeline.

.EXAMPLE
    .\Get-CopilotUsageUserDetail.ps1 | Format-Table -AutoSize

    Affiche les lignes dans la console, comme le script de l'article.

.EXAMPLE
    .\Get-CopilotUsageUserDetail.ps1 -HtmlPath .\rapport-copilot.html -InformationAction Continue

    Produit un rapport HTML et affiche le nombre d'utilisateurs rapportes.

.EXAMPLE
    $lignes = .\Get-CopilotUsageUserDetail.ps1 -CsvPath .\copilot-d30.csv -Verbose
    $lignes.Count

    Enregistre une copie CSV et garde les objets dans une variable.

.INPUTS
    Aucune.

.OUTPUTS
    System.Management.Automation.PSCustomObject

.NOTES
    Version     : 1.0.0
    Auteur      : Charles Jenkins
    Module      : Microsoft.Graph (Install-Module Microsoft.Graph)
    Permission  : Reports.Read.All
    Point d'API : beta au 19 novembre 2026, la forme de la sortie peut changer.

.LINK
    https://trivium365.com/blog/apps-copilot-cowork-managed-runtime-tenant/
#>
[CmdletBinding()]
[OutputType([System.Management.Automation.PSCustomObject])]
param(
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$HtmlPath,

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$CsvPath,

    [Parameter()]
    [switch]$KeepConnection
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$period = 'D30'
$uri = "https://graph.microsoft.com/beta/reports/getMicrosoft365CopilotUsageUserDetail(period='$period')"

# Verification des dossiers de sortie avant toute connexion
foreach ($outputPath in @($HtmlPath, $CsvPath)) {
    if (-not [string]::IsNullOrWhiteSpace($outputPath)) {
        $parent = Split-Path -Path $outputPath -Parent
        if ($parent -and -not (Test-Path -LiteralPath $parent -PathType Container)) {
            throw "Le dossier de sortie n'existe pas : $parent"
        }
    }
}

Write-Verbose -Message 'Connexion a Microsoft Graph avec la permission Reports.Read.All'
Connect-MgGraph -Scopes 'Reports.Read.All'

$rows = @()
try {
    Write-Verbose -Message "Point d'API interroge (beta) : $uri"
    $response = Invoke-MgGraphRequest -Method GET -Uri $uri -OutputType HttpResponseMessage

    if (-not $response.IsSuccessStatusCode) {
        throw "Microsoft Graph a retourne le code HTTP $([int]$response.StatusCode)."
    }

    # Le rapport Graph revient en CSV
    $csv = $response.Content.ReadAsStringAsync().Result
    $response.Dispose()

    if (-not [string]::IsNullOrWhiteSpace($csv)) {
        # Retire une marque d'ordre d'octets eventuelle pour garder un premier en-tete propre
        $csv = $csv.TrimStart([char]0xFEFF)
        $rows = @($csv | ConvertFrom-Csv)
    }
}
finally {
    if (-not $KeepConnection) {
        Write-Verbose -Message 'Deconnexion de Microsoft Graph'
        Disconnect-MgGraph | Out-Null
    }
}

$count = $rows.Count
Write-Information -MessageData "Periode : $period"
Write-Information -MessageData "Nombre d'utilisateurs rapportes : $count"

if (-not [string]::IsNullOrWhiteSpace($CsvPath)) {
    $rows | Export-Csv -LiteralPath $CsvPath -NoTypeInformation -Encoding UTF8
    Write-Information -MessageData "Copie CSV : $CsvPath"
}

if (-not [string]::IsNullOrWhiteSpace($HtmlPath)) {
    $generatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm')
    $head = @'
<meta charset="utf-8">
<title>Utilisation de Microsoft Copilot (D30)</title>
<style>
body { font-family: Segoe UI, Arial, sans-serif; margin: 24px; color: #222; }
h1 { font-size: 1.4em; }
.note { color: #555; }
table { border-collapse: collapse; font-size: 0.9em; }
th, td { border: 1px solid #ccc; padding: 4px 8px; text-align: left; }
th { background: #f0f0f0; }
</style>
'@
    $preContent = "<h1>Utilisation de Microsoft Copilot par utilisateur</h1>" +
        "<p>Periode : $period</p>" +
        "<p>Genere le : $generatedAt</p>" +
        "<p>Nombre d'utilisateurs rapportes : $count</p>" +
        "<p class='note'>Source : Microsoft Graph beta, getMicrosoft365CopilotUsageUserDetail. " +
        "Colonnes telles que Graph les retourne. Ce rapport montre l'usage de Copilot " +
        "et non les apps creees dans Copilot Cowork ni la consommation facturee a l'usage.</p>"

    if ($count -gt 0) {
        $html = $rows | ConvertTo-Html -Head $head -PreContent $preContent
    }
    else {
        $html = ConvertTo-Html -Head $head -Body ($preContent + '<p>Aucune ligne retournee par Microsoft Graph.</p>')
    }

    $html | Out-File -LiteralPath $HtmlPath -Encoding utf8
    Write-Information -MessageData "Rapport HTML : $HtmlPath"
}

Write-Output -InputObject $rows
