# Journal des modifications

## 1.0.0 (2026-11-27)

- Première version.
- Lecture en lecture seule du rapport Microsoft Graph bêta `getMicrosoft365CopilotUsageUserDetail(period='D30')` avec la permission Reports.Read.All.
- Sortie en objets PowerShell avec les colonnes telles que Graph les retourne.
- Copie CSV facultative (`-CsvPath`) et rapport HTML simple facultatif (`-HtmlPath`).
- Déconnexion de Microsoft Graph à la fin sauf avec `-KeepConnection`.
