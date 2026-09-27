param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

Add-Type -AssemblyName System.Drawing

$assets = @(
    @{ Name='spr_ui_panel_placeholder'; Frame='2a11a1a4-28b7-4dd4-bc5a-46abf1eb1001'; Layer='5a11a1a4-28b7-4dd4-bc5a-46abf1eb1001'; Width=64; Height=64; Kind='panel' },
    @{ Name='spr_ui_button_placeholder'; Frame='2a11a1a4-28b7-4dd4-bc5a-46abf1eb1002'; Layer='5a11a1a4-28b7-4dd4-bc5a-46abf1eb1002'; Width=64; Height=32; Kind='button' },
    @{ Name='spr_ui_slot_placeholder'; Frame='2a11a1a4-28b7-4dd4-bc5a-46abf1eb1003'; Layer='5a11a1a4-28b7-4dd4-bc5a-46abf1eb1003'; Width=48; Height=48; Kind='slot' },
    @{ Name='spr_ui_timer_placeholder'; Frame='2a11a1a4-28b7-4dd4-bc5a-46abf1eb1004'; Layer='5a11a1a4-28b7-4dd4-bc5a-46abf1eb1004'; Width=96; Height=40; Kind='timer' },
    @{ Name='spr_ui_stress_fill_placeholder'; Frame='2a11a1a4-28b7-4dd4-bc5a-46abf1eb1005'; Layer='5a11a1a4-28b7-4dd4-bc5a-46abf1eb1005'; Width=32; Height=12; Kind='fill' },
    @{ Name='spr_ui_face_placeholder'; Frame='2a11a1a4-28b7-4dd4-bc5a-46abf1eb1006'; Layer='5a11a1a4-28b7-4dd4-bc5a-46abf1eb1006'; Width=64; Height=64; Kind='face' },
    @{ Name='spr_ui_settings_placeholder'; Frame='2a11a1a4-28b7-4dd4-bc5a-46abf1eb1007'; Layer='5a11a1a4-28b7-4dd4-bc5a-46abf1eb1007'; Width=48; Height=48; Kind='settings' },
    @{ Name='spr_ui_portrait_placeholder'; Frame='2a11a1a4-28b7-4dd4-bc5a-46abf1eb1008'; Layer='5a11a1a4-28b7-4dd4-bc5a-46abf1eb1008'; Width=160; Height=160; Kind='portrait' }
)

function New-RoundedPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

