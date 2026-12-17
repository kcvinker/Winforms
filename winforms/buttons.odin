
/*===========================================Button Docs=========================================================
    Button struct
        Constructor: new_button() -> ^Button
        Properties:
            All props from Control struct
        Functions:
			button_set_gradient_colors()

        Events:
			All events from Control struct
        
==============================================================================================================*/

package winforms

import "core:fmt"
import "base:runtime"
import "core:time"
import "core:mem"
import api "core:sys/windows"

BITMAPINFO :: api.BITMAPINFO
BITMAPINFOHEADER :: api.BITMAPINFOHEADER
RGBQUAD :: api.RGBQUAD

transparent : i32 : 1
_buttonCount : int



Button :: struct
{
	using control : Control,	
	_bstyle : ButtonStyle,
	_bkg : struct #raw_union {flat: ^FlatDraw, grad: ^GradDraw},
}

// create new Button type
new_button :: proc{new_button1, new_button2, new_button3, new_button4}

// Set gradient colors for this button.
button_set_gradient_colors :: proc(this : ^Button, clr1, clr2 : u32)
{
	if (this._drawFlag & 4) != 1 do this._drawFlag += 4
	destroy_color_resources(this)
	this._bstyle = .Gradient
	this._bkg.grad = newGradDraw(clr1, clr2, this.width, this.height)
    if this._isCreated do InvalidateRect(this.handle, nil, false)
}

//======================================================================Private Functions========================
@private FlatDraw :: struct // To manage flat color button drawing
{
	clr: Color,
	defBrush : HBRUSH,
	hotBrush : HBRUSH,
	defPen : HPEN,
	hotPen : HPEN,
	hoverIntensity: f32,
	tintOnHover: b32,
}


@private GradDraw :: struct  // To manage gradient drawing
{
	startClr: Color,
	endClr: Color,
	hoverStClr: Color,
	hoverEnClr: Color,
	hoverIntensity: f32,
	tintOnHover: b32,
	dirty: b32,
	defBmp: HBITMAP,
	hotBmp: HBITMAP,
	bPen: HPEN,
	_clipRgn: HRGN,
	_memDC : HDC,
}

@private newFlatDraw :: proc(c: u32, toh: b32, hi: f32, alloc:= context.allocator) -> ^FlatDraw
{
	this := new(FlatDraw, alloc)
	this.clr = new_color(c)
	hov_cref := color_change_shade_cref(this.clr, toh, hi)
	this.defBrush = get_solid_brush(this.clr)
	this.hotBrush = CreateSolidBrush(hov_cref)
	this.defPen = CreatePen(PS_SOLID, 1, color_change_shade_cref(this.clr, false, 0.6))
	this.hotPen = CreatePen(PS_SOLID, 1, color_change_shade_cref(this.clr, false, 0.3))
	return this
}

@private flatDrawDtor :: proc(this: ^FlatDraw, alloc:= context.allocator)
{
	if this == nil do return
	if this.defBrush != nil do delete_gdi_object(this.defBrush)
	if this.hotBrush != nil do delete_gdi_object(this.hotBrush)
	if this.defPen != nil do delete_gdi_object(this.defPen)
	if this.hotPen != nil do delete_gdi_object(this.hotPen)
	free(this, alloc)
	// ptf("flatdraw freed: %d", context.user_index)
	// print("flatdraw freed")
}

@private newGradDraw :: proc(c1, c2: u32, bwidth, bheight: i32, alloc:= context.allocator) -> ^GradDraw
{
	this := new(GradDraw, alloc)
	this.startClr = new_color(c1)
	this.endClr = new_color(c2)
	this.tintOnHover = true
	this.hoverIntensity = 0.2
	this.hoverStClr = color_change_shade_color(this.startClr, this.tintOnHover, this.hoverIntensity)
	this.hoverEnClr = color_change_shade_color(this.endClr, this.tintOnHover, this.hoverIntensity)
	this.defBmp = build_gradient_bitmap(this.startClr, this.endClr, bwidth, bheight)
	this.hotBmp  = build_gradient_bitmap(this.hoverStClr, this.hoverEnClr, bwidth, bheight)
	this.bPen = CreatePen(PS_SOLID, 1, color_change_shade_cref(this.startClr, false, 0.5))
	this.dirty = false
	return this
}

@private gradDrawDtor :: proc(this: ^GradDraw)
{
	if this == nil do return
	if this.bPen != nil do delete_gdi_object(this.bPen)
	if this.defBmp != nil do delete_gdi_object(this.defBmp)
	if this.hotBmp != nil do delete_gdi_object(this.hotBmp)
	if this._clipRgn != nil do delete_gdi_object(this._clipRgn)
	if this._memDC != nil do DeleteDC(this._memDC)
	free(this)
}


