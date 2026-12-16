cmake_minimum_required(VERSION 3.20)

set(NGEN_NETCDF_DOWNLOAD_URL "https://downloads.unidata.ucar.edu/netcdf-fortran/4.6.4/netcdf-fortran-4.6.4.tar.gz")
set(NGEN_DEPENDENCIES_DIR "${CMAKE_CURRENT_BINARY_DIR}/Dependencies")
set(NGEN_DISTRIBUTION_DIR "${CMAKE_CURRENT_BINARY_DIR}/dist")

if (NOT "$ENV{NETCDFF_ROOT}" STREQUAL "")
    message(STATUS "Using NETCDFF_ROOT from environment: $ENV{NETCDFF_ROOT}")
else()
    #set the cmake variable NETCDFF_ROOT to the default path where the netcdf-fortran libraries will be downloaded and extracted
    set(NETCDFF_ROOT "${NGEN_DEPENDENCIES_DIR}/netcdf-fortran-4.6.4")

    #set the environment variable NETCDFF_ROOT to the same value as the cmake variable NETCDFF_ROOT
    set(ENV{NETCDFF_ROOT} "${NETCDFF_ROOT}")

    #set the path to the downloaded netcdf-fortran archive file
    set(NETCDFF_ARCHIVE_FILE "${NGEN_DEPENDENCIES_DIR}/netcdf-fortran-4.6.4.tar.gz")
    
    message(STATUS "Using default NETCDFF_ROOT: ${NETCDFF_ROOT}")

    #  Create the dependencies directory for the downloaded netcdf-fortran libraries
    make_directory(${NGEN_DEPENDENCIES_DIR})

    message(STATUS "Downloading NetCDF Fortran Library from ${NGEN_NETCDF_DOWNLOAD_URL}")
    execute_process(
        COMMAND bash -c "wget -P ${NGEN_DEPENDENCIES_DIR} ${NGEN_NETCDF_DOWNLOAD_URL}"
    )

    # unzip the downloaded netcdf-fortran library
    message(STATUS "Extracting NetCDF Fortran Library to ${NETCDFF_ROOT}")
    execute_process(
        COMMAND bash -c "tar -xzf ${NETCDFF_ARCHIVE_FILE} -C ${NGEN_DEPENDENCIES_DIR}"
    )

    # delete the downloaded netcdf-fortran archive file to save space
    message(STATUS "Deleting NetCDF Fortran Library archive file ${NETCDFF_ARCHIVE_FILE}")
    execute_process(
        COMMAND bash -c "rm ${NETCDFF_ARCHIVE_FILE}"
    )