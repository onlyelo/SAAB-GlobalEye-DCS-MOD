# Voix de synthese de Windows (anglais), rien n'est telecharge. Usage : appele par generer.mjs
param([string]$Liste, [string]$Dossier)
Add-Type -AssemblyName System.Speech
$s = New-Object System.Speech.Synthesis.SpeechSynthesizer
$s.SelectVoice('Microsoft Zira Desktop')
$f = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(44100, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)
foreach ($l in Get-Content -LiteralPath $Liste) {
	$n, $v, $t = $l.Split('|')
	$s.Rate = [int]$v
	$s.SetOutputToWaveFile((Join-Path $Dossier "$n.wav"), $f)
	$s.Speak($t)
}
$s.SetOutputToNull(); $s.Dispose()
