#Requires AutoHotkey v2.0
#SingleInstance Force

previewGui := ""
previewTimer := 0
previewStartTick := 0
gradStops := [{pos: 0.0, hex: "#FFFF00"}, {pos: 0.5, hex: "#FF007F"}, {pos: 1.0, hex: "#7F00FF"}]
selStopIdx := 1
draggingStop := false
barW := 300, barH := 22, arrowH := 12

myGui := Gui(, "Havre.io Gradient & Pendulum Generator (AHK v2)")
myGui.SetFont("s10", "Segoe UI")

myGui.Add("Text", "xm ym", "Object / Turret Name (leave blank to omit):")
edtName := myGui.Add("Edit", "xm y+5 w310", "")

chkPendulum := myGui.Add("Checkbox", "xm y+8", "Pendulum Wave Animation Mode (rainbow harmonic balls)")
chkPendulum.OnEvent("Click", ToggleControls)
myGui.Add("Text", "xm+18 y+6", "Balls:")
edtPendBalls := myGui.Add("Edit", "x+5 yp-3 w48 Number Disabled", "15")
udPendBalls := myGui.Add("UpDown", "Range2-64 Disabled", 15)
myGui.Add("Text", "x+10 yp+3", "Step Offset:")
edtPendStepOff := myGui.Add("Edit", "x+5 yp-3 w52 Disabled", "35")
myGui.Add("Text", "x+10 yp+3", "Ball Rad:")
edtPendRad := myGui.Add("Edit", "x+5 yp-3 w45 Disabled", "0.35")

myGui.Add("Text", "xm+18 y+8", "Base Speed:")
edtPendBaseSpd := myGui.Add("Edit", "x+6 yp-3 w52 Disabled", "0.005")
myGui.Add("Text", "x+8 yp+3", "Step:")
edtPendStepSpd := myGui.Add("Edit", "x+4 yp-3 w52 Disabled", "0.005")
btnPendSync := myGui.Add("Button", "x+6 yp-1 w52 h23 Disabled", "Sync")
btnPendSync.OnEvent("Click", SyncPendulumHarmonic)

myGui.Add("Text", "xm y+10", "Layers (1 - 255):")
edtLayers := myGui.Add("Edit", "xm y+4 w75 Number", "25")
udLayers := myGui.Add("UpDown", "Range1-255", 25)

myGui.Add("Text", "x+45 yp-19", "RadiusFactor (Start -> Max):")
edtStartRad := myGui.Add("Edit", "xp y+4 w65", "0.1")
myGui.Add("Text", "x+6 yp+3", "to")
edtMaxRad := myGui.Add("Edit", "x+6 yp-3 w65", "2.0")

myGui.Add("Text", "xm y+8", "Opacity Multiplier (1.0 = standard 1/layers):")
edtOpMult := myGui.Add("Edit", "xm y+4 w75", "1.0")

chkHole := myGui.Add("Checkbox", "xm y+10", "Inner Hole Size (hollow ring / portal frame)")
chkHole.OnEvent("Click", ToggleControls)
myGui.Add("Text", "xm+18 y+6", "Base Hole (0 - 0.99):")
edtHoleBase := myGui.Add("Edit", "x+6 yp-3 w55 Disabled", "0.8")
chkHoleDyn := myGui.Add("Checkbox", "x+12 yp+3 Disabled", "Dynamic (scales with size)")
chkHoleDyn.OnEvent("Click", ToggleControls)

myGui.Add("Text", "xm y+10", "Shape Mode:")
radCircle := myGui.Add("Radio", "x+10 yp Checked Group", "Circle")
radPoly := myGui.Add("Radio", "x+12 yp", "Polygon")
radStar := myGui.Add("Radio", "x+12 yp", "Star")
radCircle.OnEvent("Click", ToggleControls)
radPoly.OnEvent("Click", ToggleControls)
radStar.OnEvent("Click", ToggleControls)

myGui.Add("Text", "xm+18 y+8", "Sides/Pts:")
edtSides := myGui.Add("Edit", "x+5 yp-3 w48 Number Disabled", "6")
udSides := myGui.Add("UpDown", "Range3-64 Disabled", 6)
myGui.Add("Text", "x+8 yp+3", "Rot Mult:")
edtRotMult := myGui.Add("Edit", "x+5 yp-3 w50 Disabled", "0.25")
myGui.Add("Text", "x+8 yp+3", "Star Ratio:")
edtStarRatio := myGui.Add("Edit", "x+5 yp-3 w48 Disabled", "0.6")

chkSepTurrets := myGui.Add("Checkbox", "xm+18 y+8 Disabled", "Separate turret per layer (scaled spin speed)")
chkSepTurrets.OnEvent("Click", ToggleControls)
myGui.Add("Text", "xm+36 y+6", "Max Spin Speed (scaled by layer / total):")
edtSpinSpeed := myGui.Add("Edit", "x+8 yp-3 w65 Disabled", "0.1")

chkCustomColor := myGui.Add("Checkbox", "xm y+10 Checked", "Use Custom Color(s) (unchecked = team color)")
chkCustomColor.OnEvent("Click", ToggleControls)
radSolid := myGui.Add("Radio", "xm+18 y+6 Checked Group", "Solid Color")
radMulti := myGui.Add("Radio", "x+16 yp", "Multicolor Gradient (Inner -> Outer)")
radSolid.OnEvent("Click", ToggleControls)
radMulti.OnEvent("Click", ToggleControls)

