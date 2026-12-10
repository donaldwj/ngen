cmake_minimum_required(VERSION 3.20)

set(NGEN_SQLITE3_DOWNLOAD_URL "https://www.sqlite.org/2026/sqlite-src-3550000.zip")
set(NGEN_DEPENDENCIES_DIR "${CMAKE_CURRENT_BINARY_DIR}/Dependencies")
set(NGEN_DISTRIBUTION_DIR "${CMAKE_CURRENT_BINARY_DIR}/dist")

if(NOT "$ENV{SQLITE3_ROOT}" STREQUAL "")
    message(STATUS "Using SQLITE3_ROOT from environment: $ENV{SQLITE3_ROOT}")
else()
    #set the cmake variable SQLITE3_ROOT to the default path where the sqlite3 libraries will be downloaded and extracted
    set(SQLITE3_ROOT "${NGEN_DEPENDENCIES_DIR}/sqlite-src-3550000")

    #set the environment variable SQLITE3_ROOT to the same value as the cmake variable SQLITE3_ROOT
    set(ENV{SQLITE3_ROOT} "${SQLITE3_ROOT}")

    #set the path to the downloaded sqlite3 archive file
    set(SQLITE3_ARCHIVE_FILE "${NGEN_DEPENDENCIES_DIR}/sqlite-src-3550000.zip")
    
    message(STATUS "Using default SQLITE3_ROOT: ${SQLITE3_ROOT}")

    #  Create the dependencies directory for the downloaded sqlite3 libraries
    make_directory(${NGEN_DEPENDENCIES_DIR})

    message(STATUS "Downloading SQLite3 Library from ${NGEN_SQLITE3_DOWNLOAD_URL}")
    execute_process(
        COMMAND bash -c "wget -P ${NGEN_DEPENDENCIES_DIR} ${NGEN_SQLITE3_DOWNLOAD_URL}"
    )

    # unzip the downloaded sqlite3 library
    message(STATUS "Extracting SQLite3 Library to ${SQLITE3_ROOT}")
    execute_process(
        COMMAND bash -c "unzip -o ${NGEN_DEPENDENCIES_DIR}/sqlite-src-3550000.zip -d ${NGEN_DEPENDENCIES_DIR}"
    )

    # delete the downloaded sqlite3 archive file to save space
    message(STATUS "Deleting SQLite3 Library archive file ${SQLITE3_ARCHIVE_FILE}")
    execute_process(
        COMMAND bash -c "rm ${SQLITE3_ARCHIVE_FILE}"
    )

    # run the configure script to prepare the sqlite3 build system    
    message(STATUS "Preparing to build sqlite3")
    execute_process(
        COMMAND bash -c "./configure --prefix=${NGEN_DISTRIBUTION_DIR}"
        WORKING_DIRECTORY ${SQLITE3_ROOT}
    )

    # run the make install command to build and install the sqlite3 libraries to the distribution directory
    message(STATUS "Running make install for SQLite3 Library")
    execute_process(
        COMMAND bash -c "make install"
        WORKING_DIRECTORY ${SQLITE3_ROOT}
    )

endif()