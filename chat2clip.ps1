# chat2clip.ps1
# Converte il Markdown presente negli Appunti in RTF e lo rimette negli Appunti,
# pronto da incollare (Ctrl+V o pulsante macro) in WordPerfect.
#
# Requisiti: pandoc nel PATH. Va eseguito con -Sta (vedi macro / README).

Add-Type -AssemblyName System.Windows.Forms

$ErrorActionPreference = 'Stop'

# Come mostrare l'accento tonico russo:
#   Accent    = accento acuto visibile sulla vocale (workaround per WordPerfect)
#   Highlight = vocale in grassetto e sottolineata (fallback compatibile)
$stressDisplay = 'Accent'

$tmpBase = Join-Path ([System.IO.Path]::GetTempPath()) ("chat2wp-{0}" -f [guid]::NewGuid())
$tmpMd   = "$tmpBase.md"
$tmpRtf  = "$tmpBase.rtf"

try {
    $pandoc = Get-Command pandoc -CommandType Application -ErrorAction Stop
    $md = Get-Clipboard -Raw

    if ([string]::IsNullOrWhiteSpace($md)) {
        throw 'Gli Appunti non contengono testo Markdown.'
    }

    # Accenti tonici russi: sostituisce temporaneamente vocale + U+0301 con
    # un token ASCII. Non inserisce ** nel Markdown: marcatori di grassetto
    # annidati (es. **Хот**е**л**) evidenzierebbero le lettere sbagliate.
    # Code point espliciti: lo script resta ASCII-safe anche in Windows
    # PowerShell 5.1, che puo' leggere male uno script UTF-8 senza BOM.
    $russianVowels = '[\u0410\u0415\u0401\u0418\u041E\u0423\u042B\u042D\u042E\u042F\u0430\u0435\u0451\u0438\u043E\u0443\u044B\u044D\u044E\u044F]'
    $stressPattern = '(' + $russianVowels + ')\u0301'
    $stressTokenPrefix = 'CHATZWPSTRESS'
    $md = [regex]::Replace($md, $stressPattern, {
        param($match)
        $codePoint = [int][char]$match.Groups[1].Value
        return "$stressTokenPrefix$($codePoint)X"
    })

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

    # Ripristina ogni token. WordPerfect visualizza U+0301 sulla lettera
    # successiva anziche' sulla precedente: in modalita' Accent invertiamo
    # quindi intenzionalmente l'ordine standard e scriviamo accento + vocale.
    # Highlight mantiene il comportamento alternativo gia' collaudato.
    $stressTokenPattern = "$stressTokenPrefix(\d{4})X"
    switch ($stressDisplay) {
        'Accent' {
            $rtf = [regex]::Replace($rtf, $stressTokenPattern, {
                param($match)
                return '{\u769?\u' + $match.Groups[1].Value + '?}'
            })
        }
        'Highlight' {
            $rtf = [regex]::Replace($rtf, $stressTokenPattern, {
                param($match)
                return '{\b\ul \u' + $match.Groups[1].Value + '?}'
            })
        }
        default {
            throw "Modalita accento non valida: $stressDisplay."
        }
    }
    if ($rtf.Contains($stressTokenPrefix)) {
        throw 'Impossibile ripristinare uno o piu accenti tonici.'
    }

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
