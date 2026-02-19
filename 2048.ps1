$g = [int[][]]::new(4,4); $score = 0
$colors = @{2=15;4=7;8=14;16=12;32=13;64=11;128=10;256=14;512=12;1024=13;2048=10}

function Add-Tile {
    $empty = @()
    0..3 | % { 0..3 | % { if($g[$_][$_] -eq 0) { $empty += "$_,$_"} } }
    if($empty) {
        $y,$x = ($empty | Get-Random) -split ','
        $g[$y][$x] = (2,2,2,2,4)[(Get-Random 5)]
    }
}

function Draw {
    Clear-Host
    Write-Host "Score: $score`n" -ForegroundColor Cyan
    0..3 | % {
        $y = $_; $line = ""
        0..3 | % {
            $v = $g[$y][$_]
            $c = $colors[$v]
            if(!$c) { $c = 8 }
            $pad = " " * (4 - "$v".Length)
            $line += "[$pad$v] "
        }
        Write-Host $line -ForegroundColor $c
    }
    Write-Host "`nWASD/Arrows: Move, Esc: Quit" -ForegroundColor Gray
}

function Slide($arr) {
    $nz = $arr | Where-Object { $_ }
    $out = @(); $skip = $false
    for($i=0; $i -lt $nz.Count; $i++) {
        if($skip) { $skip = $false; continue }
        if($i -lt $nz.Count-1 -and $nz[$i] -eq $nz[$i+1]) {
            $out += $nz[$i]*2
            $script:score += $nz[$i]*2
            $skip = $true
        } else { $out += $nz[$i] }
    }
    return $out + @(0)*(4-$out.Count)
}

function Do-Move($dir) {
    $old = $g | ConvertTo-Json -Compress
    if($dir -eq 'Left' -or $dir -eq 'Right') {
        0..3 | % {
            $row = $g[$_]
            if($dir -eq 'Right') { $row = $row[3,2,1,0] }
            $g[$_] = Slide $row
            if($dir -eq 'Right') { $g[$_] = $g[$_][3,2,1,0] }
        }
    } else {
        0..3 | % {
            $x = $_
            $col = 0..3 | % { $g[$_][$x] }
            if($dir -eq 'Down') { $col = $col[3,2,1,0] }
            $new = Slide $col
            0..3 | % { $g[$_][$x] = $new[$_] }
            if($dir -eq 'Down') {
                $tmp = 0..3 | % { $g[$_][$x] }
                $tmp = $tmp[3,2,1,0]
                0..3 | % { $g[$_][$x] = $tmp[$_] }
            }
        }
    }
    return ($old -ne ($g | ConvertTo-Json -Compress))
}

2..1 | % { Add-Tile }
Draw

while($true) {
    $k = $host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    if($k.VirtualKeyCode -eq 27) { break }
    
    $dir = $null
    switch($k.VirtualKeyCode) {
        38 { $dir = 'Up' }
        40 { $dir = 'Down' }
        37 { $dir = 'Left' }
        39 { $dir = 'Right' }
    }
    $ch = $k.Character.ToString().ToLower()
    if($ch -eq 'w') { $dir = 'Up' }
    if($ch -eq 's') { $dir = 'Down' }
    if($ch -eq 'a') { $dir = 'Left' }
    if($ch -eq 'd') { $dir = 'Right' }
    
    if($dir -and (Do-Move $dir)) {
        Add-Tile
        Draw
        if(2048 -in ($g | ForEach-Object { $_ })) {
            Write-Host "`nYOU WIN!" -ForegroundColor Green
            break
        }
    }
}
