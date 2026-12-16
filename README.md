# CopilotUsageUserDetailReport

Script PowerShell en lecture seule qui sort l'utilisation de Microsoft Copilot (anciennement Microsoft 365 Copilot) par utilisateur sur les 30 derniers jours à partir de Microsoft Graph. Il accompagne l'article de Charles Jenkins [Les apps créées dans Copilot Cowork tournent dans ton tenant](https://trivium365.com/blog/apps-copilot-cowork-managed-runtime-tenant/).

## À quoi sert l'outil

Avant de laisser Copilot Cowork créer des apps et consommer des crédits Copilot, il vaut la peine de savoir qui se sert déjà de Copilot dans votre locataire. Le script :

- se connecte à Microsoft Graph avec la permission déléguée Reports.Read.All ;
- appelle le rapport `getMicrosoft365CopilotUsageUserDetail(period='D30')` du point d'API bêta ;
- convertit le CSV retourné en objets PowerShell avec les colonnes telles que Graph les retourne ;
- peut enregistrer une copie CSV et un rapport HTML simple ;
- se déconnecte de Microsoft Graph à la fin.

Le script ne modifie rien dans le locataire. Comme aucune action n'écrit dans le locataire, il n'offre aucun paramètre `-Apply`.

## Pourquoi maintenant

Le 17 novembre 2026, à Microsoft Ignite, Microsoft a annoncé dans le billet What's new in Copilot Cowork at Ignite 2026 que la création d'apps (app building) dans Copilot Cowork passe en disponibilité générale. Ces apps tournent dans le locataire sur le Copilot Managed Runtime, lui aussi en disponibilité générale. Selon Microsoft, l'équipe TI peut voir et gérer chaque app dans le centre d'administration Microsoft 365.

Cowork est facturé à l'usage en crédits Copilot. Microsoft Learn précise : « Admins must set up a billing policy before a user can use AI experiences that require usage-based billing. » Connaître l'usage actuel de Copilot aide à décider s'il faut ouvrir Cowork et app building rapidement ou d'abord à une petite équipe.

Certaines nouveautés du même billet se déploient seulement aux clients du programme Frontier (améliorations d'Auto, recommandations proactives, plugin Workforce Intelligence, Agent 365 Business Analytics). Agent 365 Cost Management est décrit dans le centre d'administration sans étiquette de disponibilité claire : vérifiez dans votre locataire.

## Prérequis

- Windows PowerShell 5.1 ou PowerShell 7.
- Module Microsoft.Graph : `Install-Module Microsoft.Graph`.
- Permission Microsoft Graph minimale : Reports.Read.All (déléguée, demandée par `Connect-MgGraph -Scopes "Reports.Read.All"`).
- Rôles : les sources consultées ne précisent pas de rôle Microsoft Entra pour ce rapport. Il faut un compte qui peut obtenir la permission Reports.Read.All dans votre locataire (consentement déjà accordé ou accordé par un administrateur).

## Installation

1. Téléchargez ou clonez ce dépôt.
2. Installez le module au besoin :

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
```

3. Ouvrez une session PowerShell dans le dossier du dépôt.

## Utilisation

Aide complète :

```powershell
Get-Help .\Get-CopilotUsageUserDetail.ps1 -Full
```

Afficher les lignes dans la console :

```powershell
.\Get-CopilotUsageUserDetail.ps1 | Format-Table -AutoSize
```

Produire un rapport HTML et afficher le nombre d'utilisateurs rapportés :

```powershell
.\Get-CopilotUsageUserDetail.ps1 -HtmlPath .\rapport-copilot.html -InformationAction Continue
```

Enregistrer une copie CSV et garder les objets pour un traitement ultérieur :

```powershell
$lignes = .\Get-CopilotUsageUserDetail.ps1 -CsvPath .\copilot-d30.csv -Verbose
$lignes.Count
```

Garder la session Microsoft Graph ouverte après l'exécution :

```powershell
.\Get-CopilotUsageUserDetail.ps1 -KeepConnection
```

### Paramètres

| Paramètre | Rôle |
| --- | --- |
| `HtmlPath` | Chemin du rapport HTML à produire. Le dossier parent doit exister. Un fichier existant est remplacé. |
| `CsvPath` | Chemin d'une copie CSV des lignes retournées. Le dossier parent doit exister. Un fichier existant est remplacé. |
| `KeepConnection` | Ne pas appeler `Disconnect-MgGraph` à la fin. |

Les messages d'information (période, nombre d'utilisateurs, fichiers produits) s'affichent avec `-InformationAction Continue`. Les détails techniques s'affichent avec `-Verbose`.

## Exemple de sortie

Exemple fictif présenté à titre d'illustration seulement. Les colonnes réelles sont celles que Microsoft Graph retourne au moment de l'exécution.

```text
Periode : D30
Nombre d'utilisateurs rapportes : 42
Rapport HTML : .\rapport-copilot.html
```

Le rapport HTML reprend la période, la date de génération, le nombre d'utilisateurs puis un tableau avec une ligne par utilisateur.

## Limites connues

- Le point d'API `getMicrosoft365CopilotUsageUserDetail` existe en bêta seulement (au 19 novembre 2026). La forme de la sortie peut changer sans préavis.
- Seule la période D30 est utilisée parce que c'est la seule documentée dans les sources de l'article.
- Le script n'interprète pas les colonnes : il les transmet telles que Graph les retourne.
- Ce rapport montre l'usage de Copilot. Il ne montre pas les apps créées dans Copilot Cowork ni la consommation facturée à l'usage en crédits Copilot. Pour la dépense, consultez le centre d'administration Microsoft 365 (et Agent 365 Cost Management quand il sera disponible dans votre locataire).
- La connexion est interactive et déléguée. L'authentification par application n'est pas couverte.
- Aucun outil n'a été exécuté pour produire l'exemple de sortie ci-dessus.

## Article et sources

- Article : [Les apps créées dans Copilot Cowork tournent dans ton tenant](https://trivium365.com/blog/apps-copilot-cowork-managed-runtime-tenant/)
- [What's new in Copilot Cowork at Ignite 2026](https://techcommunity.microsoft.com/blog/microsoft-copilot-blog/whats-new-in-copilot-cowork-at-ignite-2026/4572242), Microsoft Copilot Blog, 17 novembre 2026
- [Microsoft Learn : User subscription license and usage-based billing](https://learn.microsoft.com/fr-fr/microsoft-365/copilot/user-subscription-license-usage-based-billing)

## Licence

MIT. Voir le fichier [LICENSE](LICENSE).


## Démonstration en vidéo

https://www.youtube.com/watch?v=Kcc_PbRxKE0