foreach ($asset in $assets) {
    $spriteDir = Join-Path $ProjectRoot ('sprites\' + $asset.Name)
    $layerDir = Join-Path $spriteDir ('layers\' + $asset.Frame)
    [System.IO.Directory]::CreateDirectory($layerDir) | Out-Null

    $bitmap = [System.Drawing.Bitmap]::new($asset.Width, $asset.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.Clear([System.Drawing.Color]::Transparent)

    $ink = [System.Drawing.Color]::FromArgb(255, 226, 218, 192)
    $teal = [System.Drawing.Color]::FromArgb(255, 77, 132, 145)
    $panel = [System.Drawing.Color]::FromArgb(246, 25, 36, 43)
    $button = [System.Drawing.Color]::FromArgb(255, 47, 67, 76)
    $muted = [System.Drawing.Color]::FromArgb(255, 35, 50, 57)

    switch ($asset.Kind) {
        'panel' {
            $path = New-RoundedPath 1 1 ($asset.Width - 2) ($asset.Height - 2) 8
            $graphics.FillPath([System.Drawing.SolidBrush]::new($panel), $path)
            $graphics.DrawPath([System.Drawing.Pen]::new($teal, 2), $path)
            $path.Dispose()
        }
        'button' {
            $path = New-RoundedPath 1 1 ($asset.Width - 2) ($asset.Height - 2) 7
            $graphics.FillPath([System.Drawing.SolidBrush]::new($button), $path)
            $graphics.DrawPath([System.Drawing.Pen]::new($teal, 2), $path)
            $graphics.DrawLine([System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(120,255,255,255),1), 8, 5, $asset.Width-8, 5)
            $path.Dispose()
        }
        'slot' {
            $path = New-RoundedPath 1 1 46 46 7
            $graphics.FillPath([System.Drawing.SolidBrush]::new($muted), $path)
            $graphics.DrawPath([System.Drawing.Pen]::new($teal, 2), $path)
            $graphics.DrawRectangle([System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(90,226,218,192),1), 8, 8, 31, 31)
            $path.Dispose()
        }
        'timer' {
            $path = New-RoundedPath 1 1 94 38 9
            $graphics.FillPath([System.Drawing.SolidBrush]::new($panel), $path)
            $graphics.DrawPath([System.Drawing.Pen]::new($ink, 2), $path)
            $graphics.DrawLine([System.Drawing.Pen]::new($teal,2), 12, 33, 84, 33)
            $path.Dispose()
        }
        'fill' {
            $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new([System.Drawing.Rectangle]::new(0,0,32,12), [System.Drawing.Color]::FromArgb(255,217,154,73), [System.Drawing.Color]::FromArgb(255,194,72,68), 0)
            $graphics.FillRectangle($brush, 0, 0, 32, 12)
            $brush.Dispose()
        }
        'face' {
            $graphics.FillEllipse([System.Drawing.SolidBrush]::new($ink), 3, 3, 58, 58)
            $graphics.DrawEllipse([System.Drawing.Pen]::new($teal,3), 3, 3, 58, 58)
            $graphics.FillEllipse([System.Drawing.SolidBrush]::new($muted), 18, 23, 6, 8)
            $graphics.FillEllipse([System.Drawing.SolidBrush]::new($muted), 40, 23, 6, 8)
        }
        'settings' {
            $graphics.FillEllipse([System.Drawing.SolidBrush]::new($button), 2, 2, 44, 44)
            $graphics.DrawEllipse([System.Drawing.Pen]::new($teal,2), 2, 2, 44, 44)
            $graphics.DrawEllipse([System.Drawing.Pen]::new($ink,5), 13, 13, 22, 22)
            $graphics.FillEllipse([System.Drawing.SolidBrush]::new($muted), 19, 19, 10, 10)
            for ($i=0; $i -lt 8; $i++) {
                $angle = $i * [Math]::PI / 4
                $x1 = 24 + [Math]::Cos($angle) * 15
                $y1 = 24 + [Math]::Sin($angle) * 15
                $x2 = 24 + [Math]::Cos($angle) * 20
                $y2 = 24 + [Math]::Sin($angle) * 20
                $graphics.DrawLine([System.Drawing.Pen]::new($ink,4), $x1, $y1, $x2, $y2)
            }
        }
        'portrait' {
            $path = New-RoundedPath 1 1 158 158 12
            $graphics.FillPath([System.Drawing.SolidBrush]::new($muted), $path)
            $graphics.DrawPath([System.Drawing.Pen]::new($teal,3), $path)
            $graphics.FillEllipse([System.Drawing.SolidBrush]::new($ink), 55, 30, 50, 50)
            $graphics.FillEllipse([System.Drawing.SolidBrush]::new($teal), 34, 76, 92, 92)
            $graphics.DrawLine([System.Drawing.Pen]::new($ink,3), 20, 136, 140, 136)
            $path.Dispose()
        }
    }

    $rootPng = Join-Path $spriteDir ($asset.Frame + '.png')
    $layerPng = Join-Path $layerDir ($asset.Layer + '.png')
    $bitmap.Save($rootPng, [System.Drawing.Imaging.ImageFormat]::Png)
    $bitmap.Save($layerPng, [System.Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose()
    $bitmap.Dispose()
}

Write-Host ('Generated ' + $assets.Count + ' UI placeholder sprites.')
