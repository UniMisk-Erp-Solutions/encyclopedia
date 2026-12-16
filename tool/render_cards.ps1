param([string]$Data,[string]$Assets,[string]$Out,[string]$Only='')
Add-Type -AssemblyName PresentationCore,PresentationFramework,WindowsBase
$birds = Get-Content -Raw -Encoding UTF8 $Data | ConvertFrom-Json
$W = 1240
$M = 80
$TW = $W - 2*$M
function Brush($hex){ $b=New-Object System.Windows.Media.SolidColorBrush ([System.Windows.Media.ColorConverter]::ConvertFromString($hex)); $b.Freeze(); $b }
$cDark=Brush '#1F4D3A'; $cBg=Brush '#F6F2E7'; $cText=Brush '#22322B'; $cSub=Brush '#4B6B5C'; $cTitle=Brush '#2E7D5B'; $cWhite=Brush '#FFFFFF'; $cCard=Brush '#FFFFFF'; $cLine=Brush '#CFE0D6'; $cFun=Brush '#E3F1E8'
function Txt($dc,[string]$t,[double]$x,[double]$y,[double]$w,[string]$font,[double]$size,$brush,[bool]$bold,[bool]$italic,[bool]$draw){
  $face = New-Object System.Windows.Media.Typeface((New-Object System.Windows.Media.FontFamily $font),$(if($italic){[System.Windows.FontStyles]::Italic}else{[System.Windows.FontStyles]::Normal}),$(if($bold){[System.Windows.FontWeights]::Bold}else{[System.Windows.FontWeights]::Normal}),[System.Windows.FontStretches]::Normal)
  $ft = New-Object System.Windows.Media.FormattedText($t,[System.Globalization.CultureInfo]::GetCultureInfo('en-US'),[System.Windows.FlowDirection]::LeftToRight,$face,$size,$brush,1.0)
  $ft.MaxTextWidth=$w
  if($draw){ $dc.DrawText($ft,(New-Object System.Windows.Point($x,$y))) }
  return $ft.Height
}
function Page($b,[bool]$gu,[string]$tmpImg,[bool]$draw,$dc){
  $i = if($gu){1}else{0}
  $sans = if($gu){'Nirmala UI'}else{'Segoe UI'}
  $serif = if($gu){'Nirmala UI'}else{'Georgia'}
  $f=$b.fields
  $y=0
  # header band
  $hh=150
  if($draw){ $dc.DrawRectangle($cDark,$null,(New-Object System.Windows.Rect(0,0,$W,$hh))) }
  $null = Txt $dc ($(if($gu){'નળ સરોવર પક્ષી અભયારણ્ય'}else{'Nal Sarovar Bird Sanctuary'})) $M 38 $TW $sans 34 (Brush '#CFE8DA') $false $false $draw
  $null = Txt $dc ($(if($gu){'પક્ષી માહિતી કાર્ડ'}else{'Bird Information Card'})) $M 84 $TW $sans 26 (Brush '#9FC7B2') $false $false $draw
  $y=$hh+50
  $h = Txt $dc $f.name[$i] $M $y $TW $serif 74 $cText $true $false $draw
  $y += $h + 6
  $h = Txt $dc $b.sci $M $y $TW 'Georgia' 38 $cSub $false $true $draw
  $y += $h + 34
  # photo
  if($draw){
    $bi = New-Object System.Windows.Media.Imaging.BitmapImage
    $bi.BeginInit(); $bi.UriSource = (New-Object System.Uri("$Assets\birds\$($b.n).webp")); $bi.CacheOption='OnLoad'; $bi.EndInit(); $bi.Freeze()
    $ph = [math]::Round($TW * $bi.PixelHeight / $bi.PixelWidth)
    $dc.DrawImage($bi,(New-Object System.Windows.Rect($M,$y,$TW,$ph)))
    $script:photoH = $ph
  } else { $script:photoH = [math]::Round($TW * 684 / 948) }
  $y += $script:photoH + 34
  # chips
  $chip = "$($f.status[$i])   ·   $($f.arrives[$i])"
  $h = Txt $dc $chip $M $y $TW $sans 34 $cTitle $true $false $draw
  $y += $h + 34
  # about
  $h = Txt $dc ($(if($gu){'વિશે'}else{'About'})) $M $y $TW $serif 54 $cText $true $false $draw
  $y += $h + 10
  $h = Txt $dc $f.about[$i] $M $y $TW $sans 33 $cText $false $false $draw
  $y += $h + 44
  # details card
  $rows = @(
    @($(if($gu){'સ્થળાંતર શરૂ'}else{'Starts migrating'}), $f.start[$i]),
    @($(if($gu){'અંતર'}else{'Distance'}), $f.distance[$i]),
    @($(if($gu){'ખોરાક'}else{'Eating habit'}), $f.diet[$i]),
    @($(if($gu){'લુપ્ત થવાનું જોખમ'}else{'Extinction risk'}), $f.conservation[$i]),
    @($(if($gu){'વસ્તીનું વલણ'}else{'Population trend'}), $f.trend[$i]),
    @($(if($gu){'વિશ્વની વસ્તી'}else{'World population'}), $f.population[$i]),
    @($(if($gu){'કદ'}else{'Size'}), $f.size[$i]),
    @($(if($gu){'વજન'}else{'Weight'}), $f.weight[$i]),
    @($(if($gu){'પ્રજનન ઋતુ'}else{'Breeding season'}), $f.breeding[$i]),
    @($(if($gu){'સમાગમ ઋતુ'}else{'Mating season'}), $f.mating[$i]),
    @($(if($gu){'પસંદગીનું રહેઠાણ'}else{'Preferred habitat'}), $f.habitat[$i])
  )
  # measure card height
  $ch = 40
  foreach($r in $rows){ $ch += (Txt $dc $r[0] 0 0 ($TW-80) $sans 29 $cTitle $true $false $false) + 4 + (Txt $dc $r[1] 0 0 ($TW-80) $sans 33 $cText $false $false $false) + 30 }
  $ch += 10
  if($draw){ $dc.DrawRoundedRectangle($cCard,(New-Object System.Windows.Media.Pen($cLine,2)),(New-Object System.Windows.Rect($M,$y,$TW,$ch)),28,28) }
  $yy = $y + 36
  foreach($r in $rows){
    $h1 = Txt $dc $r[0] ($M+40) $yy ($TW-80) $sans 29 $cTitle $true $false $draw
    $yy += $h1 + 4
    $h2 = Txt $dc $r[1] ($M+40) $yy ($TW-80) $sans 33 $cText $false $false $draw
    $yy += $h2 + 30
  }
  $y += $ch + 40
  # fun fact
  $fh = 50 + (Txt $dc ($(if($gu){'રસપ્રદ વાત'}else{'Fun fact'})) 0 0 ($TW-80) $serif 44 $cText $true $false $false) + 8 + (Txt $dc $f.fun[$i] 0 0 ($TW-80) $sans 33 $cText $false $false $false)
  if($draw){ $dc.DrawRoundedRectangle($cFun,$null,(New-Object System.Windows.Rect($M,$y,$TW,$fh)),28,28) }
  $h1 = Txt $dc ($(if($gu){'રસપ્રદ વાત'}else{'Fun fact'})) ($M+40) ($y+28) ($TW-80) $serif 44 $cText $true $false $draw
  $null = Txt $dc $f.fun[$i] ($M+40) ($y+28+$h1+8) ($TW-80) $sans 33 $cText $false $false $draw
  $y += $fh + 50
  $null = Txt $dc ($(if($gu){'નળ સરોવર પક્ષી અભયારણ્ય, ગુજરાત'}else{'Nal Sarovar Bird Sanctuary, Gujarat'})) $M $y $TW $sans 26 $cSub $false $false $draw
  $y += 60
  return [int]$y
}
foreach($b in $birds){
  if($Only -ne '' -and "$($b.n)" -ne $Only){ continue }
  foreach($gu in @($false,$true)){
    $dv0 = New-Object System.Windows.Media.DrawingVisual
    $dc0 = $dv0.RenderOpen(); $total = Page $b $gu '' $false $dc0; $dc0.Close()
    $dv = New-Object System.Windows.Media.DrawingVisual
    $dc = $dv.RenderOpen()
    $dc.DrawRectangle($cBg,$null,(New-Object System.Windows.Rect(0,0,$W,$total)))
    $null = Page $b $gu '' $true $dc
    $dc.Close()
    $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap($W,$total,96,96,[System.Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($dv)
    $enc = New-Object System.Windows.Media.Imaging.JpegBitmapEncoder
    $enc.QualityLevel = 88
    $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $path = "$Out\$($b.n)_$(if($gu){'gu'}else{'en'}).jpg"
    $fs = [System.IO.File]::Create($path); $enc.Save($fs); $fs.Close()
  }
}
Write-Output 'rendered'
