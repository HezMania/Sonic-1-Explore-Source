# Redraw both sheets from TileExplorer.html and the original 8x8 tile.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$doc=Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $PSScriptRoot 'TileExplorer.html')
$payload=[regex]::Match($doc,'(?m)^const data=(.*);\r?$').Groups[1].Value
$model=ConvertFrom-Json -InputObject $payload
$source=[System.Drawing.Bitmap]::new((Join-Path (Split-Path $PSScriptRoot) 'placeholderX.png'))
$brushes=@{}
$fonts=@{}
$mint='#75E7C3'
$dull='#B0C5D2'
$gold='#FFCA85'
function Get-Paint($name) {
    if (!$brushes.ContainsKey($name)) {
        $brushes[$name]=[System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml($name))
    }
    return $brushes[$name]
}
function Get-Tint([int]$id) {
    $h=($id*137.508)%360
    $light=@(.65,.74,.57,.68)[[Math]::Floor($id/7)%4]
    $d=.87*[Math]::Min($light,(1-$light))
    $rgb=foreach($i in 0,8,4){
        $k=($i+$h/30)%12
        $f=[Math]::Max(-1.0,[Math]::Min([Math]::Min(($k-3),(9-$k)),1.0))
        [int][Math]::Round(255*($light-$d*$f))
    }
    return ('#{0:X2}{1:X2}{2:X2}' -f $rgb[0],$rgb[1],$rgb[2])
}
function Write-Label([string]$value,[int]$x,[int]$y,[int]$sz,$ink='#ECF4F8',$style='Regular',$font='Segoe UI') {
    $key="$font $sz $style"
    if (!$fonts.ContainsKey($key)){$fonts[$key]=[System.Drawing.Font]::new($font,$sz,[System.Drawing.FontStyle]$style,[System.Drawing.GraphicsUnit]::Pixel)}
    $g.DrawString($value,$fonts[$key],(Get-Paint $ink),[single]$x,[single]$y)
}
function Set-Panel([int]$x,[int]$y,[int]$w,[int]$h,$color='#182735'){
    $g.FillRectangle((Get-Paint $color),$x,$y,$w,$h)
}
function Show-Frame([int]$id,[int]$cx,[int]$top,[int]$scale,[int]$shift=0,[switch]$Real,[switch]$Numbers) {
    $frame=$model.items[$id]
    $pcs=$frame.p
    $x0=($pcs | ForEach-Object { $_[0] } | Measure-Object -Minimum).Minimum
    $x1=($pcs | ForEach-Object { $_[0]+8*$_[2] } | Measure-Object -Maximum).Maximum
    $y0=($pcs | ForEach-Object { $_[1] } | Measure-Object -Minimum).Minimum
    $left=$cx-($x1-$x0)*$scale/2
    $unit=$scale*8
    if($Real){$bank=$model.art.($frame.art)}
    for($j=$pcs.Count-1;$j -ge 0;$j--){
        $x,$y,$w,$h,$start,$flags=$pcs[$j]
        $flipX=($flags -band 1)
        $flipY=($flags -band 2)
        for($i=0;$i -lt $w;$i++){
            for($r=0;$r -lt $h;$r++){
                $tid=$start+$i*$h+$r+$shift
                $across=if($flipX){$w-1-$i}else{$i}
                $down=if($flipY){$h-1-$r}else{$r}
                $px=[int]($left+($x-$x0)*$scale+$unit*$across)
                $py=[int]( $top+($y-$y0)*$scale+$unit*$down)
                if($Real){$pattern=$bank[1][$tid-$bank[0]]}else{$tint=Get-Tint $tid}
                for($u=0;$u -lt 8;$u++){
                    for($v=0;$v -lt 8;$v++){
                        if($Real){
                            $idx=[Convert]::ToInt32([string]$pattern[8*$v+$u],16)
                            if($idx -eq 0){continue}
                            $paint=Get-Paint $bank[2][$idx]
                        }else{
                            $src=$source.GetPixel($u,$v)
                            if(!$src.A){continue}
                            $paint=if($src.G -gt $src.R -and $src.G -gt $src.B){Get-Paint $tint}else{Get-Paint ('#{0:X2}{1:X2}{2:X2}' -f $src.R,$src.G,$src.B)}
                        }
                        $dx=if($flipX){7-$u}else{$u}
                        $dy=if($flipY){7-$v}else{$v}
                        $g.FillRectangle($paint,[int]($px+$scale*$dx),[int]($py+$scale*$dy),$scale,$scale)
                    }
                }
                if($Numbers){
                    $str=$tid.ToString('X2')
                    $tw=10*$str.Length+3
                    $tx=$px+($unit-$tw)/2
                    $ty=$py+($unit-18)/2
                    Set-Panel $tx $ty $tw 18 '#050F19'
                    Write-Label $str $tx ($ty-1) 17 '#FFFFFF' Bold Consolas
                }
            }
        }
    }
}
function Save-Sheet([string]$name){
    $g.Dispose()
    $sheet.Save((Join-Path $PSScriptRoot $name),[System.Drawing.Imaging.ImageFormat]::Png)
    $sheet.Dispose()
}
$sheet=[System.Drawing.Bitmap]::new(1440,1220)
$g=[System.Drawing.Graphics]::FromImage($sheet)
$g.TextRenderingHint=[System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.ColorTranslator]::FromHtml('#0B151F'))
Write-Label 'SONIC 1 EXPLORE   /   REV01 RESTORATION                                     SPRITE MAPPINGS   01' 36 22 19 $mint Bold Consolas
Write-Label 'Where the 8×8 tiles repeat' 33 46 43 '#F5FBFF' Bold
Write-Label 'Each X uses the color of its hex tile ID. Compare IDs within the same art bank. Counts include overlapping pieces.' 37 108 21 $dull
Set-Panel 40 164 452 1006
Write-Label '01   /   UNUSED MAPPING' 66 186 18 $mint Bold Consolas
Write-Label 'YUKA_A · Column' 64 211 30 '#FFFFFF' Bold
Write-Label '64×144 px    /    160 uses    /    32 IDs' 66 257 19 $dull
Show-Frame 0 266 312 5 -Numbers
Set-Panel 265 312 2 720 '#DCE9EE'
Write-Label 'The right half mirrors the left.' 65 1049 20 '#EDF5F9' Bold
Write-Label '$CA–$D9 ×2     $DA–$E9 ×8' 66 1086 21 $mint Bold Consolas
Write-Label '16 shaft tiles sit behind the cap.' 66 1121 19 $dull
Set-Panel 510 164 438 434
Write-Label '02   /   UNUSED MAPPING' 535 186 18 $mint Bold Consolas
Write-Label 'UKISHIMA · Platform' 533 211 29 '#FFFFFF' Bold
Write-Label '48×32 px    /    24 uses    /    24 IDs' 535 257 19 $dull
Show-Frame 1 729 335 6 -Numbers
Write-Label '$3C–$53   Each tile appears once.' 535 548 19 $dull
Set-Panel 966 164 434 434
Write-Label '03   /   UNUSED MAPPING' 991 186 18 $mint Bold Consolas
Write-Label 'SWICH · Object $1D' 989 211 29 '#FFFFFF' Bold
Write-Label '32×48 px    /    24 uses    /    12 IDs' 991 257 19 $dull
Show-Frame 2 1183 297 5 -Numbers
Write-Label '$54–$5F   Both sides face the same way.' 990 548 18 $dull
Set-Panel 510 616 890 330
Write-Label '04   /   MISSING FIRE ART     ·     INFERRED ORDER' 535 635 18 $gold Bold Consolas
Write-Label 'Four 16×32 flames' 533 659 29 '#FFFFFF' Bold
Write-Label 'The notes give the full range. Each frame below assumes eight consecutive tiles.' 535 701 19 $dull
foreach($i in 0..3){
    $cx=634+214*$i
    Show-Frame (3+$i) $cx 746 5 -Numbers
    Write-Label ('F{0}  ${1:X2}–${2:X2}' -f ($i+1),(44+8*$i),(51+8*$i)) ($cx-59) 911 18 '#EDF5F9' Bold Consolas
}
Set-Panel 510 964 890 206
Write-Label '05   /   ZONE-DEPENDENT ART' 535 985 18 $gold Bold Consolas
Write-Label 'Optional button flash' 533 1009 28 '#FFFFFF' Bold
Write-Label 'Labyrinth overwrites $50F with a cork tile.' 535 1054 19 $dull
Write-Label 'Marble omits all four flash tiles.' 535 1083 19 $dull
Write-Label 'Spring Yard and Scrap Brain have all four.' 535 1112 19 $dull
Show-Frame 7 1208 1003 7 -Numbers
Write-Label 'VRAM   $50F–$512' 1129 1124 18 $mint Bold Consolas
Write-Label 'Source   s1built.bin  /  CodeBook chapters 15 and 30                                      Tile   placeholderX.png' 37 1182 17 $dull Regular Consolas
Save-Sheet 'TileReuse.png'

