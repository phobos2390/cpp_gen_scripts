#!/bin/bash

class_header_declaration()
{
    class_name="${1}"
    echo "class ${class_name}"
    echo "{"
    echo "public:"
    echo "    /// Creates class value"
    echo "    ${class_name}();"
    echo ""
    echo "    /// Removes class value"
    echo "    virtual ~${class_name}();"
    echo "private:"
    echo "    struct Impl;"
    echo "    std::unique_ptr<Impl> m_p_impl;"
    echo "};"
}

class_source_declaration()
{
    class_name="${1}"
    echo "struct ${class_name}::Impl"
    echo "{"
    echo "public:"
    echo "    Impl(){}"
    echo "    virtual ~Impl(){}"
    echo "};"
    echo ""
    echo "${class_name}::${class_name}()"
    echo "    :m_p_impl(std::make_unique<Impl>())"
    echo "{"
    echo "}"
    echo ""
    echo "${class_name}::~${class_name}()"
    echo "{"
    echo "}"
}

class_header_file()
{
    class_name="${1}"
    directory="${2}"
    file_name="${directory}/${class_name}.h"
    namespace="${3}"
    include_guard="${namespace^^}_${class_name^^}_H"

    echo "/// @file ${file_name}"
    echo ""
    echo "#ifndef ${include_guard}"
    echo "#define ${include_guard}"
    echo ""
    echo "#include <memory>"
    echo ""
    echo "namespace ${namespace}"
    echo "{"
    echo ""
    class_header_declaration "${class_name}"
    echo ""
    echo "}"
    echo ""
    echo "#endif /* ${include_guard} */"
}

class_source_file()
{
    class_name="${1}"
    directory="${2}"
    file_name="${directory}/${class_name}.cpp"
    namespace="${3}"

    echo "/// @file ${file_name}"
    echo ""
    echo "#include <memory>"
    echo "#include <${directory}/${class_name}.h>"
    echo ""
    echo "namespace ${namespace}"
    echo "{"
    echo ""
    class_source_declaration "${class_name}"
    echo ""
    echo "}"
}

class_test_source_file()
{
    class_name="${1}"
    directory="${2}"
    file_name="${directory}/test/${class_name}_test.cpp"
    namespace="${3}"

    echo "/// @file ${file_name}"
    echo ""
    echo "#include <${directory}/${class_name}.h>"
    echo "#include <catch2/catch.hpp>"
    echo "#include <${directory}/${class_name}.h> // Testing include guard"
    echo ""
    echo "using namespace ${namespace};"
    echo ""
    echo "TEST_CASE( \"${class_name}_test.stack\", \"${class_name}_test.stack\" )"
    echo "{"
    echo "    ${class_name} c;"
    echo "}"
    echo ""
    echo "TEST_CASE( \"${class_name}_test.heap\", \"${class_name}_test.heap\" )"
    echo "{"
    echo "    std::unique_ptr<${class_name}> c = std::make_unique<${class_name}>();"
    echo "}"
    echo ""
    echo "TEST_CASE( \"${class_name}_test.heap_derived\", \"${class_name}_test.heap_derived\" )"
    echo "{"
    echo "    class derived:public ${class_name}"
    echo "    {"
    echo "    public:"
    echo "        derived():${class_name}(){}"
    echo "        virtual ~derived(){}"
    echo "    };"
    echo "    std::unique_ptr<derived> d = std::make_unique<derived>();"
    echo "    std::unique_ptr<${class_name}> c = std::make_unique<derived>();"
    echo "}"
}