chkCycle := myGui.Add("Checkbox", "xm+18 y+6 Hidden", "Cycle Colors (step through stops instead of blending)")
chkCycle.OnEvent("Click", ToggleControls)
edtColor := myGui.Add("Edit", "xm+18 y+6 w105", "#FFFFFF")
btnPick := myGui.Add("Button", "x+8 yp-1 w105", "Pick Color...")
btnPick.OnEvent("Click", OpenSolidPicker)

picGradBar := myGui.Add("Picture", "xm+14 y+6 w" barW " h" (barH + arrowH + 4) " +0xE Hidden")
txtBarHint := myGui.Add("Text", "xm+14 y+2 w225 Hidden", "Click: Add | Drag: Move | Dbl-Clk: Color | R-Clk: Del")
txtBarHint.SetFont("s8 c666666", "Segoe UI")
btnFixStops := myGui.Add("Button", "x+4 yp-3 w70 h22 Hidden", "Fix")
btnFixStops.OnEvent("Click", FixGradStops)

chkIsAbove := myGui.Add("Checkbox", "xm y+10 Checked", "Is Above (isAbove: true)")
chkCopy := myGui.Add("Checkbox", "xm y+5 Checked", "Copy JSON directly to Clipboard (skip file && popup)")

btnPreview := myGui.Add("Button", "xm y+12 w95", "Preview")
btnPreview.OnEvent("Click", ShowPreview)
btnGen := myGui.Add("Button", "x+8 yp w120 Default", "Generate JSON")
btnGen.OnEvent("Click", GenerateAura)
btnCancel := myGui.Add("Button", "x+8 yp w75", "Exit")
btnCancel.OnEvent("Click", (*) => ExitApp())

OnMessage(0x0201, OnBarLButtonDown), OnMessage(0x0203, OnBarLButtonDblClk)
OnMessage(0x0200, OnBarMouseMove), OnMessage(0x0202, OnBarLButtonUp), OnMessage(0x0204, OnBarRButtonDown)
DrawGradientBar()
myGui.Show()
ToggleControls(*) {
    pendOn := chkPendulum.Value
    for ctrl in [edtPendBalls, udPendBalls, edtPendStepOff, edtPendRad, edtPendBaseSpd, edtPendStepSpd, btnPendSync]
        ctrl.Enabled := pendOn

    for ctrl in [edtLayers, udLayers, edtStartRad, edtMaxRad, edtOpMult, chkHole, radCircle, radPoly, radStar, chkCustomColor]
        ctrl.Enabled := !pendOn

    holeOn := (!pendOn && chkHole.Value)
    edtHoleBase.Enabled := holeOn
    chkHoleDyn.Enabled := holeOn

    shapedOn := (!pendOn && (radPoly.Value || radStar.Value))
    edtSides.Enabled := shapedOn
    udSides.Enabled := shapedOn
    edtRotMult.Enabled := shapedOn
    edtStarRatio.Enabled := (!pendOn && radStar.Value)
    chkSepTurrets.Enabled := shapedOn
    edtSpinSpeed.Enabled := (shapedOn && chkSepTurrets.Value)

    custOn := (!pendOn && chkCustomColor.Value)
    radSolid.Enabled := custOn
    radMulti.Enabled := custOn
    isMulti := radMulti.Value

    edtColor.Visible := !isMulti
    btnPick.Visible := !isMulti
    edtColor.Enabled := custOn
    btnPick.Enabled := custOn

    for ctrl in [chkCycle, picGradBar, txtBarHint, btnFixStops] {
        ctrl.Visible := isMulti
        ctrl.Enabled := custOn
    }
    if (isMulti)
        DrawGradientBar()
    RefreshPreviewIfOpen()
}

GetBarLocalPos(lParam) {
    mx := lParam & 0xFFFF, my := (lParam >> 16) & 0xFFFF
    picGradBar.GetPos(&bx, &by, &bw, &bh)
    return {x: mx - bx, y: my - by, inside: (mx >= bx && mx <= bx + bw && my >= by && my <= by + bh)}
}

FindStopAtX(lx) {
    pad := 8, usableW := barW - pad * 2, bestIdx := 0, bestDist := 10
    for idx, st in gradStops {
        d := Abs(lx - (pad + st.pos * usableW))
        if (d <= bestDist)
            bestDist := d, bestIdx := idx
    }
    return bestIdx
}

SortGradStops() {
    global gradStops, selStopIdx
    selObj := gradStops[selStopIdx]
    loop gradStops.Length - 1 {
        i := A_Index
        loop gradStops.Length - i {
            j := A_Index
            if (gradStops[j].pos > gradStops[j + 1].pos)
                tmp := gradStops[j], gradStops[j] := gradStops[j + 1], gradStops[j + 1] := tmp
        }
    }
    for idx, st in gradStops {
        if (st == selObj)
            selStopIdx := idx
    }
}

FixGradStops(*) {
    global gradStops
    count := gradStops.Length
    if (count = 1)
        gradStops[1].pos := 0.0
    else if (count > 1) {
        loop count
            gradStops[A_Index].pos := Round((A_Index - 1) / (count - 1), 3)
    }
    DrawGradientBar(), RefreshPreviewIfOpen()
}