@private buttonCtor :: proc(p : ^Control, txt : string, x, y, w, h : i32) -> ^Button
{
	context = global_context
	this := new(Button, context.allocator)
	this.kind = .Button
	control_base_init(this, p, x, y, w, h, &_buttonCount, txt)
	this._createHandleProc = btn_create_handle
	this._drawFlag = 0
	return this
}

@private new_button1 :: proc(parent : ^Control) -> ^Button
{
	this := buttonCtor(parent, "", 10, 10, 120, 35)
	if this._ownerForm.createChilds do create_control(this)
	return this
}

@private new_button2 :: proc(parent : ^Control, txt : string) -> ^Button
{
	this := buttonCtor(parent, txt, 10, 10, 120, 35)
	if this._ownerForm.createChilds do create_control(this)
	return this
}

@private new_button3 :: proc(parent : ^Control, txt : string, x, y : i32) -> ^Button
{
	this := buttonCtor(parent, txt, x, y, 120, 35)
	if this._ownerForm.createChilds do create_control(this)
	return this
}

@private new_button4 :: proc(parent : ^Control, txt : string, x, y, w, h: i32) -> ^Button
{
	this := buttonCtor(parent, txt, x, y, w, h)
	if this._ownerForm.createChilds do create_control(this)
	return this
}

@private btn_create_handle :: proc(ctl: ^Control)
{
	this := cast(^Button)ctl
	if this._drawFlag > 0 do check_initial_color_change(this, context.allocator)	
	create_control(ctl, this.width, this.height)
	set_subclass(this, btn_wnd_proc)	
	ptf("btn created, name: %s", this.name)

}

@private check_initial_color_change :: proc(this : ^Button, alloc:= context.allocator)
{
	// There is a chance to user set back/fore color just before creating handle.
	// In that case, we need to check for color changes.
	// if btn.foreColor.value != btn.parent.foreColor.value do btn._drawFlag += 1
	if this.backColor != this.parent.backColor {
		// ptf("b00t: %s this.bkc %d, parent clr %d", this.name, this.backColor, this.parent.backColor)
		this._bstyle = .Flat
		if this._bkg.flat == nil do this._bkg.flat = newFlatDraw(this.backColor, true, 0.2, alloc)
	}
}

@private set_fore_color_internal :: proc(this : ^Button, ncd : ^NMCUSTOMDRAW) -> LRESULT
{
	SetTextColor(ncd.hdc, get_color_ref(this.foreColor))
	api.SetBkMode(ncd.hdc, api.BKMODE.TRANSPARENT)
	DrawText(ncd.hdc, this._wtext.ptr, -1, &ncd.rc, txtFlag)
	return CDRF_NOTIFYPOSTPAINT	
}

@private set_back_color_internal :: proc(this : ^Button, nmcd : ^NMCUSTOMDRAW) -> LRESULT
{
	switch nmcd.dwDrawStage
	{
		case CDDS_PREPAINT:
			// We need to change color when user clicks the button with  mouse.
			// But that is only working when we write code in pre-paint stage.
			// It won't work in other stages.
			// print("item pre paint")
			rc := nmcd.rc
			fd := this._bkg.flat
			// ptf("draw flg222 %d", this.drawFlag)
			hBrush := fd.defBrush
			hPen := fd.defPen
			// ptf("hBrush: %d", hBrush)

			if (nmcd.uItemState & MOUSE_CLICKED) == MOUSE_CLICKED {
				hPen = fd.hotPen

			} else if (nmcd.uItemState & MOUSE_OVER) == MOUSE_OVER 	{
				hBrush = fd.hotBrush
				hPen = fd.hotPen
			} 
			// ptf("draw flg222 %d", this.drawFlag)
			SelectObject(nmcd.hdc, toHGDI(hBrush))
			SelectObject(nmcd.hdc, toHGDI(hPen))
			RoundRect(nmcd.hdc, rc.left, rc.top, rc.right, rc.bottom, ROUND_FACTOR, ROUND_FACTOR)
			
			// draw_button_text(this, nmcd)
			return CDRF_DODEFAULT // CDRF_SKIPDEFAULT
			
	}
	return LRESULT(0)
}

@private paint_flat_button :: proc(hdc : HDC, rc : RECT, hbr: HBRUSH, pen: HPEN)
{
	SelectObject(hdc, toHGDI(hbr))
	SelectObject(hdc, toHGDI(pen))
	RoundRect(hdc, rc.left, rc.top, rc.right, rc.bottom, ROUND_FACTOR, ROUND_FACTOR)
	FillPath(hdc)
}

