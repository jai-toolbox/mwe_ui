#if OS == .WINDOWS && CPU == .X64 {
    #load "windows.jai";
    #scope_module
    harfbuzz :: #library,no_dll "windows/harfbuzz";
} else #if OS_IS_UNIX {
    #load "windows.jai"; // The core and hb-ft declarations use the C ABI on Unix too.
    #scope_module
    harfbuzz :: #library,system "libharfbuzz";
} else {
    #assert false, "HarfBuzz requires the bundled Windows x64 library or a Unix system library.";
}

#scope_file

#import "Basic";
#import "String";
#import "freetype";

// HarfBuzz was built with hb-ft enabled, so it needs the SDK's FreeType
// library even when a caller only uses the core HarfBuzz API.
#if OS == .WINDOWS {
    cpp_runtime :: #library,system,no_dll,link_always "libcpmt";
    freetype_directory :: #run path_strip_filename(#location(FT_Init_FreeType).fully_pathed_filename);
    #insert #run tprint("sdk_freetype :: #library,system,no_dll,link_always \"%windows/freetype\";", freetype_directory);
}