app_source_file()
{
    app_name="${1}"
    directory="${2}"
    file_name="${directory}/app/${app_name}.cpp"
    namespace="${3}"
    
    echo "/// @file ${file_name}"
    echo "#include <cstdint>"
    echo "#include <cstring>"
    echo "#include <cstdio>"
    echo ""
    echo "/// @brief Retrieves an the argument defined by double dash for a full word and single dash for"
    echo "///        a character argument as an integer"
    echo "/// @param[in] argc - number of arguments in argv"
    echo "/// @param[in] argv - array of c strings"
    echo "/// @param[in] p_name_full - full name of the argument"
    echo "/// @param[in] initial - argument with initial value"
    echo "/// @param[out] p_value - resulting output"
    echo "/// @return true if the argument was included in the list"
    echo "bool get_arg_int(int32_t argc, char** argv, const char* p_name_full, char initial, uint64_t* p_value)"
    echo "{"
    echo "    bool found = false;"
    echo "    char initial_name [] = { '-', initial, 0 };"
    echo "    char arg_name_full[std::strlen(p_name_full) + std::strlen(\"--\") + 1];"
    echo "    std::memset(&arg_name_full[0],0, sizeof(arg_name_full));"
    echo "    std::memset(&arg_name_full[0],'-', 2); // prepend '--'"
    echo "    std::strncpy(&arg_name_full[2],p_name_full,sizeof(arg_name_full));"
    echo "    int32_t i;"
    echo "    for(i = 0; i < argc; i++)"
    echo "    {"
    echo "        int j = i + 1;"
    echo "        if(j < argc)"
    echo "        {"
    echo "            if( (0 == std::strncmp(initial_name, argv[i], sizeof(initial_name)))"
    echo "             || (0 == std::strncmp(arg_name_full, argv[i], sizeof(arg_name_full))))"
    echo "            {"
    echo "                std::sscanf(argv[j], \"%d\", p_value);"
    echo "                found = true;"
    echo "            }"
    echo "        }"
    echo "    }"
    echo "    return found;"
    echo "}"
    echo ""
    echo "/// @brief Retrieves an the argument defined by double dash for a full word and single dash for"
    echo "///        a character argument as a c string"
    echo "/// @param[in] argc - number of arguments in argv"
    echo "/// @param[in] argv - array of c strings"
    echo "/// @param[in] p_name_full - full name of the argument"
    echo "/// @param[in] initial - argument with initial value"
    echo "/// @param[out] p_value - resulting output"
    echo "/// @return true if the argument was included in the list"
    echo "bool get_arg_str(int32_t argc, char** argv, const char* p_name_full, char initial, char** p_value)"
    echo "{"
    echo "    bool found = false;"
    echo "    char initial_name [] = { '-', initial, 0 };"
    echo "    char arg_name_full[std::strlen(p_name_full) + std::strlen(\"--\") + 1];"
    echo "    std::memset(&arg_name_full[0],0, sizeof(arg_name_full));"
    echo "    std::memset(&arg_name_full[0],'-', 2); // prepend '--'"
    echo "    std::strncpy(&arg_name_full[2],p_name_full,sizeof(arg_name_full));"
    echo "    int32_t i;"
    echo "    for(i = 0; i < argc; i++)"
    echo "    {"
    echo "        int j = i + 1;"
    echo "        if(j < argc)"
    echo "        {"
    echo "            if( (0 == std::strncmp(initial_name, argv[i], sizeof(initial_name)))"
    echo "             || (0 == std::strncmp(arg_name_full, argv[i], sizeof(arg_name_full))))"
    echo "            {"
    echo "                std::sscanf(argv[j], \"%s\", p_value);"
    echo "                found = true;"
    echo "            }"
    echo "        }"
    echo "    }"
    echo "    return found;"
    echo "}"
    echo ""
    echo "/// @brief Program entrypoint"
    echo "/// @param[in] argc - number of arguments in argv"
    echo "/// @param[in] argv - List of words in the command line arguments"
    echo "/// @return true if the argument was included in the list"
    echo "int32_t main(int32_t argc, char** argv)"
    echo "{"
    echo "    return 0;"
    echo "}"
}

default_catch_test_source_file()
{
    direction=${1}
    file_name="${directory}/test/catch_definition_test.cpp"

    echo "/// @file ${file_name}"
    echo "#define CATCH_CONFIG_MAIN  // This tells Catch to provide a main() - only do this in one cpp file"
    echo ""
    echo "#include <catch2/catch.hpp>"
    echo ""
    echo "TEST_CASE( \"catch_definition_test.boilerplate\", \"catch_definition_test.boilerplate\" )"
    echo "{"
    echo "    REQUIRE(1 == 1);"
    echo "}"
}

class_def()
{
    class_name="${1}"  
    directory="${2}"
    namespace="${3}"

    class_header="${directory}/${class_name}.h"
    class_source="${directory}/${class_name}.cpp"
    class_test_source="${directory}/test/${class_name}_test.cpp"

    class_header_file "${class_name}" "${directory}" "${namespace}" > "${class_header}"
    class_source_file "${class_name}" "${directory}" "${namespace}" > "${class_source}"
    class_test_source_file "${class_name}" "${directory}" "${namespace}" > "${class_test_source}"
}

