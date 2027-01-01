# HarfBuzz for Jai

```jai
HB :: #import "harfbuzz";
FT :: #import "freetype";
```

This module provides HarfBuzz 14.2.0's core, OpenType, and FreeType interop APIs on Windows x64. Its static library uses the same FreeType 2.12.1 library as the Jai SDK. Set the size on an `FT_Face` before passing it to `HB.hb_ft_font_create_referenced`, then release the HarfBuzz font with `HB.hb_font_destroy`. Call `HB.hb_ft_font_changed` if you change the size or variation settings on the face afterward.

## Regenerate the module

Extract the pinned [HarfBuzz 14.2.0](https://github.com/harfbuzz/harfbuzz/tree/14.2.0) and [FreeType 2.12.1](https://github.com/freetype/freetype/tree/VER-2-12-1) sources. From the repository root, set the paths below for your checkout and Jai SDK. Use a Windows shell with CMake and Visual Studio 2022 C++ build tools available.

```powershell
$hbSource = (Resolve-Path .build/harfbuzz-deps/harfbuzz-14.2.0).Path.Replace('\', '/')
$ftSource = (Resolve-Path .build/harfbuzz-deps/freetype-VER-2-12-1).Path.Replace('\', '/')
$jaiSdk = 'C:/path/to/jai'
$buildDir = '.build/harfbuzz-deps/native'
$ftInclude = "$ftSource/include"

cmake -S $hbSource -B $buildDir -G 'Visual Studio 17 2022' -A x64 `
    -DBUILD_SHARED_LIBS=OFF -DHB_HAVE_FREETYPE=ON -DHB_BUILD_SUBSET=OFF `
    -DCMAKE_POLICY_DEFAULT_CMP0091=NEW -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded `
    "-DFREETYPE_LIBRARY=$jaiSdk/modules/freetype/windows/freetype.lib" `
    "-DFREETYPE_INCLUDE_DIR_ft2build=$ftInclude" `
    "-DFREETYPE_INCLUDE_DIR_freetype2=$ftInclude"
cmake --build $buildDir --config Release --target harfbuzz
Copy-Item "$buildDir/Release/harfbuzz.lib" modules/harfbuzz/windows/

& "$jaiSdk/bin/jai.exe" modules/harfbuzz/generate.jai - $hbSource $ftSource
```

`generate.jai` uses the SDK's `Bindings_Generator`, the same tool used by the bundled FreeType module. It reads `hb.h`, `hb-ot.h`, and `hb-ft.h` and writes `windows.jai`.
