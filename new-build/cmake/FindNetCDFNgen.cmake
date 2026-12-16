cmake_minimum_required(VERSION 3.20)

set(NGEN_NETCDF_DOWNLOAD_URL "https://downloads.unidata.ucar.edu/netcdf-c/4.10.1/netcdf-c-4.10.1.tar.gz")
set(NGEN_DEPENDENCIES_DIR "${CMAKE_CURRENT_BINARY_DIR}/Dependencies")
set(NGEN_DISTRIBUTION_DIR "${CMAKE_CURRENT_BINARY_DIR}/dist")

if (NOT "$ENV{NETCDF_ROOT}" STREQUAL "")
    message(STATUS "Using NETCDF_ROOT from environment: $ENV{NETCDF_ROOT}")
else()
    #set the cmake variable NETCDF_ROOT to the default path where the netcdf libraries will be downloaded and extracted
    set(NETCDF_ROOT "${NGEN_DEPENDENCIES_DIR}/netcdf-c-4.10.1")

    #set the environment variable NETCDF_ROOT to the same value as the cmake variable NETCDF_ROOT
    set(ENV{NETCDF_ROOT} "${NETCDF_ROOT}")

    #set the path to the downloaded netcdf archive file
    set(NETCDF_ARCHIVE_FILE "${NGEN_DEPENDENCIES_DIR}/netcdf-c-4.10.1.tar.gz")
    
    message(STATUS "Using default NETCDF_ROOT: ${NETCDF_ROOT}")

    #  Create the dependencies directory for the downloaded netcdf libraries
    make_directory(${NGEN_DEPENDENCIES_DIR})

    message(STATUS "Downloading NetCDF Library from ${NGEN_NETCDF_DOWNLOAD_URL}")
    execute_process(
        COMMAND bash -c "wget -P ${NGEN_DEPENDENCIES_DIR} ${NGEN_NETCDF_DOWNLOAD_URL}"
    )

    # unzip the downloaded netcdf library
    message(STATUS "Extracting NetCDF C Library to ${NETCDF_ROOT}")
    execute_process(
        COMMAND bash -c "tar -xzf ${NETCDF_ARCHIVE_FILE} -C ${NGEN_DEPENDENCIES_DIR}"
    )

    # delete the downloaded netcdf archive file to save space
    message(STATUS "Deleting NetCDF Library archive file ${NETCDF_ARCHIVE_FILE}")
    execute_process(
        COMMAND bash -c "rm ${NETCDF_ARCHIVE_FILE}"
    )

    # Run NetCDF's CMake configuration to build the library
    message(STATUS "Configuring NetCDF C Library")
    set(ENV{CC},"mpicc")
    set(ENV{CPPFLAGS},"-I${NGEN_DISTRIBUTION_DIR}/include")
    set(ENV{LDFLAGS},"-L${NGEN_DISTRIBUTION_DIR}/lib")
    set(ENV{PATH},"${NGEN_DISTRIBUTION_DIR}/bin:$ENV{PATH}")

    #test to see if mpicc is the mpi being used
    execute_process(
        COMMAND bash -c "mpirun --version | grep -qi mpich" 
        RESULT_VARIABLE IS_MPI_CH)
    
    if(IS_MPI_CH EQUAL 0)
        set(ENV{ac_cv_func_MPI_Comm_f2c},"yes")   #bugfix for mpich 
        set(ENV{ac_cv_func_MPI_Info_f2c},"yes")   #bugfix for mpich
    endif()

    # Run the configure script to prepare the NetCDF build system
    message(STATUS "Running configure script for NetCDF C Library")
    execute_process(
        COMMAND bash -c "./configure  --enable-parallel-tests --disable-libxml2 --prefix=${NGEN_DISTRIBUTION_DIR}"
        WORKING_DIRECTORY ${NETCDF_ROOT}
    )

    # Run the make command to build the NetCDF library
    message(STATUS "Building NetCDF C Library")
    execute_process(
        COMMAND bash -c "make"
        WORKING_DIRECTORY ${NETCDF_ROOT}
    )
    # Install the NetCDF library
    message(STATUS "Installing NetCDF C Library")
    execute_process(
        COMMAND bash -c "make install"
        WORKING_DIRECTORY ${NETCDF_ROOT}
    )
endif()