SyncPendulumHarmonic(*) {
    baseSpd := Float(StrReplace(edtPendBaseSpd.Value, ",", "."))
    edtPendStepSpd.Value := FormatNum(baseSpd)
    RefreshPreviewIfOpen()
}

OnBarLButtonDown(wParam, lParam, msg, hwnd) {
    global selStopIdx, draggingStop
    if (chkPendulum.Value || !radMulti.Value || !chkCustomColor.Value || hwnd != myGui.Hwnd)
        return
    pt := GetBarLocalPos(lParam)
    if (!pt.inside)
        return
    hit := FindStopAtX(pt.x)
    if (hit > 0) {
        selStopIdx := hit, draggingStop := true, DrawGradientBar()
    } else if (pt.y <= barH + 4) {
        pad := 8, newPos := Round(Min(1.0, Max(0.0, (pt.x - pad) / (barW - pad * 2))), 3)
        rgb := EvalGradientAt(newPos)
        gradStops.Push({pos: newPos, hex: Format("#{:02X}{:02X}{:02X}", rgb.r, rgb.g, rgb.b)})
        selStopIdx := gradStops.Length, SortGradStops(), draggingStop := true
        DrawGradientBar(), RefreshPreviewIfOpen()
    }
}

OnBarMouseMove(wParam, lParam, msg, hwnd) {
    global draggingStop, selStopIdx
    if (!draggingStop)
        return
    if (!GetKeyState("LButton", "P"))
        return (draggingStop := false)
    pt := GetBarLocalPos(lParam), pad := 8
    gradStops[selStopIdx].pos := Round(Min(1.0, Max(0.0, (pt.x - pad) / (barW - pad * 2))), 3)
    SortGradStops(), DrawGradientBar()
}

OnBarLButtonUp(wParam, lParam, msg, hwnd) {
    global draggingStop
    if (draggingStop)
        draggingStop := false, RefreshPreviewIfOpen()
}

OnBarLButtonDblClk(wParam, lParam, msg, hwnd) {
    global selStopIdx, draggingStop
    if (chkPendulum.Value || !radMulti.Value || !chkCustomColor.Value || hwnd != myGui.Hwnd)
        return
    pt := GetBarLocalPos(lParam)
    if (!pt.inside)
        return
    hit := FindStopAtX(pt.x)
    if (hit > 0) {
        draggingStop := false, selStopIdx := hit
        chosen := ShowColorDialog(gradStops[hit].hex)
        if (chosen != "")
            gradStops[hit].hex := chosen, DrawGradientBar(), RefreshPreviewIfOpen()
    }
}

OnBarRButtonDown(wParam, lParam, msg, hwnd) {
    global selStopIdx
    if (chkPendulum.Value || !radMulti.Value || !chkCustomColor.Value || hwnd != myGui.Hwnd || gradStops.Length <= 2)
        return
    pt := GetBarLocalPos(lParam)
    if (!pt.inside)
        return
    hit := FindStopAtX(pt.x)
    if (hit > 0)
        gradStops.RemoveAt(hit), selStopIdx := Max(1, Min(gradStops.Length, hit)), DrawGradientBar(), RefreshPreviewIfOpen()
}
DrawGradientBar() {
    totalH := barH + arrowH + 4, pad := 8, usableW := barW - pad * 2
    gdipToken := GdipStartup(), pBmp := 0, pG := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", barW, "Int", totalH, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &pBmp)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", pBmp, "Ptr*", &pG)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", pG, "Int", 4)

    bgCol := 0xFFF0F0F0, pBg := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", bgCol, "Ptr*", &pBg)
    DllCall("gdiplus\GdipFillRectangle", "Ptr", pG, "Ptr", pBg, "Float", 0, "Float", 0, "Float", barW, "Float", totalH)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", pBg)

    loop usableW {
        px := A_Index - 1, c := EvalGradientAt(px / Max(1, usableW - 1)), pLine := 0
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", (0xFF << 24) | (c.r << 16) | (c.g << 8) | c.b, "Ptr*", &pLine)
        DllCall("gdiplus\GdipFillRectangle", "Ptr", pG, "Ptr", pLine, "Float", pad + px, "Float", 1, "Float", 1.5, "Float", barH - 2)
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", pLine)
    }

    pBorder := 0
    DllCall("gdiplus\GdipCreatePen1", "UInt", 0xFF555555, "Float", 1.0, "Int", 2, "Ptr*", &pBorder)
    DllCall("gdiplus\GdipDrawRectangle", "Ptr", pG, "Ptr", pBorder, "Float", pad, "Float", 1, "Float", usableW, "Float", barH - 2)
    DllCall("gdiplus\GdipDeletePen", "Ptr", pBorder)

    for idx, st in gradStops {
        sx := pad + st.pos * usableW, c := ParseHex(st.hex), pts := Buffer(24, 0)
        NumPut("Float", sx, pts, 0), NumPut("Float", barH + 1, pts, 4)
        NumPut("Float", sx - 6, pts, 8), NumPut("Float", barH + arrowH + 1, pts, 12)
        NumPut("Float", sx + 6, pts, 16), NumPut("Float", barH + arrowH + 1, pts, 20)
        pFill := 0, pOutline := 0
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", (0xFF << 24) | (c.r << 16) | (c.g << 8) | c.b, "Ptr*", &pFill)
        DllCall("gdiplus\GdipCreatePen1", "UInt", (idx = selStopIdx ? 0xFFFF8800 : 0xFF222222), "Float", (idx = selStopIdx ? 2.0 : 1.2), "Int", 2, "Ptr*", &pOutline)
        DllCall("gdiplus\GdipFillPolygon", "Ptr", pG, "Ptr", pFill, "Ptr", pts, "Int", 3, "Int", 0)
        DllCall("gdiplus\GdipDrawPolygon", "Ptr", pG, "Ptr", pOutline, "Ptr", pts, "Int", 3)
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", pFill), DllCall("gdiplus\GdipDeletePen", "Ptr", pOutline)
    }

    hBmp := 0
    DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", pBmp, "Ptr*", &hBmp, "UInt", bgCol)
    oldBmp := SendMessage(0x0172, 0, hBmp, picGradBar.Hwnd)
    if (oldBmp)
        DllCall("DeleteObject", "Ptr", oldBmp)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", pG), DllCall("gdiplus\GdipDisposeImage", "Ptr", pBmp), GdipShutdown(gdipToken)
}