@private destroy_color_resources :: proc(this : ^Button)
{
	if this == nil do return
	if this._bstyle == .Gradient {
		gradDrawDtor(this._bkg.grad)
		this._bkg.grad = nil
	} else if this._bstyle == .Flat {
		flatDrawDtor(this._bkg.flat)
		this._bkg.flat = nil
	}
}

@private btn_forecolor_control :: proc(this : ^ Button, clr : u32)
{	// Public version of this function is in control.odin

	if (this._drawFlag & 1) != 1 do this._drawFlag += 1
	this.foreColor = clr
	if this._isCreated do InvalidateRect(this.handle, nil, false)
}

@private btn_backcolor_control :: proc(this : ^Button, clr : u32)
{  // This function is get called in controls.odin
	// if this._bkg.flat != nil {
	// 	flatDrawDtor(this._bkg.flat)
	// 	print("flatdraw dtor called once")
	// }
	destroy_color_resources(this)
	if (this._drawFlag & 2) != 2 do this._drawFlag += 2
	this.backColor = clr
	this._bkg.flat = newFlatDraw(this.backColor, true, 0.2)
	this._bstyle = .Flat
	if this._isCreated do InvalidateRect(this.handle, nil, false)
}

@private draw_gradient_bkg :: proc(this : ^Button, nmcd : ^NMCUSTOMDRAW) -> LRESULT
{
	switch nmcd.dwDrawStage
	{
		case CDDS_PREPAINT:
			grad := this._bkg.grad
			//draw_frame_gr(nmcd.hdc, nmcd.rc, this._gradient_color.color1, -1, 1)
			if (nmcd.uItemState & MOUSE_CLICKED) == MOUSE_CLICKED {
				paint_gradient_button(this, nmcd,  grad.defBmp)
			}
			else if (nmcd.uItemState & MOUSE_OVER) == MOUSE_OVER {	// color change when mouse is over the btn
				paint_gradient_button(this, nmcd, grad.hotBmp)
			} else {
				paint_gradient_button(this, nmcd,  grad.defBmp)
			}
	}
	return CDRF_DODEFAULT
}

@private paint_gradient_button :: proc(this: ^Button, nmcd: ^NMCUSTOMDRAW, hbm: HBITMAP)
{
	hdc := nmcd.hdc
	rct := nmcd.rc
	grad := this._bkg.grad
	border : i32 = 1
	RF : i32 = 6
	inset_rc := RECT{
        left   = rct.left + border,
        top    = rct.top + border,
        right  = rct.right - border,
        bottom = rct.bottom - border,
    }
	width  := inset_rc.right - inset_rc.left
    height := inset_rc.bottom - inset_rc.top
    // if width <= 0 || height <= 0 do return

	// if grad.dirty do update_button_bitmaps(this)
	if grad._clipRgn == nil {
		grad._clipRgn = CreateRoundRectRgn(inset_rc.left, inset_rc.top, 
											inset_rc.right + 1, inset_rc.bottom + 1,
											3, 3)
		// print("rgn created")
	}

    // defer delete_gdi_object(rgn)
	// 2. Set clip region so BitBlt only paints inside the round rect
    SelectClipRgn(hdc, grad._clipRgn)
    defer SelectClipRgn(hdc, nil) // reset clip when done

	if hbm != nil {
		if grad._memDC == nil do grad._memDC = CreateCompatibleDC(hdc)
		old := select_gdi_object(grad._memDC, hbm)
		BitBlt(hdc, inset_rc.left, inset_rc.top, width, height, grad._memDC, 0, 0, api.SRCCOPY)
		SelectObject(grad._memDC, old)	
		SelectClipRgn(hdc, nil)
		old_pen := select_gdi_object(hdc, grad.bPen)
        old_brush := select_gdi_object(hdc, GetStockObject(NULL_BRUSH))
        RoundRect(hdc, rct.left, rct.top, rct.right, rct.bottom, RF, RF)
        select_gdi_object(hdc, old_brush)
        select_gdi_object(hdc, old_pen)	
		// elapsed := time.since(start)
		// ptf("bkg draw time: %d", elapsed)
	} else {
		print("hbm is nil")
	}
}

