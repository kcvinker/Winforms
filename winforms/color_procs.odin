
package winforms
import "core:fmt"

Color :: struct 
{
   red: u8,
   green: u8,
   blue : u8,
   value: u32,
   ref: COLORREF,
}

clip :: proc(value: u8) -> u8 { return clamp(value, 0, 255) }

@private color_from_uint :: proc(clr : u32) -> Color 
{
   return _get_color(clr)
}

@private color_from_rgb :: proc(r, g, b: u8) -> Color 
{
   rc : Color
   rc.red = r
   rc.green = g
   rc.blue = b
   rc.value = (u32(rc.red) << 16) | (u32(rc.green) << 8) | u32(rc.blue)
   rc.ref = COLORREF((u32(rc.blue) << 16) | (u32(rc.green) << 8) | u32(rc.red))
   return rc
}

new_color :: proc{color_from_uint,color_from_rgb}

_get_color :: proc(clr : u32) -> Color 
{
   rc: Color
   rc.red   = u8((clr >> 16) & 0xFF)
   rc.green = u8((clr >> 8)  & 0xFF)
   rc.blue  = u8(clr & 0xFF)
   rc.value = clr
   rc.ref = COLORREF((u32(rc.blue) << 16) | (u32(rc.green) << 8) | u32(rc.red))
   return rc
}

@private get_color_ref1 :: proc(clr : u32) -> COLORREF 
{
	rc := _get_color(clr)
	rst := (u32(rc.blue) << 16) | (u32(rc.green) << 8) | u32(rc.red)
	return cast(COLORREF) rst
}

@private get_color_ref2 :: proc(r, g, b : u8) -> COLORREF 
{
	return COLORREF((u32(b) << 16) | (u32(g) << 8) | u32(r))
	//return cast(COLORREF) rst
}

@private get_color_ref3 :: proc(rc : Color) -> COLORREF 
{
	return COLORREF((u32(rc.blue) << 16) | (u32(rc.green) << 8) | u32(rc.red))
	//return cast(COLORREF) rst
}

get_color_ref :: proc{get_color_ref1, get_color_ref2, get_color_ref3}
get_solid_brush :: proc{get_solid_brush1, get_solid_brush2}
get_solid_brush1 :: proc(clr : u32) -> HBRUSH { return CreateSolidBrush(get_color_ref(clr))}
get_solid_brush2 :: proc(this: Color) -> HBRUSH { return CreateSolidBrush(this.ref)}
//---------------------------------------------------------

change_color_uint :: proc(clr : u32, adj : f64) -> Color 
{
   rc := new_color(clr)
   rc.red = clip(cast(u8) (f64(rc.red) * adj))
   rc.green = clip(cast(u8) (f64( rc.green) * adj))
   rc.blue = clip(cast(u8) (f64( rc.blue) * adj))
   return rc
}

change_color :: proc(clr : u32,adj : f64) -> COLORREF 
{
   rc := change_color_uint(clr, adj)
   crf := get_color_ref(rc)
   return crf
}

change_color_rgb :: proc(rc : Color, adj : f64) -> Color 
{
   nrc : Color
   nrc.red = clip(cast(u8) (f64(rc.red) * adj))
   nrc.green = clip(cast(u8) (f64( rc.green) * adj))
   nrc.blue = clip(cast(u8) (f64( rc.blue) * adj))
   return nrc
}

change_color_to_ref1 :: proc(c : u32, adj : f64) -> COLORREF 
{
   rc : Color = new_color(c)
   r : u8 = clip(cast(u8) (f64(rc.red) * adj))
   g : u8 = clip(cast(u8) (f64( rc.green) * adj))
   b : u8 = clip(cast(u8) (f64( rc.blue) * adj))
   return COLORREF((b << 16) | (g << 8) | r)
}

change_color_to_ref2 :: proc(rc : Color, adj : f64) -> COLORREF 
{
   r : u8 = clip(cast(u8) (f64(rc.red) * adj))
   g : u8 = clip(cast(u8) (f64( rc.green) * adj))
   b : u8 = clip(cast(u8) (f64( rc.blue) * adj))
   return COLORREF((b << 16) | (g << 8) | r)
}

change_color_get_ref :: proc{change_color_to_ref1, change_color_to_ref2}

// change_gradient_color :: proc(gc : GradientColors, adj : f64) -> GradientColors {
//    ngc : GradientColors = gc
//    change_color_rgb(&ngc.color1, adj)
//    change_color_rgb(&ngc.color2, adj)
//    return ngc
// }

is_dark_color :: proc(c: Color) -> b64 
{
   x: f64 = (cast(f64)c.red * 0.2126) + (cast(f64)c.green * 0.7152) + (cast(f64)c.blue * 0.0722)
	return x < 40
}

print_rgb:: proc(rc : Color)
{
   fmt.println("red - ", rc.red)
   fmt.println("green - ", rc.green)
   fmt.println("blue - ", rc.blue)
}

@private rgb_to_uint1 :: proc(rc : Color) -> u32 
{
   clr : u32 = (u32(rc.red & 0xff) << 16) + (u32(rc.green & 0xff) << 8) + (u32(rc.blue & 0xff))
   return clr
}

@private rgb_to_uint2 :: proc(r, g, b : int) -> u32 
{
   ur := cast(u32) r
   ug := cast(u32) g
   ub := cast(u32) b
   clr : u32 = ((ur & 0xff) << 16) + ((ug & 0xff) << 8) + (ub & 0xff)
   return clr
}

rgb_to_uint :: proc{rgb_to_uint1, rgb_to_uint2}

print_color_uint :: proc(rc :Color)
{
   clr : u32 = (u32(rc.red & 0xff) << 16) + (u32(rc.green & 0xff) << 8) + (u32(rc.blue & 0xff))
   fmt.printf("Rgb Value - %x\n",clr)
}

// print_rgb_2 :: proc(r, g, b : u32) {
//    print("red = ", r)
//    print("green = ", g)
//    print("blue = ", b)
//    print("---------------------------")
// }

color_change_shade_cref :: proc(this: Color, t_o_h: b32, h_i: f32) -> COLORREF
{
   r, g, b := color_changer_helper(this, t_o_h, h_i)
   return COLORREF(u32(r) | (u32(g) << 8) | (u32(b) << 16))
}

color_change_shade_color :: proc(this: Color, t_o_h: b32, h_i: f32) -> Color
{
   r, g, b := color_changer_helper(this, t_o_h, h_i)
   return color_from_rgb(u8(r), u8(g), u8(b))
}

color_changer_helper :: proc(c: Color, lighten: b32, adj: f32) -> (r, g, b: f32)
{
   r = f32(c.red)
   g = f32(c.green)
   b = f32(c.blue)

   if lighten {
      r = r + (255 - r) * adj
      g = g + (255 - g) * adj
      b = b + (255 - b) * adj
   } else {
      r = r * (1 - adj)
      g = g * (1 - adj)
      b = b * (1 - adj)
   }
   return r, g, b
}

lerp_u82 :: #force_inline proc(a, b: u8, t: f32) -> u8 
{
    return u8(f32(a) + (f32(b) - f32(a)) * t)
}