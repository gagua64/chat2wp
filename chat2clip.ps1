# chat2clip.ps1
# Converte il Markdown presente negli Appunti in RTF e lo rimette negli Appunti,
# pronto da incollare (Ctrl+V o pulsante macro) in WordPerfect.
#
# Requisiti: pandoc nel PATH. Va eseguito con -Sta (vedi macro / README).

Add-Type -AssemblyName System.Windows.Forms

$ErrorActionPreference = 'Stop'
$tmpBase = Join-Path ([System.IO.Path]::GetTempPath()) ("chat2wp-{0}" -f [guid]::NewGuid())
$tmpMd   = "$tmpBase.md"
$tmpRtf  = "$tmpBase.rtf"

try {
    $pandoc = Get-Command pandoc -CommandType Application -ErrorAction Stop
    $md = Get-Clipboard -Raw

    if ([string]::IsNullOrWhiteSpace($md)) {
        throw 'Gli Appunti non contengono testo Markdown.'
    }

    # Input scritto in UTF-8 SENZA BOM: evita che il pipe ASCII di PowerShell
    # trasformi le lettere accentate in "?" prima ancora che pandoc le veda.
    [System.IO.File]::WriteAllText(
        $tmpMd,
        $md,
        (New-Object System.Text.UTF8Encoding $false)
    )

    & $pandoc.Source -f gfm -t rtf -s -o $tmpRtf $tmpMd
    if ($LASTEXITCODE -ne 0) {
        throw "Pandoc ha terminato la conversione con codice $LASTEXITCODE."
    }
    if (-not (Test-Path -LiteralPath $tmpRtf)) {
        throw 'Pandoc non ha creato il file RTF atteso.'
    }

    $rtf = [System.IO.File]::ReadAllText($tmpRtf)

    # FONT del corpo. Pandoc usa Helvetica (sans, assente su Windows).
    $fontPattern = '\\fswiss\s+Helvetica'
    if (-not [regex]::IsMatch($rtf, $fontPattern)) {
        throw 'Formato RTF inatteso: font Helvetica non trovato.'
    }
    $rtf = [regex]::Replace($rtf, $fontPattern, '\fswiss Aptos')

    # DIMENSIONE del corpo. \fs e' in mezzi-punti: 22=11pt.
    $sizePattern = '(\\pard\s+\\q[a-z]+\s+\\f0)\s+'
    if (-not [regex]::IsMatch($rtf, $sizePattern)) {
        throw 'Formato RTF inatteso: paragrafi del corpo non trovati.'
    }
    $rtf = [regex]::Replace($rtf, $sizePattern, '$1\fs22 ')

    # Accenti tonici russi: Pandoc rappresenta i caratteri non ASCII come
    # sequenze RTF \uN?. La trasformazione avviene qui (non nel Markdown), quindi
    # funziona anche dentro il codice inline. Si limita alle vocali cirilliche.
    $russianVowelCodes = '1040|1045|1025|1048|1054|1059|1067|1069|1070|1071|1072|1077|1105|1080|1086|1091|1099|1101|1102|1103'
    $stressPattern = "(\\u(?:$russianVowelCodes)\?)(?:\\u769\?|" + [char]0x0301 + ')'
    $rtf = [regex]::Replace($rtf, $stressPattern, '{\b $1}')

    [System.Windows.Forms.Clipboard]::SetText(
        $rtf,
        [System.Windows.Forms.TextDataFormat]::Rtf
    )
}
catch {
    [System.Windows.Forms.MessageBox]::Show(
        "chat2wp: $($_.Exception.Message)",
        'chat2wp',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
    exit 1
}
finally {
    Remove-Item -LiteralPath $tmpMd, $tmpRtf -Force -ErrorAction SilentlyContinue
}