cmakelists_basic_def()
{
    project_name=${1}
    repo_name=${2}

    echo "cmake_minimum_required(VERSION 3.22.0)"
    echo ""
    echo "set(PROJ_NAME ${project_name})"
    echo "set(REPO_NAME ${repo_name})"
    echo ""
    echo "project(\"\${PROJ_NAME}-\${REPO_NAME}\")"
    echo ""
    echo "set(PROJ_DIR \${CMAKE_CURRENT_SOURCE_DIR})"
    echo "set(SRC_ROOT_DIR \${PROJ_DIR}/src/\${PROJ_NAME}/\${REPO_NAME})"
    echo ""
    echo "include_directories(\"\${PROJ_DIR}/catch2/single_include\")"
    echo "include_directories(\"\${PROJ_DIR}/src/\")"
    echo ""
    echo "find_package(SDL3 REQUIRED)"
    echo "find_package(SDL3_image REQUIRED)"
    echo "include_directories(\${SDL3_INCLUDE_DIRS} \${SDL3_IMAGE_INCLUDE_DIRS})"
    echo ""
    echo "set(PROJ_LINKED_LIBS \"\${SDL3_LIBRARIES}\""
    echo "                     \"\${SDL3_IMAGE_LIBRARIES}\")"
    echo ""
    echo "set(VERSION_MAJOR 0)"
    echo "set(VERSION_MINOR 1)"
    echo "set(VERSION_PATCH 0)"
    echo ""
    echo "set(CMAKE_C_COMPILER \"/usr/bin/gcc\")"
    echo "set(CMAKE_CXX_COMPILER \"/usr/bin/g++\")"
    echo "#Only Uncomment for Cygwin"
    echo "#set(CMAKE_CXX_FLAGS \"-Wa,-mbig-obj -g -std=c++14\")"
    echo "set(CMAKE_CXX_FLAGS \"-g -fprofile-arcs -ftest-coverage -std=c++23\")"
    echo ""
    echo "set(SOURCE_DIRECTORIES \${SRC_ROOT_DIR})"
    echo ""
    echo 'set(all_source_files "")'
    echo 'set(all_app_files "")'
    echo 'set(all_test_files "")'
    echo "foreach(source_dir \${SOURCE_DIRECTORIES})"
    echo "  message(\"Finding everything in \${source_dir}\")"
    echo "  file(GLOB dir_src_files \${source_dir}/*.cpp)"
    echo "  set(all_source_files \${all_source_files}"
    echo "                       \${dir_src_files})"
    echo "  file(GLOB dir_app_files \${source_dir}/app/*.cpp)"
    echo "  set(all_app_files \${all_app_files}"
    echo "                    \${dir_app_files})"
    echo "  file(GLOB dir_test_files \${source_dir}/test/*.cpp)"
    echo "  set(all_test_files \${all_test_files}"
    echo "                     \${dir_test_files})"
    echo "endforeach()"
    echo ""
    echo "set(LIB_NAME_SHARED \${PROJ_NAME}_\${REPO_NAME})"
    echo "set(LIB_NAME_STATIC \${PROJ_NAME}_\${REPO_NAME}_s)"
    echo 'set(LIB_TEST_NAME "test_${PROJ_NAME}_${REPO_NAME}")'
    echo ""
    echo "message(\"Building static library \${LIB_NAME_STATIC} with \${all_source_files}\")"
    echo "add_library(\${LIB_NAME_STATIC} STATIC \${all_source_files})"
    echo "message(\"Building shared library \${LIB_NAME_SHARED} with \${all_source_files}\")"
    echo "add_library(\${LIB_NAME_SHARED} SHARED \${all_source_files})"
    echo ""
    echo "foreach(app_file \${all_app_files})"
    echo "  get_filename_component(app_name \${app_file} NAME_WE)"
    echo "  message(\"Building app \${app_name}\")"
    echo "  add_executable(\${app_name} \${app_file})"
    echo "  target_link_libraries(\${app_name} \${LIB_NAME_STATIC} \${PROJ_LINKED_LIBS})"
    echo "endforeach()"
    echo ""
    echo "add_executable(\${LIB_TEST_NAME} \${all_test_files})"
    echo "target_link_libraries(\${LIB_TEST_NAME} \${LIB_NAME_STATIC} \${PROJ_LINKED_LIBS})"
}

make_def()
{
    project_name=${1}
    repo_name=${2}

    echo ".PHONY: all"
    echo "all:"
    echo "	@echo \"test, lib, clean\""
    echo ""
    echo "test: lib "
    echo "	build/test_${project_name}_${repo_name}"
    echo "	"
    echo ".PHONY: lib"
    echo "lib:"
    echo "	@mkdir -p build"
    echo "	@cd build; cmake .."
    echo "	@cd build; make"
    echo ""
    echo "clean:"
    echo "	@rm -rf build"
}

basic_test()
{
    rm -rf .gitmodule catch2
    git submodule add -f git@github.com:catchorg/catch2.git
    git submodule update -f

    rm -rf build src Makefile CMakeLists.txt

    mkdir -p src/phobos2390/example_namespace/test
    pushd src
    class_def Example_class phobos2390/example_namespace Example_namespace
    default_catch_test_source_file phobos2390/example_namespace > phobos2390/example_namespace/test/catch_definition_test.cpp
    popd
    cmakelists_basic_def phobos2390 example_namespace > CMakeLists.txt
    make_def phobos2390 example_namespace > Makefile

    make clean test
}

catch_submodule_add()
{
    git submodule add git@github.com:catchorg/catch2.git
}

