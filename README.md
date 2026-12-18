# Winforms
A simple GUI library for Odin programming language.

It is built upon win32 API functions. So it needs Windows 64 bit to run.
Currently, it's a work in progress project.

## License
This project is licensed under the MIT License.

## Control List
Button, Calendar, CheckBox, ComboBox, DateTimePicker, GroupBox, Label, ListBox, TextBox
NumberPicker (Updown Control), PictureBox, ProgressBar, RadioButton, TrackBar, TreeView, MenuBar, TrayIcon

## Screenshot

![image](/wfsc0326.jpg)



## Example --

This is the code used to create the window and controls in the above image.

```rust

package main

import "core:fmt"
import "core:mem"
import "base:runtime"
import  ui "winforms"

// Global declarations
    print :: fmt.println
    ptf :: fmt.printf
    pgb : ^ui.ProgressBar // We are using pgb & tk in inner procs. So these must be globals.
    tk : ^ui.TrackBar
    tmr: ^ui.Timer
    ti : ^ui.TrayIcon
//

MakeWindow :: proc()
{
    using ui
    frm = new_form( txt = "Odin is fun")
    frm.width = 1100
    frm.height = 500
    frm.font = new_font("Tahoma", 13)
    print_points(frm) // Handy to know the points in design time.
    
    // Let's create a tray icon.
    ti = new_tray_icon("Winforms tray icon!", "winforms-icon.ico")
    frm.onClick = frmClickProc // Show a balloon text when clicking on form.

    // Let's add a context menu for our tray icon. "|" is for separator.
    tray_add_context_menu(ti, .Any_Click, "Windows", "|", "Linux", "ReactOS")
    ti.contextMenu.menus[0].onClick = proc(c: ^MenuItem, ea: ^EventArgs) {print("Windows menu selected")}


    // Let's add a timer to this form which ticks in every 400 ms.
    // And our timer_ontick proc will be called on each tick.
    tmr = form_addTimer(frm, 400, timer_ontick)

    mbar := new_menubar(frm, "File", "Edit", "Format")

    // Add some sub menus. "|" is for separator.
    menubar_add_items(mbar, mbar.menus[0], "New Work", "New Client", "|", "Exit")
    menubar_add_items(mbar, mbar.menus[1], "New Client", "Copy", "Delete")
    menubar_add_items(mbar, mbar.menus[2], "Font", "Line Space", "Para Spce")
    menubar_add_items(mbar, mbar.menus[0].menus[0], "Contract Work", "Carriage Work", "Transmission Work")
    mbar.menus[0].menus[1].onClick = newclient_menuclick

    b1 := new_button(frm, "Normal", 10, 10, 110, 35 )
    b1.onClick = open_file_proc

    b2 := new_button(frm, "Flat Color", cright(b1) + 20, 10, 120, 35 )
    set_property(b2, CommonProps.Back_Color, 0x94d2bd)
    b2.onClick = b2_click_proc

    b3 := new_button(frm, "Gradient", cright(b2) + 20, 10, 110, 35 )
    button_set_gradient_colors(b3, 0xfb8500, 0xffbe0b)

    cmb := new_combobox(frm, cright(b3) + 20, 10)
    combo_add_items(cmb, "Windows", "MacOS", "Linux", "ReactOS")
    set_property(cmb, ComboProps.Selected_Index, 0)

    dtp := new_datetimepicker(frm, cright(cmb) + 20, 10)
    gb := new_groupbox(frm, "Format Options", 10, 80, w=230, h=110) 
    lb1 := new_label(gb, "Line_Space", 10, 40)
    cb := new_checkbox(gb, "Show Timings", 10, 77)
    
    np1 = new_numberpicker(gb, 100, 37, 80, 30, deciPrec = 2, step = 1.5)
    np1.foreColor = 0x9d0208
    

    gb2 := new_groupbox(frm, "Compiler Options", 10, cbottom(gb) + 20, w = 210, h = 200)
    gb2.foreColor = 0x8338ec    
    cb2 := new_checkbox(gb2, "No Entry Point", 15, 33)
    rb1 := new_radiobutton(gb2, "SubSystem:Windows", 15, 65)
    rb1.foreColor = 0xd90429
    rb2 := new_radiobutton(gb2, "SubSystem:Console", 15, 100)
    lb2 := new_label(gb2, "Threads:", 10, 140)
    np2 := new_numberpicker(gb2, 80, 140, 80, 28, btnLeft = true)
    np2.backColor = 0xcaffbf
    np2.textAlignment = .Center

    lbx := new_listbox(frm, cright(gb) + 10, cbottom(b1) + 10)
    listbox_add_items(lbx, "Windows", "MacOS", "Linux", "ReactOS")
    set_property(cb2, CheckBoxProps.Checked, true)

    lv := new_listview(frm, cright(lbx) + 10, cbottom(b3) + 10, 340, 150, "Windows", "MacOS", "Linux", 100, 120, 100)
    listview_add_row(lv, "XP", "Mountain Lion", "RedHat")
    listview_add_row(lv, "Vista", "Mavericks", "Mint")
    listview_add_row(lv, "Win7", "Mavericks", "Ubuntu")
    listview_add_row(lv, "Win8", "Catalina", "Debian")
    listview_add_row(lv, "Win10", " Big Sur", "Kali")

    control_add_contextmenu(lv, "Compile", "Link Only", "|", "Make Console")
    lv.contextMenu.menus[0].onClick = contextmenu_click // Handler for "Compile" menu

    tb := new_textbox(frm, cright(gb2) + 10, cbottom(lbx) + 20)
    pbx := new_picturebox(frm, cright(gb2) + 10, 328, 270, 180, "gbil.jpg", .Stretch)

    pgb = new_progressbar(frm, lv.xpos, cbottom(lv) + 15, lv.width, 30, perc = true)
    tk = new_trackbar(frm, lv.xpos, cbottom(pgb) + 20, 200, 50)
    // tk.customDraw = true
    tk.onValueChanged = track_change_proc

    tv := new_treeview(frm, cright(lv) + 20, dtp.ypos, 250, 220)
    treeview_add_nodes(tv, "Windows", "MacOS", "Linux", "ReactOS")
    treeview_add_childnodes(tv, 0, "XP", "Vista", "Win7", "Win8", "Win10", "Win11")
    treeview_add_childnodes(tv, 1, "Mountain Lion", "Mavericks", "Catalina", "Big Sur", "Monterey")
    treeview_add_childnodes(tv, 2, "RedHat", "Mint", "Ubuntu", "Debian", "Kali")
    treeview_add_node_with_children(tv, "BSD", "FreeBSD", "OpenBSD", "NetBSD")

    cal := new_calendar(frm, tv.xpos, cbottom(tv) + 20)

    track_change_proc :: proc(c : ^ui.Control, e : ^ui.EventArgs) {
        ui.progressbar_set_value(pgb, tk.value)
    }

    newclient_menuclick :: proc(sender: ^ui.MenuItem, e: ^ui.EventArgs) {
        print("New Client selected")
    }

    contextmenu_click :: proc(sender: ^ui.MenuItem, e: ^ui.EventArgs) {
        ptf("%s option is selected\n", sender.text)
    }

    open_file_proc :: proc(c : ^ui.Control, e : ^ui.EventArgs) {
        idir : string = "D:\\Work\\Shashikumar\\2023\\Jack Ryan"

        ofd := ui.file_open_dialog(initFolder = idir, description = "PDF Files", ext = ".pdf")
        ofd.multiSel = true
        x := ui.dialog_show(&ofd, frm.handle)
        dialog_destroy(&ofd)
    }

    b2_click_proc :: proc(c : ^ui.Control, e : ^ui.EventArgs) {
        ui.timer_start(tmr)
    }

    timer_ontick :: proc(f: ^ui.Control, e: ^ui.EventArgs) {
        print("Timer ticked")
    }

    frmClickProc :: proc(c: ^ui.Control, ea: ^ui.EventArgs) {
        tray_show_balloon(ti, "Winforms", "Info from Winforms", 3000)
    }


    start_mainloop(frm)
}

main :: proc()
{
    track: mem.Tracking_Allocator
    mem.tracking_allocator_init(&track, context.allocator)
    context.allocator = mem.tracking_allocator(&track)
    defer mem.tracking_allocator_destroy(&track)
    MakeWindow()
    ui.show_memory_report(&track)
}

```

