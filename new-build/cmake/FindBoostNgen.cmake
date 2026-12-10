cmake_minimum_required(VERSION 3.20)

set(NGEN_BOOST_DOWNLOAD_URL "https://archives.boost.io/release/1.86.0/source/boost_1_86_0.tar.gz")
set(NGEN_DEPENDENCIES_DIR "${CMAKE_CURRENT_BINARY_DIR}/Dependencies")
set(NGEN_DISTRIBUTION_DIR "${CMAKE_CURRENT_BINARY_DIR}/dist")

if(NOT "$ENV{BOOST_ROOT}" STREQUAL "")
    message(STATUS "Using BOOST_ROOT from environment: $ENV{BOOST_ROOT}")
else()
    #set the cmake variable BOOST_ROOT to the default path where the boost libraries will be downloaded and extracted
    set(BOOST_ROOT "${NGEN_DEPENDENCIES_DIR}/boost_1_86_0")

    #set the environment variable BOOST_ROOT to the same value as the cmake variable BOOST_ROOT
    set(ENV{BOOST_ROOT} "${BOOST_ROOT}")

    #set the path to the downloaded boost archive file
    set(BOOST_ARCHIVE_FILE "${NGEN_DEPENDENCIES_DIR}/boost_1_86_0.tar.gz")
    
    message(STATUS "Using default BOOST_ROOT: ${BOOST_ROOT}")

    #  Create the boost root directory for the downloaded boost libraries
    make_directory(${NGEN_DEPENDENCIES_DIR})

    if(NOT EXISTS "${BOOST_ARCHIVE_FILE}")
        message(STATUS "Boost archive file does not exist. Downloading...")

        execute_process(
            COMMAND wget -P "${NGEN_DEPENDENCIES_DIR}" "${NGEN_BOOST_DOWNLOAD_URL}"
            RESULT_VARIABLE DOWNLOAD_RESULT
        )

        if(NOT DOWNLOAD_RESULT EQUAL 0)
            message(FATAL_ERROR "Failed to download Boost library.")
        endif()
    else()
    message(STATUS "Boost archive file already exists. Skipping download.")
    endif()

    # unzip the downloaded boost library
    message(STATUS "Extracting Boost Library to ${BOOST_ROOT}")
    execute_process(
        COMMAND bash -c "tar -xzf ${NGEN_DEPENDENCIES_DIR}/boost_1_86_0.tar.gz -C ${NGEN_DEPENDENCIES_DIR}"
    )

    # delete the downloaded boost archive file to save space
    message(STATUS "Deleting Boost Library archive file ${BOOST_ARCHIVE_FILE}")
    execute_process(
        COMMAND bash -c "rm ${BOOST_ARCHIVE_FILE}"
    )
    
    # write the BOOST_ROOT environment variable to a setup_env.sh file for future use
    file(APPEND "${CMAKE_BINARY_DIR}/setup_env.sh" "export BOOST_ROOT=\"${BOOST_ROOT}\"\n")



    # run the bootstrap.sh script to prepare the boost build system
    message(STATUS "Running bootstrap.sh for Boost Library")
    execute_process(
        COMMAND bash -c "./bootstrap.sh"
        WORKING_DIRECTORY ${BOOST_ROOT}
    )

    #run the b2 install command to build and install the boost libraries to the distribution directory
    message(STATUS "Running b2 install for Boost Library")
    execute_process(
        COMMAND bash -c "./b2 install --prefix=${NGEN_DISTRIBUTION_DIR}"
        WORKING_DIRECTORY ${BOOST_ROOT}
    )

    # write the NGEN_DISTRIBUTION_DIR environment variable to a setup_env.sh file for future use
    file(APPEND "${CMAKE_BINARY_DIR}/setup_env.sh" "export NGEN_DISTRIBUTION_DIR=\"${NGEN_DISTRIBUTION_DIR}\"\n")


endif()