EvalGradientAt(t) {
    if (gradStops.Length = 0)
        return {r: 255, g: 255, b: 255}
    if (gradStops.Length = 1 || t <= gradStops[1].pos)
        return ParseHex(gradStops[1].hex)
    if (t >= gradStops[gradStops.Length].pos)
        return ParseHex(gradStops[gradStops.Length].hex)
    loop gradStops.Length - 1 {
        i := A_Index, s1 := gradStops[i], s2 := gradStops[i + 1]
        if (t >= s1.pos && t <= s2.pos) {
            span := s2.pos - s1.pos, localT := (span <= 0.0001) ? 0.0 : ((t - s1.pos) / span)
            c1 := ParseHex(s1.hex), c2 := ParseHex(s2.hex)
            return {r: Round(c1.r + (c2.r - c1.r) * localT), g: Round(c1.g + (c2.g - c1.g) * localT), b: Round(c1.b + (c2.b - c1.b) * localT)}
        }
    }
    return ParseHex(gradStops[gradStops.Length].hex)
}

GetRainbowRGB(curr, total) {
    h := Mod((curr - 1) / Max(1, total) * 360.0, 360.0)
    x := 1.0 - Abs(Mod(h / 60.0, 2.0) - 1.0)
    if (h < 60)
        r := 1.0, g := x, b := 0.0
    else if (h < 120)
        r := x, g := 1.0, b := 0.0
    else if (h < 180)
        r := 0.0, g := 1.0, b := x
    else if (h < 240)
        r := 0.0, g := x, b := 1.0
    else if (h < 300)
        r := x, g := 0.0, b := 1.0
    else
        r := 1.0, g := 0.0, b := x
    return {r: Round(r * 255), g: Round(g * 255), b: Round(b * 255)}
}

GetLayerRGB(curr, totalLayers) {
    if (!chkCustomColor.Value)
        return {r: 0, g: 178, b: 225}
    if (!radMulti.Value)
        return ParseHex(edtColor.Value)
    if (chkCycle.Value)
        return ParseHex(gradStops[Mod(curr - 1, gradStops.Length) + 1].hex)
    return EvalGradientAt((totalLayers <= 1) ? 0.0 : ((curr - 1) / (totalLayers - 1)))
}

OpenSolidPicker(*) {
    chosen := ShowColorDialog(edtColor.Value)
    if (chosen != "")
        edtColor.Value := chosen, chkCustomColor.Value := 1, RefreshPreviewIfOpen()
}

GetLayerHole(curr, totalLayers) {
    if (!chkHole.Value)
        return 0.0
    baseH := Min(0.99, Max(0.0, Float(StrReplace(edtHoleBase.Value, ",", "."))))
    if (!chkHoleDyn.Value)
        return Round(baseH, 3)
    startRad := Round(Max(0.0, Float(StrReplace(edtStartRad.Value, ",", "."))), 3)
    maxRad := Round(Max(startRad + 0.01, Float(StrReplace(edtMaxRad.Value, ",", "."))), 3)
    currRad := startRad + (curr / totalLayers) * (maxRad - startRad)
    return Round(baseH * (currRad / maxRad), 3)
}

GetLayerOpacity(totalLayers) {
    opMult := Max(0.0, Float(StrReplace(edtOpMult.Value, ",", ".")))
    return Min(1.0, Max(0.0, Round((1.0 / totalLayers) * opMult, 4)))
}
RefreshPreviewIfOpen() {
    global previewGui
    if IsObject(previewGui) && WinExist("ahk_id " previewGui.Hwnd)
        ShowPreview()
}

ShowPreview(*) {
    global previewGui, previewTimer, previewStartTick
    StopPreviewTimer()
    if IsObject(previewGui)
        try previewGui.Destroy()

    pendOn := chkPendulum.Value
    totalLayers := Max(1, Integer(edtLayers.Value))
    startRad := Round(Max(0.0, Float(StrReplace(edtStartRad.Value, ",", "."))), 3)
    maxRad := Round(Max(startRad + 0.01, Float(StrReplace(edtMaxRad.Value, ",", "."))), 3)
    shapeMode := radStar.Value ? 2 : (radPoly.Value ? 0 : 1), sides := Max(3, Integer(edtSides.Value))
    useSepTurrets := (shapeMode != 1 && chkSepTurrets.Value)

    winSize := 420
    title := pendOn ? ("Preview (Pendulum Wave | " Max(2, Integer(edtPendBalls.Value)) " Rainbow Balls)") : ("Preview (" totalLayers "x " (shapeMode = 2 ? sides "-pt Star" : (shapeMode = 0 ? sides "-gon" : "Circle")) " | " FormatNum(startRad) "x -> " FormatNum(maxRad) "x)")
    previewGui := Gui("+Owner" myGui.Hwnd, title)
    previewGui.OnEvent("Close", (*) => StopPreviewTimer())
    previewGui.Show("w" winSize " h" winSize)
    OnMessage(0x0014, BlockEraseBkgnd)
    previewStartTick := A_TickCount
    RenderPreviewFrame(winSize)
    if (pendOn || useSepTurrets) {
        previewTimer := () => RenderPreviewFrame(winSize)
        SetTimer(previewTimer, 33)
    }
}

