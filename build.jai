#import "Basic";
#import "Compiler";
#import "File";
#import "File_Utilities";
Build_Cpp :: #import "BuildCpp";
#import "tbx/packaging";

OUTPUT_EXECUTABLE_NAME :: "mwe_ui";

#run {
    set_build_options_dc(.{do_output = false});

    config: Build_Setup;
    init_from_command_line(*config);
    config.workspace_name = "Toolbox UI Demo";
    config.executable_name = OUTPUT_EXECUTABLE_NAME;
    config.main_file = "src/main.jai";
    config.import_paths = string.["modules/"];
    config.output_directory = "bin";
    config.intermediate_directory = ".build";
    config.data_directory = "data";
    config.data_package_name = "data.package";
    config.package_output_directory = "dist";

    if config.arguments.cpu_target == .ARM64 {
        config.llvm_target_system_features = "+lse";
    }

    // tbx/engine imports physics, whose allocators use this native shim.
    if !make_directory_if_it_does_not_exist(".build", recursive = true) exit(1);
    native_source :: "modules/tbx/physics/physics_native_shims.c";
    native_object: string;
    #if OS == .WINDOWS {
        native_object = ".build/physics_native_shims.obj";
    } else {
        native_object = ".build/physics_native_shims.o";
    }

    source_time, _, source_ok := file_modtime_and_size(native_source);
    object_time, _, object_ok := file_modtime_and_size(native_object);
    build_time, _, build_ok := file_modtime_and_size("build.jai");
    if !source_ok || !object_ok || !build_ok || object_time < source_time || object_time < build_time {
        #if OS == .WINDOWS {
            if !Build_Cpp.build_cpp("physics_native_shims", "../modules/tbx/physics/physics_native_shims.c",
                type = .OBJ_FILE, working_directory = ".build", extra = string.["/O2", "/arch:AVX2"]) exit(1);
        } else {
            if !Build_Cpp.build_cpp("physics_native_shims", "../modules/tbx/physics/physics_native_shims.c",
                type = .OBJ_FILE, working_directory = ".build", extra = string.["-O3", "-mavx2", "-mfma", "-pthread"]) exit(1);
        }
    }
    config.additional_linker_arguments = string.[native_object];

    if !build(config) exit(1);
};
