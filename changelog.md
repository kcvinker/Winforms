
Winforms changelog

v1.2.214 (25-Dec-2026)
    Added initialFolder for FolderBrowserDialog.

v1.2.213 (22-Dec-2026)
    Fixed:
        Minor bug in `builder/winforms_builder.odin`

v1.2.212 (18-Dec-2026)
    Added:
        - `builder/winforms_builder.odin` - new build tool source for WinForms projects
        - `make_winforms.bat` - compiles the builder into `winforms.exe`, and optionally adds its folder to PATH
        
    Changed:
        **WinForms projects are now built with `winforms.exe`**, not directly with `odin build`: (Look for README.md)
        App code must import the library as `import ui "wf:winforms"`. The builder sets the `wf:` collection, so the same code works in both modes below.
        Icons and images used in code are embedded into the exe automatically. Write the file path as usual.
        

v1.1.212 (17-Dec-2026)
    Fixed bugs in Button back color.
    Updated to support Odin version dev-2026-12-nightly:709b1cf

v1.1.211 (16-Aug-2026)
    Added BeginEdit function for TreeNode.
    Improved some TreeView events.

v1.1.210 (15-Aug-2026)
    Groupbox drawing improved
    Bug fix: control_set_text function caused a crash - issue #5


v1.1.208 (27-Jun-2026)
    Fixed bug when handling the WM_NCCREATE message in Form.
    Improved custom draw code for Button, CheckBox and RadioButton.

v1.1.207 (15-May-2026)
    Eliminated the need to call create_handle for Form.
    Added onHandleCreated event for Form.
    Fine tuned NumberPicker border drawing


v1.1.206 (08-May-2026)
    Improved NumberPicker border drawing
    Added onHandleCreated event for all controls
    GroupBox is now a parent control. It is no more transparent to mouse events.

v1.0.206 (15-Apr-2026)
    Fixed bug in mouse hover event.

v1.0.205 (04-Mar-2026)
    Mouse enter and mouse leave logic improved. 
        Combined controls like ComboBox & NumberPicker now provide bug free mouse enter and mouse leave events.

    
v1.0.204 (01-Mar-2026)
    Removed redundant code in wndproc functions. 
        Implemented base type message handling system and thus avoid hundred of lines of redundant code.