BlockEraseBkgnd(wParam, lParam, msg, hwnd) => (IsObject(previewGui) && hwnd = previewGui.Hwnd) ? 1 : ""
StopPreviewTimer() {
    global previewTimer
    if (previewTimer != 0)
        SetTimer(previewTimer, 0), previewTimer := 0
}

RenderPreviewFrame(winSize) {
    global previewGui, previewStartTick
    if !IsObject(previewGui) || !WinExist("ahk_id " previewGui.Hwnd)
        return StopPreviewTimer()

    elapsedSec := (A_TickCount - previewStartTick) / 1000.0
    gdipToken := GdipStartup(), pBitmap := 0, pGraphics := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", winSize, "Int", winSize, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &pBitmap)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", pBitmap, "Ptr*", &pGraphics)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", pGraphics, "Int", 4)

    cx := winSize / 2, cy := winSize / 2, degToRad := 3.141592653589793 / 180.0

    if (chkPendulum.Value) {
        pBgBrush := 0
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", 0xFF141418, "Ptr*", &pBgBrush)
        DllCall("gdiplus\GdipFillRectangle", "Ptr", pGraphics, "Ptr", pBgBrush, "Float", 0, "Float", 0, "Float", winSize, "Float", winSize)
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", pBgBrush)

        balls := Max(2, Integer(edtPendBalls.Value))
        stepOff := Float(StrReplace(edtPendStepOff.Value, ",", "."))
        ballRad := Max(0.05, Float(StrReplace(edtPendRad.Value, ",", ".")))
        baseSpd := Float(StrReplace(edtPendBaseSpd.Value, ",", "."))
        stepSpd := Float(StrReplace(edtPendStepSpd.Value, ",", "."))
        effStepOff := stepOff * ballRad
        maxOff := Max(1.0, balls * effStepOff), scale := (winSize * 0.43) / maxOff
        rPx := Max(3.0, ballRad * 44.9 * scale)

        loop balls {
            curr := A_Index, rgb := GetRainbowRGB(curr, balls)
            spd := baseSpd + (curr - 1) * stepSpd
            theta := (spd * 1800.0 * elapsedSec) * degToRad
            dist := (curr * effStepOff) * scale
            bx := cx + dist * Cos(theta), by := cy + dist * Sin(theta)

            pBrush := 0, pPen := 0
            DllCall("gdiplus\GdipCreateSolidFill", "UInt", (0xFF << 24) | (rgb.r << 16) | (rgb.g << 8) | rgb.b, "Ptr*", &pBrush)
            DllCall("gdiplus\GdipCreatePen1", "UInt", 0xFF222222, "Float", 1.5, "Int", 2, "Ptr*", &pPen)
            DllCall("gdiplus\GdipFillEllipse", "Ptr", pGraphics, "Ptr", pBrush, "Float", bx - rPx, "Float", by - rPx, "Float", rPx * 2, "Float", rPx * 2)
            DllCall("gdiplus\GdipDrawEllipse", "Ptr", pGraphics, "Ptr", pPen, "Float", bx - rPx, "Float", by - rPx, "Float", rPx * 2, "Float", rPx * 2)
            DllCall("gdiplus\GdipDeleteBrush", "Ptr", pBrush), DllCall("gdiplus\GdipDeletePen", "Ptr", pPen)
        }
    } else {
        totalLayers := Max(1, Integer(edtLayers.Value))
        startRad := Round(Max(0.0, Float(StrReplace(edtStartRad.Value, ",", "."))), 3)
        maxRad := Round(Max(startRad + 0.01, Float(StrReplace(edtMaxRad.Value, ",", "."))), 3)
        layerOpacity := GetLayerOpacity(totalLayers), shapeMode := radStar.Value ? 2 : (radPoly.Value ? 0 : 1)
        sides := Max(3, Integer(edtSides.Value)), rotMult := Round(Float(StrReplace(edtRotMult.Value, ",", ".")), 3)
        starRatio := Min(1.0, Max(0.0, Float(StrReplace(edtStarRatio.Value, ",", "."))))
        useSepTurrets := (shapeMode != 1 && chkSepTurrets.Value), maxSpin := Float(StrReplace(edtSpinSpeed.Value, ",", "."))

        lumSum := 0.0
        loop totalLayers {
            c := GetLayerRGB(A_Index, totalLayers)
            lumSum += (0.299 * c.r) + (0.587 * c.g) + (0.114 * c.b)
        }
        pBgBrush := 0
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", ((lumSum / totalLayers) < 45) ? 0xFFFFFFFF : 0xFF000000, "Ptr*", &pBgBrush)
        DllCall("gdiplus\GdipFillRectangle", "Ptr", pGraphics, "Ptr", pBgBrush, "Float", 0, "Float", 0, "Float", winSize, "Float", winSize)
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", pBgBrush)

        baseRad := (winSize * 0.44) / maxRad, alphaByte := Max(1, Min(255, Round(layerOpacity * 255)))
        loop totalLayers {
            curr := A_Index, rgb := GetLayerRGB(curr, totalLayers), holeRatio := GetLayerHole(curr, totalLayers)
            pAuraBrush := 0, pPath := 0
            DllCall("gdiplus\GdipCreateSolidFill", "UInt", (alphaByte << 24) | (rgb.r << 16) | (rgb.g << 8) | rgb.b, "Ptr*", &pAuraBrush)
            DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &pPath)
            rPx := baseRad * (startRad + (curr / totalLayers) * (maxRad - startRad)), rHole := rPx * holeRatio
            if (shapeMode = 1) {
                DllCall("gdiplus\GdipAddPathEllipse", "Ptr", pPath, "Float", cx - rPx, "Float", cy - rPx, "Float", rPx * 2, "Float", rPx * 2)
                if (rHole > 0.1)
                    DllCall("gdiplus\GdipAddPathEllipse", "Ptr", pPath, "Float", cx - rHole, "Float", cy - rHole, "Float", rHole * 2, "Float", rHole * 2)
            } else {
                angleDeg := 360.0 * ((curr - 1) / totalLayers) * rotMult + (useSepTurrets ? ((maxSpin * (curr / totalLayers)) * 1800.0 * elapsedSec) : 0)
                sRatio := (shapeMode = 2) ? starRatio : 0.0
                AddShapeToPath(pPath, cx, cy, rPx, sides, angleDeg, sRatio, degToRad)
                if (rHole > 0.1)
                    AddShapeToPath(pPath, cx, cy, rHole, sides, angleDeg, sRatio, degToRad)
            }
            DllCall("gdiplus\GdipFillPath", "Ptr", pGraphics, "Ptr", pAuraBrush, "Ptr", pPath)
            DllCall("gdiplus\GdipDeletePath", "Ptr", pPath), DllCall("gdiplus\GdipDeleteBrush", "Ptr", pAuraBrush)
        }
    }

    hdcWin := DllCall("GetDC", "Ptr", previewGui.Hwnd, "Ptr"), pScreenGraphics := 0
    DllCall("gdiplus\GdipCreateFromHDC", "Ptr", hdcWin, "Ptr*", &pScreenGraphics)
    DllCall("gdiplus\GdipDrawImageI", "Ptr", pScreenGraphics, "Ptr", pBitmap, "Int", 0, "Int", 0)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", pScreenGraphics), DllCall("ReleaseDC", "Ptr", previewGui.Hwnd, "Ptr", hdcWin)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", pGraphics), DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap), GdipShutdown(gdipToken)
}