## How to use --
1. Download or clone repo.
2. Find **make_winforms.bat** and run it. It will generate the **winforms.exe** build tool for your projects.
3. Your code must import the library as `import ui "wf:winforms"`. The builder sets the `wf:` collection.
4. You can run/build your code with **winforms.exe**.
    Options:
        - `winforms app.odin -run` - debug build and run, console visible
        - `winforms app.odin -build` - release build, no console
        - `winforms app.odin -build -of=MyApp.exe` - custom output name
        - `winforms app.odin -run -df="-extra-odin-flags"` - pass extra flags to Odin

### Resource embedding
    - Icons and images used in code are embedded into the exe automatically. Write the file path as usual, e.g. `new_picturebox(..., "gbil.jpg")`, `new_tray_icon(..., "winforms-icon.ico")`, and make sure the files appropriate paths. No `.rc` or `.res` files to write or edit.
    - `set_exe_icon("winforms-icon.ico")` sets both the exe icon in Explorer and the taskbar / Alt+Tab icon.
    - A manifest is embedded automatically, so apps get the native Windows theme with no extra files.
    - Single exe output, no resource files needed at runtime.
    
### Copy mode and shared mode
    - **Copy mode:** `winforms/` folder next to your `app.odin`. Builder detects it and uses that copy.
    - **Shared mode:** no `winforms/` folder in the project. Builder uses the library next to `winforms.exe`. Requires the `winforms.exe` folder in PATH, which `make_winforms.bat` can add for you.
    - Mode is detected automatically from the folder layout. No flag or setting needed.
    - Generated files (`app.rc`, `app.manifest`, `resource_ids.odin` in shared mode) are maintained by the builder. Do not edit them.
    
### Notes
    - `winforms.exe` is not shipped in the repo. Run `make_winforms.bat` once after downloading to build it.
    - If a resource file is missing next to your source file, the build stops with the full path of the missing file.

You can set the event handlers like `btn.onClick = my_button_click_proc`, but you can't assign a function pointer for mouse `enter/hover/leave` events. These three events needs special treatement, so you should use any of these functions.
```odin
ui.ctrl_set_mouse_enter_handler(cmb, on_cmb_mouse_enter)
ui.ctrl_set_mouse_leave_handler(cmb, on_cmb_mouse_leave)
ui.ctrl_set_mouse_hover_handler(cmb, on_cmb_mouse_hover)
```