@private build_gradient_bitmap :: proc(start, end: Color, width, height: i32) -> HBITMAP
{
	if width <= 0 || height <= 0 do return nil

    bmi: BITMAPINFO
    bmi.bmiHeader.biSize = size_of(BITMAPINFOHEADER)
    bmi.bmiHeader.biWidth = width
    bmi.bmiHeader.biHeight = -height // top-down DIB
    bmi.bmiHeader.biPlanes = 1
    bmi.bmiHeader.biBitCount = 32
    bmi.bmiHeader.biCompression = api.BI_RGB

	bits: [^]u32
    hbm := api.CreateDIBSection(nil, &bmi, api.DIB_RGB_COLORS, auto_cast &bits, nil, 0)
    if hbm == nil || bits == nil do return nil

    // Fill pixels: DIB is 0xAARRGGBB, but we set alpha = 0
    for y in 0..<height {
        t := f32(y) / f32(height - 1 if height > 1 else 1)
        r := lerp_u82(start.red, end.red, t)
        g := lerp_u82(start.green, end.green, t)
        b := lerp_u82(start.blue, end.blue, t)

		color := u32(r) << 16 | u32(g) << 8 | u32(b) // 0x00RRGGBB
        row := mem.slice_ptr(bits[y * width:], int(width))
        for x in 0..<width {
            row[x] = color
        }
    }
    return HBITMAP(hbm)
}

@private update_button_bitmaps :: proc(this: ^Button) 
{
	grad := this._bkg.grad
	width := this.width
	height := this.height

    if grad.dirty {
        if grad.defBmp != nil do delete_gdi_object(grad.defBmp)
        if grad.hotBmp != nil do delete_gdi_object(grad.hotBmp)

        grad.defBmp = build_gradient_bitmap(grad.startClr, grad.endClr, width, height)

        // Build hover bitmap
        if grad.tintOnHover {
            grad.hotBmp = build_gradient_bitmap(grad.hoverStClr, grad.hoverEnClr, width, height)
        } else {
            grad.hotBmp = build_gradient_bitmap(grad.hoverStClr, grad.hoverEnClr, width, height)
        }

        grad.dirty = false
    }
}

@private btn_wmnotify_handler :: proc(btn: ^Button, lpm: LPARAM) -> LRESULT
{
	ret : LRESULT = CDRF_DODEFAULT
	// print("draw flg ", btn._drawFlag)
	if btn._drawFlag > 0
	{
		nmcd := dir_cast(lpm, ^NMCUSTOMDRAW)
		switch btn._drawFlag
		{
			case 1: ret = set_fore_color_internal(btn, nmcd)
			case 2: ret = set_back_color_internal(btn, nmcd)
			case 3:
				set_back_color_internal(btn, nmcd)
				ret = set_fore_color_internal(btn, nmcd)
			case 4: ret = draw_gradient_bkg(btn, nmcd)
			case 5:
				draw_gradient_bkg(btn, nmcd)
				ret = set_fore_color_internal(btn, nmcd)
		}
	}
	return ret
}

@private btn_finalize :: proc(this: ^Button)
{
	if this._bstyle == .Gradient {
		print("grad draw dtor")
		gradDrawDtor(this._bkg.grad)
	} else if this._bstyle == .Flat {
		print("flat draw dtor...")
		flatDrawDtor(this._bkg.flat)
	} else {
		print("no draw dtor")
	}
	ptf("btn name: %s, bstyle: %s", this.name, this._bstyle)

	control_base_dtor(this)
	free(this, context.allocator)
}

//mc : int = 1
@private btn_wnd_proc :: proc "stdcall" (hw : HWND, msg : u32, wp : WPARAM, lp : LPARAM,
									sc_id : UINT_PTR, ref_data : DWORD_PTR) -> LRESULT
{
	context = global_context
	this := control_cast(Button, ref_data)
	res := ctrl_common_msg_handler(this, hw, msg, wp, lp) 
    #partial switch res {
        case .Call_Def_Proc: return DefSubclassProc(hw, msg, wp, lp)
        case .Immediate_Return: return 1
    }
	switch msg {
		case WM_PAINT :			
            if this.onPaint != nil {
                ps : PAINTSTRUCT
                hdc := BeginPaint(hw, &ps)
                pea := new_paint_event_args(&ps)
                this.onPaint(this, &pea)
                EndPaint(hw, &ps)
                return 0
            }

		case CM_NOTIFY:			
			return btn_wmnotify_handler(this, lp)

		case WM_NCDESTROY:			
			RemoveWindowSubclass(this.handle, btn_wnd_proc, sc_id)
			btn_finalize(this)					

		case : return DefSubclassProc(hw, msg, wp, lp)
	}
	return DefSubclassProc(hw, msg, wp, lp)
}