AddShapeToPath(pPath, cx, cy, rPx, sides, angleDeg, starRatio, degToRad) {
    if (starRatio <= 0.001) {
        pts := Buffer(sides * 8, 0)
        loop sides {
            vIdx := A_Index - 1, theta := (angleDeg + (vIdx * (360.0 / sides))) * degToRad
            NumPut("Float", cx + rPx * Cos(theta), pts, vIdx * 8), NumPut("Float", cy + rPx * Sin(theta), pts, vIdx * 8 + 4)
        }
        DllCall("gdiplus\GdipAddPathPolygon", "Ptr", pPath, "Ptr", pts, "Int", sides)
    } else {
        innerMult := Max(0.0, 1.0 - starRatio), totPts := sides * 2, pts := Buffer(totPts * 8, 0), stepDeg := 360.0 / totPts
        loop totPts {
            vIdx := A_Index - 1, rad := (Mod(vIdx, 2) = 0) ? rPx : (rPx * innerMult)
            theta := (angleDeg + vIdx * stepDeg) * degToRad
            NumPut("Float", cx + rad * Cos(theta), pts, vIdx * 8), NumPut("Float", cy + rad * Sin(theta), pts, vIdx * 8 + 4)
        }
        DllCall("gdiplus\GdipAddPathPolygon", "Ptr", pPath, "Ptr", pts, "Int", totPts)
    }
}

