// winforms_build.odin - WinForms builder, ported from wings_build.d
// Lives in: builder/winforms_build.odin  (own folder: Odin folder = package,
//   so it cannot live inside winforms/ with package main)
// Built exe lives in: project folder / winforms.exe
// Usage:
//   winforms app.odin -run                 -> debug build + run, console visible
//   winforms app.odin -build               -> release, -subsystem:windows
//   winforms app.odin -build -of=MyApp.exe -> release, out = MyApp.exe
//   winforms app.odin -build --out=MyApp.exe
//   winforms app.odin -build -df="-o:size" -> extra odin flags
// Autodetect: winforms/ next to app.odin => copy mode, else shared mode.
// App import (both modes): import ui "wf:winforms"
//   builder passes -collection:wf=<parent of winforms/> either way.
package main

import "core:fmt"
import "core:os"
import "core:strings"

RESOURCE_FUNCS := [?]string{
	"new_picturebox",
	"new_tray_icon",
	"new_messageform",
	"tray_show_balloon",
	"tray_update_icon",
	"pbox_set_image",
	"new_image",
	"image_list_add_icon",
}
EXE_ICON_FUNC :: "set_exe_icon"
EXTS := [?]string{".ico", ".png", ".jpg", ".jpeg", ".bmp", ".cur"}

MANIFEST_TEMPLATE :: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0">
  <assemblyIdentity version="1.0.0.0" processorArchitecture="*" name="{app_name}.App" type="win32" />
  <description>{app_name}</description>
  <dependency><dependentAssembly>
    <assemblyIdentity type="win32" name="Microsoft.Windows.Common-Controls" version="6.0.0.0" processorArchitecture="*" publicKeyToken="6595b64144ccf1df" language="*" />
  </dependentAssembly></dependency>
  <application xmlns="urn:schemas-microsoft-com:asm.v3"><windowsSettings>
    <dpiAware xmlns="http://schemas.microsoft.com/SMI/2005/WindowsSettings">true</dpiAware>
    <dpiAwareness xmlns="http://schemas.microsoft.com/SMI/2016/WindowsSettings">PerMonitorV2</dpiAwareness>
  </windowsSettings></application>
