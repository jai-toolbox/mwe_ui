// Pass absolute paths to the pinned source directories.
#run,stallable {
    set_build_options_dc(.{do_output = false});
    args := get_build_options().compile_time_command_line;
    if args.count != 2 {
        log_error("Usage: jai modules/harfbuzz/generate.jai - <HarfBuzz source> <FreeType source>");
        compiler_set_workspace_status(.FAILED);
        return;
    }

    harfbuzz_headers := tprint("%/src", args[0]);
    freetype_headers := tprint("%/include", args[1]);

    options: BG.Generate_Bindings_Options;
    options.os = .WINDOWS;
    options.cpu = .X64;
    options.add_generator_command = false;
    options.header = "// Generated from HarfBuzz 14.2.0 by generate.jai.\n\n#import \"freetype\";\n";
    options.strip_enum_prefixes = false;
    options.log_stripped_declarations = false;
    array_add(*options.library_search_paths, tprint("%/windows", #filepath));
    array_add(*options.libraries, .{filename = "harfbuzz"});
    options.generate_library_declarations = false;
    array_add(*options.include_paths, harfbuzz_headers);
    // Share the SDK's FreeType types with callers of hb-ft.
    array_add(*options.extra_clang_arguments, "-isystem", freetype_headers);
    array_add(*options.source_files,
        tprint("%/hb.h", harfbuzz_headers),
        tprint("%/hb-ot.h", harfbuzz_headers),
        tprint("%/hb-ft.h", harfbuzz_headers));

    if !BG.generate_bindings(options, tprint("%/windows.jai", #filepath)) {
        compiler_set_workspace_status(.FAILED);
    }
}

#import "Basic";
#import "Compiler";
BG :: #import "Bindings_Generator";