GenerateAura(*) {
    rawName := Trim(edtName.Value), qt := Chr(34), bs := Chr(92), itemsJson := ""
    aboveField := chkIsAbove.Value ? (qt "isAbove" qt ":true,") : ""

    if (chkPendulum.Value) {
        balls := Max(2, Integer(edtPendBalls.Value))
        stepOff := Round(Float(StrReplace(edtPendStepOff.Value, ",", ".")), 3)
        ballRad := Round(Max(0.05, Float(StrReplace(edtPendRad.Value, ",", "."))), 3)
        baseSpd := Float(StrReplace(edtPendBaseSpd.Value, ",", "."))
        stepSpd := Float(StrReplace(edtPendStepSpd.Value, ",", "."))

        loop balls {
            curr := A_Index, rgb := GetRainbowRGB(curr, balls)
            offX := Round(curr * stepOff * ballRad, 3), spd := Round(baseSpd + (curr - 1) * stepSpd, 5)
            radField := (ballRad != 1.0) ? ("," qt "radiusFactor" qt ":" FormatNum(ballRad)) : ""
            layerObj := "{" qt "type" qt ":1" radField "," qt "xOffset" qt ":" FormatNum(offX) "," qt "color" qt ":3," qt "customColor" qt ":[" rgb.r "," rgb.g "," rgb.b "]}"
            spinField := (spd != 0) ? ("," qt "autoSpinSpeed" qt ":" FormatNum(spd)) : ""
            tObj := "{" aboveField qt "advancedObjectDef" qt ":{" qt "renderingLayers" qt ":[" layerObj "]},"
                . qt "isControllable" qt ":false," qt "angle" qt ":0," qt "autoSpinWhenUnused" qt ":true" spinField ","
                . qt "isLayer" qt ":true," qt "aiSettingsPreset" qt ":1}"
            itemsJson .= (curr > 1 ? "," : "") tObj
        }
        emptyArr := Chr(91) Chr(93)
        advDef := qt "renderingLayers" qt ":" emptyArr "," qt "autoTurrets" qt ":[" itemsJson "]"
    } else {
        totalLayers := Max(1, Integer(edtLayers.Value))
        startRad := Round(Float(StrReplace(edtStartRad.Value, ",", ".")), 3), maxRad := Round(Float(StrReplace(edtMaxRad.Value, ",", ".")), 3)
        layerOpacity := GetLayerOpacity(totalLayers), shapeMode := radStar.Value ? 2 : (radPoly.Value ? 0 : 1)
        sides := Max(3, Integer(edtSides.Value)), rotMult := Round(Float(StrReplace(edtRotMult.Value, ",", ".")), 3)
        starRatio := Round(Min(1.0, Max(0.0, Float(StrReplace(edtStarRatio.Value, ",", ".")))), 3)
        useSepTurrets := (shapeMode != 1 && chkSepTurrets.Value), maxSpin := Float(StrReplace(edtSpinSpeed.Value, ",", "."))

        loop totalLayers {
            curr := A_Index, rad := Round(startRad + (curr / totalLayers) * (maxRad - startRad), 3)
            rgb := GetLayerRGB(curr, totalLayers), holeVal := GetLayerHole(curr, totalLayers)
            holeField := (holeVal > 0) ? ("," qt "innerHoleSize" qt ":" FormatNum(holeVal)) : ""

            if (shapeMode = 1) {
                lObj := "{" qt "type" qt ":1" (chkCustomColor.Value ? "," qt "color" qt ":3," qt "customColor" qt ":[" rgb.r "," rgb.g "," rgb.b "]" : "")
                    . "," qt "radiusFactor" qt ":" FormatNum(rad) holeField "," qt "enableOutline" qt ":false" (layerOpacity < 1.0 ? "," qt "opacity" qt ":" FormatNum(layerOpacity) : "") "}"
            } else {
                angleDeg := Round(360.0 * ((curr - 1) / totalLayers) * rotMult, 3)
                starField := (shapeMode = 2) ? ("," qt "starRatio" qt ":" FormatNum(starRatio)) : ""
                shapeLayer := "{" qt "type" qt ":" shapeMode "," qt "radiusFactor" qt ":" FormatNum(rad) "," qt "vertices" qt ":" sides starField holeField
                    . (chkCustomColor.Value ? "," qt "color" qt ":3," qt "customColor" qt ":[" rgb.r "," rgb.g "," rgb.b "]" : "")
                    . "," qt "enableOutline" qt ":false" (layerOpacity < 1.0 ? "," qt "opacity" qt ":" FormatNum(layerOpacity) : "")
                    . (!useSepTurrets && angleDeg != 0 ? "," qt "angle" qt ":" FormatNum(angleDeg) : "") "}"
                if (!useSepTurrets) {
                    lObj := shapeLayer
                } else {
                    spinSpd := Round(maxSpin * (curr / totalLayers), 4)
                    lObj := "{" aboveField qt "advancedObjectDef" qt ":{" qt "renderingLayers" qt ":[" shapeLayer "]},"
                        . qt "isControllable" qt ":false," qt "angle" qt ":" FormatNum(angleDeg) "," qt "autoSpinWhenUnused" qt ":true"
                        . (spinSpd != 0 ? "," qt "autoSpinSpeed" qt ":" FormatNum(spinSpd) : "") "," qt "isLayer" qt ":true," qt "aiSettingsPreset" qt ":1}"
                }
            }
            itemsJson .= (curr > 1 ? "," : "") lObj
        }
        emptyArr := Chr(91) Chr(93)
        advDef := (!useSepTurrets) ? (qt "renderingLayers" qt ":[" itemsJson "]") : (qt "renderingLayers" qt ":" emptyArr "," qt "autoTurrets" qt ":[" itemsJson "]")
    }

    nameField := (rawName != "") ? (qt "name" qt ":" qt StrReplace(StrReplace(rawName, bs, bs bs), qt, bs qt) qt ",") : ""
    finalJson := "{" aboveField qt "angle" qt ":0," qt "isControllable" qt ":false," qt "autoSpinWhenUnused" qt ":true,"
        . qt "advancedObjectDef" qt ":{" advDef "}," qt "aiSettingsPreset" qt ":1," nameField qt "isLayer" qt ":true," qt "autoSpinSpeed" qt ":0}"

    if (chkCopy.Value) {
        A_Clipboard := finalJson, ToolTip("Copied to Clipboard!"), SetTimer(() => ToolTip(), -1200)
    } else {
        outPath := A_ScriptDir "\" ((rawName != "") ? rawName : "AuraTurret") ".json"
        if FileExist(outPath)
            FileDelete(outPath)
        FileAppend(finalJson, outPath, "UTF-8-RAW")
        MsgBox("Generated!" Chr(10) "Saved to: " outPath, "Done", "Iconi")
    }
}