</assembly>
`

Resource :: struct { name, path, kind: string, is_exe_icon: bool, id: int }

join :: proc(a, b: string) -> string {
	p, _ := os.join_path({a, b}, context.allocator)
	return p
}
norm_key :: proc(p: string) -> string {
	s, _ := strings.replace_all(p, "\\", "/")
	return strings.to_lower(s)
}
kind_for :: proc(path: string) -> string {
	ext := strings.to_lower(os.ext(path))
	if ext == ".ico" { return "ICON" }
	if ext == ".cur" { return "CURSOR" }
	return "RCDATA"
}
is_res_path :: proc(s: string) -> bool {
	low := strings.to_lower(s)
	for e in EXTS { if strings.has_suffix(low, e) { return true } }
	return false
}
is_ident :: proc(c: u8) -> bool {
	return c == '_' || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')
}

// String literals inside the (...) after func name at pos. No regex needed.
paths_in_call :: proc(text: string, name_end: int, out: ^[dynamic]string) {
	i := name_end
	for i < len(text) && (text[i] == ' ' || text[i] == '\t' || text[i] == '\r' || text[i] == '\n') { i += 1 }
	if i >= len(text) || text[i] != '(' { return }
	depth := 0
	for i < len(text) {
		c := text[i]
		if c == '"' {
			j := i + 1
			for j < len(text) && text[j] != '"' {
				if text[j] == '\\' { j += 1 }
				j += 1
			}
			lit := text[i+1:j]
			if is_res_path(lit) { append(out, lit) }
			i = j
		} else if c == '(' {
			depth += 1
		} else if c == ')' {
			depth -= 1
			if depth == 0 { return }
		}
		i += 1
	}
}

collect_resources :: proc(file: string) -> [dynamic]Resource {
	data, err := os.read_entire_file(file, context.allocator)
	if err != nil { fmt.printfln("Cannot read %s", file); os.exit(1) }
	text := string(data)
	exe_icon := ""
	normal: [dynamic]string
	seen := make(map[string]bool)
	add :: proc(p: string, normal: ^[dynamic]string, seen: ^map[string]bool) {
		k := norm_key(p)
		if k not_in seen^ { seen^[k] = true; append(normal, p) }
	}
	scan :: proc(text, func: string, out: ^[dynamic]string) {
		start := 0
		for {
			idx := strings.index(text[start:], func)
			if idx < 0 { break }
			pos := start + idx
			end := pos + len(func)
			// word boundaries: not ui_new_tray_icon2 etc.
			if (pos == 0 || !is_ident(text[pos-1])) && (end >= len(text) || !is_ident(text[end])) {
				paths_in_call(text, end, out)
			}
			start = end
		}
	}
	exe_paths: [dynamic]string
	scan(text, EXE_ICON_FUNC, &exe_paths)
	for p in exe_paths {
		if strings.has_suffix(strings.to_lower(p), ".ico") {
			if exe_icon != "" && norm_key(exe_icon) != norm_key(p) {
				fmt.printfln("WARNING: set_exe_icon called twice, using last: %s", p)
			}
			exe_icon = p
		}
	}
	for f in RESOURCE_FUNCS {
		found: [dynamic]string
		scan(text, f, &found)
		for p in found { add(p, &normal, &seen) }
	}
	resources: [dynamic]Resource
	if exe_icon != "" {
		append(&resources, Resource{"AppIcon", exe_icon, kind_for(exe_icon), true, 1})
	}
	next_id := 101
	for p in normal {
		if exe_icon != "" && norm_key(p) == norm_key(exe_icon) { continue }
		append(&resources, Resource{os.stem(p), p, kind_for(p), false, next_id})
		next_id += 1
	}
	return resources
}

run_cmd :: proc(cmd: []string) -> int {
	fmt.printfln("Running: %s", strings.join(cmd, " "))
	proc_handle, err := os.process_start({command = cmd, stdout = os.stdout, stderr = os.stderr, stdin = os.stdin})
	if err != nil { fmt.printfln("Failed to start %s: %v", cmd[0], err); return 1 }
	state, werr := os.process_wait(proc_handle)
	if werr != nil { fmt.printfln("process_wait failed: %v", werr); return 1 }
	return state.exit_code
}

main :: proc() {
	main_file := ""
	do_run, do_build := false, false
	out_exe := ""
	extra: [dynamic]string
	for a in os.args[1:] {
		switch {
		case a == "-run": do_run = true
		case a == "-build": do_build = true
		case strings.has_prefix(a, "-of="): out_exe = a[4:]
		case strings.has_prefix(a, "--out="): out_exe = a[6:]
		case strings.has_prefix(a, "-df="):
			rest := strings.trim(strings.trim_space(a[4:]), "\"")
			for part in strings.split(rest, " ") {
				if part != "" { append(&extra, strings.trim(part, "\"")) }
			}
		case strings.has_prefix(a, "-"):
			fmt.printfln("Unknown flag: %s", a); os.exit(1)
		case main_file == "": main_file = a
		}
	}
	if main_file == "" {
		fmt.println("Usage: winforms app.odin -run | -build [-of=MyApp.exe]")
		os.exit(1)
	}
	if !do_run && !do_build { do_run = true }

	// Allow extensionless source: winforms app -build
	if !strings.has_suffix(strings.to_lower(main_file), ".odin") {
		exact_exists := os.exists(main_file)
		dotted := strings.concatenate({main_file, ".odin"})
		dotted_exists := os.exists(dotted)
		if exact_exists && dotted_exists {
			fmt.printfln("ERROR: ambiguous source: both %s and %s exist", main_file, dotted)
			fmt.println("       Give the full file name to choose one.")
			os.exit(1)
		}
		if !exact_exists && dotted_exists {
			main_file = dotted
		} else if !exact_exists && !dotted_exists {
			fmt.printfln("ERROR: source file not found: %s (also tried %s)", main_file, dotted)
			os.exit(1)
		}
	} else if !os.exists(main_file) {
		fmt.printfln("ERROR: source file not found: %s", main_file)
		os.exit(1)
	}
	fmt.printfln("Source: %s", main_file)

	app_name := os.stem(main_file)
	if out_exe == "" { out_exe = strings.concatenate({app_name, ".exe"}) }
	abs_main, _ := os.get_absolute_path(main_file, context.allocator)
	proj_dir := os.dir(abs_main)
	exe_dir, _ := os.get_executable_directory(context.allocator)
	local_lib := join(proj_dir, "winforms")
	copy_mode := os.exists(local_lib)

	lib_dir, rc_path, manifest_path, ids_path, collection_root: string
	if copy_mode {
		lib_dir = local_lib
		collection_root = proj_dir
		rc_path = join(lib_dir, "winforms.rc")
		manifest_path = join(lib_dir, "winforms.manifest")
		ids_path = join(lib_dir, "resource_ids.odin") // package winforms
	} else {
		lib_dir = join(exe_dir, "winforms")
		collection_root = exe_dir
		rc_path = join(proj_dir, strings.concatenate({app_name, ".rc"}))
		manifest_path = join(proj_dir, strings.concatenate({app_name, ".manifest"}))
		ids_path = join(proj_dir, "resource_ids.odin") // package main
	}
	fmt.println(copy_mode ? "Mode: copy (winforms/ next to source)" : "Mode: shared (lib via exe path)")

	resources := collect_resources(main_file)

	manifest, _ := strings.replace_all(MANIFEST_TEMPLATE, "{app_name}", app_name)
	_ = os.write_entire_file(manifest_path, manifest)

	// .rc only: odin -resource: compiles it, no rc.exe/windres/.res/hash.
	rc: strings.Builder
	strings.builder_init(&rc)
	for r in resources {
		abs_res, _ := os.get_absolute_path(join(proj_dir, r.path), context.allocator)
		esc_res, _ := strings.replace_all(abs_res, "\\", "\\\\")
		fmt.sbprintfln(&rc, "%d %s \"%s\"", r.id, r.kind, esc_res)
	}
	esc_manifest, _ := strings.replace_all(manifest_path, "\\", "\\\\")
	fmt.sbprintfln(&rc, "1 24 \"%s\"", esc_manifest)
	_ = os.write_entire_file(rc_path, strings.to_string(rc))
	fmt.printfln("Wrote %s", rc_path)

	// Generated ids: @(init) runs before main, both modes same mechanism.
	ids: strings.Builder
	strings.builder_init(&ids)
	fmt.sbprintln(&ids, "// Generated by winforms.exe - do not edit")
	if copy_mode {
		fmt.sbprintln(&ids, "package winforms")
		fmt.sbprintln(&ids, "")
		fmt.sbprintln(&ids, "@(private)")
		fmt.sbprintln(&ids, "_resource_id_entries := [?]Resource_Id{")
	} else {
		fmt.sbprintln(&ids, "package main")
		fmt.sbprintln(&ids, "import ui \"wf:winforms\"")
		fmt.sbprintln(&ids, "")
		fmt.sbprintln(&ids, "@(private)")
		fmt.sbprintln(&ids, "_resource_id_entries := [?]ui.Resource_Id{")
	}
	for r in resources {
		esc, _ := strings.replace_all(r.path, "\\", "\\\\")
		fmt.sbprintf(&ids, "\t%s\"%s\", %d%s,\n", "{", esc, r.id, "}")
	}
	fmt.sbprintln(&ids, "}")
	fmt.sbprintln(&ids, "")
	fmt.sbprintln(&ids, "@(init)")
	fmt.sbprintln(&ids, "resource_ids_init :: proc \"contextless\" () {")
	if copy_mode {
		fmt.sbprintln(&ids, "\tset_resource_ids(_resource_id_entries[:])")
	} else {
		fmt.sbprintln(&ids, "\tui.set_resource_ids(_resource_id_entries[:])")
	}
	fmt.sbprintln(&ids, "}")
	_ = os.write_entire_file(ids_path, strings.to_string(ids))
	fmt.printfln("Wrote %s", ids_path)
	fmt.printfln("Done: %d resources", len(resources))
	for r in resources { fmt.printfln("  %3d  %-20s %-6s %s", r.id, r.name, r.kind, r.path) }

	out_path := join(proj_dir, out_exe)
	cmd: [dynamic]string
	append(&cmd, "odin", "build", proj_dir,
		strings.concatenate({"-out:", out_path}),
		strings.concatenate({"-collection:wf=", collection_root}),
		strings.concatenate({"-resource:", rc_path}))
	if do_run && !do_build { append(&cmd, "-debug") }
	if do_build && !do_run {
		append(&cmd, "-o:speed", "-subsystem:windows")
	}
	for e in extra { append(&cmd, e) }
	if code := run_cmd(cmd[:]); code != 0 {
		fmt.printfln("odin build failed with status %d", code)
		os.exit(code)
	}
	if do_run {
		fmt.printfln("Running %s ...", out_exe)
		os.exit(run_cmd({out_path}))
	}
}
