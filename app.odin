
#+feature using-stmt
package main

import "core:fmt"
import "core:mem"
import "base:runtime"
import  ui "winforms"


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
    
//
cntme : int = 1
cntml : int = 1



MakeWindow :: proc()
{
    using ui

    frm = new_form( txt = "Odin is fun")
    frm.width = 1100
    frm.height = 600
    // frm.font = new_font("Tahoma", 13)
    print_points(frm)
    frm.start_pos = .Center //.Mid_Right
    // create_handle(frm)
    // frm.createChilds = true


    

    // Let's create a tray icon.
    ti = new_tray_icon("Winforms tray icon!", "winforms-icon.ico")
    // frm.onClick = frmClickProc // Show a balloon text when clicking on form.

    // // Let's add a context menu for our tray icon. "|" is for separator.
    tray_add_context_menu(ti, false, .Any_Click, "Windows", "|", "Linux", "ReactOS")
    ti.contextMenu.menus[0].onClick = proc(c: rawptr, ea: ^EventArgs) {print("Windows menu selected")}

    timer_ontick :: proc(f: rawptr, e: ^ui.EventArgs) {
        print("Timer ticked")
    }

    // // Let's add a timer to this form which ticks in every 400 ms.
    // // And our timer_ontick proc will be called on each tick.
    tmr = form_addTimer(frm, 400, timer_ontick)

    
    mbar := new_menubar(frm, false, "File", "Edit", "Format")
    

    // // Add some sub menus. "|" is for separator.
    menubar_add_items(mbar, mbar.menus[0], "New Work", "New Client", "|", "Exit")
    menubar_add_items(mbar, mbar.menus[1], "New Client", "Copy", "Delete")
    menubar_add_items(mbar, mbar.menus[2], "Font", "Line Space", "Para Spce")
    menubar_add_items(mbar, mbar.menus[0].menus[0], "Contract Work", "Carriage Work", "Transmission Work")
    // mbar.menus[0].menus[1].onClick = newclient_menuclick
    mbar.menus[0].menus[1].menuState = .Checked

 

    b1 := new_button(frm, "Normal", 10, 10, 110, 35 )
    b1.onClick = open_file_proc
    
  
    b2 := new_button(frm, "Flat Color", 135, 10, 120, 35 )
    set_property(b2, CommonProps.Back_Color, 0x94d2bd)
    // b2.onClick = b2_click_proc

    b3 := new_button(frm, "Gradient", 265, 10, 110, 35 )
    button_set_gradient_colors(b3, 0xfb8500, 0xffbe0b)


    
    cmb := new_combobox(frm, 450, 10, .Tb_Combo)
    // cmb = new_combobox(frm, 530, 390)
    combo_add_items(cmb, "Windows", "MacOS", "Linux", "ReactOS")
    set_property(cmb, ComboProps.Selected_Index, 0)
    
    
    

    dtp := new_datetimepicker(frm, cright(cmb) + 20, 10)
    
    gb := new_groupbox(frm, "Format Options1", 10, 80, w=230, h=110) //, style=.Classic)
    // gbx_set_linecolor(gb, 0xff0000)
    gb.style = GroupBoxStyle.Overriden
    gb.lineColor = 0x0000ff

    lb1 := new_label(gb, "Line_Space", 10, 40)
    // cb := new_checkbox(gb, "Show Timings", 10, 77)
    rb := new_radiobutton(gb, "Show Timings", 10, 77)

    // set_property(lb1, CommonProps.Back_Color, 0xddAA45)
    // np1 = new_numberpicker(frm, cright(lb1) + 15, gby(gb, 35), deciPrec = 2, step = 1.5)
    np1 = new_numberpicker(gb, 100, 37, 80, 27, deciPrec = 2, step = 1.5)

    // np1.foreColor = 0x9d0208
    np1.backColor = 0xddAA45 
    // lb2 = new_label(frm, "pt: ", 80, 280)
    // np1.onMouseDown = proc(c: ^ui.Control, ea: ^ui.MouseEventArgs) {
    //     txt := fmt.tprintf("md X=%d, Y=%d, linex: %d", ea.x, ea.y, np1._lineX)

    //     ui.control_set_text(lb2, txt)
    // }
    // control_place_right(np1, lb1, 10)


    // lb2 := new_label(frm, "Col Width", gbx(gb, 10), cbottom(lb1) + 12)
    // np2 := new_numberpicker(frm, np1.xpos, cbottom(np1) + 15)
    

    gb2 := new_groupbox(frm, "Compiler Options", 10, cbottom(gb) + 20, w = 210, h = 200)
    // gb2.foreColor = 0x8338ec
    cb2 := new_checkbox(gb2, "No Entry Point", 15, 33)

    rb1 := new_radiobutton(gb2, "SubSystem:Windows", 15, 65)
    rb1.foreColor = 0xd90429
    rb2 := new_radiobutton(gb2, "SubSystem:Console", 15, 100)
    lb2 := new_label(gb2, "Threads:", 10, 140)
    np2 := new_numberpicker(gb2, 80, 140, 80, 27, btnLeft = true)
    np2.backColor = 0xcaffbf
    np2.textAlignment = .Center

    lbx := new_listbox(frm, cright(gb) + 10, cbottom(b1) + 10)
    listbox_add_items(lbx, "Windows", "MacOS", "Linux", "ReactOS")
    set_property(cb2, CheckBoxProps.Checked, true)


    lv := new_listview(frm, cright(lbx) + 10, 50, 340, 150, "Windows", "MacOS", "Linux", 100, 120, 100)
    listview_add_row(lv, "XP", "Mountain Lion", "RedHat")
    listview_add_row(lv, "Vista", "Mavericks", "Mint")
    listview_add_row(lv, "Win7", "Mavericks", "Ubuntu")
    listview_add_row(lv, "Win8", "Catalina", "Debian")
    listview_add_row(lv, "Win10", " Big Sur", "Kali")

    // control_add_contextmenu(lv, false, "Compile", "Link Only", "|", "Make Console")
    // lv.contextMenu.menus[0].onClick = contextmenu_click // Handler for "Compile" menu
    // lv.contextMenu.menus[0].menuState = MenuState.Checked
    // lv.contextMenu._ownDraw = true

    tb = new_textbox(frm, 250, 280)

    pbx := new_picturebox(frm, cright(gb2) + 10, 328, 270, 180, "gbil.jpg", .Stretch)

    pgb = new_progressbar(frm, lv.xpos, cbottom(lv) + 15, lv.width, 30, perc = true)
    
    tk = new_trackbar(frm, lv.xpos, cbottom(pgb) + 20, 200, 50)
    tk.customDraw = true
    tk.onValueChanged = track_change_proc    

    tv = new_treeview(frm, cright(lv) + 20, dtp.ypos, 250, 220)
    treeview_add_nodes(tv, "Windows", "MacOS", "Linux", "ReactOS")
    treeview_add_childnodes(tv, 0, "XP", "Vista", "Win7", "Win8", "Win10", "Win11")
    treeview_add_childnodes(tv, 1, "Mountain Lion", "Mavericks", "Catalina", "Big Sur", "Monterey")
    treeview_add_childnodes(tv, 2, "RedHat", "Mint", "Ubuntu", "Debian", "Kali")
    treeview_add_node_with_children(tv, "BSD", "VersionA", "VersionB", "VersionC")
    tv.onBeforeCollapse = tv_event_test
    tv.editable = true

    cal := new_calendar(frm, tv.xpos, cbottom(tv) + 20)



    track_change_proc :: proc(c : rawptr, e : ^ui.EventArgs) {
        ui.progressbar_set_value(pgb, tk.value)
        
    }

    newclient_menuclick :: proc(sender: rawptr, e: ^ui.EventArgs) {
        print("New Client selected")
    }

    contextmenu_click :: proc(sender: rawptr, e: ^ui.EventArgs) {
        // ptf("%s option is selected\n", sender.text)
    }

    open_file_proc :: proc(c : rawptr, e : ^ui.EventArgs) {
        ptf("Open File button clicked: %d", context.user_index)
        idir : string = "C:\\Users\\kcvin\\Documents"

        // ofd := file_open_dialog(initFolder = idir, filterStr = "PDF Files|*.pdf")
        // // ofd.multiSel = true
        // x := ui.dialog_show(ofd, frm.handle)
        // ptf("Dialog result: %s\n", ofd.selectedPath)
        // dialog_destroy(ofd)

        fbd := folder_browser_dialog("Select Folder", idir)
        defer dialog_destroy(fbd)
        x := ui.dialog_show(fbd, frm.handle)
        ptf("Dialog result: %s\n", fbd.selectedPath)
        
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
    ui.ctrl_set_mouse_enter_handler(np1, mep)
    ui.ctrl_set_mouse_leave_handler(np1, mlp)
    ui.ctrl_set_mouse_hover_handler(np1, mhp)

    start_mainloop(frm)


    
}



main :: proc()
{
    // BOOL1:: distinct i32
    // v1 : BOOL1 = 1
    // ptf("v1: %32b", v1)
    ui.set_exe_icon("winforms-icon.ico")
    track: mem.Tracking_Allocator
    // temp_track: mem.Tracking_Allocator

    mem.tracking_allocator_init(&track, context.allocator)
    // mem.tracking_allocator_init(&temp_track, context.temp_allocator)

    context.allocator = mem.tracking_allocator(&track)
    context.user_index = 225
    // x := 23
    // context.user_ptr = &x
    defer mem.tracking_allocator_destroy(&track)
    MakeWindow()
    ui.show_memory_report(&track)
    // print("===================================================================")
    // ui.show_memory_report(&temp_track)
    // ptf("size of long %d\n", size_of(long))
}



