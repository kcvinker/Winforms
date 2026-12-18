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

#+feature using-stmt
package main

import "core:fmt"
import "core:mem"
import "base:runtime"
import  ui "wf:winforms"

// Global declarations
    print :: fmt.println
    ptf :: fmt.printf
    pgb : ^ui.ProgressBar
    tk : ^ui.TrackBar
    frm : ^ui.Form
    tmr: ^ui.Timer
    ti : ^ui.TrayIcon
    cmb : ^ui.ComboBox
    np1 : ^ui.NumberPicker
    lb2 : ^ui.Label
    tb : ^ui.TextBox
    tv : ^ui.TreeView    
//----------------------------


MakeWindow :: proc()
{
    using ui

    frm = new_form( txt = "Odin is fun")
    frm.width = 1100
    frm.height = 600
    print_points(frm)
    frm.start_pos = .Center     

    // Let's create a tray icon.
    ti = new_tray_icon("Winforms tray icon!", "winforms-icon.ico")

    // Let's add a context menu for our tray icon. "|" is for separator.
    tray_add_context_menu(ti, false, .Any_Click, "Windows", "|", "Linux", "ReactOS")
    ti.contextMenu.menus[0].onClick = proc(c: rawptr, ea: ^EventArgs) {print("Windows menu selected")}

    timer_ontick :: proc(f: rawptr, e: ^ui.EventArgs) {
        print("Timer ticked")
    }

    // Let's add a timer to this form which ticks in every 400 ms.
    // And our timer_ontick proc will be called on each tick.
    tmr = form_addTimer(frm, 400, timer_ontick)

    // Add a menubar.    
    mbar := new_menubar(frm, false, "File", "Edit", "Format")    

    // Add some sub menus. "|" is for separator.
    menubar_add_items(mbar, mbar.menus[0], "New Work", "New Client", "|", "Exit")
    menubar_add_items(mbar, mbar.menus[1], "New Client", "Copy", "Delete")
    menubar_add_items(mbar, mbar.menus[2], "Font", "Line Space", "Para Spce")
    menubar_add_items(mbar, mbar.menus[0].menus[0], "Contract Work", "Carriage Work", "Transmission Work")
    mbar.menus[0].menus[1].onClick = newclient_menuclick
    mbar.menus[0].menus[1].menuState = .Checked 

    // Add a button
    b1 := new_button(frm, "Normal", 10, 10, 110, 35 )
    // b1.onClick = open_file_proc
    
    // Another button
    b2 := new_button(frm, "Flat Color", 135, 10, 120, 35 )
    set_property(b2, CommonProps.Back_Color, 0x94d2bd)
    // b2.onClick = b2_click_proc

    // A gradient button
    b3 := new_button(frm, "Gradient", 265, 10, 110, 35 )
    button_set_gradient_colors(b3, 0xfb8500, 0xffbe0b)

    // A combo box.
    cmb := new_combobox(frm, 450, 10, .Tb_Combo)
    combo_add_items(cmb, "Windows", "MacOS", "Linux", "ReactOS")
    set_property(cmb, ComboProps.Selected_Index, 0)    
    
    // Date time picker.
    dtp := new_datetimepicker(frm, cright(cmb) + 20, 10)
    
    // A group box
    gb := new_groupbox(frm, "Format Options1", 10, 80, w=230, h=110) //, style=.Classic)
    gb.style = GroupBoxStyle.Overriden
    gb.lineColor = 0x0000ff

    // Add a label.
    lb1 := new_label(gb, "Line_Space", 10, 40)

    // A Radio Button
    rb := new_radiobutton(gb, "Show Timings", 10, 77)

    // A Number picker aka Updown control in .NET
    np1 = new_numberpicker(gb, 100, 37, 80, 27, deciPrec = 2, step = 1.5)
    np1.backColor = 0xddAA45 
    
    // Another group box.
    gb2 := new_groupbox(frm, "Compiler Options", 10, cbottom(gb) + 20, w = 210, h = 200)
    // gb2.foreColor = 0x8338ec

    // Add some other controls to this group box.
    cb2 := new_checkbox(gb2, "No Entry Point", 15, 33)
    rb1 := new_radiobutton(gb2, "SubSystem:Windows", 15, 65)
    rb1.foreColor = 0xd90429
    rb2 := new_radiobutton(gb2, "SubSystem:Console", 15, 100)
    lb2 := new_label(gb2, "Threads:", 10, 140)
    np2 := new_numberpicker(gb2, 80, 140, 80, 27, btnLeft = true)
    np2.backColor = 0xcaffbf
    np2.textAlignment = .Center

    // Add a ListBox.
    lbx := new_listbox(frm, cright(gb) + 10, cbottom(b1) + 10)
    listbox_add_items(lbx, "Windows", "MacOS", "Linux", "ReactOS")
    set_property(cb2, CheckBoxProps.Checked, true)

    // Add a ListView and put some items.
    lv := new_listview(frm, cright(lbx) + 10, 50, 340, 150, "Windows", "MacOS", "Linux", 100, 120, 100)
    listview_add_row(lv, "XP", "Mountain Lion", "RedHat")
    listview_add_row(lv, "Vista", "Mavericks", "Mint")
    listview_add_row(lv, "Win7", "Mavericks", "Ubuntu")
    listview_add_row(lv, "Win8", "Catalina", "Debian")
    listview_add_row(lv, "Win10", " Big Sur", "Kali")

    // Add a context menu for ListView
    control_add_contextmenu(lv, false, "Compile", "Link Only", "|", "Make Console")
    lv.contextMenu.menus[0].onClick = contextmenu_click // Handler for "Compile" menu
    lv.contextMenu.menus[0].menuState = MenuState.Checked
    lv.contextMenu.customDraw = true

    // Add a TextBox.
    tb = new_textbox(frm, 250, 280)

    // Add a PictureBox with an image.
    pbx := new_picturebox(frm, cright(gb2) + 10, 328, 270, 180, "gbil.jpg", .Stretch)

    // Add a ProgressBar.
    pgb = new_progressbar(frm, lv.xpos, cbottom(lv) + 15, lv.width, 30, perc = true)
    
    // Add a TrackBar.
    tk = new_trackbar(frm, lv.xpos, cbottom(pgb) + 20, 200, 50)
    tk.customDraw = true

    // WHen value changed, progress bar will show it.
    tk.onValueChanged = track_change_proc    

    // Now, a TreeView and some tree nodes.
    tv = new_treeview(frm, cright(lv) + 20, dtp.ypos, 250, 220)
    treeview_add_nodes(tv, "Windows", "MacOS", "Linux", "ReactOS")
    treeview_add_childnodes(tv, 0, "XP", "Vista", "Win7", "Win8", "Win10", "Win11")
    treeview_add_childnodes(tv, 1, "Mountain Lion", "Mavericks", "Catalina", "Big Sur", "Monterey")
    treeview_add_childnodes(tv, 2, "RedHat", "Mint", "Ubuntu", "Debian", "Kali")
    treeview_add_node_with_children(tv, "BSD", "VersionA", "VersionB", "VersionC")
    tv.onBeforeCollapse = tv_event_test
    tv.editable = true

    // Finally, a Calendar.
    cal := new_calendar(frm, tv.xpos, cbottom(tv) + 20)

    // Event handler functions.===================================
    track_change_proc :: proc(c : rawptr, e : ^ui.EventArgs) {
        ui.progressbar_set_value(pgb, tk.value)        
    }

    newclient_menuclick :: proc(sender: rawptr, e: ^ui.EventArgs) {
        print("New Client selected")
    }

    contextmenu_click :: proc(sender: rawptr, e: ^ui.EventArgs) {
        cm : ^MenuItem = cast(^MenuItem)sender
        ptf("%s option is selected\n", cm.text)
    }

    // Set this function to a button's click event and test.
    open_file_proc :: proc(c : rawptr, e : ^ui.EventArgs) {
        ptf("Open File button clicked: %d", context.user_index)
        idir : string = "D:\\Work\\Shashikumar\\2023\\Jack Ryan"

        ofd := file_open_dialog(initFolder = idir, filterStr = "PDF Files|*.pdf")
        // ofd.multiSel = true
        x := ui.dialog_show(ofd, frm.handle)
        ptf("Dialog result: %s\n", ofd.selectedPath)
        dialog_destroy(ofd)        
    }

    b2_click_proc :: proc(c : rawptr, e : ^ui.EventArgs) {
        // ui.timer_start(tmr)
        print("duuuup")
        // ui.print_rcpt(np1._myrc, {0, 0}, "In app odin")        
    }

    tv_event_test :: proc(c:^ui.TreeView, e: ^ui.TreeEventArgs) {
        ptf("tree event happened %s", e.nodeText)
    }    

    frmClickProc :: proc(c: ^ui.Control, ea: ^ui.EventArgs) {
        tray_show_balloon(ti, "Winforms", "Info from Winforms", 3000)
    }

    mep :: proc(c: rawptr, ea: ^ui.EventArgs) {
        @static cntme1 : int = 1
        ptf("[%d] Mouse entered Numpic", cntme1)
        cntme1 += 1
    }

    mlp :: proc(c: rawptr, ea: ^ui.EventArgs) {
        @static cntml1 : int = 1
        ptf("[%d] Mouse left from Numpic", cntml1)
        cntml1+= 1
    }

    mhp :: proc(c: rawptr, ea: ^ui.EventArgs) {
        @static cntmh1 : int = 1
        ptf("[%d] Mouse hovered Numpic", cntmh1)
        cntmh1+= 1
    }

    // For special mouse events, this is essential.
    ui.ctrl_set_mouse_enter_handler(np1, mep)
    ui.ctrl_set_mouse_leave_handler(np1, mlp)
    ui.ctrl_set_mouse_hover_handler(np1, mhp)

    // All set, now we can start the main loop.
    start_mainloop(frm)    
}

main :: proc()
{
    // New feature---- 
    ui.set_exe_icon("winforms-icon.ico")
    track: mem.Tracking_Allocator
    mem.tracking_allocator_init(&track, context.allocator)
    context.allocator = mem.tracking_allocator(&track)
    context.user_index = 225
    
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

### Build Tool Options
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