$sheet=[System.Drawing.Bitmap]::new(1440,1060)
$g=[System.Drawing.Graphics]::FromImage($sheet)
$g.TextRenderingHint=[System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.ColorTranslator]::FromHtml('#0B151F'))
Write-Label 'SONIC 1 EXPLORE   /   REV01 RESTORATION                                     SPRITE MAPPINGS   02' 36 22 19 $mint Bold Consolas
Write-Label 'What the current art draws' 33 46 43 '#F5FBFF' Bold
Write-Label 'The left column tests the original IDs against Green Hill. Each graphic uses the piece order and flips from the ROM.' 37 108 21 $dull
Set-Panel 40 160 1360 538
Write-Label 'UNUSED IDS' 70 182 18 $gold Bold Consolas
Write-Label 'CURRENT IDS' 385 182 18 $mint Bold Consolas
Show-Frame 0 218 225 3 -Real
Show-Frame 0 530 225 3 -5 -Real
Set-Panel 692 185 2 487 '#405668'
Write-Label 'YUKA_A · A five-tile shift' 730 185 28 '#FFFFFF' Bold
Write-Label 'At left, the cap starts at $CA and the shaft at $DA.' 730 233 21 $dull
Write-Label 'At right, both start five tiles earlier at $C5 and $D5.' 730 268 21 $dull
Write-Label 'All ten pieces then match the active column.' 730 303 21 $dull
Write-Label 'UKISHIMA · A different layout' 730 373 27 '#FFFFFF' Bold
Write-Label 'OLD  /  48 PX' 732 431 18 $gold Bold Consolas
Write-Label 'CURRENT  /  64 PX' 1032 431 18 $mint Bold Consolas
Show-Frame 1 858 481 4 -Real
Show-Frame 12 1169 481 4 -Real
Write-Label 'The active platform repeats two central columns.' 730 633 20 $dull
Set-Panel 40 716 548 294
Write-Label 'SWICH   /   TEST WITH GHZ ART' 68 737 18 $gold Bold Consolas
Show-Frame 2 143 789 3 -Real
Show-Frame 24 297 789 3 -Real
Write-Label 'As stored' 95 945 19 $dull Bold
Write-Label '−9 test' 259 945 19 $mint Bold
Write-Label 'The shifted IDs' 376 797 20 $dull
Write-Label 'fit the terrain.' 376 828 20 $dull
Write-Label 'The intended' 376 881 20 $dull
Write-Label 'art is uncertain.' 376 912 20 $dull
Set-Panel 606 716 794 294
Write-Label 'FIRECG   /   SIX SURVIVING FRAMES' 637 737 18 $mint Bold Consolas
foreach($j in 0..5){
    $cx=671+128*$j
    Show-Frame (14+$j) $cx 797 3 -Real
    Write-Label ('0'+$j) ($cx-13) 907 18 $mint Bold Consolas
}
Write-Label 'All 44 tiles are accounted for. The cut range begins at $2C.' 634 951 21 $dull
Write-Label 'Palette   Green Hill line 2  /  Sonic line 0                           Data   enkeicg  /  firecg' 37 1022 17 $dull Regular Consolas
Save-Sheet 'ArtComparison.png'
# Native 8x8 X tiles with transparent gutters, suitable for an editor.
$sheet=[System.Drawing.Bitmap]::new(240,144)
$g=[System.Drawing.Graphics]::FromImage($sheet)
$g.Clear([System.Drawing.Color]::Transparent)
Show-Frame 0 32 0 1
Show-Frame 1 104 0 1
Show-Frame 2 160 0 1
Show-Frame 7 208 0 1
foreach($j in 0..3){Show-Frame (3+$j) (88+32*$j) 64 1}
Show-Frame 24 208 96 1
Save-Sheet 'NativeTiles.png'
$sheet=[System.Drawing.Bitmap]::new(1280,768)
$g=[System.Drawing.Graphics]::FromImage($sheet)
$g.TextRenderingHint=[System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.ColorTranslator]::FromHtml('#0B151F'))
Write-Label 'UNLABELED TILES    /    4× SCALE' 34 24 21 $mint Bold Consolas
Write-Label 'Column' 36 89 24 '#FFFFFF' Bold
Show-Frame 0 164 143 4
Write-Label 'Platform' 365 89 24 '#FFFFFF' Bold
Show-Frame 1 463 143 4
Write-Label 'Switch' 627 89 24 '#FFFFFF' Bold
Show-Frame 2 692 143 4
Write-Label 'Flash' 820 89 24 '#FFFFFF' Bold
Show-Frame 7 886 143 4
Write-Label 'Cut flames  /  assumed order' 364 375 24 $gold Bold
foreach($j in 0..3){Show-Frame (3+$j) (399+104*$j) 430 4}
Write-Label 'Cap only' 823 375 24 '#FFFFFF' Bold
Write-Label 'Shaft unit' 823 554 24 '#FFFFFF' Bold
$model.items[0].p=@($model.items[0].p[0],$model.items[0].p[5],$model.items[0].p[1],$model.items[0].p[6])
$pc=$model.items[0].p
$model.items[0].p=$pc[0..1]
Show-Frame 0 954 412 4
$model.items[0].p=$pc[2..3]
Show-Frame 0 954 593 4
Write-Label 'The shaft unit repeats four times.' 364 614 20 $dull
Write-Label 'Its first two rows overlap the cap.' 364 651 20 $dull
Save-Sheet 'ColorOnly.png'
$source.Dispose()
foreach($v in $fonts.Values){$v.Dispose()}
foreach($v in $brushes.Values){$v.Dispose()}
