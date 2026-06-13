# chat2clip.ps1
# Converte il Markdown presente negli Appunti in RTF e lo rimette negli Appunti,
# pronto da incollare (Ctrl+V o pulsante macro) in WordPerfect.
#
# Requisiti: pandoc nel PATH. Va eseguito con -Sta (vedi macro / README).

Add-Type -AssemblyName System.Windows.Forms

$md     = Get-Clipboard -Raw
$tmpMd  = "$env:TEMP\chat.md"
$tmpRtf = "$env:TEMP\chat.rtf"

# Accenti tonici russi -> vocale tonica in grassetto
$md = [regex]::Replace($md, '(\p{L})\u0301', '**$1**')

# Input scritto in UTF-8 SENZA BOM: evita che il pipe ASCII di PowerShell
# trasformi le lettere accentate in "?" prima ancora che pandoc le veda.
[System.IO.File]::WriteAllText($tmpMd, $md, (New-Object System.Text.UTF8Encoding $false))

pandoc -f gfm -t rtf -s -o $tmpRtf $tmpMd
$rtf = [System.IO.File]::ReadAllText($tmpRtf)

# FONT del corpo. pandoc usa Helvetica (sans, assente su Windows -> sostituzione brutta).
#   \froman = serif, \fswiss = sans-serif. Aptos e Calibri sono sans -> \fswiss.
$rtf = $rtf -replace '\\fswiss Helvetica', '\fswiss Aptos'

# DIMENSIONE del corpo. pandoc non la imposta, quindi WordPerfect applicherebbe il
# suo default. \fs e' in mezzi-punti: 22=11pt, 24=12pt, 20=10pt. I titoli tengono la loro.
$rtf = $rtf -replace '(\\pard \\q[a-z] \\f0) ', '$1\fs22 '

[System.Windows.Forms.Clipboard]::SetText($rtf, [System.Windows.Forms.TextDataFormat]::Rtf)