ShowColorDialog(initHex) {
    rgb := ParseHex(initHex), resultHex := ""
    cpGui := Gui("+Owner" myGui.Hwnd " +ToolWindow", "Color Picker")
    cpGui.SetFont("s10", "Segoe UI")
    cpGui.Add("Text", "xm ym", "Hex Code (#RRGGBB):")
    edtHex := cpGui.Add("Edit", "x+8 yp-3 w95", Format("#{:02X}{:02X}{:02X}", rgb.r, rgb.g, rgb.b))
    swatch := cpGui.Add("Text", "x+10 yp w55 h24 +Border Background" SubStr(edtHex.Value, 2), "")

    cpGui.Add("Text", "xm y+12 cCC0000", "R:")
    sldR := cpGui.Add("Slider", "x+6 yp-2 w155 Range0-255 ToolTip", rgb.r)
    txtR := cpGui.Add("Text", "x+6 yp+2 w32", rgb.r)
    cpGui.Add("Text", "xm y+8 c008800", "G:")
    sldG := cpGui.Add("Slider", "x+6 yp-2 w155 Range0-255 ToolTip", rgb.g)
    txtG := cpGui.Add("Text", "x+6 yp+2 w32", rgb.g)
    cpGui.Add("Text", "xm y+8 c0044CC", "B:")
    sldB := cpGui.Add("Slider", "x+6 yp-2 w155 Range0-255 ToolTip", rgb.b)
    txtB := cpGui.Add("Text", "x+6 yp+2 w32", rgb.b)

    presets := ["#FF0000", "#00FF00", "#0000FF", "#00FFFF", "#FF00FF", "#FFFF00", "#FFFFFF", "#000000"]
    for idx, pHex in presets {
        btnP := cpGui.Add("Text", (idx = 1 ? "xm y+10" : "x+4 yp") " w25 h20 +Border Background" SubStr(pHex, 2), "")
        btnP.OnEvent("Click", MakePresetHandler(pHex))
    }

    btnOk := cpGui.Add("Button", "xm y+14 w110 Default", "OK")
    btnCancel := cpGui.Add("Button", "x+10 yp w110", "Cancel")

    updating := false
    SyncFromSliders(*) {
        if (updating)
            return
        updating := true, r := sldR.Value, g := sldG.Value, b := sldB.Value
        txtR.Value := r, txtG.Value := g, txtB.Value := b
        hexStr := Format("#{:02X}{:02X}{:02X}", r, g, b)
        edtHex.Value := hexStr, swatch.Opt("+Background" SubStr(hexStr, 2)), swatch.Redraw(), updating := false
    }
    SyncFromHex(*) {
        if (updating)
            return
        clean := LTrim(Trim(edtHex.Value), "#")
        if (StrLen(clean) != 6 || !RegExMatch(clean, "^[0-9A-Fa-f]{6}$"))
            return
        updating := true, c := ParseHex(clean)
        sldR.Value := c.r, sldG.Value := c.g, sldB.Value := c.b
        txtR.Value := c.r, txtG.Value := c.g, txtB.Value := c.b
        swatch.Opt("+Background" clean), swatch.Redraw(), updating := false
    }
    MakePresetHandler(hexCode) => (*) => (edtHex.Value := hexCode, SyncFromHex())

    sldR.OnEvent("Change", SyncFromSliders), sldG.OnEvent("Change", SyncFromSliders), sldB.OnEvent("Change", SyncFromSliders), edtHex.OnEvent("Change", SyncFromHex)
    btnOk.OnEvent("Click", (*) => (resultHex := Format("#{:02X}{:02X}{:02X}", sldR.Value, sldG.Value, sldB.Value), cpGui.Destroy()))
    btnCancel.OnEvent("Click", (*) => cpGui.Destroy()), cpGui.OnEvent("Close", (*) => cpGui.Destroy())

    myGui.Opt("+Disabled"), cpGui.Show(), WinWaitClose("ahk_id " cpGui.Hwnd), myGui.Opt("-Disabled"), WinActivate("ahk_id " myGui.Hwnd)
    return resultHex
}

ParseHex(hexStr) => (StrLen(clean := LTrim(Trim(hexStr), "#")) != 6) ? {r: 255, g: 255, b: 255} : {r: Integer("0x" SubStr(clean, 1, 2)), g: Integer("0x" SubStr(clean, 3, 2)), b: Integer("0x" SubStr(clean, 5, 2))}
FormatNum(val) => ((r := Round(val, 5)) = Integer(r)) ? String(Integer(r)) : RTrim(RTrim(Format("{:.5f}", r), "0"), ".")
GdipStartup() => (DllCall("LoadLibrary", "Str", "gdiplus"), si := Buffer(24, 0), NumPut("UInt", 1, si, 0), token := 0, DllCall("gdiplus\GdiplusStartup", "Ptr*", &token, "Ptr", si, "Ptr", 0), token)
GdipShutdown(token) => DllCall("gdiplus\GdiplusShutdown", "Ptr", token)
