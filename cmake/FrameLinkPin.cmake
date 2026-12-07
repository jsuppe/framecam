include_guard(GLOBAL)

# framecam is pinned to one FrameLink revision, the same way vkrender is:
# cmake/framelink-revision.txt names it, and configure refuses any other
# revision, a checkout with local edits to the implementation, or a protocol
# other than FL_VERSION 6. FrameLink refuses a peer with a different
# FL_VERSION at runtime; this makes the mismatch a build error instead.
function(framecam_check_framelink framelink_dir)
    file(READ "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/framelink-revision.txt" expected)
    string(STRIP "${expected}" expected)
    find_package(Git REQUIRED)
    execute_process(COMMAND "${GIT_EXECUTABLE}" -C "${framelink_dir}" rev-parse HEAD
        RESULT_VARIABLE git_result OUTPUT_VARIABLE actual
        OUTPUT_STRIP_TRAILING_WHITESPACE ERROR_QUIET)
    if(NOT git_result EQUAL 0 OR NOT actual STREQUAL expected)
        message(FATAL_ERROR
            "framecam: FrameLink revision mismatch at '${framelink_dir}': expected "
            "${expected} (cmake/framelink-revision.txt), found '${actual}'. Use a "
            "checkout at the pinned revision (-DFRAMELINK_DIR=<checkout>).")
    endif()
    execute_process(COMMAND "${GIT_EXECUTABLE}" -C "${framelink_dir}"
        diff --quiet HEAD -- CMakeLists.txt src include gst samples
        RESULT_VARIABLE dirty)
    if(NOT dirty EQUAL 0)
        message(FATAL_ERROR "framecam: the pinned FrameLink checkout has local edits; use a clean checkout.")
    endif()
    file(STRINGS "${framelink_dir}/include/framelink.h" version_line
        REGEX "^#define FL_VERSION +[0-9]+")
    if(NOT version_line MATCHES "^#define FL_VERSION +6$")
        message(FATAL_ERROR "framecam requires FrameLink protocol version 6.")
    endif()
    message(STATUS "framecam FrameLink pin: ${actual} (protocol 6)")
endfunction()
