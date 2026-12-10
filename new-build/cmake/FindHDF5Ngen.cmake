cmake_minimum_required(VERSION 3.20)

set(NGEN_HDF5_DOWNLOAD_URL "https://github.com/HDFGroup/hdf5/archive/refs/tags/2.3.0.tar.gz")
set(NGEN_DEPENDENCIES_DIR "${CMAKE_CURRENT_BINARY_DIR}/Dependencies")
set(NGEN_DISTRIBUTION_DIR "${CMAKE_CURRENT_BINARY_DIR}/dist")

if(NOT "$ENV{HDF5_ROOT}" STREQUAL "")
    message(STATUS "Using HDF5_ROOT from environment: $ENV{HDF5_ROOT}")
else()
    #set the cmake variable HDF5_ROOT to the default path where the hdf5 libraries will be downloaded and extracted
    set(HDF5_ROOT "${NGEN_DEPENDENCIES_DIR}/hdf5-2.3.0")

    #set the environment variable HDF5_ROOT to the same value as the cmake variable HDF5_ROOT
    set(ENV{HDF5_ROOT} "${HDF5_ROOT}")

    #set the build directory for the hdf5 libraries
    set(HDF5_BUILD_DIR "${HDF5_ROOT}/build")

    #set the path to the downloaded hdf5 archive file
    set(HDF5_ARCHIVE_FILE "${NGEN_DEPENDENCIES_DIR}/2.3.0.tar.gz")
    
    message(STATUS "Using default HDF5_ROOT: ${HDF5_ROOT}")

    #  Create the dependencies directory for the downloaded hdf5 libraries
    make_directory(${NGEN_DEPENDENCIES_DIR})

    message(STATUS "Downloading HDF5 Library from ${NGEN_HDF5_DOWNLOAD_URL}")
    execute_process(
        COMMAND bash -c "wget -P ${NGEN_DEPENDENCIES_DIR} ${NGEN_HDF5_DOWNLOAD_URL}"
    )

    # unzip the downloaded hdf5 library
    message(STATUS "Extracting HDF5 Library to ${HDF5_ROOT}")
    execute_process(
        COMMAND bash -c "tar -xzf ${HDF5_ARCHIVE_FILE} -C ${NGEN_DEPENDENCIES_DIR}"
    )

    # delete the downloaded hdf5 archive file to save space
    message(STATUS "Deleting HDF5 Library archive file ${HDF5_ARCHIVE_FILE}")
    execute_process(
        COMMAND bash -c "rm ${HDF5_ARCHIVE_FILE}"
    )

    # Run HDF5's CMake configuration to build the library
    message(STATUS "Configuring HDF5 Library")
    execute_process(
        COMMAND bash -c "cmake -DCMAKE_INSTALL_PREFIX=${NGEN_DISTRIBUTION_DIR} 
                         -DCMAKE_BUILD_TYPE=Release -DHDF5_ENABLE_PARALLEL=ON -DBUILD_SHARED_LIBS=ON  
                         -DHDF5_ENABLE_ZLIB_SUPPORT=ON -DHDF5_BUILD_FORTRAN=ON 
                         -DHDF5_BUILD_TOOLS=ON -DCMAKE_C_COMPILER=mpicc -S ${HDF5_ROOT} -B ${HDF5_BUILD_DIR}"
        WORKING_DIRECTORY ${HDF5_BUILD_DIR}
    )

    # Build the HDF5 library
    message(STATUS "Building HDF5")
    execute_process(
        COMMAND bash -c "cmake --build ."
        WORKING_DIRECTORY ${HDF5_BUILD_DIR}
    )

    # Install the HDF5 library
    message(STATUS "Installing HDF5")
    execute_process(
        COMMAND bash -c "cmake --install ."
        WORKING_DIRECTORY ${HDF5_BUILD_DIR}
    )
endif()
